/-!
# Labor Code § 1057

Status: **passed**

## The law

Stats. 1987, Ch. 77, Sec. 2. In force from between 1987-01-01 and 1989-01-01 (exact day not in files).

**P01** Section 1051 shall not apply to any employee of a diversified or nondiversified management company, as defined in Section 80a-5 of Title 15 of the United States Code, and the affiliates thereof, as defined in Sections 80a-2(a)(2) and 80a-2(a)(3) of Title 15 of the United States Code, who is required to be fingerprinted pursuant to federal law.
-/

namespace CaliforniaLaw.LAB.S1057

/-- Facts about an employee and employer (P01). -/
structure Case where
  /-- Whether the employer is a diversified or nondiversified management company as defined in 15 U.S.C. 80a-5 (P01). -/
  employerIsManagementCompany : Bool := false
  /-- Whether the employer is an affiliate, as defined in 15 U.S.C. 80a-2(a)(2) or (a)(3), of such a management company (P01). -/
  employerIsAffiliate : Bool := false
  /-- Whether the employee is required to be fingerprinted pursuant to federal law (P01). -/
  fingerprintRequiredByFederalLaw : Bool := false
  deriving DecidableEq, Repr

/-- Whether Section 1051 applies to this employee. False means the exemption of this section removes it. Does not say what Section 1051 otherwise requires. -/
-- "Section 1051 shall not apply to any employee of a diversified or nondiversified management
-- company ... and the affiliates thereof ... who is required to be fingerprinted pursuant to
-- federal law." Exempt when employer is a management company OR an affiliate, AND the employee
-- is federally required to be fingerprinted.
def section1051Applies (c : Case) : Bool :=
  !((c.employerIsManagementCompany || c.employerIsAffiliate) && c.fingerprintRequiredByFederalLaw)

#guard section1051Applies { employerIsManagementCompany := true, fingerprintRequiredByFederalLaw := true } = false
#guard section1051Applies { employerIsAffiliate := true, fingerprintRequiredByFederalLaw := true } = false
#guard section1051Applies { employerIsManagementCompany := true, employerIsAffiliate := true, fingerprintRequiredByFederalLaw := true } = false
#guard section1051Applies { employerIsManagementCompany := true, fingerprintRequiredByFederalLaw := false } = true
#guard section1051Applies { employerIsAffiliate := true, fingerprintRequiredByFederalLaw := false } = true
#guard section1051Applies { fingerprintRequiredByFederalLaw := true } = true
#guard section1051Applies { } = true
#guard section1051Applies { employerIsManagementCompany := true } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- management company employee, fingerprinted (P01): exempt
#guard (section1051Applies {employerIsManagementCompany := true, fingerprintRequiredByFederalLaw := true} == false)

-- affiliate employee, fingerprinted (P01): affiliates included
#guard (section1051Applies {employerIsAffiliate := true, fingerprintRequiredByFederalLaw := true} == false)

-- both, fingerprinted (P01): exempt
#guard (section1051Applies {employerIsManagementCompany := true, employerIsAffiliate := true, fingerprintRequiredByFederalLaw := true} == false)

-- management company, not fingerprinted (P01): must be required to be fingerprinted under federal law
#guard (section1051Applies {employerIsManagementCompany := true, fingerprintRequiredByFederalLaw := false} == true)

-- affiliate, not fingerprinted (P01): fingerprint requirement missing
#guard (section1051Applies {employerIsAffiliate := true} == true)

-- both, not fingerprinted (P01): fingerprint requirement missing
#guard (section1051Applies {employerIsManagementCompany := true, employerIsAffiliate := true} == true)

-- other employer, fingerprinted (P01): employer not a management company or affiliate
#guard (section1051Applies {fingerprintRequiredByFederalLaw := true} == true)

-- other employer, not fingerprinted (P01): no exemption
#guard (section1051Applies {} == true)

-- explicit all false (P01): no exemption
#guard (section1051Applies {employerIsManagementCompany := false, employerIsAffiliate := false, fingerprintRequiredByFederalLaw := false} == true)

-- negated form, management company fingerprinted (P01): exempt
#guard ((!section1051Applies {employerIsManagementCompany := true, employerIsAffiliate := false, fingerprintRequiredByFederalLaw := true}) == true)

-- decide form, affiliate fingerprinted (P01): exempt
#guard (decide (section1051Applies {employerIsAffiliate := true, employerIsManagementCompany := false, fingerprintRequiredByFederalLaw := true} = false))

-- decide form, other employer fingerprinted (P01): not exempt
#guard (decide (section1051Applies {employerIsManagementCompany := false, employerIsAffiliate := false, fingerprintRequiredByFederalLaw := true} = true))

end CaliforniaLaw.LAB.S1057
