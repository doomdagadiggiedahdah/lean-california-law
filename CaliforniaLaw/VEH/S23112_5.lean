/-!
# Vehicle Code § 23112.5

Status: **passed**

## The law

Stats. 2013, Ch. 352, Sec. 525 (AB 1317, 2013-14 session). In force from 2013-09-26.

**P01** (a) Any person who dumps, spills, or causes the release of hazardous material, as defined by Section 353, or hazardous waste, as defined by Section 25117 of the Health and Safety Code, upon any highway shall notify the Department of the California Highway Patrol or the agency having traffic jurisdiction for that highway of the dump, spill, or release, as soon as the person has knowledge of the dump, spill, or release and notification is possible.

**P02** Upon receiving notification pursuant to this section, the Department of the California Highway Patrol shall, as soon as possible, notify the Office of Emergency Services of the dump, spill, or release, except for petroleum spills of less than 42 gallons from vehicular fuel tanks.

**P03** (b) Any person who is convicted of a violation of this section shall be punished by a mandatory fine of not less than two thousand dollars ($2,000).
-/

/-!
## Choices made where the text is open

- P01: "as soon as the person has knowledge ... and notification is possible". I treat the duty as present only when the person has knowledge and notification is possible. Does the duty exist but wait, if notification is not yet possible?
- P02: "notification pursuant to this section" could mean notice to the CHP only, or also notice from the other traffic agency. I use the header's chpReceivedNotification field as is.
- P02: the exception covers petroleum spills "of less than 42 gallons from vehicular fuel tanks". Exactly 42.0 gallons is not excepted. Does the exception require the petroleum to be otherwise hazardous material? Not modelled.
- P03: "convicted of a violation of this section" is taken as the header's single flag. Whether a person who is convicted must also have caused the release is not checked.
- Whether the CHP's duty to notify OES depends on the underlying release meeting P01's conditions (hazardous, on a highway) or only on CHP having received a notification.
-/

/-!
## Points a checker marked as unclear or missing

- chpReceivedNotification is the only way P02 is triggered. That is right: P02 binds only the CHP and arises only when the CHP itself is notified.
-/

namespace CaliforniaLaw.VEH.S23112_5

/-- Facts about one dump, spill or release (VEH 23112.5). -/
structure Case where
  /-- The person dumped, spilled, or caused the release of a substance (P01). -/
  causedRelease : Bool := false
  /-- The substance is hazardous material as defined in Vehicle Code Section 353, or hazardous waste as defined in Health and Safety Code Section 25117. Those definitions are left to those sections, so this is one yes/no field (P01). -/
  isHazardousMaterialOrWaste : Bool := false
  /-- The release was upon a highway (P01). -/
  uponHighway : Bool := false
  /-- The person has knowledge of the dump, spill, or release (P01). -/
  personHasKnowledge : Bool := false
  /-- Notifying the California Highway Patrol or the agency with traffic jurisdiction is possible (P01). -/
  notificationPossible : Bool := false
  /-- The person has been convicted of violating this section (P03). -/
  convictedOfViolation : Bool := false
  /-- The Department of the California Highway Patrol has received a notification under this section (P02). -/
  chpReceivedNotification : Bool := false
  /-- The release is a petroleum spill from a vehicular fuel tank (P02). -/
  isPetroleumSpillFromVehicularFuelTank : Bool := false
  /-- Quantity spilled, in tenths of a gallon (e.g. 41.9 gallons = 419). Only relevant for a petroleum spill from a vehicular fuel tank (P02). -/
  spilledTenthsOfGallons : Nat := 0
  deriving DecidableEq, Repr

/-- True if the person has a present duty to notify the CHP or the agency with traffic jurisdiction over the highway (P01). Does NOT cover whether notice was actually given or any penalty. -/
-- "Any person who dumps, spills, or causes the release of hazardous material ... or hazardous waste ... upon any highway shall notify the Department of the California Highway Patrol or the agency having traffic jurisdiction ... as soon as the person has knowledge of the dump, spill, or release and notification is possible."
def mustNotifyHighwayAgency (c : Case) : Bool :=
  c.causedRelease && c.isHazardousMaterialOrWaste && c.uponHighway &&
  c.personHasKnowledge && c.notificationPossible

/-- True if the CHP must, as soon as possible, notify the Office of Emergency Services (P02). Does NOT cover how fast. -/
-- "Upon receiving notification pursuant to this section, the Department of the California Highway Patrol shall, as soon as possible, notify the Office of Emergency Services ..., except for petroleum spills of less than 42 gallons from vehicular fuel tanks."
-- Less than 42 gallons = fewer than 420 tenths; exactly 42.0 gallons is not excepted.
def chpMustNotifyOES (c : Case) : Bool :=
  c.chpReceivedNotification &&
  !(c.isPetroleumSpillFromVehicularFuelTank && c.spilledTenthsOfGallons < 420)

/-- Minimum mandatory fine, in cents, upon a conviction of violating this section (P03); 0 if there is no conviction. It is a floor, not the fine actually imposed. -/
-- "Any person who is convicted of a violation of this section shall be punished by a mandatory fine of not less than two thousand dollars ($2,000)."
def minimumFineCents (c : Case) : Nat :=
  if c.convictedOfViolation then 200000 else 0

#guard mustNotifyHighwayAgency { causedRelease := true, isHazardousMaterialOrWaste := true, uponHighway := true, personHasKnowledge := true, notificationPossible := true } = true
#guard mustNotifyHighwayAgency { causedRelease := true, isHazardousMaterialOrWaste := true, uponHighway := true, personHasKnowledge := false, notificationPossible := true } = false
#guard mustNotifyHighwayAgency { causedRelease := true, isHazardousMaterialOrWaste := true, uponHighway := true, personHasKnowledge := true, notificationPossible := false } = false
#guard mustNotifyHighwayAgency { causedRelease := true, isHazardousMaterialOrWaste := false, uponHighway := true, personHasKnowledge := true, notificationPossible := true } = false
#guard mustNotifyHighwayAgency { causedRelease := true, isHazardousMaterialOrWaste := true, uponHighway := false, personHasKnowledge := true, notificationPossible := true } = false
#guard chpMustNotifyOES { chpReceivedNotification := true } = true
#guard chpMustNotifyOES { chpReceivedNotification := false } = false
#guard chpMustNotifyOES { chpReceivedNotification := true, isPetroleumSpillFromVehicularFuelTank := true, spilledTenthsOfGallons := 419 } = false
#guard chpMustNotifyOES { chpReceivedNotification := true, isPetroleumSpillFromVehicularFuelTank := true, spilledTenthsOfGallons := 420 } = true
#guard chpMustNotifyOES { chpReceivedNotification := true, isPetroleumSpillFromVehicularFuelTank := true, spilledTenthsOfGallons := 421 } = true
#guard chpMustNotifyOES { chpReceivedNotification := true, isPetroleumSpillFromVehicularFuelTank := false, spilledTenthsOfGallons := 10 } = true
#guard minimumFineCents { convictedOfViolation := true } = 200000
#guard minimumFineCents { convictedOfViolation := false } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions met (P01): duty to notify
#guard (mustNotifyHighwayAgency {causedRelease := true, isHazardousMaterialOrWaste := true, uponHighway := true, personHasKnowledge := true, notificationPossible := true} == true)

-- did not cause release (P01): duty is on the person who dumped/spilled
#guard (mustNotifyHighwayAgency {isHazardousMaterialOrWaste := true, uponHighway := true, personHasKnowledge := true, notificationPossible := true} == false)

-- not hazardous (P01): must be hazardous material or waste
#guard (mustNotifyHighwayAgency {causedRelease := true, uponHighway := true, personHasKnowledge := true, notificationPossible := true} == false)

-- not on highway (P01): must be upon highway
#guard (mustNotifyHighwayAgency {causedRelease := true, isHazardousMaterialOrWaste := true, personHasKnowledge := true, notificationPossible := true} == false)

-- no knowledge yet (P01): as soon as person has knowledge
#guard (mustNotifyHighwayAgency {causedRelease := true, isHazardousMaterialOrWaste := true, uponHighway := true, notificationPossible := true} == false)

-- notification not possible (P01): and notification is possible
#guard (mustNotifyHighwayAgency {causedRelease := true, isHazardousMaterialOrWaste := true, uponHighway := true, personHasKnowledge := true} == false)

-- small fuel spill still notify CHP (P01 P02): 42-gallon exception only for CHP-to-OES notice
#guard (mustNotifyHighwayAgency {causedRelease := true, isHazardousMaterialOrWaste := true, uponHighway := true, personHasKnowledge := true, notificationPossible := true, isPetroleumSpillFromVehicularFuelTank := true, spilledTenthsOfGallons := 100} == true)

-- CHP notified, non-petroleum (P02): CHP must notify OES
#guard (chpMustNotifyOES {causedRelease := true, isHazardousMaterialOrWaste := true, uponHighway := true, personHasKnowledge := true, notificationPossible := true, chpReceivedNotification := true} == true)

-- fuel spill 41.9 gal (P02): less than 42 gallons excepted
#guard (chpMustNotifyOES {causedRelease := true, isHazardousMaterialOrWaste := true, uponHighway := true, personHasKnowledge := true, notificationPossible := true, chpReceivedNotification := true, isPetroleumSpillFromVehicularFuelTank := true, spilledTenthsOfGallons := 419} == false)

-- fuel spill exactly 42 gal (P02): 42 is not less than 42
#guard (chpMustNotifyOES {causedRelease := true, isHazardousMaterialOrWaste := true, uponHighway := true, personHasKnowledge := true, notificationPossible := true, chpReceivedNotification := true, isPetroleumSpillFromVehicularFuelTank := true, spilledTenthsOfGallons := 420} == true)

-- fuel spill 42.1 gal (P02): over 42 gallons
#guard (chpMustNotifyOES {causedRelease := true, isHazardousMaterialOrWaste := true, uponHighway := true, personHasKnowledge := true, notificationPossible := true, chpReceivedNotification := true, isPetroleumSpillFromVehicularFuelTank := true, spilledTenthsOfGallons := 421} == true)

-- fuel spill 0.1 gal (P02): less than 42 gallons
#guard (chpMustNotifyOES {causedRelease := true, isHazardousMaterialOrWaste := true, uponHighway := true, personHasKnowledge := true, notificationPossible := true, chpReceivedNotification := true, isPetroleumSpillFromVehicularFuelTank := true, spilledTenthsOfGallons := 1} == false)

-- non-fuel-tank small spill (P02): exception only for vehicular fuel tank petroleum
#guard (chpMustNotifyOES {causedRelease := true, isHazardousMaterialOrWaste := true, uponHighway := true, personHasKnowledge := true, notificationPossible := true, chpReceivedNotification := true, spilledTenthsOfGallons := 10} == true)

-- CHP not notified (P02): duty arises upon receiving notification
#guard (chpMustNotifyOES {causedRelease := true, isHazardousMaterialOrWaste := true, uponHighway := true} == false)

-- convicted (P03): not less than $2,000
#guard (minimumFineCents {convictedOfViolation := true} == 200000)

-- not convicted (P03): fine upon conviction only
#guard (minimumFineCents {causedRelease := true, isHazardousMaterialOrWaste := true, uponHighway := true} == 0)

-- convicted, fuel spill (P03): fine floor same regardless
#guard (minimumFineCents {convictedOfViolation := true, isPetroleumSpillFromVehicularFuelTank := true, spilledTenthsOfGallons := 100} == 200000)

end CaliforniaLaw.VEH.S23112_5
