/-!
# Vehicle Code § 22400

Status: **passed**

## The law

Stats. 1979, Ch. 364. In force from between 1979-01-01 and 1981-01-01 (exact day not in files).

**P01** (a) No person shall drive upon a highway at such a slow speed as to impede or block the normal and reasonable movement of traffic unless the reduced speed is necessary for safe operation, because of a grade, or in compliance with law.

**P02** No person shall bring a vehicle to a complete stop upon a highway so as to impede or block the normal and reasonable movement of traffic unless the stop is necessary for safe operation or in compliance with law.

**P03** (b) Whenever the Department of Transportation determines on the basis of an engineering and traffic survey
that slow speeds on any part of a state highway consistently impede the normal and reasonable movement of traffic, the department may determine and declare a minimum speed limit below which no person shall drive a vehicle, except when necessary for safe operation or in compliance with law, when appropriate signs giving notice thereof are erected along the part of the highway for which a minimum speed limit is established.

**P04** Subdivision (b) of this section shall apply only to vehicles subject to registration.
-/

/-!
## Choices made where the text is open

- Subdivision (b) forbids "drive" below the minimum speed. I apply it only to slow driving, not to a complete stop (a stop is handled by (a)). Please confirm.
- The "because of a grade" exception appears only in the driving sentence of (a); I do not apply it to the stop sentence or to (b).
- "Normal and reasonable movement of traffic" and "necessary for safe operation" are left to the court; they come in as yes/no facts.
- The header gives only a range for the in-force date (1979-1981); the exact date is not known.
- Subdivision (b) is applied only if the part of state highway has both a declared minimum and signs; the header folds the survey finding into the same flag.
- A complete stop (speed 0) on a part of highway with a posted minimum speed, without impeding traffic: unclear whether stopping is "driving" below the minimum under (b).
-/

/-!
## Points a checker marked as unclear or missing

- The code treats a complete stop as outside subdivision (b) ('below which no person shall drive'). A stop is arguably not driving at a speed, so this is a fair reading; stops are handled by (a) P02.
- P03's requirements (a state highway, an engineering and traffic survey, and signs) are folded into the single fact minimumLimitPostedWithSigns.
-/

namespace CaliforniaLaw.VEH.S22400

/-- What the driver did (P01, P02). -/
inductive Conduct where
  /-- Drove at a slow speed (P01). -/
  | slowDriving
  /-- Brought the vehicle to a complete stop on a highway (P02). -/
  | completeStop
  deriving DecidableEq, Repr

/-- A driving incident on a highway. -/
structure Case where
  /-- The conduct (P01, P02). -/
  conduct : Conduct := .slowDriving
  /-- The conduct impeded or blocked the normal and reasonable movement of traffic (P01, P02). -/
  impedesTraffic : Bool := false
  /-- The slow speed or stop was necessary for safe operation (P01, P02). -/
  necessaryForSafeOperation : Bool := false
  /-- The slow speed was because of a grade (P01). Applies to slow driving only. -/
  becauseOfGrade : Bool := false
  /-- The slow speed or stop was in compliance with law (P01, P02). -/
  inComplianceWithLaw : Bool := false
  /-- The part of state highway has a Department of Transportation declared minimum speed limit (based on an engineering and traffic survey) with signs erected giving notice (P03). -/
  minimumLimitPostedWithSigns : Bool := false
  /-- The declared minimum speed in miles per hour (P03). 0 if none. -/
  minimumSpeedMph : Nat := 0
  /-- The driver's actual speed in miles per hour. -/
  actualSpeedMph : Nat := 0
  /-- The vehicle is subject to registration (P04). -/
  vehicleRegistrable : Bool := true
  deriving DecidableEq, Repr

/-- Helper: violation of subdivision (a) (impeding). -/
/- (a) "No person shall drive upon a highway at such a slow speed as to impede or block the normal
   and reasonable movement of traffic unless the reduced speed is necessary for safe operation,
   because of a grade, or in compliance with law. No person shall bring a vehicle to a complete
   stop upon a highway so as to impede or block ... unless the stop is necessary for safe
   operation or in compliance with law."
   The grade exception is only in the driving sentence, not the stop sentence. -/
def violatesA (c : Case) : Bool :=
  c.impedesTraffic && !c.necessaryForSafeOperation && !c.inComplianceWithLaw &&
    (match c.conduct with
     | Conduct.slowDriving => !c.becauseOfGrade
     | Conduct.completeStop => true)

/-- Helper: violation of subdivision (b) (posted minimum speed). -/
/- (b) "...a minimum speed limit below which no person shall drive a vehicle, except when
   necessary for safe operation or in compliance with law, when appropriate signs ... are erected
   ... Subdivision (b) shall apply only to vehicles subject to registration."
   No grade exception in (b). Read as applying to driving (slowDriving), not a complete stop. -/
def violatesB (c : Case) : Bool :=
  c.minimumLimitPostedWithSigns && c.vehicleRegistrable &&
    decide (c.actualSpeedMph < c.minimumSpeedMph) &&
    !c.necessaryForSafeOperation && !c.inComplianceWithLaw &&
    (match c.conduct with
     | Conduct.slowDriving => true
     | Conduct.completeStop => false)

/-- Whether the driver violated this section (1 = violated, 0 = not). Covers (a) impeding and (b) posted minimum speed; does NOT cover penalties. -/
/- Violation of either (a) or (b). -/
def violates (c : Case) : Nat :=
  if violatesA c || violatesB c then 1 else 0

#guard violates ({ impedesTraffic := true } : Case) == 1
#guard violates ({ impedesTraffic := false } : Case) == 0
#guard violates ({ impedesTraffic := true, becauseOfGrade := true } : Case) == 0
#guard violates ({ impedesTraffic := true, necessaryForSafeOperation := true } : Case) == 0
#guard violates ({ impedesTraffic := true, inComplianceWithLaw := true } : Case) == 0
#guard violates ({ conduct := Conduct.completeStop, impedesTraffic := true } : Case) == 1
#guard violates ({ conduct := Conduct.completeStop, impedesTraffic := true, becauseOfGrade := true } : Case) == 1
#guard violates ({ conduct := Conduct.completeStop, impedesTraffic := true, inComplianceWithLaw := true } : Case) == 0
#guard violates ({ minimumLimitPostedWithSigns := true, minimumSpeedMph := 40, actualSpeedMph := 39 } : Case) == 1
#guard violates ({ minimumLimitPostedWithSigns := true, minimumSpeedMph := 40, actualSpeedMph := 40 } : Case) == 0
#guard violates ({ minimumLimitPostedWithSigns := true, minimumSpeedMph := 40, actualSpeedMph := 39, vehicleRegistrable := false } : Case) == 0
#guard violates ({ minimumLimitPostedWithSigns := false, minimumSpeedMph := 40, actualSpeedMph := 39 } : Case) == 0
#guard violates ({ minimumLimitPostedWithSigns := true, minimumSpeedMph := 40, actualSpeedMph := 39, becauseOfGrade := true } : Case) == 1
#guard violates ({ minimumLimitPostedWithSigns := true, minimumSpeedMph := 40, actualSpeedMph := 39, necessaryForSafeOperation := true } : Case) == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- slow, impeding, no excuse (P01): impeding slow driving
#guard (violates {conduct := .slowDriving, impedesTraffic := true} == 1)

-- slow, not impeding (P01): must impede
#guard (violates {conduct := .slowDriving, impedesTraffic := false} == 0)

-- slow, impeding, safe operation (P01): safe operation exception
#guard (violates {conduct := .slowDriving, impedesTraffic := true, necessaryForSafeOperation := true} == 0)

-- slow, impeding, grade (P01): grade exception
#guard (violates {conduct := .slowDriving, impedesTraffic := true, becauseOfGrade := true} == 0)

-- slow, impeding, compliance with law (P01): compliance exception
#guard (violates {conduct := .slowDriving, impedesTraffic := true, inComplianceWithLaw := true} == 0)

-- stop, impeding, no excuse (P02): impeding stop
#guard (violates {conduct := .completeStop, impedesTraffic := true} == 1)

-- stop, impeding, grade (P02): grade is not an exception for stops
#guard (violates {conduct := .completeStop, impedesTraffic := true, becauseOfGrade := true} == 1)

-- stop, impeding, safe operation (P02): safe operation exception
#guard (violates {conduct := .completeStop, impedesTraffic := true, necessaryForSafeOperation := true} == 0)

-- stop, impeding, compliance (P02): compliance exception
#guard (violates {conduct := .completeStop, impedesTraffic := true, inComplianceWithLaw := true} == 0)

-- stop, not impeding (P02): must impede
#guard (violates {conduct := .completeStop} == 0)

-- unregistrable vehicle impeding (P01 P04): P04 limits only subdivision (b)
#guard (violates {conduct := .slowDriving, impedesTraffic := true, vehicleRegistrable := false} == 1)

-- posted min 45, speed 44 (P03): below posted minimum
#guard (violates {conduct := .slowDriving, minimumLimitPostedWithSigns := true, minimumSpeedMph := 45, actualSpeedMph := 44} == 1)

-- posted min 45, speed 45 (P03): not below the minimum
#guard (violates {conduct := .slowDriving, minimumLimitPostedWithSigns := true, minimumSpeedMph := 45, actualSpeedMph := 45} == 0)

-- posted min 45, speed 46 (P03): above the minimum
#guard (violates {conduct := .slowDriving, minimumLimitPostedWithSigns := true, minimumSpeedMph := 45, actualSpeedMph := 46} == 0)

-- below minimum, vehicle not registrable (P03 P04): (b) only applies to vehicles subject to registration
#guard (violates {conduct := .slowDriving, minimumLimitPostedWithSigns := true, minimumSpeedMph := 45, actualSpeedMph := 44, vehicleRegistrable := false} == 0)

-- below minimum, safe operation (P03): exception
#guard (violates {conduct := .slowDriving, minimumLimitPostedWithSigns := true, minimumSpeedMph := 45, actualSpeedMph := 44, necessaryForSafeOperation := true} == 0)

-- below minimum, compliance with law (P03): exception
#guard (violates {conduct := .slowDriving, minimumLimitPostedWithSigns := true, minimumSpeedMph := 45, actualSpeedMph := 44, inComplianceWithLaw := true} == 0)

-- below minimum, because of grade (P03): grade is not an exception under (b)
#guard (violates {conduct := .slowDriving, minimumLimitPostedWithSigns := true, minimumSpeedMph := 45, actualSpeedMph := 44, becauseOfGrade := true} == 1)

-- no signs posted (P03): minimum applies only when signs erected; not impeding
#guard (violates {conduct := .slowDriving, minimumLimitPostedWithSigns := false, minimumSpeedMph := 45, actualSpeedMph := 30} == 0)

-- below minimum and impeding, unregistrable (P01 P03 P04): (a) still violated
#guard (violates {conduct := .slowDriving, impedesTraffic := true, minimumLimitPostedWithSigns := true, minimumSpeedMph := 45, actualSpeedMph := 30, vehicleRegistrable := false} == 1)

end CaliforniaLaw.VEH.S22400
