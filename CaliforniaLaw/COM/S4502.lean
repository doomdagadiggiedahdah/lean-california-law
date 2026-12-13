/-!
# Commercial Code § 4502

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 48 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** If a draft or the relevant instructions require presentment “on arrival,” “when goods arrive” or the like, the collecting bank need not present until in its judgment a reasonable time for arrival of the goods has expired.

**P02** Refusal to pay or accept because the goods have not arrived is not dishonor; the bank shall notify its transferor of the refusal but need not present the draft again until it is instructed to do so or learns of the arrival of the goods.
-/

/-!
## Choices made where the text is open

- P02 says the bank "need not present the draft again until" instructed or it learns of arrival. I turned this into "must present again once either happens", as the header describes. The text says only "need not", so a duty to present afterward is not stated outright.
- P01 "in its judgment" is taken as the bank's own good-faith judgment; nothing checks whether that judgment is reasonable.
- P02 is silent on a refusal for other reasons; the model gives false for all three outputs there.
-/

/-!
## Points a checker marked as unclear or missing

- P02 'need not present the draft again until instructed or learns of arrival' only lifts a duty. The code turns it into a positive 'must present again' once either occurs, which the text does not state outright.
- P02 is not tied in code to requiresPresentmentOnArrival. Its context implies an on-arrival draft, but the sentence stands alone.
-/

namespace CaliforniaLaw.COM.S4502

/-- Whether and why the drawee refused (P02). -/
inductive Refusal where
  /-- The drawee has not refused to pay or accept. -/
  | noRefusal
  /-- The drawee refused to pay or accept because the goods have not arrived (P02). -/
  | goodsNotArrived
  /-- The drawee refused for any other reason (P02 does not address it). -/
  | otherReason
  deriving DecidableEq, Repr

/-- Facts about one draft held by a collecting bank (COM 4502). -/
structure Case where
  /-- The draft or the relevant instructions require presentment "on arrival", "when goods arrive" or the like (P01). -/
  requiresPresentmentOnArrival : Bool := false
  /-- In the collecting bank's own judgment, a reasonable time for arrival of the goods has expired (P01). Actual arrival is not a condition. -/
  bankJudgesReasonableTimeExpired : Bool := false
  /-- Whether and why the drawee refused (P02). -/
  refusal : Refusal := Refusal.noRefusal
  /-- The bank has been instructed to present the draft again (P02). -/
  bankInstructedToPresentAgain : Bool := false
  /-- The bank has learned of the arrival of the goods after the refusal (P02). -/
  bankLearnedOfArrival : Bool := false
  deriving DecidableEq, Repr

/- P01: "the collecting bank need not present until in its judgment a reasonable time for arrival
   of the goods has expired." -/
/-- True if the collecting bank need not yet present the draft (P01): an on-arrival draft and the bank has not judged a reasonable time for arrival to have expired. Does NOT cover other presentment timing rules. -/
def bankNeedNotPresentYet (c : Case) : Bool :=
  c.requiresPresentmentOnArrival && !c.bankJudgesReasonableTimeExpired

/- P02: "Refusal to pay or accept because the goods have not arrived is not dishonor". -/
/-- True if the section says the refusal is NOT a dishonor (P02): only a refusal because the goods have not arrived. False means this section does not say so (no refusal, or other reason). -/
def refusalIsNotDishonor (c : Case) : Bool :=
  c.refusal == Refusal.goodsNotArrived

/- P02: "the bank shall notify its transferor of the refusal". -/
/-- True if the bank must notify its transferor of the refusal (P02): refusal because goods have not arrived. Does NOT cover refusals for other reasons. -/
def mustNotifyTransferor (c : Case) : Bool :=
  c.refusal == Refusal.goodsNotArrived

/- P02: "need not present the draft again until it is instructed to do so or learns of the arrival
   of the goods." Read as: after such a refusal, presenting again becomes required once either
   happens (flagged in the open points above). -/
/-- True if the bank must present the draft again after a refusal because goods had not arrived (P02): only once instructed to, or once it learns of arrival. -/
def mustPresentAgain (c : Case) : Bool :=
  c.refusal == Refusal.goodsNotArrived && (c.bankInstructedToPresentAgain || c.bankLearnedOfArrival)

#guard bankNeedNotPresentYet ({} : Case) = false
#guard bankNeedNotPresentYet { requiresPresentmentOnArrival := true } = true
#guard bankNeedNotPresentYet { requiresPresentmentOnArrival := true, bankJudgesReasonableTimeExpired := true } = false
#guard bankNeedNotPresentYet { bankJudgesReasonableTimeExpired := true } = false
#guard refusalIsNotDishonor { refusal := Refusal.goodsNotArrived } = true
#guard refusalIsNotDishonor { refusal := Refusal.otherReason } = false
#guard refusalIsNotDishonor ({} : Case) = false
#guard mustNotifyTransferor { refusal := Refusal.goodsNotArrived } = true
#guard mustNotifyTransferor { refusal := Refusal.otherReason } = false
#guard mustPresentAgain { refusal := Refusal.goodsNotArrived } = false
#guard mustPresentAgain { refusal := Refusal.goodsNotArrived, bankInstructedToPresentAgain := true } = true
#guard mustPresentAgain { refusal := Refusal.goodsNotArrived, bankLearnedOfArrival := true } = true
#guard mustPresentAgain { refusal := Refusal.otherReason, bankLearnedOfArrival := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- on-arrival draft, time not expired (P01): need not present yet
#guard (bankNeedNotPresentYet { requiresPresentmentOnArrival := true, bankJudgesReasonableTimeExpired := false } == true)

-- on-arrival draft, time expired (P01): reasonable time has expired
#guard (bankNeedNotPresentYet { requiresPresentmentOnArrival := true, bankJudgesReasonableTimeExpired := true } == false)

-- ordinary draft (P01): rule only for on-arrival drafts
#guard (bankNeedNotPresentYet { requiresPresentmentOnArrival := false } == false)

-- refusal goods not arrived not dishonor (P02): not dishonor
#guard (refusalIsNotDishonor { refusal := Refusal.goodsNotArrived } == true)

-- refusal other reason (P02): section silent
#guard (refusalIsNotDishonor { refusal := Refusal.otherReason } == false)

-- no refusal (P02): nothing to classify
#guard (refusalIsNotDishonor { refusal := Refusal.noRefusal } == false)

-- notify on goods not arrived (P02): shall notify transferor
#guard (mustNotifyTransferor { refusal := Refusal.goodsNotArrived } == true)

-- notify other reason (P02): not covered
#guard (mustNotifyTransferor { refusal := Refusal.otherReason } == false)

-- notify no refusal (P02): no refusal
#guard (mustNotifyTransferor {} == false)

-- present again: not instructed, no news (P02): need not present again yet
#guard (mustPresentAgain { refusal := Refusal.goodsNotArrived } == false)

-- present again: instructed (P02): instructed
#guard (mustPresentAgain { refusal := Refusal.goodsNotArrived, bankInstructedToPresentAgain := true } == true)

-- present again: learned of arrival (P02): learned of arrival
#guard (mustPresentAgain { refusal := Refusal.goodsNotArrived, bankLearnedOfArrival := true } == true)

-- present again: both (P02): either suffices
#guard (mustPresentAgain { refusal := Refusal.goodsNotArrived, bankInstructedToPresentAgain := true, bankLearnedOfArrival := true } == true)

-- present again: other-reason refusal (P02): rule only for goods-not-arrived refusals
#guard (mustPresentAgain { refusal := Refusal.otherReason, bankInstructedToPresentAgain := true } == false)

-- refusal on on-arrival draft (P01 P02): presented after reasonable time, refused for non-arrival
#guard (refusalIsNotDishonor { requiresPresentmentOnArrival := true, bankJudgesReasonableTimeExpired := true, refusal := Refusal.goodsNotArrived } == true && mustNotifyTransferor { requiresPresentmentOnArrival := true, bankJudgesReasonableTimeExpired := true, refusal := Refusal.goodsNotArrived } == true)

end CaliforniaLaw.COM.S4502
