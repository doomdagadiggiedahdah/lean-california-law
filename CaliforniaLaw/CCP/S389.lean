/-!
# Code of Civil Procedure § 389

Status: **passed**

## The law

Stats. 1971, Ch. 244. In force from between 1971-01-01 and 1973-01-01 (exact day not in files).

**P01** (a) A person who is subject to service of process and whose joinder will not deprive the court of jurisdiction over the subject matter of the action shall be joined as a party in the action if (1) in his absence complete relief cannot be accorded among those already parties or (2) he claims an interest relating to the subject of the action and is so situated that the disposition of the action in his absence may (i) as a practical matter impair or impede his ability to protect that interest or (ii) leave any of the persons
already parties subject to a substantial risk of incurring double, multiple, or otherwise inconsistent obligations by reason of his claimed interest.

**P02** If he has not been so joined, the court shall order that he be made a party.

**P03** (b) If a person as described in paragraph (1) or (2) of subdivision (a) cannot be made a party, the court shall determine whether in equity and good conscience the action should proceed among the parties before it, or should be dismissed without prejudice, the absent person being thus regarded as indispensable.

**P04** The factors to be considered by the court include: (1) to what extent a judgment rendered in the person’s absence might be prejudicial to him or those already parties; (2) the extent to which, by protective provisions in the judgment, by the shaping of relief, or other measures, the prejudice can be lessened or avoided; (3) whether a judgment
rendered in the person’s absence will be adequate; (4) whether the plaintiff or cross-complainant will have an adequate remedy if the action is dismissed for nonjoinder.

**P05** (c) A complaint or cross-complaint shall state the names, if known to the pleader, of any persons as described in paragraph (1) or (2) of subdivision (a) who are not joined, and the reasons why they are not joined.

**P06** (d) Nothing in this section affects the law applicable to class actions.
-/

/-!
## Choices made where the text is open

- P03 says "cannot be made a party", which could include reasons other than service or jurisdiction (for example venue). The header has no fact for those, so only the two header reasons are modelled; header may be missing a fact.
- If the person is not subject to service or joinder would defeat jurisdiction, P01's duty to join does not arise; I then treat the court as deciding under P03 only if (1) or (2) is met. Confirm.
- The court's equitable decision (P04 factors) is left to a person or court.
- A person already joined as a party who is not subject to service or whose joinder would defeat jurisdiction: unclear whether notRequired or courtDecidesProceedOrDismiss.
-/

/-!
## Points a checker marked as unclear or missing

- the P04 factor weighing, the P05 pleading duty and P06 class-action carve-out are not modeled; the outcome of the equity decision cannot be expressed.
-/

namespace CaliforniaLaw.CCP.S389

/-- What the court must do about an absent person (P01-P03). -/
inductive Outcome where
  /-- The person is not a person who must be joined. -/
  | notRequired
  /-- The court shall order the person made a party. -/
  | orderJoinder
  /-- Joinder is impossible; the court decides in equity and good conscience whether to proceed or dismiss without prejudice. -/
  | courtDecidesProceedOrDismiss
  deriving DecidableEq, Repr

/-- Facts about a person not yet a party. -/
structure Case where
  /-- P01: the person is subject to service of process. -/
  subjectToService : Bool := true
  /-- P01: joining the person will not deprive the court of subject matter jurisdiction. -/
  joinderKeepsJurisdiction : Bool := true
  /-- P01(1): in the person's absence complete relief cannot be accorded among those already parties. -/
  completeReliefImpossible : Bool := false
  /-- P01(2): the person claims an interest relating to the subject of the action. -/
  claimsInterest : Bool := false
  /-- P01(2)(i): disposition in the person's absence may as a practical matter impair or impede the person's ability to protect that interest. -/
  mayImpairInterest : Bool := false
  /-- P01(2)(ii): disposition in the person's absence may leave a party at substantial risk of double, multiple or inconsistent obligations because of the claimed interest. -/
  riskInconsistentObligations : Bool := false
  /-- P01: the person has already been joined as a party. -/
  alreadyJoined : Bool := false
  deriving DecidableEq, Repr

/-- What the court must do (P01-P03). A person meeting (1) or (2) who is subject to service and whose joinder keeps jurisdiction must be joined (orderJoinder) unless already joined (notRequired). If the person meets (1) or (2) but cannot be made a party because service or jurisdiction fails, the court decides under the P04 factors. Does NOT cover the factors' outcome or pleading duties (P05) or class actions (P06). -/
/- P01: "A person who is subject to service of process and whose joinder will not deprive the court of jurisdiction over the subject matter of the action shall be joined as a party in the action if (1) in his absence complete relief cannot be accorded among those already parties or (2) he claims an interest relating to the subject of the action and is so situated that the disposition of the action in his absence may (i) as a practical matter impair or impede his ability to protect that interest or (ii) leave any of the persons already parties subject to a substantial risk of incurring double, multiple, or otherwise inconsistent obligations..."
   P02: "If he has not been so joined, the court shall order that he be made a party."
   P03: "If a person as described in paragraph (1) or (2) of subdivision (a) cannot be made a party, the court shall determine whether in equity and good conscience the action should proceed ... or should be dismissed without prejudice..."
   Reading: "(i) or (ii)" is an alternative, both joined with the claimed interest. -/
def courtAction (c : Case) : Outcome :=
  let meets := c.completeReliefImpossible ||
    (c.claimsInterest && (c.mayImpairInterest || c.riskInconsistentObligations))
  if !meets || c.alreadyJoined then Outcome.notRequired
  else if c.subjectToService && c.joinderKeepsJurisdiction then Outcome.orderJoinder
  else Outcome.courtDecidesProceedOrDismiss

#guard courtAction {} == Outcome.notRequired
#guard courtAction { completeReliefImpossible := true } == Outcome.orderJoinder
#guard courtAction { claimsInterest := true, mayImpairInterest := true } == Outcome.orderJoinder
#guard courtAction { claimsInterest := true, riskInconsistentObligations := true } == Outcome.orderJoinder
#guard courtAction { claimsInterest := true } == Outcome.notRequired
#guard courtAction { mayImpairInterest := true } == Outcome.notRequired
#guard courtAction { completeReliefImpossible := true, alreadyJoined := true } == Outcome.notRequired
#guard courtAction { completeReliefImpossible := true, subjectToService := false } == Outcome.courtDecidesProceedOrDismiss
#guard courtAction { completeReliefImpossible := true, joinderKeepsJurisdiction := false } == Outcome.courtDecidesProceedOrDismiss
#guard courtAction { subjectToService := false } == Outcome.notRequired

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no ground (P01): neither (1) nor (2)
#guard (courtAction ({} : Case) == Outcome.notRequired)

-- complete relief impossible (P01 P02): ground (1)
#guard (courtAction ({completeReliefImpossible := true} : Case) == Outcome.orderJoinder)

-- interest may be impaired (P01 P02): ground (2)(i)
#guard (courtAction ({claimsInterest := true, mayImpairInterest := true} : Case) == Outcome.orderJoinder)

-- risk of inconsistent obligations (P01 P02): ground (2)(ii)
#guard (courtAction ({claimsInterest := true, riskInconsistentObligations := true} : Case) == Outcome.orderJoinder)

-- claims interest only (P01): needs (i) or (ii)
#guard (courtAction ({claimsInterest := true} : Case) == Outcome.notRequired)

-- impairment without claimed interest (P01): (2) requires a claimed interest
#guard (courtAction ({mayImpairInterest := true, riskInconsistentObligations := true} : Case) == Outcome.notRequired)

-- already joined (P02): already a party
#guard (courtAction ({completeReliefImpossible := true, alreadyJoined := true} : Case) == Outcome.notRequired)

-- not subject to service, ground (1) (P03): cannot be made a party
#guard (courtAction ({subjectToService := false, completeReliefImpossible := true} : Case) == Outcome.courtDecidesProceedOrDismiss)

-- joinder defeats jurisdiction, ground (2) (P03): cannot be made a party
#guard (courtAction ({joinderKeepsJurisdiction := false, claimsInterest := true, mayImpairInterest := true} : Case) == Outcome.courtDecidesProceedOrDismiss)

-- not subject to service, no ground (P01 P03): not a person described in (1) or (2)
#guard (courtAction ({subjectToService := false} : Case) == Outcome.notRequired)

-- jurisdiction fails, claims interest only (P01 P03): not described in (2)
#guard (courtAction ({joinderKeepsJurisdiction := false, claimsInterest := true} : Case) == Outcome.notRequired)

-- both grounds (P01 P02): joinder ordered
#guard (courtAction ({completeReliefImpossible := true, claimsInterest := true, mayImpairInterest := true, riskInconsistentObligations := true} : Case) == Outcome.orderJoinder)

end CaliforniaLaw.CCP.S389
