/-!
# Labor Code § 1034

Status: **passed**

## The law

Stats. 2019, Ch. 720, Sec. 4 (SB 142, 2019-20 session). In force from 2020-01-01.

**P01** (a) An employer shall develop and implement a policy regarding lactation accommodation that includes the following:

**P02** (1) A statement about an employee’s right to request lactation accommodation.

**P03** (2) The process by which the employee makes the request described in paragraph (1).

**P04** (3) An employer’s obligation to respond to the request described in paragraph (1) as outlined in subdivision (d).

**P05** (4) A statement about an employee’s right to file a complaint with the Labor Commissioner for any
violation of a right under this chapter.

**P06** (b) The employer shall include the policy described in subdivision (a) in an employee handbook or set of policies that the employer makes available to employees.

**P07** (c) The employer shall distribute the policy described in subdivision (a) to new employees upon hiring and when an employee makes an inquiry about or requests parental leave.

**P08** (d) If an employer cannot provide break time or a location that complies with the policy described in subdivision (a), the employer shall provide a written response to the employee.
-/

/-!
## Choices made where the text is open

- (c) "upon hiring and when an employee makes an inquiry about or requests parental leave": I read this as two duties. The new-hire duty is always required. The inquiry duty is required only when an employee inquired or requested. Please confirm.
- "Inquiry about or requests parental leave" is read as one trigger: an inquiry about parental leave, or a request for it.
- (d) gives no deadline for the written response, and it does not say what "cannot" means (cost, space, other limits). I take the header facts as given.
- The header has no field for whether the policy was implemented as well as developed. "Implement" is covered only by the single policyDeveloped fact.
- An employer with no new hires (distributedToNewHires false only because there was nobody to give it to): whether the distribution duty counts as met.
-/

/-!
## Points a checker marked as unclear or missing

- there is no field for whether the P08 response was actually written, as opposed to oral, or whether it was given at all.
-/

namespace CaliforniaLaw.LAB.S1034

/-- Facts about an employer's lactation accommodation policy. -/
structure Case where
  /-- The employer developed and implemented a lactation accommodation policy (P01). -/
  policyDeveloped : Bool := false
  /-- The policy states the employee's right to request lactation accommodation (P02). -/
  statesRightToRequest : Bool := false
  /-- The policy states the process for making the request (P03). -/
  statesRequestProcess : Bool := false
  /-- The policy states the employer's obligation to respond per subdivision (d) (P04). -/
  statesResponseObligation : Bool := false
  /-- The policy states the right to complain to the Labor Commissioner (P05). -/
  statesComplaintRight : Bool := false
  /-- The policy is in an employee handbook or set of policies made available to employees (P06). -/
  includedInHandbookOrPolicies : Bool := false
  /-- The policy was distributed to new employees upon hiring (P07). -/
  distributedToNewHires : Bool := false
  /-- An employee made an inquiry about or requested parental leave (P07). -/
  employeeInquiredAboutParentalLeave : Bool := false
  /-- The policy was distributed to that employee when they inquired or requested (P07). -/
  distributedOnParentalLeaveInquiry : Bool := false
  /-- The employer CAN provide break time that complies with the policy (P08). Independent of the location field. -/
  canProvideCompliantBreakTime : Bool := true
  /-- The employer CAN provide a location that complies with the policy (P08). Independent of the break time field. -/
  canProvideCompliantLocation : Bool := true
  deriving DecidableEq, Repr

/-- Whether the employer satisfies the policy duties of (a)-(c) (P01-P07). Does NOT cover penalties. -/
-- (a) "An employer shall develop and implement a policy ... that includes the following:" (1) right to request, (2) process, (3) obligation to respond per (d), (4) right to complain to the Labor Commissioner.
-- (b) "shall include the policy ... in an employee handbook or set of policies that the employer makes available to employees."
-- (c) "shall distribute the policy ... to new employees upon hiring and when an employee makes an inquiry about or requests parental leave."
-- Reading: the "and" in (c) gives two duties; the second is owed only if an employee made an inquiry or request. The new-hire duty is always required.
def policyDutiesMet (c : Case) : Bool :=
  c.policyDeveloped
  && c.statesRightToRequest
  && c.statesRequestProcess
  && c.statesResponseObligation
  && c.statesComplaintRight
  && c.includedInHandbookOrPolicies
  && c.distributedToNewHires
  && (!c.employeeInquiredAboutParentalLeave || c.distributedOnParentalLeaveInquiry)

/-- Whether the employer must give the employee a written response (P08): true when it cannot provide compliant break time, or cannot provide a compliant location (either one lacking suffices). -/
-- (d) "If an employer cannot provide break time or a location that complies with the policy ..., the employer shall provide a written response to the employee."
-- Reading: "cannot provide break time or a location" is met if either is lacking.
def writtenResponseRequired (c : Case) : Bool :=
  !c.canProvideCompliantBreakTime || !c.canProvideCompliantLocation

def fullCase : Case :=
  { policyDeveloped := true, statesRightToRequest := true, statesRequestProcess := true,
    statesResponseObligation := true, statesComplaintRight := true,
    includedInHandbookOrPolicies := true, distributedToNewHires := true }

#guard policyDutiesMet fullCase = true
#guard policyDutiesMet {} = false
#guard policyDutiesMet { fullCase with policyDeveloped := false } = false
#guard policyDutiesMet { fullCase with statesRightToRequest := false } = false
#guard policyDutiesMet { fullCase with statesRequestProcess := false } = false
#guard policyDutiesMet { fullCase with statesResponseObligation := false } = false
#guard policyDutiesMet { fullCase with statesComplaintRight := false } = false
#guard policyDutiesMet { fullCase with includedInHandbookOrPolicies := false } = false
#guard policyDutiesMet { fullCase with distributedToNewHires := false } = false
#guard policyDutiesMet { fullCase with employeeInquiredAboutParentalLeave := true } = false
#guard policyDutiesMet { fullCase with employeeInquiredAboutParentalLeave := true, distributedOnParentalLeaveInquiry := true } = true
#guard writtenResponseRequired {} = false
#guard writtenResponseRequired { canProvideCompliantBreakTime := false } = true
#guard writtenResponseRequired { canProvideCompliantLocation := false } = true
#guard writtenResponseRequired { canProvideCompliantBreakTime := false, canProvideCompliantLocation := false } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all duties met, no parental leave inquiry (P01 P02 P03 P04 P05 P06 P07): every element present
#guard (policyDutiesMet {policyDeveloped := true, statesRightToRequest := true, statesRequestProcess := true, statesResponseObligation := true, statesComplaintRight := true, includedInHandbookOrPolicies := true, distributedToNewHires := true} == true)

-- no policy developed (P01): (a)
#guard (policyDutiesMet {policyDeveloped := false, statesRightToRequest := true, statesRequestProcess := true, statesResponseObligation := true, statesComplaintRight := true, includedInHandbookOrPolicies := true, distributedToNewHires := true} == false)

-- missing right to request statement (P02): (a)(1)
#guard (policyDutiesMet {policyDeveloped := true, statesRightToRequest := false, statesRequestProcess := true, statesResponseObligation := true, statesComplaintRight := true, includedInHandbookOrPolicies := true, distributedToNewHires := true} == false)

-- missing request process (P03): (a)(2)
#guard (policyDutiesMet {policyDeveloped := true, statesRightToRequest := true, statesRequestProcess := false, statesResponseObligation := true, statesComplaintRight := true, includedInHandbookOrPolicies := true, distributedToNewHires := true} == false)

-- missing response obligation (P04): (a)(3)
#guard (policyDutiesMet {policyDeveloped := true, statesRightToRequest := true, statesRequestProcess := true, statesResponseObligation := false, statesComplaintRight := true, includedInHandbookOrPolicies := true, distributedToNewHires := true} == false)

-- missing complaint right (P05): (a)(4)
#guard (policyDutiesMet {policyDeveloped := true, statesRightToRequest := true, statesRequestProcess := true, statesResponseObligation := true, statesComplaintRight := false, includedInHandbookOrPolicies := true, distributedToNewHires := true} == false)

-- not in handbook (P06): (b)
#guard (policyDutiesMet {policyDeveloped := true, statesRightToRequest := true, statesRequestProcess := true, statesResponseObligation := true, statesComplaintRight := true, includedInHandbookOrPolicies := false, distributedToNewHires := true} == false)

-- not given to new hires (P07): (c) upon hiring
#guard (policyDutiesMet {policyDeveloped := true, statesRightToRequest := true, statesRequestProcess := true, statesResponseObligation := true, statesComplaintRight := true, includedInHandbookOrPolicies := true, distributedToNewHires := false} == false)

-- parental leave inquiry, policy given (P07): (c) met
#guard (policyDutiesMet {policyDeveloped := true, statesRightToRequest := true, statesRequestProcess := true, statesResponseObligation := true, statesComplaintRight := true, includedInHandbookOrPolicies := true, distributedToNewHires := true, employeeInquiredAboutParentalLeave := true, distributedOnParentalLeaveInquiry := true} == true)

-- parental leave inquiry, policy not given (P07): (c) requires distribution on inquiry
#guard (policyDutiesMet {policyDeveloped := true, statesRightToRequest := true, statesRequestProcess := true, statesResponseObligation := true, statesComplaintRight := true, includedInHandbookOrPolicies := true, distributedToNewHires := true, employeeInquiredAboutParentalLeave := true, distributedOnParentalLeaveInquiry := false} == false)

-- nothing done (P01): no policy
#guard (policyDutiesMet {} == false)

-- can provide both (P08): no inability
#guard (writtenResponseRequired {} == false)

-- cannot provide break time (P08): break time or location
#guard (writtenResponseRequired {canProvideCompliantBreakTime := false} == true)

-- cannot provide location (P08): break time or location
#guard (writtenResponseRequired {canProvideCompliantLocation := false} == true)

-- cannot provide either (P08): both lacking
#guard (writtenResponseRequired {canProvideCompliantBreakTime := false, canProvideCompliantLocation := false} == true)

end CaliforniaLaw.LAB.S1034
