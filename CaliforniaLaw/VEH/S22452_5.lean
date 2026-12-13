/-!
# Vehicle Code § 22452.5

Status: **passed**

## The law

Stats. 1979, Ch. 373. In force from between 1979-01-01 and 1981-01-01 (exact day not in files).

**P01** The Department of Transportation and local authorities, with respect to highways under their respective jurisdictions, may place signs at railroad grade crossings permitting any vehicle described in subdivision (a) of Section 22452 to traverse such crossings without stopping.

**P02** Such signs shall be placed in accordance with criteria adopted by the Public Utilities Commission.

**P03** Prior to placing such signs, the Department of Transportation or local authority shall consult with the Department of the California Highway Patrol, railroad corporations involved, and the operators involved and shall secure the permission of the Public Utilities Commission if a railroad corporation under the jurisdiction of the Public Utilities Commission is affected.

**P04** Prior to permitting the placement of such signs, the Public Utilities Commission shall seek the concurrence of the Department of the California Highway Patrol.
-/

/-!
## Choices made where the text is open

- P04: must the PUC seek CHP concurrence even when no PUC-regulated railroad is affected (so the PUC grants no permission)? I require it only when a PUC-regulated railroad is affected.
- Header gap: "prior to placing" and "prior to permitting" are about timing, but the header has no dates or order fields. The flags are read as "done before placing".
- Header gap: no field for whether the PUC criteria exist or were adopted; accordsWithPUCCriteria is taken as a plain yes/no.
- "Consult with ... railroad corporations involved, and the operators involved": I require consulting the CHP, the railroads and the operators (all three), even if no railroad or operator is involved; a case with none involved would need the flags set to true by the caller.
- When no PUC-regulated railroad is affected (so no PUC permission is needed), whether the PUC's seeking CHP concurrence (P04) is still a precondition.
-/

/-!
## Points a checker marked as unclear or missing

- the PUC's duty to seek CHP concurrence (P04) is required only when PUC permission is needed, i.e. when a PUC-jurisdiction railroad is affected. This is a fair reading, since the PUC 'permits' only in that case.
-/

namespace CaliforniaLaw.VEH.S22452_5

/-- A proposed sign at a railroad grade crossing (VEH 22452.5). -/
structure Case where
  /-- P01: the placing body is the Department of Transportation or a local authority. -/
  placerIsCaltransOrLocalAuthority : Bool := false
  /-- P01: the highway is under that body's jurisdiction. -/
  highwayUnderPlacerJurisdiction : Bool := false
  /-- P01: the sign permits a vehicle described in Section 22452(a) (defined elsewhere; one yes/no field) to cross without stopping. -/
  vehicleDescribedIn22452a : Bool := false
  /-- P02: the sign is placed in accordance with Public Utilities Commission criteria. -/
  accordsWithPUCCriteria : Bool := false
  /-- P03: the placer consulted the California Highway Patrol. -/
  consultedCHP : Bool := false
  /-- P03: the placer consulted the railroad corporations involved. -/
  consultedRailroads : Bool := false
  /-- P03: the placer consulted the operators involved. -/
  consultedOperators : Bool := false
  /-- P03: a railroad corporation under PUC jurisdiction is affected. -/
  pucRegulatedRailroadAffected : Bool := false
  /-- P03: the PUC's permission has been secured. -/
  pucPermissionSecured : Bool := false
  /-- P04: before permitting, the PUC sought concurrence of the CHP. -/
  pucSoughtCHPConcurrence : Bool := false
  deriving DecidableEq, Repr

/-- True if the signs may be lawfully placed under P01-P04 (all preconditions met). Does not cover traffic liability. -/
-- P01: "The Department of Transportation and local authorities, with respect to highways under their respective jurisdictions, may place signs at railroad grade crossings permitting any vehicle described in subdivision (a) of Section 22452 to traverse such crossings without stopping."
-- P02: "Such signs shall be placed in accordance with criteria adopted by the Public Utilities Commission."
-- P03: "Prior to placing such signs, the Department of Transportation or local authority shall consult with the Department of the California Highway Patrol, railroad corporations involved, and the operators involved and shall secure the permission of the Public Utilities Commission if a railroad corporation under the jurisdiction of the Public Utilities Commission is affected."
-- P04: "Prior to permitting the placement of such signs, the Public Utilities Commission shall seek the concurrence of the Department of the California Highway Patrol."
-- Plain reading: the PUC only "permits" when a PUC-regulated railroad is affected, so the
-- concurrence step is required only then.
def mayPlaceSign (c : Case) : Bool :=
  c.placerIsCaltransOrLocalAuthority && c.highwayUnderPlacerJurisdiction && c.vehicleDescribedIn22452a
    && c.accordsWithPUCCriteria && c.consultedCHP && c.consultedRailroads && c.consultedOperators
    && (!c.pucRegulatedRailroadAffected || (c.pucPermissionSecured && c.pucSoughtCHPConcurrence))

def tBase : Case :=
  { placerIsCaltransOrLocalAuthority := true, highwayUnderPlacerJurisdiction := true,
    vehicleDescribedIn22452a := true, accordsWithPUCCriteria := true, consultedCHP := true,
    consultedRailroads := true, consultedOperators := true }

#guard mayPlaceSign tBase = true
#guard mayPlaceSign {} = false
#guard mayPlaceSign { tBase with placerIsCaltransOrLocalAuthority := false } = false
#guard mayPlaceSign { tBase with highwayUnderPlacerJurisdiction := false } = false
#guard mayPlaceSign { tBase with vehicleDescribedIn22452a := false } = false
#guard mayPlaceSign { tBase with accordsWithPUCCriteria := false } = false
#guard mayPlaceSign { tBase with consultedCHP := false } = false
#guard mayPlaceSign { tBase with consultedRailroads := false } = false
#guard mayPlaceSign { tBase with consultedOperators := false } = false
#guard mayPlaceSign { tBase with pucRegulatedRailroadAffected := true } = false
#guard mayPlaceSign { tBase with pucRegulatedRailroadAffected := true, pucPermissionSecured := true } = false
#guard mayPlaceSign { tBase with pucRegulatedRailroadAffected := true, pucSoughtCHPConcurrence := true } = false
#guard mayPlaceSign { tBase with pucRegulatedRailroadAffected := true, pucPermissionSecured := true, pucSoughtCHPConcurrence := true } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions met, PUC railroad affected (P01 P02 P03 P04): every precondition satisfied
#guard (mayPlaceSign {placerIsCaltransOrLocalAuthority := true, highwayUnderPlacerJurisdiction := true, vehicleDescribedIn22452a := true, accordsWithPUCCriteria := true, consultedCHP := true, consultedRailroads := true, consultedOperators := true, pucRegulatedRailroadAffected := true, pucPermissionSecured := true, pucSoughtCHPConcurrence := true} == true)

-- no PUC railroad affected, no permission (P03): permission needed only if PUC railroad affected
#guard (mayPlaceSign {placerIsCaltransOrLocalAuthority := true, highwayUnderPlacerJurisdiction := true, vehicleDescribedIn22452a := true, accordsWithPUCCriteria := true, consultedCHP := true, consultedRailroads := true, consultedOperators := true, pucRegulatedRailroadAffected := false, pucPermissionSecured := false, pucSoughtCHPConcurrence := true} == true)

-- PUC railroad affected, no permission (P03): must secure PUC permission
#guard (mayPlaceSign {placerIsCaltransOrLocalAuthority := true, highwayUnderPlacerJurisdiction := true, vehicleDescribedIn22452a := true, accordsWithPUCCriteria := true, consultedCHP := true, consultedRailroads := true, consultedOperators := true, pucRegulatedRailroadAffected := true, pucPermissionSecured := false, pucSoughtCHPConcurrence := true} == false)

-- PUC permission without seeking CHP concurrence (P04): PUC must seek CHP concurrence before permitting
#guard (mayPlaceSign {placerIsCaltransOrLocalAuthority := true, highwayUnderPlacerJurisdiction := true, vehicleDescribedIn22452a := true, accordsWithPUCCriteria := true, consultedCHP := true, consultedRailroads := true, consultedOperators := true, pucRegulatedRailroadAffected := true, pucPermissionSecured := true, pucSoughtCHPConcurrence := false} == false)

-- wrong placer (P01): only Caltrans or local authorities
#guard (mayPlaceSign {placerIsCaltransOrLocalAuthority := false, highwayUnderPlacerJurisdiction := true, vehicleDescribedIn22452a := true, accordsWithPUCCriteria := true, consultedCHP := true, consultedRailroads := true, consultedOperators := true, pucRegulatedRailroadAffected := true, pucPermissionSecured := true, pucSoughtCHPConcurrence := true} == false)

-- outside jurisdiction (P01): highways under their jurisdiction
#guard (mayPlaceSign {placerIsCaltransOrLocalAuthority := true, highwayUnderPlacerJurisdiction := false, vehicleDescribedIn22452a := true, accordsWithPUCCriteria := true, consultedCHP := true, consultedRailroads := true, consultedOperators := true, pucRegulatedRailroadAffected := true, pucPermissionSecured := true, pucSoughtCHPConcurrence := true} == false)

-- vehicle not described in 22452(a) (P01): signs are for 22452(a) vehicles
#guard (mayPlaceSign {placerIsCaltransOrLocalAuthority := true, highwayUnderPlacerJurisdiction := true, vehicleDescribedIn22452a := false, accordsWithPUCCriteria := true, consultedCHP := true, consultedRailroads := true, consultedOperators := true, pucRegulatedRailroadAffected := true, pucPermissionSecured := true, pucSoughtCHPConcurrence := true} == false)

-- not per PUC criteria (P02): shall be placed per PUC criteria
#guard (mayPlaceSign {placerIsCaltransOrLocalAuthority := true, highwayUnderPlacerJurisdiction := true, vehicleDescribedIn22452a := true, accordsWithPUCCriteria := false, consultedCHP := true, consultedRailroads := true, consultedOperators := true, pucRegulatedRailroadAffected := true, pucPermissionSecured := true, pucSoughtCHPConcurrence := true} == false)

-- CHP not consulted (P03): must consult CHP
#guard (mayPlaceSign {placerIsCaltransOrLocalAuthority := true, highwayUnderPlacerJurisdiction := true, vehicleDescribedIn22452a := true, accordsWithPUCCriteria := true, consultedCHP := false, consultedRailroads := true, consultedOperators := true, pucRegulatedRailroadAffected := true, pucPermissionSecured := true, pucSoughtCHPConcurrence := true} == false)

-- railroads not consulted (P03): must consult railroads
#guard (mayPlaceSign {placerIsCaltransOrLocalAuthority := true, highwayUnderPlacerJurisdiction := true, vehicleDescribedIn22452a := true, accordsWithPUCCriteria := true, consultedCHP := true, consultedRailroads := false, consultedOperators := true, pucRegulatedRailroadAffected := true, pucPermissionSecured := true, pucSoughtCHPConcurrence := true} == false)

-- operators not consulted (P03): must consult operators
#guard (mayPlaceSign {placerIsCaltransOrLocalAuthority := true, highwayUnderPlacerJurisdiction := true, vehicleDescribedIn22452a := true, accordsWithPUCCriteria := true, consultedCHP := true, consultedRailroads := true, consultedOperators := false, pucRegulatedRailroadAffected := true, pucPermissionSecured := true, pucSoughtCHPConcurrence := true} == false)

-- no PUC railroad, CHP not consulted (P03): consultation always required
#guard (mayPlaceSign {placerIsCaltransOrLocalAuthority := true, highwayUnderPlacerJurisdiction := true, vehicleDescribedIn22452a := true, accordsWithPUCCriteria := true, consultedCHP := false, consultedRailroads := true, consultedOperators := true, pucRegulatedRailroadAffected := false, pucPermissionSecured := false, pucSoughtCHPConcurrence := true} == false)

-- all false (P01): no preconditions met
#guard (mayPlaceSign {} == false)

end CaliforniaLaw.VEH.S22452_5
