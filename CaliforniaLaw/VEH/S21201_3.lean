/-!
# Vehicle Code § 21201.3

Status: **passed**

## The law

Stats. 1998, Ch. 877, Sec. 65 (AB 2132, 1997-98 session). In force from 1999-01-01.

**P01** (a) A bicycle or motorized bicycle used by a peace officer, as defined in Section 830.1 of, subdivision (a), (b), (c), (d), (e), (f), (g), or (i) of Section 830.2 of, subdivision (b) or (d) of Section 830.31 of, subdivision (a) or (b) of Section 830.32 of, Section 830.33 of, subdivision (a) of Section 830.36 of, subdivision (a) of Section 830.4 of, or Section 830.6 of, the Penal Code, in the performance of the peace officer’s duties, may display a steady or flashing blue warning light that is visible from the front, sides, or rear of the bicycle or motorized bicycle.

**P02** (b) No person shall display a steady or flashing blue warning light on a bicycle or motorized bicycle except as authorized under subdivision (a).
-/

/-!
## Choices made where the text is open

- Subdivision (a) says the light is visible "from the front, sides, or rear". The header has no field for visibility, so I do not require it.
- If the vehicle is not a bicycle or motorized bicycle, this section says nothing, but I return true only when no blue light is displayed and false if one is shown. Please confirm that a blue light on a non-bicycle should be reported as not lawful under this section.
- The cross-reference list of peace officer categories is taken from the one header field userIsListedPeaceOfficer; the list itself is not checked.
- A blue light on a vehicle that is not a bicycle or motorized bicycle: this section neither authorizes nor prohibits it, so "lawful" is not settled by the words.
-/

/-!
## Points a checker marked as unclear or missing

- the list of qualifying Penal Code provisions (830.1; 830.2(a)-(g),(i); 830.31(b),(d); 830.32(a),(b); 830.33; 830.36(a); 830.4(a); 830.6) is collapsed into one Bool userIsListedPeaceOfficer, so the model itself cannot tell e.g. an 830.2(h) or 830.36(b) officer (not authorized) from a listed one; correctness depends on the caller setting the fact.
- the light being steady or flashing and blue is folded into displaysBlueWarningLight; a non-blue light is outside the section and must be entered as false.
-/

namespace CaliforniaLaw.VEH.S21201_3

/-- A blue warning light on a bicycle (P01-P02). -/
structure Case where
  /-- The vehicle is a bicycle or motorized bicycle (P01). -/
  isBicycleOrMotorizedBicycle : Bool := true
  /-- The user is a peace officer in one of the Penal Code categories listed in P01 (830.1; 830.2(a)-(g),(i); 830.31(b),(d); 830.32(a),(b); 830.33; 830.36(a); 830.4(a); 830.6). One yes/no for the cross-reference. -/
  userIsListedPeaceOfficer : Bool := false
  /-- The bicycle is being used in the performance of the peace officer's duties (P01). -/
  usedInPerformanceOfDuties : Bool := false
  /-- A steady or flashing blue warning light is displayed on the bicycle (P02). -/
  displaysBlueWarningLight : Bool := false
  deriving DecidableEq, Repr

/-- True if displaying the blue warning light on this bicycle is lawful: it is displayed by a listed peace officer using the bicycle
in the performance of duties (P01); a blue light displayed otherwise is prohibited (P02). Returns true when no blue light is displayed. -/
-- P01: "A bicycle or motorized bicycle used by a peace officer, ... in the performance of the
-- peace officer's duties, may display a steady or flashing blue warning light"
-- P02: "No person shall display a steady or flashing blue warning light on a bicycle or motorized
-- bicycle except as authorized under subdivision (a)."
-- Reading: a non-bicycle is outside this section, so true (not prohibited here).
def blueLightLawful (c : Case) : Bool :=
  !c.isBicycleOrMotorizedBicycle || !c.displaysBlueWarningLight ||
    (c.userIsListedPeaceOfficer && c.usedInPerformanceOfDuties)

#guard blueLightLawful {} == true
#guard blueLightLawful { displaysBlueWarningLight := true } == false
#guard blueLightLawful { displaysBlueWarningLight := true, userIsListedPeaceOfficer := true } == false
#guard blueLightLawful { displaysBlueWarningLight := true, usedInPerformanceOfDuties := true } == false
#guard blueLightLawful { displaysBlueWarningLight := true, userIsListedPeaceOfficer := true, usedInPerformanceOfDuties := true } == true
#guard blueLightLawful { isBicycleOrMotorizedBicycle := false, displaysBlueWarningLight := true } == true
#guard blueLightLawful { userIsListedPeaceOfficer := true, usedInPerformanceOfDuties := true } == true
#guard blueLightLawful { displaysBlueWarningLight := false, usedInPerformanceOfDuties := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no light (P02): nothing displayed
#guard (blueLightLawful {} == true)

-- officer on duty with light (P01): authorized under (a)
#guard (blueLightLawful {userIsListedPeaceOfficer := true, usedInPerformanceOfDuties := true, displaysBlueWarningLight := true} == true)

-- officer off duty with light (P01 P02): not in performance of duties
#guard (blueLightLawful {userIsListedPeaceOfficer := true, usedInPerformanceOfDuties := false, displaysBlueWarningLight := true} == false)

-- non-listed person with light (P02): not a listed peace officer
#guard (blueLightLawful {userIsListedPeaceOfficer := false, usedInPerformanceOfDuties := true, displaysBlueWarningLight := true} == false)

-- civilian with light (P02): prohibited
#guard (blueLightLawful {displaysBlueWarningLight := true} == false)

-- officer on duty no light (P01): nothing displayed
#guard (blueLightLawful {userIsListedPeaceOfficer := true, usedInPerformanceOfDuties := true} == true)

-- officer off duty no light (P02): nothing displayed
#guard (blueLightLawful {userIsListedPeaceOfficer := true} == true)

-- civilian no light (P02): nothing displayed
#guard (blueLightLawful {usedInPerformanceOfDuties := true} == true)

-- motorized bicycle officer on duty (P01): authorized
#guard (blueLightLawful {isBicycleOrMotorizedBicycle := true, userIsListedPeaceOfficer := true, usedInPerformanceOfDuties := true, displaysBlueWarningLight := true} == true)

-- bicycle civilian explicit (P02): prohibited
#guard (blueLightLawful {isBicycleOrMotorizedBicycle := true, userIsListedPeaceOfficer := false, usedInPerformanceOfDuties := false, displaysBlueWarningLight := true} == false)

-- decide form officer off duty (P02): not in performance of duties
#guard (decide (blueLightLawful {userIsListedPeaceOfficer := true, displaysBlueWarningLight := true} = false))

-- explicit no light all false (P02): nothing displayed
#guard (blueLightLawful {isBicycleOrMotorizedBicycle := true, displaysBlueWarningLight := false} == true)

-- audit 1 case 0 (whole section): The only prohibition in the section applies to a light on a bicycle or motorized bicycle. If the vehicle is neither, this section forbids nothing, so the display is not unlawful under it. Other laws may cover blue lights on other vehicles, but they are not in this section.
#guard (blueLightLawful { isBicycleOrMotorizedBicycle := false, displaysBlueWarningLight := true })

end CaliforniaLaw.VEH.S21201_3
