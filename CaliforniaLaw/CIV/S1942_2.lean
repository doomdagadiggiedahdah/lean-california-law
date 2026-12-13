/-!
# Civil Code § 1942.2

Status: **passed**

## The law

Stats. 2014, Ch. 913, Sec. 6 (AB 2747, 2013-14 session). In force from 2015-01-01.

**P01** A tenant who has made a payment to a utility pursuant to Section 777, 777.1, 10009, 10009.1, 12822, 12822.1, 16481, or 16481.1 of the Public Utilities Code, or to a district pursuant to Section 60371 of the Government Code, may deduct the payment from the rent as provided in that section.
-/

/-!
## Choices made where the text is open

- "As provided in that section" may mean the cited section must also allow the deduction; I require citedSectionAllowsDeduction, so this section adds no right beyond the cited section.
-/

/-!
## Points a checker marked as unclear or missing

- 'as provided in that section' is modeled as an extra Boolean (citedSectionAllowsDeduction, default true) that defers to the cited section. That is a fair reading.
- The amount and procedure of the deduction are set by the cited sections and are not modeled.
-/

namespace CaliforniaLaw.CIV.S1942_2

/-- Facts about a payment made by a person toward a utility or district. -/
structure Case where
  /-- The person who made the payment is a tenant. P01 -/
  isTenant : Bool := false
  /-- The payment was made to a utility pursuant to Public Utilities Code Section 777, 777.1, 10009, 10009.1, 12822, 12822.1, 16481, or 16481.1. P01 -/
  paidUtilityUnderListedPUCSection : Bool := false
  /-- The payment was made to a district pursuant to Government Code Section 60371. P01 -/
  paidDistrictUnderGov60371 : Bool := false
  /-- The cited section itself allows the deduction as the tenant did it (yes/no; decided by that other section, not by this one). P01 -/
  citedSectionAllowsDeduction : Bool := true
  deriving DecidableEq, Repr

/-- True if the tenant may deduct the payment from the rent under this section. Does NOT give the amount or procedure, which are "as provided in that section". -/
-- "A tenant who has made a payment to a utility pursuant to Section 777, ... of the Public
-- Utilities Code, or to a district pursuant to Section 60371 of the Government Code, may
-- deduct the payment from the rent as provided in that section."
-- Reading: either kind of payment qualifies; the deduction must also be allowed by the
-- cited section.
def mayDeductFromRent (c : Case) : Bool :=
  c.isTenant && (c.paidUtilityUnderListedPUCSection || c.paidDistrictUnderGov60371) &&
    c.citedSectionAllowsDeduction

#guard mayDeductFromRent { isTenant := true, paidUtilityUnderListedPUCSection := true }
#guard mayDeductFromRent { isTenant := true, paidDistrictUnderGov60371 := true }
#guard mayDeductFromRent { isTenant := true, paidUtilityUnderListedPUCSection := true, paidDistrictUnderGov60371 := true }
#guard !mayDeductFromRent { isTenant := false, paidUtilityUnderListedPUCSection := true }
#guard !mayDeductFromRent { isTenant := true }
#guard !mayDeductFromRent { isTenant := true, paidUtilityUnderListedPUCSection := true, citedSectionAllowsDeduction := false }
#guard !mayDeductFromRent { isTenant := true, paidDistrictUnderGov60371 := true, citedSectionAllowsDeduction := false }
#guard !mayDeductFromRent {}

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- tenant paid utility under listed section (P01): tenant may deduct as provided
#guard (mayDeductFromRent {isTenant := true, paidUtilityUnderListedPUCSection := true} == true)

-- tenant paid district under Gov 60371 (P01): district payment also covered
#guard (mayDeductFromRent {isTenant := true, paidDistrictUnderGov60371 := true} == true)

-- tenant paid both (P01): either suffices
#guard (mayDeductFromRent {isTenant := true, paidUtilityUnderListedPUCSection := true, paidDistrictUnderGov60371 := true} == true)

-- non-tenant paid utility (P01): only a tenant
#guard (mayDeductFromRent {isTenant := false, paidUtilityUnderListedPUCSection := true} == false)

-- non-tenant paid district (P01): only a tenant
#guard (mayDeductFromRent {isTenant := false, paidDistrictUnderGov60371 := true} == false)

-- tenant, no qualifying payment (P01): payment must be under listed sections
#guard (mayDeductFromRent {isTenant := true} == false)

-- tenant utility, cited section disallows (P01): deduction only as provided in that section
#guard (mayDeductFromRent {isTenant := true, paidUtilityUnderListedPUCSection := true, citedSectionAllowsDeduction := false} == false)

-- tenant district, cited section disallows (P01): deduction only as provided in that section
#guard (mayDeductFromRent {isTenant := true, paidDistrictUnderGov60371 := true, citedSectionAllowsDeduction := false} == false)

-- all defaults (P01): not tenant, no payment
#guard (mayDeductFromRent {} == false)

-- tenant, no payment, cited disallows (P01): no payment
#guard (mayDeductFromRent {isTenant := true, citedSectionAllowsDeduction := false} == false)

-- non-tenant both payments (P01): only a tenant
#guard (mayDeductFromRent {paidUtilityUnderListedPUCSection := true, paidDistrictUnderGov60371 := true} == false)

-- tenant utility, cited allows explicit (P01): all conditions met
#guard (mayDeductFromRent {isTenant := true, paidUtilityUnderListedPUCSection := true, citedSectionAllowsDeduction := true} == true)

end CaliforniaLaw.CIV.S1942_2
