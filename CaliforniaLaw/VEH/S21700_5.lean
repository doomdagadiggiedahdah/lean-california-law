/-!
# Vehicle Code § 21700.5

Status: **passed**

## The law

Stats. 1972, Ch. 1124. In force from between 1972-01-01 and 1974-01-01 (exact day not in files).

**P01** No person shall knowingly drive a bus within the City of San Diego which is transporting any public or private school pupil who is enrolled in kindergarten or any of grades 1 to 12, inclusive, to or from a public or private school, unless every such pupil is seated in a seat.
-/

/-!
## Choices made where the text is open

- What must the driver know: only that he or she is driving a bus, or also that it carries school pupils / that pupils are unseated? I used the single `knowing` flag as given.
- Does "seated in a seat" allow two pupils sharing one seat, or standing pupils? Not decided; I count only pupils reported as not seated.
-/

/-!
## Points a checker marked as unclear or missing

- grade enrollment, public/private school status, and the to-or-from-school element are collapsed into one flag, carryingQualifyingPupil. The flag can be set inconsistently with qualifyingPupilsNotSeated (false with a count > 0), and the code then answers no violation.
-/

namespace CaliforniaLaw.VEH.S21700_5

/-- Facts about one bus trip and its driver. -/
structure Case where
  /-- The vehicle is a bus (P01). -/
  isBus : Bool := true
  /-- The driver drives knowingly (P01). -/
  knowing : Bool := true
  /-- Driving is within the City of San Diego (P01). -/
  inSanDiego : Bool := true
  /-- The bus is transporting at least one public or private school pupil enrolled in kindergarten or grades 1-12, to or from a public or private school (P01). -/
  carryingQualifyingPupil : Bool := false
  /-- Number of such qualifying pupils on the bus who are not seated in a seat (P01). -/
  qualifyingPupilsNotSeated : Nat := 0
  deriving DecidableEq, Repr

/-- True if the driver violates this section. Does NOT cover penalties. -/
-- "No person shall knowingly drive a bus within the City of San Diego which is transporting any public or private school pupil who is enrolled in kindergarten or any of grades 1 to 12, inclusive, to or from a public or private school, unless every such pupil is seated in a seat."
-- "Knowingly" is read as the single flag `knowing`.
def violates (c : Case) : Bool :=
  c.isBus && c.knowing && c.inSanDiego && c.carryingQualifyingPupil &&
    decide (0 < c.qualifyingPupilsNotSeated)

#guard violates {} == false
#guard violates { carryingQualifyingPupil := true } == false
#guard violates { carryingQualifyingPupil := true, qualifyingPupilsNotSeated := 1 } == true
#guard violates { carryingQualifyingPupil := true, qualifyingPupilsNotSeated := 2 } == true
#guard violates { carryingQualifyingPupil := true, qualifyingPupilsNotSeated := 1, isBus := false } == false
#guard violates { carryingQualifyingPupil := true, qualifyingPupilsNotSeated := 1, knowing := false } == false
#guard violates { carryingQualifyingPupil := true, qualifyingPupilsNotSeated := 1, inSanDiego := false } == false
#guard violates { carryingQualifyingPupil := false, qualifyingPupilsNotSeated := 5 } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no qualifying pupils (P01): not transporting a pupil
#guard (violates {} == false)

-- one pupil standing (P01): not every pupil seated
#guard (violates {carryingQualifyingPupil := true, qualifyingPupilsNotSeated := 1} == true)

-- all pupils seated (P01): every pupil seated
#guard (violates {carryingQualifyingPupil := true, qualifyingPupilsNotSeated := 0} == false)

-- 30 pupils standing (P01): not every pupil seated
#guard (violates {carryingQualifyingPupil := true, qualifyingPupilsNotSeated := 30} == true)

-- two standing (P01): not every pupil seated
#guard (violates {carryingQualifyingPupil := true, qualifyingPupilsNotSeated := 2} == true)

-- not knowing (P01): must knowingly drive
#guard (violates {knowing := false, carryingQualifyingPupil := true, qualifyingPupilsNotSeated := 1} == false)

-- outside San Diego (P01): only within the City of San Diego
#guard (violates {inSanDiego := false, carryingQualifyingPupil := true, qualifyingPupilsNotSeated := 1} == false)

-- not a bus (P01): only buses
#guard (violates {isBus := false, carryingQualifyingPupil := true, qualifyingPupilsNotSeated := 1} == false)

-- not knowing and outside San Diego (P01): two elements missing
#guard (violates {knowing := false, inSanDiego := false, carryingQualifyingPupil := true, qualifyingPupilsNotSeated := 1} == false)

-- not a bus, all seated (P01): no element met
#guard (violates {isBus := false, carryingQualifyingPupil := true, qualifyingPupilsNotSeated := 0} == false)

-- not knowing, all seated (P01): everyone seated
#guard (violates {knowing := false, carryingQualifyingPupil := true, qualifyingPupilsNotSeated := 0} == false)

-- all explicit, one standing (P01): every element met
#guard (violates {isBus := true, knowing := true, inSanDiego := true, carryingQualifyingPupil := true, qualifyingPupilsNotSeated := 1} == true)

end CaliforniaLaw.VEH.S21700_5
