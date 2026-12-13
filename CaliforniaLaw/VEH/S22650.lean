/-!
# Vehicle Code § 22650

Status: **passed**

## The law

Stats. 2018, Ch. 592, Sec. 1 (AB 2876, 2017-18 session). In force from 2019-01-01.

**P01** (a) It is unlawful for a peace officer or an unauthorized person to remove an unattended vehicle from a highway to a garage or to any other place, except as provided in this code.

**P02** (b) Any removal of a vehicle is a seizure under the Fourth Amendment of the Constitution of the United States and Section 13 of Article I of the California Constitution, and shall be
reasonable and subject to the limits set forth in Fourth Amendment jurisprudence.

**P03** A removal pursuant to an authority, including, but not limited to, as provided in Section 22651, that is based on community caretaking, is only reasonable if the removal is necessary to achieve the community caretaking need, such as ensuring the safe flow of traffic or protecting property from theft or vandalism.

**P04** (c) Those law enforcement and other agencies identified in this chapter as having the authority to remove vehicles shall also have the authority to provide hearings in compliance with the provisions of Section 22852.

**P05** During these hearings the storing agency shall have the burden of establishing the authority for, and the validity of, the removal.

**P06** (d) This section does not prevent a review or other action as may be permitted by the laws of this state by a court of competent jurisdiction.
-/

/-!
## Choices made where the text is open

- Whether a removal is reasonable under Fourth Amendment jurisprudence is left to a court; the header uses one yes/no field.
- The header has no field saying that a removal took place at all (apart from the unattended-highway flag); the rule treats an unreasonable removal as unlawful whenever the flags say so. A person should confirm whether such a flag is missing.
- Subdivision (b) says a removal "shall be reasonable"; it is read as making an unreasonable removal unlawful, though the text does not state a consequence.
- Community caretaking necessity is read as a necessary condition only; it is not sufficient on its own for reasonableness.
-/

/-!
## Points a checker marked as unclear or missing

- Fourth Amendment reasonableness is a single input that defaults to true. The section leaves this to case law.
-/

namespace CaliforniaLaw.VEH.S22650

/-- Facts about a vehicle removal (VEH 22650). -/
structure Case where
  /-- The vehicle was unattended and removed from a highway to a garage or other place (P01). -/
  unattendedVehicleRemovedFromHighway : Bool := false
  /-- The remover is a peace officer or an unauthorized person (P01). -/
  removerIsOfficerOrUnauthorized : Bool := false
  /-- The removal is permitted by another provision of the Vehicle Code (P01 "except as provided in this code"). -/
  authorizedByCode : Bool := false
  /-- The removal is based on community caretaking (P03). -/
  basedOnCommunityCaretaking : Bool := false
  /-- The removal was necessary to achieve the community caretaking need, e.g. safe traffic flow or protecting property from theft or vandalism (P03). -/
  necessaryForCaretakingNeed : Bool := false
  /-- The removal is otherwise reasonable under Fourth Amendment jurisprudence (P02); a single yes/no left to the courts. -/
  reasonableUnderFourthAmendment : Bool := true
  deriving DecidableEq, Repr

/-- True if the removal is unlawful under this section: either an unauthorized removal by a peace officer/unauthorized person of an unattended vehicle from a highway not permitted by the code (P01), or a removal that is not reasonable (P02), including a community-caretaking removal that was not necessary (P03). Does NOT cover hearings or who bears the burden (P04-P05). -/
-- (a) "It is unlawful for a peace officer or an unauthorized person to remove an unattended vehicle
-- from a highway to a garage or to any other place, except as provided in this code."
-- (b) "Any removal of a vehicle is a seizure ... and shall be reasonable ..." and "A removal ...
-- based on community caretaking, is only reasonable if the removal is necessary to achieve the
-- community caretaking need".
-- Unlawful if any of the three limbs holds.
def removalUnlawful (c : Case) : Bool :=
  let limbA := c.unattendedVehicleRemovedFromHighway && c.removerIsOfficerOrUnauthorized && !c.authorizedByCode
  let limbB := !c.reasonableUnderFourthAmendment
  let limbC := c.basedOnCommunityCaretaking && !c.necessaryForCaretakingNeed
  limbA || limbB || limbC

#guard removalUnlawful {} = false
#guard removalUnlawful { unattendedVehicleRemovedFromHighway := true, removerIsOfficerOrUnauthorized := true } = true
#guard removalUnlawful { unattendedVehicleRemovedFromHighway := true, removerIsOfficerOrUnauthorized := true, authorizedByCode := true } = false
#guard removalUnlawful { unattendedVehicleRemovedFromHighway := true, removerIsOfficerOrUnauthorized := false } = false
#guard removalUnlawful { unattendedVehicleRemovedFromHighway := false, removerIsOfficerOrUnauthorized := true } = false
#guard removalUnlawful { reasonableUnderFourthAmendment := false } = true
#guard removalUnlawful { basedOnCommunityCaretaking := true } = true
#guard removalUnlawful { basedOnCommunityCaretaking := true, necessaryForCaretakingNeed := true } = false
#guard removalUnlawful { necessaryForCaretakingNeed := false } = false
#guard removalUnlawful { basedOnCommunityCaretaking := true, necessaryForCaretakingNeed := true, reasonableUnderFourthAmendment := false } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- plain unlawful removal (P01): peace officer removal not provided by code
#guard (removalUnlawful {unattendedVehicleRemovedFromHighway := true, removerIsOfficerOrUnauthorized := true, authorizedByCode := false} == true)

-- authorized by code (P01): except as provided in this code
#guard (removalUnlawful {unattendedVehicleRemovedFromHighway := true, removerIsOfficerOrUnauthorized := true, authorizedByCode := true} == false)

-- not officer or unauthorized (P01): P01 covers officers and unauthorized persons
#guard (removalUnlawful {unattendedVehicleRemovedFromHighway := true, removerIsOfficerOrUnauthorized := false, authorizedByCode := false} == false)

-- not unattended highway vehicle (P01): P01 covers unattended vehicles on highway
#guard (removalUnlawful {unattendedVehicleRemovedFromHighway := false, removerIsOfficerOrUnauthorized := true, authorizedByCode := false} == false)

-- default (P01 P02): nothing unlawful
#guard (removalUnlawful {} == false)

-- unreasonable (P02): any removal must be reasonable
#guard (removalUnlawful {authorizedByCode := true, reasonableUnderFourthAmendment := false} == true)

-- authorized but unreasonable by officer (P01 P02): code authority does not cure unreasonableness
#guard (removalUnlawful {unattendedVehicleRemovedFromHighway := true, removerIsOfficerOrUnauthorized := true, authorizedByCode := true, reasonableUnderFourthAmendment := false} == true)

-- caretaking not necessary (P03): only reasonable if necessary
#guard (removalUnlawful {unattendedVehicleRemovedFromHighway := true, removerIsOfficerOrUnauthorized := true, authorizedByCode := true, basedOnCommunityCaretaking := true, necessaryForCaretakingNeed := false} == true)

-- caretaking necessary (P03): necessary, reasonable, authorized
#guard (removalUnlawful {unattendedVehicleRemovedFromHighway := true, removerIsOfficerOrUnauthorized := true, authorizedByCode := true, basedOnCommunityCaretaking := true, necessaryForCaretakingNeed := true} == false)

-- caretaking necessary but unreasonable (P02 P03): necessity is required, not sufficient
#guard (removalUnlawful {authorizedByCode := true, basedOnCommunityCaretaking := true, necessaryForCaretakingNeed := true, reasonableUnderFourthAmendment := false} == true)

-- not caretaking, necessity flag false (P03): necessity test only for caretaking removals
#guard (removalUnlawful {unattendedVehicleRemovedFromHighway := true, removerIsOfficerOrUnauthorized := true, authorizedByCode := true, basedOnCommunityCaretaking := false, necessaryForCaretakingNeed := false} == false)

-- caretaking unnecessary, not P01 removal (P02 P03): any removal must be reasonable
#guard (removalUnlawful {basedOnCommunityCaretaking := true, necessaryForCaretakingNeed := false} == true)

-- unauthorized and unnecessary caretaking (P01 P03): both grounds
#guard (removalUnlawful {unattendedVehicleRemovedFromHighway := true, removerIsOfficerOrUnauthorized := true, basedOnCommunityCaretaking := true, necessaryForCaretakingNeed := false} == true)

end CaliforniaLaw.VEH.S22650
