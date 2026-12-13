/-!
# Labor Code § 1031

Status: **passed**

## The law

Stats. 2019, Ch. 720, Sec. 2 (SB 142, 2019-20 session). In force from 2020-01-01.

**P01** (a) An employer shall provide an employee with the use of a room or other location for the employee to express milk in private.

**P02** The room or location may include the place where the employee normally works if it otherwise meets the requirements of this section.

**P03** (b) A lactation room or location shall not be a bathroom and shall be in close proximity to the employee’s work area, shielded from view, and free from intrusion while the employee is expressing milk.

**P04** (c) A lactation room or location shall comply with all of the following requirements:

**P05** (1) Be safe, clean, and free of hazardous materials, as defined in Section 6382.

**P06** (2) Contain a surface to place a breast pump and personal items.

**P07** (3) Contain a place to sit.

**P08** (4) Have access to electricity or alternative devices, including, but not limited to, extension cords or charging stations, needed to operate an electric or battery-powered breast pump.

**P09** (d) The employer shall provide access to a sink with running water and a refrigerator suitable for storing milk in close proximity to the employee’s
workspace.

**P10** If a refrigerator cannot be provided, an employer may provide another cooling device suitable for storing milk, such as an employer-provided cooler.

**P11** (e) Where a multipurpose room is used for lactation, among other uses, the use of the room for lactation shall take precedence over the other uses, but only for the time it is in use for lactation purposes.

**P12** (f) (1) An employer in a multitenant building or multiemployer worksite may comply with this section by providing a space shared among multiple employers within the building or worksite if the employer cannot provide a lactation location within the employer’s own workspace.

**P13** (2) Employers or general contractors coordinating a multiemployer
worksite shall either provide lactation accommodations or provide a safe and secure location for a subcontractor employer to provide lactation accommodations on the worksite, within two business days, upon written request of any subcontractor employer with an employee that requests an accommodation.

**P14** (g) An agricultural employer, as defined in Section 1140.4, shall be deemed to be in compliance with this section if the agricultural employer provides an employee wanting to express milk with a private, enclosed, and shaded space, including, but not limited to, an air-conditioned cab of a truck or tractor.

**P15** (h) An employer may comply with this section by designating a lactation location that is temporary, due to operational, financial, or space limitations.

**P16** These temporary spaces
shall not be a bathroom and shall be in close proximity to the employee’s work area, shielded from view, free from intrusion while the employee is expressing milk, and otherwise compliant with this section.

**P17** (i) An employer that employs fewer than 50 employees may be exempt from a requirement of this section if it can demonstrate that a requirement would impose an undue hardship by causing
the employer significant difficulty or expense when considered in relation to the size, financial resources, nature, or structure of the employer’s business.

**P18** If that employer can demonstrate that the requirement to provide an employee with the use of a room or other location, other than a bathroom, would impose such undue hardship, the employer shall make reasonable efforts to provide the employee with the use of a room or other location, other than a toilet stall, in close proximity to the employee’s work area, for the employee to express milk in private.
-/

/-!
## Choices made where the text is open

- P12: if an employer uses a shared space although it could provide its own location, I treat that as no location provided (non-compliant). Is that intended, or is the shared space fine whenever it meets the other requirements?
- P17: whether hardship has been "demonstrated" is left to whoever decides; I take the header list as given. Each excused requirement is excused alone, only below 50 employees.
- P17/P18: where hardship is shown for the bathroom bar or for providing a room, I require `madeReasonableEffortsAlternative`. The header has no field for "toilet stall", so that limit cannot be checked.
- P17/P18: when no location is provided and hardship is shown for providing one, I treat the location-attribute requirements (sit, surface, power and so on) as moot. Is that right?
- P01: if the employee does not want to express milk, I treat the employer as complying (no duty). The text only speaks of an employee who wants it in P14.
- P13: "within two business days" is read as 2 or fewer business days, so the third business day is late.
- P09: the sink and cooling requirements apply even when no location is provided, unless excused by hardship.
- P02: using the employee's normal workplace adds no extra condition beyond the other requirements.
- P15-P16: temporary locations must meet the same requirements; the field `isTemporaryLocation` changes nothing. The header has no field for the reason (operational, financial, space).
- Header gap: no field says whether a shared space is within the "close proximity" requirement, nor whether the employee works at a multiemployer site.
- Whether, with nothing provided and exactly 2 business days elapsed, the duty is still pending or already missed.
- Whether the employer must comply at all when the employee does not want to express milk.
- Whether, when hardship is shown for providing a room, the other location-quality requirements (shielded, surface, seat, etc.) still matter.
-/

/-!
## Points a checker marked as unclear or missing

- P18's fallback location must be 'in close proximity'. The code checks proximity separately (it can be excused on its own) rather than as part of the reasonable-efforts duty. Answers differ only when proximity is also excused for hardship.
- P18's 'other than a toilet stall' is not a fact; madeReasonableEffortsAlternative assumes it.
-/

namespace CaliforniaLaw.LAB.S1031

/-- A single requirement of the section that an undue hardship exemption can be shown for (P17). -/
inductive Requirement where
  /-- P01: provide the use of a room or other location. -/
  | provideLocation
  /-- P03: the location is not a bathroom. -/
  | notBathroom
  /-- P03: the location is in close proximity to the work area. -/
  | closeToWorkArea
  /-- P03: the location is shielded from view. -/
  | shieldedFromView
  /-- P03: the location is free from intrusion. -/
  | freeFromIntrusion
  /-- P05: safe, clean, and free of hazardous materials. -/
  | safeCleanNoHazmat
  /-- P06: a surface for a breast pump and personal items. -/
  | surface
  /-- P07: a place to sit. -/
  | seat
  /-- P08: electricity or alternative devices. -/
  | electricity
  /-- P09: a sink with running water nearby. -/
  | sink
  /-- P09-P10: a refrigerator (or other cooling device) nearby. -/
  | coolingStorage
  deriving DecidableEq, Repr

/-- Where the answer to the contractor deadline stands (P13). -/
inductive DeadlineStatus where
  /-- No duty arose: no written request from a subcontractor employer with an employee requesting accommodation, or the employer is not a coordinating contractor. -/
  | noDuty
  /-- A duty arose and was met within two business days. -/
  | met
  /-- A duty arose and two business days passed without accommodation. -/
  | missed
  /-- A duty arose, nothing is provided yet, and two business days have not yet passed. -/
  | pending
  deriving DecidableEq, Repr

/-- Facts about an employer's lactation accommodation for one employee (LAB 1031). -/
structure Case where
  /-- P01: the employee wants to express milk at work. -/
  employeeWantsToExpressMilk : Bool := true
  /-- P01-P03: the employer has provided a room or location. -/
  locationProvided : Bool := false
  /-- P02: the location is the employee's normal workplace. -/
  isNormalWorkplace : Bool := false
  /-- P03: the location is a bathroom. -/
  isBathroom : Bool := false
  /-- P03: the location is in close proximity to the employee's work area. -/
  closeToWorkArea : Bool := false
  /-- P03: shielded from view. -/
  shieldedFromView : Bool := false
  /-- P03: free from intrusion while the employee is expressing milk. -/
  freeFromIntrusion : Bool := false
  /-- P05: safe, clean, and free of hazardous materials as defined in Section 6382. -/
  safeCleanNoHazmat : Bool := false
  /-- P06: has a surface to place a breast pump and personal items. -/
  hasSurface : Bool := false
  /-- P07: has a place to sit. -/
  hasSeat : Bool := false
  /-- P08: has access to electricity or alternative devices needed to operate an electric or battery-powered pump. -/
  hasElectricity : Bool := false
  /-- P09: a sink with running water is accessible in close proximity to the employee's workspace. -/
  hasSinkNearby : Bool := false
  /-- P09: a refrigerator suitable for storing milk is provided in close proximity. -/
  hasRefrigerator : Bool := false
  /-- P10: the employer could provide a refrigerator. If true, another cooling device does not satisfy the section. -/
  refrigeratorCanBeProvided : Bool := true
  /-- P10: the employer provides another cooling device suitable for storing milk, such as a cooler. -/
  hasOtherCoolingDevice : Bool := false
  /-- P11: the location is a multipurpose room. -/
  isMultipurposeRoom : Bool := false
  /-- P11: lactation use takes precedence over other uses while the room is in lactation use. -/
  lactationTakesPrecedence : Bool := false
  /-- P12: the employer is in a multitenant building or multiemployer worksite and provides a space shared among employers. -/
  usesSharedSpace : Bool := false
  /-- P12: the employer cannot provide a lactation location within its own workspace. -/
  cannotProvideOwnLocation : Bool := false
  /-- P14: the employer is an agricultural employer as defined in Section 1140.4. -/
  isAgriculturalEmployer : Bool := false
  /-- P14: the employer provides a private, enclosed, and shaded space (such as an air-conditioned truck or tractor cab). -/
  providesPrivateEnclosedShadedSpace : Bool := false
  /-- P15-P16: the location is a temporary one designated due to operational, financial, or space limitations. It must still meet the other requirements. -/
  isTemporaryLocation : Bool := false
  /-- P17: number of employees the employer employs. The exemption is available only below 50. -/
  employeeCount : Nat := 0
  /-- P17: the requirements for which the employer has demonstrated undue hardship (significant difficulty or expense). Each listed requirement is excused; others are not. -/
  hardshipDemonstratedFor : List Requirement := []
  /-- P18: when hardship is shown for providing a room, the employer has made reasonable efforts to provide a room or location, other than a toilet stall, in close proximity to the work area to express milk in private. -/
  madeReasonableEffortsAlternative : Bool := false
  /-- P13: the employer is a general contractor or employer coordinating a multiemployer worksite. -/
  isCoordinatingContractor : Bool := false
  /-- P13: the contractor received a written request from a subcontractor employer. -/
  writtenRequestReceived : Bool := false
  /-- P13: that subcontractor employer has an employee who requests an accommodation. -/
  subcontractorEmployeeRequested : Bool := false
  /-- P13: business days elapsed since the written request (as of the time of assessment). -/
  businessDaysSinceRequest : Nat := 0
  /-- P13: if the contractor has provided lactation accommodations or a safe and secure location for the subcontractor, the number of business days after the request when it did so; none if not yet provided. -/
  providedAfterBusinessDays : Option Nat := none
  deriving DecidableEq, Repr

/- P17: "An employer that employs fewer than 50 employees may be exempt from a requirement of this
   section if it can demonstrate that a requirement would impose an undue hardship ..."
   A requirement is excused only if the employer has fewer than 50 employees and hardship was
   demonstrated for that very requirement. -/
def excused (c : Case) (r : Requirement) : Bool :=
  decide (c.employeeCount < 50) && c.hardshipDemonstratedFor.contains r

/- P12: "may comply ... by providing a space shared among multiple employers ... if the employer
   cannot provide a lactation location within the employer's own workspace."
   Reading: a shared space counts as a location only if the employer cannot provide its own. -/
def effectiveLocation (c : Case) : Bool :=
  c.locationProvided && (!c.usesSharedSpace || c.cannotProvideOwnLocation)

/- P03, P05-P08, P11, P15-P16: the location "shall not be a bathroom and shall be in close
   proximity to the employee's work area, shielded from view, and free from intrusion"; it must be
   "safe, clean, and free of hazardous materials", "contain a surface", "contain a place to sit",
   "have access to electricity or alternative devices"; a multipurpose room: "the use of the room
   for lactation shall take precedence". Temporary spaces must meet the same requirements.
   P18: where the no-bathroom requirement is excused by hardship, reasonable efforts to provide a
   room other than a toilet stall are still needed (toilet stalls are not in the header). -/
def locationAttrsOk (c : Case) : Bool :=
  (!c.isBathroom || (excused c Requirement.notBathroom && c.madeReasonableEffortsAlternative)) &&
  (c.closeToWorkArea || excused c Requirement.closeToWorkArea) &&
  (c.shieldedFromView || excused c Requirement.shieldedFromView) &&
  (c.freeFromIntrusion || excused c Requirement.freeFromIntrusion) &&
  (c.safeCleanNoHazmat || excused c Requirement.safeCleanNoHazmat) &&
  (c.hasSurface || excused c Requirement.surface) &&
  (c.hasSeat || excused c Requirement.seat) &&
  (c.hasElectricity || excused c Requirement.electricity) &&
  (!c.isMultipurposeRoom || c.lactationTakesPrecedence)

/- P01: "An employer shall provide an employee with the use of a room or other location".
   P18: if hardship is shown for providing a room, "the employer shall make reasonable efforts to
   provide the employee with the use of a room or other location, other than a toilet stall, in
   close proximity ..." If no location is provided, the location attributes are moot. -/
def locationOk (c : Case) : Bool :=
  if effectiveLocation c then locationAttrsOk c
  else excused c Requirement.provideLocation && c.madeReasonableEffortsAlternative

/- P09-P10: "access to a sink with running water and a refrigerator suitable for storing milk in
   close proximity ... If a refrigerator cannot be provided, an employer may provide another
   cooling device". -/
def sinkOk (c : Case) : Bool :=
  c.hasSinkNearby || excused c Requirement.sink

def coolingOk (c : Case) : Bool :=
  c.hasRefrigerator || (!c.refrigeratorCanBeProvided && c.hasOtherCoolingDevice) ||
  excused c Requirement.coolingStorage

/-- True if the employer complies with the location, equipment and access requirements of subdivisions (a)-(i) for this employee (P01-P18), including the agricultural, shared-space, temporary-space and per-requirement undue-hardship rules. Does NOT cover the contractor deadline in P13 or break time under other sections. -/
/- P14: "An agricultural employer ... shall be deemed to be in compliance with this section if the
   agricultural employer provides an employee wanting to express milk with a private, enclosed, and
   shaded space". If the employee does not want to express milk, no duty arises (assumed). -/
def employerComplies (c : Case) : Bool :=
  !c.employeeWantsToExpressMilk ||
  (c.isAgriculturalEmployer && c.providesPrivateEnclosedShadedSpace) ||
  (locationOk c && sinkOk c && coolingOk c)

/-- Status of the contractor's duty under P13 to provide accommodations or a safe and secure location within two business days of a written request. -/
/- P13: "Employers or general contractors coordinating a multiemployer worksite shall either provide
   lactation accommodations or provide a safe and secure location ..., within two business days,
   upon written request of any subcontractor employer with an employee that requests an
   accommodation." "Within two business days" is read as at most 2. -/
def contractorDeadlineStatus (c : Case) : DeadlineStatus :=
  if !(c.isCoordinatingContractor && c.writtenRequestReceived && c.subcontractorEmployeeRequested) then
    DeadlineStatus.noDuty
  else
    match c.providedAfterBusinessDays with
    | some n => if n ≤ 2 then DeadlineStatus.met else DeadlineStatus.missed
    | none => if c.businessDaysSinceRequest > 2 then DeadlineStatus.missed else DeadlineStatus.pending

/-- Helper test case: a fully compliant arrangement. -/
def okCase : Case :=
  { locationProvided := true, closeToWorkArea := true, shieldedFromView := true,
    freeFromIntrusion := true, safeCleanNoHazmat := true, hasSurface := true, hasSeat := true,
    hasElectricity := true, hasSinkNearby := true, hasRefrigerator := true }

#guard employerComplies okCase
#guard !employerComplies { okCase with isBathroom := true }
#guard !employerComplies { okCase with isBathroom := true, employeeCount := 10, hardshipDemonstratedFor := [Requirement.notBathroom] }
#guard employerComplies { okCase with isBathroom := true, employeeCount := 10, hardshipDemonstratedFor := [Requirement.notBathroom], madeReasonableEffortsAlternative := true }
#guard !employerComplies { okCase with hasSeat := false, employeeCount := 50, hardshipDemonstratedFor := [Requirement.seat] }
#guard employerComplies { okCase with hasSeat := false, employeeCount := 49, hardshipDemonstratedFor := [Requirement.seat] }
#guard !employerComplies { okCase with hasSeat := false, employeeCount := 49, hardshipDemonstratedFor := [Requirement.surface] }
#guard !employerComplies { okCase with hasRefrigerator := false, hasOtherCoolingDevice := true }
#guard employerComplies { okCase with hasRefrigerator := false, hasOtherCoolingDevice := true, refrigeratorCanBeProvided := false }
#guard !employerComplies { okCase with hasSinkNearby := false }
#guard employerComplies { isAgriculturalEmployer := true, providesPrivateEnclosedShadedSpace := true }
#guard !employerComplies { isAgriculturalEmployer := true }
#guard !employerComplies { okCase with isMultipurposeRoom := true }
#guard employerComplies { okCase with isMultipurposeRoom := true, lactationTakesPrecedence := true }
#guard !employerComplies { hasSinkNearby := true, hasRefrigerator := true }
#guard employerComplies { hasSinkNearby := true, hasRefrigerator := true, employeeCount := 5, hardshipDemonstratedFor := [Requirement.provideLocation], madeReasonableEffortsAlternative := true }
#guard !employerComplies { hasSinkNearby := true, hasRefrigerator := true, employeeCount := 5, hardshipDemonstratedFor := [Requirement.provideLocation] }
#guard !employerComplies { okCase with usesSharedSpace := true }
#guard employerComplies { okCase with usesSharedSpace := true, cannotProvideOwnLocation := true }
#guard employerComplies { employeeWantsToExpressMilk := false }
#guard contractorDeadlineStatus { } = DeadlineStatus.noDuty
#guard contractorDeadlineStatus { isCoordinatingContractor := true, writtenRequestReceived := true, subcontractorEmployeeRequested := true, businessDaysSinceRequest := 1 } = DeadlineStatus.pending
#guard contractorDeadlineStatus { isCoordinatingContractor := true, writtenRequestReceived := true, subcontractorEmployeeRequested := true, businessDaysSinceRequest := 2 } = DeadlineStatus.pending
#guard contractorDeadlineStatus { isCoordinatingContractor := true, writtenRequestReceived := true, subcontractorEmployeeRequested := true, businessDaysSinceRequest := 3 } = DeadlineStatus.missed
#guard contractorDeadlineStatus { isCoordinatingContractor := true, writtenRequestReceived := true, subcontractorEmployeeRequested := true, businessDaysSinceRequest := 3, providedAfterBusinessDays := some 2 } = DeadlineStatus.met
#guard contractorDeadlineStatus { isCoordinatingContractor := true, writtenRequestReceived := true, subcontractorEmployeeRequested := true, businessDaysSinceRequest := 3, providedAfterBusinessDays := some 3 } = DeadlineStatus.missed
#guard contractorDeadlineStatus { isCoordinatingContractor := true, writtenRequestReceived := false, subcontractorEmployeeRequested := true } = DeadlineStatus.noDuty

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- fully compliant room (P01 P03 P05-P09): every requirement met
#guard (employerComplies {locationProvided := true, closeToWorkArea := true, shieldedFromView := true, freeFromIntrusion := true, safeCleanNoHazmat := true, hasSurface := true, hasSeat := true, hasElectricity := true, hasSinkNearby := true, hasRefrigerator := true} == true)

-- room is a bathroom (P03): shall not be a bathroom
#guard (employerComplies {locationProvided := true, isBathroom := true, closeToWorkArea := true, shieldedFromView := true, freeFromIntrusion := true, safeCleanNoHazmat := true, hasSurface := true, hasSeat := true, hasElectricity := true, hasSinkNearby := true, hasRefrigerator := true} == false)

-- no place to sit (P07): must contain a place to sit
#guard (employerComplies {locationProvided := true, closeToWorkArea := true, shieldedFromView := true, freeFromIntrusion := true, safeCleanNoHazmat := true, hasSurface := true, hasSeat := false, hasElectricity := true, hasSinkNearby := true, hasRefrigerator := true} == false)

-- not shielded from view (P03): must be shielded from view
#guard (employerComplies {locationProvided := true, closeToWorkArea := true, shieldedFromView := false, freeFromIntrusion := true, safeCleanNoHazmat := true, hasSurface := true, hasSeat := true, hasElectricity := true, hasSinkNearby := true, hasRefrigerator := true} == false)

-- no sink (P09): sink with running water required
#guard (employerComplies {locationProvided := true, closeToWorkArea := true, shieldedFromView := true, freeFromIntrusion := true, safeCleanNoHazmat := true, hasSurface := true, hasSeat := true, hasElectricity := true, hasSinkNearby := false, hasRefrigerator := true} == false)

-- cooler where refrigerator impossible (P10): other cooling device allowed if refrigerator cannot be provided
#guard (employerComplies {locationProvided := true, closeToWorkArea := true, shieldedFromView := true, freeFromIntrusion := true, safeCleanNoHazmat := true, hasSurface := true, hasSeat := true, hasElectricity := true, hasSinkNearby := true, hasRefrigerator := false, refrigeratorCanBeProvided := false, hasOtherCoolingDevice := true} == true)

-- cooler where refrigerator possible (P09 P10): cooler substitute only if refrigerator cannot be provided
#guard (employerComplies {locationProvided := true, closeToWorkArea := true, shieldedFromView := true, freeFromIntrusion := true, safeCleanNoHazmat := true, hasSurface := true, hasSeat := true, hasElectricity := true, hasSinkNearby := true, hasRefrigerator := false, refrigeratorCanBeProvided := true, hasOtherCoolingDevice := true} == false)

-- multipurpose room without precedence (P11): lactation use must take precedence
#guard (employerComplies {locationProvided := true, closeToWorkArea := true, shieldedFromView := true, freeFromIntrusion := true, safeCleanNoHazmat := true, hasSurface := true, hasSeat := true, hasElectricity := true, hasSinkNearby := true, hasRefrigerator := true, isMultipurposeRoom := true, lactationTakesPrecedence := false} == false)

-- multipurpose room with precedence (P11): precedence given
#guard (employerComplies {locationProvided := true, closeToWorkArea := true, shieldedFromView := true, freeFromIntrusion := true, safeCleanNoHazmat := true, hasSurface := true, hasSeat := true, hasElectricity := true, hasSinkNearby := true, hasRefrigerator := true, isMultipurposeRoom := true, lactationTakesPrecedence := true} == true)

-- agricultural employer shaded cab (P14): deemed in compliance
#guard (employerComplies {isAgriculturalEmployer := true, providesPrivateEnclosedShadedSpace := true} == true)

-- agricultural employer nothing provided (P14): no space, other requirements unmet
#guard (employerComplies {isAgriculturalEmployer := true, providesPrivateEnclosedShadedSpace := false} == false)

-- temporary location compliant (P15 P16): temporary location allowed if otherwise compliant
#guard (employerComplies {locationProvided := true, isTemporaryLocation := true, closeToWorkArea := true, shieldedFromView := true, freeFromIntrusion := true, safeCleanNoHazmat := true, hasSurface := true, hasSeat := true, hasElectricity := true, hasSinkNearby := true, hasRefrigerator := true} == true)

-- temporary location is a bathroom (P16): temporary spaces shall not be a bathroom
#guard (employerComplies {locationProvided := true, isTemporaryLocation := true, isBathroom := true, closeToWorkArea := true, shieldedFromView := true, freeFromIntrusion := true, safeCleanNoHazmat := true, hasSurface := true, hasSeat := true, hasElectricity := true, hasSinkNearby := true, hasRefrigerator := true} == false)

-- 49 employees, hardship for seat (P17): fewer than 50 and hardship shown for that requirement
#guard (employerComplies {locationProvided := true, closeToWorkArea := true, shieldedFromView := true, freeFromIntrusion := true, safeCleanNoHazmat := true, hasSurface := true, hasSeat := false, hasElectricity := true, hasSinkNearby := true, hasRefrigerator := true, employeeCount := 49, hardshipDemonstratedFor := [.seat]} == true)

-- 50 employees, hardship for seat (P17): 50 is not fewer than 50
#guard (employerComplies {locationProvided := true, closeToWorkArea := true, shieldedFromView := true, freeFromIntrusion := true, safeCleanNoHazmat := true, hasSurface := true, hasSeat := false, hasElectricity := true, hasSinkNearby := true, hasRefrigerator := true, employeeCount := 50, hardshipDemonstratedFor := [.seat]} == false)

-- 49 employees, hardship for sink, but no seat (P17): hardship excuses only the requirement shown
#guard (employerComplies {locationProvided := true, closeToWorkArea := true, shieldedFromView := true, freeFromIntrusion := true, safeCleanNoHazmat := true, hasSurface := true, hasSeat := false, hasElectricity := true, hasSinkNearby := false, hasRefrigerator := true, employeeCount := 49, hardshipDemonstratedFor := [.sink]} == false)

-- hardship for room, reasonable efforts (P17 P18): room excused and reasonable efforts made
#guard (employerComplies {locationProvided := false, closeToWorkArea := true, shieldedFromView := true, freeFromIntrusion := true, safeCleanNoHazmat := true, hasSurface := true, hasSeat := true, hasElectricity := true, hasSinkNearby := true, hasRefrigerator := true, employeeCount := 10, hardshipDemonstratedFor := [.provideLocation], madeReasonableEffortsAlternative := true} == true)

-- hardship for room, no reasonable efforts (P18): shall make reasonable efforts
#guard (employerComplies {locationProvided := false, closeToWorkArea := true, shieldedFromView := true, freeFromIntrusion := true, safeCleanNoHazmat := true, hasSurface := true, hasSeat := true, hasElectricity := true, hasSinkNearby := true, hasRefrigerator := true, employeeCount := 10, hardshipDemonstratedFor := [.provideLocation], madeReasonableEffortsAlternative := false} == false)

-- deadline: not coordinating (P13): duty only on coordinating employers/contractors
#guard (contractorDeadlineStatus {isCoordinatingContractor := false, writtenRequestReceived := true, subcontractorEmployeeRequested := true, businessDaysSinceRequest := 5} == .noDuty)

-- deadline: no written request (P13): upon written request
#guard (contractorDeadlineStatus {isCoordinatingContractor := true, writtenRequestReceived := false, subcontractorEmployeeRequested := true, businessDaysSinceRequest := 5} == .noDuty)

-- deadline: provided on day 2 (P13): within two business days
#guard (contractorDeadlineStatus {isCoordinatingContractor := true, writtenRequestReceived := true, subcontractorEmployeeRequested := true, businessDaysSinceRequest := 5, providedAfterBusinessDays := some 2} == .met)

-- deadline: provided on day 3 (P13): later than two business days
#guard (contractorDeadlineStatus {isCoordinatingContractor := true, writtenRequestReceived := true, subcontractorEmployeeRequested := true, businessDaysSinceRequest := 5, providedAfterBusinessDays := some 3} == .missed)

-- deadline: nothing yet after 1 day (P13): two business days not yet passed
#guard (contractorDeadlineStatus {isCoordinatingContractor := true, writtenRequestReceived := true, subcontractorEmployeeRequested := true, businessDaysSinceRequest := 1} == .pending)

-- deadline: nothing after 3 days (P13): two business days passed
#guard (contractorDeadlineStatus {isCoordinatingContractor := true, writtenRequestReceived := true, subcontractorEmployeeRequested := true, businessDaysSinceRequest := 3} == .missed)

end CaliforniaLaw.LAB.S1031
