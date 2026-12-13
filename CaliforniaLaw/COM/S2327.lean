/-!
# Commercial Code § 2327

Status: **passed**

## The law

Stats. 1963, Ch. 819. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** (1) Under sale on approval unless otherwise agreed

**P02** (a) Although the goods are identified to the contract the risk of loss and the title do not pass to the buyer until acceptance; and

**P03** (b) Use of the goods consistent with the purpose of trial is not acceptance but failure seasonably to notify the seller of election to return the goods is acceptance, and if the goods conform to the contract acceptance of any part is acceptance of the whole; and

**P04** (c) After due notification of election to return, the return is at the seller’s risk and expense but a merchant buyer must follow any reasonable instructions.

**P05** (2) Under a sale or return unless otherwise agreed

**P06** (a) The option to return extends to the whole or any commercial unit of the goods while in substantially their original condition, but must be exercised seasonably; and

**P07** (b) The return is at the buyer’s risk and expense.
-/

/-!
## Choices made where the text is open

- P04: what follows if a merchant buyer ignores reasonable return instructions? Modelled (as the header says) that the buyer then bears the risk; the text only says the buyer "must follow" them.
- "Unless otherwise agreed": modelled to switch off `accepted` only; `riskBearer` assumes no contrary agreement and `mayReturn` ignores it. Should it switch off more?
- P03: acts beyond trial use that are not "acceptance of part" (use inconsistent with trial) are not addressed by the text; modelled only via the field acceptedPartOtherwise.
- "Seasonably" and "reasonable" are left to a court; modelled as yes/no facts.
- Header may be missing a fact: whether a loss occurred before or after acceptance in a sale on approval (the model uses the current acceptance state).
- Merchant buyer who ignores the seller's reasonable instructions during return: P04 says the buyer "must follow" them but does not say the risk of loss shifts to the buyer.
- Nonconforming goods where the buyer accepted only part: whether that is acceptance of the goods (P03 only makes it acceptance of the whole when goods conform).
- Use of the goods not consistent with trial: P03 does not say whether that is acceptance.
- Sale or return, loss not during return: the section speaks only of the return being at the buyer's risk (P07).
- Any case with otherwiseAgreed true: the section's defaults do not decide.
-/

/-!
## Points a checker marked as unclear or missing

- accepted returns false where goods do not conform and the buyer accepted only part; P03 only says partial acceptance of conforming goods is acceptance of the whole, so whether 'the goods' are accepted is open.
- mayReturn does not consult otherwiseAgreed.
- audit 1 case 0: Reading 1: the 'but' clause only puts a duty on the merchant buyer. Its breach may give the seller damages, but the words never move the risk, so the seller still bears it (claim true). Reading 2: the 'but' qualifies the seller's risk in the same sentence, so a merchant buyer who ignores reasonable instructions loses the protection of seller's risk (claim false). The text does not say which consequence follows.
- riskBearer ignores otherwiseAgreed, though P01/P05 make every rule a default 'unless otherwise agreed'; with a contrary agreement the section gives no answer, so it is not a counterexample.
- for sale or return, riskBearer returns buyer for any loss, but P07 only speaks to risk during the return; the section is silent on risk at other times, so this goes beyond the text but cannot be contradicted by it.
-/

namespace CaliforniaLaw.COM.S2327

/-- Kind of sale (P01, P05). -/
inductive SaleKind where
  /-- Sale on approval (P01). -/
  | onApproval
  /-- Sale or return (P05). -/
  | saleOrReturn
  deriving DecidableEq, Repr

/-- Who bears a loss. -/
inductive Party where
  | seller
  | buyer
  deriving DecidableEq, Repr

/-- A sale and what has happened to the goods. -/
structure Case where
  /-- Kind of sale. -/
  kind : SaleKind := SaleKind.onApproval
  /-- True if the parties agreed otherwise than the default rules ("unless otherwise agreed", P01, P05). If true the section's defaults do not decide. -/
  otherwiseAgreed : Bool := false
  /-- True if the goods conform to the contract (P03). -/
  goodsConform : Bool := true
  /-- True if the buyer has only used the goods consistently with the purpose of trial (P03). -/
  onlyTrialUse : Bool := true
  /-- True if the buyer failed to notify the seller of election to return within a reasonable time (seasonably) (P03). -/
  failedSeasonableNotice : Bool := false
  /-- True if the buyer has accepted part of the goods by some act counting as acceptance under P03 (not mere trial use). -/
  acceptedPartOtherwise : Bool := false
  /-- True if the buyer has given due notification of election to return (P04). -/
  notifiedReturn : Bool := false
  /-- True if the loss in question happens while the goods are being returned, after due notification of return (P04). -/
  lossDuringReturn : Bool := false
  /-- True if the buyer is a merchant (P04). -/
  buyerIsMerchant : Bool := false
  /-- True if the buyer failed to follow reasonable instructions of the seller on return (P04). -/
  ignoredReasonableInstructions : Bool := false
  /-- True if the goods are in substantially their original condition (P06). -/
  originalCondition : Bool := true
  /-- True if the buyer exercised the option to return seasonably (P06). -/
  returnedSeasonably : Bool := true
  /-- True if the return covers the whole or a commercial unit of the goods (P06). -/
  returnWholeOrCommercialUnit : Bool := true
  deriving DecidableEq, Repr

/-- Has the buyer accepted the goods (the whole, if the goods conform)? Only for a sale on approval with no contrary agreement (P03). Trial use alone is not acceptance; failure to notify seasonably, or other acceptance of part where goods conform, is. Does NOT cover sale or return. -/
-- P03: "Use of the goods consistent with the purpose of trial is not acceptance but failure seasonably to notify the seller of election to return the goods is acceptance, and if the goods conform to the contract acceptance of any part is acceptance of the whole"
def accepted (c : Case) : Bool :=
  if c.kind == SaleKind.onApproval && !c.otherwiseAgreed then
    c.failedSeasonableNotice || (c.goodsConform && c.acceptedPartOtherwise)
  else false

/-- Who bears the risk of loss for a loss arising in the situation described: seller or buyer. For a sale on approval, buyer only after acceptance (P02), seller before, and seller during return after due notification (P04, but buyer if a merchant buyer ignored reasonable instructions). For sale or return, the buyer bears the return (P07). Assumes no contrary agreement. Does NOT cover title or who pays the cost of return separately. -/
-- P02: "the risk of loss and the title do not pass to the buyer until acceptance"
-- P04: "After due notification of election to return, the return is at the seller's risk and expense but a merchant buyer must follow any reasonable instructions."
-- P07: "The return is at the buyer's risk and expense."
-- Reading: a merchant buyer who ignored reasonable instructions bears the risk (header says so; the text does not state the consequence).
def riskBearer (c : Case) : Party :=
  match c.kind with
  | SaleKind.saleOrReturn => Party.buyer
  | SaleKind.onApproval =>
    if c.notifiedReturn && c.lossDuringReturn then
      (if c.buyerIsMerchant && c.ignoredReasonableInstructions then Party.buyer else Party.seller)
    else if accepted c then Party.buyer else Party.seller

/-- Whether the buyer may validly return the goods under a sale or return: option extends to the whole or a commercial unit in substantially original condition, exercised seasonably (P06). Not about who bears risk. -/
-- P06: "The option to return extends to the whole or any commercial unit of the goods while in substantially their original condition, but must be exercised seasonably"
-- Reading: otherwiseAgreed is not consulted here (header gives no instruction).
def mayReturn (c : Case) : Bool :=
  c.kind == SaleKind.saleOrReturn && c.originalCondition && c.returnedSeasonably && c.returnWholeOrCommercialUnit

#guard accepted {} == false
#guard accepted { failedSeasonableNotice := true } == true
#guard accepted { acceptedPartOtherwise := true } == true
#guard accepted { acceptedPartOtherwise := true, goodsConform := false } == false
#guard accepted { onlyTrialUse := true, failedSeasonableNotice := false } == false
#guard accepted { kind := SaleKind.saleOrReturn, failedSeasonableNotice := true } == false
#guard accepted { otherwiseAgreed := true, failedSeasonableNotice := true } == false
#guard riskBearer {} == Party.seller
#guard riskBearer { failedSeasonableNotice := true } == Party.buyer
#guard riskBearer { notifiedReturn := true, lossDuringReturn := true } == Party.seller
#guard riskBearer { notifiedReturn := true, lossDuringReturn := true, buyerIsMerchant := true, ignoredReasonableInstructions := true } == Party.buyer
#guard riskBearer { notifiedReturn := true, lossDuringReturn := true, buyerIsMerchant := false, ignoredReasonableInstructions := true } == Party.seller
#guard riskBearer { kind := SaleKind.saleOrReturn } == Party.buyer
#guard mayReturn { kind := SaleKind.saleOrReturn } == true
#guard mayReturn { kind := SaleKind.saleOrReturn, originalCondition := false } == false
#guard mayReturn { kind := SaleKind.saleOrReturn, returnedSeasonably := false } == false
#guard mayReturn { kind := SaleKind.saleOrReturn, returnWholeOrCommercialUnit := false } == false
#guard mayReturn {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- on approval, trial use only, nothing else (P01 P03): use consistent with the purpose of trial is not acceptance
#guard (accepted {} == false)

-- on approval, failed to notify seasonably (P03): failure seasonably to notify of election to return is acceptance
#guard (accepted { failedSeasonableNotice := true } == true)

-- on approval, failed to notify, goods nonconforming (P03): failure to notify is acceptance regardless of conformity
#guard (accepted { failedSeasonableNotice := true, goodsConform := false } == true)

-- on approval, accepted part, goods conform (P03): if goods conform, acceptance of any part is acceptance of the whole
#guard (accepted { acceptedPartOtherwise := true } == true)

-- on approval, notified return in time, trial use only (P03 P04): trial use plus seasonable notice of return is not acceptance
#guard (accepted { notifiedReturn := true } == false)

-- risk before acceptance on approval (P02): risk does not pass to buyer until acceptance
#guard (riskBearer {} == Party.seller)

-- risk after acceptance by silence (P02 P03): failure to notify is acceptance, so risk has passed
#guard (riskBearer { failedSeasonableNotice := true } == Party.buyer)

-- risk after acceptance of part, conforming (P02 P03): acceptance of part is acceptance of whole; risk passes on acceptance
#guard (riskBearer { acceptedPartOtherwise := true } == Party.buyer)

-- on approval, loss during return after notice (P04): after due notification the return is at the seller's risk
#guard (riskBearer { notifiedReturn := true, lossDuringReturn := true } == Party.seller)

-- on approval, merchant buyer followed instructions, loss in return (P04): return at seller's risk; merchant buyer obeyed reasonable instructions
#guard (riskBearer { notifiedReturn := true, lossDuringReturn := true, buyerIsMerchant := true } == Party.seller)

-- sale or return, loss during return (P05 P07): under sale or return the return is at the buyer's risk
#guard (riskBearer { kind := SaleKind.saleOrReturn, notifiedReturn := true, lossDuringReturn := true } == Party.buyer)

-- sale or return, whole, original condition, seasonable (P06): all conditions of the option met
#guard (mayReturn { kind := SaleKind.saleOrReturn } == true)

-- sale or return, not original condition (P06): option only while goods in substantially original condition
#guard (mayReturn { kind := SaleKind.saleOrReturn, originalCondition := false } == false)

-- sale or return, not seasonable (P06): option must be exercised seasonably
#guard (mayReturn { kind := SaleKind.saleOrReturn, returnedSeasonably := false } == false)

-- sale or return, part that is not a commercial unit (P06): option extends only to the whole or a commercial unit
#guard (mayReturn { kind := SaleKind.saleOrReturn, returnWholeOrCommercialUnit := false } == false)

-- sale or return, damaged and late (P06): both conditions fail
#guard (mayReturn { kind := SaleKind.saleOrReturn, originalCondition := false, returnedSeasonably := false } == false)

end CaliforniaLaw.COM.S2327
