/-!
# Labor Code § 226.1

Status: **passed**

## The law

Stats. 2012, Ch. 844, Sec. 2 (AB 1744, 2011-12 session). In force from 2013-01-01.

**P01** The requirements of item (9) of subdivision (a) of Section 226, with respect to a temporary services employer, do not apply to a security services company that is licensed by the Department of Consumer Affairs and that solely provides security services.
-/

/-!
## Choices made where the text is open

- Does "solely provides security services" mean the company's whole business, or only the services it supplies as a temporary services employer? I used the header flag as given.
-/

/-!
## Points a checker marked as unclear or missing

- exemptFromItem9 also requires isTemporaryServicesEmployer. P01 removes item (9) requirements only 'with respect to a temporary services employer'; a company that is not a temporary services employer has nothing to be exempted from under this section. The docstring says false means only 'no exemption from this section', so this is a fair reading.
- the model gives no output on which other item (9) or Section 226(a) requirements still apply. That is out of scope by design and does not change the exemption answer.
-/

namespace CaliforniaLaw.LAB.S226_1

/-- An employer asking whether item (9) of Labor Code 226(a) applies to it (P01). -/
structure Case where
  /-- The employer is a temporary services employer (P01). -/
  isTemporaryServicesEmployer : Bool := false
  /-- The employer is a security services company (P01). -/
  isSecurityServicesCompany : Bool := false
  /-- The company is licensed by the Department of Consumer Affairs (P01). -/
  licensedByDCA : Bool := false
  /-- The company solely provides security services (P01). -/
  solelySecurityServices : Bool := false
  deriving DecidableEq, Repr

/-- True if this section removes the requirements of item (9) of Section 226(a) from the employer, with respect to it as a temporary services employer (P01). False means this section gives no exemption; it does NOT say whether item (9) otherwise applies. -/
-- "The requirements of item (9) of subdivision (a) of Section 226, with respect to a temporary services employer, do not apply to a security services company that is licensed by the Department of Consumer Affairs and that solely provides security services."
-- The "and" joins both licensing and sole-provision; all four facts are required.
def exemptFromItem9 (c : Case) : Bool :=
  c.isTemporaryServicesEmployer && c.isSecurityServicesCompany && c.licensedByDCA && c.solelySecurityServices

#guard exemptFromItem9 { isTemporaryServicesEmployer := true, isSecurityServicesCompany := true, licensedByDCA := true, solelySecurityServices := true } == true
#guard exemptFromItem9 { isTemporaryServicesEmployer := true, isSecurityServicesCompany := true, licensedByDCA := false, solelySecurityServices := true } == false
#guard exemptFromItem9 { isTemporaryServicesEmployer := true, isSecurityServicesCompany := true, licensedByDCA := true, solelySecurityServices := false } == false
#guard exemptFromItem9 { isTemporaryServicesEmployer := true, isSecurityServicesCompany := false, licensedByDCA := true, solelySecurityServices := true } == false
#guard exemptFromItem9 { isTemporaryServicesEmployer := false, isSecurityServicesCompany := true, licensedByDCA := true, solelySecurityServices := true } == false
#guard exemptFromItem9 {} == false
#guard exemptFromItem9 { isTemporaryServicesEmployer := true } == false
#guard exemptFromItem9 { licensedByDCA := true, solelySecurityServices := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all four facts true (P01): licensed security company solely providing security services
#guard (exemptFromItem9 {isTemporaryServicesEmployer := true, isSecurityServicesCompany := true, licensedByDCA := true, solelySecurityServices := true} == true)

-- not licensed (P01): must be licensed by DCA
#guard (exemptFromItem9 {isTemporaryServicesEmployer := true, isSecurityServicesCompany := true, licensedByDCA := false, solelySecurityServices := true} == false)

-- not solely security (P01): must solely provide security services
#guard (exemptFromItem9 {isTemporaryServicesEmployer := true, isSecurityServicesCompany := true, licensedByDCA := true, solelySecurityServices := false} == false)

-- not a security services company (P01): must be a security services company
#guard (exemptFromItem9 {isTemporaryServicesEmployer := true, isSecurityServicesCompany := false, licensedByDCA := true, solelySecurityServices := true} == false)

-- not a temporary services employer (P01): exemption is only of requirements with respect to a temporary services employer
#guard (exemptFromItem9 {isTemporaryServicesEmployer := false, isSecurityServicesCompany := true, licensedByDCA := true, solelySecurityServices := true} == false)

-- nothing true (P01): no condition met
#guard (exemptFromItem9 {} == false)

-- temp employer only (P01): not a security company
#guard (exemptFromItem9 {isTemporaryServicesEmployer := true} == false)

-- temp security company, neither licensed nor solely (P01): two conditions missing
#guard (exemptFromItem9 {isTemporaryServicesEmployer := true, isSecurityServicesCompany := true} == false)

-- licensed and solely, temp, but not security company (P01): must be a security services company
#guard (exemptFromItem9 {isTemporaryServicesEmployer := true, licensedByDCA := true, solelySecurityServices := true} == false)

-- security company licensed, not temp, not solely (P01): missing conditions
#guard (exemptFromItem9 {isSecurityServicesCompany := true, licensedByDCA := true} == false)

-- unlicensed, not solely, temp security (P01): missing license and sole-service
#guard (exemptFromItem9 {isTemporaryServicesEmployer := true, isSecurityServicesCompany := true, solelySecurityServices := false, licensedByDCA := false} == false)

-- temp security licensed solely, check again (P01): all conditions met
#guard (exemptFromItem9 {solelySecurityServices := true, licensedByDCA := true, isSecurityServicesCompany := true, isTemporaryServicesEmployer := true} == true)

end CaliforniaLaw.LAB.S226_1
