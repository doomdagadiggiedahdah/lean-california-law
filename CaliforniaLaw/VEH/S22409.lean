/-!
# Vehicle Code § 22409

Status: **passed**

## The law

Stats. 1959, Ch. 3. In force from between 1959-01-01 and 1961-01-01 (exact day not in files).

**P01** No person shall operate any vehicle equipped with any solid tire when such vehicle has a gross weight as set forth in the following table at any speed in excess of the speed set forth opposite such gross weight:

**P02** When gross weight
| Maximum speed
|
of vehicle and
| in miles
|
load is:
| per hour:
|
10,000 lbs. or more but less than 16,000 lbs.
| 25
|
16,000 lbs. or more but less than 22,000 lbs.
| 15
|
22,000 lbs. or more
| 12
|
-/

/-!
## Choices made where the text is open

- Below 10,000 lbs the table gives no limit, so this section sets none. Confirm that no limit applies there.
- "Gross weight of vehicle and load" is taken as the single `grossWeightLbs` figure in the header, with the load included.
-/

namespace CaliforniaLaw.VEH.S22409

/-- One vehicle being operated (P01, P02). -/
structure Case where
  /-- The vehicle is equipped with any solid tire (P01). -/
  hasSolidTire : Bool := false
  /-- Gross weight of the vehicle and load, in pounds (P02). -/
  grossWeightLbs : Nat := 0
  /-- Speed at which the vehicle is operated, in miles per hour (P01). -/
  speedMph : Nat := 0
  deriving DecidableEq, Repr

/-- Maximum lawful speed in miles per hour under this section for the vehicle (P02 table:
10,000 to under 16,000 lbs = 25; 16,000 to under 22,000 = 15; 22,000 or more = 12).
`none` means this section sets no speed limit (no solid tire, or under 10,000 lbs).
Does NOT cover other speed limits or whether the vehicle was in fact over the limit. -/
/- Table: "10,000 lbs. or more but less than 16,000 lbs. 25; 16,000 lbs. or more but less than
22,000 lbs. 15; 22,000 lbs. or more 12". -/
def maxSpeedMph (c : Case) : Option Nat :=
  if !c.hasSolidTire then none
  else if c.grossWeightLbs ≥ 22000 then some 12
  else if c.grossWeightLbs ≥ 16000 then some 15
  else if c.grossWeightLbs ≥ 10000 then some 25
  else none

/-- Whether the operation violates this section: solid tire, a limit applies, and speed exceeds it (P01).
Does NOT cover penalties or other laws. -/
/- "No person shall operate any vehicle equipped with any solid tire when such vehicle has a
gross weight as set forth in the following table at any speed in excess of the speed set forth
opposite such gross weight". -/
def isViolation (c : Case) : Bool :=
  match maxSpeedMph c with
  | none => false
  | some m => decide (c.speedMph > m)

#guard maxSpeedMph { hasSolidTire := true, grossWeightLbs := 9999 } == none
#guard maxSpeedMph { hasSolidTire := true, grossWeightLbs := 10000 } == some 25
#guard maxSpeedMph { hasSolidTire := true, grossWeightLbs := 15999 } == some 25
#guard maxSpeedMph { hasSolidTire := true, grossWeightLbs := 16000 } == some 15
#guard maxSpeedMph { hasSolidTire := true, grossWeightLbs := 21999 } == some 15
#guard maxSpeedMph { hasSolidTire := true, grossWeightLbs := 22000 } == some 12
#guard maxSpeedMph { grossWeightLbs := 30000 } == none
#guard isViolation { hasSolidTire := true, grossWeightLbs := 10000, speedMph := 25 } == false
#guard isViolation { hasSolidTire := true, grossWeightLbs := 10000, speedMph := 26 } == true
#guard isViolation { hasSolidTire := true, grossWeightLbs := 16000, speedMph := 15 } == false
#guard isViolation { hasSolidTire := true, grossWeightLbs := 16000, speedMph := 16 } == true
#guard isViolation { hasSolidTire := true, grossWeightLbs := 22000, speedMph := 12 } == false
#guard isViolation { hasSolidTire := true, grossWeightLbs := 22000, speedMph := 13 } == true
#guard isViolation { hasSolidTire := true, grossWeightLbs := 9999, speedMph := 60 } == false
#guard isViolation { grossWeightLbs := 30000, speedMph := 60 } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no solid tire (P01): only vehicles with solid tire
#guard (maxSpeedMph {hasSolidTire := false, grossWeightLbs := 30000} == (none : Option Nat))

-- 9,999 lbs (P02): below table
#guard (maxSpeedMph {hasSolidTire := true, grossWeightLbs := 9999} == (none : Option Nat))

-- 10,000 lbs (P02): 10,000 or more but less than 16,000
#guard (maxSpeedMph {hasSolidTire := true, grossWeightLbs := 10000} == (some 25 : Option Nat))

-- 15,999 lbs (P02): less than 16,000
#guard (maxSpeedMph {hasSolidTire := true, grossWeightLbs := 15999} == (some 25 : Option Nat))

-- 16,000 lbs (P02): 16,000 or more but less than 22,000
#guard (maxSpeedMph {hasSolidTire := true, grossWeightLbs := 16000} == (some 15 : Option Nat))

-- 21,999 lbs (P02): less than 22,000
#guard (maxSpeedMph {hasSolidTire := true, grossWeightLbs := 21999} == (some 15 : Option Nat))

-- 22,000 lbs (P02): 22,000 or more
#guard (maxSpeedMph {hasSolidTire := true, grossWeightLbs := 22000} == (some 12 : Option Nat))

-- 60,000 lbs (P02): 22,000 or more
#guard (maxSpeedMph {hasSolidTire := true, grossWeightLbs := 60000} == (some 12 : Option Nat))

-- 10,000 lbs at 25 (P01 P02): not in excess of 25
#guard (isViolation {hasSolidTire := true, grossWeightLbs := 10000, speedMph := 25} == false)

-- 10,000 lbs at 26 (P01 P02): in excess of 25
#guard (isViolation {hasSolidTire := true, grossWeightLbs := 10000, speedMph := 26} == true)

-- 16,000 lbs at 15 (P01 P02): not in excess of 15
#guard (isViolation {hasSolidTire := true, grossWeightLbs := 16000, speedMph := 15} == false)

-- 16,000 lbs at 16 (P01 P02): in excess of 15
#guard (isViolation {hasSolidTire := true, grossWeightLbs := 16000, speedMph := 16} == true)

-- 15,999 lbs at 20 (P01 P02): limit 25 below 16,000
#guard (isViolation {hasSolidTire := true, grossWeightLbs := 15999, speedMph := 20} == false)

-- 22,000 lbs at 12 (P01 P02): not in excess of 12
#guard (isViolation {hasSolidTire := true, grossWeightLbs := 22000, speedMph := 12} == false)

-- 22,000 lbs at 13 (P01 P02): in excess of 12
#guard (isViolation {hasSolidTire := true, grossWeightLbs := 22000, speedMph := 13} == true)

-- 21,999 lbs at 13 (P01 P02): limit 15
#guard (isViolation {hasSolidTire := true, grossWeightLbs := 21999, speedMph := 13} == false)

-- no solid tire, heavy and fast (P01): section applies only to solid tires
#guard (isViolation {hasSolidTire := false, grossWeightLbs := 30000, speedMph := 60} == false)

-- 9,999 lbs fast (P01 P02): no limit under this section
#guard (isViolation {hasSolidTire := true, grossWeightLbs := 9999, speedMph := 60} == false)

end CaliforniaLaw.VEH.S22409
