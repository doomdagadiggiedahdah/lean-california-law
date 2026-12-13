/-!
# Code of Civil Procedure § 488.130

Status: **passed**

## The law

Stats. 1982, Ch. 1198, Sec. 50. In force from 1983-07-01.

**P01** (a) The levying officer to whom the writ of attachment is delivered shall return the writ to the court from which the writ issued, together with a report of the levying officer’s actions.

**P02** The return shall be made promptly in accordance with the plaintiff’s instructions given to the levying officer but in no event later than 60 days after the levying officer receives the writ.

**P03** (b) The levying officer shall make a full inventory of property attached and return the inventory with the writ.
-/

/-!
## Choices made where the text is open

- "Promptly" is a standard a court would apply. I did not model it, so latestReturnDays is only the outer limit.
- If the plaintiff gives no instruction, I used 60 days as the latest day. "Promptly" might require sooner.
-/

/-!
## Points a checker marked as unclear or missing

- plaintiff's instructions are modelled as a deadline in days. The words 'promptly in accordance with the plaintiff's instructions' could cover instructions of another kind (e.g. hold until levy completes). With the 60-day cap the result is the same.
-/

namespace CaliforniaLaw.CCP.S488_130

/-- Facts about a writ of attachment delivered to a levying officer. -/
structure Case where
  /-- P02: number of days after the officer receives the writ by which the plaintiff's instructions say to return it; none if no instruction was given. -/
  plaintiffInstructedDays : Option Nat := none
  deriving DecidableEq, Repr

/-- Latest day, counted in days after the levying officer receives the writ, by which the return must be made (P02): the plaintiff's instructed number of days, but never more than 60. If no instruction, 60. Does NOT cover the inventory or report content. -/
-- "The return shall be made promptly in accordance with the plaintiff's instructions given to the levying
-- officer but in no event later than 60 days after the levying officer receives the writ."
-- "promptly" is not modelled (see the open points above).
def latestReturnDays (c : Case) : Nat :=
  match c.plaintiffInstructedDays with
  | some n => if n < 60 then n else 60
  | none => 60

#guard latestReturnDays {} == 60
#guard latestReturnDays { plaintiffInstructedDays := some 30 } == 30
#guard latestReturnDays { plaintiffInstructedDays := some 59 } == 59
#guard latestReturnDays { plaintiffInstructedDays := some 60 } == 60
#guard latestReturnDays { plaintiffInstructedDays := some 61 } == 60
#guard latestReturnDays { plaintiffInstructedDays := some 500 } == 60
#guard latestReturnDays { plaintiffInstructedDays := some 0 } == 0
#guard latestReturnDays { plaintiffInstructedDays := some 1 } == 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no instruction (P02): no event later than 60 days
#guard (latestReturnDays { plaintiffInstructedDays := none } == 60)

-- defaults (P02): no instruction, 60 day cap
#guard (latestReturnDays {} == 60)

-- instructed 30 (P02): per plaintiff's instructions
#guard (latestReturnDays { plaintiffInstructedDays := some 30 } == 30)

-- instructed 59 (P02): under the cap
#guard (latestReturnDays { plaintiffInstructedDays := some 59 } == 59)

-- instructed 60 (P02): exactly the cap
#guard (latestReturnDays { plaintiffInstructedDays := some 60 } == 60)

-- instructed 61 (P02): never later than 60 days
#guard (latestReturnDays { plaintiffInstructedDays := some 61 } == 60)

-- instructed 90 (P02): capped at 60
#guard (latestReturnDays { plaintiffInstructedDays := some 90 } == 60)

-- instructed 1 (P02): per instructions
#guard (latestReturnDays { plaintiffInstructedDays := some 1 } == 1)

-- instructed 0 (P02): per instructions
#guard (latestReturnDays { plaintiffInstructedDays := some 0 } == 0)

-- instructed 45, decide (P02): per instructions
#guard (decide (latestReturnDays { plaintiffInstructedDays := some 45 } = 45))

-- instructed 365 (P02): capped at 60
#guard (decide (latestReturnDays { plaintiffInstructedDays := some 365 } = 60))

-- instructed 10 (P02): per instructions
#guard (latestReturnDays { plaintiffInstructedDays := some 10 } == 10)

end CaliforniaLaw.CCP.S488_130
