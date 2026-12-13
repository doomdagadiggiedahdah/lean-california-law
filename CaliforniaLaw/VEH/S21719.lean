/-!
# Vehicle Code § 21719

Status: **passed**

## The law

Stats. 2016, Ch. 208, Sec. 14 (AB 2906, 2015-16 session). In force from 2017-01-01.

**P01** (a) Notwithstanding any other law, in the event of an emergency occurring on a roadway that requires the rapid removal of impediments to traffic or the rendering of assistance to a disabled vehicle obstructing a roadway, a tow truck driver who is operating under an agreement with the law enforcement agency responsible for investigating traffic collisions on the roadway, summoned by the owner or operator of a vehicle involved in a collision or that is otherwise disabled on the roadway, or operating pursuant to subdivision (a) of Section 2430.1 may utilize the center median or right shoulder of a roadway if all of the following conditions are met:

**P02** (1) A peace officer employed by the investigating law enforcement agency is at
the scene of the roadway obstruction and has determined that the obstruction has caused an unnecessary delay to motorists using the roadway.

**P03** (2) A peace officer employed by the investigating law enforcement agency has determined that a tow truck can provide emergency roadside assistance by removing the disabled vehicle and gives explicit permission to the tow truck driver allowing the utilization of the center median or right shoulder of the roadway.

**P04** (3) The tow truck is not operated on the center median or right shoulder at a speed greater than what is reasonable or prudent having due regard for weather, visibility, the traffic on, and the surface and width of, the roadway, and in no event at a speed that endangers the safety of persons or property.

**P05** (4) The tow truck displays flashing amber warning lamps to the
front, rear, and both sides while driving in the center median or right shoulder of a roadway pursuant to this section.

**P06** (b) For purposes of this section, “utilize the center median” includes making a U-turn across the center median.
-/

/-!
## Choices made where the text is open

- The three driver descriptions (agreement, summoned, 2430.1(a)) are read as alternatives; the text could be read as requiring the agreement in every case with "summoned" as an extra clause.
- Condition (2) is read as two things both required: the officer's determination and explicit permission.
- The header has no field for "the officer is employed by the investigating agency"; it is folded into the officer fields.
-/

/-!
## Points a checker marked as unclear or missing

- The P02 field merges 'officer at the scene' and 'officer determined unnecessary delay' into one Bool. Both are required, so this is equivalent if the field is set only when both hold.
- The P04 field merges 'not greater than reasonable or prudent' and 'never endangers persons or property' into one Bool. Both are required, and the merge is equivalent.
- The model has no field for which part of the roadway is used (center median, right shoulder, or something else such as the left shoulder). The function assumes the median or right shoulder. Use of any other area is outside the section but cannot be expressed.
-/

namespace CaliforniaLaw.VEH.S21719

/-- Facts about a tow truck driver using a center median or right shoulder. -/
structure Case where
  /-- An emergency on the roadway requires rapid removal of impediments to traffic or assistance to a
  disabled vehicle obstructing the roadway (P01). -/
  emergencyOnRoadway : Bool := false
  /-- Driver operates under an agreement with the law enforcement agency responsible for investigating
  traffic collisions on the roadway (P01). -/
  underAgreementWithAgency : Bool := false
  /-- Driver was summoned by the owner or operator of a vehicle in a collision or otherwise disabled
  on the roadway (P01). -/
  summonedByOwnerOrOperator : Bool := false
  /-- Driver is operating pursuant to Section 2430.1(a) (P01). -/
  operatingUnderSection2430_1a : Bool := false
  /-- A peace officer employed by the investigating agency is at the scene and has determined the
  obstruction has caused unnecessary delay to motorists (P02). -/
  officerAtSceneDeterminedDelay : Bool := false
  /-- A peace officer employed by the investigating agency determined a tow truck can provide emergency
  roadside assistance by removing the disabled vehicle (P03). -/
  officerDeterminedTowCanHelp : Bool := false
  /-- That officer gave explicit permission to use the center median or right shoulder (P03). -/
  officerGaveExplicitPermission : Bool := false
  /-- Tow truck speed on the median or shoulder is not greater than reasonable or prudent for weather,
  visibility, traffic, and road surface and width, and does not endanger persons or property (P04). -/
  speedReasonableAndSafe : Bool := false
  /-- Truck displays flashing amber warning lamps to the front, rear and both sides (P05). -/
  flashingAmberLampsAllSides : Bool := false
  deriving DecidableEq, Repr

/-- 1 if the tow truck driver may utilize the center median (including a U-turn across it) or right
shoulder under this section: the emergency exists, the driver qualifies by agreement, summons or
2430.1(a), and all four numbered conditions are met; else 0. Does not cover other laws or liability. -/
-- "in the event of an emergency ... a tow truck driver who is operating under an agreement with the law enforcement agency ..., summoned by the owner or operator ..., or operating pursuant to subdivision (a) of Section 2430.1 may utilize the center median or right shoulder of a roadway if all of the following conditions are met: (1) ... (2) ... (3) ... (4) ..."
-- (b) "'utilize the center median' includes making a U-turn across the center median." (same permission)
-- Plain reading: the three qualifying routes are alternatives (any one suffices).
def mayUtilizeMedianOrShoulder (c : Case) : Nat :=
  if c.emergencyOnRoadway &&
     (c.underAgreementWithAgency || c.summonedByOwnerOrOperator || c.operatingUnderSection2430_1a) &&
     c.officerAtSceneDeterminedDelay &&
     c.officerDeterminedTowCanHelp && c.officerGaveExplicitPermission &&
     c.speedReasonableAndSafe && c.flashingAmberLampsAllSides then 1 else 0

def allOk : Case :=
  { emergencyOnRoadway := true, underAgreementWithAgency := true,
    officerAtSceneDeterminedDelay := true, officerDeterminedTowCanHelp := true,
    officerGaveExplicitPermission := true, speedReasonableAndSafe := true,
    flashingAmberLampsAllSides := true }

#guard mayUtilizeMedianOrShoulder allOk == 1
#guard mayUtilizeMedianOrShoulder { allOk with emergencyOnRoadway := false } == 0
#guard mayUtilizeMedianOrShoulder { allOk with underAgreementWithAgency := false } == 0
#guard mayUtilizeMedianOrShoulder { allOk with underAgreementWithAgency := false, summonedByOwnerOrOperator := true } == 1
#guard mayUtilizeMedianOrShoulder { allOk with underAgreementWithAgency := false, operatingUnderSection2430_1a := true } == 1
#guard mayUtilizeMedianOrShoulder { allOk with officerAtSceneDeterminedDelay := false } == 0
#guard mayUtilizeMedianOrShoulder { allOk with officerDeterminedTowCanHelp := false } == 0
#guard mayUtilizeMedianOrShoulder { allOk with officerGaveExplicitPermission := false } == 0
#guard mayUtilizeMedianOrShoulder { allOk with speedReasonableAndSafe := false } == 0
#guard mayUtilizeMedianOrShoulder { allOk with flashingAmberLampsAllSides := false } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all met, under agreement (P01 P02 P03 P04 P05): agreement qualifies; all conditions met
#guard (mayUtilizeMedianOrShoulder {emergencyOnRoadway := true, underAgreementWithAgency := true, officerAtSceneDeterminedDelay := true, officerDeterminedTowCanHelp := true, officerGaveExplicitPermission := true, speedReasonableAndSafe := true, flashingAmberLampsAllSides := true} == 1)

-- all met, summoned by owner (P01 P02 P03 P04 P05): summons qualifies
#guard (mayUtilizeMedianOrShoulder {emergencyOnRoadway := true, summonedByOwnerOrOperator := true, officerAtSceneDeterminedDelay := true, officerDeterminedTowCanHelp := true, officerGaveExplicitPermission := true, speedReasonableAndSafe := true, flashingAmberLampsAllSides := true} == 1)

-- all met, under 2430.1(a) (P01 P02 P03 P04 P05): 2430.1(a) qualifies
#guard (mayUtilizeMedianOrShoulder {emergencyOnRoadway := true, operatingUnderSection2430_1a := true, officerAtSceneDeterminedDelay := true, officerDeterminedTowCanHelp := true, officerGaveExplicitPermission := true, speedReasonableAndSafe := true, flashingAmberLampsAllSides := true} == 1)

-- all three qualifications (P01): any of the three suffices
#guard (mayUtilizeMedianOrShoulder {emergencyOnRoadway := true, underAgreementWithAgency := true, summonedByOwnerOrOperator := true, operatingUnderSection2430_1a := true, officerAtSceneDeterminedDelay := true, officerDeterminedTowCanHelp := true, officerGaveExplicitPermission := true, speedReasonableAndSafe := true, flashingAmberLampsAllSides := true} == 1)

-- no qualification (P01): driver must be under agreement, summoned, or under 2430.1(a)
#guard (mayUtilizeMedianOrShoulder {emergencyOnRoadway := true, officerAtSceneDeterminedDelay := true, officerDeterminedTowCanHelp := true, officerGaveExplicitPermission := true, speedReasonableAndSafe := true, flashingAmberLampsAllSides := true} == 0)

-- no emergency (P01): only in the event of an emergency
#guard (mayUtilizeMedianOrShoulder {emergencyOnRoadway := false, underAgreementWithAgency := true, officerAtSceneDeterminedDelay := true, officerDeterminedTowCanHelp := true, officerGaveExplicitPermission := true, speedReasonableAndSafe := true, flashingAmberLampsAllSides := true} == 0)

-- no officer delay determination (P02): condition (1) not met
#guard (mayUtilizeMedianOrShoulder {emergencyOnRoadway := true, underAgreementWithAgency := true, officerAtSceneDeterminedDelay := false, officerDeterminedTowCanHelp := true, officerGaveExplicitPermission := true, speedReasonableAndSafe := true, flashingAmberLampsAllSides := true} == 0)

-- officer did not determine tow can help (P03): condition (2) not met
#guard (mayUtilizeMedianOrShoulder {emergencyOnRoadway := true, underAgreementWithAgency := true, officerAtSceneDeterminedDelay := true, officerDeterminedTowCanHelp := false, officerGaveExplicitPermission := true, speedReasonableAndSafe := true, flashingAmberLampsAllSides := true} == 0)

-- no explicit permission (P03): condition (2) requires explicit permission
#guard (mayUtilizeMedianOrShoulder {emergencyOnRoadway := true, summonedByOwnerOrOperator := true, officerAtSceneDeterminedDelay := true, officerDeterminedTowCanHelp := true, officerGaveExplicitPermission := false, speedReasonableAndSafe := true, flashingAmberLampsAllSides := true} == 0)

-- unsafe speed (P04): condition (3) not met
#guard (mayUtilizeMedianOrShoulder {emergencyOnRoadway := true, underAgreementWithAgency := true, officerAtSceneDeterminedDelay := true, officerDeterminedTowCanHelp := true, officerGaveExplicitPermission := true, speedReasonableAndSafe := false, flashingAmberLampsAllSides := true} == 0)

-- no amber lamps (P05): condition (4) not met
#guard (mayUtilizeMedianOrShoulder {emergencyOnRoadway := true, operatingUnderSection2430_1a := true, officerAtSceneDeterminedDelay := true, officerDeterminedTowCanHelp := true, officerGaveExplicitPermission := true, speedReasonableAndSafe := true, flashingAmberLampsAllSides := false} == 0)

-- only qualification and emergency (P01): all four numbered conditions required
#guard (mayUtilizeMedianOrShoulder {emergencyOnRoadway := true, underAgreementWithAgency := true, summonedByOwnerOrOperator := true} == 0)

-- default facts (P01): nothing met
#guard (mayUtilizeMedianOrShoulder {} == 0)

end CaliforniaLaw.VEH.S21719
