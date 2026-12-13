/-!
# Civil Code § 1954.05

Status: **passed**

## The law

Stats. 2016, Ch. 599, Sec. 2 (AB 551, 2015-16 session). In force from 2017-01-01.

**P01** In any general assignment for the benefit of creditors, as defined in Section 493.010 of the Code of Civil Procedure, the assignee shall have the right to occupy, for a period of up to 90 days after the date of the assignment, any business premises held under a lease by the assignor upon payment when due of the monthly rental reserved in the lease for the period of such occupancy, notwithstanding any provision in the lease, whether heretofore or hereafter entered
into, for the termination thereof upon the making of the assignment or the insolvency of the lessee or other condition relating to the financial condition of the lessee.

**P02** This section shall be construed as establishing the reasonable rental value of the premises recoverable by a landlord upon a holding-over by the tenant upon the termination of a lease under the circumstances specified herein.
-/

/-!
## Choices made where the text is open

- Is day 90 itself included in "up to 90 days after the date of the assignment"? I assumed yes (90 days or fewer).
- The rent condition is read as: rent due so far has been paid when due; a missed payment ends the right. The text does not say what happens after a late payment.
- Day 0 (the date of the assignment itself): whether it falls within "up to 90 days after the date of the assignment".
-/

/-!
## Points a checker marked as unclear or missing

- 'up to 90 days after the date of the assignment' is read as days 0 through 90 inclusive. This is a fair reading.
- P02 (the reasonable rental value on a holdover equals the reserved monthly rent) is not modeled.
- the override in P01 covers only termination clauses tied to assignment, insolvency or financial condition. A lease ending on other grounds (term expiry, an unrelated breach) cannot be expressed, and the code would still grant occupancy.
-/

namespace CaliforniaLaw.CIV.S1954_05

/-- One assignee and premises. -/
structure Case where
  /-- The assignment is a general assignment for the benefit of creditors as defined in Code of
      Civil Procedure 493.010 (decided by that section) (P01). -/
  isGeneralAssignmentForBenefitOfCreditors : Bool := true
  /-- The premises are business premises (P01). -/
  premisesAreBusinessPremises : Bool := true
  /-- The assignor held the premises under a lease (P01). -/
  assignorHoldsUnderLease : Bool := true
  /-- Days after the date of the assignment on which occupancy is asked about (P01). -/
  daysAfterAssignment : Nat := 0
  /-- The assignee paid the monthly rent reserved in the lease when due for the occupancy period
      so far (P01). -/
  monthlyRentPaidWhenDue : Bool := true
  /-- The lease has a clause ending it on assignment, insolvency or the lessee's financial
      condition (P01). Does not change the answer; recorded for completeness. -/
  leaseHasTerminationClauseOnAssignmentOrInsolvency : Bool := false
  deriving DecidableEq, Repr

/-- True if on that day the assignee has the right to occupy the premises under this section
    (up to 90 days after the assignment, on timely monthly rent, despite any lease termination
    clause) (P01). It does NOT cover the rent amount on holdover (P02) or occupancy beyond 90 days. -/
-- "the assignee shall have the right to occupy, for a period of up to 90 days after the date of
-- the assignment, any business premises held under a lease by the assignor upon payment when due
-- of the monthly rental reserved in the lease for the period of such occupancy, notwithstanding
-- any provision in the lease ... for the termination thereof upon the making of the assignment or
-- the insolvency of the lessee or other condition relating to the financial condition of the lessee."
-- Reading: day 90 is included ("up to 90 days"). The termination clause is ignored (notwithstanding).
def assigneeMayOccupy (c : Case) : Bool :=
  c.isGeneralAssignmentForBenefitOfCreditors && c.premisesAreBusinessPremises
    && c.assignorHoldsUnderLease && decide (c.daysAfterAssignment ≤ 90)
    && c.monthlyRentPaidWhenDue

#guard assigneeMayOccupy {}
#guard assigneeMayOccupy { daysAfterAssignment := 89 }
#guard assigneeMayOccupy { daysAfterAssignment := 90 }
#guard !(assigneeMayOccupy { daysAfterAssignment := 91 })
#guard assigneeMayOccupy { leaseHasTerminationClauseOnAssignmentOrInsolvency := true }
#guard !(assigneeMayOccupy { monthlyRentPaidWhenDue := false })
#guard !(assigneeMayOccupy { isGeneralAssignmentForBenefitOfCreditors := false })
#guard !(assigneeMayOccupy { premisesAreBusinessPremises := false })
#guard !(assigneeMayOccupy { assignorHoldsUnderLease := false })

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- day 90 (P01): up to 90 days
#guard (assigneeMayOccupy { daysAfterAssignment := 90 } == true)

-- day 89 (P01): within 90 days
#guard (assigneeMayOccupy { daysAfterAssignment := 89 } == true)

-- day 91 (P01): beyond 90 days
#guard (assigneeMayOccupy { daysAfterAssignment := 91 } == false)

-- day 45 (P01): within period
#guard (assigneeMayOccupy { daysAfterAssignment := 45 } == true)

-- rent not paid (P01): conditioned on paying rent when due
#guard (assigneeMayOccupy { daysAfterAssignment := 45, monthlyRentPaidWhenDue := false } == false)

-- not business premises (P01): business premises only
#guard (assigneeMayOccupy { daysAfterAssignment := 45, premisesAreBusinessPremises := false } == false)

-- not under lease (P01): premises held under lease
#guard (assigneeMayOccupy { daysAfterAssignment := 45, assignorHoldsUnderLease := false } == false)

-- not general assignment (P01): only general assignments
#guard (assigneeMayOccupy { daysAfterAssignment := 45, isGeneralAssignmentForBenefitOfCreditors := false } == false)

-- termination clause (P01): notwithstanding termination clause
#guard (assigneeMayOccupy { daysAfterAssignment := 45, leaseHasTerminationClauseOnAssignmentOrInsolvency := true } == true)

-- clause, day 91 (P01): beyond 90 days
#guard (assigneeMayOccupy { daysAfterAssignment := 91, leaseHasTerminationClauseOnAssignmentOrInsolvency := true } == false)

-- day 90 rent unpaid (P01): rent required
#guard (assigneeMayOccupy { daysAfterAssignment := 90, monthlyRentPaidWhenDue := false } == false)

-- day 1 (P01): within period
#guard (assigneeMayOccupy { daysAfterAssignment := 1 } == true)

end CaliforniaLaw.CIV.S1954_05
