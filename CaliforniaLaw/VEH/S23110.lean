/-!
# Vehicle Code § 23110

Status: **passed**

## The law

Stats. 2011, Ch. 39, Sec. 65 (AB 117, 2011-12 session). In force from 2011-10-01.

**P01** (a) Any person who throws any substance at a vehicle or any occupant thereof on a highway is guilty of a misdemeanor.

**P02** (b) Any person who with intent to do great bodily injury maliciously and willfully throws or projects any rock, brick, bottle, metal or other missile, or projects any other substance capable of doing serious bodily harm at such vehicle or occupant thereof is guilty of a felony and upon conviction shall be punished by imprisonment in the state prison.
-/

/-!
## Choices made where the text is open

- Does (b) require the vehicle to be on a highway? Only (a) says "on a highway"; I read "such vehicle" in (b) as carrying that over.
- Do "intent to do great bodily injury", "maliciously" and "willfully" apply to the "projects any other substance" clause as well as to the "throws or projects any rock..." clause? I apply all three to both.
- Does (b) conduct also remain a misdemeanor under (a) when a (b) element is missing? I say yes (any substance thrown covers it).
- Whether "capable of doing serious bodily harm" is decided by a court or jury is folded into the missileOrHarmfulSubstance fact.
- Whether the felony in (b) requires the vehicle to be on a highway ("such vehicle" may refer back to "a vehicle ... on a highway" in (a)): all felony elements met but onHighway false is left out.
-/

/-!
## Points a checker marked as unclear or missing

- P02 - the code reads 'such vehicle' as a vehicle on a highway and so requires onHighway for the felony. That is a fair reading of the cross-reference to (a).
- P01 vs P02 - threwAtVehicleOrOccupant combines 'throws' (all that (a) covers) with 'projects' (which (b) also covers). If a person projects something without throwing it (e.g. with a slingshot) and (b) is not met, the words of (a) arguably make it no offense, but the code returns misdemeanor. The facts cannot tell throwing from projecting.
- P02 - (b) covers 'throws or projects' a missile but only 'projects' any other harmful substance. missileOrHarmfulSubstance combined with threwAtVehicleOrOccupant cannot tell apart throwing a non-missile harmful substance (arguably outside (b)) from projecting one.
-/

namespace CaliforniaLaw.VEH.S23110

/-- Facts about one act of throwing at a vehicle (VEH 23110). -/
structure Case where
  /-- True if the person threw (or, for (b), threw or projected) a substance or object at a vehicle or an occupant of it (P01, P02). -/
  threwAtVehicleOrOccupant : Bool := true
  /-- True if the vehicle was on a highway (P01). -/
  onHighway : Bool := true
  /-- True if the thing thrown was a rock, brick, bottle, metal or other missile, or any other substance capable of doing serious bodily harm (P02). -/
  missileOrHarmfulSubstance : Bool := false
  /-- True if the person acted with intent to do great bodily injury (P02). -/
  intentGreatBodilyInjury : Bool := false
  /-- True if the person acted maliciously (P02). -/
  malicious : Bool := false
  /-- True if the person acted willfully (P02). -/
  willful : Bool := false
  deriving DecidableEq, Repr

/-- The grade of the offense. -/
inductive Offense where
  /-- No offense under this section. -/
  | none
  /-- Misdemeanor under (a), P01. -/
  | misdemeanor
  /-- Felony punishable by state prison under (b), P02. -/
  | felony
  deriving DecidableEq, Repr

/-- The offense grade committed under VEH 23110: felony if (b) is met, else misdemeanor if (a) is met, else none. Does NOT cover the length of punishment or conviction. -/
/- (a) "Any person who throws any substance at a vehicle or any occupant thereof on a highway is guilty of a misdemeanor."
   (b) "Any person who with intent to do great bodily injury maliciously and willfully throws or projects any rock, brick, bottle, metal or other missile, or projects any other substance capable of doing serious bodily harm at such vehicle or occupant thereof is guilty of a felony ..."
   Reading: intent, malice and willfulness all must be present for (b); "such vehicle" is a vehicle on a highway, so (b) also needs onHighway. -/
def offenseGrade (c : Case) : Offense :=
  let a := c.threwAtVehicleOrOccupant && c.onHighway
  let b := a && c.missileOrHarmfulSubstance && c.intentGreatBodilyInjury
           && c.malicious && c.willful
  if b then Offense.felony else if a then Offense.misdemeanor else Offense.none

#guard offenseGrade {} == Offense.misdemeanor
#guard offenseGrade { threwAtVehicleOrOccupant := false } == Offense.none
#guard offenseGrade { onHighway := false } == Offense.none
#guard offenseGrade { missileOrHarmfulSubstance := true, intentGreatBodilyInjury := true, malicious := true, willful := true } == Offense.felony
#guard offenseGrade { missileOrHarmfulSubstance := true, intentGreatBodilyInjury := true, malicious := true, willful := false } == Offense.misdemeanor
#guard offenseGrade { missileOrHarmfulSubstance := true, intentGreatBodilyInjury := true, malicious := false, willful := true } == Offense.misdemeanor
#guard offenseGrade { missileOrHarmfulSubstance := true, intentGreatBodilyInjury := false, malicious := true, willful := true } == Offense.misdemeanor
#guard offenseGrade { missileOrHarmfulSubstance := false, intentGreatBodilyInjury := true, malicious := true, willful := true } == Offense.misdemeanor
#guard offenseGrade { onHighway := false, missileOrHarmfulSubstance := true, intentGreatBodilyInjury := true, malicious := true, willful := true } == Offense.none

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- plain throw on highway (P01): throws substance at vehicle on highway
#guard (offenseGrade {} == Offense.misdemeanor)

-- no throw (P01): nothing thrown at vehicle
#guard (offenseGrade {threwAtVehicleOrOccupant := false} == Offense.none)

-- not on highway, no felony elements (P01): (a) requires highway
#guard (offenseGrade {onHighway := false} == Offense.none)

-- all felony elements (P02): intent, malice, willfulness, missile
#guard (offenseGrade {missileOrHarmfulSubstance := true, intentGreatBodilyInjury := true, malicious := true, willful := true} == Offense.felony)

-- felony missing intent (P01 P02): no intent to do great bodily injury
#guard (offenseGrade {missileOrHarmfulSubstance := true, intentGreatBodilyInjury := false, malicious := true, willful := true} == Offense.misdemeanor)

-- felony missing malice (P01 P02): must be malicious
#guard (offenseGrade {missileOrHarmfulSubstance := true, intentGreatBodilyInjury := true, malicious := false, willful := true} == Offense.misdemeanor)

-- felony missing willful (P01 P02): must be willful
#guard (offenseGrade {missileOrHarmfulSubstance := true, intentGreatBodilyInjury := true, malicious := true, willful := false} == Offense.misdemeanor)

-- felony missing missile (P01 P02): object must be missile or harmful substance
#guard (offenseGrade {missileOrHarmfulSubstance := false, intentGreatBodilyInjury := true, malicious := true, willful := true} == Offense.misdemeanor)

-- missile only (P01 P02): no mental elements for felony
#guard (offenseGrade {missileOrHarmfulSubstance := true} == Offense.misdemeanor)

-- all mental elements but no throw (P01 P02): no throw or projection at vehicle
#guard (offenseGrade {threwAtVehicleOrOccupant := false, missileOrHarmfulSubstance := true, intentGreatBodilyInjury := true, malicious := true, willful := true} == Offense.none)

-- not on highway, missing intent (P01 P02): neither (a) nor (b) met
#guard (offenseGrade {onHighway := false, missileOrHarmfulSubstance := true, malicious := true, willful := true} == Offense.none)

-- no throw, not on highway (P01): nothing met
#guard (offenseGrade {threwAtVehicleOrOccupant := false, onHighway := false} == Offense.none)

end CaliforniaLaw.VEH.S23110
