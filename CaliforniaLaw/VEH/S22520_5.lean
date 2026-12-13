/-!
# Vehicle Code § 22520.5

Status: **passed**

## The law

Stats. 1988, Ch. 924, Sec. 10. In force from between 1988-01-01 and 1990-01-01 (exact day not in files).

**P01** (a) No person shall solicit, display, sell, offer for sale, or otherwise vend or attempt to vend any merchandise or service while being wholly or partly within any of the following:

**P02** (1) The right-of-way of any freeway, including any on ramp, off ramp, or roadway shoulder which lies within the right-of-way of the freeway.

**P03** (2) Any roadway or adjacent shoulder within 500 feet of a freeway off ramp or on ramp.

**P04** (3) Any sidewalk within 500 feet of
a freeway off ramp or on ramp, when vending or attempting to vend to vehicular traffic.

**P05** (b) Subdivision (a) does not apply to a roadside rest area or vista point located within a freeway right-of-way which is subject to Section 22520.6, to a tow truck or service vehicle rendering assistance to a disabled vehicle, or to a person issued a permit to vend upon the freeway pursuant to Section 670 of the Streets and Highways Code.

**P06** (c) A violation of this section is an infraction.

**P07** A second or subsequent conviction of a violation of this section is a misdemeanor.
-/

/-!
## Choices made where the text is open

- "A second or subsequent conviction" is read as priorConvictions >= 1. Is that right, or does it only matter for sentencing, not for the offense level?
- The "when vending or attempting to vend to vehicular traffic" qualifier is read as applying only to sidewalks (P04), not to freeway right-of-way or roadway. Confirm.
- The exemptions in P05 are read as each removing the violation on its own. The rest area exemption needs it to be subject to Section 22520.6, which is one fact in the header.
- A person flagged as in a rest area/vista point and also on a roadway or sidewalk within 500 feet of a ramp (outside the right-of-way): whether the rest-area exemption covers the other place is not stated.
- A permit holder vending on a roadway or sidewalk within 500 feet of a ramp (not on the freeway itself): the permit is "to vend upon the freeway", and it is unclear whether the exemption reaches the other places.
-/

/-!
## Points a checker marked as unclear or missing

- P07 classifies a 'second or subsequent conviction'. The code counts prior convictions of this section, which is a fair way to identify a second conviction.
- The P05 rest-area exemption is a boolean that applies no matter which zone flag is set. In practice a rest area lies within the freeway right-of-way, so this does not produce a contrary result on realistic facts.
- The 500-foot distance is given as pre-decided booleans. Whether exactly 500 ft counts as 'within' cannot be tested.
-/

namespace CaliforniaLaw.VEH.S22520_5

/-- Facts for VEH 22520.5 (P01-P07): vending near freeways. -/
structure Case where
  /-- The person solicits, displays, sells, offers for sale or otherwise vends (or attempts to vend) merchandise or service (P01). -/
  isVending : Bool := true
  /-- The person is wholly or partly within a freeway right-of-way, including on ramp, off ramp or shoulder within it (P02). -/
  inFreewayRightOfWay : Bool := false
  /-- The person is wholly or partly on a roadway or adjacent shoulder within 500 feet of a freeway on ramp or off ramp (P03). -/
  onRoadwayOrShoulderWithin500ft : Bool := false
  /-- The person is wholly or partly on a sidewalk within 500 feet of a freeway on ramp or off ramp (P04). -/
  onSidewalkWithin500ft : Bool := false
  /-- The person is vending or attempting to vend to vehicular traffic (P04). -/
  vendingToVehicularTraffic : Bool := false
  /-- The place is a roadside rest area or vista point within a freeway right-of-way subject to Section 22520.6 (P05). -/
  inRestAreaOrVistaPoint : Bool := false
  /-- The person is a tow truck or service vehicle rendering assistance to a disabled vehicle (P05). -/
  isTowOrServiceAssisting : Bool := false
  /-- The person has a permit to vend upon the freeway under Streets and Highways Code Section 670 (P05). -/
  hasStreetsHighwaysPermit : Bool := false
  /-- Number of prior convictions of violating this section (P07). -/
  priorConvictions : Nat := 0
  deriving DecidableEq, Repr

/-- Classification of the violation. -/
inductive Offense where
  /-- No violation. -/
  | none
  /-- Infraction (P06). -/
  | infraction
  /-- Misdemeanor, for a second or subsequent conviction (P07). -/
  | misdemeanor
  deriving DecidableEq, Repr

/-- The offense level for this conduct under P06-P07: none if not a violation, infraction for a first violation, misdemeanor if there are prior convictions.
Does NOT cover penalties or fines. -/
/- (a) "No person shall solicit, display, sell, offer for sale, or otherwise vend or attempt to vend any merchandise or service while being wholly or partly within any of the following:
   (1) The right-of-way of any freeway ... (2) Any roadway or adjacent shoulder within 500 feet of a freeway off ramp or on ramp.
   (3) Any sidewalk within 500 feet of a freeway off ramp or on ramp, when vending or attempting to vend to vehicular traffic."
   (b) "Subdivision (a) does not apply to a roadside rest area or vista point ... , to a tow truck or service vehicle rendering assistance to a disabled vehicle, or to a person issued a permit".
   (c) "A violation of this section is an infraction."
   "A second or subsequent conviction ... is a misdemeanor."
   Reading: the "when vending to vehicular traffic" qualifier attaches only to the sidewalk place (3).
   Any one exemption in (b) removes the violation. "Second or subsequent conviction" is read as at least one prior conviction. -/
def offense (c : Case) : Offense :=
  let place := c.inFreewayRightOfWay || c.onRoadwayOrShoulderWithin500ft
    || (c.onSidewalkWithin500ft && c.vendingToVehicularTraffic)
  let exempt := c.inRestAreaOrVistaPoint || c.isTowOrServiceAssisting || c.hasStreetsHighwaysPermit
  if c.isVending && place && !exempt then
    (if c.priorConvictions ≥ 1 then Offense.misdemeanor else Offense.infraction)
  else Offense.none

#guard offense {} = Offense.none
#guard offense { inFreewayRightOfWay := true } = Offense.infraction
#guard offense { onRoadwayOrShoulderWithin500ft := true } = Offense.infraction
#guard offense { onSidewalkWithin500ft := true } = Offense.none
#guard offense { onSidewalkWithin500ft := true, vendingToVehicularTraffic := true } = Offense.infraction
#guard offense { inFreewayRightOfWay := true, priorConvictions := 0 } = Offense.infraction
#guard offense { inFreewayRightOfWay := true, priorConvictions := 1 } = Offense.misdemeanor
#guard offense { inFreewayRightOfWay := true, isVending := false } = Offense.none
#guard offense { inFreewayRightOfWay := true, isTowOrServiceAssisting := true } = Offense.none
#guard offense { inFreewayRightOfWay := true, hasStreetsHighwaysPermit := true, priorConvictions := 3 } = Offense.none
#guard offense { inFreewayRightOfWay := true, inRestAreaOrVistaPoint := true } = Offense.none

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- vending in freeway right-of-way, first (P01 P02 P06): vending within the freeway right-of-way is barred; a violation is an infraction
#guard (offense {inFreewayRightOfWay := true} == Offense.infraction)

-- in right-of-way but not vending (P01): only soliciting/selling/vending is barred
#guard (offense {isVending := false, inFreewayRightOfWay := true} == Offense.none)

-- vending in none of the places (P01): no listed place
#guard (offense {} == Offense.none)

-- roadway within 500 ft of ramp (P01 P03 P06): roadway or shoulder within 500 feet of a ramp is listed; no traffic condition
#guard (offense {onRoadwayOrShoulderWithin500ft := true} == Offense.infraction)

-- roadway within 500 ft, zero priors stated (P03 P06 P07): first violation is an infraction
#guard (offense {onRoadwayOrShoulderWithin500ft := true, vendingToVehicularTraffic := true, priorConvictions := 0} == Offense.infraction)

-- sidewalk, not to vehicular traffic (P04): sidewalk vending is barred only when vending to vehicular traffic
#guard (offense {onSidewalkWithin500ft := true} == Offense.none)

-- sidewalk, to vehicular traffic (P04 P06): both sidewalk conditions met
#guard (offense {onSidewalkWithin500ft := true, vendingToVehicularTraffic := true} == Offense.infraction)

-- to vehicular traffic but in no listed place (P01 P04): selling to traffic alone is not one of the places
#guard (offense {vendingToVehicularTraffic := true} == Offense.none)

-- rest area in right-of-way (P02 P05): subdivision (a) does not apply to a rest area or vista point
#guard (offense {inFreewayRightOfWay := true, inRestAreaOrVistaPoint := true} == Offense.none)

-- tow truck assisting (P02 P05): tow truck rendering assistance exempt
#guard (offense {inFreewayRightOfWay := true, isTowOrServiceAssisting := true} == Offense.none)

-- permit holder on freeway (P02 P05): person issued a Section 670 permit exempt
#guard (offense {inFreewayRightOfWay := true, hasStreetsHighwaysPermit := true} == Offense.none)

-- second conviction (P02 P07): second conviction is a misdemeanor
#guard (offense {inFreewayRightOfWay := true, priorConvictions := 1} == Offense.misdemeanor)

-- third conviction (P02 P07): subsequent conviction is a misdemeanor
#guard (offense {inFreewayRightOfWay := true, priorConvictions := 2} == Offense.misdemeanor)

-- sidewalk to traffic with a prior (P04 P07): violation plus prior conviction
#guard (offense {onSidewalkWithin500ft := true, vendingToVehicularTraffic := true, priorConvictions := 1} == Offense.misdemeanor)

-- prior but no violation now (P01 P07): no violation in this conduct
#guard (offense {priorConvictions := 1} == Offense.none)

-- tow truck with priors (P05 P07): exempt, so no violation regardless of priors
#guard (offense {inFreewayRightOfWay := true, isTowOrServiceAssisting := true, priorConvictions := 3} == Offense.none)

-- sidewalk not to traffic with prior (P04 P07): no violation, priors irrelevant
#guard (offense {onSidewalkWithin500ft := true, priorConvictions := 2} == Offense.none)

end CaliforniaLaw.VEH.S22520_5
