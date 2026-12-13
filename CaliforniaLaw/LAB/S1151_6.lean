/-!
# Labor Code § 1151.6

Status: **passed**

## The law

Stats. 1975, 3 Ex. Sess., Ch. 1. In force from between 1975-01-01 and 1977-01-01 (exact day not in files).

**P01** Any person who shall willfully resist, prevent, impede, or interfere with any member of the board or any of its agents or agencies in the performance of duties pursuant to this part shall be guilty of a misdemeanor, and shall be punished by a fine of not more than five thousand ($5,000) dollars.
-/

/-!
## Choices made where the text is open

- What does "willfully" require (intent to obstruct, or only a deliberate act)? The header has one yes/no field; this is left to a court.
- "Fine of not more than $5,000": the text names no jail term. Whether the general misdemeanor penalty (other law) also applies is not decided here; maxFineCents covers the fine only.
- Is "agents or agencies" of the board limited to those the board has authorised? Left to the single header field.
-/

namespace CaliforniaLaw.LAB.S1151_6

/-- Facts about a person who obstructs the board (LAB 1151.6). -/
structure Case where
  /-- The person acted willfully (P01). -/
  willful : Bool := false
  /-- The person resisted, prevented, impeded or interfered (P01). -/
  resistedPreventedImpededOrInterfered : Bool := false
  /-- The person obstructed a member of the board or one of its agents or agencies (P01). -/
  targetIsBoardMemberOrAgent : Bool := false
  /-- The member or agent was performing duties pursuant to this part (P01). -/
  performingDutiesUnderThisPart : Bool := false
  deriving DecidableEq, Repr

/-- True if the person is guilty of the misdemeanor (P01). -/
-- "Any person who shall willfully resist, prevent, impede, or interfere with any member of
-- the board or any of its agents or agencies in the performance of duties pursuant to this
-- part shall be guilty of a misdemeanor"
-- All four facts are required. The "or" lists are each folded into one yes/no field.
def guiltyOfMisdemeanor (c : Case) : Bool :=
  c.willful && c.resistedPreventedImpededOrInterfered && c.targetIsBoardMemberOrAgent && c.performingDutiesUnderThisPart

/-- Maximum fine in cents ($5,000 = 500000) for the misdemeanor if guilty; 0 if not guilty (P01). Does NOT cover any other punishment. -/
-- "and shall be punished by a fine of not more than five thousand ($5,000) dollars."
def maxFineCents (c : Case) : Nat :=
  if guiltyOfMisdemeanor c then 500000 else 0

#guard guiltyOfMisdemeanor { willful := true, resistedPreventedImpededOrInterfered := true, targetIsBoardMemberOrAgent := true, performingDutiesUnderThisPart := true } = true
#guard guiltyOfMisdemeanor {} = false
#guard guiltyOfMisdemeanor { willful := false, resistedPreventedImpededOrInterfered := true, targetIsBoardMemberOrAgent := true, performingDutiesUnderThisPart := true } = false
#guard guiltyOfMisdemeanor { willful := true, resistedPreventedImpededOrInterfered := false, targetIsBoardMemberOrAgent := true, performingDutiesUnderThisPart := true } = false
#guard guiltyOfMisdemeanor { willful := true, resistedPreventedImpededOrInterfered := true, targetIsBoardMemberOrAgent := false, performingDutiesUnderThisPart := true } = false
#guard guiltyOfMisdemeanor { willful := true, resistedPreventedImpededOrInterfered := true, targetIsBoardMemberOrAgent := true, performingDutiesUnderThisPart := false } = false
#guard maxFineCents { willful := true, resistedPreventedImpededOrInterfered := true, targetIsBoardMemberOrAgent := true, performingDutiesUnderThisPart := true } = 500000
#guard maxFineCents {} = 0
#guard maxFineCents { willful := true, resistedPreventedImpededOrInterfered := true, targetIsBoardMemberOrAgent := true } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all elements met: guilty (P01): willful interference with board agent performing duties
#guard (guiltyOfMisdemeanor {willful := true, resistedPreventedImpededOrInterfered := true, targetIsBoardMemberOrAgent := true, performingDutiesUnderThisPart := true} == true)

-- not willful (P01): must be willful
#guard (guiltyOfMisdemeanor {willful := false, resistedPreventedImpededOrInterfered := true, targetIsBoardMemberOrAgent := true, performingDutiesUnderThisPart := true} == false)

-- no interference (P01): no resist/prevent/impede/interfere act
#guard (guiltyOfMisdemeanor {willful := true, resistedPreventedImpededOrInterfered := false, targetIsBoardMemberOrAgent := true, performingDutiesUnderThisPart := true} == false)

-- target not board member or agent (P01): must be board member, agent or agency
#guard (guiltyOfMisdemeanor {willful := true, resistedPreventedImpededOrInterfered := true, targetIsBoardMemberOrAgent := false, performingDutiesUnderThisPart := true} == false)

-- not performing duties under this part (P01): must be in performance of duties pursuant to this part
#guard (guiltyOfMisdemeanor {willful := true, resistedPreventedImpededOrInterfered := true, targetIsBoardMemberOrAgent := true, performingDutiesUnderThisPart := false} == false)

-- nothing: not guilty (P01): no elements
#guard (guiltyOfMisdemeanor {} == false)

-- guilty: max fine $5,000 (P01): fine of not more than $5,000
#guard (maxFineCents {willful := true, resistedPreventedImpededOrInterfered := true, targetIsBoardMemberOrAgent := true, performingDutiesUnderThisPart := true} == 500000)

-- fine not willful: 0 (P01): not guilty
#guard (maxFineCents {willful := false, resistedPreventedImpededOrInterfered := true, targetIsBoardMemberOrAgent := true, performingDutiesUnderThisPart := true} == 0)

-- fine no interference: 0 (P01): not guilty
#guard (maxFineCents {willful := true, resistedPreventedImpededOrInterfered := false, targetIsBoardMemberOrAgent := true, performingDutiesUnderThisPart := true} == 0)

-- fine wrong target: 0 (P01): not guilty
#guard (maxFineCents {willful := true, resistedPreventedImpededOrInterfered := true, targetIsBoardMemberOrAgent := false, performingDutiesUnderThisPart := true} == 0)

-- fine not performing duties: 0 (P01): not guilty
#guard (maxFineCents {willful := true, resistedPreventedImpededOrInterfered := true, targetIsBoardMemberOrAgent := true, performingDutiesUnderThisPart := false} == 0)

-- fine default: 0 (P01): not guilty
#guard (maxFineCents {} == 0)

-- guilty max fine is not 500001 (P01): cap exactly $5,000
#guard (maxFineCents {willful := true, resistedPreventedImpededOrInterfered := true, targetIsBoardMemberOrAgent := true, performingDutiesUnderThisPart := true} != 500001)

end CaliforniaLaw.LAB.S1151_6
