/-!
# Vehicle Code § 21101.2

Status: **passed**

## The law

Stats. 1982, Ch. 710, Sec. 3. In force from 1982-09-08.

**P01** Local authorities may adopt rules and regulations by ordinance or resolution to provide that if a peace officer, as defined in Chapter 4.5 (commencing with Section 830) of Title 3 of Part 2 of the Penal Code, determines that the traffic load on a particular street or highway, or a portion thereof, is such that little or no vehicular flow is occurring and, additionally, if the peace officer finds that a significant number of vehicles are not promptly moving when an opportunity arises to do so, then the peace officer may divert vehicles, excepting public safety or emergency vehicles, from that street or highway, or portion thereof, subject to traffic congestion until such time as reasonably flowing traffic is restored.
-/

/-!
## Choices made where the text is open

- The section does not say how "little or no vehicular flow" or "a significant number" is measured; both are the officer's yes/no determinations in the header.
- "Until such time as reasonably flowing traffic is restored" is read as ending the power to divert once flowRestored is true.
- The in-force date is given only as 1982-09-08 with no date field in the header; no date is modelled.
-/

namespace CaliforniaLaw.VEH.S21101_2

/-- Facts about a traffic diversion by an officer (VEH 21101.2). -/
structure Case where
  /-- The local authority adopted an ordinance or resolution providing for such diversion (P01). -/
  ordinanceAdopted : Bool := false
  /-- The person diverting is a peace officer as defined in Penal Code Chapter 4.5 (Section 830 ff.) (P01). -/
  isPeaceOfficer : Bool := false
  /-- The officer determines the traffic load is such that little or no vehicular flow is occurring (P01). -/
  littleOrNoFlow : Bool := false
  /-- The officer finds a significant number of vehicles are not promptly moving when an opportunity arises to do so (P01). -/
  significantNumberNotMoving : Bool := false
  /-- The vehicle to be diverted is a public safety or emergency vehicle (P01). -/
  vehicleIsPublicSafetyOrEmergency : Bool := false
  /-- Reasonably flowing traffic has been restored on that street or highway portion (P01). -/
  flowRestored : Bool := false
  deriving DecidableEq, Repr

/-- Whether the officer may divert this vehicle from the congested street or highway portion now (P01). Does NOT cover how the diversion is done or other authority. -/
-- "Local authorities may adopt rules and regulations by ordinance or resolution to provide that
-- if a peace officer ... determines that the traffic load ... is such that little or no
-- vehicular flow is occurring and, additionally, if the peace officer finds that a significant
-- number of vehicles are not promptly moving when an opportunity arises to do so, then the peace
-- officer may divert vehicles, excepting public safety or emergency vehicles, ... until such time
-- as reasonably flowing traffic is restored."
-- Both findings are required ("and, additionally"); the exception attaches to the vehicle;
-- the power ends once flow is restored.
def mayDivert (c : Case) : Bool :=
  c.ordinanceAdopted && c.isPeaceOfficer && c.littleOrNoFlow && c.significantNumberNotMoving
    && !c.vehicleIsPublicSafetyOrEmergency && !c.flowRestored

#guard mayDivert { ordinanceAdopted := true, isPeaceOfficer := true, littleOrNoFlow := true, significantNumberNotMoving := true }
#guard !mayDivert { isPeaceOfficer := true, littleOrNoFlow := true, significantNumberNotMoving := true }
#guard !mayDivert { ordinanceAdopted := true, littleOrNoFlow := true, significantNumberNotMoving := true }
#guard !mayDivert { ordinanceAdopted := true, isPeaceOfficer := true, significantNumberNotMoving := true }
#guard !mayDivert { ordinanceAdopted := true, isPeaceOfficer := true, littleOrNoFlow := true }
#guard !mayDivert { ordinanceAdopted := true, isPeaceOfficer := true, littleOrNoFlow := true, significantNumberNotMoving := true, vehicleIsPublicSafetyOrEmergency := true }
#guard !mayDivert { ordinanceAdopted := true, isPeaceOfficer := true, littleOrNoFlow := true, significantNumberNotMoving := true, flowRestored := true }
#guard !mayDivert {}

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions met (P01): ordinance, peace officer, both findings, ordinary vehicle, flow not restored
#guard (mayDivert {ordinanceAdopted := true, isPeaceOfficer := true, littleOrNoFlow := true, significantNumberNotMoving := true} == true)

-- no ordinance (P01): authority comes from local ordinance or resolution
#guard (mayDivert {isPeaceOfficer := true, littleOrNoFlow := true, significantNumberNotMoving := true} == false)

-- not a peace officer (P01): only a peace officer may divert
#guard (mayDivert {ordinanceAdopted := true, littleOrNoFlow := true, significantNumberNotMoving := true} == false)

-- flow occurring (P01): requires little or no vehicular flow
#guard (mayDivert {ordinanceAdopted := true, isPeaceOfficer := true, significantNumberNotMoving := true} == false)

-- vehicles moving promptly (P01): additionally requires significant number not promptly moving
#guard (mayDivert {ordinanceAdopted := true, isPeaceOfficer := true, littleOrNoFlow := true} == false)

-- emergency vehicle (P01): public safety and emergency vehicles excepted
#guard (mayDivert {ordinanceAdopted := true, isPeaceOfficer := true, littleOrNoFlow := true, significantNumberNotMoving := true, vehicleIsPublicSafetyOrEmergency := true} == false)

-- flow restored (P01): diversion only until reasonably flowing traffic restored
#guard (mayDivert {ordinanceAdopted := true, isPeaceOfficer := true, littleOrNoFlow := true, significantNumberNotMoving := true, flowRestored := true} == false)

-- nothing (P01): no conditions
#guard (mayDivert {} == false)

-- neither finding (P01): both findings missing
#guard (mayDivert {ordinanceAdopted := true, isPeaceOfficer := true} == false)

-- emergency vehicle after flow restored (P01): both bars
#guard (mayDivert {ordinanceAdopted := true, isPeaceOfficer := true, littleOrNoFlow := true, significantNumberNotMoving := true, vehicleIsPublicSafetyOrEmergency := true, flowRestored := true} == false)

-- non-officer, emergency vehicle (P01): not a peace officer and excepted vehicle
#guard (mayDivert {ordinanceAdopted := true, littleOrNoFlow := true, significantNumberNotMoving := true, vehicleIsPublicSafetyOrEmergency := true} == false)

-- findings but no ordinance and no officer (P01): no authority
#guard (mayDivert {littleOrNoFlow := true, significantNumberNotMoving := true} == false)

end CaliforniaLaw.VEH.S21101_2
