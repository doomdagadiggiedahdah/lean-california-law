/-!
# Business and Professions Code § 17531.7

Status: **passed**

## The law

Stats. 1969, Ch. 694. In force from between 1969-01-01 and 1971-01-01 (exact day not in files).

**P01** (a) No manufacturer, processor, or distributor of television picture tubes shall sell, offer for sale, or expose for sale any such tube unless the television picture tube and its container, if any, are correctly labeled to indicate the new and used materials of such tube according to the schedule and manner as hereinafter provided.

**P02** Description of the picture tube by new and used components and materials shall be indicated by setting forth on the label the particular grade and verbatim description as selected from the following which applies to such tube.

**P03** S chedule
Black and White Picture Tubes
Grade AA—Description—All new components and materials including new glass envelope.

**P04** Grade A—Description—Used glass envelope, all other components and materials are new.

**P05** Grade B—Description—Used glass envelope, used phosphorescent viewing screen, used aluminization, used internal conductive coating, all other components and materials are new.

**P06** Grade C—Description—Used picture tube for resale, all significant components and materials are used.

**P07** Color Picture Tubes
Grade AA—Description—All new components and materials, including new glass envelope.

**P08** Grade A—Description—Used glass envelope, new or used shadow mask, all other components and materials are new.

**P09** Grade B—Description—New electron gun, all other components and materials are used.

**P10** Grade C—Description—Used picture tube for resale, all significant components and materials are used.

**P11** (b) The fact that a used picture tube has been rejuvenated, or has a new or used brightener attached to it, or has fresh paint or coating on the outside, or any combination of the above, shall not change its status or description as a Grade C picture tube, and the terms “rebuilt” or “reconditioned” or words of like import shall not be used to describe such tube.

**P12** (c) Where a picture tube is a “second” such tube shall be designated by label as a “second” to the exclusion of any other grade designation or component description and the following additional notation shall appear verbatim on the label:
—This picture tube is a manufacturer’s reject or
second line quality tube but it is capable of
giving satisfactory performance—
-/

/-!
## Choices made where the text is open

- Color Grade B says "New electron gun, all other components and materials are used". I read this as: every other listed component and otherComponentsUsed is used, and the gun is new. A mix that does not fit gets noGradeApplies.
- The "all significant components and materials are used" fact (Grade C) is checked first, so it wins if the other flags contradict it.
- Black and white Grade A and B use only the glass, screen, aluminization, coating and other flags. The color-only fields (shadow mask, electron gun) are ignored for black and white tubes.
- For color Grade A, the shadow mask may be new or used, as the text says. Grade AA needs a new shadow mask and a new gun.
- Grade B (black and white) says "all other components and materials are new". I read that as otherComponentsUsed being false.
- A tube that is a "second" always gets `second` (P12), even if it also matches a grade.
- Whether rejuvenation or cosmetic work affects grades other than Grade C (P11 speaks only of Grade C).
- Whether a color tube with a new electron gun and all other parts used also counts as "all significant components used" (Grade C vs Grade B).
- How shadow mask or electron gun facts bear on black-and-white tubes.
-/

/-!
## Points a checker marked as unclear or missing

- allSignificantUsed is checked before the color Grade B test. A color tube with a new electron gun and everything else used is Grade B only if the user does not also set allSignificantUsed. Since the electron gun is a significant component, the two should not both be true, so the order does no harm on consistent facts.
- P01 (only manufacturers, processors and distributors are bound; the tube and its container must both be labeled), P02/P12 (the verbatim wording, including the 'second' notation) and the P11 ban on 'rebuilt'/'reconditioned' are not modeled.
- for black-and-white tubes the electron gun and shadow-mask fields are ignored, so a used B&W electron gun must be put in otherComponentsUsed. That works, but the model does not enforce it.
-/

namespace CaliforniaLaw.BPC.S17531_7

/-- Which label designation a picture tube must carry (P03-P12). -/
inductive Label where
  /-- Grade AA: all new components and materials (P03, P07). -/
  | gradeAA
  /-- Grade A (P04, P08). -/
  | gradeA
  /-- Grade B (P05, P09). -/
  | gradeB
  /-- Grade C: used tube for resale, all significant components used (P06, P10, P11). -/
  | gradeC
  /-- Labeled "second" to the exclusion of any grade, with the verbatim notation (P12). -/
  | second
  /-- The tube's mix of new and used parts matches no grade in the schedule. -/
  | noGradeApplies
  deriving DecidableEq, Repr

/-- Facts about one television picture tube (BPC 17531.7). -/
structure Case where
  /-- The tube is a color tube; false means black and white (P03, P07). -/
  isColor : Bool := false
  /-- The tube is a "second" (manufacturer's reject or second line quality) (P12). -/
  isSecond : Bool := false
  /-- The glass envelope is used (P04-P10). -/
  glassEnvelopeUsed : Bool := false
  /-- The phosphorescent viewing screen is used (P05, P09). -/
  screenUsed : Bool := false
  /-- The aluminization is used (P05, P09). -/
  aluminizationUsed : Bool := false
  /-- The internal conductive coating is used (P05, P09). -/
  internalCoatingUsed : Bool := false
  /-- Color tubes only: the shadow mask is used (P08). -/
  shadowMaskUsed : Bool := false
  /-- Color tubes only: the electron gun is new (P09). -/
  electronGunNew : Bool := true
  /-- Any other component or material, not listed above, is used (P04-P10). -/
  otherComponentsUsed : Bool := false
  /-- All significant components and materials are used (P06, P10). -/
  allSignificantUsed : Bool := false
  /-- The tube was rejuvenated, has a brightener, or fresh outside paint or coating (P11). These do not change the grade. -/
  rejuvenatedOrCosmeticWork : Bool := false
  deriving DecidableEq, Repr

/- "Where a picture tube is a 'second' such tube shall be designated by label as a 'second' to the exclusion of any other grade designation"
Black and white: AA "All new components and materials including new glass envelope"; A "Used glass envelope, all other components and materials are new"; B "Used glass envelope, used phosphorescent viewing screen, used aluminization, used internal conductive coating, all other components and materials are new"; C "Used picture tube for resale, all significant components and materials are used."
Color: AA "All new components and materials, including new glass envelope"; A "Used glass envelope, new or used shadow mask, all other components and materials are new"; B "New electron gun, all other components and materials are used"; C as above.
"(b) The fact that a used picture tube has been rejuvenated ... shall not change its status or description as a Grade C picture tube" (rejuvenatedOrCosmeticWork is ignored). -/
/-- The label designation the tube must carry under the schedule. A second gets `second`; otherwise the grade whose description matches; `noGradeApplies` if none matches. Rejuvenation or cosmetic work never changes it (P11). Does NOT cover the exact label wording or who must label. -/
def requiredLabel (c : Case) : Label :=
  if c.isSecond then Label.second
  else if c.allSignificantUsed then Label.gradeC
  else if c.isColor then
    if !c.glassEnvelopeUsed && !c.shadowMaskUsed && !c.screenUsed && !c.aluminizationUsed
        && !c.internalCoatingUsed && !c.otherComponentsUsed && c.electronGunNew then Label.gradeAA
    else if c.glassEnvelopeUsed && !c.screenUsed && !c.aluminizationUsed
        && !c.internalCoatingUsed && !c.otherComponentsUsed && c.electronGunNew then Label.gradeA
    else if c.electronGunNew && c.glassEnvelopeUsed && c.shadowMaskUsed && c.screenUsed
        && c.aluminizationUsed && c.internalCoatingUsed && c.otherComponentsUsed then Label.gradeB
    else Label.noGradeApplies
  else
    if !c.glassEnvelopeUsed && !c.screenUsed && !c.aluminizationUsed
        && !c.internalCoatingUsed && !c.otherComponentsUsed then Label.gradeAA
    else if c.glassEnvelopeUsed && !c.screenUsed && !c.aluminizationUsed
        && !c.internalCoatingUsed && !c.otherComponentsUsed then Label.gradeA
    else if c.glassEnvelopeUsed && c.screenUsed && c.aluminizationUsed
        && c.internalCoatingUsed && !c.otherComponentsUsed then Label.gradeB
    else Label.noGradeApplies

-- Tests
#guard requiredLabel {} = Label.gradeAA
#guard requiredLabel { glassEnvelopeUsed := true } = Label.gradeA
#guard requiredLabel { glassEnvelopeUsed := true, screenUsed := true, aluminizationUsed := true, internalCoatingUsed := true } = Label.gradeB
#guard requiredLabel { glassEnvelopeUsed := true, screenUsed := true } = Label.noGradeApplies
#guard requiredLabel { allSignificantUsed := true, rejuvenatedOrCosmeticWork := true } = Label.gradeC
#guard requiredLabel { isSecond := true, allSignificantUsed := true } = Label.second
#guard requiredLabel { isColor := true } = Label.gradeAA
#guard requiredLabel { isColor := true, glassEnvelopeUsed := true, shadowMaskUsed := true } = Label.gradeA
#guard requiredLabel { isColor := true, shadowMaskUsed := true } = Label.noGradeApplies
#guard requiredLabel { isColor := true, electronGunNew := true, glassEnvelopeUsed := true, shadowMaskUsed := true, screenUsed := true, aluminizationUsed := true, internalCoatingUsed := true, otherComponentsUsed := true } = Label.gradeB
#guard requiredLabel { isColor := true, electronGunNew := false, glassEnvelopeUsed := true } = Label.noGradeApplies
#guard requiredLabel { isColor := true, allSignificantUsed := true } = Label.gradeC

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- BW all new (P03): all new
#guard (requiredLabel {} == Label.gradeAA)

-- BW used glass only (P04): used glass, rest new
#guard (requiredLabel { glassEnvelopeUsed := true } == Label.gradeA)

-- BW grade B (P05): four listed used, rest new
#guard (requiredLabel { glassEnvelopeUsed := true, screenUsed := true, aluminizationUsed := true, internalCoatingUsed := true } == Label.gradeB)

-- BW B parts plus other used (P05 P06): all significant used
#guard (requiredLabel { glassEnvelopeUsed := true, screenUsed := true, aluminizationUsed := true, internalCoatingUsed := true, otherComponentsUsed := true, allSignificantUsed := true } == Label.gradeC)

-- BW glass and screen only (P04 P05): matches neither A nor B
#guard (requiredLabel { glassEnvelopeUsed := true, screenUsed := true } == Label.noGradeApplies)

-- BW screen used glass new (P03 P04): not all new, glass not used
#guard (requiredLabel { screenUsed := true } == Label.noGradeApplies)

-- BW grade C rejuvenated (P06 P11): rejuvenation does not change Grade C
#guard (requiredLabel { glassEnvelopeUsed := true, screenUsed := true, aluminizationUsed := true, internalCoatingUsed := true, otherComponentsUsed := true, allSignificantUsed := true, rejuvenatedOrCosmeticWork := true } == Label.gradeC)

-- BW second all new (P12): second excludes grade
#guard (requiredLabel { isSecond := true } == Label.second)

-- color all new (P07): all new
#guard (requiredLabel { isColor := true } == Label.gradeAA)

-- color used glass new mask (P08): used glass, new mask
#guard (requiredLabel { isColor := true, glassEnvelopeUsed := true } == Label.gradeA)

-- color used glass used mask (P08): new or used shadow mask
#guard (requiredLabel { isColor := true, glassEnvelopeUsed := true, shadowMaskUsed := true } == Label.gradeA)

-- color mask used glass new (P07 P08): not all new, glass not used
#guard (requiredLabel { isColor := true, shadowMaskUsed := true } == Label.noGradeApplies)

-- color grade B (P09): new gun, all else used
#guard (requiredLabel { isColor := true, glassEnvelopeUsed := true, screenUsed := true, aluminizationUsed := true, internalCoatingUsed := true, shadowMaskUsed := true, otherComponentsUsed := true } == Label.gradeB)

-- color B but mask new (P08 P09): B needs all other used; A needs others new
#guard (requiredLabel { isColor := true, glassEnvelopeUsed := true, screenUsed := true, aluminizationUsed := true, internalCoatingUsed := true, otherComponentsUsed := true } == Label.noGradeApplies)

-- color A with used gun (P08): gun used, so not all other new
#guard (requiredLabel { isColor := true, glassEnvelopeUsed := true, electronGunNew := false } == Label.noGradeApplies)

-- color grade C (P10): all significant used
#guard (requiredLabel { isColor := true, glassEnvelopeUsed := true, screenUsed := true, aluminizationUsed := true, internalCoatingUsed := true, shadowMaskUsed := true, otherComponentsUsed := true, electronGunNew := false, allSignificantUsed := true } == Label.gradeC)

-- color C rejuvenated (P10 P11): still Grade C
#guard (requiredLabel { isColor := true, glassEnvelopeUsed := true, screenUsed := true, aluminizationUsed := true, internalCoatingUsed := true, shadowMaskUsed := true, otherComponentsUsed := true, electronGunNew := false, allSignificantUsed := true, rejuvenatedOrCosmeticWork := true } == Label.gradeC)

-- color second used (P12): second to exclusion of grade
#guard (requiredLabel { isColor := true, isSecond := true, glassEnvelopeUsed := true } == Label.second)

-- BW second grade C parts (P06 P12): second overrides
#guard (requiredLabel { isSecond := true, glassEnvelopeUsed := true, screenUsed := true, aluminizationUsed := true, internalCoatingUsed := true, otherComponentsUsed := true, allSignificantUsed := true } == Label.second)

end CaliforniaLaw.BPC.S17531_7
