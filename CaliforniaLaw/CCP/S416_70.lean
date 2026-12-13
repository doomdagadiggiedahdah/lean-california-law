/-!
# Code of Civil Procedure § 416.70

Status: **passed**

## The law

Stats. 1972, Ch. 579. In force from between 1972-01-01 and 1974-01-01 (exact day not in files).

**P01** A summons may be served on a person (other than a minor) for whom a guardian, conservator, or similar fiduciary has been appointed by delivering a copy of the summons and of the complaint to his guardian, conservator, or similar fiduciary and to such person, but, for good cause shown, the court in which the action is pending may dispense with delivery to such person.
-/

/-!
## Choices made where the text is open

- "may dispense with delivery to such person" is read as removing only the delivery to the person. The text could be read as also allowing the court to dispense with delivery to the fiduciary; I took the plainest reading.
- "for good cause shown" is a court decision; the header supplies it as the fact courtDispensedDeliveryToPerson.
- "similar fiduciary" is a judgment, taken as given in hasAppointedFiduciary.
-/

/-!
## Points a checker marked as unclear or missing

- 'may be served' makes this a permitted method, not the only one. Returning 0 for minors and for people with no fiduciary means only 'this section does not apply', which is a fair reading.
- The facts cannot say whether a copy of BOTH the summons and the complaint was delivered, so the code only counts recipients, not what each one must receive.
-/

namespace CaliforniaLaw.CCP.S416_70

/-- Facts about serving a summons on a person who has a guardian, conservator or similar fiduciary. -/
structure Case where
  /-- The person to be served is a minor. The section excludes minors. P01. -/
  isMinor : Bool := false
  /-- A guardian, conservator, or similar fiduciary has been appointed for the person. P01. -/
  hasAppointedFiduciary : Bool := false
  /-- The court in which the action is pending, for good cause shown, has dispensed with delivery to the person (not to the fiduciary). P01. -/
  courtDispensedDeliveryToPerson : Bool := false
  deriving DecidableEq, Repr

/-- Number of people to whom a copy of the summons and complaint must be delivered: 2 (the guardian/conservator/fiduciary and the person), 1 if the court dispensed delivery to the person, and 0 if this section does not apply (minor, or no appointed fiduciary). Unit: recipients. Does NOT cover service rules for minors or for people without a fiduciary. -/
-- "A summons may be served on a person (other than a minor) for whom a guardian, conservator, or similar
-- fiduciary has been appointed by delivering a copy of the summons and of the complaint to his guardian,
-- conservator, or similar fiduciary and to such person, but, for good cause shown, the court in which the
-- action is pending may dispense with delivery to such person."
-- Reading: both recipients (and); the court may drop only the delivery to the person, never to the fiduciary.
def deliveryRecipientCount (c : Case) : Nat :=
  if c.isMinor || !c.hasAppointedFiduciary then 0
  else if c.courtDispensedDeliveryToPerson then 1
  else 2

#guard deliveryRecipientCount ({ hasAppointedFiduciary := true } : Case) = 2
#guard deliveryRecipientCount ({ hasAppointedFiduciary := true, courtDispensedDeliveryToPerson := true } : Case) = 1
#guard deliveryRecipientCount ({ isMinor := true, hasAppointedFiduciary := true } : Case) = 0
#guard deliveryRecipientCount ({ isMinor := true, hasAppointedFiduciary := true, courtDispensedDeliveryToPerson := true } : Case) = 0
#guard deliveryRecipientCount ({} : Case) = 0
#guard deliveryRecipientCount ({ courtDispensedDeliveryToPerson := true } : Case) = 0
#guard deliveryRecipientCount ({ isMinor := true } : Case) = 0
#guard deliveryRecipientCount ({ isMinor := false, hasAppointedFiduciary := true, courtDispensedDeliveryToPerson := false } : Case) = 2

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- fiduciary appointed, adult (P01): deliver to fiduciary and to the person
#guard (deliveryRecipientCount {hasAppointedFiduciary := true} == 2)

-- fiduciary appointed, court dispensed (P01): only fiduciary when delivery to person dispensed
#guard (deliveryRecipientCount {hasAppointedFiduciary := true, courtDispensedDeliveryToPerson := true} == 1)

-- minor with fiduciary (P01): section excludes minors
#guard (deliveryRecipientCount {isMinor := true, hasAppointedFiduciary := true} == 0)

-- minor with fiduciary, dispensed (P01): section excludes minors
#guard (deliveryRecipientCount {isMinor := true, hasAppointedFiduciary := true, courtDispensedDeliveryToPerson := true} == 0)

-- no fiduciary (P01): section applies only where fiduciary appointed
#guard (deliveryRecipientCount {} == 0)

-- no fiduciary, dispensed (P01): no fiduciary, section does not apply
#guard (deliveryRecipientCount {courtDispensedDeliveryToPerson := true} == 0)

-- minor no fiduciary (P01): neither condition
#guard (deliveryRecipientCount {isMinor := true} == 0)

-- minor no fiduciary dispensed (P01): neither condition
#guard (deliveryRecipientCount {isMinor := true, courtDispensedDeliveryToPerson := true} == 0)

-- dispensing removes exactly one recipient (P01): only delivery to the person is dispensed, fiduciary still served
#guard (deliveryRecipientCount {hasAppointedFiduciary := true} == deliveryRecipientCount {hasAppointedFiduciary := true, courtDispensedDeliveryToPerson := true} + 1)

-- fiduciary always served when section applies (P01): court may dispense only with delivery to the person
#guard (decide (deliveryRecipientCount {hasAppointedFiduciary := true, courtDispensedDeliveryToPerson := true} ≥ 1))

-- explicit non-minor fiduciary (P01): both copies required
#guard (deliveryRecipientCount {isMinor := false, hasAppointedFiduciary := true, courtDispensedDeliveryToPerson := false} == 2)

-- minority changes result (P01): 0 vs 2
#guard (deliveryRecipientCount {isMinor := true, hasAppointedFiduciary := true} != deliveryRecipientCount {isMinor := false, hasAppointedFiduciary := true})

end CaliforniaLaw.CCP.S416_70
