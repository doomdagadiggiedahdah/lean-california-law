/-!
# Vehicle Code § 22451

Status: **passed**

## The law

Stats. 2017, Ch. 110, Sec. 1 (AB 695, 2017-18 session). In force from 2018-01-01.

**P01** (a) The driver of any vehicle or pedestrian approaching a railroad or rail transit grade crossing shall stop not less than 15 feet from the nearest rail and shall not proceed until he or she can do so safely, whenever the following conditions exist:

**P02** (1) A clearly visible electric or mechanical signal device or a flagman gives warning of the approach or passage of a train, car, or on-track equipment.

**P03** (2) An approaching train, car, or on-track equipment is plainly visible or is emitting an audible signal and, by reason of its speed or nearness, is an immediate hazard.

**P04** (b) No driver or pedestrian
shall proceed through, around, or under any railroad or rail transit crossing gate while the gate is closed.

**P05** (c) Whenever a railroad or rail transit crossing is equipped with an automated enforcement system, a notice of a violation of this section is subject to the procedures provided in Section 40518.

**P06** (d) For purposes of this section, “on-track equipment” means any locomotive or any other car, rolling stock, equipment, or other device that, alone or coupled to others, is operated on stationary rails.
-/

/-!
## Choices made where the text is open

- P03: I read "plainly visible or is emitting an audible signal and, by reason of its speed or nearness, is an immediate hazard" as (visible OR audible) AND immediate hazard. Confirm the hazard element applies to both alternatives.
- P01: "shall not proceed until he or she can do so safely" is not modelled as a separate output. mustStop stays true while canProceedSafely is true or false, and canProceedSafely is not used. Confirm.
- P04: I did not require approachingCrossing for the gate rule, only hasGate, gateClosed and proceeding through, around or under. Confirm.
- P02: "clearly visible" is read as applying only to the signal device, not to the flagman, as the header has it.
- P03: header RailThing.none is read as "nothing approaching", so P03 cannot apply even if the visibility and hazard flags are set.
- P03: "is plainly visible or is emitting an audible signal and, by reason of its speed or nearness, is an immediate hazard" can be read as (visible OR audible) AND hazard, or as visible OR (audible AND hazard). So a plainly visible train that is not an immediate hazard (with no other condition) is left out.
- P04: a case where `hasGate` is false but `gateClosed` and `proceedsThroughAroundOrUnderGate` are true contradicts itself, and the section doesn't say how to handle it. Left out.
- P04: whether (b) still applies when `approachingCrossing` is false is not settled by the words. Left out.
-/

/-!
## Points a checker marked as unclear or missing

- P01 'whenever the following conditions exist' could be read as requiring both P02 and P03. The code treats them as alternatives (either one is enough). That is the natural reading, because each condition describes a complete warning situation on its own.
- P03 'is plainly visible or is emitting an audible signal and, by reason of its speed or nearness, is an immediate hazard'. The code reads this as (visible OR audible) AND hazard. A reading where the hazard part applies only to the audible branch is grammatically possible but less natural. The code's choice is fair.
- P02 'clearly visible' may or may not also apply to the flagman. The code lets any warning from a flagman count. That is a fair reading.
-/

namespace CaliforniaLaw.VEH.S22451

/-- Who is approaching the crossing (P01, P04). -/
inductive Traveler where
  /-- Driver of any vehicle. -/
  | driver
  /-- Pedestrian. -/
  | pedestrian
  deriving DecidableEq, Repr

/-- What kind of approaching rail equipment is involved (P02, P03, P06). -/
inductive RailThing where
  /-- A train. -/
  | train
  /-- A rail car. -/
  | car
  /-- On-track equipment: any locomotive or other car, rolling stock, equipment or device that, alone or coupled to others, is operated on stationary rails (P06). -/
  | onTrackEquipment
  /-- Nothing approaching, or something that is none of the above. -/
  | none
  deriving DecidableEq, Repr

/-- The situation of one person approaching one railroad or rail transit grade crossing.
    The section treats railroad crossings and rail transit crossings identically (P01, P04). -/
structure Case where
  /-- Whether the person is a driver or a pedestrian (P01, P04). -/
  traveler : Traveler := Traveler.driver
  /-- True if the person is approaching a railroad or rail transit grade crossing (P01). -/
  approachingCrossing : Bool := true
  /-- True if a clearly visible electric or mechanical signal device is giving warning of the approach or passage of a train, car, or on-track equipment (P02). -/
  signalDeviceWarning : Bool := false
  /-- True if a flagman is giving warning of the approach or passage of a train, car, or on-track equipment (P02). -/
  flagmanWarning : Bool := false
  /-- What kind of rail equipment is approaching (P03). -/
  approaching : RailThing := RailThing.none
  /-- True if the approaching train, car, or on-track equipment is plainly visible (P03). -/
  plainlyVisible : Bool := false
  /-- True if the approaching train, car, or on-track equipment is emitting an audible signal (P03). -/
  audibleSignal : Bool := false
  /-- True if, by reason of its speed or nearness, the approaching train, car, or on-track equipment is an immediate hazard (P03). A factual judgment, one yes/no. -/
  immediateHazard : Bool := false
  /-- True if the person can proceed across the crossing safely right now (P01, "shall not proceed until he or she can do so safely"). -/
  canProceedSafely : Bool := false
  /-- True if the crossing has a crossing gate (P04). -/
  hasGate : Bool := false
  /-- True if the gate is closed at the time of the movement (P04). -/
  gateClosed : Bool := false
  /-- True if the person proceeds through, around, or under the crossing gate (P04). -/
  proceedsThroughAroundOrUnderGate : Bool := false
  /-- True if the crossing is equipped with an automated enforcement system (P05). Affects only the procedure for a violation notice, not the questions below. -/
  automatedEnforcement : Bool := false
  deriving DecidableEq, Repr

/-- Whether the person is required by subdivision (a) to stop before the crossing (P01-P03): true if either condition in P02 or P03 exists.
    Does NOT cover the gate ban in (b), penalties, or the notice procedure in (c) (Section 40518). -/
-- P01: "The driver of any vehicle or pedestrian approaching a railroad or rail transit grade
-- crossing shall stop ... whenever the following conditions exist:"
-- P02: "(1) A clearly visible electric or mechanical signal device or a flagman gives warning
-- of the approach or passage of a train, car, or on-track equipment."
-- P03: "(2) An approaching train, car, or on-track equipment is plainly visible or is emitting
-- an audible signal and, by reason of its speed or nearness, is an immediate hazard."
-- Reading of P03: (plainly visible OR audible) AND immediate hazard; the hazard element
-- attaches to both alternatives. Reading of P01 list: conditions (1) and (2) are alternatives
-- (either one suffices). P06 on-track equipment is the RailThing.onTrackEquipment value.
def mustStop (c : Case) : Bool :=
  c.approachingCrossing &&
    (c.signalDeviceWarning || c.flagmanWarning ||
      (c.approaching != RailThing.none &&
        (c.plainlyVisible || c.audibleSignal) && c.immediateHazard))

/-- The minimum distance in feet from the nearest rail at which the person must stop under (a) (P01): 15 if mustStop applies, otherwise 0 (no stop requirement from (a)).
    Does NOT cover the gate ban in (b) or penalties. -/
-- P01: "shall stop not less than 15 feet from the nearest rail"
def minStopDistanceFeet (c : Case) : Nat :=
  if mustStop c then 15 else 0

/-- Whether the person violates subdivision (b) (P04): proceeds through, around, or under a crossing gate while it is closed. Applies to drivers and pedestrians.
    Does NOT cover subdivision (a), penalties, or the notice procedure in (c). -/
-- P04: "No driver or pedestrian shall proceed through, around, or under any railroad or rail
-- transit crossing gate while the gate is closed."
-- Plainest reading: does not require approachingCrossing; applies to both traveler kinds.
def violatesGateRule (c : Case) : Bool :=
  c.hasGate && c.gateClosed && c.proceedsThroughAroundOrUnderGate

-- Tests
#guard mustStop { signalDeviceWarning := true } == true
#guard mustStop { flagmanWarning := true } == true
#guard mustStop {} == false
#guard mustStop { approaching := RailThing.train, plainlyVisible := true, immediateHazard := true } == true
#guard mustStop { approaching := RailThing.car, audibleSignal := true, immediateHazard := true } == true
#guard mustStop { approaching := RailThing.onTrackEquipment, audibleSignal := true, immediateHazard := false } == false
#guard mustStop { approaching := RailThing.train, immediateHazard := true } == false
#guard mustStop { approaching := RailThing.none, plainlyVisible := true, immediateHazard := true } == false
#guard mustStop { traveler := Traveler.pedestrian, signalDeviceWarning := true } == true
#guard mustStop { approachingCrossing := false, signalDeviceWarning := true } == false
#guard minStopDistanceFeet { signalDeviceWarning := true } == 15
#guard minStopDistanceFeet {} == 0
#guard violatesGateRule { hasGate := true, gateClosed := true, proceedsThroughAroundOrUnderGate := true } == true
#guard violatesGateRule { hasGate := true, gateClosed := false, proceedsThroughAroundOrUnderGate := true } == false
#guard violatesGateRule { traveler := Traveler.pedestrian, hasGate := true, gateClosed := true, proceedsThroughAroundOrUnderGate := true } == true
#guard violatesGateRule { hasGate := true, gateClosed := true, proceedsThroughAroundOrUnderGate := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no condition, driver (P01 P02 P03): neither (1) nor (2) exists, so (a) does not require a stop
#guard (mustStop ({} : Case) == false)

-- no condition, distance 0 (P01): no stop requirement from (a)
#guard (minStopDistanceFeet ({} : Case) == 0)

-- signal device warning, driver (P01 P02): condition (1): a clearly visible signal device gives warning
#guard (mustStop ({signalDeviceWarning := true} : Case) == true)

-- signal device warning, distance 15 (P01 P02): stop not less than 15 feet from the nearest rail
#guard (minStopDistanceFeet ({signalDeviceWarning := true} : Case) == 15)

-- flagman warning, pedestrian (P01 P02): condition (1) by a flagman; (a) applies to pedestrians
#guard (mustStop ({traveler := Traveler.pedestrian, flagmanWarning := true} : Case) == true)

-- flagman warning, pedestrian, distance 15 (P01 P02): pedestrian must stop not less than 15 feet from nearest rail
#guard (minStopDistanceFeet ({traveler := Traveler.pedestrian, flagmanWarning := true} : Case) == 15)

-- visible train, immediate hazard (P01 P03): condition (2): plainly visible and an immediate hazard
#guard (mustStop ({approaching := RailThing.train, plainlyVisible := true, immediateHazard := true} : Case) == true)

-- audible rail car, immediate hazard, distance 15 (P01 P03): condition (2): emitting audible signal and immediate hazard
#guard (minStopDistanceFeet ({approaching := RailThing.car, audibleSignal := true, immediateHazard := true} : Case) == 15)

-- audible on-track equipment, immediate hazard (P01 P03 P06): on-track equipment is covered by (2)
#guard (mustStop ({approaching := RailThing.onTrackEquipment, audibleSignal := true, immediateHazard := true} : Case) == true)

-- audible train, no hazard (P01 P03): (2) also requires the immediate hazard; no other condition
#guard (mustStop ({approaching := RailThing.train, audibleSignal := true} : Case) == false)

-- hazard but neither visible nor audible (P01 P03): (2) needs plainly visible or audible signal
#guard (mustStop ({approaching := RailThing.train, immediateHazard := true} : Case) == false)

-- nothing approaching, visible and hazard flags set (P01 P03): (2) requires an approaching train, car, or on-track equipment
#guard (mustStop ({approaching := RailThing.none, plainlyVisible := true, audibleSignal := true, immediateHazard := true} : Case) == false)

-- both conditions at once (P01 P02 P03): either condition triggers the 15-foot stop; both still 15
#guard (minStopDistanceFeet ({signalDeviceWarning := true, flagmanWarning := true, approaching := RailThing.train, plainlyVisible := true, immediateHazard := true} : Case) == 15)

-- signal warning, can proceed safely (P01 P02): duty to stop exists whenever the condition exists; safety only governs when to proceed
#guard (mustStop ({signalDeviceWarning := true, canProceedSafely := true} : Case) == true)

-- signal warning, not approaching crossing (P01 P02): (a) applies only to a person approaching a crossing
#guard (mustStop ({approachingCrossing := false, signalDeviceWarning := true} : Case) == false)

-- automated enforcement does not change stop (P01 P02 P05): (c) only affects notice procedure
#guard (mustStop ({signalDeviceWarning := true, automatedEnforcement := true} : Case) == true)

-- driver through closed gate (P04): proceeds through, around or under gate while closed
#guard (violatesGateRule ({hasGate := true, gateClosed := true, proceedsThroughAroundOrUnderGate := true} : Case) == true)

-- pedestrian through closed gate (P04): (b) applies to pedestrians too
#guard (violatesGateRule ({traveler := Traveler.pedestrian, hasGate := true, gateClosed := true, proceedsThroughAroundOrUnderGate := true} : Case) == true)

-- through open gate (P04): ban applies only while the gate is closed
#guard (violatesGateRule ({hasGate := true, gateClosed := false, proceedsThroughAroundOrUnderGate := true} : Case) == false)

-- closed gate, does not proceed (P04): no proceeding through, around, or under
#guard (violatesGateRule ({hasGate := true, gateClosed := true} : Case) == false)

-- closed gate, proceeds, can proceed safely (P04): (b) has no safety exception
#guard (violatesGateRule ({hasGate := true, gateClosed := true, proceedsThroughAroundOrUnderGate := true, canProceedSafely := true} : Case) == true)

-- closed gate, proceeds, no train approaching (P04): (b) does not depend on conditions (1) or (2)
#guard (violatesGateRule ({hasGate := true, gateClosed := true, proceedsThroughAroundOrUnderGate := true, approaching := RailThing.none} : Case) == true)

-- closed gate, proceeds, automated enforcement (P04 P05): (c) only affects notice procedure
#guard (violatesGateRule ({hasGate := true, gateClosed := true, proceedsThroughAroundOrUnderGate := true, automatedEnforcement := true} : Case) == true)

-- no crossing gate at all (P04): no gate, so (b) cannot be violated
#guard (violatesGateRule ({hasGate := false, signalDeviceWarning := true} : Case) == false)

end CaliforniaLaw.VEH.S22451
