/-!
# Vehicle Code § 21351.5

Status: **passed**

## The law

Stats. 1974, Ch. 58. In force from between 1974-01-01 and 1976-01-01 (exact day not in files).

**P01** The Department of Transportation or local authorities, with respect to highways under their respective jurisdictions, may erect stop signs to require the traffic on a highway to stop before crossing any railroad grade crossing designated by the agency having jurisdiction of the highway as a major crossing with a demonstrated need for stop signs, except a railroad grade crossing which is controlled by automatic signals, gates, or other train-actuated control devices.
-/

/-!
## Choices made where the text is open

- "designated ... as a major crossing with a demonstrated need" is read as requiring both the designation and the demonstrated need; a court or agency could read the need as part of the designation.
- Who decides whether there is a "demonstrated need" is left to the agency or a court; it is an input.
- "other train-actuated control devices" is taken as covered by one flag.
-/

/-!
## Points a checker marked as unclear or missing

- designatedMajorCrossing assumes the designation came from the agency having jurisdiction of the highway. Who designated it is not a separate field.
-/

namespace CaliforniaLaw.VEH.S21351_5

/-- Who wants to erect the stop sign (P01). -/
inductive Agency where
  /-- The Department of Transportation. -/
  | caltrans
  /-- A local authority. -/
  | localAuthority
  /-- Any other body. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about a proposed stop sign before a railroad grade crossing (P01). -/
structure Case where
  /-- The agency that wants to erect the sign (P01). -/
  agency : Agency := Agency.other
  /-- The highway is under that agency's jurisdiction (P01). -/
  highwayUnderAgencyJurisdiction : Bool := false
  /-- The agency having jurisdiction of the highway has designated the crossing as a major crossing (P01). -/
  designatedMajorCrossing : Bool := false
  /-- The crossing has a demonstrated need for stop signs (P01). -/
  demonstratedNeed : Bool := false
  /-- The crossing is controlled by automatic signals, gates, or other train-actuated control devices (P01). -/
  controlledByTrainActuatedDevices : Bool := false
  deriving DecidableEq, Repr

/-- True if the agency may erect stop signs requiring traffic to stop before crossing the railroad grade crossing (P01). Does not cover signs elsewhere or other requirements. -/
-- "The Department of Transportation or local authorities, with respect to highways under their
-- respective jurisdictions, may erect stop signs to require the traffic on a highway to stop
-- before crossing any railroad grade crossing designated ... as a major crossing with a
-- demonstrated need for stop signs, except a railroad grade crossing which is controlled by
-- automatic signals, gates, or other train-actuated control devices."
-- Reading: both designation and demonstrated need are required; the "except" removes
-- crossings with train-actuated control.
def mayErectStopSign (c : Case) : Bool :=
  (c.agency == Agency.caltrans || c.agency == Agency.localAuthority) &&
    c.highwayUnderAgencyJurisdiction && c.designatedMajorCrossing && c.demonstratedNeed &&
    !c.controlledByTrainActuatedDevices

#guard mayErectStopSign { agency := Agency.caltrans, highwayUnderAgencyJurisdiction := true, designatedMajorCrossing := true, demonstratedNeed := true } == true
#guard mayErectStopSign { agency := Agency.localAuthority, highwayUnderAgencyJurisdiction := true, designatedMajorCrossing := true, demonstratedNeed := true } == true
#guard mayErectStopSign { agency := Agency.other, highwayUnderAgencyJurisdiction := true, designatedMajorCrossing := true, demonstratedNeed := true } == false
#guard mayErectStopSign { agency := Agency.caltrans, designatedMajorCrossing := true, demonstratedNeed := true } == false
#guard mayErectStopSign { agency := Agency.caltrans, highwayUnderAgencyJurisdiction := true, demonstratedNeed := true } == false
#guard mayErectStopSign { agency := Agency.caltrans, highwayUnderAgencyJurisdiction := true, designatedMajorCrossing := true } == false
#guard mayErectStopSign { agency := Agency.localAuthority, highwayUnderAgencyJurisdiction := true, designatedMajorCrossing := true, demonstratedNeed := true, controlledByTrainActuatedDevices := true } == false
#guard mayErectStopSign {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- Caltrans, all conditions (P01): authorized
#guard (mayErectStopSign {agency := Agency.caltrans, highwayUnderAgencyJurisdiction := true, designatedMajorCrossing := true, demonstratedNeed := true} == true)

-- local authority, all conditions (P01): authorized
#guard (mayErectStopSign {agency := Agency.localAuthority, highwayUnderAgencyJurisdiction := true, designatedMajorCrossing := true, demonstratedNeed := true} == true)

-- other agency (P01): only Caltrans or local authorities
#guard (mayErectStopSign {agency := Agency.other, highwayUnderAgencyJurisdiction := true, designatedMajorCrossing := true, demonstratedNeed := true} == false)

-- not under jurisdiction (P01): highways under their jurisdictions
#guard (mayErectStopSign {agency := Agency.caltrans, highwayUnderAgencyJurisdiction := false, designatedMajorCrossing := true, demonstratedNeed := true} == false)

-- not designated major (P01): must be designated major crossing
#guard (mayErectStopSign {agency := Agency.localAuthority, highwayUnderAgencyJurisdiction := true, designatedMajorCrossing := false, demonstratedNeed := true} == false)

-- no demonstrated need (P01): demonstrated need required
#guard (mayErectStopSign {agency := Agency.localAuthority, highwayUnderAgencyJurisdiction := true, designatedMajorCrossing := true, demonstratedNeed := false} == false)

-- controlled by train-actuated devices (P01): except crossings controlled by automatic signals etc.
#guard (mayErectStopSign {agency := Agency.caltrans, highwayUnderAgencyJurisdiction := true, designatedMajorCrossing := true, demonstratedNeed := true, controlledByTrainActuatedDevices := true} == false)

-- local, controlled (P01): exception
#guard (mayErectStopSign {agency := Agency.localAuthority, highwayUnderAgencyJurisdiction := true, designatedMajorCrossing := true, demonstratedNeed := true, controlledByTrainActuatedDevices := true} == false)

-- defaults (P01): nothing
#guard (mayErectStopSign {} == false)

-- Caltrans, no designation and no need (P01): not designated
#guard (mayErectStopSign {agency := Agency.caltrans, highwayUnderAgencyJurisdiction := true} == false)

-- local, not under jurisdiction (P01): jurisdiction required
#guard (mayErectStopSign {agency := Agency.localAuthority, highwayUnderAgencyJurisdiction := false, designatedMajorCrossing := true, demonstratedNeed := true} == false)

-- Caltrans, explicit not controlled (P01): authorized
#guard (mayErectStopSign {agency := Agency.caltrans, highwayUnderAgencyJurisdiction := true, designatedMajorCrossing := true, demonstratedNeed := true, controlledByTrainActuatedDevices := false} == true)

end CaliforniaLaw.VEH.S21351_5
