/-!
# Code of Civil Procedure § 488.470

Status: **passed**

## The law

Stats. 1982, Ch. 1198, Sec. 50. In force from 1983-07-01.

**P01** (a) Unless another method of attachment is provided by this article, to attach an account receivable or general intangible, the levying officer shall personally serve a copy of the writ of attachment and a notice of attachment on the account debtor.

**P02** (b) If an attachment is made under subdivision (a) and payments on the account receivable or general intangible are made to a person other than the defendant (whether pursuant to a security agreement, assignment for collection, or otherwise), the levying officer shall, if so instructed by the plaintiff, personally serve
a copy of the writ of attachment and a notice of attachment on such third person.

**P03** Service of the copy of the writ and notice of attachment on the third person is an attachment of any amounts owed to the defendant by the third person.
-/

/-!
## Choices made where the text is open

- If another method of attachment applies, this section's service does not attach under (a); whether the third-person service in (b) then still works is read as no, because (b) requires an attachment "under subdivision (a)".
- Service on the third person is read as attaching only amounts owed by that person to the defendant; the amount itself is not modelled.
- Third person personally served without the plaintiff's instruction: P02 makes the instruction the trigger for the officer's duty, but P03 says "service ... on the third person is an attachment" without repeating that condition; not tested.
-/

/-!
## Points a checker marked as unclear or missing

- P03 says service on the third person 'is an attachment'. The model also requires the plaintiff's instruction (P02) before that service counts. P02 makes the instruction the trigger for the officer's duty to serve, so the service in P03 is reasonably read as that instructed service. This is a fair reading.
- P01 'unless another method of attachment is provided by this article'. The model treats the existence of another method as defeating attachment under (a). That is consistent with the text.
-/

namespace CaliforniaLaw.CCP.S488_470

/-- An attempt to attach an account receivable or general intangible under CCP 488.470. -/
structure Case where
  /-- P01: another method of attachment is provided by this article for this property. -/
  otherMethodProvided : Bool := false
  /-- P01: the levying officer personally served the account debtor with a copy of the writ of attachment and a notice of attachment. -/
  accountDebtorPersonallyServed : Bool := false
  /-- P02: payments on the property are made to a person other than the defendant (by security agreement, assignment for collection, or otherwise). -/
  paymentsToOtherPerson : Bool := false
  /-- P02: the plaintiff instructed the levying officer to serve that third person. -/
  plaintiffInstructedServiceOnThird : Bool := false
  /-- P02-P03: the levying officer personally served that third person with a copy of the writ and a notice of attachment. -/
  thirdPersonPersonallyServed : Bool := false
  deriving DecidableEq, Repr

-- Whether the property is attached under subdivision (a) by service on the account debtor
-- (true only if no other method applies and personal service was made). Does NOT cover other methods of attachment.
/-
(a) "Unless another method of attachment is provided by this article, to attach an account
receivable or general intangible, the levying officer shall personally serve a copy of the writ of
attachment and a notice of attachment on the account debtor."
-/
def attachedViaAccountDebtor (c : Case) : Bool :=
  !c.otherMethodProvided && c.accountDebtorPersonallyServed

-- Whether service on the third person has attached amounts that person owes the defendant (P03):
-- requires an attachment under (a), payments to a third person, plaintiff's instruction, and personal service on the third person.
/-
(b) "If an attachment is made under subdivision (a) and payments on the account receivable or
general intangible are made to a person other than the defendant ..., the levying officer shall, if
so instructed by the plaintiff, personally serve a copy of the writ of attachment and a notice of
attachment on such third person. Service of the copy of the writ and notice of attachment on the
third person is an attachment of any amounts owed to the defendant by the third person."
-/
def thirdPersonAmountsAttached (c : Case) : Bool :=
  attachedViaAccountDebtor c && c.paymentsToOtherPerson
    && c.plaintiffInstructedServiceOnThird && c.thirdPersonPersonallyServed

#guard attachedViaAccountDebtor ({} : Case) == false
#guard attachedViaAccountDebtor ({ accountDebtorPersonallyServed := true } : Case) == true
#guard attachedViaAccountDebtor ({ accountDebtorPersonallyServed := true, otherMethodProvided := true } : Case) == false
#guard attachedViaAccountDebtor ({ otherMethodProvided := false } : Case) == false
#guard thirdPersonAmountsAttached ({ accountDebtorPersonallyServed := true, paymentsToOtherPerson := true, plaintiffInstructedServiceOnThird := true, thirdPersonPersonallyServed := true } : Case) == true
#guard thirdPersonAmountsAttached ({ accountDebtorPersonallyServed := true, paymentsToOtherPerson := true, plaintiffInstructedServiceOnThird := true } : Case) == false
#guard thirdPersonAmountsAttached ({ accountDebtorPersonallyServed := true, paymentsToOtherPerson := true, thirdPersonPersonallyServed := true } : Case) == false
#guard thirdPersonAmountsAttached ({ accountDebtorPersonallyServed := true, plaintiffInstructedServiceOnThird := true, thirdPersonPersonallyServed := true } : Case) == false
#guard thirdPersonAmountsAttached ({ paymentsToOtherPerson := true, plaintiffInstructedServiceOnThird := true, thirdPersonPersonallyServed := true } : Case) == false
#guard thirdPersonAmountsAttached ({ otherMethodProvided := true, accountDebtorPersonallyServed := true, paymentsToOtherPerson := true, plaintiffInstructedServiceOnThird := true, thirdPersonPersonallyServed := true } : Case) == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- default (P01): no service
#guard (attachedViaAccountDebtor {} == false)

-- account debtor served (P01): (a) service on account debtor
#guard (attachedViaAccountDebtor {accountDebtorPersonallyServed := true} == true)

-- other method provided, served (P01): unless another method is provided
#guard (attachedViaAccountDebtor {otherMethodProvided := true, accountDebtorPersonallyServed := true} == false)

-- other method, not served (P01): neither
#guard (attachedViaAccountDebtor {otherMethodProvided := true} == false)

-- served, payments to other irrelevant (P01): (a) still satisfied
#guard (attachedViaAccountDebtor {accountDebtorPersonallyServed := true, paymentsToOtherPerson := true} == true)

-- all third-person steps (P02 P03): service on third person attaches amounts owed
#guard (thirdPersonAmountsAttached {accountDebtorPersonallyServed := true, paymentsToOtherPerson := true, plaintiffInstructedServiceOnThird := true, thirdPersonPersonallyServed := true} == true)

-- third person not served (P03): attachment is by service on the third person
#guard (thirdPersonAmountsAttached {accountDebtorPersonallyServed := true, paymentsToOtherPerson := true, plaintiffInstructedServiceOnThird := true} == false)

-- no attachment under (a) (P02): (b) applies only if attachment made under (a)
#guard (thirdPersonAmountsAttached {paymentsToOtherPerson := true, plaintiffInstructedServiceOnThird := true, thirdPersonPersonallyServed := true} == false)

-- other method provided (P01 P02): no attachment under (a)
#guard (thirdPersonAmountsAttached {otherMethodProvided := true, accountDebtorPersonallyServed := true, paymentsToOtherPerson := true, plaintiffInstructedServiceOnThird := true, thirdPersonPersonallyServed := true} == false)

-- payments not to other person (P02): no such third person
#guard (thirdPersonAmountsAttached {accountDebtorPersonallyServed := true, plaintiffInstructedServiceOnThird := true, thirdPersonPersonallyServed := true} == false)

-- default third (P02): nothing done
#guard (thirdPersonAmountsAttached {} == false)

-- all true including (a) (P01): (a) satisfied
#guard (attachedViaAccountDebtor {accountDebtorPersonallyServed := true, paymentsToOtherPerson := true, plaintiffInstructedServiceOnThird := true, thirdPersonPersonallyServed := true} == true)

end CaliforniaLaw.CCP.S488_470
