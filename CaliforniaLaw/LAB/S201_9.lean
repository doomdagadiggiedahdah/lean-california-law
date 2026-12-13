/-!
# Labor Code § 201.9

Status: **passed**

## The law

Stats. 2006, Ch. 685, Sec. 1 (SB 1719, 2005-06 session). In force from 2007-01-01.

**P01** Notwithstanding subdivision (a) of Section 201, if employees are employed at a venue that hosts live theatrical or concert events and are enrolled in and routinely dispatched to employment through a hiring hall or other system of regular short-term employment established in accordance with a bona fide collective bargaining agreement, these employees and their employers may establish by express terms in their collective bargaining agreement the time limits for payment of wages to an employee who is discharged or laid off.
-/

/-!
## Choices made where the text is open

- Does "established in accordance with a bona fide collective bargaining agreement" apply only to "other system" or also to the "hiring hall"? I applied it to either (as in the header).
- Must the same collective bargaining agreement both establish the hiring system and set the time limits? I treat them as separate facts.
- "may establish" is permissive; the rule only says the CBA limits may apply, not what they are or whether other law limits them.
-/

/-!
## Points a checker marked as unclear or missing

- 'may establish' is modeled as 'the CBA time limits apply' only when the CBA actually has express terms; that is a fair reading of the permission.
- 'established in accordance with a bona fide CBA' is attached to the hiring hall/system; the code requires it as one conjunct, which matches either attachment in practice.
-/

namespace CaliforniaLaw.LAB.S201_9

/-- How the employment ended (P01). -/
inductive Separation where
  | discharged
  | laidOff
  /-- Any other ending, such as quitting. -/
  | other
  deriving DecidableEq, Repr

structure Case where
  /-- True if the employees are employed at a venue that hosts live theatrical or concert events (P01). -/
  liveEventVenue : Bool := false
  /-- True if the employees are enrolled in a hiring hall or other system of regular short-term employment (P01). -/
  enrolledInHiringHall : Bool := false
  /-- True if the employees are routinely dispatched to employment through that system (P01). -/
  routinelyDispatched : Bool := false
  /-- True if that system was established in accordance with a bona fide collective bargaining agreement (P01). -/
  systemUnderBonaFideCBA : Bool := false
  /-- True if the collective bargaining agreement sets time limits for payment of wages by express terms (P01). -/
  cbaExpressTimeLimits : Bool := false
  /-- How the employee's employment ended (P01). -/
  separation : Separation := Separation.other
  deriving DecidableEq, Repr

/-- True if the time limits for final payment of wages in the collective bargaining agreement may apply instead of Section 201(a) (P01). Does not say what the time limits are. -/
-- "Notwithstanding subdivision (a) of Section 201, if employees are employed at a venue that hosts
-- live theatrical or concert events and are enrolled in and routinely dispatched to employment
-- through a hiring hall or other system of regular short-term employment established in accordance
-- with a bona fide collective bargaining agreement, these employees and their employers may
-- establish by express terms in their collective bargaining agreement the time limits for payment
-- of wages to an employee who is discharged or laid off."
-- All conditions are joined by "and"; the separation must be a discharge or a layoff.
-- Reading: "established in accordance with a bona fide CBA" applies to the hiring hall or system.
def cbaTimeLimitsApply (c : Case) : Bool :=
  c.liveEventVenue && c.enrolledInHiringHall && c.routinelyDispatched
    && c.systemUnderBonaFideCBA && c.cbaExpressTimeLimits
    && (c.separation == Separation.discharged || c.separation == Separation.laidOff)

#guard cbaTimeLimitsApply { liveEventVenue := true, enrolledInHiringHall := true, routinelyDispatched := true, systemUnderBonaFideCBA := true, cbaExpressTimeLimits := true, separation := Separation.discharged } = true
#guard cbaTimeLimitsApply { liveEventVenue := true, enrolledInHiringHall := true, routinelyDispatched := true, systemUnderBonaFideCBA := true, cbaExpressTimeLimits := true, separation := Separation.laidOff } = true
#guard cbaTimeLimitsApply { liveEventVenue := true, enrolledInHiringHall := true, routinelyDispatched := true, systemUnderBonaFideCBA := true, cbaExpressTimeLimits := true, separation := Separation.other } = false
#guard cbaTimeLimitsApply { liveEventVenue := false, enrolledInHiringHall := true, routinelyDispatched := true, systemUnderBonaFideCBA := true, cbaExpressTimeLimits := true, separation := Separation.discharged } = false
#guard cbaTimeLimitsApply { liveEventVenue := true, enrolledInHiringHall := false, routinelyDispatched := true, systemUnderBonaFideCBA := true, cbaExpressTimeLimits := true, separation := Separation.discharged } = false
#guard cbaTimeLimitsApply { liveEventVenue := true, enrolledInHiringHall := true, routinelyDispatched := false, systemUnderBonaFideCBA := true, cbaExpressTimeLimits := true, separation := Separation.discharged } = false
#guard cbaTimeLimitsApply { liveEventVenue := true, enrolledInHiringHall := true, routinelyDispatched := true, systemUnderBonaFideCBA := false, cbaExpressTimeLimits := true, separation := Separation.discharged } = false
#guard cbaTimeLimitsApply { liveEventVenue := true, enrolledInHiringHall := true, routinelyDispatched := true, systemUnderBonaFideCBA := true, cbaExpressTimeLimits := false, separation := Separation.discharged } = false
#guard cbaTimeLimitsApply {} = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all met, discharged (P01): every condition met; discharged
#guard (cbaTimeLimitsApply {liveEventVenue := true, enrolledInHiringHall := true, routinelyDispatched := true, systemUnderBonaFideCBA := true, cbaExpressTimeLimits := true, separation := Separation.discharged} == true)

-- all met, laid off (P01): every condition met; laid off
#guard (cbaTimeLimitsApply {liveEventVenue := true, enrolledInHiringHall := true, routinelyDispatched := true, systemUnderBonaFideCBA := true, cbaExpressTimeLimits := true, separation := Separation.laidOff} == true)

-- all met, quit (P01): only discharged or laid off employees
#guard (cbaTimeLimitsApply {liveEventVenue := true, enrolledInHiringHall := true, routinelyDispatched := true, systemUnderBonaFideCBA := true, cbaExpressTimeLimits := true, separation := Separation.other} == false)

-- not a live event venue (P01): venue must host live theatrical or concert events
#guard (cbaTimeLimitsApply {liveEventVenue := false, enrolledInHiringHall := true, routinelyDispatched := true, systemUnderBonaFideCBA := true, cbaExpressTimeLimits := true, separation := Separation.discharged} == false)

-- not enrolled (P01): must be enrolled
#guard (cbaTimeLimitsApply {liveEventVenue := true, enrolledInHiringHall := false, routinelyDispatched := true, systemUnderBonaFideCBA := true, cbaExpressTimeLimits := true, separation := Separation.discharged} == false)

-- not routinely dispatched (P01): must be routinely dispatched
#guard (cbaTimeLimitsApply {liveEventVenue := true, enrolledInHiringHall := true, routinelyDispatched := false, systemUnderBonaFideCBA := true, cbaExpressTimeLimits := true, separation := Separation.laidOff} == false)

-- system not under bona fide CBA (P01): system must be established per bona fide CBA
#guard (cbaTimeLimitsApply {liveEventVenue := true, enrolledInHiringHall := true, routinelyDispatched := true, systemUnderBonaFideCBA := false, cbaExpressTimeLimits := true, separation := Separation.laidOff} == false)

-- no express time limits, discharged (P01): limits must be set by express terms
#guard (cbaTimeLimitsApply {liveEventVenue := true, enrolledInHiringHall := true, routinelyDispatched := true, systemUnderBonaFideCBA := true, cbaExpressTimeLimits := false, separation := Separation.discharged} == false)

-- no express time limits, laid off (P01): limits must be set by express terms
#guard (cbaTimeLimitsApply {liveEventVenue := true, enrolledInHiringHall := true, routinelyDispatched := true, systemUnderBonaFideCBA := true, cbaExpressTimeLimits := false, separation := Separation.laidOff} == false)

-- nothing met (P01): no condition met
#guard (cbaTimeLimitsApply {} == false)

-- no venue and quit (P01): two conditions fail
#guard (cbaTimeLimitsApply {liveEventVenue := false, enrolledInHiringHall := true, routinelyDispatched := true, systemUnderBonaFideCBA := true, cbaExpressTimeLimits := true, separation := Separation.other} == false)

-- only discharged (P01): separation alone is not enough
#guard (cbaTimeLimitsApply {separation := Separation.discharged} == false)

end CaliforniaLaw.LAB.S201_9
