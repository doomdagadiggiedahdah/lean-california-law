/-!
# Civil Code § 1651

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** Where a contract is partly written and partly printed, or where part of it is written or printed under the special directions of the parties, and with a special view to their intention, and the remainder is copied from a form originally prepared without special reference to the particular parties and the particular contract in question, the written parts control the printed parts, and the parts which are purely original control those which are copied from a form.

**P02** And if the two are absolutely repugnant, the latter must be so far disregarded.
-/

/-!
## Choices made where the text is open

- When the written/printed test and the original/copied test favour different clauses, the section does not say which prevails; I return noneDisregarded.
- P02 "the latter": I read it as the controlled (losing) clause, not literally the second clause in the case.
- When one test is tied and the other decides, I let the deciding test apply.
-/

/-!
## Points a checker marked as unclear or missing

- when the two tests point at different clauses (a written but form-copied clause against a printed but original one), the section gives no winner, and the code returns noneDisregarded. This is a fair reading.
- 'so far disregarded' means disregarded only to the extent of the conflict. The Outcome type can only express whole-clause disregard.
-/

namespace CaliforniaLaw.CIV.S1651

/-- One clause of the contract (P01). -/
structure Clause where
  /-- The clause is written (true) rather than printed (false) (P01). -/
  isWritten : Bool := false
  /-- The clause is purely original, written or printed under the parties' special directions with a special view to their intention (true), rather than copied from a form prepared without reference to these parties and this contract (false) (P01). -/
  isOriginal : Bool := false
  deriving DecidableEq, Repr

/-- Which clause is disregarded. -/
inductive Outcome where
  /-- The first clause is disregarded. -/
  | firstDisregarded
  /-- The second clause is disregarded. -/
  | secondDisregarded
  /-- Neither is disregarded. -/
  | noneDisregarded
  deriving DecidableEq, Repr

/-- Two clauses of a contract that is partly written/printed or partly original/copied from a form (P01). -/
structure Case where
  /-- First clause. -/
  first : Clause := {}
  /-- Second clause. -/
  second : Clause := {}
  /-- The two clauses are absolutely repugnant to each other (P02). -/
  absolutelyRepugnant : Bool := false
  deriving DecidableEq, Repr

/-- Helper: result of one test: 0 tie, 1 first wins, 2 second wins. -/
def testWinner (a b : Bool) : Nat :=
  if a && !b then 1 else if b && !a then 2 else 0

/-- Helper: combine the two tests; a tie on one test lets the other decide;
conflicting tests give no winner (the section is silent). -/
def combinedWinner (c : Case) : Nat :=
  let t1 := testWinner c.first.isWritten c.second.isWritten
  let t2 := testWinner c.first.isOriginal c.second.isOriginal
  if t1 == 0 then t2 else if t2 == 0 then t1 else if t1 == t2 then t1 else 0

/- "the written parts control the printed parts, and the parts which are purely original control those
which are copied from a form. And if the two are absolutely repugnant, the latter must be so far
disregarded." -/
/-- Which clause must be disregarded under P01-P02: only if absolutely repugnant, the clause that loses (written beats printed; original beats copied-from-form) is disregarded; otherwise none. The two tests are independent: a printed but specially drafted clause is isWritten=false, isOriginal=true. If the tests tie, or point to different clauses, the section gives no winner: noneDisregarded. Does NOT cover other interpretation rules. -/
def disregarded (c : Case) : Outcome :=
  if c.absolutelyRepugnant then
    if combinedWinner c == 1 then Outcome.secondDisregarded
    else if combinedWinner c == 2 then Outcome.firstDisregarded
    else Outcome.noneDisregarded
  else Outcome.noneDisregarded

#guard disregarded { first := { isWritten := true }, absolutelyRepugnant := true } = Outcome.secondDisregarded
#guard disregarded { second := { isWritten := true }, absolutelyRepugnant := true } = Outcome.firstDisregarded
#guard disregarded { first := { isWritten := true }, absolutelyRepugnant := false } = Outcome.noneDisregarded
#guard disregarded { absolutelyRepugnant := true } = Outcome.noneDisregarded
#guard disregarded { first := { isOriginal := true }, absolutelyRepugnant := true } = Outcome.secondDisregarded
#guard disregarded { second := { isOriginal := true }, absolutelyRepugnant := true } = Outcome.firstDisregarded
#guard disregarded { first := { isWritten := true }, second := { isOriginal := true }, absolutelyRepugnant := true } = Outcome.noneDisregarded
#guard disregarded { first := { isWritten := true, isOriginal := true }, second := { isOriginal := true }, absolutelyRepugnant := true } = Outcome.secondDisregarded
#guard disregarded { first := { isWritten := true, isOriginal := true }, second := { isWritten := true, isOriginal := true }, absolutelyRepugnant := true } = Outcome.noneDisregarded

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- not repugnant (P01 P02): only absolutely repugnant parts are disregarded
#guard (disregarded {first := {isWritten := true, isOriginal := true}, second := {isWritten := false, isOriginal := false}, absolutelyRepugnant := false} == Outcome.noneDisregarded)

-- not repugnant, conflicting tests (P02): not repugnant
#guard (disregarded {first := {isWritten := true, isOriginal := false}, second := {isWritten := false, isOriginal := true}} == Outcome.noneDisregarded)

-- written original vs printed copied (P01 P02): both tests favour first
#guard (disregarded {first := {isWritten := true, isOriginal := true}, second := {isWritten := false, isOriginal := false}, absolutelyRepugnant := true} == Outcome.secondDisregarded)

-- printed copied vs written original (P01 P02): both tests favour second
#guard (disregarded {first := {isWritten := false, isOriginal := false}, second := {isWritten := true, isOriginal := true}, absolutelyRepugnant := true} == Outcome.firstDisregarded)

-- both written original (P01 P02): tie on both tests
#guard (disregarded {first := {isWritten := true, isOriginal := true}, second := {isWritten := true, isOriginal := true}, absolutelyRepugnant := true} == Outcome.noneDisregarded)

-- both printed copied (P01 P02): tie on both tests
#guard (disregarded {first := {isWritten := false, isOriginal := false}, second := {isWritten := false, isOriginal := false}, absolutelyRepugnant := true} == Outcome.noneDisregarded)

-- written vs printed, both copied (P01 P02): written controls printed
#guard (disregarded {first := {isWritten := true, isOriginal := false}, second := {isWritten := false, isOriginal := false}, absolutelyRepugnant := true} == Outcome.secondDisregarded)

-- original printed vs copied printed (P01 P02): original controls copied
#guard (disregarded {first := {isWritten := false, isOriginal := true}, second := {isWritten := false, isOriginal := false}, absolutelyRepugnant := true} == Outcome.secondDisregarded)

-- printed copied vs printed original (P01 P02): original controls copied
#guard (disregarded {first := {isWritten := false, isOriginal := false}, second := {isWritten := false, isOriginal := true}, absolutelyRepugnant := true} == Outcome.firstDisregarded)

-- written copied vs written original (P01 P02): original controls copied
#guard (disregarded {first := {isWritten := true, isOriginal := false}, second := {isWritten := true, isOriginal := true}, absolutelyRepugnant := true} == Outcome.firstDisregarded)

-- written original vs printed original (P01 P02): written controls printed, originality ties
#guard (disregarded {first := {isWritten := true, isOriginal := true}, second := {isWritten := false, isOriginal := true}, absolutelyRepugnant := true} == Outcome.secondDisregarded)

-- written original vs written copied (P01 P02): original controls copied
#guard (disregarded {first := {isWritten := true, isOriginal := true}, second := {isWritten := true, isOriginal := false}, absolutelyRepugnant := true} == Outcome.secondDisregarded)

-- printed original vs written original (P01 P02): written controls printed
#guard (disregarded {first := {isWritten := false, isOriginal := true}, second := {isWritten := true, isOriginal := true}, absolutelyRepugnant := true} == Outcome.firstDisregarded)

-- written copied vs printed original (P01 P02): tests point to different clauses
#guard (disregarded {first := {isWritten := true, isOriginal := false}, second := {isWritten := false, isOriginal := true}, absolutelyRepugnant := true} == Outcome.noneDisregarded)

-- printed original vs written copied (P01 P02): tests point to different clauses
#guard (disregarded {first := {isWritten := false, isOriginal := true}, second := {isWritten := true, isOriginal := false}, absolutelyRepugnant := true} == Outcome.noneDisregarded)

end CaliforniaLaw.CIV.S1651
