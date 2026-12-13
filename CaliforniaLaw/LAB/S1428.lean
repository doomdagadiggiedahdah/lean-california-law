/-!
# Labor Code § 1428

Status: **passed**

## The law

Stats. 2019, Ch. 24, Sec. 28 (SB 83, 2019-20 session). In force from 2019-06-27.

**P01** An employer shall not conduct any janitorial business without complying with the registration requirements of this part.

**P02** The commissioner may revoke a registration if the commissioner finds an employer to be out of compliance with any requirement of this part or to have failed to satisfy any of the conditions of Section 1429.
-/

/-!
## Points a checker marked as unclear or missing

- P02 revocation presupposes a registration exists; the code requires holdsRegistration, which is a fair reading of 'revoke a registration'.
- P02 is triggered by the commissioner's finding; the fields outOfComplianceWithPart and failedSection1429Condition are documented as the commissioner's findings, so the code models the finding, not the bare fact. Fair reading.
- P02 is discretionary ('may'); mayRevoke models only the power to revoke, not whether revocation actually happens. That is correct, but the facts cannot express the commissioner's choice.
-/

namespace CaliforniaLaw.LAB.S1428

/-- Facts about an employer's janitorial registration (LAB 1428). -/
structure Case where
  /-- The employer conducts janitorial business (P01). -/
  conductsJanitorialBusiness : Bool := false
  /-- The employer complies with the registration requirements of this part (P01). -/
  compliesWithRegistration : Bool := false
  /-- The employer currently holds a registration that could be revoked (P02). -/
  holdsRegistration : Bool := false
  /-- The commissioner finds the employer out of compliance with any requirement of this part (P02). -/
  outOfComplianceWithPart : Bool := false
  /-- The commissioner finds the employer failed to satisfy any of the conditions of Section 1429 (P02). -/
  failedSection1429Condition : Bool := false
  deriving DecidableEq, Repr

/-- Whether the employer is in violation of the bar on conducting janitorial business without complying with registration requirements (P01). Does NOT cover penalties. -/
-- "An employer shall not conduct any janitorial business without complying with the
-- registration requirements of this part."
def violatesRegistrationBar (c : Case) : Bool :=
  c.conductsJanitorialBusiness && !c.compliesWithRegistration

/-- Whether the commissioner has the power to revoke the registration (P02): the employer holds a registration and the commissioner finds it out of compliance or failing a Section 1429 condition. Does NOT cover whether the commissioner chooses to. -/
-- "The commissioner may revoke a registration if the commissioner finds an employer to be out
-- of compliance with any requirement of this part or to have failed to satisfy any of the
-- conditions of Section 1429."
def mayRevoke (c : Case) : Bool :=
  c.holdsRegistration && (c.outOfComplianceWithPart || c.failedSection1429Condition)

#guard violatesRegistrationBar { conductsJanitorialBusiness := true } == true
#guard violatesRegistrationBar { conductsJanitorialBusiness := true, compliesWithRegistration := true } == false
#guard violatesRegistrationBar { compliesWithRegistration := false } == false
#guard violatesRegistrationBar { compliesWithRegistration := true } == false
#guard mayRevoke { holdsRegistration := true, outOfComplianceWithPart := true } == true
#guard mayRevoke { holdsRegistration := true, failedSection1429Condition := true } == true
#guard mayRevoke { holdsRegistration := true } == false
#guard mayRevoke { outOfComplianceWithPart := true, failedSection1429Condition := true } == false
#guard mayRevoke { holdsRegistration := true, outOfComplianceWithPart := true, failedSection1429Condition := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- conducts business, not complying: violation (P01): P01 bar
#guard (violatesRegistrationBar {conductsJanitorialBusiness := true, compliesWithRegistration := false} == true)

-- conducts business, complying: no violation (P01): complies with registration
#guard (violatesRegistrationBar {conductsJanitorialBusiness := true, compliesWithRegistration := true} == false)

-- no business, not complying: no violation (P01): bar applies only to conducting business
#guard (violatesRegistrationBar {conductsJanitorialBusiness := false, compliesWithRegistration := false} == false)

-- no business, complying: no violation (P01): nothing conducted
#guard (violatesRegistrationBar {compliesWithRegistration := true} == false)

-- holds reg, out of compliance: may revoke (P02): P02 first ground
#guard (mayRevoke {holdsRegistration := true, outOfComplianceWithPart := true} == true)

-- holds reg, failed 1429: may revoke (P02): P02 second ground
#guard (mayRevoke {holdsRegistration := true, failedSection1429Condition := true} == true)

-- holds reg, both grounds: may revoke (P02): either ground suffices
#guard (mayRevoke {holdsRegistration := true, outOfComplianceWithPart := true, failedSection1429Condition := true} == true)

-- holds reg, no grounds: cannot revoke (P02): needs a finding
#guard (mayRevoke {holdsRegistration := true} == false)

-- no registration, grounds found: cannot revoke (P02): nothing to revoke
#guard (mayRevoke {holdsRegistration := false, outOfComplianceWithPart := true, failedSection1429Condition := true} == false)

-- conducting business while registered and compliant with a 1429 finding (P01 P02): 1429 failure alone is a ground
#guard (mayRevoke {conductsJanitorialBusiness := true, compliesWithRegistration := true, holdsRegistration := true, failedSection1429Condition := true} == true)

-- registered, compliant, no findings: no violation and no revoke (P01 P02): nothing wrong
#guard (violatesRegistrationBar {conductsJanitorialBusiness := true, compliesWithRegistration := true, holdsRegistration := true} == false && mayRevoke {conductsJanitorialBusiness := true, compliesWithRegistration := true, holdsRegistration := true} == false)

-- nothing set (P01 P02): no facts
#guard (violatesRegistrationBar {} == false && mayRevoke {} == false)

end CaliforniaLaw.LAB.S1428
