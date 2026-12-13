/-!
# Labor Code § 926

Status: **passed**

## The law

Stats. 2026, Ch. 889, Sec. 3 (AB 1697, 2025-26 session). In force from 2026-09-30.

**P01** (a) A contract or contract term that violates Section 16608 of the Business and Professions Code is void as contrary to public policy only if entered into on or after January 1, 2027.

**P02** (b) A worker who has been subjected to the conduct prohibited by subdivision (b) of Section 16608 of the Business and Professions Code or a worker representative may bring a civil action on behalf of that worker, other persons similarly situated, or both, in any court of competent jurisdiction.

**P03** (c) Any person found liable for a violation of this section shall be liable for actual damages sustained by the worker or workers on whose behalf the case
is brought, or five thousand dollars ($5,000) per worker, whichever is greater, in addition to injunctive relief, and reasonable attorney’s fees and costs.

**P04** (d) This section does not limit the remedies available to a worker or other natural person specified in Section 16608 of the Business and Professions Code.

**P05** (e) The provisions of this section, as they existed on January 1, 2026, shall be inoperative from January 1, 2026, to December 31, 2026, inclusive.
-/

/-!
## Choices made where the text is open

- P05: subdivision (e) says the provisions "as they existed on January 1, 2026" are inoperative from January 1, 2026 to December 31, 2026. This section takes effect 2026-09-30, so it is unclear which version that means and whether any part of this version is inoperative in 2026. I did not model it. A person must decide whether liability or damages (P03) can arise before 2027.
- P03: "actual damages ... or $5,000 per worker, whichever is greater" could be compared per worker or in total. The header gives only a total, so I compare the total actual damages with 500000 cents times the number of workers.
- P01: "void ... only if entered into on or after January 1, 2027" is applied to the contract date. For a contract that is amended or renewed, the section does not say which date counts.
- P02: who may sue (a worker or worker representative) is not modelled. The header has no field for it.
- P03: "found liable for a violation of this section" is taken as the header flag. The section does not say what conduct is a violation.
- Damages when foundLiable is true but violates16608 is false: whether the finding of liability alone controls is not settled by the facts given; left out.
- Damages when workers = 0 (no worker on whose behalf the case is brought): whether actual damages can be awarded is unclear.
- Whether P05 (inoperative during 2026) affects damages for conduct during 2026: no date of conduct in the facts; left out.
-/

/-!
## Points a checker marked as unclear or missing

- P03 'actual damages sustained by the worker or workers ... or $5,000 per worker, whichever is greater' can be compared in aggregate (as the code does) or worker by worker. With uneven damages (e.g. one worker $9,000, another $0) the per-worker reading gives $14,000 and the aggregate reading gives $10,000. The Case holds only total damages, so it cannot express the per-worker reading.
- P05 makes the section inoperative from 2026-01-01 to 2026-12-31 inclusive. damagesCents has no date for the conduct, action or judgment, so a liability finding for 2026 still produces damages. 'foundLiable' may be taken to already include operativeness, but the facts cannot express this.
- P02 standing (a worker subjected to conduct under 16608(b), or a worker representative) and the P03 injunctive relief and fees are not modelled. The docs say they are excluded.
-/

namespace CaliforniaLaw.LAB.S926

/-- A calendar date. -/
structure Date where
  year : Nat := 2026
  month : Nat := 1
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about one contract and one civil action. -/
structure Case where
  /-- The contract or contract term violates Business and Professions Code Section 16608 (P01). -/
  violates16608 : Bool := false
  /-- Date the contract was entered into (P01). -/
  contractDate : Date := {}
  /-- The person is found liable for a violation of this section (P03). -/
  foundLiable : Bool := false
  /-- Number of workers on whose behalf the case is brought (P02, P03). -/
  workers : Nat := 0
  /-- Total actual damages sustained by those workers, in cents (P03). -/
  actualDamagesCents : Nat := 0
  deriving DecidableEq, Repr

/-- Whether the contract or term is void as contrary to public policy under this section (P01): true only if it violates Section 16608 and was entered into on or after 2027-01-01. 1 = void, 0 = not void under this section. Does NOT cover other grounds of voidness. -/
/- "(a) A contract or contract term that violates Section 16608 of the Business and Professions Code is void as contrary to public policy only if entered into on or after January 1, 2027." -/
def isVoid (c : Case) : Nat :=
  if c.violates16608 &&
      decide (20270101 ≤ c.contractDate.year * 10000 + c.contractDate.month * 100 + c.contractDate.day)
  then 1 else 0

/-- Minimum money damages in cents owed by a person found liable (P03): the greater of actual damages or 500000 cents ($5,000) per worker; 0 if not found liable. Does NOT include injunctive relief, attorney's fees or costs. -/
/- "(c) Any person found liable for a violation of this section shall be liable for actual damages sustained by the worker or workers on whose behalf the case is brought, or five thousand dollars ($5,000) per worker, whichever is greater, in addition to injunctive relief, and reasonable attorney's fees and costs."
   Reading: compare total actual damages with 500000 cents times the number of workers (the header gives only a total). -/
def damagesCents (c : Case) : Nat :=
  if c.foundLiable then max c.actualDamagesCents (500000 * c.workers) else 0

-- Tests
#guard isVoid { violates16608 := true, contractDate := { year := 2027, month := 1, day := 1 } } == 1
#guard isVoid { violates16608 := true, contractDate := { year := 2026, month := 12, day := 31 } } == 0
#guard isVoid { violates16608 := true, contractDate := { year := 2028, month := 6, day := 15 } } == 1
#guard isVoid { violates16608 := false, contractDate := { year := 2027, month := 1, day := 1 } } == 0
#guard isVoid { violates16608 := true } == 0
#guard damagesCents {} == 0
#guard damagesCents { workers := 2, actualDamagesCents := 9000000 } == 0
#guard damagesCents { foundLiable := true, workers := 2 } == 1000000
#guard damagesCents { foundLiable := true, workers := 2, actualDamagesCents := 1500000 } == 1500000
#guard damagesCents { foundLiable := true, workers := 2, actualDamagesCents := 1000000 } == 1000000
#guard damagesCents { foundLiable := true, workers := 2, actualDamagesCents := 999999 } == 1000000
#guard damagesCents { foundLiable := true, workers := 1, actualDamagesCents := 499999 } == 500000
#guard damagesCents { foundLiable := true, workers := 1, actualDamagesCents := 500001 } == 500001
#guard damagesCents { foundLiable := true, workers := 0, actualDamagesCents := 300 } == 300

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- violating, 2027-01-01 (P01): on January 1, 2027
#guard (isVoid {violates16608 := true, contractDate := {year := 2027, month := 1, day := 1}} == 1)

-- violating, 2026-12-31 (P01): one day before 2027
#guard (isVoid {violates16608 := true, contractDate := {year := 2026, month := 12, day := 31}} == 0)

-- violating, 2027-01-02 (P01): after January 1, 2027
#guard (isVoid {violates16608 := true, contractDate := {year := 2027, month := 1, day := 2}} == 1)

-- violating, 2028-06-15 (P01): well after
#guard (isVoid {violates16608 := true, contractDate := {year := 2028, month := 6, day := 15}} == 1)

-- violating, 2026-01-01 (P01): before 2027
#guard (isVoid {violates16608 := true, contractDate := {year := 2026, month := 1, day := 1}} == 0)

-- violating, 2025-12-31 (P01): before 2027
#guard (isVoid {violates16608 := true, contractDate := {year := 2025, month := 12, day := 31}} == 0)

-- not violating, 2027-01-01 (P01): must violate 16608
#guard (isVoid {violates16608 := false, contractDate := {year := 2027, month := 1, day := 1}} == 0)

-- not violating, 2030 (P01): must violate 16608
#guard (isVoid {violates16608 := false, contractDate := {year := 2030, month := 3, day := 3}} == 0)

-- not liable (P03): only persons found liable
#guard (damagesCents {violates16608 := true, foundLiable := false, workers := 3, actualDamagesCents := 2000000} == 0)

-- 1 worker, actual under 5000 (P03): $5,000 greater than $1,000
#guard (damagesCents {violates16608 := true, foundLiable := true, workers := 1, actualDamagesCents := 100000} == 500000)

-- 1 worker, actual 0 (P03): $5,000 per worker
#guard (damagesCents {violates16608 := true, foundLiable := true, workers := 1, actualDamagesCents := 0} == 500000)

-- 1 worker, actual exactly 5000 (P03): equal
#guard (damagesCents {violates16608 := true, foundLiable := true, workers := 1, actualDamagesCents := 500000} == 500000)

-- 1 worker, actual 5000.01 (P03): actual greater
#guard (damagesCents {violates16608 := true, foundLiable := true, workers := 1, actualDamagesCents := 500001} == 500001)

-- 1 worker, actual 4999.99 (P03): statutory greater
#guard (damagesCents {violates16608 := true, foundLiable := true, workers := 1, actualDamagesCents := 499999} == 500000)

-- 3 workers, actual 14999.99 (P03): 3 x 5000 = 15000 greater
#guard (damagesCents {violates16608 := true, foundLiable := true, workers := 3, actualDamagesCents := 1499999} == 1500000)

-- 3 workers, actual 15000 (P03): equal
#guard (damagesCents {violates16608 := true, foundLiable := true, workers := 3, actualDamagesCents := 1500000} == 1500000)

-- 3 workers, actual 15000.01 (P03): actual greater
#guard (damagesCents {violates16608 := true, foundLiable := true, workers := 3, actualDamagesCents := 1500001} == 1500001)

-- 10 workers, actual 20000 (P03): 10 x 5000 = 50000 greater than 20000
#guard (damagesCents {violates16608 := true, foundLiable := true, workers := 10, actualDamagesCents := 2000000} == 5000000)

-- 2 workers, actual 100000 (P03): actual greater than 10000
#guard (damagesCents {violates16608 := true, foundLiable := true, workers := 2, actualDamagesCents := 10000000} == 10000000)

end CaliforniaLaw.LAB.S926
