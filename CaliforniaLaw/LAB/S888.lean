/-!
# Labor Code § 888

Status: **passed**

## The law

Added November 6, 2018, by initiative Proposition 11, Sec. 1. Effective December 19, 2018.. In force from 2018-12-19.

**P01** Definitions.
As used in this chapter, all of the following definitions apply:

**P02** (a) “Emergency ambulance employee” means a person who meets both of the following requirements:

**P03** (1) Is an emergency medical technician (EMT), dispatcher, paramedic, or other licensed or certified ambulance transport personnel who contributes to the delivery of ambulance services.

**P04** (2) Is employed by an emergency ambulance provider.

**P05** (b) “Emergency ambulance provider” means an employer that provides ambulance services, but not including the state, or any
political subdivision thereof, in its capacity as the direct employer of a person meeting the description contained in paragraph (1) of subdivision (a).

**P06** (c) “Contacted” means receiving a message or directive over a portable communications device that requires a response.

**P07** A bare requirement to carry a portable communications device and remain reachable does not constitute being “contacted.”

**P08** (d) “Portable communications device” means a pager, radio, station alert box, intercom, cellular telephone, or other communications method.

**P09** (e) “Work shift” means designated hours of work by an emergency ambulance employee, with a designated beginning time and quitting time, including any periods for meals or rest.
-/

/-!
## Choices made where the text is open

- The "work shift" definition in (e) has no matching fact in the header, so it is not modelled. A work shift's designated hours and times are not tested anywhere.
- "Employed by an emergency ambulance provider" is read as employed by an employer that provides ambulance services, minus the state or a subdivision acting as direct employer. The exclusion in (b) mentions only people in paragraph (1) of (a). I applied it to the whole definition.
- The header has no fact for whether the person is "licensed or certified". I took the single `isAmbulancePersonnel` fact to cover it.
- A message requiring a response was received while onlyBareRequirementToBeReachable is also true (contradictory facts; whether contact is found).
-/

/-!
## Points a checker marked as unclear or missing

- the onlyBareRequirementToBeReachable flag can contradict a message requiring a response. In that case the code says 'not contacted'. Inconsistent inputs only.
-/

namespace CaliforniaLaw.LAB.S888

/-- Facts about one person and one message (P02-P08). -/
structure Case where
  /-- The person is an EMT, dispatcher, paramedic, or other licensed or certified ambulance transport personnel who contributes to delivery of ambulance services. (P03) -/
  isAmbulancePersonnel : Bool := false
  /-- The person is employed by an employer that provides ambulance services. (P04, P05) -/
  employerProvidesAmbulanceServices : Bool := false
  /-- The employer is the state or a political subdivision acting as direct employer of the person. (P05) -/
  employerIsStateOrSubdivisionAsDirectEmployer : Bool := false
  /-- The person received a message or directive over a portable communications device (pager, radio, station alert box, intercom, cellular telephone or other method). (P06, P08) -/
  receivedMessageOnPortableDevice : Bool := false
  /-- That message or directive requires a response. (P06) -/
  messageRequiresResponse : Bool := false
  /-- The only thing at issue is a bare requirement to carry the device and remain reachable. (P07) -/
  onlyBareRequirementToBeReachable : Bool := false
  deriving DecidableEq, Repr

/-- True if the person is an "emergency ambulance employee" (ambulance personnel employed by an emergency ambulance provider, which excludes the state or a political subdivision as direct employer). Does not cover what duties follow. -/
-- (a) "a person who meets both of the following requirements: (1) Is an emergency medical technician (EMT), dispatcher, paramedic, or other licensed or certified ambulance transport personnel who contributes to the delivery of ambulance services. (2) Is employed by an emergency ambulance provider."
-- (b) "an employer that provides ambulance services, but not including the state, or any political subdivision thereof, in its capacity as the direct employer"
def isEmergencyAmbulanceEmployee (c : Case) : Bool :=
  c.isAmbulancePersonnel && c.employerProvidesAmbulanceServices
    && !c.employerIsStateOrSubdivisionAsDirectEmployer

/-- True if the person was "contacted": received a message or directive over a portable communications device that requires a response. A bare requirement to remain reachable is not contact. -/
-- (c) "“Contacted” means receiving a message or directive over a portable communications device that requires a response. A bare requirement to carry a portable communications device and remain reachable does not constitute being “contacted.”"
def wasContacted (c : Case) : Bool :=
  c.receivedMessageOnPortableDevice && c.messageRequiresResponse
    && !c.onlyBareRequirementToBeReachable

#guard isEmergencyAmbulanceEmployee { isAmbulancePersonnel := true, employerProvidesAmbulanceServices := true }
#guard !isEmergencyAmbulanceEmployee { isAmbulancePersonnel := true, employerProvidesAmbulanceServices := true, employerIsStateOrSubdivisionAsDirectEmployer := true }
#guard !isEmergencyAmbulanceEmployee { isAmbulancePersonnel := false, employerProvidesAmbulanceServices := true }
#guard !isEmergencyAmbulanceEmployee { isAmbulancePersonnel := true, employerProvidesAmbulanceServices := false }
#guard !isEmergencyAmbulanceEmployee {}
#guard wasContacted { receivedMessageOnPortableDevice := true, messageRequiresResponse := true }
#guard !wasContacted { receivedMessageOnPortableDevice := true, messageRequiresResponse := false }
#guard !wasContacted { receivedMessageOnPortableDevice := false, messageRequiresResponse := true }
#guard !wasContacted { receivedMessageOnPortableDevice := true, messageRequiresResponse := true, onlyBareRequirementToBeReachable := true }
#guard !wasContacted { onlyBareRequirementToBeReachable := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- paramedic at private ambulance company (P02 P03 P04 P05): both requirements met, employer not state
#guard (isEmergencyAmbulanceEmployee {isAmbulancePersonnel := true, employerProvidesAmbulanceServices := true} == true)

-- not ambulance personnel (P03): fails (a)(1)
#guard (isEmergencyAmbulanceEmployee {isAmbulancePersonnel := false, employerProvidesAmbulanceServices := true} == false)

-- employer does not provide ambulance services (P04 P05): fails (a)(2)
#guard (isEmergencyAmbulanceEmployee {isAmbulancePersonnel := true, employerProvidesAmbulanceServices := false} == false)

-- state or subdivision as direct employer (P05): state excluded from emergency ambulance provider
#guard (isEmergencyAmbulanceEmployee {isAmbulancePersonnel := true, employerProvidesAmbulanceServices := true, employerIsStateOrSubdivisionAsDirectEmployer := true} == false)

-- state employer, no ambulance services (P04 P05): not a provider
#guard (isEmergencyAmbulanceEmployee {isAmbulancePersonnel := true, employerProvidesAmbulanceServices := false, employerIsStateOrSubdivisionAsDirectEmployer := true} == false)

-- nothing (P02): no requirement met
#guard (isEmergencyAmbulanceEmployee {} == false)

-- message requiring response (P06): definition of contacted
#guard (wasContacted {receivedMessageOnPortableDevice := true, messageRequiresResponse := true} == true)

-- message not requiring response (P06): must require a response
#guard (wasContacted {receivedMessageOnPortableDevice := true, messageRequiresResponse := false} == false)

-- no message received (P06): must receive a message
#guard (wasContacted {receivedMessageOnPortableDevice := false, messageRequiresResponse := true} == false)

-- bare requirement to remain reachable (P07): not contacted
#guard (wasContacted {onlyBareRequirementToBeReachable := true} == false)

-- bare requirement plus non-response message (P06 P07): no response required
#guard (wasContacted {onlyBareRequirementToBeReachable := true, receivedMessageOnPortableDevice := true} == false)

-- default not contacted (P06): nothing received
#guard (wasContacted {} == false)

-- employee status irrelevant to contact (P02 P06): definition of contacted
#guard (wasContacted {isAmbulancePersonnel := true, employerProvidesAmbulanceServices := true, receivedMessageOnPortableDevice := true, messageRequiresResponse := true} == true)

-- contact facts irrelevant to employee status (P02 P06): definition of employee
#guard (isEmergencyAmbulanceEmployee {isAmbulancePersonnel := true, employerProvidesAmbulanceServices := true, receivedMessageOnPortableDevice := true, messageRequiresResponse := true} == true)

end CaliforniaLaw.LAB.S888
