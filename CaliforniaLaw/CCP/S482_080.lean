/-!
# Code of Civil Procedure § 482.080

Status: **passed**

## The law

Stats. 1982, Ch. 1198, Sec. 25. In force from 1983-07-01.

**P01** (a) If a writ of attachment is issued, the court may also issue an order directing the defendant to transfer to the levying officer either or both of the following:

**P02** (1) Possession of the property to be attached if the property is sought to be attached by taking it into custody.

**P03** (2) Possession of documentary evidence of title to property of or a debt owed to the defendant that is sought to be attached.

**P04** An order pursuant to this paragraph may be served when the property or debt is levied upon or
thereafter.

**P05** (b) The order shall be personally served on the defendant and shall contain a notice to the defendant that failure to comply with the order may subject the defendant to arrest and punishment for contempt of court.
-/

/-!
## Choices made where the text is open

- P04 ("An order pursuant to this paragraph may be served when the property or debt is levied upon or thereafter") is not modelled; the header has no fact about when service happens. Should timing be added?
- Does "The order" in (b) cover both kinds of order in (a)? I assumed yes.
-/

/-!
## Points a checker marked as unclear or missing

- P04 says 'this paragraph' but appears to govern the whole order. Since the code does not model timing at all, this ambiguity does not matter here.
- P04 timing (service only when the property or debt is levied upon, or later) is not modelled. Neither function can tell that service before the levy is improper.
-/

namespace CaliforniaLaw.CCP.S482_080

/-- A writ of attachment situation, from CCP 482.080. -/
structure Case where
  /-- P01: a writ of attachment has been issued. -/
  writIssued : Bool := false
  /-- P02: the property to be attached is sought to be attached by taking it into custody. -/
  propertyTakenIntoCustody : Bool := false
  /-- P03: there is documentary evidence of title to property of, or of a debt owed to, the defendant that is sought to be attached. -/
  hasTitleDocuments : Bool := false
  /-- P05: the order was personally served on the defendant. -/
  personallyServed : Bool := false
  /-- P05: the order contains notice that failure to comply may subject the defendant to arrest and punishment for contempt. -/
  containsContemptNotice : Bool := false
  deriving DecidableEq, Repr

/-- Number of kinds of transfer order (possession of property under (a)(1), possession of title
documents under (a)(2)) the court may issue. Range 0..2. The court's discretion itself is not
modelled; this is what is permitted. -/
-- (a) "If a writ of attachment is issued, the court may also issue an order directing the
-- defendant to transfer to the levying officer either or both of the following:
-- (1) Possession of the property to be attached if the property is sought to be attached by taking
-- it into custody. (2) Possession of documentary evidence of title to property of or a debt owed
-- to the defendant that is sought to be attached."
def permittedOrderKinds (c : Case) : Nat :=
  if c.writIssued then
    (if c.propertyTakenIntoCustody then 1 else 0) + (if c.hasTitleDocuments then 1 else 0)
  else 0

/-- Whether an order meets (b): personally served and contains the contempt notice. Does not cover
whether the order may be issued. -/
-- (b) "The order shall be personally served on the defendant and shall contain a notice to the
-- defendant that failure to comply with the order may subject the defendant to arrest and
-- punishment for contempt of court."
def orderCompliesWithB (c : Case) : Bool :=
  c.personallyServed && c.containsContemptNotice

#guard permittedOrderKinds {} == 0
#guard permittedOrderKinds { propertyTakenIntoCustody := true, hasTitleDocuments := true } == 0
#guard permittedOrderKinds { writIssued := true } == 0
#guard permittedOrderKinds { writIssued := true, propertyTakenIntoCustody := true } == 1
#guard permittedOrderKinds { writIssued := true, hasTitleDocuments := true } == 1
#guard permittedOrderKinds { writIssued := true, propertyTakenIntoCustody := true, hasTitleDocuments := true } == 2
#guard orderCompliesWithB { personallyServed := true, containsContemptNotice := true } == true
#guard orderCompliesWithB { personallyServed := true, containsContemptNotice := false } == false
#guard orderCompliesWithB { personallyServed := false, containsContemptNotice := true } == false
#guard orderCompliesWithB {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no writ: no orders (P01): order may issue only if a writ is issued
#guard (permittedOrderKinds {writIssued := false, propertyTakenIntoCustody := true, hasTitleDocuments := true} == 0)

-- writ, custody only (P01 P02): (a)(1) only
#guard (permittedOrderKinds {writIssued := true, propertyTakenIntoCustody := true, hasTitleDocuments := false} == 1)

-- writ, title documents only (P01 P03): (a)(2) only
#guard (permittedOrderKinds {writIssued := true, propertyTakenIntoCustody := false, hasTitleDocuments := true} == 1)

-- writ, both (P01 P02 P03): either or both
#guard (permittedOrderKinds {writIssued := true, propertyTakenIntoCustody := true, hasTitleDocuments := true} == 2)

-- writ, neither (P01): neither ground applies
#guard (permittedOrderKinds {writIssued := true} == 0)

-- no writ, custody only (P01): no writ
#guard (permittedOrderKinds {propertyTakenIntoCustody := true} == 0)

-- no writ, documents only (P01): no writ
#guard (permittedOrderKinds {hasTitleDocuments := true} == 0)

-- all defaults (P01): nothing
#guard (permittedOrderKinds {} == 0)

-- served with notice (P05): both (b) requirements
#guard (orderCompliesWithB {personallyServed := true, containsContemptNotice := true} == true)

-- served, no notice (P05): notice required
#guard (orderCompliesWithB {personallyServed := true, containsContemptNotice := false} == false)

-- notice, not personally served (P05): personal service required
#guard (orderCompliesWithB {personallyServed := false, containsContemptNotice := true} == false)

-- neither (P05): neither
#guard (orderCompliesWithB {} == false)

-- compliance independent of writ facts (P05): does not cover whether the order may be issued
#guard (orderCompliesWithB {writIssued := false, personallyServed := true, containsContemptNotice := true} == true)

-- both kinds and compliant (P01 P02 P03 P05): combination
#guard (permittedOrderKinds {writIssued := true, propertyTakenIntoCustody := true, hasTitleDocuments := true, personallyServed := true, containsContemptNotice := true} == 2 && orderCompliesWithB {writIssued := true, propertyTakenIntoCustody := true, hasTitleDocuments := true, personallyServed := true, containsContemptNotice := true})

end CaliforniaLaw.CCP.S482_080
