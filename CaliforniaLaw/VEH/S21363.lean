/-!
# Vehicle Code § 21363

Status: **passed**

## The law

Stats. 1959, Ch. 3. In force from between 1959-01-01 and 1961-01-01 (exact day not in files).

**P01** Detour signs shall be erected at the nearest points of detour from that portion of a highway, or from any bridge, which is closed to traffic while under construction or repair.
-/

/-!
## Points a checker marked as unclear or missing

- The code does not model where the signs go ('nearest points of detour') or who must put them up. It only answers whether signs are required.
-/

namespace CaliforniaLaw.VEH.S21363

/-- A situation on a road (VEH 21363, P01). -/
structure Case where
  /-- The place in question is a portion of a highway or a bridge (P01). -/
  isHighwayPortionOrBridge : Bool := true
  /-- That portion or bridge is closed to traffic (P01). -/
  closedToTraffic : Bool := false
  /-- The closure is because it is under construction or repair (P01). -/
  underConstructionOrRepair : Bool := false
  deriving DecidableEq, Repr

/-- True when detour signs must be erected at the nearest points of detour from the portion or bridge (P01). It does not say who erects them, or where exactly. -/
-- "Detour signs shall be erected at the nearest points of detour from that portion of a highway,
-- or from any bridge, which is closed to traffic while under construction or repair."
def detourSignsRequired (c : Case) : Bool :=
  c.isHighwayPortionOrBridge && c.closedToTraffic && c.underConstructionOrRepair

#guard detourSignsRequired { closedToTraffic := true, underConstructionOrRepair := true } = true
#guard detourSignsRequired {} = false
#guard detourSignsRequired { closedToTraffic := true } = false
#guard detourSignsRequired { underConstructionOrRepair := true } = false
#guard detourSignsRequired { isHighwayPortionOrBridge := false, closedToTraffic := true, underConstructionOrRepair := true } = false
#guard detourSignsRequired { isHighwayPortionOrBridge := false } = false
#guard detourSignsRequired { isHighwayPortionOrBridge := true, closedToTraffic := false, underConstructionOrRepair := true } = false
#guard detourSignsRequired { closedToTraffic := true, underConstructionOrRepair := false } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- bridge closed for construction (P01): closed to traffic while under construction or repair
#guard (detourSignsRequired {isHighwayPortionOrBridge := true, closedToTraffic := true, underConstructionOrRepair := true} == true)

-- defaults closed and under repair (P01): highway portion closed while under repair
#guard (detourSignsRequired {closedToTraffic := true, underConstructionOrRepair := true} == true)

-- nothing closed (P01): not closed, no work
#guard (detourSignsRequired {} == false)

-- closed, no construction or repair (P01): closure must be while under construction or repair
#guard (detourSignsRequired {closedToTraffic := true} == false)

-- under construction but open (P01): must be closed to traffic
#guard (detourSignsRequired {underConstructionOrRepair := true} == false)

-- not a highway or bridge, closed for work (P01): only highway portions or bridges
#guard (detourSignsRequired {isHighwayPortionOrBridge := false, closedToTraffic := true, underConstructionOrRepair := true} == false)

-- not highway, closed only (P01): no condition met fully
#guard (detourSignsRequired {isHighwayPortionOrBridge := false, closedToTraffic := true, underConstructionOrRepair := false} == false)

-- not highway, work only (P01): not closed, not highway
#guard (detourSignsRequired {isHighwayPortionOrBridge := false, closedToTraffic := false, underConstructionOrRepair := true} == false)

-- not highway, nothing (P01): nothing applies
#guard (detourSignsRequired {isHighwayPortionOrBridge := false, closedToTraffic := false, underConstructionOrRepair := false} == false)

-- highway explicit, open, no work (P01): not closed
#guard (detourSignsRequired {isHighwayPortionOrBridge := true, closedToTraffic := false, underConstructionOrRepair := false} == false)

-- highway explicit, closed, no work (P01): closure not for construction or repair
#guard (detourSignsRequired {isHighwayPortionOrBridge := true, closedToTraffic := true, underConstructionOrRepair := false} == false)

-- highway explicit, open, under repair (P01): not closed to traffic
#guard (decide (detourSignsRequired {isHighwayPortionOrBridge := true, closedToTraffic := false, underConstructionOrRepair := true} = false))

end CaliforniaLaw.VEH.S21363
