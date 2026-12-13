/-!
# Civil Code § 1694.4

Status: **passed**

## The law

Stats. 1989, Ch. 138, Sec. 1 (AB 320, 1989-90 session). In force from 1990-01-01.

**P01** (a) Any contract for dating services which does not comply with this chapter is void and unenforceable.

**P02** (b) Any contract for dating services entered into under willful and fraudulent or misleading information or advertisements of the seller is void and unenforceable.

**P03** (c) Any buyer injured by a violation of this chapter may bring an action for the recovery of damages in a court of competent jurisdiction.

**P04** Judgment may be entered for three times the amount at which the actual damages are assessed.

**P05** Reasonable attorney fees may be awarded to the prevailing party.

**P06** (d) Notwithstanding the provisions of any contract to the contrary, whenever the contract price is payable in installments and the buyer is relieved from making further payments or entitled to a refund under this chapter, the buyer shall be entitled to receive a refund or refund credit of that portion of the cash price as is allocable to the services not actually received by the buyer.

**P07** The refund of any finance charge shall be computed according to the “sum of the balance method,” also known as the “Rule of 78.”

**P08** (e) Any waiver by the buyer of this chapter is void and unenforceable.
-/

/-!
## Choices made where the text is open

- "Judgment may be entered for three times" is modelled as the maximum (3 x actual damages); the court may award less. Please confirm.
- A waiver by the buyer (P08) has no effect on any result here. Should a waiver ever change the outcome of the other rules?
- Rounding of the Rule of 78 refund is down, as the header says. The law itself does not say how to round.
- The finance-charge refund uses r = installments remaining (n minus elapsed). Whether "elapsed" counts a partly used installment is not stated.
- Whether a buyer's waiver of the chapter, by itself, makes an otherwise compliant contract noncompliant (and so void under (a)).
- Installments elapsed greater than total installments: how the Rule of 78 refund should be computed.
-/

/-!
## Points a checker marked as unclear or missing

- P05 attorney fees (discretionary, available to either prevailing party) are not modeled.
-/

namespace CaliforniaLaw.CIV.S1694_4

/-- Facts about one dating-services contract. All money is in cents. -/
structure Case where
  /-- The contract complies with the chapter (P01). -/
  complies : Bool := true
  /-- The contract was entered under willful and fraudulent or misleading information or advertisements of the seller (P02). -/
  fraudulentOrMisleading : Bool := false
  /-- The buyer was injured by a violation of the chapter (P03). -/
  buyerInjuredByViolation : Bool := false
  /-- Actual damages as assessed, in cents (P04). -/
  actualDamages : Nat := 0
  /-- The contract price is payable in installments (P06). -/
  payableInInstallments : Bool := false
  /-- The buyer is relieved from making further payments or entitled to a refund under the chapter (P06). -/
  buyerRelievedOrEntitledToRefund : Bool := false
  /-- The part of the cash price allocable to services not actually received by the buyer, in cents (P06). -/
  cashPriceAllocableToUnreceivedServices : Nat := 0
  /-- Total finance charge on the contract, in cents (P07). -/
  totalFinanceCharge : Nat := 0
  /-- Number of monthly installments in the full term (P07). -/
  totalInstallments : Nat := 0
  /-- Number of monthly installments already elapsed/paid when the buyer is relieved (P07). -/
  installmentsElapsed : Nat := 0
  /-- The buyer waived the chapter (P08). -/
  buyerWaivedChapter : Bool := false
  deriving DecidableEq, Repr

/-- Whether the contract is void and unenforceable under (a) or (b) (P01, P02). Does NOT cover the waiver's own effect. -/
-- (a) "Any contract for dating services which does not comply with this chapter is void and unenforceable."
-- (b) "Any contract ... entered into under willful and fraudulent or misleading information or advertisements of the seller is void and unenforceable."
def contractVoid (c : Case) : Bool :=
  !c.complies || c.fraudulentOrMisleading

/-- Maximum judgment for damages in cents: three times actual damages if the buyer was injured by a violation (P03, P04); 0 if not injured. Does NOT cover attorney fees (discretionary, P05). -/
-- (c) "Any buyer injured by a violation of this chapter may bring an action ... Judgment may be entered for three times the amount at which the actual damages are assessed."
def maxDamagesJudgment (c : Case) : Nat :=
  if c.buyerInjuredByViolation then 3 * c.actualDamages else 0

/-- Whether subdivision (d) applies: installments and the buyer relieved or entitled to a refund. -/
def refundApplies (c : Case) : Bool :=
  c.payableInInstallments && c.buyerRelievedOrEntitledToRefund

/-- Cash-price refund or refund credit in cents under (d): the allocable portion for unreceived services when payable in installments and the buyer is relieved or entitled to a refund; else 0 (P06). Does NOT cover finance charges. -/
-- (d) "whenever the contract price is payable in installments and the buyer is relieved from making further payments or entitled to a refund under this chapter, the buyer shall be entitled to receive a refund or refund credit of that portion of the cash price as is allocable to the services not actually received by the buyer."
-- Reading: "or" joins the two buyer conditions; the installment condition is also required ("and").
def cashPriceRefund (c : Case) : Nat :=
  if refundApplies c then c.cashPriceAllocableToUnreceivedServices else 0

/-- Finance charge refund in cents under the Rule of 78 (sum of the balance method), rounded down, when the cash-price refund applies: total finance charge * r(r+1) / (n(n+1)) where n = total installments, r = n minus elapsed (P07); 0 if (d) does not apply or n = 0. -/
-- "The refund of any finance charge shall be computed according to the 'sum of the balance method,' also known as the 'Rule of 78.'"
def financeChargeRefund (c : Case) : Nat :=
  if refundApplies c && decide (0 < c.totalInstallments) then
    let n := c.totalInstallments
    let r := n - c.installmentsElapsed
    c.totalFinanceCharge * (r * (r + 1)) / (n * (n + 1))
  else 0

#guard contractVoid {} = false
#guard contractVoid { complies := false } = true
#guard contractVoid { fraudulentOrMisleading := true } = true
#guard maxDamagesJudgment { buyerInjuredByViolation := true, actualDamages := 1000 } = 3000
#guard maxDamagesJudgment { buyerInjuredByViolation := false, actualDamages := 1000 } = 0
#guard maxDamagesJudgment { buyerInjuredByViolation := true, actualDamages := 0 } = 0
#guard cashPriceRefund { payableInInstallments := true, buyerRelievedOrEntitledToRefund := true, cashPriceAllocableToUnreceivedServices := 700 } = 700
#guard cashPriceRefund { payableInInstallments := false, buyerRelievedOrEntitledToRefund := true, cashPriceAllocableToUnreceivedServices := 700 } = 0
#guard cashPriceRefund { payableInInstallments := true, buyerRelievedOrEntitledToRefund := false, cashPriceAllocableToUnreceivedServices := 700 } = 0
#guard financeChargeRefund { payableInInstallments := true, buyerRelievedOrEntitledToRefund := true, totalFinanceCharge := 1000, totalInstallments := 12, installmentsElapsed := 0 } = 1000
#guard financeChargeRefund { payableInInstallments := true, buyerRelievedOrEntitledToRefund := true, totalFinanceCharge := 1000, totalInstallments := 12, installmentsElapsed := 6 } = 269
#guard financeChargeRefund { payableInInstallments := true, buyerRelievedOrEntitledToRefund := true, totalFinanceCharge := 1000, totalInstallments := 12, installmentsElapsed := 11 } = 12
#guard financeChargeRefund { payableInInstallments := true, buyerRelievedOrEntitledToRefund := true, totalFinanceCharge := 1000, totalInstallments := 12, installmentsElapsed := 12 } = 0
#guard financeChargeRefund { payableInInstallments := true, buyerRelievedOrEntitledToRefund := true, totalFinanceCharge := 1000, totalInstallments := 0 } = 0
#guard financeChargeRefund { payableInInstallments := false, buyerRelievedOrEntitledToRefund := true, totalFinanceCharge := 1000, totalInstallments := 12 } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- compliant, honest contract not void (P01 P02): neither (a) nor (b)
#guard (contractVoid {} == false)

-- noncompliant contract void (P01): (a)
#guard (contractVoid {complies := false} == true)

-- fraudulent inducement void (P02): (b)
#guard (contractVoid {fraudulentOrMisleading := true} == true)

-- both noncompliant and fraudulent (P01 P02): either suffices
#guard (contractVoid {complies := false, fraudulentOrMisleading := true} == true)

-- noncompliant contract with buyer waiver still void (P01 P08): waiver is void
#guard (contractVoid {complies := false, buyerWaivedChapter := true} == true)

-- treble damages (P03 P04): three times 1000
#guard (maxDamagesJudgment {buyerInjuredByViolation := true, actualDamages := 1000} == 3000)

-- treble damages odd amount (P04): 3 x 12345 = 37035
#guard (maxDamagesJudgment {buyerInjuredByViolation := true, actualDamages := 12345} == 37035)

-- not injured no damages (P03): only injured buyer may sue
#guard (maxDamagesJudgment {buyerInjuredByViolation := false, actualDamages := 1000} == 0)

-- injured with zero actual damages (P04): 3 x 0
#guard (maxDamagesJudgment {buyerInjuredByViolation := true, actualDamages := 0} == 0)

-- installment refund of unreceived services (P06): portion allocable to services not received
#guard (cashPriceRefund {payableInInstallments := true, buyerRelievedOrEntitledToRefund := true, cashPriceAllocableToUnreceivedServices := 5000} == 5000)

-- installments but not relieved (P06): both conditions needed
#guard (cashPriceRefund {payableInInstallments := true, buyerRelievedOrEntitledToRefund := false, cashPriceAllocableToUnreceivedServices := 5000} == 0)

-- relieved but not installments (P06): (d) applies only to installment contracts
#guard (cashPriceRefund {payableInInstallments := false, buyerRelievedOrEntitledToRefund := true, cashPriceAllocableToUnreceivedServices := 5000} == 0)

-- Rule of 78, nothing elapsed (P06 P07): 7800*12*13/(12*13) = 7800
#guard (financeChargeRefund {payableInInstallments := true, buyerRelievedOrEntitledToRefund := true, totalFinanceCharge := 7800, totalInstallments := 12, installmentsElapsed := 0} == 7800)

-- Rule of 78, one elapsed (P07): 7800*132/156 = 6600
#guard (financeChargeRefund {payableInInstallments := true, buyerRelievedOrEntitledToRefund := true, totalFinanceCharge := 7800, totalInstallments := 12, installmentsElapsed := 1} == 6600)

-- Rule of 78, half elapsed (P07): 7800*42/156 = 2100
#guard (financeChargeRefund {payableInInstallments := true, buyerRelievedOrEntitledToRefund := true, totalFinanceCharge := 7800, totalInstallments := 12, installmentsElapsed := 6} == 2100)

-- Rule of 78, all elapsed (P07): r = 0
#guard (financeChargeRefund {payableInInstallments := true, buyerRelievedOrEntitledToRefund := true, totalFinanceCharge := 7800, totalInstallments := 12, installmentsElapsed := 12} == 0)

-- Rule of 78 rounds down (P07): 132000/156 = 846.15, rounded down
#guard (financeChargeRefund {payableInInstallments := true, buyerRelievedOrEntitledToRefund := true, totalFinanceCharge := 1000, totalInstallments := 12, installmentsElapsed := 1} == 846)

-- finance refund when (d) does not apply (P06 P07): not relieved
#guard (financeChargeRefund {payableInInstallments := true, buyerRelievedOrEntitledToRefund := false, totalFinanceCharge := 7800, totalInstallments := 12, installmentsElapsed := 1} == 0)

-- finance refund with zero installments (P07): n = 0
#guard (financeChargeRefund {payableInInstallments := true, buyerRelievedOrEntitledToRefund := true, totalFinanceCharge := 7800, totalInstallments := 0, installmentsElapsed := 0} == 0)

end CaliforniaLaw.CIV.S1694_4
