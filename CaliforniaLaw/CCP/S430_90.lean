/-!
# Code of Civil Procedure § 430.90

Status: **passed**

## The law

Stats. 1995, Ch. 796, Sec. 5 (SB 45, 1995-96 session). In force from 1996-01-01.

**P01** (a) Where the defendant has removed a civil action to federal court without filing a response in the original court and the case is later remanded for improper removal, the time to respond shall be as follows:

**P02** (1) If the defendant has not generally appeared in either the original or federal court, then 30 days from the day the original court receives the case on remand to move to dismiss the action pursuant to Section 583.250 or to move to quash service of summons or to stay
or dismiss the action pursuant to Section 418.10, if the court has not ruled on a similar motion filed by the defendant prior to the removal of the action to federal court.

**P03** (2) If the defendant has not filed an answer in the original court, then 30 days from the day the original court receives the case on remand to do any of the following:

**P04** (A) Answer the complaint.

**P05** (B) Demur or move to strike all or a portion of the complaint if: (i) an answer was not filed in the federal court, and (ii) a demurrer or motion to strike raising the same or similar issues was not filed and ruled upon by the original court prior to the removal of the action to federal court or was not filed and ruled upon in federal court prior to the remand.

**P06** If the demurrer or motion to strike is denied by the court, the defendant shall have 30 days to
answer the complaint unless an answer was filed with the demurrer or motion to strike.

**P07** (b) For the purposes of this section, time shall be calculated from the date of the original court’s receipt of the order of remand.
-/

/-!
## Choices made where the text is open

- P05 (ii) says a similar demurrer was "not filed and ruled upon" in the original court "or" "not filed and ruled upon in federal court". I read it as: no similar demurrer or motion has been filed and ruled upon in either court (the header's single flag). If only one court had ruled, is the demurrer still available?
- P06 gives 30 days "to answer" after denial. I returned 30 whenever the demurrer or motion to strike was denied and no answer was filed with it. I did not check that the demurrer was one that this section allowed in the first place.
- P05 (B) sits under P03's lead-in "if the defendant has not filed an answer in the original court". I applied that condition to the demurrer rule as well.
- A defendant who has generally appeared still gets the answer time (P03) but not the motion-to-quash time (P02). That is the plain text.
- P06 says 30 days "to answer" after denial. I did not model the date from which they run. The header says "from the denial".
- Whether P06's 30 days to answer after denial is counted from the denial or (per P07) from receipt of the remand order.
- Whether P06 applies when the P01 preconditions (removal without response, remand for improper removal) are not met.
- Whether filing an answer in the original court (inconsistent with "without filing a response") should also cut off the P02 motion time when the general-appearance flag is false.
-/

/-!
## Points a checker marked as unclear or missing

- P05(ii) — the 'or' between 'not filed and ruled upon by the original court' and 'not filed and ruled upon in federal court' is collapsed into one flag, so a ruling by either court bars a new demurrer. That is the natural reading. The literal 'or' would only require one of the two to be missing.
- P06 — the code gives 30 days to answer after a denial without checking P03's 'no answer in the original court' condition. This is fair, because P06 is a separate sentence.
- P06's 30 days has no starting point stated in the text, and P07's remand-receipt date is a doubtful anchor for it. The code returns only a count of days.
-/

namespace CaliforniaLaw.CCP.S430_90

/-- Facts about a civil action removed to federal court and remanded (CCP 430.90). -/
structure Case where
  /-- The defendant removed the action to federal court without filing a response in the original court (P01). -/
  removedWithoutResponse : Bool := false
  /-- The case was remanded for improper removal (P01). -/
  remandedForImproperRemoval : Bool := false
  /-- The defendant has generally appeared in either the original or the federal court (P02). -/
  generallyAppeared : Bool := false
  /-- The court ruled on a similar motion (dismiss under 583.250 or quash/stay/dismiss under 418.10) filed by the defendant before removal (P02). -/
  similarMotionRuledBeforeRemoval : Bool := false
  /-- The defendant has filed an answer in the original court (P03). -/
  answerFiledInOriginalCourt : Bool := false
  /-- An answer was filed in the federal court (P05). -/
  answerFiledInFederalCourt : Bool := false
  /-- A demurrer or motion to strike raising the same or similar issues was filed and ruled upon in the original court before removal, or in federal court before remand (P05). -/
  similarDemurrerRuledOn : Bool := false
  /-- The defendant's demurrer or motion to strike was denied by the court after remand (P06). -/
  demurrerOrStrikeDenied : Bool := false
  /-- An answer was filed together with the demurrer or motion to strike (P06). -/
  answerFiledWithDemurrer : Bool := false
  deriving DecidableEq, Repr

-- Helper: the opening condition of subdivision (a).
-- "Where the defendant has removed a civil action to federal court without filing a response in the
-- original court and the case is later remanded for improper removal, the time to respond shall be as follows:"
def remandApplies (c : Case) : Bool :=
  c.removedWithoutResponse && c.remandedForImproperRemoval

/-- Days, counted from the date the original court receives the remand order (P07), to move to dismiss under 583.250 or to quash service or stay or dismiss under 418.10; none if this section gives no such time (P02). -/
-- P02: "If the defendant has not generally appeared in either the original or federal court, then 30
-- days from the day the original court receives the case on remand to move to dismiss ... or to
-- move to quash service of summons or to stay or dismiss ..., if the court has not ruled on a
-- similar motion filed by the defendant prior to the removal."
def motionToDismissOrQuashDays (c : Case) : Option Nat :=
  if remandApplies c && !c.generallyAppeared && !c.similarMotionRuledBeforeRemoval then some 30 else none

/-- Days from the date the original court receives the remand order to answer the complaint; none if this section gives no such time (P03, P04). -/
-- P03/P04: "If the defendant has not filed an answer in the original court, then 30 days from the
-- day the original court receives the case on remand to ... (A) Answer the complaint."
def answerDays (c : Case) : Option Nat :=
  if remandApplies c && !c.answerFiledInOriginalCourt then some 30 else none

/-- Days from the date the original court receives the remand order to demur or move to strike; none if this section gives no such time (P05). -/
-- P05: "(B) Demur or move to strike all or a portion of the complaint if: (i) an answer was not
-- filed in the federal court, and (ii) a demurrer or motion to strike raising the same or similar
-- issues was not filed and ruled upon by the original court prior to the removal ... or was not
-- filed and ruled upon in federal court prior to the remand."
-- Reading of (ii): neither court has already ruled on a similar demurrer/motion (header's single flag).
def demurOrStrikeDays (c : Case) : Option Nat :=
  if remandApplies c && !c.answerFiledInOriginalCourt && !c.answerFiledInFederalCourt
      && !c.similarDemurrerRuledOn then some 30 else none

/-- Days from the denial of a demurrer or motion to strike to answer; none if the section gives no such time (for example, an answer was filed with it) (P06). -/
-- P06: "If the demurrer or motion to strike is denied by the court, the defendant shall have 30
-- days to answer the complaint unless an answer was filed with the demurrer or motion to strike."
def answerAfterDenialDays (c : Case) : Option Nat :=
  if remandApplies c && c.demurrerOrStrikeDenied && !c.answerFiledWithDemurrer then some 30 else none

/-- Test base: removed and remanded. -/
def remandBase : Case := { removedWithoutResponse := true, remandedForImproperRemoval := true }

#guard motionToDismissOrQuashDays remandBase == some 30
#guard motionToDismissOrQuashDays { remandBase with generallyAppeared := true } == none
#guard motionToDismissOrQuashDays { remandBase with similarMotionRuledBeforeRemoval := true } == none
#guard motionToDismissOrQuashDays { remandBase with remandedForImproperRemoval := false } == none
#guard motionToDismissOrQuashDays { remandBase with removedWithoutResponse := false } == none
#guard answerDays remandBase == some 30
#guard answerDays { remandBase with answerFiledInOriginalCourt := true } == none
#guard answerDays { remandBase with generallyAppeared := true } == some 30
#guard answerDays {} == none
#guard demurOrStrikeDays remandBase == some 30
#guard demurOrStrikeDays { remandBase with answerFiledInFederalCourt := true } == none
#guard demurOrStrikeDays { remandBase with similarDemurrerRuledOn := true } == none
#guard demurOrStrikeDays { remandBase with answerFiledInOriginalCourt := true } == none
#guard answerAfterDenialDays { remandBase with demurrerOrStrikeDenied := true } == some 30
#guard answerAfterDenialDays { remandBase with demurrerOrStrikeDenied := true, answerFiledWithDemurrer := true } == none
#guard answerAfterDenialDays remandBase == none

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- motion time, no appearance (P01 P02 P07): 30 days from receipt on remand
#guard (motionToDismissOrQuashDays {removedWithoutResponse := true, remandedForImproperRemoval := true} == some 30)

-- motion time, generally appeared (P02): only if defendant has not generally appeared
#guard (motionToDismissOrQuashDays {removedWithoutResponse := true, remandedForImproperRemoval := true, generallyAppeared := true} == (none : Option Nat))

-- motion time, similar motion already ruled (P02): only if court has not ruled on similar motion
#guard (motionToDismissOrQuashDays {removedWithoutResponse := true, remandedForImproperRemoval := true, similarMotionRuledBeforeRemoval := true} == (none : Option Nat))

-- motion time, not remanded for improper removal (P01): section applies only on remand for improper removal
#guard (motionToDismissOrQuashDays {removedWithoutResponse := true} == (none : Option Nat))

-- motion time, responded before removal (P01): section requires removal without filing a response
#guard (motionToDismissOrQuashDays {remandedForImproperRemoval := true} == (none : Option Nat))

-- answer time, basic (P03 P04): no answer in original court: 30 days to answer
#guard (answerDays {removedWithoutResponse := true, remandedForImproperRemoval := true} == some 30)

-- answer time, answer filed in original court (P03): (2) only if no answer filed in original court
#guard (answerDays {removedWithoutResponse := true, remandedForImproperRemoval := true, answerFiledInOriginalCourt := true} == (none : Option Nat))

-- answer time, generally appeared (P03 P04): general appearance does not affect (2)
#guard (answerDays {removedWithoutResponse := true, remandedForImproperRemoval := true, generallyAppeared := true} == some 30)

-- answer time, answer in federal court (P03 P04): (A) depends only on original court answer
#guard (answerDays {removedWithoutResponse := true, remandedForImproperRemoval := true, answerFiledInFederalCourt := true} == some 30)

-- answer time, not removed without response (P01): precondition of (a) fails
#guard (answerDays {remandedForImproperRemoval := true} == (none : Option Nat))

-- demur time, basic (P03 P05): no answers and no prior similar ruling
#guard (demurOrStrikeDays {removedWithoutResponse := true, remandedForImproperRemoval := true} == some 30)

-- demur time, answer in federal court (P05): condition (i)
#guard (demurOrStrikeDays {removedWithoutResponse := true, remandedForImproperRemoval := true, answerFiledInFederalCourt := true} == (none : Option Nat))

-- demur time, similar demurrer ruled on (P05): condition (ii)
#guard (demurOrStrikeDays {removedWithoutResponse := true, remandedForImproperRemoval := true, similarDemurrerRuledOn := true} == (none : Option Nat))

-- demur time, answer in original court (P03 P05): (2) requires no answer in original court
#guard (demurOrStrikeDays {removedWithoutResponse := true, remandedForImproperRemoval := true, answerFiledInOriginalCourt := true} == (none : Option Nat))

-- demur time, generally appeared (P05): general appearance not a condition of (B)
#guard (demurOrStrikeDays {removedWithoutResponse := true, remandedForImproperRemoval := true, generallyAppeared := true} == some 30)

-- demur time, not remanded (P01): precondition fails
#guard (demurOrStrikeDays {removedWithoutResponse := true} == (none : Option Nat))

-- answer after denial (P06): 30 days to answer after denial
#guard (answerAfterDenialDays {removedWithoutResponse := true, remandedForImproperRemoval := true, demurrerOrStrikeDenied := true} == some 30)

-- answer after denial, answer filed with demurrer (P06): unless an answer was filed with it
#guard (answerAfterDenialDays {removedWithoutResponse := true, remandedForImproperRemoval := true, demurrerOrStrikeDenied := true, answerFiledWithDemurrer := true} == (none : Option Nat))

-- no denial (P06): time only arises on denial
#guard (answerAfterDenialDays {removedWithoutResponse := true, remandedForImproperRemoval := true} == (none : Option Nat))

end CaliforniaLaw.CCP.S430_90
