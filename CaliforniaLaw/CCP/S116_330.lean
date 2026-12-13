/-!
# Code of Civil Procedure § 116.330

Status: **passed**

## The law

Stats. 2005, Ch. 706, Sec. 4 (AB 1742, 2005-06 session). In force from 2006-01-01.

**P01** (a) When a claim is filed, the clerk shall schedule the case for hearing and shall issue an order directing the parties to appear at the time set for the hearing with witnesses and documents to prove their claim or defense.

**P02** The case shall be scheduled for hearing no earlier than 20 days but not more than 70 days from the date of the order.

**P03** (b) In lieu of the method of setting the case for hearing described in subdivision (a), at the time a claim is filed the clerk may do
all of the following:

**P04** (1) Cause a copy of the claim to be mailed to the defendant by any form of mail providing for a return receipt.

**P05** (2) On receipt of proof that the claim was served as provided in paragraph (1), issue an order scheduling the case for hearing in accordance with subdivision (a) and directing the parties to appear at the time set for the hearing with witnesses and documents to prove their claim or defense.

**P06** (3) Cause a copy of the order setting the case for hearing and directing the parties to appear, to be served upon the parties by any form of mail providing for a return receipt.
-/

/-!
## Choices made where the text is open

- "Days" is read as plain calendar days counted from the date of the order; the section does not say whether court days are meant.
- Under the alternative method, the 20-to-70-day window is applied the same way as in subdivision (a) (P05 says "in accordance with subdivision (a)"). Whether the window also runs from the order date there is assumed.
- Alternative method used but no proof of service received: no order should issue under P05, so whether a hearing date "is allowed" (window only vs. also requiring proof) is not settled by the text.
-/

namespace CaliforniaLaw.CCP.S116_330

/-- A small claims case being set for hearing. -/
structure Case where
  /-- The clerk used the alternative method of subdivision (b) (mailing the claim by return-receipt mail, then ordering a hearing on proof of service) instead of subdivision (a) (P03). -/
  usedAlternativeMethod : Bool := false
  /-- Under the alternative method, the clerk received proof that the claim was served by return-receipt mail (P05). -/
  proofOfServiceReceived : Bool := false
  /-- Days from the date of the order setting the hearing to the date set for the hearing (P02). -/
  daysFromOrderToHearing : Nat := 0
  deriving DecidableEq, Repr

/-- True if the hearing date set is within the allowed window: no earlier than 20 days and no more than 70 days from the date of the order (P02, also applied via P05). Does NOT cover service or mailing requirements. -/
-- "The case shall be scheduled for hearing no earlier than 20 days but not more than 70 days
-- from the date of the order." Subdivision (b)(2) applies the same window "in accordance with
-- subdivision (a)", so the same test is used for both methods.
def hearingDateAllowed (c : Case) : Bool :=
  decide (20 ≤ c.daysFromOrderToHearing) && decide (c.daysFromOrderToHearing ≤ 70)

#guard hearingDateAllowed { daysFromOrderToHearing := 20 }
#guard !(hearingDateAllowed { daysFromOrderToHearing := 19 })
#guard hearingDateAllowed { daysFromOrderToHearing := 70 }
#guard !(hearingDateAllowed { daysFromOrderToHearing := 71 })
#guard hearingDateAllowed { daysFromOrderToHearing := 45 }
#guard !(hearingDateAllowed { daysFromOrderToHearing := 0 })
#guard hearingDateAllowed { usedAlternativeMethod := true, proofOfServiceReceived := true, daysFromOrderToHearing := 20 }
#guard !(hearingDateAllowed { usedAlternativeMethod := true, proofOfServiceReceived := true, daysFromOrderToHearing := 71 })
#guard !(hearingDateAllowed { usedAlternativeMethod := true, proofOfServiceReceived := true, daysFromOrderToHearing := 19 })

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 19 days (P02): earlier than 20 days
#guard (hearingDateAllowed {daysFromOrderToHearing := 19} == false)

-- 20 days (P02): no earlier than 20
#guard (hearingDateAllowed {daysFromOrderToHearing := 20} == true)

-- 21 days (P02): within window
#guard (hearingDateAllowed {daysFromOrderToHearing := 21} == true)

-- 45 days (P02): within window
#guard (hearingDateAllowed {daysFromOrderToHearing := 45} == true)

-- 69 days (P02): within window
#guard (hearingDateAllowed {daysFromOrderToHearing := 69} == true)

-- 70 days (P02): not more than 70
#guard (hearingDateAllowed {daysFromOrderToHearing := 70} == true)

-- 71 days (P02): more than 70
#guard (hearingDateAllowed {daysFromOrderToHearing := 71} == false)

-- 0 days (P02): earlier than 20
#guard (hearingDateAllowed {daysFromOrderToHearing := 0} == false)

-- alt method 20 (P02 P05): same window via subdivision (a)
#guard (hearingDateAllowed {usedAlternativeMethod := true, proofOfServiceReceived := true, daysFromOrderToHearing := 20} == true)

-- alt method 19 (P02 P05): same window
#guard (hearingDateAllowed {usedAlternativeMethod := true, proofOfServiceReceived := true, daysFromOrderToHearing := 19} == false)

-- alt method 70 (P02 P05): same window
#guard (hearingDateAllowed {usedAlternativeMethod := true, proofOfServiceReceived := true, daysFromOrderToHearing := 70} == true)

-- alt method 71 (P02 P05): same window
#guard (hearingDateAllowed {usedAlternativeMethod := true, proofOfServiceReceived := true, daysFromOrderToHearing := 71} == false)

-- 365 days (P02): more than 70
#guard (hearingDateAllowed {daysFromOrderToHearing := 365} == false)

end CaliforniaLaw.CCP.S116_330
