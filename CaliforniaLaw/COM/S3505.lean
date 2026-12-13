/-!
# Commercial Code § 3505

Status: **passed**

## The law

Stats. 2011, Ch. 269, Sec. 4 (AB 75, 2011-12 session). In force from 2012-01-01.

**P01** (a) The following are admissible as evidence and create a presumption of dishonor and of any notice of dishonor stated:

**P02** (1) A document regular in form as provided in subdivision (b) which purports to be a protest.

**P03** (2) A purported stamp or writing of the drawee, payor bank, or
presenting bank on or accompanying the instrument stating that acceptance or payment has been refused unless reasons for the refusal are stated and the reasons are not consistent with dishonor.

**P04** (3) A book or record of the drawee, payor bank, or collecting bank, kept in the usual course of business that shows dishonor, even if there is no evidence of who made the entry.

**P05** (b) A protest is a certificate of dishonor made by a United States consul or vice consul, or a notary public during the course and scope of employment with a financial institution or other person authorized to administer oaths by the laws of any other state, government, or country in the place where dishonor occurs.

**P06** It may be made upon information satisfactory to that person.

**P07** The protest shall identify the instrument and certify either that presentment has been made or, if not made, the reason why it was not made,
and that the instrument has been dishonored by nonacceptance or nonpayment.

**P08** The protest may also certify that notice of dishonor has been given to some or all parties.
-/

/-!
## Choices made where the text is open

- P05: the header's reading of "or other person authorized to administer oaths ... in the place where dishonor occurs" (qualifier only on the third category) is adopted. The text could also be read as the place limit applying to all makers, or the notary clause could be read as covering the oath-administrator too.
- P03: "unless reasons for the refusal are stated and the reasons are not consistent with dishonor" is read as excluded only when reasons are stated AND they are inconsistent with dishonor. A stamp with no reasons stated qualifies.
- P03: the stamp's maker (drawee, payor bank, presenting bank) is not a header fact; any item of kind bankStamp is assumed to come from one of them. Likewise bank records are assumed to be from the drawee, payor bank or collecting bank and to show dishonor.
- P07: "regular in form" is read as: authorized maker, identifies instrument, certifies presentment (or reason), certifies dishonor. The text does not say what other defects, if any, make a protest irregular.
- P06: a protest "may be made upon information satisfactory to that person" is not modelled; there is no fact for it.
- Header: no fact separates "drawee/payor bank/presenting bank" from "collecting bank"; please confirm this is not needed.
- A complete-looking protest made by an `unauthorized` maker: P02 needs only a document "regular in form" that "purports to be" a protest, so it is unclear whether the maker's actual authority is part of being regular in form.
- A bank stamp with `reasonsInconsistentWithDishonor := true` but `reasonsStated := false` (inconsistent facts): left out.
-/

/-!
## Points a checker marked as unclear or missing

- in P05, the code reads 'in the place where dishonor occurs' as applying only to 'other person authorized to administer oaths'. It could also be read as limiting consuls and financial-institution notaries. Either reading is fair.
-/

namespace CaliforniaLaw.COM.S3505

/-- Kind of item offered as evidence of dishonor (P02-P04). -/
inductive ItemKind where
  /-- A document purporting to be a protest (P02). -/
  | protest
  /-- A purported stamp or writing of the drawee, payor bank or presenting bank on or accompanying the instrument saying acceptance or payment was refused (P03). -/
  | bankStamp
  /-- A book or record of the drawee, payor bank or collecting bank, kept in the usual course of business, showing dishonor (P04). -/
  | bankRecord
  /-- Anything else. -/
  | other
  deriving DecidableEq, Repr

/-- Who made a protest (P05). Reading adopted: the "in the place where dishonor occurs" qualifier applies only to the third category; consuls, vice consuls and financial-institution notaries qualify wherever the dishonor occurred. -/
inductive ProtestMaker where
  /-- A United States consul or vice consul. -/
  | consul
  /-- A notary public acting during the course and scope of employment with a financial institution. -/
  | notaryOfFinancialInstitution
  /-- Another person authorized to administer oaths by the laws of another state, government or country in the place where dishonor occurs. -/
  | otherAuthorizedOathAdministrator
  /-- Anyone else (e.g. a notary not employed by a financial institution at the time). -/
  | unauthorized
  deriving DecidableEq, Repr

/-- One item offered as evidence. -/
structure Item where
  /-- Kind of item (P02-P04). -/
  kind : ItemKind := ItemKind.other
  /-- Protest only: who made it (P05). -/
  maker : ProtestMaker := ProtestMaker.unauthorized
  /-- Protest only: identifies the instrument (P07). -/
  identifiesInstrument : Bool := false
  /-- Protest only: certifies presentment was made, or why it was not made (P07). -/
  certifiesPresentmentOrReason : Bool := false
  /-- Protest only: certifies dishonor by nonacceptance or nonpayment (P07). -/
  certifiesDishonor : Bool := false
  /-- Bank stamp only: reasons for the refusal are stated (P03). -/
  reasonsStated : Bool := false
  /-- Bank stamp only: the stated reasons are not consistent with dishonor (P03). -/
  reasonsInconsistentWithDishonor : Bool := false
  /-- Bank record only: the book or record was kept in the usual course of business (P04). -/
  keptInUsualCourse : Bool := false
  /-- Item states that notice of dishonor was given (P01, P08). -/
  statesNoticeOfDishonor : Bool := false
  deriving DecidableEq, Repr

/-- The evidence offered. -/
structure Case where
  /-- All items offered. -/
  items : List Item := []
  deriving DecidableEq, Repr

-- (b) "A protest is a certificate of dishonor made by a United States consul or vice consul,
-- or a notary public during the course and scope of employment with a financial institution
-- or other person authorized to administer oaths ..."
def validMaker (m : ProtestMaker) : Bool :=
  match m with
  | ProtestMaker.unauthorized => false
  | _ => true

-- (b) "The protest shall identify the instrument and certify either that presentment has been
-- made or, if not made, the reason why it was not made, and that the instrument has been
-- dishonored by nonacceptance or nonpayment."  (a)(1) "regular in form as provided in (b)".
def validProtest (i : Item) : Bool :=
  validMaker i.maker && i.identifiesInstrument && i.certifiesPresentmentOrReason && i.certifiesDishonor

-- (a) "The following are admissible as evidence and create a presumption of dishonor ..."
-- (a)(3) bank record: "kept in the usual course of business"; who made the entry is irrelevant.
-- (a)(2) bank stamp: "unless reasons for the refusal are stated and the reasons are not
-- consistent with dishonor" -- excluded only when BOTH hold.
def qualifies (i : Item) : Bool :=
  match i.kind with
  | ItemKind.protest => validProtest i
  | ItemKind.bankStamp => !(i.reasonsStated && i.reasonsInconsistentWithDishonor)
  | ItemKind.bankRecord => i.keptInUsualCourse
  | ItemKind.other => false

/-- True when at least one item is admissible and creates a presumption of dishonor under (a). Does NOT cover rebuttal or other proof of dishonor. -/
def presumesDishonor (c : Case) : Bool :=
  c.items.any qualifies

/-- True when at least one qualifying item (one that creates a presumption of dishonor) states notice of dishonor, so that notice is also presumed. -/
-- "create a presumption of dishonor and of any notice of dishonor stated"
def presumesNoticeOfDishonor (c : Case) : Bool :=
  c.items.any (fun i => qualifies i && i.statesNoticeOfDishonor)

#guard presumesDishonor ({} : Case) = false
#guard presumesDishonor ({ items := [{ kind := ItemKind.protest, maker := ProtestMaker.consul, identifiesInstrument := true, certifiesPresentmentOrReason := true, certifiesDishonor := true }] } : Case) = true
#guard presumesDishonor ({ items := [{ kind := ItemKind.protest, maker := ProtestMaker.consul, identifiesInstrument := false, certifiesPresentmentOrReason := true, certifiesDishonor := true }] } : Case) = false
#guard presumesDishonor ({ items := [{ kind := ItemKind.protest, maker := ProtestMaker.unauthorized, identifiesInstrument := true, certifiesPresentmentOrReason := true, certifiesDishonor := true }] } : Case) = false
#guard presumesDishonor ({ items := [{ kind := ItemKind.protest, maker := ProtestMaker.notaryOfFinancialInstitution, identifiesInstrument := true, certifiesPresentmentOrReason := true, certifiesDishonor := false }] } : Case) = false
#guard presumesDishonor ({ items := [{ kind := ItemKind.bankStamp }] } : Case) = true
#guard presumesDishonor ({ items := [{ kind := ItemKind.bankStamp, reasonsStated := true, reasonsInconsistentWithDishonor := true }] } : Case) = false
#guard presumesDishonor ({ items := [{ kind := ItemKind.bankStamp, reasonsStated := true, reasonsInconsistentWithDishonor := false }] } : Case) = true
#guard presumesDishonor ({ items := [{ kind := ItemKind.bankRecord, keptInUsualCourse := true }] } : Case) = true
#guard presumesDishonor ({ items := [{ kind := ItemKind.bankRecord, keptInUsualCourse := false }] } : Case) = false
#guard presumesDishonor ({ items := [{ kind := ItemKind.other, keptInUsualCourse := true }] } : Case) = false
#guard presumesNoticeOfDishonor ({ items := [{ kind := ItemKind.bankRecord, keptInUsualCourse := true, statesNoticeOfDishonor := true }] } : Case) = true
#guard presumesNoticeOfDishonor ({ items := [{ kind := ItemKind.bankRecord, keptInUsualCourse := true }] } : Case) = false
#guard presumesNoticeOfDishonor ({ items := [{ kind := ItemKind.bankRecord, keptInUsualCourse := false, statesNoticeOfDishonor := true }] } : Case) = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- regular protest by consul (P02 P05 P07): protest regular in form
#guard (presumesDishonor {items := [{kind := ItemKind.protest, maker := ProtestMaker.consul, identifiesInstrument := true, certifiesPresentmentOrReason := true, certifiesDishonor := true}]} == true)

-- regular protest by financial-institution notary (P02 P05 P07): notary in course of FI employment
#guard (presumesDishonor {items := [{kind := ItemKind.protest, maker := ProtestMaker.notaryOfFinancialInstitution, identifiesInstrument := true, certifiesPresentmentOrReason := true, certifiesDishonor := true}]} == true)

-- regular protest by other authorized oath administrator (P02 P05 P07): authorized maker
#guard (presumesDishonor {items := [{kind := ItemKind.protest, maker := ProtestMaker.otherAuthorizedOathAdministrator, identifiesInstrument := true, certifiesPresentmentOrReason := true, certifiesDishonor := true}]} == true)

-- protest not identifying instrument (P02 P07): protest shall identify the instrument; not regular in form
#guard (presumesDishonor {items := [{kind := ItemKind.protest, maker := ProtestMaker.consul, identifiesInstrument := false, certifiesPresentmentOrReason := true, certifiesDishonor := true}]} == false)

-- protest not certifying presentment or reason (P02 P07): required content missing
#guard (presumesDishonor {items := [{kind := ItemKind.protest, maker := ProtestMaker.consul, identifiesInstrument := true, certifiesPresentmentOrReason := false, certifiesDishonor := true}]} == false)

-- protest not certifying dishonor (P02 P07): required content missing
#guard (presumesDishonor {items := [{kind := ItemKind.protest, maker := ProtestMaker.consul, identifiesInstrument := true, certifiesPresentmentOrReason := true, certifiesDishonor := false}]} == false)

-- bank stamp, no reasons stated (P03): stamp stating refusal
#guard (presumesDishonor {items := [{kind := ItemKind.bankStamp}]} == true)

-- bank stamp, reasons stated and consistent with dishonor (P03): exception needs inconsistent reasons
#guard (presumesDishonor {items := [{kind := ItemKind.bankStamp, reasonsStated := true, reasonsInconsistentWithDishonor := false}]} == true)

-- bank stamp, reasons stated and inconsistent (P03): unless reasons stated are not consistent with dishonor
#guard (presumesDishonor {items := [{kind := ItemKind.bankStamp, reasonsStated := true, reasonsInconsistentWithDishonor := true}]} == false)

-- bank record kept in usual course (P04): P04
#guard (presumesDishonor {items := [{kind := ItemKind.bankRecord, keptInUsualCourse := true}]} == true)

-- bank record not kept in usual course (P04): must be kept in usual course
#guard (presumesDishonor {items := [{kind := ItemKind.bankRecord, keptInUsualCourse := false}]} == false)

-- other item (P01): not listed
#guard (presumesDishonor {items := [{kind := ItemKind.other, statesNoticeOfDishonor := true}]} == false)

-- no items (P01): nothing offered
#guard (presumesDishonor {items := []} == false)

-- bad item plus good item (P01 P03 P04): one qualifying item suffices
#guard (presumesDishonor {items := [{kind := ItemKind.bankRecord, keptInUsualCourse := false}, {kind := ItemKind.bankStamp}]} == true)

-- notice stated on qualifying stamp (P01 P03): presumption of any notice of dishonor stated
#guard (presumesNoticeOfDishonor {items := [{kind := ItemKind.bankStamp, statesNoticeOfDishonor := true}]} == true)

-- qualifying stamp not stating notice (P01 P03): no notice stated
#guard (presumesNoticeOfDishonor {items := [{kind := ItemKind.bankStamp}]} == false)

-- notice stated on disqualified stamp (P01 P03): item not admissible under (a)
#guard (presumesNoticeOfDishonor {items := [{kind := ItemKind.bankStamp, reasonsStated := true, reasonsInconsistentWithDishonor := true, statesNoticeOfDishonor := true}]} == false)

-- protest certifying notice (P01 P08): protest may certify notice
#guard (presumesNoticeOfDishonor {items := [{kind := ItemKind.protest, maker := ProtestMaker.consul, identifiesInstrument := true, certifiesPresentmentOrReason := true, certifiesDishonor := true, statesNoticeOfDishonor := true}]} == true)

-- notice only on non-qualifying item beside qualifying one (P01 P04): notice must be stated by a qualifying item
#guard (presumesNoticeOfDishonor {items := [{kind := ItemKind.bankRecord, keptInUsualCourse := true}, {kind := ItemKind.other, statesNoticeOfDishonor := true}]} == false)

-- record kept in usual course stating notice (P01 P04): qualifying item states notice
#guard (presumesNoticeOfDishonor {items := [{kind := ItemKind.bankRecord, keptInUsualCourse := true, statesNoticeOfDishonor := true}]} == true)

-- record not kept in usual course stating notice (P01 P04): not qualifying
#guard (presumesNoticeOfDishonor {items := [{kind := ItemKind.bankRecord, keptInUsualCourse := false, statesNoticeOfDishonor := true}]} == false)

end CaliforniaLaw.COM.S3505
