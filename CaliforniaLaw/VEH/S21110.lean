/-!
# Vehicle Code § 21110

Status: **passed**

## The law

Stats. 1959, Ch. 3. In force from between 1959-01-01 and 1961-01-01 (exact day not in files).

**P01** Local authorities may adopt rules and regulations by ordinance or resolution to require that all vehicles stop before entering or crossing the tracks at any highway railroad grade crossing when signs are in place giving notice thereof, but no such ordinance shall be effective unless approved by an order of the Public Utilities Commission.
-/

/-!
## Choices made where the text is open

- "when signs are in place giving notice thereof": is this a condition of the ordinance being valid or effective at all, or only of enforcing it at a given crossing? I treated it as a condition for effectiveness.
- The exact in-force date is unknown (1959-1961); not modelled.
- PUC-approved ordinance with no notice signs in place: "when signs are in place" may be a condition on the ordinance's validity or only on when the stop duty operates.
- PUC-approved ordinance requiring only some vehicles (not all) to stop: it may fall outside the grant, or be a lesser included power.
-/

/-!
## Points a checker marked as unclear or missing

- P01 makes PUC approval a condition only for an 'ordinance'. The Case cannot tell an ordinance from a resolution, and ordinanceEffective requires approvedByPUCOrder for both. Under the literal words a resolution might not need PUC approval.
- 'when signs are in place giving notice thereof' could limit when vehicles must stop, rather than whether the ordinance is valid. The code treats signs as a condition of effectiveness, which is a fair reading.
-/

namespace CaliforniaLaw.VEH.S21110

/-- Facts about a local ordinance or resolution requiring vehicles to stop at railroad crossings (P01). -/
structure Case where
  /-- P01: adopted by a local authority by ordinance or resolution. -/
  adoptedByLocalAuthority : Bool := true
  /-- P01: the rule requires ALL vehicles to stop before entering or crossing the tracks. -/
  requiresAllVehiclesStop : Bool := true
  /-- P01: the rule applies at a highway railroad grade crossing. -/
  atHighwayRailroadGradeCrossing : Bool := true
  /-- P01: signs giving notice of the stop requirement are in place at the crossing. -/
  noticeSignsInPlace : Bool := false
  /-- P01: the Public Utilities Commission has approved the ordinance by an order. -/
  approvedByPUCOrder : Bool := false
  deriving DecidableEq, Repr

/-- Whether the ordinance or resolution is a valid, effective exercise of the local authority under this section (P01). Does NOT cover penalties or other state law. -/
-- "Local authorities may adopt rules and regulations by ordinance or resolution to require
-- that all vehicles stop before entering or crossing the tracks at any highway railroad
-- grade crossing when signs are in place giving notice thereof, but no such ordinance
-- shall be effective unless approved by an order of the Public Utilities Commission."
-- Plainest reading: all five conditions must hold; "when signs are in place" is treated as
-- a condition of the authority (see the open points above).
def ordinanceEffective (c : Case) : Bool :=
  c.adoptedByLocalAuthority && c.requiresAllVehiclesStop &&
  c.atHighwayRailroadGradeCrossing && c.noticeSignsInPlace && c.approvedByPUCOrder

#guard ordinanceEffective ({ noticeSignsInPlace := true, approvedByPUCOrder := true } : Case) == true
#guard ordinanceEffective ({ noticeSignsInPlace := true } : Case) == false
#guard ordinanceEffective ({ approvedByPUCOrder := true } : Case) == false
#guard ordinanceEffective ({} : Case) == false
#guard ordinanceEffective ({ noticeSignsInPlace := true, approvedByPUCOrder := true, adoptedByLocalAuthority := false } : Case) == false
#guard ordinanceEffective ({ noticeSignsInPlace := true, approvedByPUCOrder := true, requiresAllVehiclesStop := false } : Case) == false
#guard ordinanceEffective ({ noticeSignsInPlace := true, approvedByPUCOrder := true, atHighwayRailroadGradeCrossing := false } : Case) == false
#guard ordinanceEffective ({ noticeSignsInPlace := false, approvedByPUCOrder := false, adoptedByLocalAuthority := false } : Case) == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all met (P01): signs and PUC approval
#guard (ordinanceEffective {noticeSignsInPlace := true, approvedByPUCOrder := true} == true)

-- no PUC approval (P01): not effective unless PUC approves
#guard (ordinanceEffective {noticeSignsInPlace := true, approvedByPUCOrder := false} == false)

-- no PUC, no signs (P01): no PUC approval
#guard (ordinanceEffective {} == false)

-- not local authority (P01): only local authorities
#guard (ordinanceEffective {adoptedByLocalAuthority := false, noticeSignsInPlace := true, approvedByPUCOrder := true} == false)

-- not grade crossing (P01): only at highway railroad grade crossings
#guard (ordinanceEffective {atHighwayRailroadGradeCrossing := false, noticeSignsInPlace := true, approvedByPUCOrder := true} == false)

-- not local, no PUC (P01): two failures
#guard (ordinanceEffective {adoptedByLocalAuthority := false, noticeSignsInPlace := true, approvedByPUCOrder := false} == false)

-- not crossing, no PUC (P01): two failures
#guard (ordinanceEffective {atHighwayRailroadGradeCrossing := false, noticeSignsInPlace := true} == false)

-- not all vehicles, no PUC (P01): no PUC approval regardless
#guard (ordinanceEffective {requiresAllVehiclesStop := false, noticeSignsInPlace := true, approvedByPUCOrder := false} == false)

-- no signs, no PUC (P01): no PUC approval
#guard (ordinanceEffective {noticeSignsInPlace := false, approvedByPUCOrder := false} == false)

-- all explicit true (P01): everything met
#guard (ordinanceEffective {adoptedByLocalAuthority := true, requiresAllVehiclesStop := true, atHighwayRailroadGradeCrossing := true, noticeSignsInPlace := true, approvedByPUCOrder := true} == true)

-- not local and not crossing (P01): two failures
#guard (ordinanceEffective {adoptedByLocalAuthority := false, atHighwayRailroadGradeCrossing := false, noticeSignsInPlace := true, approvedByPUCOrder := true} == false)

-- nothing (P01): nothing met
#guard (ordinanceEffective {adoptedByLocalAuthority := false, requiresAllVehiclesStop := false, atHighwayRailroadGradeCrossing := false, noticeSignsInPlace := false, approvedByPUCOrder := false} == false)

end CaliforniaLaw.VEH.S21110
