/-!
# Vehicle Code § 21965

Status: **passed**

## The law

Stats. 1968, Ch. 461. In force from between 1968-01-01 and 1970-01-01 (exact day not in files).

**P01** As used in Sections 21963 and 21964, “blind,” “totally blind,” and “partially blind,” mean having central visual acuity not to exceed 20/200 in the better eye, with corrected lenses, as measured by the Snellen test, or visual acuity greater than 20/200, but with a limitation in the field of vision such that the widest diameter of the visual field subtends an angle not greater than 20 degrees.
-/

/-!
## Choices made where the text is open

- The text defines "blind", "totally blind" and "partially blind" identically; I used one test for all three. Confirm that is intended.
- "Not to exceed 20/200" is read as Snellen denominator at least 200 (20/200 itself counts).
- Acuity is a single Nat denominator; the header cannot express acuity of the form 20/x with x below 20, or no-light-perception; left as is.
-/

/-!
## Points a checker marked as unclear or missing

- 'visual acuity greater than 20/200' is read as better than 20/200. This is the only reading that makes the two branches complementary.
- Snellen values with a numerator other than 20 (e.g. 10/200) can only be expressed after conversion to a 20/x denominator.
-/

namespace CaliforniaLaw.VEH.S21965

/-- A person's vision measurements. -/
structure Case where
  /-- Denominator of Snellen central visual acuity 20/x in the better eye with corrected lenses; 200 means 20/200, larger means worse (P01). -/
  snellenDenominatorBetterEye : Nat := 20
  /-- Angle in degrees subtended by the widest diameter of the visual field (P01). -/
  widestFieldAngleDegrees : Nat := 180
  deriving DecidableEq, Repr

/-- True if the person is "blind", "totally blind", or "partially blind" as used in Sections 21963 and 21964: acuity not better than 20/200 in the better eye (denominator at least 200), or otherwise a widest field angle of 20 degrees or less. Does NOT cover other legal consequences. -/
-- P01: "having central visual acuity not to exceed 20/200 in the better eye, with corrected lenses, as
-- measured by the Snellen test, or visual acuity greater than 20/200, but with a limitation in the field
-- of vision such that the widest diameter of the visual field subtends an angle not greater than 20 degrees."
-- Acuity "not to exceed 20/200" = denominator >= 200. Field test: angle <= 20 (applies when acuity is better than 20/200).
def isBlind (c : Case) : Bool :=
  decide (c.snellenDenominatorBetterEye ≥ 200) || decide (c.widestFieldAngleDegrees ≤ 20)

#guard isBlind { snellenDenominatorBetterEye := 200 } = true
#guard isBlind { snellenDenominatorBetterEye := 199 } = false
#guard isBlind { snellenDenominatorBetterEye := 201 } = true
#guard isBlind { snellenDenominatorBetterEye := 400 } = true
#guard isBlind { snellenDenominatorBetterEye := 20, widestFieldAngleDegrees := 20 } = true
#guard isBlind { snellenDenominatorBetterEye := 20, widestFieldAngleDegrees := 21 } = false
#guard isBlind { snellenDenominatorBetterEye := 20, widestFieldAngleDegrees := 19 } = true
#guard isBlind {} = false
#guard isBlind { snellenDenominatorBetterEye := 199, widestFieldAngleDegrees := 20 } = true
#guard isBlind { snellenDenominatorBetterEye := 200, widestFieldAngleDegrees := 180 } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- exactly 20/200, full field (P01): not exceeding 20/200
#guard (isBlind {snellenDenominatorBetterEye := 200, widestFieldAngleDegrees := 180} == true)

-- 20/199, full field (P01): better than 20/200, wide field
#guard (isBlind {snellenDenominatorBetterEye := 199, widestFieldAngleDegrees := 180} == false)

-- 20/201 (P01): worse than 20/200
#guard (isBlind {snellenDenominatorBetterEye := 201} == true)

-- 20/400 (P01): worse than 20/200
#guard (isBlind {snellenDenominatorBetterEye := 400} == true)

-- normal vision (P01): 20/20 and 180 degrees
#guard (isBlind {} == false)

-- good acuity, field 20 (P01): field not greater than 20 degrees
#guard (isBlind {snellenDenominatorBetterEye := 20, widestFieldAngleDegrees := 20} == true)

-- good acuity, field 21 (P01): field over 20 degrees
#guard (isBlind {snellenDenominatorBetterEye := 20, widestFieldAngleDegrees := 21} == false)

-- good acuity, field 19 (P01): field under 20 degrees
#guard (isBlind {snellenDenominatorBetterEye := 20, widestFieldAngleDegrees := 19} == true)

-- 20/199, field 20 (P01): acuity better than 20/200 with narrow field
#guard (isBlind {snellenDenominatorBetterEye := 199, widestFieldAngleDegrees := 20} == true)

-- 20/199, field 21 (P01): neither test met
#guard (isBlind {snellenDenominatorBetterEye := 199, widestFieldAngleDegrees := 21} == false)

-- 20/200, field 10 (P01): both met
#guard (isBlind {snellenDenominatorBetterEye := 200, widestFieldAngleDegrees := 10} == true)

-- 20/300, field 21 (P01): acuity test met alone
#guard (isBlind {snellenDenominatorBetterEye := 300, widestFieldAngleDegrees := 21} == true)

-- 20/100, field 0 (P01): field 0 not greater than 20
#guard (isBlind {snellenDenominatorBetterEye := 100, widestFieldAngleDegrees := 0} == true)

-- 20/100, field 90 (P01): neither test met
#guard (isBlind {snellenDenominatorBetterEye := 100, widestFieldAngleDegrees := 90} == false)

end CaliforniaLaw.VEH.S21965
