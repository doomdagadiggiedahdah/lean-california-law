/-!
# Business and Professions Code § 17513

Status: **passed**

## The law

Stats. 1998, Ch. 446, Sec. 2 (AB 1872, 1997-98 session). In force from 1999-01-01.

**P01** (a) It shall be unlawful for any telephonic seller to procure, either directly or through an agent, the services of any third-party delivery, courier, or other pickup service, for the purpose of obtaining a purchaser’s payment for goods sold by the telephonic seller, unless the goods are delivered before or at the same time the purchaser’s payment is obtained.

**P02** (b) Notwithstanding Section 17511.9, any person who violates subdivision (a) shall be guilty of a misdemeanor, and shall be
punished by imprisonment in a county jail for up to one year.
-/

/-!
## Choices made where the text is open

- Subdivision (b) says "any person" who violates (a) is guilty of a misdemeanor; (a) only binds a telephonic seller. I used the same unlawfulness test for both.
- Section 17511.9 is mentioned in (b) ("Notwithstanding") but is not in the text, so it was not modelled.
- If the pickup service obtains payment in a transaction with several goods, some delivered and some not, the single header flag may not capture it.
-/

/-!
## Points a checker marked as unclear or missing

- P01 'unless the goods are delivered before or at the same time the purchaser's payment is obtained' is modeled as a single Bool; the code treats any case where that fact is false as unlawful, which matches the words.
- P02 'up to one year' is modeled as a 12-month maximum; the misdemeanor classification and the 'notwithstanding Section 17511.9' override are not modeled, but they do not change the jail maximum.
-/

namespace CaliforniaLaw.BPC.S17513

/-- Facts about one telephone sale and its payment pickup. -/
structure Case where
  /-- The person is a telephonic seller (P01). -/
  isTelephonicSeller : Bool := false
  /-- The seller procured, directly or through an agent, a third-party delivery, courier or other pickup service (P01). -/
  procuredPickupService : Bool := false
  /-- The purpose was to obtain the purchaser's payment for goods sold by the seller (P01). -/
  purposeToObtainPayment : Bool := false
  /-- The goods were delivered before or at the same time the purchaser's payment was obtained (P01). -/
  goodsDeliveredBeforeOrWithPayment : Bool := false
  deriving DecidableEq, Repr

/-- Whether the seller violated subdivision (a) (P01). Does not cover other laws. -/
-- "(a) It shall be unlawful for any telephonic seller to procure, either directly or
-- through an agent, the services of any third-party delivery, courier, or other pickup
-- service, for the purpose of obtaining a purchaser's payment for goods sold by the
-- telephonic seller, unless the goods are delivered before or at the same time the
-- purchaser's payment is obtained."
def isUnlawful (c : Case) : Bool :=
  c.isTelephonicSeller && c.procuredPickupService && c.purposeToObtainPayment
    && !c.goodsDeliveredBeforeOrWithPayment

/-- Maximum county jail term, in months, for a violation (P02): 12 if unlawful, else 0. Does not cover fines or other penalties. -/
-- "(b) ... any person who violates subdivision (a) shall be guilty of a misdemeanor, and
-- shall be punished by imprisonment in a county jail for up to one year."
def maxJailMonths (c : Case) : Nat :=
  if isUnlawful c then 12 else 0

def testSale : Case :=
  { isTelephonicSeller := true, procuredPickupService := true, purposeToObtainPayment := true }

#guard isUnlawful testSale = true
#guard isUnlawful { testSale with goodsDeliveredBeforeOrWithPayment := true } = false
#guard isUnlawful { testSale with isTelephonicSeller := false } = false
#guard isUnlawful { testSale with procuredPickupService := false } = false
#guard isUnlawful { testSale with purposeToObtainPayment := false } = false
#guard isUnlawful {} = false
#guard maxJailMonths testSale = 12
#guard maxJailMonths { testSale with goodsDeliveredBeforeOrWithPayment := true } = 0
#guard maxJailMonths {} = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- pickup for payment before delivery (P01): all elements, goods not delivered
#guard (isUnlawful {isTelephonicSeller := true, procuredPickupService := true, purposeToObtainPayment := true, goodsDeliveredBeforeOrWithPayment := false} == true)

-- goods delivered before or with payment (P01): unless clause
#guard (isUnlawful {isTelephonicSeller := true, procuredPickupService := true, purposeToObtainPayment := true, goodsDeliveredBeforeOrWithPayment := true} == false)

-- not a telephonic seller (P01): applies to telephonic sellers
#guard (isUnlawful {isTelephonicSeller := false, procuredPickupService := true, purposeToObtainPayment := true} == false)

-- no pickup service procured (P01): must procure service
#guard (isUnlawful {isTelephonicSeller := true, procuredPickupService := false, purposeToObtainPayment := true} == false)

-- pickup not for payment (P01): purpose element
#guard (isUnlawful {isTelephonicSeller := true, procuredPickupService := true, purposeToObtainPayment := false} == false)

-- nothing (P01): no elements
#guard (isUnlawful {} == false)

-- jail for violation (P01 P02): up to one year
#guard (maxJailMonths {isTelephonicSeller := true, procuredPickupService := true, purposeToObtainPayment := true} == 12)

-- no jail when goods delivered (P01 P02): no violation
#guard (maxJailMonths {isTelephonicSeller := true, procuredPickupService := true, purposeToObtainPayment := true, goodsDeliveredBeforeOrWithPayment := true} == 0)

-- no jail, not seller (P02): no violation
#guard (maxJailMonths {procuredPickupService := true, purposeToObtainPayment := true} == 0)

-- no jail, no pickup (P02): no violation
#guard (maxJailMonths {isTelephonicSeller := true, purposeToObtainPayment := true} == 0)

-- delivered but not seller (P01): no violation
#guard (isUnlawful {isTelephonicSeller := false, procuredPickupService := true, purposeToObtainPayment := true, goodsDeliveredBeforeOrWithPayment := true} == false)

-- no jail, not for payment (P02): no violation
#guard (maxJailMonths {isTelephonicSeller := true, procuredPickupService := true} == 0)

end CaliforniaLaw.BPC.S17513
