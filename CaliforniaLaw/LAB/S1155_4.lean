/-!
# Labor Code § 1155.4

Status: **passed**

## The law

Stats. 1975, 3 Ex. Sess., Ch. 1. In force from between 1975-01-01 and 1977-01-01 (exact day not in files).

**P01** It shall be unlawful for any agricultural employer or association of agricultural employers, or any person who acts as a labor relations expert, adviser, or consultant to an agricultural employer, or who acts in the interest of an agricultural employer, to pay, lend, or deliver, any money or other thing of value to any of the following:

**P02** (a) Any representative of any of his agricultural employees.

**P03** (b) Any agricultural labor organization, or any officer or employee thereof, which represents, seeks to represent, or would admit to membership, any of the agricultural employees of such employer.

**P04** (c) Any employee or group or committee of employees of such employer in excess of their normal compensation for the purpose of causing such employee or group or committee directly or indirectly to influence any other employees in the exercise of the right to organize and bargain collectively through representatives of their own choosing.

**P05** (d) Any officer or employee of an agricultural labor organization with intent to influence him in respect to any of his actions, decisions, or duties as a representative of agricultural employees or as such officer or employee of such labor organization.
-/

/-!
## Choices made where the text is open

- (d) covers "any officer or employee of an agricultural labor organization" without the "which represents, seeks to represent, or would admit" limit that (b) has. I read (d) without that limit, as the header does. Confirm.
- I read the "intent" in (d) and the "purpose" in (c) as applying only to those paragraphs, not to (a) or (b). Confirm.
- Whether "representative" in (a) includes a labor organization itself is left to the header flag recipientIsEmployeeRepresentative.
- The "in excess of their normal compensation" test in (c) is read as applying only to (c).
-/

/-!
## Points a checker marked as unclear or missing

- the 'his agricultural employees' / 'such employer' link between payer and recipient is pre-folded into the recipient fields.
-/

namespace CaliforniaLaw.LAB.S1155_4

/-- Facts about one payment, loan or delivery of money or a thing of value (LAB 1155.4). -/
structure Case where
  /-- The payer is an agricultural employer, an association of them, a labor relations expert/adviser/consultant to one, or someone acting in an agricultural employer's interest (P01). -/
  payerIsCoveredPerson : Bool := false
  /-- Money or other thing of value was paid, lent or delivered (P01). -/
  thingOfValueGiven : Bool := false
  /-- The recipient is a representative of the employer's agricultural employees (P02). -/
  recipientIsEmployeeRepresentative : Bool := false
  /-- The recipient is an agricultural labor organization, or its officer or employee, that represents, seeks to represent, or would admit to membership the employer's agricultural employees (P03). -/
  recipientIsRelevantLaborOrgOrOfficer : Bool := false
  /-- The recipient is an employee, or a group or committee of employees, of the employer (P04). -/
  recipientIsEmployeeOrGroup : Bool := false
  /-- The payment exceeded the recipient employees' normal compensation (P04). -/
  exceedsNormalCompensation : Bool := false
  /-- Purpose was to cause the employees directly or indirectly to influence other employees in the right to organize and bargain collectively (P04). -/
  purposeToInfluenceOtherEmployees : Bool := false
  /-- The recipient is an officer or employee of an agricultural labor organization (P05). -/
  recipientIsLaborOrgOfficerOrEmployee : Bool := false
  /-- The payer intended to influence the recipient's actions, decisions or duties as employee representative or union officer/employee (P05). -/
  intentToInfluenceRecipientDuties : Bool := false
  deriving DecidableEq, Repr

/-- True if the payment is unlawful under any of paragraphs (a)-(d) (P02-P05). Does NOT cover penalties. -/
/-
"It shall be unlawful for any agricultural employer or association ..., or any person who acts
as a labor relations expert, adviser, or consultant ..., to pay, lend, or deliver, any money or
other thing of value to any of the following:
(a) Any representative of any of his agricultural employees.
(b) Any agricultural labor organization, or any officer or employee thereof, which represents,
seeks to represent, or would admit to membership, any of the agricultural employees ...
(c) Any employee or group or committee of employees of such employer in excess of their normal
compensation for the purpose of causing such employee ... to influence any other employees ...
(d) Any officer or employee of an agricultural labor organization with intent to influence him
in respect to any of his actions, decisions, or duties ..."
Reading: (a) and (b) need no intent; (c) needs excess pay AND purpose; (d) needs intent.
-/
def paymentUnlawful (c : Case) : Bool :=
  c.payerIsCoveredPerson && c.thingOfValueGiven &&
  (c.recipientIsEmployeeRepresentative ||
   c.recipientIsRelevantLaborOrgOrOfficer ||
   (c.recipientIsEmployeeOrGroup && c.exceedsNormalCompensation && c.purposeToInfluenceOtherEmployees) ||
   (c.recipientIsLaborOrgOfficerOrEmployee && c.intentToInfluenceRecipientDuties))

def paid : Case := { payerIsCoveredPerson := true, thingOfValueGiven := true }

#guard paymentUnlawful ({} : Case) == false
#guard paymentUnlawful paid == false
#guard paymentUnlawful { paid with recipientIsEmployeeRepresentative := true } == true
#guard paymentUnlawful { paid with recipientIsEmployeeRepresentative := true, payerIsCoveredPerson := false } == false
#guard paymentUnlawful { paid with recipientIsEmployeeRepresentative := true, thingOfValueGiven := false } == false
#guard paymentUnlawful { paid with recipientIsRelevantLaborOrgOrOfficer := true } == true
#guard paymentUnlawful { paid with recipientIsEmployeeOrGroup := true, exceedsNormalCompensation := true, purposeToInfluenceOtherEmployees := true } == true
#guard paymentUnlawful { paid with recipientIsEmployeeOrGroup := true, exceedsNormalCompensation := false, purposeToInfluenceOtherEmployees := true } == false
#guard paymentUnlawful { paid with recipientIsEmployeeOrGroup := true, exceedsNormalCompensation := true, purposeToInfluenceOtherEmployees := false } == false
#guard paymentUnlawful { paid with recipientIsLaborOrgOfficerOrEmployee := true, intentToInfluenceRecipientDuties := true } == true
#guard paymentUnlawful { paid with recipientIsLaborOrgOfficerOrEmployee := true, intentToInfluenceRecipientDuties := false } == false
#guard paymentUnlawful { paid with exceedsNormalCompensation := true, purposeToInfluenceOtherEmployees := true, intentToInfluenceRecipientDuties := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- payment to employee representative (P01 P02): (a)
#guard (paymentUnlawful {payerIsCoveredPerson := true, thingOfValueGiven := true, recipientIsEmployeeRepresentative := true} == true)

-- payer not covered (P01): only covered payers
#guard (paymentUnlawful {payerIsCoveredPerson := false, thingOfValueGiven := true, recipientIsEmployeeRepresentative := true} == false)

-- nothing given (P01): must pay, lend or deliver
#guard (paymentUnlawful {payerIsCoveredPerson := true, thingOfValueGiven := false, recipientIsEmployeeRepresentative := true} == false)

-- relevant labor organization (P03): (b)
#guard (paymentUnlawful {payerIsCoveredPerson := true, thingOfValueGiven := true, recipientIsRelevantLaborOrgOrOfficer := true} == true)

-- employees, excess pay, influence purpose (P04): (c)
#guard (paymentUnlawful {payerIsCoveredPerson := true, thingOfValueGiven := true, recipientIsEmployeeOrGroup := true, exceedsNormalCompensation := true, purposeToInfluenceOtherEmployees := true} == true)

-- employees, excess pay, no purpose (P04): (c) needs the purpose
#guard (paymentUnlawful {payerIsCoveredPerson := true, thingOfValueGiven := true, recipientIsEmployeeOrGroup := true, exceedsNormalCompensation := true} == false)

-- employees, purpose, normal pay only (P04): (c) needs excess over normal compensation
#guard (paymentUnlawful {payerIsCoveredPerson := true, thingOfValueGiven := true, recipientIsEmployeeOrGroup := true, purposeToInfluenceOtherEmployees := true} == false)

-- excess and purpose but not an employee (P04): (c) recipient must be employees
#guard (paymentUnlawful {payerIsCoveredPerson := true, thingOfValueGiven := true, exceedsNormalCompensation := true, purposeToInfluenceOtherEmployees := true} == false)

-- union officer with intent (P05): (d)
#guard (paymentUnlawful {payerIsCoveredPerson := true, thingOfValueGiven := true, recipientIsLaborOrgOfficerOrEmployee := true, intentToInfluenceRecipientDuties := true} == true)

-- union officer without intent (P05): (d) needs intent
#guard (paymentUnlawful {payerIsCoveredPerson := true, thingOfValueGiven := true, recipientIsLaborOrgOfficerOrEmployee := true} == false)

-- intent but recipient not union officer (P05): (d) needs union officer/employee
#guard (paymentUnlawful {payerIsCoveredPerson := true, thingOfValueGiven := true, intentToInfluenceRecipientDuties := true} == false)

-- covered payer, no listed recipient (P01): no recipient category
#guard (paymentUnlawful {payerIsCoveredPerson := true, thingOfValueGiven := true} == false)

-- all defaults (P01): nothing
#guard (paymentUnlawful {} == false)

-- union officer with intent but payer not covered (P01 P05): payer not covered
#guard (paymentUnlawful {thingOfValueGiven := true, recipientIsLaborOrgOfficerOrEmployee := true, intentToInfluenceRecipientDuties := true} == false)

end CaliforniaLaw.LAB.S1155_4
