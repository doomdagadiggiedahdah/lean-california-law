/-!
# Labor Code § 230.7

Status: **passed**

## The law

Stats. 1989, Ch. 213, Sec. 2 (AB 126, 1989-90 session). In force from 1990-01-01.

**P01** (a) No employer shall discharge or in any manner discriminate against an employee who is the parent or guardian of a pupil for taking time off to appear in the school of a pupil pursuant to a request made under Section 48900.1 of the Education Code, if the employee, prior to taking the time off, gives reasonable notice to the employer that he or she is requested to appear in the school.

**P02** (b) Any employee who is discharged, threatened with discharge, demoted, suspended, or in any other manner discriminated against in the terms and conditions of employment by his or her employer because the employee has taken time off to appear in the school of a pupil pursuant to a request made under Section 48900.1 of the Education Code shall be entitled to reinstatement and reimbursement for lost wages and work benefits caused by those acts of the employer.
-/

/-!
## Choices made where the text is open

- Subdivision (b) says "any employee", not "parent or guardian", and does not mention advance notice. I do not require either in entitledToReinstatement. Should (b) be tied to the (a) conditions?
- "Threatened with discharge" counts as adverse action in (b) but (a) does not list it. I use one adverseActionTaken fact for (b) only.
- The header has no fact for what "reasonable" notice is; that is left to the person using the rule.
- Whether reinstatement under (b) requires the reasonable prior notice of (a); (b) does not mention notice.
- Whether reinstatement under (b) requires the employee to be a parent or guardian; (b) says "any employee".
- Whether timeOffProtected requires that time off already have been taken (tookTimeOff false but other conditions true).
-/

/-!
## Points a checker marked as unclear or missing

- entitledToReinstatement (P02) requires neither parent/guardian status nor prior reasonable notice. That follows the literal words of (b) ('Any employee ... because the employee has taken time off ... pursuant to a request made under Section 48900.1'). Reading (b) as a remedy only for conduct that (a) prohibits would add both conditions. Either reading is fair.
- whether the notice was 'reasonable' (P01) is folded into one Bool, gaveReasonableNoticeBefore.
- reimbursement is limited to lost wages and benefits 'caused by those acts'. The model gives only a yes/no entitlement, with no amount.
-/

namespace CaliforniaLaw.LAB.S230_7

/-- An employee who took (or wants to take) time off to appear at a pupil's school. -/
structure Case where
  /-- The employee is the parent or guardian of a pupil (P01). -/
  isParentOrGuardian : Bool := false
  /-- The employee took time off to appear in the pupil's school (P01, P02). -/
  tookTimeOff : Bool := false
  /-- The appearance was pursuant to a request made under Education Code 48900.1 (P01, P02). -/
  requestedUnder48900_1 : Bool := false
  /-- Before taking the time off, the employee gave the employer reasonable notice of the request to appear (P01). -/
  gaveReasonableNoticeBefore : Bool := false
  /-- The employer discharged, threatened with discharge, demoted, suspended, or otherwise discriminated against the employee in terms and conditions of employment (P01, P02). -/
  adverseActionTaken : Bool := false
  /-- The adverse action was because the employee took the time off (P02). -/
  becauseOfTimeOff : Bool := false
  deriving DecidableEq, Repr

/-- Whether the employee's time off is protected by subdivision (a): the employer may not discharge or discriminate for it.
Does NOT decide whether the employer did so. -/
-- (a) "No employer shall discharge or in any manner discriminate against an employee who is the parent or
-- guardian of a pupil for taking time off to appear in the school of a pupil pursuant to a request made under
-- Section 48900.1 of the Education Code, if the employee, prior to taking the time off, gives reasonable notice
-- to the employer that he or she is requested to appear in the school."
def timeOffProtected (c : Case) : Bool :=
  c.isParentOrGuardian && c.tookTimeOff && c.requestedUnder48900_1 && c.gaveReasonableNoticeBefore

/-- Whether the employee is entitled under subdivision (b) to reinstatement and reimbursement of lost wages and work benefits. -/
-- (b) "Any employee who is discharged, threatened with discharge, demoted, suspended, or in any other manner
-- discriminated against ... by his or her employer because the employee has taken time off to appear in the
-- school of a pupil pursuant to a request made under Section 48900.1 ... shall be entitled to reinstatement and
-- reimbursement for lost wages and work benefits caused by those acts of the employer."
-- Reading chosen: (b) says "any employee", so it does not require parent status or advance notice.
def entitledToReinstatement (c : Case) : Bool :=
  c.tookTimeOff && c.requestedUnder48900_1 && c.adverseActionTaken && c.becauseOfTimeOff

#guard timeOffProtected { isParentOrGuardian := true, tookTimeOff := true, requestedUnder48900_1 := true, gaveReasonableNoticeBefore := true } = true
#guard timeOffProtected { isParentOrGuardian := true, tookTimeOff := true, requestedUnder48900_1 := true, gaveReasonableNoticeBefore := false } = false
#guard timeOffProtected { isParentOrGuardian := false, tookTimeOff := true, requestedUnder48900_1 := true, gaveReasonableNoticeBefore := true } = false
#guard timeOffProtected { isParentOrGuardian := true, tookTimeOff := true, requestedUnder48900_1 := false, gaveReasonableNoticeBefore := true } = false
#guard timeOffProtected { isParentOrGuardian := true, tookTimeOff := false, requestedUnder48900_1 := true, gaveReasonableNoticeBefore := true } = false
#guard entitledToReinstatement { tookTimeOff := true, requestedUnder48900_1 := true, adverseActionTaken := true, becauseOfTimeOff := true } = true
#guard entitledToReinstatement { tookTimeOff := true, requestedUnder48900_1 := true, adverseActionTaken := true, becauseOfTimeOff := false } = false
#guard entitledToReinstatement { tookTimeOff := true, requestedUnder48900_1 := true, adverseActionTaken := false, becauseOfTimeOff := true } = false
#guard entitledToReinstatement { tookTimeOff := false, requestedUnder48900_1 := true, adverseActionTaken := true, becauseOfTimeOff := true } = false
#guard entitledToReinstatement { tookTimeOff := true, requestedUnder48900_1 := false, adverseActionTaken := true, becauseOfTimeOff := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions met (P01): parent, requested appearance, prior reasonable notice
#guard (timeOffProtected { isParentOrGuardian := true, tookTimeOff := true, requestedUnder48900_1 := true, gaveReasonableNoticeBefore := true } == true)

-- no prior notice (P01): protection conditioned on reasonable prior notice
#guard (timeOffProtected { isParentOrGuardian := true, tookTimeOff := true, requestedUnder48900_1 := true, gaveReasonableNoticeBefore := false } == false)

-- not parent or guardian (P01): only parent or guardian of a pupil
#guard (timeOffProtected { isParentOrGuardian := false, tookTimeOff := true, requestedUnder48900_1 := true, gaveReasonableNoticeBefore := true } == false)

-- no 48900.1 request (P01): appearance must be pursuant to a 48900.1 request
#guard (timeOffProtected { isParentOrGuardian := true, tookTimeOff := true, requestedUnder48900_1 := false, gaveReasonableNoticeBefore := true } == false)

-- nothing given (P01): no conditions met
#guard (timeOffProtected {} == false)

-- protection unaffected by adverse action (P01): protection does not depend on what employer did
#guard (timeOffProtected { isParentOrGuardian := true, tookTimeOff := true, requestedUnder48900_1 := true, gaveReasonableNoticeBefore := true, adverseActionTaken := true, becauseOfTimeOff := true } == true)

-- fired for protected time off (P01 P02): discriminated against because took time off per request
#guard (entitledToReinstatement { isParentOrGuardian := true, tookTimeOff := true, requestedUnder48900_1 := true, gaveReasonableNoticeBefore := true, adverseActionTaken := true, becauseOfTimeOff := true } == true)

-- no adverse action (P02): remedy requires employer act
#guard (entitledToReinstatement { isParentOrGuardian := true, tookTimeOff := true, requestedUnder48900_1 := true, gaveReasonableNoticeBefore := true, adverseActionTaken := false, becauseOfTimeOff := false } == false)

-- adverse action for other reason (P02): must be because of the time off
#guard (entitledToReinstatement { isParentOrGuardian := true, tookTimeOff := true, requestedUnder48900_1 := true, gaveReasonableNoticeBefore := true, adverseActionTaken := true, becauseOfTimeOff := false } == false)

-- time off not under 48900.1 (P02): time off must be pursuant to a 48900.1 request
#guard (entitledToReinstatement { isParentOrGuardian := true, tookTimeOff := true, requestedUnder48900_1 := false, gaveReasonableNoticeBefore := true, adverseActionTaken := true, becauseOfTimeOff := true } == false)

-- no time off taken (P02): employee has not taken time off
#guard (entitledToReinstatement { isParentOrGuardian := true, tookTimeOff := false, requestedUnder48900_1 := true, gaveReasonableNoticeBefore := true, adverseActionTaken := true, becauseOfTimeOff := false } == false)

-- default case (P02): nothing happened
#guard (entitledToReinstatement {} == false)

end CaliforniaLaw.LAB.S230_7
