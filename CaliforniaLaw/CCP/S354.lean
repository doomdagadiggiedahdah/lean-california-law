/-!
# Code of Civil Procedure § 354

Status: **passed**

## The law

Stats. 1943, Ch. 151. In force from between 1943-01-01 and 1945-01-01 (exact day not in files).

**P01** When a person is, by reason of the existence of a state of war, under a disability to commence an action, the time of the continuance of such disability is not part of the period limited for the commencement of the action whether such cause of action shall have accrued prior to or during the period of such disability.
-/

/-!
## Choices made where the text is open

- What counts as a "state of war" and as a "disability to commence an action" is left to a court. I take both as the single header fact disabledByWar.
-/

/-!
## Points a checker marked as unclear or missing

- The facts cannot say when the war disability falls relative to the end of the ordinary limitation period. A disability that starts only after the period has already run is not 'part of the period limited', so it should not extend the deadline. The code still adds all disability days after accrual. Because the same input also describes a disability that starts at accrual, this cannot be shown as a counterexample.
-/

namespace CaliforniaLaw.CCP.S354

/-- A person's cause of action and any war-related disability. -/
structure Case where
  /-- Because of the existence of a state of war the person is under a disability to commence the action (P01). -/
  disabledByWar : Bool := false
  /-- Number of days of the war-related disability that fall on or after the day the cause of action accrued. If the cause accrued before the disability began, this is the whole length of the disability; if it accrued during the disability, count only the days from accrual to the end of the disability; days before accrual are NOT counted (P01). -/
  disabilityDaysAfterAccrual : Nat := 0
  /-- The ordinary limitation period for commencing the action, in days, counted from accrual (P01). -/
  limitationPeriodDays : Nat := 0
  deriving DecidableEq, Repr

/-- Number of days of the disability that are not part of the limitation period: the days of war disability on or after accrual, or 0 if the person is not under a war disability. Does NOT cover other tolling statutes. -/
/-
"When a person is, by reason of the existence of a state of war, under a disability to commence an
action, the time of the continuance of such disability is not part of the period limited for the
commencement of the action whether such cause of action shall have accrued prior to or during the
period of such disability."
-/
def excludedDays (c : Case) : Nat :=
  if c.disabledByWar then c.disabilityDaysAfterAccrual else 0

/-- Total days from accrual within which to commence the action: the ordinary limitation period plus the excluded days. -/
/-
The excluded time is "not part of the period limited", so it is added to the ordinary period.
-/
def totalDaysToCommence (c : Case) : Nat :=
  c.limitationPeriodDays + excludedDays c

#guard excludedDays {} = 0
#guard excludedDays { disabledByWar := true, disabilityDaysAfterAccrual := 100 } = 100
#guard excludedDays { disabledByWar := false, disabilityDaysAfterAccrual := 100 } = 0
#guard excludedDays { disabledByWar := true, disabilityDaysAfterAccrual := 0 } = 0
#guard totalDaysToCommence { limitationPeriodDays := 365 } = 365
#guard totalDaysToCommence { disabledByWar := true, disabilityDaysAfterAccrual := 100, limitationPeriodDays := 365 } = 465
#guard totalDaysToCommence { disabledByWar := false, disabilityDaysAfterAccrual := 100, limitationPeriodDays := 365 } = 365
#guard totalDaysToCommence { disabledByWar := true, disabilityDaysAfterAccrual := 1, limitationPeriodDays := 0 } = 1
#guard totalDaysToCommence {} = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- war disability 100 days (P01): disability time not counted
#guard (excludedDays {disabledByWar := true, disabilityDaysAfterAccrual := 100, limitationPeriodDays := 365} == 100)

-- total with disability (P01): 365+100
#guard (totalDaysToCommence {disabledByWar := true, disabilityDaysAfterAccrual := 100, limitationPeriodDays := 365} == 465)

-- no war disability (P01): not disabled by war
#guard (excludedDays {disabledByWar := false, disabilityDaysAfterAccrual := 100, limitationPeriodDays := 365} == 0)

-- total without disability (P01): ordinary period
#guard (totalDaysToCommence {disabledByWar := false, disabilityDaysAfterAccrual := 100, limitationPeriodDays := 365} == 365)

-- disabled zero days (P01): nothing to exclude
#guard (excludedDays {disabledByWar := true, disabilityDaysAfterAccrual := 0, limitationPeriodDays := 730} == 0 && totalDaysToCommence {disabledByWar := true, disabilityDaysAfterAccrual := 0, limitationPeriodDays := 730} == 730)

-- one day disability (P01): 730+1
#guard (totalDaysToCommence {disabledByWar := true, disabilityDaysAfterAccrual := 1, limitationPeriodDays := 730} == 731)

-- long disability exceeds period (P01): 365+1500, no cap
#guard (totalDaysToCommence {disabledByWar := true, disabilityDaysAfterAccrual := 1500, limitationPeriodDays := 365} == 1865)

-- long disability excluded (P01): whole continuance
#guard (excludedDays {disabledByWar := true, disabilityDaysAfterAccrual := 1500, limitationPeriodDays := 365} == 1500)

-- zero period with disability (P01): 0+50
#guard (totalDaysToCommence {disabledByWar := true, disabilityDaysAfterAccrual := 50} == 50)

-- all zero (P01): nothing
#guard (totalDaysToCommence {} == 0 && excludedDays {} == 0)

-- not disabled, big days ignored (P01): no war disability
#guard (totalDaysToCommence {disabledByWar := false, disabilityDaysAfterAccrual := 1500, limitationPeriodDays := 1095} == 1095)

-- 180 + 90 (P01): 180+90
#guard (totalDaysToCommence {disabledByWar := true, disabilityDaysAfterAccrual := 90, limitationPeriodDays := 180} == 270)

end CaliforniaLaw.CCP.S354
