/-!
# Labor Code § 601

Status: **passed**

## The law

Stats. 1982, Ch. 896, Sec. 1. In force from between 1982-01-01 and 1984-01-01 (exact day not in files).

**P01** No railroad corporation or any officer, agent or representative of such corporation shall require or knowingly permit any trainman to be on duty for a longer period than 12 consecutive hours.
-/

/-!
## Choices made where the text is open

- Does "knowingly" modify only "permit" or also "require"? Read as only "permit"; requiring is a violation without knowledge.
- "Trainman" is not defined in this section; it is taken as given by the isTrainman fact.
- Does a break in duty reset "consecutive" hours? Not decided here; the caller supplies the consecutive minutes.
-/

namespace CaliforniaLaw.LAB.S601

/-- One situation of a trainman's duty period (LAB 601, P01). -/
structure Case where
  /-- The person doing the requiring or permitting is a railroad corporation or its officer, agent or representative (P01). -/
  actorIsRailroadOrRepresentative : Bool := false
  /-- The person on duty is a trainman (P01). -/
  isTrainman : Bool := false
  /-- Length of the trainman's consecutive time on duty, in minutes (P01). -/
  consecutiveDutyMinutes : Nat := 0
  /-- The actor required the trainman to be on duty for that period (P01). -/
  requiredDuty : Bool := false
  /-- The actor knowingly permitted the trainman to be on duty for that period (P01). -/
  knowinglyPermittedDuty : Bool := false
  deriving DecidableEq, Repr

/-- True if the actor violates the 12-consecutive-hour duty limit for a trainman (P01):
the actor is a railroad or its representative, the person is a trainman, duty exceeded 12 hours
(720 minutes), and the actor required it or knowingly permitted it.
Does NOT cover the rest-period rule or any penalty. -/
-- P01: "No railroad corporation or any officer, agent or representative of such corporation shall
-- require or knowingly permit any trainman to be on duty for a longer period than 12 consecutive hours."
-- "Knowingly" is read as attaching only to "permit"; requiring is a violation without it.
-- "Longer than 12 hours" means strictly more than 720 minutes.
def violatesDutyLimit (c : Case) : Bool :=
  c.actorIsRailroadOrRepresentative && c.isTrainman
    && decide (c.consecutiveDutyMinutes > 720)
    && (c.requiredDuty || c.knowinglyPermittedDuty)

#guard violatesDutyLimit { actorIsRailroadOrRepresentative := true, isTrainman := true, consecutiveDutyMinutes := 721, requiredDuty := true } == true
#guard violatesDutyLimit { actorIsRailroadOrRepresentative := true, isTrainman := true, consecutiveDutyMinutes := 720, requiredDuty := true } == false
#guard violatesDutyLimit { actorIsRailroadOrRepresentative := true, isTrainman := true, consecutiveDutyMinutes := 719, requiredDuty := true } == false
#guard violatesDutyLimit { actorIsRailroadOrRepresentative := true, isTrainman := true, consecutiveDutyMinutes := 800, knowinglyPermittedDuty := true } == true
#guard violatesDutyLimit { actorIsRailroadOrRepresentative := true, isTrainman := true, consecutiveDutyMinutes := 800 } == false
#guard violatesDutyLimit { actorIsRailroadOrRepresentative := false, isTrainman := true, consecutiveDutyMinutes := 800, requiredDuty := true } == false
#guard violatesDutyLimit { actorIsRailroadOrRepresentative := true, isTrainman := false, consecutiveDutyMinutes := 800, requiredDuty := true } == false
#guard violatesDutyLimit { actorIsRailroadOrRepresentative := true, isTrainman := true, consecutiveDutyMinutes := 0, requiredDuty := true, knowinglyPermittedDuty := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 12h 1m required (P01): longer than 12 consecutive hours, required
#guard (violatesDutyLimit {actorIsRailroadOrRepresentative := true, isTrainman := true, consecutiveDutyMinutes := 721, requiredDuty := true} == true)

-- exactly 12h required (P01): 12 hours is not longer than 12 hours
#guard (violatesDutyLimit {actorIsRailroadOrRepresentative := true, isTrainman := true, consecutiveDutyMinutes := 720, requiredDuty := true} == false)

-- 11h 59m required (P01): under limit
#guard (violatesDutyLimit {actorIsRailroadOrRepresentative := true, isTrainman := true, consecutiveDutyMinutes := 719, requiredDuty := true} == false)

-- 12h 1m knowingly permitted (P01): knowingly permit is enough
#guard (violatesDutyLimit {actorIsRailroadOrRepresentative := true, isTrainman := true, consecutiveDutyMinutes := 721, knowinglyPermittedDuty := true} == true)

-- exactly 12h knowingly permitted (P01): not longer than 12 hours
#guard (violatesDutyLimit {actorIsRailroadOrRepresentative := true, isTrainman := true, consecutiveDutyMinutes := 720, knowinglyPermittedDuty := true} == false)

-- 16h neither required nor knowingly permitted (P01): needs require or knowingly permit
#guard (violatesDutyLimit {actorIsRailroadOrRepresentative := true, isTrainman := true, consecutiveDutyMinutes := 960} == false)

-- 16h not a trainman (P01): only trainmen covered
#guard (violatesDutyLimit {actorIsRailroadOrRepresentative := true, isTrainman := false, consecutiveDutyMinutes := 960, requiredDuty := true} == false)

-- 16h actor not railroad (P01): only railroad corporation or its representatives
#guard (violatesDutyLimit {actorIsRailroadOrRepresentative := false, isTrainman := true, consecutiveDutyMinutes := 960, requiredDuty := true} == false)

-- 24h both required and permitted (P01): over 12 hours
#guard (violatesDutyLimit {actorIsRailroadOrRepresentative := true, isTrainman := true, consecutiveDutyMinutes := 1440, requiredDuty := true, knowinglyPermittedDuty := true} == true)

-- zero minutes (P01): no excess duty
#guard (violatesDutyLimit {actorIsRailroadOrRepresentative := true, isTrainman := true, consecutiveDutyMinutes := 0, requiredDuty := true} == false)

-- all defaults (P01): no facts
#guard (violatesDutyLimit ({} : Case) == false)

-- 13h permitted (P01): over 12 hours
#guard (violatesDutyLimit {actorIsRailroadOrRepresentative := true, isTrainman := true, consecutiveDutyMinutes := 780, knowinglyPermittedDuty := true} == true)

end CaliforniaLaw.LAB.S601
