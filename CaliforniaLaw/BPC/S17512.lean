/-!
# Business and Professions Code § 17512

Status: **passed**

## The law

Stats. 1998, Ch. 446, Sec. 1 (AB 1872, 1997-98 session). In force from 1999-01-01.

**P01** (a) It shall be unlawful for any person to request or receive payment of any fee or consideration from a person for goods or services represented to recover or otherwise assist in the return of money or any other item of value paid for by, or promised to, that person in a previous telemarketing transaction, until seven business days after that money or other item is delivered to that person.

**P02** (b) This section shall not apply to an attorney licensed to practice law in this state and
specifically retained for the recovery of money or any other item of value.

**P03** (c) Notwithstanding Section 17511.9, any person who violates subdivision (a) shall be guilty of a misdemeanor, and shall be punished by imprisonment in a county jail for up to one year.
-/

/-!
## Choices made where the text is open

- Does "until seven business days after" mean the fee is allowed on the seventh business day itself (I assumed yes, at least 7), or only after it has passed?
- What counts as a business day? The header gives a plain count, so I used it as given.
- The header has no field saying whether the fee was requested before or after delivery. I assumed `businessDaysSinceDelivery` is measured at the time of the request or receipt.
- Does the attorney exemption need both licensure and specific retention? I assumed yes.
- Section 17511.9 is mentioned in P03 ("Notwithstanding") but is not in the text, so I did not model it.
-/

/-!
## Points a checker marked as unclear or missing

- 'until seven business days after' delivery is read so that a fee at exactly 7 business days is lawful. That is a fair reading.
-/

namespace CaliforniaLaw.BPC.S17512

/-- Facts about one person who requested or received a fee for recovery services. -/
structure Case where
  /-- The person requested or received payment of a fee or consideration (P01). -/
  requestedOrReceivedFee : Bool := false
  /-- The goods or services were represented to recover or assist in returning money or other items of value paid or promised in a previous telemarketing transaction (P01). -/
  representedAsRecoveryOfTelemarketingLoss : Bool := false
  /-- Business days elapsed, at the time the fee was requested or received, since the money or item was delivered to the payer; none if it has not been delivered (P01). Unlawful unless at least 7. -/
  businessDaysSinceDelivery : Option Nat := none
  /-- The person is an attorney licensed to practice law in California (P02). -/
  licensedCaliforniaAttorney : Bool := false
  /-- The attorney was specifically retained for the recovery of the money or item (P02). -/
  specificallyRetainedForRecovery : Bool := false
  deriving DecidableEq, Repr

-- Helper: seven business days have passed since delivery.
def waitedSevenDays (c : Case) : Bool :=
  match c.businessDaysSinceDelivery with
  | some d => decide (7 ≤ d)
  | none => false

/-- Whether requesting or receiving the fee violates subdivision (a) (P01-P02). Does not cover other laws. -/
-- (a) "It shall be unlawful for any person to request or receive payment of any fee or
-- consideration from a person for goods or services represented to recover or otherwise
-- assist in the return of money or any other item of value paid for by, or promised to,
-- that person in a previous telemarketing transaction, until seven business days after
-- that money or other item is delivered to that person."
-- (b) "This section shall not apply to an attorney licensed to practice law in this state
-- and specifically retained for the recovery of money or any other item of value."
-- Reading: exactly 7 business days after delivery is no longer "until"; fee allowed.
-- Exemption needs both licensed AND specifically retained.
def isUnlawful (c : Case) : Bool :=
  c.requestedOrReceivedFee && c.representedAsRecoveryOfTelemarketingLoss
    && !(waitedSevenDays c)
    && !(c.licensedCaliforniaAttorney && c.specificallyRetainedForRecovery)

/-- Maximum county jail term, in months, for a violation (P03): 12 if the act is unlawful, else 0. Does not cover fines or other penalties. -/
-- (c) "... any person who violates subdivision (a) shall be guilty of a misdemeanor, and
-- shall be punished by imprisonment in a county jail for up to one year."
def maxJailMonths (c : Case) : Nat :=
  if isUnlawful c then 12 else 0

def testBase : Case :=
  { requestedOrReceivedFee := true, representedAsRecoveryOfTelemarketingLoss := true }

#guard isUnlawful testBase = true
#guard isUnlawful { testBase with businessDaysSinceDelivery := some 0 } = true
#guard isUnlawful { testBase with businessDaysSinceDelivery := some 6 } = true
#guard isUnlawful { testBase with businessDaysSinceDelivery := some 7 } = false
#guard isUnlawful { testBase with businessDaysSinceDelivery := some 8 } = false
#guard isUnlawful { testBase with licensedCaliforniaAttorney := true, specificallyRetainedForRecovery := true } = false
#guard isUnlawful { testBase with licensedCaliforniaAttorney := true } = true
#guard isUnlawful { testBase with specificallyRetainedForRecovery := true } = true
#guard isUnlawful { testBase with representedAsRecoveryOfTelemarketingLoss := false } = false
#guard isUnlawful { testBase with requestedOrReceivedFee := false } = false
#guard maxJailMonths testBase = 12
#guard maxJailMonths { testBase with businessDaysSinceDelivery := some 7 } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- fee before delivery (P01): not delivered yet
#guard (isUnlawful {requestedOrReceivedFee := true, representedAsRecoveryOfTelemarketingLoss := true, businessDaysSinceDelivery := none} == true)

-- 6 business days after delivery (P01): under seven business days
#guard (isUnlawful {requestedOrReceivedFee := true, representedAsRecoveryOfTelemarketingLoss := true, businessDaysSinceDelivery := some 6} == true)

-- exactly 7 business days (P01): seven business days have passed
#guard (isUnlawful {requestedOrReceivedFee := true, representedAsRecoveryOfTelemarketingLoss := true, businessDaysSinceDelivery := some 7} == false)

-- 8 business days (P01): past seven
#guard (isUnlawful {requestedOrReceivedFee := true, representedAsRecoveryOfTelemarketingLoss := true, businessDaysSinceDelivery := some 8} == false)

-- 0 business days, same day delivery (P01): under seven
#guard (isUnlawful {requestedOrReceivedFee := true, representedAsRecoveryOfTelemarketingLoss := true, businessDaysSinceDelivery := some 0} == true)

-- no fee requested (P01): no request or receipt of fee
#guard (isUnlawful {requestedOrReceivedFee := false, representedAsRecoveryOfTelemarketingLoss := true, businessDaysSinceDelivery := none} == false)

-- not represented as telemarketing recovery (P01): not recovery services
#guard (isUnlawful {requestedOrReceivedFee := true, representedAsRecoveryOfTelemarketingLoss := false, businessDaysSinceDelivery := none} == false)

-- licensed attorney specifically retained (P01 P02): attorney exemption
#guard (isUnlawful {requestedOrReceivedFee := true, representedAsRecoveryOfTelemarketingLoss := true, businessDaysSinceDelivery := none, licensedCaliforniaAttorney := true, specificallyRetainedForRecovery := true} == false)

-- licensed attorney not specifically retained (P01 P02): exemption needs both
#guard (isUnlawful {requestedOrReceivedFee := true, representedAsRecoveryOfTelemarketingLoss := true, businessDaysSinceDelivery := none, licensedCaliforniaAttorney := true, specificallyRetainedForRecovery := false} == true)

-- retained but not licensed attorney (P01 P02): exemption needs licensed attorney
#guard (isUnlawful {requestedOrReceivedFee := true, representedAsRecoveryOfTelemarketingLoss := true, businessDaysSinceDelivery := some 3, licensedCaliforniaAttorney := false, specificallyRetainedForRecovery := true} == true)

-- jail for violation (P01 P03): up to one year
#guard (maxJailMonths {requestedOrReceivedFee := true, representedAsRecoveryOfTelemarketingLoss := true, businessDaysSinceDelivery := some 6} == 12)

-- no jail at 7 days (P01 P03): no violation
#guard (maxJailMonths {requestedOrReceivedFee := true, representedAsRecoveryOfTelemarketingLoss := true, businessDaysSinceDelivery := some 7} == 0)

-- no jail for exempt attorney (P02 P03): exempt
#guard (maxJailMonths {requestedOrReceivedFee := true, representedAsRecoveryOfTelemarketingLoss := true, businessDaysSinceDelivery := none, licensedCaliforniaAttorney := true, specificallyRetainedForRecovery := true} == 0)

-- jail for unretained attorney (P02 P03): not exempt
#guard (maxJailMonths {requestedOrReceivedFee := true, representedAsRecoveryOfTelemarketingLoss := true, businessDaysSinceDelivery := none, licensedCaliforniaAttorney := true} == 12)

end CaliforniaLaw.BPC.S17512
