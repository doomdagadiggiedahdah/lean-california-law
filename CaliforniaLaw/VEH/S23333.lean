/-!
# Vehicle Code § 23333

Status: **passed**

## The law

Stats. 1974, Ch. 545. In force from between 1974-01-01 and 1976-01-01 (exact day not in files).

**P01** No vehicle shall stop, stand, or be parked in or upon any vehicular crossing except:

**P02** (a) When necessary to avoid injury or damage to persons or property.

**P03** (b) When necessary for the repair, maintenance or operation of a publicly owned toll bridge.

**P04** (c) In compliance with the direction of a member of the California Highway Patrol or an employee of the Department of Transportation who is a peace officer or with the direction of a sign or signal.

**P05** (d) In such places as may be designated by the Director of Transportation.
-/

/-!
## Choices made where the text is open

- P04: "who is a peace officer" is read as limiting only the Department of Transportation employee, not the Highway Patrol member; the header has one flag for both. Please confirm.
- P01: "vehicular crossing" is not defined in this section; the model relies on the header fact atVehicularCrossing.
-/

namespace CaliforniaLaw.VEH.S23333

/-- Facts about a vehicle stopped, standing or parked at a vehicular crossing (P01-P05). -/
structure Case where
  /-- The vehicle stops, stands, or is parked in or upon a vehicular crossing (P01). -/
  atVehicularCrossing : Bool := true
  /-- Stopping is necessary to avoid injury or damage to persons or property (P02). -/
  necessaryToAvoidInjuryOrDamage : Bool := false
  /-- Stopping is necessary for repair, maintenance or operation of a publicly owned toll bridge (P03). -/
  necessaryForTollBridgeWork : Bool := false
  /-- Stopping is in compliance with the direction of a California Highway Patrol member or a Department of Transportation employee who is a peace officer (P04). -/
  followsOfficerDirection : Bool := false
  /-- Stopping is in compliance with the direction of a sign or signal (P04). -/
  followsSignOrSignal : Bool := false
  /-- The place is one designated by the Director of Transportation for stopping (P05). -/
  placeDesignatedByDirector : Bool := false
  deriving DecidableEq, Repr

/-- Whether the stopping, standing or parking is permitted (true) rather than prohibited. Does not cover penalties. -/
/- P01: "No vehicle shall stop, stand, or be parked in or upon any vehicular crossing except:"
   P02: "(a) When necessary to avoid injury or damage to persons or property."
   P03: "(b) When necessary for the repair, maintenance or operation of a publicly owned toll bridge."
   P04: "(c) In compliance with the direction of a member of the California Highway Patrol or an employee of the
   Department of Transportation who is a peace officer or with the direction of a sign or signal."
   P05: "(d) In such places as may be designated by the Director of Transportation."
   Each exception is an alternative. Away from a crossing this section prohibits nothing. -/
def stoppingPermitted (c : Case) : Bool :=
  !c.atVehicularCrossing || c.necessaryToAvoidInjuryOrDamage || c.necessaryForTollBridgeWork
    || c.followsOfficerDirection || c.followsSignOrSignal || c.placeDesignatedByDirector

#guard stoppingPermitted {} == false
#guard stoppingPermitted { atVehicularCrossing := false } == true
#guard stoppingPermitted { necessaryToAvoidInjuryOrDamage := true } == true
#guard stoppingPermitted { necessaryForTollBridgeWork := true } == true
#guard stoppingPermitted { followsOfficerDirection := true } == true
#guard stoppingPermitted { followsSignOrSignal := true } == true
#guard stoppingPermitted { placeDesignatedByDirector := true } == true
#guard stoppingPermitted { atVehicularCrossing := false, necessaryToAvoidInjuryOrDamage := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- stopped at crossing, no exception (P01): no vehicle shall stop on a vehicular crossing
#guard (stoppingPermitted {} == false)

-- explicit all exceptions false at crossing (P01): prohibited without exception
#guard (stoppingPermitted {atVehicularCrossing := true, necessaryToAvoidInjuryOrDamage := false, necessaryForTollBridgeWork := false, followsOfficerDirection := false, followsSignOrSignal := false, placeDesignatedByDirector := false} == false)

-- not at a vehicular crossing (P01): prohibition only applies on vehicular crossings
#guard (stoppingPermitted {atVehicularCrossing := false} == true)

-- avoid injury or damage (P01 P02): exception (a)
#guard (stoppingPermitted {necessaryToAvoidInjuryOrDamage := true} == true)

-- toll bridge work (P01 P03): exception (b)
#guard (stoppingPermitted {necessaryForTollBridgeWork := true} == true)

-- officer direction (P01 P04): exception (c) officer
#guard (stoppingPermitted {followsOfficerDirection := true} == true)

-- sign or signal (P01 P04): exception (c) sign or signal
#guard (stoppingPermitted {followsSignOrSignal := true} == true)

-- designated place (P01 P05): exception (d)
#guard (stoppingPermitted {placeDesignatedByDirector := true} == true)

-- two exceptions together (P02 P04): any exception suffices
#guard (stoppingPermitted {necessaryToAvoidInjuryOrDamage := true, followsSignOrSignal := true} == true)

-- all exceptions together (P02 P03 P04 P05): excepted
#guard (stoppingPermitted {necessaryToAvoidInjuryOrDamage := true, necessaryForTollBridgeWork := true, followsOfficerDirection := true, followsSignOrSignal := true, placeDesignatedByDirector := true} == true)

-- not at crossing with exception (P01 P05): no prohibition applies
#guard (stoppingPermitted {atVehicularCrossing := false, placeDesignatedByDirector := true} == true)

-- officer and toll bridge (P03 P04): excepted
#guard (stoppingPermitted {necessaryForTollBridgeWork := true, followsOfficerDirection := true} == true)

end CaliforniaLaw.VEH.S23333
