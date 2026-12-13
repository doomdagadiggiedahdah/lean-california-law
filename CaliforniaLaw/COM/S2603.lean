/-!
# Commercial Code § 2603

Status: **passed**

## The law

Stats. 1963, Ch. 819. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** (1) Subject to any security interest in the buyer (subdivision (3) of Section 2711), when the seller has no agent or place of business at the market of rejection a merchant buyer is under a duty after rejection of goods in his possession or control to follow any reasonable instructions received from the seller with respect to the goods and in the absence of such instructions to make reasonable efforts to sell them for the seller’s account if they are perishable or threaten to decline in value speedily.

**P02** Instructions are not reasonable if on demand indemnity for expenses is not forthcoming.

**P03** (2) When the buyer sells goods under
subdivision (1), he is entitled to reimbursement from the seller or out of the proceeds for reasonable expenses of caring for and selling them, and if the expenses include no selling commission then to such commission as is usual in the trade or if there is none to a reasonable sum not exceeding 10 percent on the gross proceeds.

**P04** (3) In complying with this section the buyer is held only to good faith and good faith conduct hereunder is neither acceptance nor conversion nor the basis of an action for damages.
-/

/-!
## Choices made where the text is open

- P01 "Subject to any security interest in the buyer": the effect on the duties is not decided; buyerHasSecurityInterest is ignored by the rules.
- P01: unreasonable instructions are treated as "absence of such instructions", so the duty to sell applies. A court may read it differently.
- P01: the duty to sell applies if perishable OR threatening to decline speedily (read "or" as either).
- P03: a sale counts as "under subdivision (1)" only if the buyer resold and mustTryToSell holds (so a resale made while following instructions gets 0). Confirm.
- P03: if the commission paid exceeds what is usual, the paid amount is allowed as stated in the header. The 10% cap (rounded down to whole cents) applies only when no commission is usual in the trade; whether it also caps a reasonable sum that is a commission actually paid is unclear.
- P03: if a commission is already included in the expenses, the field careAndSellingExpensesCents excludes it, per the header.
- Whether the duty to follow instructions also requires the goods to be perishable or speedily declining ("if they are perishable..." may attach only to the sale duty or to both).
- How a buyer's security interest (2711(3)) changes either duty.
- Reimbursement when the buyer resold goods that were not perishable/declining (whether that is a sale "under subdivision (1)").
- Whether a selling commission actually paid is itself capped or limited to a reasonable amount.
-/

/-!
## Points a checker marked as unclear or missing

- maxReimbursementCents pays only when the buyer sold under the resale duty (mustTryToSell). If a seller's reasonable instructions told the buyer to sell, that sale might also be 'under subdivision (1)' and earn reimbursement, but the code returns 0. P01 mentions selling only for the case with no instructions, so the code's reading is fair.
- buyerHasSecurityInterest is never used. P01 makes the duties 'subject to any security interest in the buyer', but nothing in the section's text says how, so the effect cannot be computed from these facts.
- P04's good-faith standard and its protection from acceptance, conversion and damages are not modeled.
-/

namespace CaliforniaLaw.COM.S2603

/-- A buyer who rejected goods (COM 2603). -/
structure Case where
  /-- The buyer is a merchant (P01). -/
  buyerIsMerchant : Bool := true
  /-- The buyer rejected the goods (P01). -/
  goodsRejected : Bool := true
  /-- The goods are in the buyer's possession or control after rejection (P01). -/
  goodsInBuyersControl : Bool := true
  /-- The seller has an agent or place of business at the market of rejection (P01). -/
  sellerHasAgentOrPlaceAtMarket : Bool := false
  /-- The buyer has a security interest in the goods under Section 2711(3). The duties in P01 are subject to it; this file does not decide how (P01). -/
  buyerHasSecurityInterest : Bool := false
  /-- The goods are perishable (P01). -/
  goodsPerishable : Bool := false
  /-- The goods threaten to decline in value speedily (P01). -/
  goodsThreatenToDeclineSpeedily : Bool := false
  /-- The buyer received instructions from the seller about the goods (P01). -/
  instructionsReceived : Bool := false
  /-- Apart from the indemnity rule, the instructions are reasonable. One yes/no left to a court (P01). -/
  instructionsOtherwiseReasonable : Bool := true
  /-- The buyer demanded indemnity for expenses of following the instructions (P02). -/
  indemnityDemanded : Bool := false
  /-- The indemnity was forthcoming (P02). -/
  indemnityForthcoming : Bool := false
  /-- In fact the buyer resold the goods for the seller's account after rejection (P03). -/
  buyerResoldGoods : Bool := false
  /-- Reasonable expenses in cents of caring for and selling the goods, NOT counting any selling commission (P03). -/
  careAndSellingExpensesCents : Nat := 0
  /-- The buyer actually paid a selling commission (P03). -/
  sellingCommissionPaid : Bool := false
  /-- Amount in cents of selling commission actually paid, if any (P03). -/
  sellingCommissionPaidCents : Nat := 0
  /-- The trade has a usual commission for this kind of sale (P03). -/
  tradeHasUsualCommission : Bool := false
  /-- Commission in cents that is usual in the trade, or if none, a reasonable sum (P03). -/
  usualOrReasonableCommissionCents : Nat := 0
  /-- Gross proceeds in cents of the resale (P03). -/
  grossProceedsCents : Nat := 0
  deriving DecidableEq, Repr

/-- Helper: the basic conditions of subdivision (1): merchant buyer, rejected goods in his possession or control, seller has no agent or place of business at the market of rejection. -/
def baseDuty (c : Case) : Bool :=
  c.buyerIsMerchant && c.goodsRejected && c.goodsInBuyersControl && !c.sellerHasAgentOrPlaceAtMarket

/- "Instructions are not reasonable if on demand indemnity for expenses is not forthcoming." -/
/-- Helper: instructions were received, are otherwise reasonable, and are not made unreasonable by unmet indemnity demand. -/
def usableInstructions (c : Case) : Bool :=
  c.instructionsReceived && c.instructionsOtherwiseReasonable
    && !(c.indemnityDemanded && !c.indemnityForthcoming)

/- "a merchant buyer is under a duty after rejection of goods in his possession or control to follow
any reasonable instructions received from the seller with respect to the goods" (when the seller has no
agent or place of business at the market of rejection). The security-interest qualifier ("Subject to
any security interest in the buyer") is not applied; see questions. -/
/-- True when the buyer has a duty to follow the seller's reasonable instructions (P01, P02). Does not cover the security-interest limit beyond the field. -/
def mustFollowInstructions (c : Case) : Bool :=
  baseDuty c && usableInstructions c

/- "and in the absence of such instructions to make reasonable efforts to sell them for the seller's
account if they are perishable or threaten to decline in value speedily." Unreasonable instructions
are treated as absent. -/
/-- True when, without usable instructions, the buyer has a duty to make reasonable efforts to sell the goods for the seller's account (P01, P02). -/
def mustTryToSell (c : Case) : Bool :=
  baseDuty c && !usableInstructions c && (c.goodsPerishable || c.goodsThreatenToDeclineSpeedily)

/- "he is entitled to reimbursement from the seller or out of the proceeds for reasonable expenses of
caring for and selling them, and if the expenses include no selling commission then to such commission
as is usual in the trade or if there is none to a reasonable sum not exceeding 10 percent on the gross
proceeds." Commission actually paid counts as is; otherwise the usual commission; if none usual, the
reasonable sum capped at 10% of gross proceeds (rounded down). -/
/-- Most the buyer may be reimbursed, in cents, for expenses of caring for and selling plus commission (P03): commission actually paid if any, else the usual or reasonable commission (at most 10% of gross proceeds when not usual in the trade). 0 if the buyer did not sell under P01. Does not cover damages claims (P04). -/
def maxReimbursementCents (c : Case) : Nat :=
  if c.buyerResoldGoods && mustTryToSell c then
    c.careAndSellingExpensesCents +
      (if c.sellingCommissionPaid then c.sellingCommissionPaidCents
       else if c.tradeHasUsualCommission then c.usualOrReasonableCommissionCents
       else Nat.min c.usualOrReasonableCommissionCents (c.grossProceedsCents * 10 / 100))
  else 0

#guard mustFollowInstructions { instructionsReceived := true } = true
#guard mustFollowInstructions { instructionsReceived := false } = false
#guard mustFollowInstructions { instructionsReceived := true, indemnityDemanded := true, indemnityForthcoming := false } = false
#guard mustFollowInstructions { instructionsReceived := true, indemnityDemanded := true, indemnityForthcoming := true } = true
#guard mustFollowInstructions { instructionsReceived := true, sellerHasAgentOrPlaceAtMarket := true } = false
#guard mustFollowInstructions { instructionsReceived := true, buyerIsMerchant := false } = false
#guard mustTryToSell { goodsPerishable := true } = true
#guard mustTryToSell { goodsThreatenToDeclineSpeedily := true } = true
#guard mustTryToSell {} = false
#guard mustTryToSell { goodsPerishable := true, instructionsReceived := true } = false
#guard mustTryToSell { goodsPerishable := true, instructionsReceived := true, indemnityDemanded := true } = true
#guard mustTryToSell { goodsPerishable := true, sellerHasAgentOrPlaceAtMarket := true } = false
#guard maxReimbursementCents { goodsPerishable := true, buyerResoldGoods := true, careAndSellingExpensesCents := 1000, sellingCommissionPaid := true, sellingCommissionPaidCents := 300 } = 1300
#guard maxReimbursementCents { goodsPerishable := true, buyerResoldGoods := true, careAndSellingExpensesCents := 1000, tradeHasUsualCommission := true, usualOrReasonableCommissionCents := 500, grossProceedsCents := 1000 } = 1500
#guard maxReimbursementCents { goodsPerishable := true, buyerResoldGoods := true, careAndSellingExpensesCents := 1000, usualOrReasonableCommissionCents := 500, grossProceedsCents := 5000 } = 1500
#guard maxReimbursementCents { goodsPerishable := true, buyerResoldGoods := true, careAndSellingExpensesCents := 1000, usualOrReasonableCommissionCents := 501, grossProceedsCents := 5000 } = 1500
#guard maxReimbursementCents { goodsPerishable := true, buyerResoldGoods := true, careAndSellingExpensesCents := 1000, usualOrReasonableCommissionCents := 499, grossProceedsCents := 5000 } = 1499
#guard maxReimbursementCents { goodsPerishable := true, buyerResoldGoods := false, careAndSellingExpensesCents := 1000 } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- perishable, no instructions (P01): absence of instructions, perishable
#guard (mustTryToSell {goodsPerishable := true} == true)

-- declining, no instructions (P01): threaten to decline in value
#guard (mustTryToSell {goodsThreatenToDeclineSpeedily := true} == true)

-- neither perishable nor declining (P01): sale duty only for perishable/declining
#guard (mustTryToSell {} == false)

-- seller has agent at market (P01): duty only if seller has no agent
#guard (mustTryToSell {goodsPerishable := true, sellerHasAgentOrPlaceAtMarket := true} == false)

-- non-merchant buyer (P01): merchant buyer only
#guard (mustTryToSell {goodsPerishable := true, buyerIsMerchant := false} == false)

-- goods not in buyer's control (P01): goods in possession or control
#guard (mustTryToSell {goodsPerishable := true, goodsInBuyersControl := false} == false)

-- goods not rejected (P01): after rejection
#guard (mustTryToSell {goodsPerishable := true, goodsRejected := false} == false)

-- reasonable instructions received (P01): follow instructions; no sale duty
#guard (mustFollowInstructions {goodsPerishable := true, instructionsReceived := true} == true && mustTryToSell {goodsPerishable := true, instructionsReceived := true} == false)

-- indemnity demanded not forthcoming (P01 P02): instructions not reasonable
#guard (mustFollowInstructions {goodsPerishable := true, instructionsReceived := true, indemnityDemanded := true, indemnityForthcoming := false} == false)

-- indemnity unforthcoming -> must sell perishables (P01 P02): absence of reasonable instructions
#guard (mustTryToSell {goodsPerishable := true, instructionsReceived := true, indemnityDemanded := true, indemnityForthcoming := false} == true)

-- indemnity demanded and forthcoming (P01 P02): indemnity given
#guard (mustFollowInstructions {goodsPerishable := true, instructionsReceived := true, indemnityDemanded := true, indemnityForthcoming := true} == true)

-- indemnity not demanded (P02): only on demand
#guard (mustFollowInstructions {goodsPerishable := true, instructionsReceived := true, indemnityDemanded := false, indemnityForthcoming := false} == true)

-- otherwise unreasonable instructions (P01): only reasonable instructions
#guard (mustFollowInstructions {goodsPerishable := true, instructionsReceived := true, instructionsOtherwiseReasonable := false} == false && mustTryToSell {goodsPerishable := true, instructionsReceived := true, instructionsOtherwiseReasonable := false} == true)

-- no instructions -> no follow duty (P01): nothing to follow
#guard (mustFollowInstructions {goodsPerishable := true} == false)

-- instructions but seller has agent (P01): no duty when seller has agent
#guard (mustFollowInstructions {goodsPerishable := true, instructionsReceived := true, sellerHasAgentOrPlaceAtMarket := true} == false)

-- instructions, non-merchant (P01): merchant only
#guard (mustFollowInstructions {goodsPerishable := true, instructionsReceived := true, buyerIsMerchant := false} == false)

-- reimb: usual commission (P03): 5000 + 3000
#guard (maxReimbursementCents {goodsPerishable := true, buyerResoldGoods := true, careAndSellingExpensesCents := 5000, tradeHasUsualCommission := true, usualOrReasonableCommissionCents := 3000, grossProceedsCents := 100000} == 8000)

-- reimb: usual commission above 10% (P03): 10% cap only for reasonable sum
#guard (maxReimbursementCents {goodsPerishable := true, buyerResoldGoods := true, careAndSellingExpensesCents := 5000, tradeHasUsualCommission := true, usualOrReasonableCommissionCents := 15000, grossProceedsCents := 100000} == 20000)

-- reimb: reasonable sum exactly 10% (P03): not exceeding 10%: 5000 + 10000
#guard (maxReimbursementCents {goodsPerishable := true, buyerResoldGoods := true, careAndSellingExpensesCents := 5000, tradeHasUsualCommission := false, usualOrReasonableCommissionCents := 10000, grossProceedsCents := 100000} == 15000)

-- reimb: reasonable sum one over 10% (P03): capped at 10000
#guard (maxReimbursementCents {goodsPerishable := true, buyerResoldGoods := true, careAndSellingExpensesCents := 5000, tradeHasUsualCommission := false, usualOrReasonableCommissionCents := 10001, grossProceedsCents := 100000} == 15000)

-- reimb: reasonable sum one under 10% (P03): 5000 + 9999
#guard (maxReimbursementCents {goodsPerishable := true, buyerResoldGoods := true, careAndSellingExpensesCents := 5000, tradeHasUsualCommission := false, usualOrReasonableCommissionCents := 9999, grossProceedsCents := 100000} == 14999)

-- reimb: commission actually paid (P03): expenses include commission; no added usual commission
#guard (maxReimbursementCents {goodsPerishable := true, buyerResoldGoods := true, careAndSellingExpensesCents := 5000, sellingCommissionPaid := true, sellingCommissionPaidCents := 7000, tradeHasUsualCommission := true, usualOrReasonableCommissionCents := 3000, grossProceedsCents := 100000} == 12000)

-- reimb: no resale (P03): only when buyer sells
#guard (maxReimbursementCents {goodsPerishable := true, buyerResoldGoods := false, careAndSellingExpensesCents := 5000, tradeHasUsualCommission := true, usualOrReasonableCommissionCents := 3000, grossProceedsCents := 100000} == 0)

end CaliforniaLaw.COM.S2603
