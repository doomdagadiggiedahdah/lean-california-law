/-!
# Vehicle Code § 22953

Status: **passed**

## The law

Stats. 2006, Ch. 609, Sec. 5 (AB 2210, 2005-06 session). In force from 2007-01-01.

**P01** (a) An owner or person in lawful possession of private property that is held open to the public, or a discernible portion thereof, for parking of vehicles at no fee, or an employee or agent thereof, shall not tow or remove, or cause the towing or removal, of a vehicle within one hour of the vehicle being parked.

**P02** (b) Notwithstanding subdivision (a), a vehicle may be removed immediately after being illegally parked within 15 feet of a fire hydrant, in a fire lane, in a manner that interferes with an entrance to, or an exit from, the private property, or in a parking space or stall legally designated for disabled persons.

**P03** (c) Subdivision (a) does not apply to property designated for parking at residential property, or to property designated for parking at a hotel or motel where the parking stalls or spaces are clearly marked for a specific room.

**P04** (d) It is the intent of the Legislature in the adoption of subdivision (a) to avoid causing the unnecessary stranding of motorists and placing them in dangerous situations, when traffic citations and other civil remedies are available, thereby promoting the safety of the general public.

**P05** (e) A person who violates subdivision (a) is civilly liable to the owner of the vehicle or his or her agent for two times the amount of the towing and storage charges.
-/

/-!
## Choices made where the text is open

- "Within one hour of the vehicle being parked": read as fewer than 60 minutes. A tow at exactly 60 minutes is treated as allowed. It could instead mean 60 minutes or fewer. Confirm.
- The exceptions in (b) apply only if the vehicle was "illegally" parked; the header fields already say "illegally parked", so no separate illegality fact is used.
- In (b), "removed immediately after being illegally parked" lets the vehicle be removed at any time from the moment of illegal parking; no time limit is applied.
- Liability under (e) requires a violation of (a); the rule does not check whether the person paying is the owner, possessor, employee or agent beyond towedByOwnerOrAgent.
- Towed at exactly 60 minutes: unclear whether that is "within one hour" of being parked.
-/

/-!
## Points a checker marked as unclear or missing

- audit 1 case 0: One reading treats 'within one hour' as inclusive, so a tow at exactly 60 minutes still falls inside the hour and is a violation. The other reading says that at 60 minutes a full hour has passed, so the bar no longer applies. The words do not settle the exact boundary.
-/

namespace CaliforniaLaw.VEH.S22953

/-- Facts about a vehicle towed from private property. -/
structure Case where
  /-- P01: the property (or the discernible portion) is private and held open to the public for
  free parking (no fee). -/
  openFreeParkingToPublic : Bool := true
  /-- P01: the tower is the owner, person in lawful possession, or their employee or agent
  (or caused the removal). -/
  towedByOwnerOrAgent : Bool := true
  /-- P01: minutes between the vehicle being parked and its towing/removal. -/
  minutesParkedBeforeTow : Nat := 0
  /-- P02: vehicle was illegally parked within 15 feet of a fire hydrant. -/
  nearHydrant : Bool := false
  /-- P02: vehicle was illegally parked in a fire lane. -/
  inFireLane : Bool := false
  /-- P02: vehicle was illegally parked so as to interfere with an entrance or exit of the
  property. -/
  blockingEntranceOrExit : Bool := false
  /-- P02: vehicle was illegally parked in a space legally designated for disabled persons. -/
  inDisabledSpace : Bool := false
  /-- P03: the parking is designated for residential property. -/
  residentialParking : Bool := false
  /-- P03: the parking is at a hotel or motel and the stalls are clearly marked for a specific
  room. -/
  hotelStallMarkedForRoom : Bool := false
  /-- P05: towing charges in cents. -/
  towingChargesCents : Nat := 0
  /-- P05: storage charges in cents. -/
  storageChargesCents : Nat := 0
  deriving DecidableEq, Repr

/-- Whether the tow/removal violates P01 (true = it violated subdivision (a); exceptions in
P02 and P03 considered). Does NOT cover the legislature's intent (P04) or other remedies. -/
-- (a) "An owner or person in lawful possession of private property that is held open to the
-- public ... for parking of vehicles at no fee, or an employee or agent thereof, shall not tow
-- or remove, or cause the towing or removal, of a vehicle within one hour of the vehicle being
-- parked."
-- (b) "Notwithstanding subdivision (a), a vehicle may be removed immediately after being
-- illegally parked within 15 feet of a fire hydrant, in a fire lane, in a manner that interferes
-- with an entrance to, or an exit from, the private property, or in a parking space or stall
-- legally designated for disabled persons."
-- (c) "Subdivision (a) does not apply to property designated for parking at residential property,
-- or to property designated for parking at a hotel or motel where the parking stalls or spaces
-- are clearly marked for a specific room."
-- Reading: "within one hour" means fewer than 60 minutes; a tow at exactly 60 minutes is allowed.
def towViolates (c : Case) : Bool :=
  let exempt := c.nearHydrant || c.inFireLane || c.blockingEntranceOrExit || c.inDisabledSpace
  let notCovered := c.residentialParking || c.hotelStallMarkedForRoom
  c.openFreeParkingToPublic && c.towedByOwnerOrAgent && decide (c.minutesParkedBeforeTow < 60)
    && !exempt && !notCovered

/-- Civil liability in cents owed by the violator to the vehicle owner or agent (P05): two times
towing and storage charges if there was a violation, else 0. Does NOT cover other damages. -/
-- (e) "A person who violates subdivision (a) is civilly liable to the owner of the vehicle or his
-- or her agent for two times the amount of the towing and storage charges."
def liabilityCents (c : Case) : Nat :=
  if towViolates c then 2 * (c.towingChargesCents + c.storageChargesCents) else 0

#guard towViolates {} = true
#guard towViolates { minutesParkedBeforeTow := 59 } = true
#guard towViolates { minutesParkedBeforeTow := 60 } = false
#guard towViolates { minutesParkedBeforeTow := 61 } = false
#guard towViolates { openFreeParkingToPublic := false } = false
#guard towViolates { towedByOwnerOrAgent := false } = false
#guard towViolates { nearHydrant := true } = false
#guard towViolates { inFireLane := true } = false
#guard towViolates { blockingEntranceOrExit := true } = false
#guard towViolates { inDisabledSpace := true } = false
#guard towViolates { residentialParking := true } = false
#guard towViolates { hotelStallMarkedForRoom := true } = false
#guard liabilityCents { towingChargesCents := 15000, storageChargesCents := 5000 } = 40000
#guard liabilityCents { towingChargesCents := 15000, storageChargesCents := 5000, minutesParkedBeforeTow := 60 } = 0
#guard liabilityCents { towingChargesCents := 15000, storageChargesCents := 5000, minutesParkedBeforeTow := 59 } = 40000
#guard liabilityCents { towingChargesCents := 15000, inDisabledSpace := true } = 0
#guard liabilityCents {} = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- towed after 30 minutes (P01): within one hour
#guard (towViolates {minutesParkedBeforeTow := 30} == true)

-- towed immediately (P01): within one hour
#guard (towViolates {minutesParkedBeforeTow := 0} == true)

-- towed after 59 minutes (P01): within one hour
#guard (towViolates {minutesParkedBeforeTow := 59} == true)

-- towed after 61 minutes (P01): more than one hour
#guard (towViolates {minutesParkedBeforeTow := 61} == false)

-- fire hydrant (P02): may be removed immediately
#guard (towViolates {minutesParkedBeforeTow := 10, nearHydrant := true} == false)

-- fire lane (P02): may be removed immediately
#guard (towViolates {minutesParkedBeforeTow := 10, inFireLane := true} == false)

-- blocking entrance (P02): may be removed immediately
#guard (towViolates {minutesParkedBeforeTow := 10, blockingEntranceOrExit := true} == false)

-- disabled space (P02): may be removed immediately
#guard (towViolates {minutesParkedBeforeTow := 10, inDisabledSpace := true} == false)

-- residential parking (P03): (a) does not apply
#guard (towViolates {minutesParkedBeforeTow := 10, residentialParking := true} == false)

-- hotel stall marked for room (P03): (a) does not apply
#guard (towViolates {minutesParkedBeforeTow := 10, hotelStallMarkedForRoom := true} == false)

-- paid or not public parking (P01): (a) covers only free parking held open to the public
#guard (towViolates {minutesParkedBeforeTow := 10, openFreeParkingToPublic := false} == false)

-- towed by stranger (P01): (a) binds owner, possessor, employee or agent
#guard (towViolates {minutesParkedBeforeTow := 10, towedByOwnerOrAgent := false} == false)

-- liability double charges (P05): 2 x (10000+5000) = 30000
#guard (liabilityCents {minutesParkedBeforeTow := 30, towingChargesCents := 10000, storageChargesCents := 5000} == 30000)

-- liability towing only (P05): 2 x 12345 = 24690
#guard (liabilityCents {minutesParkedBeforeTow := 59, towingChargesCents := 12345} == 24690)

-- no liability after an hour (P01 P05): no violation
#guard (liabilityCents {minutesParkedBeforeTow := 61, towingChargesCents := 10000, storageChargesCents := 5000} == 0)

-- no liability hydrant (P02 P05): no violation
#guard (liabilityCents {minutesParkedBeforeTow := 5, nearHydrant := true, towingChargesCents := 10000, storageChargesCents := 5000} == 0)

-- no liability residential (P03 P05): no violation
#guard (liabilityCents {minutesParkedBeforeTow := 5, residentialParking := true, towingChargesCents := 10000, storageChargesCents := 5000} == 0)

-- liability storage only (P05): 2 x 7777 = 15554
#guard (liabilityCents {minutesParkedBeforeTow := 0, storageChargesCents := 7777} == 15554)

end CaliforniaLaw.VEH.S22953
