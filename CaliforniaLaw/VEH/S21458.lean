/-!
# Vehicle Code § 21458

Status: **passed**

## The law

Stats. 1992, Ch. 1243, Sec. 88 (AB 3090, 1991-92 session). In force from 1992-09-30.

**P01** (a) Whenever local authorities enact local parking regulations and indicate them by the use of paint upon curbs, the following colors only shall be used, and the colors indicate as follows:

**P02** (1) Red indicates no stopping, standing, or parking, whether the vehicle is attended or unattended, except that a bus may stop in a red zone marked or signposted as a bus loading zone.

**P03** (2) Yellow indicates stopping only for the purpose of loading or unloading passengers or freight for the time as may be specified by local ordinance.

**P04** (3) White indicates stopping for either of the following purposes:

**P05** (A) Loading or unloading of passengers for the time as may be specified by local ordinance.

**P06** (B) Depositing mail in an adjacent mailbox.

**P07** (4) Green indicates time limit parking specified by local ordinance.

**P08** (5) Blue indicates parking limited exclusively to the vehicles of disabled persons and disabled veterans.

**P09** (b) Regulations adopted pursuant to subdivision (a) shall be effective on days and during hours or times as prescribed by local ordinances.
-/

/-!
## Choices made where the text is open

- Red bus exception: "a bus may stop" is read as allowing stopping and standing (any activity except parking) by a bus in a marked bus loading zone; whether a bus may also park or stand there is unclear.
- Green "indicates time limit parking": read as limiting only parking to the ordinance limit; other activities at a green curb are treated as allowed. The text does not say whether stopping for other purposes is limited.
- Blue "parking limited exclusively to" disabled vehicles: read as restricting parking only; loading or other stopping at blue is treated as allowed. The text does not say.
- Yellow/white with no ordinance limit: read as no time limit. "For the time as may be specified" could instead mean a limit must exist.
- Depositing mail at white has no time limit, since "for the time as may be specified" is read as attaching only to (A).
- A curb color other than the five listed, or a regulation not enacted by local authorities, is treated as not covered (allowed); "the following colors only shall be used" could mean other colors are unlawful.
- Whether stay time is measured as "at or under" the limit (inclusive) is assumed.
- Curb painted a color not listed (Color.other), or paint not marking a local regulation: the section says only the listed colors "shall be used" but does not say what activity is then allowed.
- Yellow, white or green zone with no ordinance time limit (ordinanceLimitMinutes = none): whether any stay is allowed.
- White zone, depositing mail beyond the ordinance time limit: the time limit in (A) is tied to passenger loading only, mail (B) has no stated limit.
- Bus parking (not merely stopping) in a red bus loading zone.
- Non-disabled vehicle briefly stopping (loading passengers) at a blue curb: blue limits "parking", silent on stopping.
- Activities other than parking at a green curb (e.g. loading or otherStop).
-/

/-!
## Points a checker marked as unclear or missing

- the code treats non-parking stops at green and blue curbs as allowed. The section only describes parking restrictions for those colors, so this is a fair reading.
- P01 says only the listed colors shall be used. The code returns 'allowed' for other colors, which treats an unlisted color as imposing no restriction under this section. That is a fair reading.
-/

namespace CaliforniaLaw.VEH.S21458

/-- Curb paint color (P01). -/
inductive Color where
  /-- Red (P02). -/
  | red
  /-- Yellow (P03). -/
  | yellow
  /-- White (P04). -/
  | white
  /-- Green (P07). -/
  | green
  /-- Blue (P08). -/
  | blue
  /-- Any other color. -/
  | other
  deriving DecidableEq, Repr

/-- What the driver does at the curb. -/
inductive Activity where
  /-- Loading or unloading passengers only (P03, P05). -/
  | loadPassengers
  /-- Loading or unloading freight (P03). -/
  | loadFreight
  /-- Depositing mail in an adjacent mailbox (P06). -/
  | depositMail
  /-- Parking (leaving the vehicle for other reasons) (P02, P07, P08). -/
  | parking
  /-- Stopping or standing for any other purpose (P02). -/
  | otherStop
  deriving DecidableEq, Repr

/-- Facts of a vehicle at a painted curb (VEH 21458). -/
structure Case where
  /-- The painted curb marks a local parking regulation enacted by local authorities (P01). -/
  localRegulation : Bool := true
  /-- Curb color (P01). -/
  color : Color := Color.other
  /-- The activity (P02-P08). -/
  activity : Activity := Activity.parking
  /-- Minutes the vehicle has stayed (P03, P05, P07). -/
  minutesStayed : Nat := 0
  /-- Time limit in minutes set by local ordinance for this zone, if any (P03, P05, P07). -/
  ordinanceLimitMinutes : Option Nat := none
  /-- The vehicle is a bus (P02). -/
  isBus : Bool := false
  /-- The red zone is marked or signposted as a bus loading zone (P02). -/
  busLoadingZone : Bool := false
  /-- The vehicle is a vehicle of a disabled person or disabled veteran (P08). -/
  disabledPersonVehicle : Bool := false
  /-- It is a day and hour or time when the local ordinance makes the regulation effective (P09). -/
  withinEffectiveTimes : Bool := true
  deriving DecidableEq, Repr

-- Helper: stay is within the ordinance time limit (no limit set = no limit; exactly at limit is allowed).
def withinLimit (c : Case) : Bool :=
  match c.ordinanceLimitMinutes with
  | none => true
  | some n => decide (c.minutesStayed ≤ n)

/-- Whether the activity is allowed at this curb under this section (true = allowed). Does not cover other local rules or penalties. -/
-- "(a) Whenever local authorities enact local parking regulations and indicate them by the use of
-- paint upon curbs ... (1) Red indicates no stopping, standing, or parking, whether the vehicle is
-- attended or unattended, except that a bus may stop in a red zone marked or signposted as a bus
-- loading zone. (2) Yellow indicates stopping only for the purpose of loading or unloading
-- passengers or freight for the time as may be specified by local ordinance. (3) White indicates
-- stopping for either of the following purposes: (A) Loading or unloading of passengers for the
-- time as may be specified by local ordinance. (B) Depositing mail in an adjacent mailbox.
-- (4) Green indicates time limit parking specified by local ordinance. (5) Blue indicates parking
-- limited exclusively to the vehicles of disabled persons and disabled veterans.
-- (b) Regulations ... shall be effective on days and during hours or times as prescribed by local ordinances."
-- Readings: outside a local regulation or its effective times, or for a non-listed color, the section
-- does not forbid anything (true). Bus exception covers stopping, not parking. Mail has no time limit
-- (the time phrase attaches to (A) only). Green and blue restrict parking only.
def activityAllowed (c : Case) : Bool :=
  if !c.localRegulation || !c.withinEffectiveTimes then true
  else
    match c.color with
    | .red => c.isBus && c.busLoadingZone && decide (c.activity ≠ Activity.parking)
    | .yellow =>
        (c.activity == Activity.loadPassengers || c.activity == Activity.loadFreight)
        && withinLimit c
    | .white =>
        (c.activity == Activity.loadPassengers && withinLimit c)
        || c.activity == Activity.depositMail
    | .green => if c.activity == Activity.parking then withinLimit c else true
    | .blue => if c.activity == Activity.parking then c.disabledPersonVehicle else true
    | .other => true

#guard !(activityAllowed { color := .red })
#guard !(activityAllowed { color := .red, activity := .otherStop })
#guard activityAllowed { color := .red, activity := .loadPassengers, isBus := true, busLoadingZone := true }
#guard !(activityAllowed { color := .red, activity := .loadPassengers, isBus := true })
#guard !(activityAllowed { color := .red, activity := .parking, isBus := true, busLoadingZone := true })
#guard activityAllowed { color := .yellow, activity := .loadFreight, minutesStayed := 30, ordinanceLimitMinutes := some 30 }
#guard !(activityAllowed { color := .yellow, activity := .loadFreight, minutesStayed := 31, ordinanceLimitMinutes := some 30 })
#guard activityAllowed { color := .yellow, activity := .loadPassengers, minutesStayed := 29, ordinanceLimitMinutes := some 30 }
#guard !(activityAllowed { color := .yellow, activity := .parking })
#guard activityAllowed { color := .white, activity := .depositMail, minutesStayed := 999, ordinanceLimitMinutes := some 5 }
#guard !(activityAllowed { color := .white, activity := .loadPassengers, minutesStayed := 6, ordinanceLimitMinutes := some 5 })
#guard !(activityAllowed { color := .white, activity := .loadFreight })
#guard activityAllowed { color := .green, activity := .parking, minutesStayed := 60, ordinanceLimitMinutes := some 60 }
#guard !(activityAllowed { color := .green, activity := .parking, minutesStayed := 61, ordinanceLimitMinutes := some 60 })
#guard !(activityAllowed { color := .blue, activity := .parking })
#guard activityAllowed { color := .blue, activity := .parking, disabledPersonVehicle := true }
#guard activityAllowed { color := .red, withinEffectiveTimes := false }
#guard activityAllowed { color := .red, localRegulation := false }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- red parking (P02): red: no parking
#guard (activityAllowed {color := Color.red, activity := Activity.parking} == false)

-- red other stop (P02): red: no stopping
#guard (activityAllowed {color := Color.red, activity := Activity.otherStop} == false)

-- red loading passengers car (P02): red: no stopping, attended or not
#guard (activityAllowed {color := Color.red, activity := Activity.loadPassengers} == false)

-- bus in red bus loading zone (P02): bus may stop in red bus loading zone
#guard (activityAllowed {color := Color.red, activity := Activity.loadPassengers, isBus := true, busLoadingZone := true} == true)

-- bus in plain red zone (P02): exception needs bus loading zone
#guard (activityAllowed {color := Color.red, activity := Activity.loadPassengers, isBus := true, busLoadingZone := false} == false)

-- car in red bus loading zone (P02): exception only for buses
#guard (activityAllowed {color := Color.red, activity := Activity.loadPassengers, isBus := false, busLoadingZone := true} == false)

-- yellow freight under limit (P03): loading freight within time
#guard (activityAllowed {color := Color.yellow, activity := Activity.loadFreight, minutesStayed := 10, ordinanceLimitMinutes := some 20} == true)

-- yellow freight at limit (P03): for the time specified
#guard (activityAllowed {color := Color.yellow, activity := Activity.loadFreight, minutesStayed := 20, ordinanceLimitMinutes := some 20} == true)

-- yellow freight over limit (P03): beyond specified time
#guard (activityAllowed {color := Color.yellow, activity := Activity.loadFreight, minutesStayed := 21, ordinanceLimitMinutes := some 20} == false)

-- yellow passengers (P03): loading passengers allowed
#guard (activityAllowed {color := Color.yellow, activity := Activity.loadPassengers, minutesStayed := 5, ordinanceLimitMinutes := some 20} == true)

-- yellow parking (P03): stopping only for loading
#guard (activityAllowed {color := Color.yellow, activity := Activity.parking, minutesStayed := 5, ordinanceLimitMinutes := some 20} == false)

-- yellow mail (P03): mail not a yellow purpose
#guard (activityAllowed {color := Color.yellow, activity := Activity.depositMail, minutesStayed := 2, ordinanceLimitMinutes := some 20} == false)

-- white passengers under limit (P05): passenger loading within time
#guard (activityAllowed {color := Color.white, activity := Activity.loadPassengers, minutesStayed := 3, ordinanceLimitMinutes := some 5} == true)

-- white passengers over limit (P05): beyond specified time
#guard (activityAllowed {color := Color.white, activity := Activity.loadPassengers, minutesStayed := 6, ordinanceLimitMinutes := some 5} == false)

-- white freight (P04 P05): white: passengers only
#guard (activityAllowed {color := Color.white, activity := Activity.loadFreight, minutesStayed := 3, ordinanceLimitMinutes := some 5} == false)

-- white mail (P06): depositing mail allowed
#guard (activityAllowed {color := Color.white, activity := Activity.depositMail, minutesStayed := 2, ordinanceLimitMinutes := some 5} == true)

-- white parking (P04): white: stopping for listed purposes only
#guard (activityAllowed {color := Color.white, activity := Activity.parking, minutesStayed := 3, ordinanceLimitMinutes := some 5} == false)

-- green at limit (P07): time limit parking
#guard (activityAllowed {color := Color.green, activity := Activity.parking, minutesStayed := 60, ordinanceLimitMinutes := some 60} == true)

-- green over limit (P07): exceeds limit
#guard (activityAllowed {color := Color.green, activity := Activity.parking, minutesStayed := 61, ordinanceLimitMinutes := some 60} == false)

-- green under limit (P07): within limit
#guard (activityAllowed {color := Color.green, activity := Activity.parking, minutesStayed := 59, ordinanceLimitMinutes := some 60} == true)

-- blue disabled (P08): blue for disabled vehicles
#guard (activityAllowed {color := Color.blue, activity := Activity.parking, disabledPersonVehicle := true} == true)

-- blue not disabled (P08): exclusively disabled
#guard (activityAllowed {color := Color.blue, activity := Activity.parking, disabledPersonVehicle := false} == false)

-- red parking outside effective hours (P02 P09): regulation not effective then
#guard (activityAllowed {color := Color.red, activity := Activity.parking, withinEffectiveTimes := false} == true)

-- blue non-disabled outside hours (P08 P09): regulation not effective then
#guard (activityAllowed {color := Color.blue, activity := Activity.parking, disabledPersonVehicle := false, withinEffectiveTimes := false} == true)

end CaliforniaLaw.VEH.S21458
