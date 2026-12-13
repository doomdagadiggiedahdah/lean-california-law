/-!
# Labor Code § 1179

Status: **passed**

## The law

Stats. 1980, Ch. 1083. In force from between 1980-01-01 and 1982-01-01 (exact day not in files).

**P01** The members of the wage board shall be allowed fifty dollars ($50) per diem and necessary traveling expenses while engaged in such conferences.

**P02** The commission shall make rules governing the number and selection of the members and the mode of procedure of the wage board, and shall exercise exclusive jurisdiction over all questions as to the validity of the procedure.
-/

/-!
## Choices made where the text is open

- "$50 per diem": I read it as $50 for each day engaged in conferences; part days are counted by the header's day count.
- What traveling expenses are "necessary" is taken as already decided in travelExpensesCents.
-/

/-!
## Points a checker marked as unclear or missing

- the code cannot check that travel expenses were 'necessary' and incurred 'while engaged in such conferences'. travelExpensesCents is trusted to already contain only such expenses.
- P02 (the commission's rule-making power and its exclusive jurisdiction over procedural validity) is not modelled. The docstring says so.
-/

namespace CaliforniaLaw.LAB.S1179

/-- One wage board member's attendance (LAB 1179). -/
structure Case where
  /-- The person is a member of the wage board (P01). -/
  isWageBoardMember : Bool := false
  /-- Number of days (per diem days) the member was engaged in conferences (P01). -/
  daysInConferences : Nat := 0
  /-- Necessary traveling expenses incurred while engaged in the conferences, in cents (P01). -/
  travelExpensesCents : Nat := 0
  deriving DecidableEq, Repr

/-- Total amount in cents the member is allowed: $50 (5000 cents) per diem for each day plus necessary
traveling expenses. 0 if not a board member. Does NOT cover the commission's rules (P02). -/
-- P01: "The members of the wage board shall be allowed fifty dollars ($50) per diem and necessary
-- traveling expenses while engaged in such conferences."
def totalAllowanceCents (c : Case) : Nat :=
  if c.isWageBoardMember then 5000 * c.daysInConferences + c.travelExpensesCents else 0

#guard totalAllowanceCents { isWageBoardMember := true, daysInConferences := 1 } = 5000
#guard totalAllowanceCents { isWageBoardMember := true, daysInConferences := 0 } = 0
#guard totalAllowanceCents { isWageBoardMember := true, daysInConferences := 3, travelExpensesCents := 2550 } = 17550
#guard totalAllowanceCents { isWageBoardMember := true, daysInConferences := 0, travelExpensesCents := 1 } = 1
#guard totalAllowanceCents { isWageBoardMember := false, daysInConferences := 3, travelExpensesCents := 2550 } = 0
#guard totalAllowanceCents { isWageBoardMember := true, daysInConferences := 2 } = 10000
#guard totalAllowanceCents { isWageBoardMember := true, daysInConferences := 2, travelExpensesCents := 10000 } = 20000
#guard totalAllowanceCents {} = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 1 day, no travel (P01): $50 per diem
#guard (totalAllowanceCents {isWageBoardMember := true, daysInConferences := 1} == 5000)

-- 0 days, no travel (P01): no days
#guard (totalAllowanceCents {isWageBoardMember := true, daysInConferences := 0} == 0)

-- 2 days, no travel (P01): 2 x 5000
#guard (totalAllowanceCents {isWageBoardMember := true, daysInConferences := 2} == 10000)

-- 3 days plus travel (P01): 15000 + 1234
#guard (totalAllowanceCents {isWageBoardMember := true, daysInConferences := 3, travelExpensesCents := 1234} == 16234)

-- 0 days, travel only (P01): travel expenses only
#guard (totalAllowanceCents {isWageBoardMember := true, daysInConferences := 0, travelExpensesCents := 500} == 500)

-- 1 day plus 1 cent travel (P01): 5000 + 1
#guard (totalAllowanceCents {isWageBoardMember := true, daysInConferences := 1, travelExpensesCents := 1} == 5001)

-- 10 days plus travel (P01): 50000 + 25050
#guard (totalAllowanceCents {isWageBoardMember := true, daysInConferences := 10, travelExpensesCents := 25050} == 75050)

-- non-member (P01): only members
#guard (totalAllowanceCents {isWageBoardMember := false, daysInConferences := 3, travelExpensesCents := 1000} == 0)

-- default (P01): not a member
#guard (totalAllowanceCents {} == 0)

-- non-member, 1 day (P01): only members
#guard (totalAllowanceCents {isWageBoardMember := false, daysInConferences := 1} == 0)

-- 5 days (P01): 5 x 5000
#guard (totalAllowanceCents {isWageBoardMember := true, daysInConferences := 5} == 25000)

-- per diem not flat (P01): 20000 + 99
#guard (totalAllowanceCents {isWageBoardMember := true, daysInConferences := 4, travelExpensesCents := 99} == 20099)

end CaliforniaLaw.LAB.S1179
