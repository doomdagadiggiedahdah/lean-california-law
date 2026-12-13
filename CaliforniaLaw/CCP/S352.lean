/-!
# Code of Civil Procedure § 352

Status: **passed**

## The law

Stats. 2014, Ch. 144, Sec. 4 (AB 1847, 2013-14 session). In force from 2015-01-01.

**P01** (a) If a person entitled to bring an action, mentioned in Chapter 3 (commencing with Section 335) is, at the time the cause of action accrued either under the age of majority or lacking the legal capacity to make decisions, the time of the disability is not part of the time limited for the commencement of the action.

**P02** (b) This section shall
not apply to an action against a public entity or public employee upon a cause of action for which a claim is required to be presented in accordance with Chapter 1 (commencing with Section 900) or Chapter 2 (commencing with Section 910) of Part 3, or Chapter 3 (commencing with Section 950) of Part 4, of Division 3.6 of Title 1 of the Government Code.

**P03** This subdivision shall not apply to any claim presented to a public entity prior to January 1, 1971.
-/

/-!
## Choices made where the text is open

- P03 ("This subdivision shall not apply to any claim presented ... prior to January 1, 1971") is read as an exception to (b), so pre-1971 claims are not carved out by (b). Please confirm.
- Whether a person "lacks the legal capacity to make decisions" is a court finding; the header treats it as a fact.
-/

namespace CaliforniaLaw.CCP.S352

/-- Facts about a plaintiff's disability when the cause of action accrued. -/
structure Case where
  /-- P01: the action is one mentioned in Chapter 3 (commencing with Section 335) of the Code of Civil Procedure. -/
  actionInChapter3 : Bool := true
  /-- P01: at accrual, the person entitled to sue was under the age of majority. -/
  underAgeOfMajorityAtAccrual : Bool := false
  /-- P01: at accrual, the person lacked the legal capacity to make decisions. -/
  lackedCapacityAtAccrual : Bool := false
  /-- Days from accrual until the disability ended (age of majority reached or capacity regained). -/
  disabilityDays : Nat := 0
  /-- P02: the action is against a public entity or public employee on a cause of action for which a Government Code claim must be presented (Div. 3.6, Title 1, Part 3 Ch. 1 or 2, or Part 4 Ch. 3). -/
  publicEntityClaimRequired : Bool := false
  /-- P03: the claim was presented to the public entity before 1971-01-01. -/
  claimPresentedBefore1971 : Bool := false
  deriving DecidableEq, Repr

/- (a) "is, at the time the cause of action accrued either under the age of majority or lacking the
   legal capacity to make decisions, the time of the disability is not part of the time limited".
   (b) "shall not apply to an action against a public entity or public employee [requiring a claim]".
   P03 "This subdivision shall not apply to any claim presented ... prior to January 1, 1971":
   read as an exception to (b), so pre-1971 claims are not carved out. -/
/-- Number of days of the disability that are NOT counted toward the time limit for commencing the action (P01-P03); 0 if the section gives no tolling. Does NOT compute the filing deadline itself. -/
def excludedDays (c : Case) : Nat :=
  let disabled := c.underAgeOfMajorityAtAccrual || c.lackedCapacityAtAccrual
  let publicCarveOut := c.publicEntityClaimRequired && !c.claimPresentedBefore1971
  if c.actionInChapter3 && disabled && !publicCarveOut then c.disabilityDays else 0

#guard excludedDays ({} : Case) == 0
#guard excludedDays ({ underAgeOfMajorityAtAccrual := true, disabilityDays := 400 } : Case) == 400
#guard excludedDays ({ lackedCapacityAtAccrual := true, disabilityDays := 400 } : Case) == 400
#guard excludedDays ({ underAgeOfMajorityAtAccrual := true, lackedCapacityAtAccrual := true, disabilityDays := 400 } : Case) == 400
#guard excludedDays ({ underAgeOfMajorityAtAccrual := true, disabilityDays := 0 } : Case) == 0
#guard excludedDays ({ underAgeOfMajorityAtAccrual := true, disabilityDays := 400, actionInChapter3 := false } : Case) == 0
#guard excludedDays ({ underAgeOfMajorityAtAccrual := true, disabilityDays := 400, publicEntityClaimRequired := true } : Case) == 0
#guard excludedDays ({ underAgeOfMajorityAtAccrual := true, disabilityDays := 400, publicEntityClaimRequired := true, claimPresentedBefore1971 := true } : Case) == 400
#guard excludedDays ({ disabilityDays := 400 } : Case) == 0
#guard excludedDays ({ lackedCapacityAtAccrual := true, disabilityDays := 1, claimPresentedBefore1971 := true } : Case) == 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no disability (P01): no disability at accrual
#guard (excludedDays {} == 0)

-- minor 6570 days (P01): whole minority excluded, no cap
#guard (excludedDays {underAgeOfMajorityAtAccrual := true, disabilityDays := 6570} == 6570)

-- lacking capacity 400 days (P01): time of disability excluded
#guard (excludedDays {lackedCapacityAtAccrual := true, disabilityDays := 400} == 400)

-- both disabilities (P01): either disability tolls
#guard (excludedDays {underAgeOfMajorityAtAccrual := true, lackedCapacityAtAccrual := true, disabilityDays := 1000} == 1000)

-- days but no disability (P01): neither disability at accrual
#guard (excludedDays {disabilityDays := 1000} == 0)

-- not Chapter 3 (P01): only Chapter 3 actions
#guard (excludedDays {actionInChapter3 := false, underAgeOfMajorityAtAccrual := true, disabilityDays := 1000} == 0)

-- public entity claim required (P02): section does not apply
#guard (excludedDays {publicEntityClaimRequired := true, underAgeOfMajorityAtAccrual := true, disabilityDays := 1000} == 0)

-- public claim before 1971 (P02 P03): subdivision (b) does not apply to pre-1971 claims
#guard (excludedDays {publicEntityClaimRequired := true, claimPresentedBefore1971 := true, underAgeOfMajorityAtAccrual := true, disabilityDays := 1000} == 1000)

-- pre-1971 flag without public claim (P01 P03): no exclusion applies
#guard (excludedDays {claimPresentedBefore1971 := true, underAgeOfMajorityAtAccrual := true, disabilityDays := 1000} == 1000)

-- no two-year cap (P01): this section has no cap
#guard (excludedDays {underAgeOfMajorityAtAccrual := true, disabilityDays := 731} == 731)

-- long incapacity (P01): no cap
#guard (excludedDays {lackedCapacityAtAccrual := true, disabilityDays := 10000} == 10000)

-- public claim incapacity (P02): section does not apply
#guard (excludedDays {publicEntityClaimRequired := true, lackedCapacityAtAccrual := true, disabilityDays := 200} == 0)

-- minor one day (P01): time of disability excluded
#guard (excludedDays {underAgeOfMajorityAtAccrual := true, disabilityDays := 1} == 1)

-- not Chapter 3 and public claim (P01 P02): both bars
#guard (excludedDays {actionInChapter3 := false, publicEntityClaimRequired := true, lackedCapacityAtAccrual := true, disabilityDays := 500} == 0)

end CaliforniaLaw.CCP.S352
