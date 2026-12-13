/-!
# Civil Code § 1640

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** When, through fraud, mistake, or accident, a written contract fails to express the real intention of the parties, such intention is to be regarded, and the erroneous parts of the writing disregarded.
-/

/-!
## Choices made where the text is open

- Whose fraud, mistake or accident counts (one party, both parties, or a third person) is not stated. I accept any of the three causes without asking.
- What counts as the "real intention" and which parts are "erroneous" is left to a court; the rule only says the real intention controls.
-/

/-!
## Points a checker marked as unclear or missing

- the result is a single Bool. Which parts of the writing are 'erroneous' and get disregarded, and that the rest of the writing is kept, cannot be represented.
- Case.cause takes one value. A failure caused by a mix of a listed cause and some other cause cannot be described.
-/

namespace CaliforniaLaw.CIV.S1640

/-- Why a written contract fails to express the parties' intention. Source: P01. -/
inductive Cause where
  /-- Fraud. -/
  | fraud
  /-- Mistake. -/
  | mistake
  /-- Accident. -/
  | accident
  /-- Some other reason, or no failure. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about a written contract. -/
structure Case where
  /-- The contract is in writing. Source: P01. -/
  isWritten : Bool := true
  /-- The writing fails to express the real intention of the parties. Source: P01. -/
  failsToExpressRealIntention : Bool := false
  /-- The cause of that failure. Source: P01. -/
  cause : Cause := Cause.other
  deriving DecidableEq, Repr

/-- True if the parties' real intention is to be regarded and the erroneous parts of the writing disregarded. Does NOT cover proof or remedy procedure. -/
-- "When, through fraud, mistake, or accident, a written contract fails to express the real
-- intention of the parties, such intention is to be regarded, and the erroneous parts of the
-- writing disregarded."
-- Reading: any one of fraud, mistake or accident suffices.
def realIntentionControls (c : Case) : Bool :=
  c.isWritten && c.failsToExpressRealIntention &&
    (match c.cause with
     | Cause.fraud => true
     | Cause.mistake => true
     | Cause.accident => true
     | Cause.other => false)

#guard realIntentionControls { failsToExpressRealIntention := true, cause := Cause.fraud } = true
#guard realIntentionControls { failsToExpressRealIntention := true, cause := Cause.mistake } = true
#guard realIntentionControls { failsToExpressRealIntention := true, cause := Cause.accident } = true
#guard realIntentionControls { failsToExpressRealIntention := true, cause := Cause.other } = false
#guard realIntentionControls { failsToExpressRealIntention := false, cause := Cause.fraud } = false
#guard realIntentionControls { isWritten := false, failsToExpressRealIntention := true, cause := Cause.mistake } = false
#guard realIntentionControls {} = false
#guard realIntentionControls { isWritten := false, failsToExpressRealIntention := false, cause := Cause.other } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- fraud (P01): written contract fails through fraud
#guard (realIntentionControls {failsToExpressRealIntention := true, cause := Cause.fraud} == true)

-- mistake (P01): through mistake
#guard (realIntentionControls {failsToExpressRealIntention := true, cause := Cause.mistake} == true)

-- accident (P01): through accident
#guard (realIntentionControls {failsToExpressRealIntention := true, cause := Cause.accident} == true)

-- other cause (P01): cause not fraud, mistake or accident
#guard (realIntentionControls {failsToExpressRealIntention := true, cause := Cause.other} == false)

-- fraud but no failure (P01): writing does express intention
#guard (realIntentionControls {failsToExpressRealIntention := false, cause := Cause.fraud} == false)

-- mistake but no failure (P01): no failure to express
#guard (realIntentionControls {failsToExpressRealIntention := false, cause := Cause.mistake} == false)

-- accident but no failure (P01): no failure to express
#guard (realIntentionControls {failsToExpressRealIntention := false, cause := Cause.accident} == false)

-- fraud not written (P01): applies to written contracts
#guard (realIntentionControls {isWritten := false, failsToExpressRealIntention := true, cause := Cause.fraud} == false)

-- mistake not written (P01): applies to written contracts
#guard (realIntentionControls {isWritten := false, failsToExpressRealIntention := true, cause := Cause.mistake} == false)

-- default (P01): no failure, other cause
#guard (realIntentionControls {} == false)

-- not written, other cause (P01): fails two conditions
#guard (realIntentionControls {isWritten := false, failsToExpressRealIntention := true, cause := Cause.other} == false)

-- accident not written no failure (P01): not written, no failure
#guard (realIntentionControls {isWritten := false, cause := Cause.accident} == false)

end CaliforniaLaw.CIV.S1640
