/-!
# Vehicle Code § 22525

Status: **passed**

## The law

Stats. 1987, Ch. 262, Sec. 1. In force from between 1987-01-01 and 1989-01-01 (exact day not in files).

**P01** Local authorities may by ordinance or resolution authorize vanpool vehicles to utilize designated state highway bus stops.

**P02** The ordinance or resolution shall be submitted to the Department of Transportation for approval.

**P03** No ordinance or resolution shall become effective until approved by the department.

**P04** The department shall review the ordinance or resolution within 45 days after receipt.
-/

/-!
## Choices made where the text is open

- The text says nothing about what happens if the department misses the 45 days (no deemed approval). I treat the ordinance as not effective until actual approval. Confirm.
- Does "review within 45 days" mean the review must be finished (approve or reject) in that time? I read it so.
- Whether the review is overdue when the department approved but `reviewCompleted` is false (approval implies review).
- Whether isEffective requires `submittedToDepartment` when approval is recorded without submission.
-/

/-!
## Points a checker marked as unclear or missing

- isEffective also requires submittedToDepartment, but P03 makes approval the only gate. An approved but never-submitted ordinance is practically impossible, since approval implies submission, so this does not change any realistic answer.
- P04 sets a review deadline but gives no consequence for missing it. The code correctly does not treat a late review as deemed approval.
- the Case does not say whether the authorization covers only vanpool vehicles at designated state highway bus stops (P01's scope). An ordinance reaching beyond that is not authorized by P01, but the model would still call it effective once approved.
-/

namespace CaliforniaLaw.VEH.S22525

/-- A local ordinance or resolution letting vanpool vehicles use designated state highway bus stops. -/
structure Case where
  /-- It was adopted by a local authority (P01). -/
  adoptedByLocalAuthority : Bool := true
  /-- It was submitted to the Department of Transportation for approval (P02). -/
  submittedToDepartment : Bool := false
  /-- The department has approved it (P03). -/
  approvedByDepartment : Bool := false
  /-- Whole days elapsed since the department received it (P04). -/
  daysSinceReceipt : Nat := 0
  /-- The department has completed its review (P04). -/
  reviewCompleted : Bool := false
  deriving DecidableEq, Repr

/-- Whether the ordinance or resolution is effective (adopted and approved by the department). Does NOT cover the content of the approval. -/
-- (P01) "Local authorities may by ordinance or resolution authorize vanpool vehicles ..."
-- (P02) "The ordinance or resolution shall be submitted to the Department of Transportation for approval."
-- (P03) "No ordinance or resolution shall become effective until approved by the department."
-- Reading chosen: effective needs adoption, submission and approval.
def isEffective (c : Case) : Bool :=
  c.adoptedByLocalAuthority && c.submittedToDepartment && c.approvedByDepartment

/-- Whether the department has failed its duty to review within 45 days after receipt (submitted, not reviewed, more than 45 days elapsed). -/
-- (P04) "The department shall review the ordinance or resolution within 45 days after receipt."
-- Day 45 is still within the period; day 46 is overdue.
def reviewOverdue (c : Case) : Bool :=
  c.submittedToDepartment && !c.reviewCompleted && decide (c.daysSinceReceipt > 45)

#guard isEffective { submittedToDepartment := true, approvedByDepartment := true } = true
#guard isEffective { submittedToDepartment := true, approvedByDepartment := false } = false
#guard isEffective { submittedToDepartment := false, approvedByDepartment := true } = false
#guard isEffective { adoptedByLocalAuthority := false, submittedToDepartment := true, approvedByDepartment := true } = false
#guard reviewOverdue { submittedToDepartment := true, daysSinceReceipt := 45 } = false
#guard reviewOverdue { submittedToDepartment := true, daysSinceReceipt := 46 } = true
#guard reviewOverdue { submittedToDepartment := true, daysSinceReceipt := 44 } = false
#guard reviewOverdue { submittedToDepartment := true, daysSinceReceipt := 60, reviewCompleted := true } = false
#guard reviewOverdue { submittedToDepartment := false, daysSinceReceipt := 60 } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- adopted, submitted, approved (P01 P02 P03): approved by department
#guard (isEffective { adoptedByLocalAuthority := true, submittedToDepartment := true, approvedByDepartment := true, reviewCompleted := true } == true)

-- submitted not approved (P03): not effective until approved
#guard (isEffective { adoptedByLocalAuthority := true, submittedToDepartment := true, approvedByDepartment := false } == false)

-- not submitted not approved (P02 P03): not approved
#guard (isEffective { adoptedByLocalAuthority := true } == false)

-- reviewed but not approved (P03 P04): review alone is not approval
#guard (isEffective { adoptedByLocalAuthority := true, submittedToDepartment := true, approvedByDepartment := false, reviewCompleted := true, daysSinceReceipt := 10 } == false)

-- approved but not adopted by local authority (P01 P03): only local authorities may authorize
#guard (isEffective { adoptedByLocalAuthority := false, submittedToDepartment := true, approvedByDepartment := true } == false)

-- long wait without approval (P03 P04): no effectiveness without approval, even after 45 days
#guard (isEffective { adoptedByLocalAuthority := true, submittedToDepartment := true, daysSinceReceipt := 100 } == false)

-- 45 days not reviewed (P04): within 45 days
#guard (reviewOverdue { submittedToDepartment := true, daysSinceReceipt := 45 } == false)

-- 44 days not reviewed (P04): within 45 days
#guard (reviewOverdue { submittedToDepartment := true, daysSinceReceipt := 44 } == false)

-- 46 days not reviewed (P04): more than 45 days
#guard (reviewOverdue { submittedToDepartment := true, daysSinceReceipt := 46 } == true)

-- 46 days reviewed (P04): review done
#guard (reviewOverdue { submittedToDepartment := true, daysSinceReceipt := 46, reviewCompleted := true } == false)

-- 100 days not submitted (P02 P04): nothing received to review
#guard (reviewOverdue { submittedToDepartment := false, daysSinceReceipt := 100 } == false)

-- 0 days (P04): just received
#guard (reviewOverdue { submittedToDepartment := true, daysSinceReceipt := 0 } == false)

end CaliforniaLaw.VEH.S22525
