/-!
# Vehicle Code § 21462

Status: **passed**

## The law

Stats. 2022, Ch. 957, Sec. 6 (AB 2147, 2021-22 session). In force from 2023-01-01.

**P01** (a) The driver of a vehicle, the person in charge of an animal, a pedestrian, and the motorist of a streetcar shall obey the instructions of an official traffic signal applicable to them and placed as provided by law, unless otherwise directed by a police or traffic officer or when it is necessary for the purpose of avoiding a collision or in case of other emergency, subject to the exemptions granted by Section 21055.

**P02** (b) (1) A peace officer, as defined in Chapter 4.5 (commencing with Section 830) of Title 3 of Part 2 of the Penal Code, shall not stop a pedestrian for a violation of subdivision (a) unless a reasonably careful person
would realize there is an immediate danger of a collision with a moving vehicle or other device moving exclusively by human power.

**P03** (2) This subdivision does not relieve a pedestrian from the duty of using due care for their safety.

**P04** (3) This subdivision does not relieve a driver of a vehicle from the duty of exercising due care for the safety of any pedestrian within the roadway.
-/

/-!
## Choices made where the text is open

- "Immediate danger" is a court question; I used the header yes/no directly.
- Header has no peace-officer flag; officerMayStop assumes the stopper is a peace officer.
- Whether "unless otherwise directed by an officer" excuses disobeying only when the officer's direction conflicts with the signal; I treated any such direction as an exception.
- Whether officerMayStop is true when the pedestrian is in immediate danger but committed no subdivision (a) violation.
- What officerMayStop returns for a non-pedestrian role (driver etc.), since (b)(1) restricts only stops of pedestrians.
- Whether a person whose role is "other" (not one of the four listed) can violate subdivision (a).
-/

/-!
## Points a checker marked as unclear or missing

- officerMayStop has no peace-officer fact. This is harmless because the limit itself only binds peace officers.
-/

namespace CaliforniaLaw.VEH.S21462

/-- Kind of road user subject to the signal (P01). -/
inductive Role where
  | driver
  | animalHandler
  | pedestrian
  | streetcarMotorist
  | other
  deriving DecidableEq, Repr

structure Case where
  /-- The person's role (P01). -/
  role : Role := Role.driver
  /-- An official traffic signal applicable to the person, placed as provided by law, exists (P01). -/
  signalApplies : Bool := true
  /-- The person disobeyed the signal's instructions (P01). -/
  disobeyedSignal : Bool := false
  /-- A police or traffic officer directed otherwise (P01). -/
  officerDirectedOtherwise : Bool := false
  /-- Disobeying was necessary to avoid a collision or because of other emergency (P01). -/
  necessaryForCollisionOrEmergency : Bool := false
  /-- The person is exempt under Section 21055 (P01). -/
  exemptUnder21055 : Bool := false
  /-- A reasonably careful person would realize there is an immediate danger of a collision with a moving vehicle or other device moving exclusively by human power (P02). -/
  immediateDangerOfCollision : Bool := false
  deriving DecidableEq, Repr

/-- True if the person violated subdivision (a) (disobeyed an applicable signal without an exception). Does NOT cover due-care duties (P03, P04) or penalties. -/
/- "The driver of a vehicle, the person in charge of an animal, a pedestrian, and the motorist of a streetcar shall
   obey the instructions of an official traffic signal applicable to them and placed as provided by law, unless
   otherwise directed by a police or traffic officer or when it is necessary for the purpose of avoiding a collision
   or in case of other emergency, subject to the exemptions granted by Section 21055."
   Role `other` is not covered by the duty. -/
def violatedSignal (c : Case) : Bool :=
  (match c.role with
    | Role.other => false
    | _ => true) &&
    c.signalApplies && c.disobeyedSignal && !c.officerDirectedOtherwise &&
    !c.necessaryForCollisionOrEmergency && !c.exemptUnder21055

/-- True if a peace officer may stop a pedestrian for a violation of subdivision (a) under subdivision (b)(1). Does NOT cover stops for other reasons. -/
/- "A peace officer ... shall not stop a pedestrian for a violation of subdivision (a) unless a reasonably careful
   person would realize there is an immediate danger of a collision with a moving vehicle or other device moving
   exclusively by human power." Only pedestrians. -/
def officerMayStop (c : Case) : Bool :=
  (match c.role with
    | Role.pedestrian => true
    | _ => false) &&
    violatedSignal c && c.immediateDangerOfCollision

-- Tests
#guard violatedSignal { disobeyedSignal := true } == true
#guard violatedSignal { disobeyedSignal := false } == false
#guard violatedSignal { disobeyedSignal := true, role := Role.other } == false
#guard violatedSignal { disobeyedSignal := true, role := Role.streetcarMotorist } == true
#guard violatedSignal { disobeyedSignal := true, officerDirectedOtherwise := true } == false
#guard violatedSignal { disobeyedSignal := true, necessaryForCollisionOrEmergency := true } == false
#guard violatedSignal { disobeyedSignal := true, exemptUnder21055 := true } == false
#guard violatedSignal { disobeyedSignal := true, signalApplies := false } == false
#guard officerMayStop { role := Role.pedestrian, disobeyedSignal := true, immediateDangerOfCollision := true } == true
#guard officerMayStop { role := Role.pedestrian, disobeyedSignal := true, immediateDangerOfCollision := false } == false
#guard officerMayStop { role := Role.driver, disobeyedSignal := true, immediateDangerOfCollision := true } == false
#guard officerMayStop { role := Role.pedestrian, disobeyedSignal := false, immediateDangerOfCollision := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- driver disobeys signal (P01): driver shall obey applicable signal
#guard (violatedSignal {role := Role.driver, disobeyedSignal := true} == true)

-- driver obeys (P01): no disobedience
#guard (violatedSignal {role := Role.driver, disobeyedSignal := false} == false)

-- pedestrian disobeys (P01): pedestrian is listed
#guard (violatedSignal {role := Role.pedestrian, disobeyedSignal := true} == true)

-- animal handler disobeys (P01): person in charge of an animal is listed
#guard (violatedSignal {role := Role.animalHandler, disobeyedSignal := true} == true)

-- streetcar motorist disobeys (P01): motorist of a streetcar is listed
#guard (violatedSignal {role := Role.streetcarMotorist, disobeyedSignal := true} == true)

-- signal not applicable (P01): only signals applicable to them and placed as provided by law
#guard (violatedSignal {role := Role.driver, signalApplies := false, disobeyedSignal := true} == false)

-- officer directed otherwise (P01): unless otherwise directed by police or traffic officer
#guard (violatedSignal {role := Role.driver, disobeyedSignal := true, officerDirectedOtherwise := true} == false)

-- avoiding collision (P01): necessary to avoid collision or emergency
#guard (violatedSignal {role := Role.driver, disobeyedSignal := true, necessaryForCollisionOrEmergency := true} == false)

-- exempt under 21055 (P01): subject to 21055 exemptions
#guard (violatedSignal {role := Role.driver, disobeyedSignal := true, exemptUnder21055 := true} == false)

-- pedestrian violation without danger still violation (P01 P02): (b) limits stops, not the violation
#guard (violatedSignal {role := Role.pedestrian, disobeyedSignal := true, immediateDangerOfCollision := false} == true)

-- pedestrian, officer directed (P01): officer direction exception
#guard (violatedSignal {role := Role.pedestrian, disobeyedSignal := true, officerDirectedOtherwise := true} == false)

-- stop pedestrian with danger (P02): violation plus immediate danger
#guard (officerMayStop {role := Role.pedestrian, disobeyedSignal := true, immediateDangerOfCollision := true} == true)

-- stop pedestrian without danger (P02): shall not stop unless immediate danger
#guard (officerMayStop {role := Role.pedestrian, disobeyedSignal := true, immediateDangerOfCollision := false} == false)

-- pedestrian obeyed, no danger (P02): no violation, no danger
#guard (officerMayStop {role := Role.pedestrian, disobeyedSignal := false} == false)

-- pedestrian excused, no danger (P01 P02): no violation and no danger
#guard (officerMayStop {role := Role.pedestrian, disobeyedSignal := true, officerDirectedOtherwise := true} == false)

end CaliforniaLaw.VEH.S21462
