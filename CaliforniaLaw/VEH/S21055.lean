/-!
# Vehicle Code § 21055

Status: **passed**

## The law

Stats. 1977, Ch. 1017. In force from between 1977-01-01 and 1979-01-01 (exact day not in files).

**P01** The driver of an authorized emergency vehicle is exempt from Chapter 2 (commencing with Section 21350), Chapter 3 (commencing with Section 21650), Chapter 4 (commencing with Section 21800), Chapter 5 (commencing with Section 21950), Chapter 6 (commencing with 22100), Chapter 7 (commencing with Section 22348), Chapter 8 (commencing with Section 22450), Chapter 9 (commencing with Section 22500), and Chapter 10 (commencing with Section 22650) of this division, and Article 3 (commencing with Section 38305) and Article 4 (commencing with Section 38312) of Chapter 5 of Division 16.5, under all of the following conditions:

**P02** (a) If the vehicle is being driven in response to an emergency call or while engaged in rescue operations or is being used in the immediate pursuit of an actual or suspected violator of the law or is responding to, but not returning from, a fire alarm, except that fire department vehicles are exempt whether directly responding to an emergency call or operated from one place to another as rendered desirable or necessary by reason of an emergency call and operated to the scene of the emergency or operated from one fire station to another or to some other location by reason of the emergency call.

**P03** (b) If the driver of the vehicle sounds a siren as may be reasonably necessary and the vehicle displays a lighted red lamp visible from the front as a warning to other drivers and pedestrians.

**P04** A siren shall not be sounded by an authorized emergency vehicle except when required under this section.
-/

/-!
## Choices made where the text is open

- Does the fire department exception in P02 also excuse the siren and red lamp condition in P03? I read "all of the following conditions" as meaning both (a) and (b) always apply.
- "As may be reasonably necessary" for the siren is taken as one yes/no fact supplied by the header; whether a siren was reasonably necessary is for a court.
- A fire department vehicle operated by reason of an emergency call but without siren or red lamp: P02 says such vehicles "are exempt", which could be read as a standalone exemption not needing condition (b), though P01 says "under all of the following conditions".
-/

/-!
## Points a checker marked as unclear or missing

- 'sounds a siren as may be reasonably necessary' is collapsed into one Bool (sirenSoundedAsReasonablyNecessary); this is fair if that Bool is true when a siren was not reasonably necessary and was not sounded.
- P04 (siren may be sounded only when required under this section) is not modelled; it does not change the exemption answer.
-/

namespace CaliforniaLaw.VEH.S21055

/-- Facts about one authorized emergency vehicle driver and one rule being asked about (VEH 21055). -/
structure Case where
  /-- The vehicle is an authorized emergency vehicle (P01). -/
  isAuthorizedEmergencyVehicle : Bool := false
  /-- The rule at issue is in one of the listed exempt chapters: Ch. 2, 3, 4, 5, 6, 7, 8, 9, 10 of this division, or Div. 16.5 Ch. 5 Art. 3 or 4 (P01). -/
  ruleInListedChapters : Bool := false
  /-- Being driven in response to an emergency call (P02). -/
  respondingToEmergencyCall : Bool := false
  /-- Being driven while engaged in rescue operations (P02). -/
  engagedInRescue : Bool := false
  /-- Being used in immediate pursuit of an actual or suspected violator of the law (P02). -/
  inImmediatePursuit : Bool := false
  /-- Responding to a fire alarm (not returning from it) (P02). -/
  respondingToFireAlarm : Bool := false
  /-- The vehicle is a fire department vehicle (P02). -/
  isFireDepartmentVehicle : Bool := false
  /-- Fire department vehicle operated, by reason of an emergency call, to the scene, from one place to another as desirable or necessary, or from one fire station to another or other location (P02). -/
  fireVehicleOperatedByReasonOfEmergencyCall : Bool := false
  /-- The driver sounds a siren as may be reasonably necessary (P03). -/
  sirenSoundedAsReasonablyNecessary : Bool := false
  /-- The vehicle displays a lighted red lamp visible from the front (P03). -/
  redLampLitVisibleFromFront : Bool := false
  deriving DecidableEq, Repr

/-
(a) "If the vehicle is being driven in response to an emergency call or while engaged in rescue
operations or is being used in the immediate pursuit of an actual or suspected violator of the law
or is responding to, but not returning from, a fire alarm, except that fire department vehicles are
exempt whether directly responding to an emergency call or operated from one place to another as
rendered desirable or necessary by reason of an emergency call ..."
-/
def purposeCondition (c : Case) : Bool :=
  c.respondingToEmergencyCall || c.engagedInRescue || c.inImmediatePursuit ||
  c.respondingToFireAlarm ||
  (c.isFireDepartmentVehicle && c.fireVehicleOperatedByReasonOfEmergencyCall)

/-
(b) "If the driver of the vehicle sounds a siren as may be reasonably necessary and the vehicle
displays a lighted red lamp visible from the front as a warning to other drivers and pedestrians."
-/
def warningCondition (c : Case) : Bool :=
  c.sirenSoundedAsReasonablyNecessary && c.redLampLitVisibleFromFront

/-- 1 if the driver is exempt from the listed rule under this section, 0 if not. Does NOT cover liability for negligence or other rules. (P01-P03) -/
/-
"The driver of an authorized emergency vehicle is exempt from Chapter 2 ... under all of the
following conditions: (a) ... and (b) ..."
Plain reading: both (a) and (b) must hold, even for fire department vehicles (see the open points above).
-/
def driverIsExempt (c : Case) : Nat :=
  if c.isAuthorizedEmergencyVehicle && c.ruleInListedChapters &&
     purposeCondition c && warningCondition c then 1 else 0

def testBase : Case :=
  { isAuthorizedEmergencyVehicle := true, ruleInListedChapters := true,
    respondingToEmergencyCall := true, sirenSoundedAsReasonablyNecessary := true,
    redLampLitVisibleFromFront := true }

#guard driverIsExempt testBase = 1
#guard driverIsExempt { testBase with sirenSoundedAsReasonablyNecessary := false } = 0
#guard driverIsExempt { testBase with redLampLitVisibleFromFront := false } = 0
#guard driverIsExempt { testBase with isAuthorizedEmergencyVehicle := false } = 0
#guard driverIsExempt { testBase with ruleInListedChapters := false } = 0
#guard driverIsExempt { testBase with respondingToEmergencyCall := false } = 0
#guard driverIsExempt { testBase with respondingToEmergencyCall := false, respondingToFireAlarm := true } = 1
#guard driverIsExempt { testBase with respondingToEmergencyCall := false, engagedInRescue := true } = 1
#guard driverIsExempt { testBase with respondingToEmergencyCall := false, inImmediatePursuit := true } = 1
#guard driverIsExempt { testBase with respondingToEmergencyCall := false, isFireDepartmentVehicle := true, fireVehicleOperatedByReasonOfEmergencyCall := true } = 1
#guard driverIsExempt { testBase with respondingToEmergencyCall := false, isFireDepartmentVehicle := true } = 0
#guard driverIsExempt { testBase with respondingToEmergencyCall := false, fireVehicleOperatedByReasonOfEmergencyCall := true } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- emergency call, siren and lamp (P01 P02 P03): all conditions
#guard (driverIsExempt {isAuthorizedEmergencyVehicle := true, ruleInListedChapters := true, respondingToEmergencyCall := true, sirenSoundedAsReasonablyNecessary := true, redLampLitVisibleFromFront := true} == 1)

-- emergency call, no siren (P01 P03): siren required under (b)
#guard (driverIsExempt {isAuthorizedEmergencyVehicle := true, ruleInListedChapters := true, respondingToEmergencyCall := true, redLampLitVisibleFromFront := true} == 0)

-- emergency call, no red lamp (P01 P03): red lamp required under (b)
#guard (driverIsExempt {isAuthorizedEmergencyVehicle := true, ruleInListedChapters := true, respondingToEmergencyCall := true, sirenSoundedAsReasonablyNecessary := true} == 0)

-- not authorized emergency vehicle (P01): only authorized emergency vehicle drivers
#guard (driverIsExempt {ruleInListedChapters := true, respondingToEmergencyCall := true, sirenSoundedAsReasonablyNecessary := true, redLampLitVisibleFromFront := true} == 0)

-- rule not in listed chapters (P01): exemption only from listed chapters
#guard (driverIsExempt {isAuthorizedEmergencyVehicle := true, respondingToEmergencyCall := true, sirenSoundedAsReasonablyNecessary := true, redLampLitVisibleFromFront := true} == 0)

-- no (a) purpose (P02): condition (a) not met
#guard (driverIsExempt {isAuthorizedEmergencyVehicle := true, ruleInListedChapters := true, sirenSoundedAsReasonablyNecessary := true, redLampLitVisibleFromFront := true} == 0)

-- rescue operations (P02 P03): rescue operations
#guard (driverIsExempt {isAuthorizedEmergencyVehicle := true, ruleInListedChapters := true, engagedInRescue := true, sirenSoundedAsReasonablyNecessary := true, redLampLitVisibleFromFront := true} == 1)

-- immediate pursuit (P02 P03): pursuit of violator
#guard (driverIsExempt {isAuthorizedEmergencyVehicle := true, ruleInListedChapters := true, inImmediatePursuit := true, sirenSoundedAsReasonablyNecessary := true, redLampLitVisibleFromFront := true} == 1)

-- responding to fire alarm (P02 P03): responding to fire alarm
#guard (driverIsExempt {isAuthorizedEmergencyVehicle := true, ruleInListedChapters := true, respondingToFireAlarm := true, sirenSoundedAsReasonablyNecessary := true, redLampLitVisibleFromFront := true} == 1)

-- fire dept vehicle moved by reason of emergency call (P02 P03): fire department exception in (a)
#guard (driverIsExempt {isAuthorizedEmergencyVehicle := true, ruleInListedChapters := true, isFireDepartmentVehicle := true, fireVehicleOperatedByReasonOfEmergencyCall := true, sirenSoundedAsReasonablyNecessary := true, redLampLitVisibleFromFront := true} == 1)

-- non-fire vehicle moved by reason of call (P02): that exception only for fire department vehicles
#guard (driverIsExempt {isAuthorizedEmergencyVehicle := true, ruleInListedChapters := true, fireVehicleOperatedByReasonOfEmergencyCall := true, sirenSoundedAsReasonablyNecessary := true, redLampLitVisibleFromFront := true} == 0)

-- fire dept vehicle, no qualifying use (P02): no (a) purpose
#guard (driverIsExempt {isAuthorizedEmergencyVehicle := true, ruleInListedChapters := true, isFireDepartmentVehicle := true, sirenSoundedAsReasonablyNecessary := true, redLampLitVisibleFromFront := true} == 0)

-- pursuit with lamp but no siren (P02 P03): all conditions required
#guard (driverIsExempt {isAuthorizedEmergencyVehicle := true, ruleInListedChapters := true, inImmediatePursuit := true, redLampLitVisibleFromFront := true} == 0)

-- defaults (P01): nothing met
#guard (driverIsExempt {} == 0)

end CaliforniaLaw.VEH.S21055
