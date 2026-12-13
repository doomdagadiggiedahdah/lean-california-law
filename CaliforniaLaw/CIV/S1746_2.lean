/-!
# Civil Code § 1746.2

Status: **passed**

## The law

Stats. 2005, Ch. 638, Sec. 2 (AB 1179, 2005-06 session). In force from 2006-01-01.

**P01** Each violent video game that is imported into or distributed in California for retail sale shall be labeled with a solid white “18” outlined in black.

**P02** The “18” shall have dimensions of no less than 2 inches by 2 inches.

**P03** The “18” shall be displayed on the front face of the video game package.
-/

/-!
## Choices made where the text is open

- "No less than 2 inches by 2 inches": I require both width and height to be at least 2 inches. Could it mean only the area, or either dimension?
- "Solid white 18 outlined in black": the header gives separate booleans; whether the outline counts as part of the 2 inch dimensions is not stated, and I take the given width and height as they are.
- "Violent video game" is defined elsewhere (not provided); taken as one yes/no.
- labelCompliant does not itself check labelRequired; a non-violent game with a good label is reported compliant.
- labelCompliant for a game that is not required to be labeled (not violent or not for retail sale in California): whether "compliant" is vacuously true or judged only on the label.
-/

/-!
## Points a checker marked as unclear or missing

- sizes are measured in hundredths of an inch, so anything under 2.00 inches that rounds down fails and exactly 2 inches passes. This is consistent with 'no less than 2 inches by 2 inches'.
-/

namespace CaliforniaLaw.CIV.S1746_2

/-- Facts about one video game and its package label. Sizes in hundredths of an inch. -/
structure Case where
  /-- True if the game is a violent video game (P01). Defined elsewhere; one yes/no. -/
  isViolentVideoGame : Bool := false
  /-- True if it is imported into or distributed in California for retail sale (P01). -/
  importedOrDistributedInCaliforniaForRetail : Bool := false
  /-- True if the package has an "18" label (P01). -/
  hasLabel18 : Bool := false
  /-- True if the "18" is solid white (P01). -/
  labelSolidWhite : Bool := false
  /-- True if the "18" is outlined in black (P01). -/
  labelOutlinedBlack : Bool := false
  /-- Width of the "18" in hundredths of an inch (P02). -/
  labelWidthHundredthsInch : Nat := 0
  /-- Height of the "18" in hundredths of an inch (P02). -/
  labelHeightHundredthsInch : Nat := 0
  /-- True if the "18" is displayed on the front face of the package (P03). -/
  labelOnFrontFace : Bool := false
  deriving DecidableEq, Repr

/-- True if the game must carry the "18" label (P01). -/
-- "Each violent video game that is imported into or distributed in California for retail sale shall be labeled
--   with a solid white '18' outlined in black."
def labelRequired (c : Case) : Bool :=
  c.isViolentVideoGame && c.importedOrDistributedInCaliforniaForRetail

/-- True if the label meets all of this section's requirements: white, black outline, at least 2 by 2 inches, on the front face (P01 to P03). Does NOT cover penalties. -/
-- P01: solid white "18" outlined in black. P02: "dimensions of no less than 2 inches by 2 inches"
-- (200 hundredths each way). P03: "displayed on the front face of the video game package."
def labelCompliant (c : Case) : Bool :=
  c.hasLabel18 && c.labelSolidWhite && c.labelOutlinedBlack
    && decide (c.labelWidthHundredthsInch ≥ 200) && decide (c.labelHeightHundredthsInch ≥ 200)
    && c.labelOnFrontFace

-- Tests
def goodLabel : Case :=
  { isViolentVideoGame := true, importedOrDistributedInCaliforniaForRetail := true,
    hasLabel18 := true, labelSolidWhite := true, labelOutlinedBlack := true,
    labelWidthHundredthsInch := 200, labelHeightHundredthsInch := 200, labelOnFrontFace := true }

#guard labelRequired goodLabel = true
#guard labelRequired { goodLabel with isViolentVideoGame := false } = false
#guard labelRequired { goodLabel with importedOrDistributedInCaliforniaForRetail := false } = false
#guard labelRequired ({} : Case) = false
#guard labelCompliant goodLabel = true
#guard labelCompliant { goodLabel with labelWidthHundredthsInch := 199 } = false
#guard labelCompliant { goodLabel with labelHeightHundredthsInch := 199 } = false
#guard labelCompliant { goodLabel with labelWidthHundredthsInch := 201, labelHeightHundredthsInch := 250 } = true
#guard labelCompliant { goodLabel with labelSolidWhite := false } = false
#guard labelCompliant { goodLabel with labelOutlinedBlack := false } = false
#guard labelCompliant { goodLabel with labelOnFrontFace := false } = false
#guard labelCompliant { goodLabel with hasLabel18 := false } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- violent and distributed for retail (P01): both conditions
#guard (labelRequired {isViolentVideoGame := true, importedOrDistributedInCaliforniaForRetail := true} == true)

-- violent, not for retail in CA (P01): must be imported or distributed for retail sale
#guard (labelRequired {isViolentVideoGame := true, importedOrDistributedInCaliforniaForRetail := false} == false)

-- not violent, for retail (P01): only violent video games
#guard (labelRequired {isViolentVideoGame := false, importedOrDistributedInCaliforniaForRetail := true} == false)

-- neither (P01): no condition met
#guard (labelRequired {} == false)

-- exactly 2 by 2 inches, all good (P01 P02 P03): no less than 2 by 2 inches
#guard (labelCompliant {isViolentVideoGame := true, importedOrDistributedInCaliforniaForRetail := true, hasLabel18 := true, labelSolidWhite := true, labelOutlinedBlack := true, labelWidthHundredthsInch := 200, labelHeightHundredthsInch := 200, labelOnFrontFace := true} == true)

-- width 1.99 inches (P02): under 2 inches
#guard (labelCompliant {isViolentVideoGame := true, importedOrDistributedInCaliforniaForRetail := true, hasLabel18 := true, labelSolidWhite := true, labelOutlinedBlack := true, labelWidthHundredthsInch := 199, labelHeightHundredthsInch := 200, labelOnFrontFace := true} == false)

-- height 1.99 inches (P02): under 2 inches
#guard (labelCompliant {isViolentVideoGame := true, importedOrDistributedInCaliforniaForRetail := true, hasLabel18 := true, labelSolidWhite := true, labelOutlinedBlack := true, labelWidthHundredthsInch := 200, labelHeightHundredthsInch := 199, labelOnFrontFace := true} == false)

-- 2.01 by 2.01 inches (P02): over minimum
#guard (labelCompliant {isViolentVideoGame := true, importedOrDistributedInCaliforniaForRetail := true, hasLabel18 := true, labelSolidWhite := true, labelOutlinedBlack := true, labelWidthHundredthsInch := 201, labelHeightHundredthsInch := 201, labelOnFrontFace := true} == true)

-- 3 by 2.5 inches (P02): both dimensions at least 2 inches
#guard (labelCompliant {isViolentVideoGame := true, importedOrDistributedInCaliforniaForRetail := true, hasLabel18 := true, labelSolidWhite := true, labelOutlinedBlack := true, labelWidthHundredthsInch := 300, labelHeightHundredthsInch := 250, labelOnFrontFace := true} == true)

-- both dimensions too small (P02): under 2 inches
#guard (labelCompliant {isViolentVideoGame := true, importedOrDistributedInCaliforniaForRetail := true, hasLabel18 := true, labelSolidWhite := true, labelOutlinedBlack := true, labelWidthHundredthsInch := 100, labelHeightHundredthsInch := 100, labelOnFrontFace := true} == false)

-- not solid white (P01): must be solid white
#guard (labelCompliant {isViolentVideoGame := true, importedOrDistributedInCaliforniaForRetail := true, hasLabel18 := true, labelSolidWhite := false, labelOutlinedBlack := true, labelWidthHundredthsInch := 200, labelHeightHundredthsInch := 200, labelOnFrontFace := true} == false)

-- not outlined in black (P01): must be outlined in black
#guard (labelCompliant {isViolentVideoGame := true, importedOrDistributedInCaliforniaForRetail := true, hasLabel18 := true, labelSolidWhite := true, labelOutlinedBlack := false, labelWidthHundredthsInch := 200, labelHeightHundredthsInch := 200, labelOnFrontFace := true} == false)

-- not on front face (P03): must be on front face
#guard (labelCompliant {isViolentVideoGame := true, importedOrDistributedInCaliforniaForRetail := true, hasLabel18 := true, labelSolidWhite := true, labelOutlinedBlack := true, labelWidthHundredthsInch := 200, labelHeightHundredthsInch := 200, labelOnFrontFace := false} == false)

-- no label (P01): no 18 label
#guard (labelCompliant {isViolentVideoGame := true, importedOrDistributedInCaliforniaForRetail := true, hasLabel18 := false} == false)

end CaliforniaLaw.CIV.S1746_2
