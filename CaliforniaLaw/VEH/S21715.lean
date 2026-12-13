/-!
# Vehicle Code § 21715

Status: **passed**

## The law

Stats. 1983, Ch. 708, Sec. 8. In force from between 1983-01-01 and 1985-01-01 (exact day not in files).

**P01** (a) No passenger vehicle regardless of weight, or any other motor vehicle under 4,000 pounds unladen, shall draw or tow more than one vehicle in combination, except that an auxiliary dolly or tow dolly may be used with the towed vehicle.

**P02** (b) No motor vehicle under 4,000 pounds unladen shall tow any vehicle weighing 6,000 pounds or more gross.
-/

/-!
## Choices made where the text is open

- Does (b) apply to a passenger vehicle under 4,000 pounds unladen? I read it as applying to any motor vehicle under 4,000 pounds, passenger or not.
- Does "unladen" weight limit in (a) apply to "passenger vehicle"? I read "regardless of weight" as no weight limit for passenger vehicles.
-/

/-!
## Points a checker marked as unclear or missing

- dollies are kept out of the towed list by convention. Nothing stops a caller from entering a dolly as a towed vehicle, which would wrongly trigger P01.
-/

namespace CaliforniaLaw.VEH.S21715

/-- One motor vehicle towing situation (VEH 21715). -/
structure Case where
  /-- P01: the towing vehicle is a passenger vehicle (any weight). -/
  isPassengerVehicle : Bool := false
  /-- P01, P02: unladen weight of the towing motor vehicle, in pounds. -/
  towingUnladenPounds : Nat := 0
  /-- P01, P02: gross weight in pounds of each vehicle towed, one entry per towed vehicle.
      Auxiliary dollies and tow dollies are NOT entries in this list. -/
  towedGrossPounds : List Nat := []
  deriving DecidableEq, Repr

/-- True when P01 (a) is violated: the towing vehicle is a passenger vehicle (any weight) or a
    motor vehicle under 4,000 pounds unladen, and it draws or tows more than one vehicle in
    combination (dollies do not count). Does NOT cover (b) or any other law. -/
-- "No passenger vehicle regardless of weight, or any other motor vehicle under 4,000 pounds
-- unladen, shall draw or tow more than one vehicle in combination, except that an auxiliary
-- dolly or tow dolly may be used with the towed vehicle."
-- Dollies are not in the list, so the exception needs no code.
def violatesOneVehicleLimit (c : Case) : Bool :=
  (c.isPassengerVehicle || decide (c.towingUnladenPounds < 4000)) && decide (c.towedGrossPounds.length > 1)

/-- True when P02 (b) is violated: the towing motor vehicle is under 4,000 pounds unladen and
    tows any vehicle weighing 6,000 pounds or more gross. Does NOT cover (a) or any other law. -/
-- "No motor vehicle under 4,000 pounds unladen shall tow any vehicle weighing 6,000 pounds or
-- more gross."
-- Plainest reading: applies by weight only, to any motor vehicle (passenger or not).
def violatesTowedWeightLimit (c : Case) : Bool :=
  decide (c.towingUnladenPounds < 4000) && c.towedGrossPounds.any (fun w => decide (w ≥ 6000))

#guard violatesOneVehicleLimit { isPassengerVehicle := true, towingUnladenPounds := 9000, towedGrossPounds := [1, 2] } = true
#guard violatesOneVehicleLimit { isPassengerVehicle := true, towingUnladenPounds := 9000, towedGrossPounds := [1] } = false
#guard violatesOneVehicleLimit { towingUnladenPounds := 3999, towedGrossPounds := [1, 2] } = true
#guard violatesOneVehicleLimit { towingUnladenPounds := 4000, towedGrossPounds := [1, 2] } = false
#guard violatesOneVehicleLimit { towingUnladenPounds := 3999, towedGrossPounds := [] } = false
#guard violatesTowedWeightLimit { towingUnladenPounds := 3999, towedGrossPounds := [6000] } = true
#guard violatesTowedWeightLimit { towingUnladenPounds := 3999, towedGrossPounds := [5999] } = false
#guard violatesTowedWeightLimit { towingUnladenPounds := 4000, towedGrossPounds := [7000] } = false
#guard violatesTowedWeightLimit { towingUnladenPounds := 1000, towedGrossPounds := [100, 6001] } = true
#guard violatesTowedWeightLimit { towingUnladenPounds := 1000, towedGrossPounds := [] } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 3999 lb car towing two vehicles (P01): under 4,000 unladen, more than one vehicle
#guard (violatesOneVehicleLimit {towingUnladenPounds := 3999, towedGrossPounds := [1000, 1000]} == true)

-- exactly 4000 lb non-passenger towing two (P01): 4,000 is not under 4,000 and not a passenger vehicle
#guard (violatesOneVehicleLimit {towingUnladenPounds := 4000, towedGrossPounds := [1000, 1000]} == false)

-- 4001 lb non-passenger towing two (P01): over 4,000 and not passenger vehicle
#guard (violatesOneVehicleLimit {towingUnladenPounds := 4001, towedGrossPounds := [1000, 1000]} == false)

-- heavy passenger vehicle towing two (P01): passenger vehicle regardless of weight
#guard (violatesOneVehicleLimit {isPassengerVehicle := true, towingUnladenPounds := 8000, towedGrossPounds := [1000, 1000]} == true)

-- passenger vehicle towing three (P01): more than one vehicle
#guard (violatesOneVehicleLimit {isPassengerVehicle := true, towingUnladenPounds := 5000, towedGrossPounds := [500, 500, 500]} == true)

-- passenger vehicle towing one (P01): exactly one vehicle is allowed
#guard (violatesOneVehicleLimit {isPassengerVehicle := true, towingUnladenPounds := 3000, towedGrossPounds := [1000]} == false)

-- light vehicle towing one (P01): one vehicle is allowed
#guard (violatesOneVehicleLimit {towingUnladenPounds := 3000, towedGrossPounds := [1000]} == false)

-- light vehicle towing nothing (P01 P02): no towing at all
#guard (violatesOneVehicleLimit {towingUnladenPounds := 3000, towedGrossPounds := []} == false && violatesTowedWeightLimit {towingUnladenPounds := 3000, towedGrossPounds := []} == false)

-- 3999 lb towing exactly 6000 gross (P02): 6,000 or more
#guard (violatesTowedWeightLimit {towingUnladenPounds := 3999, towedGrossPounds := [6000]} == true)

-- 3999 lb towing 5999 gross (P02): under 6,000
#guard (violatesTowedWeightLimit {towingUnladenPounds := 3999, towedGrossPounds := [5999]} == false)

-- 3999 lb towing 6001 gross (P02): more than 6,000
#guard (violatesTowedWeightLimit {towingUnladenPounds := 3999, towedGrossPounds := [6001]} == true)

-- exactly 4000 lb towing 6000 (P02): towing vehicle not under 4,000
#guard (violatesTowedWeightLimit {towingUnladenPounds := 4000, towedGrossPounds := [6000]} == false)

-- 4001 lb towing 9000 (P02): towing vehicle not under 4,000
#guard (violatesTowedWeightLimit {towingUnladenPounds := 4001, towedGrossPounds := [9000]} == false)

-- heavy passenger vehicle towing 7000 (P01 P02): (b) only for under 4,000; one vehicle is fine under (a)
#guard (violatesTowedWeightLimit {isPassengerVehicle := true, towingUnladenPounds := 4500, towedGrossPounds := [7000]} == false && violatesOneVehicleLimit {isPassengerVehicle := true, towingUnladenPounds := 4500, towedGrossPounds := [7000]} == false)

-- light passenger vehicle towing 6000 (P02): a passenger vehicle is a motor vehicle under 4,000
#guard (violatesTowedWeightLimit {isPassengerVehicle := true, towingUnladenPounds := 3500, towedGrossPounds := [6000]} == true)

-- light vehicle towing two, one heavy (P01 P02): both limits broken; any towed vehicle 6,000+ counts
#guard (violatesOneVehicleLimit {towingUnladenPounds := 3999, towedGrossPounds := [1000, 6000]} == true && violatesTowedWeightLimit {towingUnladenPounds := 3999, towedGrossPounds := [1000, 6000]} == true)

-- light vehicle towing two light (P02): no single vehicle reaches 6,000
#guard (violatesTowedWeightLimit {towingUnladenPounds := 3999, towedGrossPounds := [5999, 5999]} == false)

-- heavy non-passenger towing two heavy (P01 P02): neither subdivision reaches a 10,000 lb non-passenger vehicle
#guard (violatesOneVehicleLimit {towingUnladenPounds := 10000, towedGrossPounds := [8000, 8000]} == false && violatesTowedWeightLimit {towingUnladenPounds := 10000, towedGrossPounds := [8000, 8000]} == false)

end CaliforniaLaw.VEH.S21715
