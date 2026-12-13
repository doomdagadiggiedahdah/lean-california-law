/-!
# Vehicle Code § 21658

Status: **passed**

## The law

Stats. 1975, Ch. 450. In force from between 1975-01-01 and 1977-01-01 (exact day not in files).

**P01** Whenever any roadway has been divided into two or more clearly marked lanes for traffic in one direction, the following rules apply:

**P02** (a) A vehicle shall be driven as nearly as practical entirely within a single lane and shall not be moved from the lane until such movement can be made with reasonable safety.

**P03** (b) Official signs may be erected directing slow-moving traffic to use a designated lane or allocating specified lanes to traffic moving in the same direction, and drivers of vehicles shall obey the directions of the traffic device.
-/

/-!
## Choices made where the text is open

- "As nearly as practical" and "reasonable safety" are judgment questions left to a court; they are taken as given Boolean facts.
- The sign rule (P03) is treated as applying only where lanes are clearly marked, since P01 says the rules apply "whenever" the roadway is so divided.
- Moving from the lane is not treated as itself a breach of the first clause when the move is safe, even though the vehicle is then not entirely within one lane; only the facts given in the header decide it.
- A safe lane change where `drivenEntirelyWithinLane` is false and staying in the lane was practical: the text doesn't say whether the brief time spent outside the lane during a safe, permitted change counts as failing to stay "as nearly as practical entirely within a single lane".
-/

/-!
## Points a checker marked as unclear or missing

- drivenEntirelyWithinLane and movedFromLane are independent inputs. If a safe lane change is entered as drivenEntirelyWithinLane := false, movedFromLane := true, movementReasonablySafe := true, the code reports a violation even though P02 permits a reasonably safe move. The tests (line 39) show the intended encoding is drivenEntirelyWithinLane := true for a safe lane change. Read that way, the code matches the text.
- P01's conditions (two or more lanes, one direction, clearly marked) are merged into the single flag clearlyMarkedLanes. That is acceptable as long as the flag is read as all three together.
-/

namespace CaliforniaLaw.VEH.S21658

/-- A driving situation on a multi-lane roadway (P01-P03). -/
structure Case where
  /-- Roadway is divided into two or more clearly marked lanes for traffic in one direction (P01). -/
  clearlyMarkedLanes : Bool := false
  /-- The vehicle was driven entirely within a single lane (P02). -/
  drivenEntirelyWithinLane : Bool := false
  /-- It was practical to drive entirely within a single lane (P02). -/
  entirelyWithinLanePractical : Bool := true
  /-- The vehicle was moved from its lane (P02). -/
  movedFromLane : Bool := false
  /-- The movement from the lane could be made with reasonable safety (P02). A judgment question, one yes/no. -/
  movementReasonablySafe : Bool := true
  /-- An official sign directs slow-moving traffic to a designated lane or allocates specified lanes (P03). -/
  officialLaneSignPresent : Bool := false
  /-- The driver's vehicle is in a lane that the official sign directs it to use (or not use) in compliance (P03). -/
  obeyedLaneSign : Bool := true
  deriving DecidableEq, Repr

/-- True if the driver violated Section 21658: on a marked multi-lane roadway, did not stay as nearly as practical
within a single lane, or moved from the lane when it could not be done with reasonable safety (P02), or
disobeyed an official lane sign (P03). Does not cover penalties. -/
-- P01: "Whenever any roadway has been divided into two or more clearly marked lanes for traffic in one
-- direction, the following rules apply" -- everything below is gated on clearlyMarkedLanes.
-- P02: "A vehicle shall be driven as nearly as practical entirely within a single lane and shall not be
-- moved from the lane until such movement can be made with reasonable safety."
-- P03: "drivers of vehicles shall obey the directions of the traffic device."
def violatesLaneRules (c : Case) : Bool :=
  c.clearlyMarkedLanes &&
    ((!c.drivenEntirelyWithinLane && c.entirelyWithinLanePractical)
      || (c.movedFromLane && !c.movementReasonablySafe)
      || (c.officialLaneSignPresent && !c.obeyedLaneSign))

#guard violatesLaneRules {} = false
#guard violatesLaneRules { clearlyMarkedLanes := true, drivenEntirelyWithinLane := true } = false
#guard violatesLaneRules { clearlyMarkedLanes := true, drivenEntirelyWithinLane := false } = true
#guard violatesLaneRules { clearlyMarkedLanes := true, drivenEntirelyWithinLane := false, entirelyWithinLanePractical := false } = false
#guard violatesLaneRules { clearlyMarkedLanes := false, drivenEntirelyWithinLane := false } = false
#guard violatesLaneRules { clearlyMarkedLanes := true, drivenEntirelyWithinLane := true, movedFromLane := true, movementReasonablySafe := false } = true
#guard violatesLaneRules { clearlyMarkedLanes := true, drivenEntirelyWithinLane := true, movedFromLane := true, movementReasonablySafe := true } = false
#guard violatesLaneRules { clearlyMarkedLanes := true, drivenEntirelyWithinLane := true, officialLaneSignPresent := true, obeyedLaneSign := false } = true
#guard violatesLaneRules { clearlyMarkedLanes := true, drivenEntirelyWithinLane := true, officialLaneSignPresent := true, obeyedLaneSign := true } = false
#guard violatesLaneRules { clearlyMarkedLanes := false, officialLaneSignPresent := true, obeyedLaneSign := false } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no marked lanes, default (P01): rules apply only to roadways with two or more clearly marked lanes in one direction
#guard (violatesLaneRules {} == false)

-- no marked lanes, unsafe move and sign disobeyed (P01 P02 P03): none of the rules apply without clearly marked lanes
#guard (violatesLaneRules {clearlyMarkedLanes := false, drivenEntirelyWithinLane := false, movedFromLane := true, movementReasonablySafe := false, officialLaneSignPresent := true, obeyedLaneSign := false} == false)

-- marked lanes, stayed in lane (P01 P02): drove within a single lane, no movement, no sign
#guard (violatesLaneRules {clearlyMarkedLanes := true, drivenEntirelyWithinLane := true} == false)

-- marked lanes, straddling when practical (P01 P02): must drive entirely within a lane as nearly as practical
#guard (violatesLaneRules {clearlyMarkedLanes := true, drivenEntirelyWithinLane := false, entirelyWithinLanePractical := true} == true)

-- marked lanes, outside lane when not practical (P01 P02): duty is only as nearly as practical
#guard (violatesLaneRules {clearlyMarkedLanes := true, drivenEntirelyWithinLane := false, entirelyWithinLanePractical := false} == false)

-- marked lanes, safe lane change (P01 P02): movement allowed when it can be made with reasonable safety
#guard (violatesLaneRules {clearlyMarkedLanes := true, drivenEntirelyWithinLane := true, movedFromLane := true, movementReasonablySafe := true} == false)

-- marked lanes, unsafe lane change (P01 P02): shall not be moved until it can be done with reasonable safety
#guard (violatesLaneRules {clearlyMarkedLanes := true, drivenEntirelyWithinLane := true, movedFromLane := true, movementReasonablySafe := false} == true)

-- unsafe lane change, staying not practical (P01 P02): unsafe movement from lane is prohibited regardless
#guard (violatesLaneRules {clearlyMarkedLanes := true, drivenEntirelyWithinLane := false, entirelyWithinLanePractical := false, movedFromLane := true, movementReasonablySafe := false} == true)

-- safe lane change, staying not practical (P01 P02): not practical to stay, movement reasonably safe
#guard (violatesLaneRules {clearlyMarkedLanes := true, drivenEntirelyWithinLane := false, entirelyWithinLanePractical := false, movedFromLane := true, movementReasonablySafe := true} == false)

-- unsafe movement flag without moving (P01 P02): no movement from lane occurred
#guard (violatesLaneRules {clearlyMarkedLanes := true, drivenEntirelyWithinLane := true, movedFromLane := false, movementReasonablySafe := false} == false)

-- sign present, disobeyed (P01 P03): drivers shall obey the directions of the traffic device
#guard (violatesLaneRules {clearlyMarkedLanes := true, drivenEntirelyWithinLane := true, officialLaneSignPresent := true, obeyedLaneSign := false} == true)

-- sign present, obeyed (P01 P03): complied with sign and lane rules
#guard (violatesLaneRules {clearlyMarkedLanes := true, drivenEntirelyWithinLane := true, officialLaneSignPresent := true, obeyedLaneSign := true} == false)

-- no sign, obeyed flag false (P01 P03): no official sign to disobey
#guard (violatesLaneRules {clearlyMarkedLanes := true, drivenEntirelyWithinLane := true, officialLaneSignPresent := false, obeyedLaneSign := false} == false)

-- safe lane change but sign disobeyed (P01 P02 P03): sign violation alone suffices
#guard (violatesLaneRules {clearlyMarkedLanes := true, drivenEntirelyWithinLane := true, movedFromLane := true, movementReasonablySafe := true, officialLaneSignPresent := true, obeyedLaneSign := false} == true)

-- unsafe move and sign disobeyed (P01 P02 P03): both P02 and P03 violated
#guard (violatesLaneRules {clearlyMarkedLanes := true, drivenEntirelyWithinLane := false, movedFromLane := true, movementReasonablySafe := false, officialLaneSignPresent := true, obeyedLaneSign := false} == true)

end CaliforniaLaw.VEH.S21658
