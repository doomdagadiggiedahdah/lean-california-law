/-!
# Vehicle Code § 22405

Status: **passed**

## The law

Stats. 1974, Ch. 545. In force from between 1974-01-01 and 1976-01-01 (exact day not in files).

**P01** (a) No person shall drive a vehicle on any bridge, elevated structure, tube, or tunnel constituting a part of a highway, at a speed which is greater than the maximum speed which can be maintained with safety to such structure.

**P02** (b) Upon the trial of any person charged with a violation of this section with respect to a sign erected under Section 22404, proof of the determination of the maximum speed by the Department of Transportation or local authority and the erection and maintenance of the speed signs shall constitute prima facie evidence of the maximum speed which can be maintained with
safety to the bridge, elevated structure, tube, or tunnel.
-/

/-!
## Choices made where the text is open

- Prima facie evidence is read as rebuttable: an established actual safe speed overrides the posted determination. Confirm.
- When no safe speed is known at all, the driver is read as not in violation (nothing to compare against).
- Speed exactly equal to the safe maximum is not a violation ("greater than").
-/

/-!
## Points a checker marked as unclear or missing

- P02 makes the posted determination only prima facie evidence; the code lets an established actual safe speed (maxSafeSpeedMph) override it. That is a fair reading of a rebuttable presumption.
- When no safe speed is established the code returns false (no violation). This is a fair evidentiary default, since the section requires speed greater than a safe maximum.
- The four P02 elements (sign under 22404, proof of determination by Caltrans/local authority, sign erection, sign maintenance) are collapsed into one Option field; the model cannot show a case where only some are proved. It gives the right result if the field is filled honestly.
-/

namespace CaliforniaLaw.VEH.S22405

structure Case where
  /-- The vehicle was driven on a bridge, elevated structure, tube, or tunnel constituting part of a highway (P01). -/
  onQualifyingStructure : Bool := true
  /-- Speed driven, in miles per hour (P01). -/
  speedMph : Nat := 0
  /-- The actual maximum speed that can be maintained with safety to the structure, in miles per hour, if established (P01). -/
  maxSafeSpeedMph : Option Nat := none
  /-- Maximum speed determined by the Department of Transportation or local authority under a sign erected under Section 22404, in mph, if the determination is proved and the speed signs were erected and maintained (P02). Prima facie evidence of the safe maximum. -/
  postedDeterminedSpeedMph : Option Nat := none
  deriving DecidableEq, Repr

/-- Whether the driver violated subdivision (a): drove faster than the maximum safe speed for the structure. The safe
maximum is `maxSafeSpeedMph` if given, otherwise the proved posted determination (prima facie). `false` if neither is known.
Does NOT cover penalties. -/
-- "(a) No person shall drive a vehicle on any bridge, elevated structure, tube, or tunnel ... at a speed which is greater than
-- the maximum speed which can be maintained with safety to such structure. (b) ... proof of the determination of the maximum
-- speed ... and the erection and maintenance of the speed signs shall constitute prima facie evidence of the maximum speed"
-- Reading: prima facie evidence can be rebutted, so an established actual safe speed wins over the posted one. Strictly
-- greater than the safe speed is a violation.
def isViolation (c : Case) : Bool :=
  let safe : Option Nat :=
    match c.maxSafeSpeedMph with
    | some s => some s
    | none => c.postedDeterminedSpeedMph
  c.onQualifyingStructure &&
  (match safe with
   | some s => decide (s < c.speedMph)
   | none => false)

#guard isViolation { speedMph := 36, maxSafeSpeedMph := some 35 } == true
#guard isViolation { speedMph := 35, maxSafeSpeedMph := some 35 } == false
#guard isViolation { speedMph := 34, maxSafeSpeedMph := some 35 } == false
#guard isViolation { speedMph := 36, postedDeterminedSpeedMph := some 35 } == true
#guard isViolation { speedMph := 35, postedDeterminedSpeedMph := some 35 } == false
#guard isViolation { speedMph := 36, maxSafeSpeedMph := some 40, postedDeterminedSpeedMph := some 35 } == false
#guard isViolation { speedMph := 41, maxSafeSpeedMph := some 40, postedDeterminedSpeedMph := some 45 } == true
#guard isViolation { speedMph := 90 } == false
#guard isViolation { onQualifyingStructure := false, speedMph := 90, maxSafeSpeedMph := some 35 } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- one over safe max (P01): greater than max
#guard (isViolation { speedMph := 31, maxSafeSpeedMph := some 30 } == true)

-- at safe max (P01): not greater
#guard (isViolation { speedMph := 30, maxSafeSpeedMph := some 30 } == false)

-- one under safe max (P01): under
#guard (isViolation { speedMph := 29, maxSafeSpeedMph := some 30 } == false)

-- posted only, one over (P01 P02): prima facie max
#guard (isViolation { speedMph := 41, postedDeterminedSpeedMph := some 40 } == true)

-- posted only, at limit (P01 P02): not greater
#guard (isViolation { speedMph := 40, postedDeterminedSpeedMph := some 40 } == false)

-- posted only, under (P01 P02): under
#guard (isViolation { speedMph := 39, postedDeterminedSpeedMph := some 40 } == false)

-- no max known (P01): nothing to compare to
#guard (isViolation { speedMph := 100 } == false)

-- not on structure (P01): applies only on bridge etc.
#guard (isViolation { onQualifyingStructure := false, speedMph := 50, maxSafeSpeedMph := some 30 } == false)

-- not on structure, posted (P01 P02): applies only on bridge etc.
#guard (isViolation { onQualifyingStructure := false, speedMph := 50, postedDeterminedSpeedMph := some 30 } == false)

-- actual max higher than posted (P01 P02): actual safe max governs; prima facie evidence is rebutted
#guard (isViolation { speedMph := 40, maxSafeSpeedMph := some 50, postedDeterminedSpeedMph := some 30 } == false)

-- actual max lower than posted (P01 P02): over the actual safe max
#guard (isViolation { speedMph := 40, maxSafeSpeedMph := some 30, postedDeterminedSpeedMph := some 50 } == true)

-- posted 25, 26 (P02): one over
#guard (isViolation { speedMph := 26, postedDeterminedSpeedMph := some 25 } == true)

end CaliforniaLaw.VEH.S22405
