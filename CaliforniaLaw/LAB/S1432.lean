/-!
# Labor Code § 1432

Status: **passed**

## The law

Stats. 2019, Ch. 715, Sec. 7 (AB 547, 2019-20 session). In force from 2020-01-01.

**P01** (a) An employer who fails to register pursuant to Section 1423 is subject to a civil fine of one hundred dollars ($100) for each calendar day that the employer is unregistered, not to exceed ten thousand dollars ($10,000).

**P02** (b) Any person or entity that contracts with an employer who lacks a current and valid registration, as displayed on the online registration database at the time the contract is executed, extended, renewed, or modified, under this part on the date the person or entity enters into or renews a contract or subcontract for janitorial services with the employer is subject to a civil fine of not less than two thousand dollars ($2,000) nor more than ten thousand dollars ($10,000) in the case of a first violation, and a civil fine of not less than ten
thousand dollars ($10,000) nor more than twenty-five thousand dollars ($25,000) for a subsequent violation.

**P03** (c) An employer who makes a material misrepresentation in connection with an initial or renewal application is subject to a civil fine of ten thousand dollars ($10,000) per violation.

**P04** (d) Notwithstanding any other provision of law, the authority to enforce this section is vested exclusively with the commissioner.

**P05** The procedures for issuing, contesting, and enforcing judgments for citations or
civil penalties issued by the commissioner shall be the same as those set forth in Section 1197.1.
-/

/-!
## Choices made where the text is open

- P02 is worded two ways: the lack of registration is tested "at the time the contract is executed, extended, renewed, or modified" and also "on the date the person or entity enters into or renews a contract". These may differ (extended or modified vs. renewed only). I used the single header fact contractedWithUnregistered for both.
- P02 "first violation" vs "subsequent violation": I read a subsequent violation as any earlier violation of the same kind by the same person or entity (the header fact); a person must decide whether an earlier violation needs a final citation or judgment.
- P02 gives a range ($2,000 to $10,000 or $10,000 to $25,000); who picks the amount within it is not stated. The rules return only the minimum and maximum.
- P01: whether the first and last days of being unregistered both count as "each calendar day" is left to the day count in the facts.
- P03: "per violation" is read as one fine per material misrepresentation (the header count), not one per application.
- P01, P02, P03: the fines are not stated to be exclusive of each other; I treated them as separate and cumulative.
- P05: Section 1197.1 is not in the source, so the procedure for citations and judgments is not modelled.
-/

namespace CaliforniaLaw.LAB.S1432

/-- Facts for civil fines under LAB 1432. -/
structure Case where
  /-- Number of calendar days the employer was unregistered (failed to register under Section 1423). Days. (P01) -/
  daysUnregistered : Nat := 0
  /-- Number of material misrepresentations the employer made in connection with an initial or renewal registration application. Count. (P03) -/
  misrepresentations : Nat := 0
  /-- A person or entity entered into, extended, renewed, or modified a contract or subcontract for janitorial services with an employer who lacked a current and valid registration as displayed on the online registration database at that time. (P02) -/
  contractedWithUnregistered : Bool := false
  /-- Given such a contract, this is a subsequent violation by that person or entity (they have a prior violation of this kind); false means first violation. (P02) -/
  contractorSubsequentViolation : Bool := false
  deriving DecidableEq, Repr

/-- Fine in cents on the employer for failing to register: $100 per calendar day unregistered, capped at $10,000 (1,000,000 cents). Does not cover the misrepresentation fine or the contractor fine. (P01) -/
/- "(a) An employer who fails to register pursuant to Section 1423 is subject to a civil fine of one hundred dollars ($100) for each calendar day that the employer is unregistered, not to exceed ten thousand dollars ($10,000)." -/
def employerUnregisteredFineCents (c : Case) : Nat :=
  min (c.daysUnregistered * 10000) 1000000

/-- Fine in cents on the employer for material misrepresentations: $10,000 (1,000,000 cents) per violation. Does not cover the unregistered-days fine. (P03) -/
/- "(c) An employer who makes a material misrepresentation in connection with an initial or renewal application is subject to a civil fine of ten thousand dollars ($10,000) per violation." -/
def misrepresentationFineCents (c : Case) : Nat :=
  c.misrepresentations * 1000000

/-- Minimum fine in cents on the contracting person or entity (0 if no such contract): $2,000 for a first violation, $10,000 for a subsequent one. Does not cover the employer's fines. (P02) -/
/- "a civil fine of not less than two thousand dollars ($2,000) nor more than ten thousand dollars ($10,000) in the case of a first violation, and a civil fine of not less than ten thousand dollars ($10,000) nor more than twenty-five thousand dollars ($25,000) for a subsequent violation." -/
def contractorFineMinCents (c : Case) : Nat :=
  if c.contractedWithUnregistered then
    (if c.contractorSubsequentViolation then 1000000 else 200000)
  else 0

/-- Maximum fine in cents on the contracting person or entity (0 if no such contract): $10,000 for a first violation, $25,000 for a subsequent one. Does not cover the employer's fines. (P02) -/
/- Same quotation as above (P02). -/
def contractorFineMaxCents (c : Case) : Nat :=
  if c.contractedWithUnregistered then
    (if c.contractorSubsequentViolation then 2500000 else 1000000)
  else 0

#guard employerUnregisteredFineCents { daysUnregistered := 0 } == 0
#guard employerUnregisteredFineCents { daysUnregistered := 1 } == 10000
#guard employerUnregisteredFineCents { daysUnregistered := 99 } == 990000
#guard employerUnregisteredFineCents { daysUnregistered := 100 } == 1000000
#guard employerUnregisteredFineCents { daysUnregistered := 101 } == 1000000
#guard misrepresentationFineCents { misrepresentations := 0 } == 0
#guard misrepresentationFineCents { misrepresentations := 1 } == 1000000
#guard misrepresentationFineCents { misrepresentations := 3 } == 3000000
#guard contractorFineMinCents { } == 0
#guard contractorFineMaxCents { } == 0
#guard contractorFineMinCents { contractedWithUnregistered := true } == 200000
#guard contractorFineMaxCents { contractedWithUnregistered := true } == 1000000
#guard contractorFineMinCents { contractedWithUnregistered := true, contractorSubsequentViolation := true } == 1000000
#guard contractorFineMaxCents { contractedWithUnregistered := true, contractorSubsequentViolation := true } == 2500000
#guard contractorFineMinCents { contractorSubsequentViolation := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 0 days unregistered (P01): no days
#guard (employerUnregisteredFineCents {} == 0)

-- 1 day (P01): $100
#guard (employerUnregisteredFineCents {daysUnregistered := 1} == 10000)

-- 99 days (P01): $9,900 under cap
#guard (employerUnregisteredFineCents {daysUnregistered := 99} == 990000)

-- 100 days (P01): $10,000 exactly at cap
#guard (employerUnregisteredFineCents {daysUnregistered := 100} == 1000000)

-- 101 days (P01): capped at $10,000
#guard (employerUnregisteredFineCents {daysUnregistered := 101} == 1000000)

-- 365 days (P01): capped
#guard (employerUnregisteredFineCents {daysUnregistered := 365} == 1000000)

-- no misrepresentation (P03): none
#guard (misrepresentationFineCents {} == 0)

-- one misrepresentation (P03): $10,000
#guard (misrepresentationFineCents {misrepresentations := 1} == 1000000)

-- three misrepresentations (P03): $10,000 per violation, no cap, separate from day fine
#guard (misrepresentationFineCents {misrepresentations := 3, daysUnregistered := 500} == 3000000)

-- contractor first min (P02): $2,000
#guard (contractorFineMinCents {contractedWithUnregistered := true} == 200000)

-- contractor first max (P02): $10,000
#guard (contractorFineMaxCents {contractedWithUnregistered := true} == 1000000)

-- contractor subsequent min (P02): $10,000
#guard (contractorFineMinCents {contractedWithUnregistered := true, contractorSubsequentViolation := true} == 1000000)

-- contractor subsequent max (P02): $25,000
#guard (contractorFineMaxCents {contractedWithUnregistered := true, contractorSubsequentViolation := true} == 2500000)

-- no contract min (P02): no violating contract
#guard (contractorFineMinCents {contractorSubsequentViolation := true} == 0)

-- no contract max (P02): no violating contract
#guard (contractorFineMaxCents {daysUnregistered := 50} == 0)

end CaliforniaLaw.LAB.S1432
