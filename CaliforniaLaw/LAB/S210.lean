/-!
# Labor Code § 210

Status: **passed**

## The law

Stats. 2019, Ch. 716, Sec. 1 (AB 673, 2019-20 session). In force from 2020-01-01.

**P01** (a) In addition to, and entirely independent and apart from, any other penalty provided in this article, every person who fails to pay the wages of each employee as provided in Sections 201.3, 204, 204b, 204.1, 204.2, 204.11, 205, 205.5, and 1197.5, shall be subject to a penalty as follows:

**P02** (1) For any initial violation, one hundred dollars ($100) for each failure to pay each employee.

**P03** (2) For each subsequent violation, or
any willful or intentional violation, two hundred dollars ($200) for each failure to pay each employee, plus 25 percent of the amount unlawfully withheld.

**P04** (b) The penalty shall either be recovered by the employee as a statutory penalty pursuant to Section 98 or by the Labor Commissioner as a civil penalty through the issuance of a citation or pursuant to Section 98.3.

**P05** The procedures for issuing, contesting, and enforcing judgments for citations issued by the Labor Commissioner under this section shall be the same as those set forth in subdivisions (b) through (k), inclusive, of Section 1197.1.

**P06** (c) An employee is only entitled to either recover the statutory penalty provided for in this section or to enforce a civil penalty as set forth in subdivision (a) of
Section 2699, but not both, for the same violation.
-/

/-!
## Choices made where the text is open

- Does "plus 25 percent of the amount unlawfully withheld" apply to willful violations as well as subsequent ones? I assumed yes (the whole clause covers both).
- How should 25 percent of an amount in cents be rounded? I round down.
- What counts as a "subsequent violation" (same person, same section, any earlier violation)? The header gives a flag; not decided here.
- If the employee elects a Section 2699 civil penalty, is the whole statutory penalty lost for that violation? I assumed yes (adds 0).
- Withheld amounts not divisible by 4 cents: the section does not say how to round 25 percent.
-/

/-!
## Points a checker marked as unclear or missing

- elected2699 sets the penalty to 0. P06 only bars the EMPLOYEE from recovering both the statutory penalty and the 2699(a) civil penalty; it does not say whether the Labor Commissioner may still cite under P04. Treating the election as removing this section's penalty for that violation is a fair reading of a model of what the employee recovers.
- 25 percent of the withheld amount is rounded down to whole cents; the section gives no rounding rule.
- who recovers the penalty (P04) and citation procedures (P05) are not modeled.
-/

namespace CaliforniaLaw.LAB.S210

/-- One failure to pay one employee's wages (P02, P03). One record per failure per employee. -/
structure Failure where
  /-- The failure is a failure to pay wages as required by Sections 201.3, 204, 204b, 204.1, 204.2, 204.11, 205, 205.5 or 1197.5 (P01). -/
  listedSection : Bool := true
  /-- This is a subsequent violation, i.e. not the person's initial violation (P02, P03). -/
  subsequent : Bool := false
  /-- The violation was willful or intentional (P03). -/
  willful : Bool := false
  /-- Amount of wages unlawfully withheld in this failure, in cents (P03). -/
  withheldCents : Nat := 0
  /-- The employee has instead elected to enforce a civil penalty under Section 2699(a) for this same violation, so the statutory penalty here is not available (P06). -/
  elected2699 : Bool := false
  deriving DecidableEq, Repr

/-- The situation of one person (employer) who failed to pay wages. -/
structure Case where
  /-- Each failure to pay each employee (P01-P03). -/
  failures : List Failure := []
  deriving DecidableEq, Repr

-- "(1) For any initial violation, one hundred dollars ($100) for each failure to pay each employee."
-- "(2) For each subsequent violation, or any willful or intentional violation, two hundred dollars ($200) for each failure to pay each employee, plus 25 percent of the amount unlawfully withheld."
-- "(c) An employee is only entitled to either recover the statutory penalty ... or to enforce a civil penalty ... but not both, for the same violation."
-- The "plus 25 percent" is read as applying to both subsequent and willful violations.
-- 25 percent of cents is rounded down (integer division).
def failurePenalty (f : Failure) : Nat :=
  if !f.listedSection || f.elected2699 then 0
  else if f.subsequent || f.willful then 20000 + f.withheldCents * 25 / 100
  else 10000

/-- Total penalty under this section, in cents, summed over all failures: $100 (10000 cents) for an initial non-willful violation; $200 (20000 cents) plus 25 percent of the amount withheld for a subsequent or willful violation. A failure with listedSection false, or with elected2699 true, adds 0. Does NOT cover other penalties, who recovers it, or the procedure for citations. -/
def penaltyCents (c : Case) : Nat :=
  c.failures.foldl (fun acc f => acc + failurePenalty f) 0

#guard penaltyCents {} == 0
#guard penaltyCents { failures := [{}] } == 10000
#guard penaltyCents { failures := [{ subsequent := true, withheldCents := 10000 }] } == 22500
#guard penaltyCents { failures := [{ willful := true }] } == 20000
#guard penaltyCents { failures := [{ willful := true, withheldCents := 3 }] } == 20000
#guard penaltyCents { failures := [{ willful := true, withheldCents := 4 }] } == 20001
#guard penaltyCents { failures := [{ elected2699 := true }] } == 0
#guard penaltyCents { failures := [{ listedSection := false }] } == 0
#guard penaltyCents { failures := [{}, { willful := true }] } == 30000
#guard penaltyCents { failures := [{}, {}, { elected2699 := true }] } == 20000

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no failures (P01): nothing to penalize
#guard (penaltyCents {} == 0)

-- one initial failure (P02): $100 initial
#guard (penaltyCents {failures := [{}]} == 10000)

-- initial with withheld amount (P02): 25 percent only for subsequent/willful
#guard (penaltyCents {failures := [{withheldCents := 40000}]} == 10000)

-- subsequent $400 withheld (P03): $200 + $100
#guard (penaltyCents {failures := [{subsequent := true, withheldCents := 40000}]} == 30000)

-- willful $1000 withheld (P03): $200 + $250
#guard (penaltyCents {failures := [{willful := true, withheldCents := 100000}]} == 45000)

-- willful nothing withheld (P03): $200 + 0
#guard (penaltyCents {failures := [{willful := true}]} == 20000)

-- subsequent and willful (P03): $200 + $10, not doubled
#guard (penaltyCents {failures := [{subsequent := true, willful := true, withheldCents := 4000}]} == 21000)

-- unlisted section (P01): only listed sections
#guard (penaltyCents {failures := [{listedSection := false}]} == 0)

-- unlisted willful (P01): only listed sections
#guard (penaltyCents {failures := [{listedSection := false, willful := true, withheldCents := 4000}]} == 0)

-- elected 2699 (P06): not both
#guard (penaltyCents {failures := [{elected2699 := true}]} == 0)

-- elected 2699 willful (P06): not both
#guard (penaltyCents {failures := [{elected2699 := true, subsequent := true, willful := true, withheldCents := 4000}]} == 0)

-- two initial failures (P02): each failure each employee
#guard (penaltyCents {failures := [{}, {}]} == 20000)

-- initial plus subsequent (P02 P03): 10000 + 20000 + 2000
#guard (penaltyCents {failures := [{}, {subsequent := true, withheldCents := 8000}]} == 32000)

-- mixed three (P01 P02 P03): 10000 + 0 + 20100
#guard (penaltyCents {failures := [{}, {listedSection := false, subsequent := true, withheldCents := 4000}, {willful := true, withheldCents := 400}]} == 30100)

-- large withheld (P03): $200 + $2500
#guard (penaltyCents {failures := [{subsequent := true, withheldCents := 1000000}]} == 270000)

-- 4 cents withheld (P03): 25 percent of 4 cents is 1
#guard (penaltyCents {failures := [{subsequent := true, withheldCents := 4}]} == 20001)

-- elected plus initial (P02 P06): only the non-elected one counts
#guard (penaltyCents {failures := [{elected2699 := true}, {}]} == 10000)

end CaliforniaLaw.LAB.S210
