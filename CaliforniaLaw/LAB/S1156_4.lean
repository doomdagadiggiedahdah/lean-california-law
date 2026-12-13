/-!
# Labor Code § 1156.4

Status: **passed**

## The law

Stats. 1975, 3 Ex. Sess., Ch. 1. In force from between 1975-01-01 and 1977-01-01 (exact day not in files).

**P01** Recognizing that agriculture is a seasonal occupation for a majority of agricultural employees, and wishing to provide the fullest scope for employees’ enjoyment of the rights included in this part, the board shall not consider a representation petition or a petition to decertify as timely filed unless the employer’s payroll reflects 50 percent of the peak agricultural employment for such employer for the current calendar year for the payroll period immediately preceding the filing of the petition.

**P02** In this connection, the peak agricultural employment for the prior season shall alone not be a basis for such determination, but rather the board shall estimate peak employment on the basis of acreage and crop statistics which shall be applied uniformly throughout the State of California and upon all other relevant data.
-/

/-!
## Choices made where the text is open

- P01: does "reflects 50 percent" mean at least 50 percent, or exactly 50? I used at least 50 percent, as the header says.
- P01: if the board's estimated peak is 0, the petition is treated as timely; the text does not say.
- P02: the method of estimating peak employment is left to the board; it is an input fact, not a rule.
- Estimated peak employment of zero: whether any petition is timely.
-/

/-!
## Points a checker marked as unclear or missing

- 'reflects 50 percent' is read as at least 50 percent (exactly 50% counts). That is a fair reading.
- when the estimated peak is 0, the code treats any petition as timely. The section does not address this case.
- the P02 constraints on the estimate itself (not the prior season's peak alone, acreage and crop statistics applied uniformly statewide, all other relevant data) cannot be checked. The code takes the board's estimate as given.
-/

namespace CaliforniaLaw.LAB.S1156_4

/-- Facts about a representation or decertification petition (Lab. Code 1156.4). -/
structure Case where
  /-- Number of employees on the employer's payroll for the payroll period immediately preceding the filing of the petition (P01). -/
  payrollEmployees : Nat := 0
  /-- The board's estimate of the employer's peak agricultural employment for the current calendar year, in employees, based on acreage and crop statistics applied uniformly statewide and other relevant data; not the prior season's peak alone (P01-P02). -/
  estimatedPeakEmployment : Nat := 0
  deriving DecidableEq, Repr

/-- Whether the petition (representation or decertification) is timely filed under this section: payroll must reflect at least 50 percent of estimated current-year peak (P01). Does not cover other timeliness rules. -/
-- "the board shall not consider a representation petition or a petition to decertify as timely
-- filed unless the employer's payroll reflects 50 percent of the peak agricultural employment for
-- such employer for the current calendar year for the payroll period immediately preceding the
-- filing of the petition."
-- Reading: "reflects 50 percent" means at least 50 percent (payroll * 100 >= 50 * peak).
def petitionTimely (c : Case) : Bool :=
  decide (50 * c.estimatedPeakEmployment ≤ 100 * c.payrollEmployees)

#guard petitionTimely { payrollEmployees := 50, estimatedPeakEmployment := 100 }
#guard !petitionTimely { payrollEmployees := 49, estimatedPeakEmployment := 100 }
#guard petitionTimely { payrollEmployees := 51, estimatedPeakEmployment := 100 }
#guard petitionTimely { payrollEmployees := 100, estimatedPeakEmployment := 100 }
#guard !petitionTimely { payrollEmployees := 0, estimatedPeakEmployment := 100 }
#guard petitionTimely { payrollEmployees := 1, estimatedPeakEmployment := 2 }
#guard !petitionTimely { payrollEmployees := 1, estimatedPeakEmployment := 3 }
#guard petitionTimely { payrollEmployees := 0, estimatedPeakEmployment := 0 }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- exactly 50 of 100 (P01): payroll reflects 50 percent of peak
#guard (petitionTimely {payrollEmployees := 50, estimatedPeakEmployment := 100} == true)

-- 49 of 100 (P01): below 50 percent
#guard (petitionTimely {payrollEmployees := 49, estimatedPeakEmployment := 100} == false)

-- 51 of 100 (P01): above 50 percent
#guard (petitionTimely {payrollEmployees := 51, estimatedPeakEmployment := 100} == true)

-- 50 of 101 (P01): 50 is under 50.5
#guard (petitionTimely {payrollEmployees := 50, estimatedPeakEmployment := 101} == false)

-- 51 of 101 (P01): 51 is at least 50.5
#guard (petitionTimely {payrollEmployees := 51, estimatedPeakEmployment := 101} == true)

-- 100 of 200 (P01): exactly half
#guard (petitionTimely {payrollEmployees := 100, estimatedPeakEmployment := 200} == true)

-- 99 of 200 (P01): 49.5 percent
#guard (petitionTimely {payrollEmployees := 99, estimatedPeakEmployment := 200} == false)

-- 1 of 3 (P01): 33 percent
#guard (petitionTimely {payrollEmployees := 1, estimatedPeakEmployment := 3} == false)

-- 2 of 3 (P01): 67 percent
#guard (petitionTimely {payrollEmployees := 2, estimatedPeakEmployment := 3} == true)

-- 0 of 1 (P01): 0 percent
#guard (petitionTimely {payrollEmployees := 0, estimatedPeakEmployment := 1} == false)

-- 1 of 1 (P01): 100 percent
#guard (petitionTimely {payrollEmployees := 1, estimatedPeakEmployment := 1} == true)

-- 5 of 10 (P01): exactly half
#guard (petitionTimely {payrollEmployees := 5, estimatedPeakEmployment := 10} == true)

-- 4 of 10 (P01): 40 percent
#guard (petitionTimely {payrollEmployees := 4, estimatedPeakEmployment := 10} == false)

-- 150 of 100 (P01 P02): payroll exceeds the estimated peak
#guard (petitionTimely {payrollEmployees := 150, estimatedPeakEmployment := 100} == true)

end CaliforniaLaw.LAB.S1156_4
