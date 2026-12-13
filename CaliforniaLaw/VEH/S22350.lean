/-!
# Vehicle Code § 22350

Status: **passed**

## The law

Stats. 1963, Ch. 252. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** No person shall drive a vehicle upon a highway at a speed greater than is reasonable or prudent having due regard for weather, visibility, the traffic on, and the surface and width of, the highway, and in no event at a speed which endangers the safety of persons or property.
-/

/-!
## Points a checker marked as unclear or missing

- the five 'due regard' factors (weather, visibility, traffic, surface, width) are folded into one judgment Bool, speedGreaterThanReasonable. The section treats them as factors to weigh, not separate elements, so this is a fair encoding. It gives no check that the fact-finder actually considered them.
- 'reasonable or prudent' is modelled as one combined judgment. A literal reading could prohibit a speed that is greater than either what is reasonable or what is prudent. With one Bool covering 'greater than reasonable or prudent', the distinction cannot produce a different answer in this model.
- 'vehicle', 'highway' and 'drive' are not defined in this section. Their meaning comes from other sections, and drivingVehicle and onHighway are taken as given inputs.
-/

namespace CaliforniaLaw.VEH.S22350

/-- Facts about one occasion of a person driving, for VEH:22350 (P01). -/
structure Case where
  /-- The person was driving a vehicle (P01 "drive a vehicle"). -/
  drivingVehicle : Bool := true
  /-- The driving took place upon a highway (P01 "upon a highway"). -/
  onHighway : Bool := true
  /-- Speed of the vehicle in miles per hour. Informational; the legal judgment is in the two fields below. -/
  speedMph : Nat := 0
  /-- The speed was greater than is reasonable or prudent, having due regard for weather, visibility,
      the traffic on the highway, and the surface and width of the highway (P01). This is a
      judgment left to the fact-finder/court; it is one yes/no field. true = speed WAS greater than
      reasonable or prudent; false = speed was reasonable or prudent. -/
  speedGreaterThanReasonable : Bool := false
  /-- The speed endangered the safety of persons or property (P01 "in no event at a speed which
      endangers the safety of persons or property"). Independent of the field above: true = it did
      endanger, even if the speed might otherwise seem reasonable for the conditions. -/
  speedEndangersSafety : Bool := false
  deriving DecidableEq, Repr

/-- Whether the person's driving violates the section's speed prohibition (P01): true if they drove a
    vehicle upon a highway and either the speed was greater than reasonable or prudent, or it
    endangered the safety of persons or property. It does NOT cover penalties, other speed
    limits in other sections, or whether the person was cited or convicted. -/
-- P01: "No person shall drive a vehicle upon a highway at a speed greater than is reasonable
-- or prudent having due regard for weather, visibility, the traffic on, and the surface and
-- width of, the highway, and in no event at a speed which endangers the safety of persons
-- or property."
-- Reading: driving a vehicle on a highway AND (unreasonable speed OR endangering speed).
-- "in no event" makes the endangering limb independent of the reasonableness limb.
def violatesSpeedRule (c : Case) : Bool :=
  c.drivingVehicle && c.onHighway && (c.speedGreaterThanReasonable || c.speedEndangersSafety)

-- Tests
#guard violatesSpeedRule {} = false
#guard violatesSpeedRule { speedGreaterThanReasonable := true } = true
#guard violatesSpeedRule { speedEndangersSafety := true } = true
#guard violatesSpeedRule { speedGreaterThanReasonable := true, speedEndangersSafety := true } = true
#guard violatesSpeedRule { speedGreaterThanReasonable := true, onHighway := false } = false
#guard violatesSpeedRule { speedEndangersSafety := true, onHighway := false } = false
#guard violatesSpeedRule { speedGreaterThanReasonable := true, drivingVehicle := false } = false
#guard violatesSpeedRule { speedEndangersSafety := true, drivingVehicle := false } = false
#guard violatesSpeedRule { speedMph := 200 } = false
#guard violatesSpeedRule { speedMph := 0, speedEndangersSafety := true } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all defaults: reasonable, safe speed (P01): driving on highway at a speed neither unreasonable nor endangering is not prohibited
#guard (violatesSpeedRule {} == false)

-- unreasonable speed only (P01): speed greater than reasonable or prudent is prohibited
#guard (violatesSpeedRule {speedGreaterThanReasonable := true} == true)

-- endangering speed only (P01): in no event at a speed which endangers safety of persons or property
#guard (violatesSpeedRule {speedEndangersSafety := true} == true)

-- unreasonable and endangering (P01): both prohibited conditions met
#guard (violatesSpeedRule {speedGreaterThanReasonable := true, speedEndangersSafety := true} == true)

-- unreasonable but not on highway (P01): prohibition applies only to driving upon a highway
#guard (violatesSpeedRule {onHighway := false, speedGreaterThanReasonable := true} == false)

-- endangering but not on highway (P01): prohibition applies only upon a highway
#guard (violatesSpeedRule {onHighway := false, speedEndangersSafety := true} == false)

-- both bad but not on highway (P01): highway element missing
#guard (violatesSpeedRule {onHighway := false, speedGreaterThanReasonable := true, speedEndangersSafety := true} == false)

-- unreasonable but not driving (P01): prohibition is on driving a vehicle
#guard (violatesSpeedRule {drivingVehicle := false, speedGreaterThanReasonable := true} == false)

-- endangering but not driving (P01): prohibition is on driving a vehicle
#guard (violatesSpeedRule {drivingVehicle := false, speedEndangersSafety := true} == false)

-- not driving and not on highway, both bad (P01): neither driving nor highway element met
#guard (violatesSpeedRule {drivingVehicle := false, onHighway := false, speedGreaterThanReasonable := true, speedEndangersSafety := true} == false)

-- not driving, nothing bad (P01): no element of the prohibition met
#guard (violatesSpeedRule {drivingVehicle := false} == false)

-- high mph but judged reasonable and safe (P01): section sets no numeric limit; only reasonableness and endangerment matter
#guard (violatesSpeedRule {speedMph := 100} == false)

-- low mph but endangering (P01): in no event at a speed which endangers safety, regardless of how low
#guard (violatesSpeedRule {speedMph := 10, speedEndangersSafety := true} == true)

-- low mph but unreasonable for conditions (P01): speed greater than reasonable having regard for conditions is prohibited, no numeric floor
#guard (violatesSpeedRule {speedMph := 15, speedGreaterThanReasonable := true} == true)

-- moderate mph, reasonable, safe (P01): no prohibited condition
#guard (violatesSpeedRule {speedMph := 55} == false)

-- high mph, unreasonable and endangering (P01): both prohibited conditions met on a highway while driving
#guard (violatesSpeedRule {speedMph := 90, speedGreaterThanReasonable := true, speedEndangersSafety := true} == true)

end CaliforniaLaw.VEH.S22350
