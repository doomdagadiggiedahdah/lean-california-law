/-!
# Vehicle Code § 21962

Status: **passed**

## The law

Stats. 1965, Ch. 1673. In force from between 1965-01-01 and 1967-01-01 (exact day not in files).

**P01** Any peace officer having reasonable cause to believe that any pedestrian is stopped or standing on any bridge or overpass for the purpose of violating Section 23110, may lawfully order such person from the bridge or overpass.
-/

/-!
## Choices made where the text is open

- Section 23110 is not in the text I was given, so the "purpose of violating" test is taken from the header's single yes/no flag.
- "May lawfully order" is a permission, not a duty. The function returns 1 when the officer has that power, and says nothing about whether they must use it.
-/

/-!
## Points a checker marked as unclear or missing

- The person being a pedestrian who is stopped or standing is folded into onBridgeOrOverpass; a fair encoding.
-/

namespace CaliforniaLaw.VEH.S21962

/-- One pedestrian on a bridge or overpass (VEH 21962). -/
structure Case where
  /-- The person acting is a peace officer (P01). -/
  isPeaceOfficer : Bool := false
  /-- The pedestrian is stopped or standing on a bridge or overpass (P01). -/
  onBridgeOrOverpass : Bool := false
  /-- The officer has reasonable cause to believe the pedestrian is there for the purpose of violating
  Section 23110 (P01). A single yes/no judgment. -/
  reasonableCauseOfPurpose : Bool := false
  deriving DecidableEq, Repr

/- "Any peace officer having reasonable cause to believe that any pedestrian is stopped or standing on
any bridge or overpass for the purpose of violating Section 23110, may lawfully order such person from
the bridge or overpass." All three facts are needed. -/
/-- 1 if the officer may lawfully order the pedestrian from the bridge or overpass, else 0. -/
def officerMayOrderOff (c : Case) : Nat :=
  if c.isPeaceOfficer && c.onBridgeOrOverpass && c.reasonableCauseOfPurpose then 1 else 0

-- Tests
#guard officerMayOrderOff { isPeaceOfficer := true, onBridgeOrOverpass := true, reasonableCauseOfPurpose := true } == 1
#guard officerMayOrderOff { isPeaceOfficer := false, onBridgeOrOverpass := true, reasonableCauseOfPurpose := true } == 0
#guard officerMayOrderOff { isPeaceOfficer := true, onBridgeOrOverpass := false, reasonableCauseOfPurpose := true } == 0
#guard officerMayOrderOff { isPeaceOfficer := true, onBridgeOrOverpass := true, reasonableCauseOfPurpose := false } == 0
#guard officerMayOrderOff { isPeaceOfficer := true } == 0
#guard officerMayOrderOff { onBridgeOrOverpass := true } == 0
#guard officerMayOrderOff { reasonableCauseOfPurpose := true } == 0
#guard officerMayOrderOff {} == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions (P01): all conditions met
#guard (officerMayOrderOff {isPeaceOfficer := true, onBridgeOrOverpass := true, reasonableCauseOfPurpose := true} == 1)

-- not a peace officer (P01): only peace officers
#guard (officerMayOrderOff {isPeaceOfficer := false, onBridgeOrOverpass := true, reasonableCauseOfPurpose := true} == 0)

-- not on bridge (P01): must be on bridge or overpass
#guard (officerMayOrderOff {isPeaceOfficer := true, onBridgeOrOverpass := false, reasonableCauseOfPurpose := true} == 0)

-- no reasonable cause (P01): needs reasonable cause
#guard (officerMayOrderOff {isPeaceOfficer := true, onBridgeOrOverpass := true, reasonableCauseOfPurpose := false} == 0)

-- only officer (P01): missing two conditions
#guard (officerMayOrderOff {isPeaceOfficer := true} == 0)

-- only bridge (P01): missing two conditions
#guard (officerMayOrderOff {onBridgeOrOverpass := true} == 0)

-- only cause (P01): missing two conditions
#guard (officerMayOrderOff {reasonableCauseOfPurpose := true} == 0)

-- none (P01): no conditions
#guard (officerMayOrderOff {} == 0)

-- officer and bridge vs all (P01): cause is decisive
#guard (officerMayOrderOff {isPeaceOfficer := true, onBridgeOrOverpass := true} == 0 && officerMayOrderOff {isPeaceOfficer := true, onBridgeOrOverpass := true, reasonableCauseOfPurpose := true} == 1)

-- bridge and cause, no officer (P01): only peace officers
#guard (officerMayOrderOff {onBridgeOrOverpass := true, reasonableCauseOfPurpose := true} == 0)

-- officer and cause, not on bridge (P01): must be on bridge
#guard (officerMayOrderOff {isPeaceOfficer := true, reasonableCauseOfPurpose := true} == 0)

-- result is not 2 (P01): may order off
#guard (officerMayOrderOff {isPeaceOfficer := true, onBridgeOrOverpass := true, reasonableCauseOfPurpose := true} != 0)

end CaliforniaLaw.VEH.S21962
