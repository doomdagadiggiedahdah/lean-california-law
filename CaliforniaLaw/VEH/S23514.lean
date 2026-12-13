/-!
# Vehicle Code § 23514

Status: **passed**

## The law

Stats. 1998, Ch. 118, Sec. 84 (SB 1186, 1997-98 session). In force from 1999-07-01.

**P01** (a) If a person is found to be in violation of Section 23140, is convicted of, or is adjudged a ward of the juvenile court for, a violation of Section 21200.5, 23140, or 23152 punishable under Section 23536, or Section 23220, 23221, or 23222, subdivision (a) or (b) of Section 23224, or Section 23225 or 23226, and is granted probation, the court may order, with the consent of the defendant or ward, as a term and condition of probation in addition to any other term and condition
required or authorized by law, that the defendant or ward participate in the program.

**P02** (b) The court shall give preference for participation in the program to defendants or wards who were less than 21 years of age at the time of the offense if the facilities of the program in the jurisdiction are limited to fewer than the number of defendants or wards eligible and consenting to participate.

**P03** (c) The court shall require that the defendant or ward not drink any alcoholic beverage at all before reaching the age of 21 years and not use illegal drugs.
-/

/-!
## Choices made where the text is open

- P01: "the program" is not defined in this section; I did not model what it is.
- P03: the duty to bar drinking before age 21 and illegal drug use is not modelled (no header signature). It also does not say whether it applies only when the court orders the program.
- P02: preference needs the person to be eligible (qualifying violation, probation) and consenting; I read "eligible" that way.
- P01: the header folds "found in violation of 23140" and convictions or wardship into one fact (qualifyingViolation); the "punishable under 23536" limit for 23152 is left to the caller.
-/

/-!
## Points a checker marked as unclear or missing

- It is unclear whether 'punishable under Section 23536' attaches only to 23152 or to the whole group. The single qualifyingViolation Boolean leaves this to whoever fills in the facts.
- P03 (the required no-alcohol-before-21 and no-illegal-drugs terms) has no function.
-/

namespace CaliforniaLaw.VEH.S23514

/-- Facts about one defendant or ward (VEH 23514). -/
structure Case where
  /-- The person was found in violation of Section 23140, or was convicted of or adjudged a ward of the juvenile court for a listed violation (21200.5, 23140, or 23152 punishable under 23536, or 23220, 23221, 23222, 23224(a) or (b), 23225, 23226) (P01). -/
  qualifyingViolation : Bool := false
  /-- The person was granted probation (P01). -/
  grantedProbation : Bool := false
  /-- The defendant or ward consents to participate in the program (P01). -/
  consents : Bool := false
  /-- The person's age in whole years at the time of the offense (P02). -/
  ageAtOffense : Nat := 0
  /-- Program facilities in the jurisdiction are limited to fewer than the number of eligible and consenting defendants or wards (P02). -/
  facilitiesLimited : Bool := false
  deriving DecidableEq, Repr

/-- True if the court may order program participation as a probation condition (P01). Does not cover whether the court chooses to. -/
-- (a) "If a person is found to be in violation of Section 23140, is convicted of, or is adjudged a ward
-- of the juvenile court for, a violation of [listed sections] and is granted probation, the court may
-- order, with the consent of the defendant or ward, as a term and condition of probation ... that the
-- defendant or ward participate in the program."
def mayOrderProgram (c : Case) : Bool :=
  c.qualifyingViolation && c.grantedProbation && c.consents

/-- True if the court must give this person preference for participation (under 21 at offense and limited facilities, and eligible and consenting) (P02). -/
-- (b) "The court shall give preference ... to defendants or wards who were less than 21 years of age at
-- the time of the offense if the facilities of the program in the jurisdiction are limited to fewer
-- than the number of defendants or wards eligible and consenting to participate."
-- Age 20 qualifies; age 21 does not.
def hasPreference (c : Case) : Bool :=
  mayOrderProgram c && decide (c.ageAtOffense < 21) && c.facilitiesLimited

-- Tests
#guard mayOrderProgram { qualifyingViolation := true, grantedProbation := true, consents := true }
#guard !(mayOrderProgram { qualifyingViolation := true, grantedProbation := true })
#guard !(mayOrderProgram { qualifyingViolation := true, consents := true })
#guard !(mayOrderProgram { grantedProbation := true, consents := true })
#guard !(mayOrderProgram {})
#guard hasPreference { qualifyingViolation := true, grantedProbation := true, consents := true, ageAtOffense := 20, facilitiesLimited := true }
#guard !(hasPreference { qualifyingViolation := true, grantedProbation := true, consents := true, ageAtOffense := 21, facilitiesLimited := true })
#guard hasPreference { qualifyingViolation := true, grantedProbation := true, consents := true, ageAtOffense := 0, facilitiesLimited := true }
#guard !(hasPreference { qualifyingViolation := true, grantedProbation := true, consents := true, ageAtOffense := 18, facilitiesLimited := false })
#guard !(hasPreference { qualifyingViolation := true, grantedProbation := true, ageAtOffense := 18, facilitiesLimited := true })

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- qualifying, probation, consent (P01): all conditions of (a) met
#guard (mayOrderProgram {qualifyingViolation := true, grantedProbation := true, consents := true} == true)

-- no consent (P01): order requires the consent of the defendant or ward
#guard (mayOrderProgram {qualifyingViolation := true, grantedProbation := true, consents := false} == false)

-- no probation (P01): it is a term of probation; probation must be granted
#guard (mayOrderProgram {qualifyingViolation := true, grantedProbation := false, consents := true} == false)

-- no qualifying violation (P01): requires a listed violation
#guard (mayOrderProgram {qualifyingViolation := false, grantedProbation := true, consents := true} == false)

-- age 30 at offense still may be ordered (P01): (a) has no age limit
#guard (mayOrderProgram {qualifyingViolation := true, grantedProbation := true, consents := true, ageAtOffense := 30} == true)

-- preference: age 20, limited facilities (P01 P02): under 21, facilities limited, eligible and consenting
#guard (hasPreference {qualifyingViolation := true, grantedProbation := true, consents := true, ageAtOffense := 20, facilitiesLimited := true} == true)

-- preference: age exactly 21 (P02): less than 21 required
#guard (hasPreference {qualifyingViolation := true, grantedProbation := true, consents := true, ageAtOffense := 21, facilitiesLimited := true} == false)

-- preference: age 22 (P02): not under 21
#guard (hasPreference {qualifyingViolation := true, grantedProbation := true, consents := true, ageAtOffense := 22, facilitiesLimited := true} == false)

-- preference: facilities not limited (P02): preference applies only if facilities are limited
#guard (hasPreference {qualifyingViolation := true, grantedProbation := true, consents := true, ageAtOffense := 20, facilitiesLimited := false} == false)

-- preference: no consent (P02): preference is among those eligible and consenting
#guard (hasPreference {qualifyingViolation := true, grantedProbation := true, consents := false, ageAtOffense := 20, facilitiesLimited := true} == false)

-- preference: no probation (P01 P02): not eligible without probation
#guard (hasPreference {qualifyingViolation := true, grantedProbation := false, consents := true, ageAtOffense := 20, facilitiesLimited := true} == false)

-- preference: no qualifying violation (P01 P02): not eligible
#guard (hasPreference {qualifyingViolation := false, grantedProbation := true, consents := true, ageAtOffense := 20, facilitiesLimited := true} == false)

-- preference: age 16 (P02): under 21
#guard (hasPreference {qualifyingViolation := true, grantedProbation := true, consents := true, ageAtOffense := 16, facilitiesLimited := true} == true)

-- preference: age 20 with nothing else (P02): not eligible, not consenting, facilities not limited
#guard (hasPreference {ageAtOffense := 20} == false)

end CaliforniaLaw.VEH.S23514
