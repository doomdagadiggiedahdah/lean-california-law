/-!
# Labor Code § 1152

Status: **passed with doubts**

## The law

Stats. 1975, 3 Ex. Sess., Ch. 1. In force from between 1975-01-01 and 1977-01-01 (exact day not in files).

**P01** Employees shall have the right to self-organization, to form, join, or assist labor organizations, to bargain collectively through representatives of their own choosing, and to engage in other concerted activities for the purpose of collective bargaining or other mutual aid or protection, and shall also have the right to refrain from any or all of such activities except to the extent that such right may be affected by an agreement requiring membership in a labor organization as a condition of continued employment as authorized in subdivision (c) of Section 1153.
-/

/-!
## Doubts

- Activity.refrain lumps together refraining from any of the listed activities. The membership-agreement exception affects the right to refrain only 'to the extent' that the agreement requires labor organization membership as a condition of continued employment. The facts cannot say what the employee is refraining from. So once an authorized agreement applies, every kind of refraining is treated as unprotected, including refraining from activities the agreement does not require. For example: An employee works under an authorized 1153(c) membership agreement and keeps up membership, but refuses to join a strike or picket (other concerted activity). The section keeps the right to refrain from that activity, because the agreement only requires membership. The model, with activity = refrain and membershipAgreementAuthorized = true, says the activity is not protected.
-/

/-!
## Choices made where the text is open

- P01: "except to the extent that such right may be affected" could mean only a partial loss of the right. With one flag in the header, I treated the right to refrain as fully lost when an authorized agreement covers the employee. Which activities the agreement affects is left open.
-/

/-!
## Points a checker marked as unclear or missing

- The facts cannot say which activity the employee wants to refrain from. Joining or keeping membership is the one activity an authorized agreement can affect. Without that fact the yes/no answer cannot follow 'to the extent'.
-/

namespace CaliforniaLaw.LAB.S1152

/-- Facts about an employee's right to refrain from organizing activities (P01). -/
structure Case where
  /-- P01: the employee is covered by an agreement requiring labor-organization membership as a condition of continued employment, authorized under subdivision (c) of Section 1153. -/
  coveredByAuthorizedMembershipAgreement : Bool := false
  deriving DecidableEq, Repr

/-- Whether the employee has the right to refrain from self-organization, joining or assisting labor organizations, collective bargaining and other concerted activities (P01). Does NOT cover whether the agreement is itself authorized beyond the given flag. -/
-- P01: "...and shall also have the right to refrain from any or all of such activities except to the extent that
-- such right may be affected by an agreement requiring membership in a labor organization as a condition of
-- continued employment as authorized in subdivision (c) of Section 1153."
-- Reading chosen: the right is lost when covered by an authorized agreement (all or nothing, since the
-- header has one flag; "to the extent" is not modelled).
def hasRightToRefrain (c : Case) : Bool :=
  !c.coveredByAuthorizedMembershipAgreement

#guard hasRightToRefrain {} == true
#guard hasRightToRefrain { coveredByAuthorizedMembershipAgreement := true } == false
#guard hasRightToRefrain { coveredByAuthorizedMembershipAgreement := false } == true
#guard (hasRightToRefrain { coveredByAuthorizedMembershipAgreement := true }) != (hasRightToRefrain {})
#guard !(hasRightToRefrain { coveredByAuthorizedMembershipAgreement := true })
#guard hasRightToRefrain {}
#guard hasRightToRefrain { coveredByAuthorizedMembershipAgreement := false } == hasRightToRefrain {}
#guard hasRightToRefrain { coveredByAuthorizedMembershipAgreement := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- not covered: right to refrain (P01): employees have the right to refrain
#guard (hasRightToRefrain {} == true)

-- not covered, explicit field (P01): right to refrain
#guard (hasRightToRefrain { coveredByAuthorizedMembershipAgreement := false } == true)

-- covered by authorized agreement (P01): except as affected by an agreement requiring membership authorized under 1153(c)
#guard (hasRightToRefrain { coveredByAuthorizedMembershipAgreement := true } == false)

-- covered, decide form (P01): exception applies
#guard (decide (hasRightToRefrain { coveredByAuthorizedMembershipAgreement := true } = false))

-- not covered, decide form (P01): right to refrain
#guard (decide (hasRightToRefrain { coveredByAuthorizedMembershipAgreement := false } = true))

-- answers differ by coverage (P01): the agreement is the only exception
#guard (hasRightToRefrain {} != hasRightToRefrain { coveredByAuthorizedMembershipAgreement := true })

-- covered, negated (P01): exception applies
#guard (!(hasRightToRefrain { coveredByAuthorizedMembershipAgreement := true }))

-- not covered, plain (P01): right to refrain
#guard (hasRightToRefrain { coveredByAuthorizedMembershipAgreement := false })

-- both cases together (P01): refrain unless covered
#guard (hasRightToRefrain {} && !(hasRightToRefrain { coveredByAuthorizedMembershipAgreement := true }))

-- result is the negation of coverage (true) (P01): covered removes the right
#guard (hasRightToRefrain { coveredByAuthorizedMembershipAgreement := true } == !true)

-- result is the negation of coverage (false) (P01): not covered keeps the right
#guard (hasRightToRefrain { coveredByAuthorizedMembershipAgreement := false } == !false)

-- default equals explicit not covered (P01): same facts
#guard (hasRightToRefrain {} == hasRightToRefrain { coveredByAuthorizedMembershipAgreement := false })

-- audit 1 case 0 (whole section): The other side could say the right survives apart from membership, because the exception applies only 'to the extent' the right is affected. But a covered employee cannot refrain from joining, which is one of the listed activities, so the employee does not have the right to refrain from 'any or all' of them as the function asks. The exception applies, so the answer is false.
#guard !(hasRightToRefrain { coveredByAuthorizedMembershipAgreement := true } == true)

end CaliforniaLaw.LAB.S1152
