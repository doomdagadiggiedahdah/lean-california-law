/-!
# Labor Code § 2803.4

Status: **passed**

## The law

Stats. 1994, Ch. 147, Sec. 16 (AB 2377, 1993-94 session). In force from 1994-07-11.

**P01** (a) Any employer providing health benefits under the Employee Retirement Income Security Act of 1974 (29 U.S.C.

**P02** Sec. 1001, et seq.) shall not provide an exception for other coverage where the other coverage is entitlement to Medi-Cal benefits under Chapter 7 (commencing with Section 14000) or Chapter 8 (commencing with Section 14200) of Part 3 of Division 9 of the Welfare and Institutions Code, or medicaid benefits under Subchapter 19 (commencing with Section 1396) of Chapter 7 of Title 42 of the United States Code.

**P03** Any employer providing health benefits under the Employee Retirement Income Security Act of 1974 shall not provide an exception for the Medi-Cal or medicaid benefits.

**P04** (b) Any employer providing health benefits under the Employee Retirement Income Security Act of 1974 shall not provide that the benefits payable are subject to reduction if the individual insured has entitlement to Medi-Cal or medicaid benefits.

**P05** (c) Any employer providing health benefits under the Employee Retirement Income Security Act of 1974 shall not provide an exception for enrollment for benefits because of an applicant’s entitlement to Medi-Cal benefits under Chapter 7 (commencing with Section 14000) or Chapter 8 (commencing with Section 14200) of Part 3 of Division 9 of the Welfare and Institutions Code, or medicaid benefits under Subchapter 19 (commencing with Section 1396) of Chapter 7 of Title 42 of the United States Code.

**P06** (d) The State Department of Health Services shall consider health benefits available under the Employee Retirement Income Security Act of 1974 in determining legal liability of any third party for medical expenses incurred by a Medi-Cal or medicaid recipient under Section 14124.90 of the Welfare and Institutions Code and Subchapter 19 (commencing with Section 1396) of Chapter 7 of Title 42 of the United States Code.
-/

/-!
## Points a checker marked as unclear or missing

- P06, the Department of Health Services' duty to consider ERISA benefits in third-party liability, is not modeled.
-/

namespace CaliforniaLaw.LAB.S2803_4

/-- Kind of plan provision. -/
inductive Provision where
  /-- An exception to coverage for other coverage (P01-P03). -/
  | otherCoverageException
  /-- A provision reducing benefits payable (P04). -/
  | benefitReduction
  /-- An exception for enrollment because of the applicant's entitlement (P05). -/
  | enrollmentException
  /-- Any other provision. -/
  | other
  deriving DecidableEq, Repr

/-- A plan provision. -/
structure Case where
  /-- The employer provides health benefits under ERISA (P01). -/
  erisaHealthBenefits : Bool := false
  /-- Kind of provision at issue. -/
  provision : Provision := Provision.other
  /-- The other coverage / entitlement is to Medi-Cal benefits (W&I Code Ch. 7 or 8, Part 3, Div. 9) or medicaid benefits (42 USC Subch. 19) (P02, P04, P05). -/
  basedOnMediCalOrMedicaid : Bool := false
  deriving DecidableEq, Repr

/-- Whether the employer is prohibited from including this provision in the plan (P01-P05). Does NOT cover the Department of Health Services duty in subdivision (d). -/
/- (a) "Any employer providing health benefits under [ERISA] shall not provide an exception for
   other coverage where the other coverage is entitlement to Medi-Cal benefits ... or medicaid
   benefits ..."
   (b) "... shall not provide that the benefits payable are subject to reduction if the
   individual insured has entitlement to Medi-Cal or medicaid benefits."
   (c) "... shall not provide an exception for enrollment for benefits because of an
   applicant's entitlement to Medi-Cal benefits ... or medicaid benefits ..." -/
def provisionProhibited (c : Case) : Bool :=
  c.erisaHealthBenefits && c.basedOnMediCalOrMedicaid &&
    (match c.provision with
     | Provision.otherCoverageException => true
     | Provision.benefitReduction => true
     | Provision.enrollmentException => true
     | Provision.other => false)

-- Tests
#guard provisionProhibited ({ erisaHealthBenefits := true, provision := Provision.otherCoverageException, basedOnMediCalOrMedicaid := true } : Case) == true
#guard provisionProhibited ({ erisaHealthBenefits := true, provision := Provision.benefitReduction, basedOnMediCalOrMedicaid := true } : Case) == true
#guard provisionProhibited ({ erisaHealthBenefits := true, provision := Provision.enrollmentException, basedOnMediCalOrMedicaid := true } : Case) == true
#guard provisionProhibited ({ erisaHealthBenefits := true, provision := Provision.other, basedOnMediCalOrMedicaid := true } : Case) == false
#guard provisionProhibited ({ erisaHealthBenefits := false, provision := Provision.benefitReduction, basedOnMediCalOrMedicaid := true } : Case) == false
#guard provisionProhibited ({ erisaHealthBenefits := true, provision := Provision.otherCoverageException, basedOnMediCalOrMedicaid := false } : Case) == false
#guard provisionProhibited ({ erisaHealthBenefits := true, provision := Provision.enrollmentException, basedOnMediCalOrMedicaid := false } : Case) == false
#guard provisionProhibited ({} : Case) == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- ERISA other-coverage exception for Medi-Cal (P01 P02 P03): shall not provide exception for Medi-Cal coverage
#guard (provisionProhibited {erisaHealthBenefits := true, provision := Provision.otherCoverageException, basedOnMediCalOrMedicaid := true} == true)

-- ERISA benefit reduction for Medi-Cal (P04): no reduction for Medi-Cal entitlement
#guard (provisionProhibited {erisaHealthBenefits := true, provision := Provision.benefitReduction, basedOnMediCalOrMedicaid := true} == true)

-- ERISA enrollment exception for Medi-Cal (P05): no enrollment exception
#guard (provisionProhibited {erisaHealthBenefits := true, provision := Provision.enrollmentException, basedOnMediCalOrMedicaid := true} == true)

-- non-ERISA other-coverage exception (P01): applies only to ERISA employers
#guard (provisionProhibited {erisaHealthBenefits := false, provision := Provision.otherCoverageException, basedOnMediCalOrMedicaid := true} == false)

-- non-ERISA reduction (P04): ERISA only
#guard (provisionProhibited {erisaHealthBenefits := false, provision := Provision.benefitReduction, basedOnMediCalOrMedicaid := true} == false)

-- non-ERISA enrollment exception (P05): ERISA only
#guard (provisionProhibited {erisaHealthBenefits := false, provision := Provision.enrollmentException, basedOnMediCalOrMedicaid := true} == false)

-- other-coverage exception not Medi-Cal (P02): only Medi-Cal/medicaid coverage
#guard (provisionProhibited {erisaHealthBenefits := true, provision := Provision.otherCoverageException, basedOnMediCalOrMedicaid := false} == false)

-- reduction not Medi-Cal (P04): only Medi-Cal/medicaid entitlement
#guard (provisionProhibited {erisaHealthBenefits := true, provision := Provision.benefitReduction, basedOnMediCalOrMedicaid := false} == false)

-- enrollment exception not Medi-Cal (P05): only Medi-Cal/medicaid entitlement
#guard (provisionProhibited {erisaHealthBenefits := true, provision := Provision.enrollmentException, basedOnMediCalOrMedicaid := false} == false)

-- other provision, Medi-Cal, ERISA (P01-P05): not a listed provision
#guard (provisionProhibited {erisaHealthBenefits := true, provision := Provision.other, basedOnMediCalOrMedicaid := true} == false)

-- all defaults (P01-P05): nothing applies
#guard (provisionProhibited {} == false)

-- other provision, non-ERISA (P01): nothing applies
#guard (provisionProhibited {erisaHealthBenefits := false, provision := Provision.other, basedOnMediCalOrMedicaid := false} == false)

end CaliforniaLaw.LAB.S2803_4
