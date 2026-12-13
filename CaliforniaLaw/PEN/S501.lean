/-!
# Penal Code § 501

Status: **passed**

## The law

Stats. 1989, Ch. 897, Sec. 21 (SB 1292, 1989-90 session). In force from 1990-01-01.

**P01** Upon a trial for larceny or embezzlement of money, bank notes, certificates of stock, or valuable securities, the allegation of the indictment or information, so far as regards the description of the property, is sustained, if the offender be proved to have embezzled or stolen any money, bank notes, certificates of stock, or valuable security, although the particular species of coin or other money, or the number, denomination, or kind of bank notes, certificates of stock, or valuable security, is not proved; and upon a trial for embezzlement, if the offender is proved to have embezzled any piece of coin or other
money, any bank note, certificate of stock, or valuable security, although the piece of coin or other money, or bank note, certificate of stock, or valuable security, may have been delivered to him or her in order that some part of the value thereof should be returned to the party delivering the same, and such part shall have been returned accordingly.
-/

/-!
## Choices made where the text is open

- The section does not say whether the kind of property proved must match the kind alleged (for example money alleged but stock certificates proved). I required only that both are in the listed kinds (money, bank notes, stock certificates, valuable securities).
- The embezzlement clause about part of the value being returned is an "although", so it does not defeat the description; the result ignores partReturnedToOwner.
- I did not require that particulars were unproved; the description is sustained either way when the other conditions hold.
- Alleged kind differs from proved kind (e.g. alleged bank notes, proved stock certificates): "any money, bank notes, certificates of stock, or valuable security" may or may not require the same kind.
- Particulars actually proved (particularsNotProved = false): the section only speaks to sustaining the description when they are not proved.
- Larceny with part of the value returned: the return clause is stated only for embezzlement.
-/

/-!
## Points a checker marked as unclear or missing

- The second clause, 'upon a trial for embezzlement', does not repeat 'of money, bank notes...'. It is unclear whether it reaches an embezzlement trial where the alleged property is some other kind. The code requires the alleged property to be one of the listed kinds. That is a fair reading, because the clause is elliptical and carries over from the first rule.
-/

namespace CaliforniaLaw.PEN.S501

/-- Offense on trial (P01). -/
inductive Offense where
  | larceny
  | embezzlement
  | other
  deriving DecidableEq, Repr

/-- Kind of property alleged in the indictment or information (P01). -/
inductive PropertyKind where
  /-- Money, including coin. -/
  | money
  /-- Bank notes. -/
  | bankNotes
  /-- Certificates of stock. -/
  | stockCertificates
  /-- Valuable securities. -/
  | valuableSecurity
  /-- Any other property. -/
  | other
  deriving DecidableEq, Repr

structure Case where
  /-- Offense on trial (P01). -/
  offense : Offense := Offense.other
  /-- Kind of property described in the charging document (P01). -/
  alleged : PropertyKind := PropertyKind.other
  /-- Kind of property proved to have been stolen or embezzled (P01). -/
  proved : PropertyKind := PropertyKind.other
  /-- The offender is proved to have stolen or embezzled such property (P01). -/
  offenderProved : Bool := false
  /-- The particular species of coin or number, denomination or kind of bank notes, certificates or securities was not proved (P01). -/
  particularsNotProved : Bool := false
  /-- Embezzlement: the item was delivered so that part of its value be returned, and that part was returned (P01). -/
  partReturnedToOwner : Bool := false
  deriving DecidableEq, Repr

/-- Helper: one of the four kinds the section lists. -/
def isListedKind : PropertyKind → Bool
  | PropertyKind.other => false
  | _ => true

/-- True if the charging document's description of the property is sustained despite the unproved particulars (P01). Does not cover guilt or other elements. -/
/- P01: "Upon a trial for larceny or embezzlement of money, bank notes, certificates of stock, or valuable securities, the allegation
   of the indictment or information, so far as regards the description of the property, is sustained, if the offender be proved to have
   embezzled or stolen any money, bank notes, certificates of stock, or valuable security, although the particular species of coin or other money,
   or the number, denomination, or kind of bank notes ... is not proved; and upon a trial for embezzlement ... although the piece of coin ...
   may have been delivered to him or her in order that some part of the value thereof should be returned ... and such part shall have been returned" -/
def descriptionSustained (c : Case) : Bool :=
  (c.offense == Offense.larceny || c.offense == Offense.embezzlement) &&
  isListedKind c.alleged && isListedKind c.proved && c.offenderProved

#guard descriptionSustained { offense := Offense.larceny, alleged := PropertyKind.money, proved := PropertyKind.money, offenderProved := true, particularsNotProved := true } = true
#guard descriptionSustained { offense := Offense.embezzlement, alleged := PropertyKind.bankNotes, proved := PropertyKind.bankNotes, offenderProved := true, particularsNotProved := true } = true
#guard descriptionSustained { offense := Offense.embezzlement, alleged := PropertyKind.stockCertificates, proved := PropertyKind.stockCertificates, offenderProved := true, partReturnedToOwner := true } = true
#guard descriptionSustained { offense := Offense.larceny, alleged := PropertyKind.valuableSecurity, proved := PropertyKind.valuableSecurity, offenderProved := true } = true
#guard descriptionSustained { offense := Offense.larceny, alleged := PropertyKind.money, proved := PropertyKind.money, offenderProved := false, particularsNotProved := true } = false
#guard descriptionSustained { offense := Offense.other, alleged := PropertyKind.money, proved := PropertyKind.money, offenderProved := true } = false
#guard descriptionSustained { offense := Offense.larceny, alleged := PropertyKind.other, proved := PropertyKind.money, offenderProved := true } = false
#guard descriptionSustained { offense := Offense.larceny, alleged := PropertyKind.money, proved := PropertyKind.other, offenderProved := true } = false
#guard descriptionSustained {} = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- larceny of money, species not proved (P01): species of coin need not be proved
#guard (descriptionSustained {offense := Offense.larceny, alleged := PropertyKind.money, proved := PropertyKind.money, offenderProved := true, particularsNotProved := true} == true)

-- embezzlement of bank notes, denomination not proved (P01): number/denomination of notes need not be proved
#guard (descriptionSustained {offense := Offense.embezzlement, alleged := PropertyKind.bankNotes, proved := PropertyKind.bankNotes, offenderProved := true, particularsNotProved := true} == true)

-- larceny of stock certificates (P01): kind of certificates need not be proved
#guard (descriptionSustained {offense := Offense.larceny, alleged := PropertyKind.stockCertificates, proved := PropertyKind.stockCertificates, offenderProved := true, particularsNotProved := true} == true)

-- larceny of valuable security (P01): listed property
#guard (descriptionSustained {offense := Offense.larceny, alleged := PropertyKind.valuableSecurity, proved := PropertyKind.valuableSecurity, offenderProved := true, particularsNotProved := true} == true)

-- embezzlement of valuable security (P01): listed property
#guard (descriptionSustained {offense := Offense.embezzlement, alleged := PropertyKind.valuableSecurity, proved := PropertyKind.valuableSecurity, offenderProved := true, particularsNotProved := true} == true)

-- other offense (P01): only larceny or embezzlement trials
#guard (descriptionSustained {offense := Offense.other, alleged := PropertyKind.money, proved := PropertyKind.money, offenderProved := true, particularsNotProved := true} == false)

-- other property (P01): only money, notes, certificates, securities
#guard (descriptionSustained {offense := Offense.larceny, alleged := PropertyKind.other, proved := PropertyKind.other, offenderProved := true, particularsNotProved := true} == false)

-- embezzlement other property (P01): property not in list
#guard (descriptionSustained {offense := Offense.embezzlement, alleged := PropertyKind.other, proved := PropertyKind.other, offenderProved := true, particularsNotProved := true} == false)

-- offender not proved to have stolen (P01): requires proof offender stole such property
#guard (descriptionSustained {offense := Offense.larceny, alleged := PropertyKind.money, proved := PropertyKind.money, offenderProved := false, particularsNotProved := true} == false)

-- embezzlement, part returned (P01): return of part of value does not defeat embezzlement description
#guard (descriptionSustained {offense := Offense.embezzlement, alleged := PropertyKind.money, proved := PropertyKind.money, offenderProved := true, particularsNotProved := true, partReturnedToOwner := true} == true)

-- embezzlement of stock, part returned (P01): second clause covers certificates of stock
#guard (descriptionSustained {offense := Offense.embezzlement, alleged := PropertyKind.stockCertificates, proved := PropertyKind.stockCertificates, offenderProved := true, particularsNotProved := true, partReturnedToOwner := true} == true)

-- embezzlement, part returned, not proved (P01): offender must be proved to have embezzled
#guard (descriptionSustained {offense := Offense.embezzlement, alleged := PropertyKind.money, proved := PropertyKind.money, offenderProved := false, particularsNotProved := true, partReturnedToOwner := true} == false)

-- other offense, part returned (P01): not larceny or embezzlement
#guard (descriptionSustained {offense := Offense.other, alleged := PropertyKind.bankNotes, proved := PropertyKind.bankNotes, offenderProved := true, particularsNotProved := true, partReturnedToOwner := true} == false)

end CaliforniaLaw.PEN.S501
