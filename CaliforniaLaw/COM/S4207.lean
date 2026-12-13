/-!
# Commercial Code § 4207

Status: **passed**

## The law

Stats. 1996, Ch. 316, Sec. 5 (SB 1742, 1995-96 session). In force from 1997-01-01.

**P01** (a) A customer or collecting bank that transfers an item and receives a settlement or other consideration warrants to the transferee and to any subsequent collecting bank that all of the following are applicable:

**P02** (1) The warrantor is a person entitled to enforce the item.

**P03** (2) All signatures on the item are authentic and authorized.

**P04** (3) The item has not been altered.

**P05** (4) The item is not subject to a defense or claim in recoupment (subdivision (a) of Section 3305) of any party that can be asserted against the warrantor.

**P06** (5) The warrantor has no knowledge of any insolvency proceeding commenced with respect to the maker or acceptor or, in the case of an unaccepted draft, the drawer.

**P07** (6) If the item is a demand draft, creation of the item according to the terms on its face was authorized by the person
identified as drawer.

**P08** (b) If an item is dishonored, a customer or collecting bank transferring the item and receiving settlement or other consideration is obliged to pay the amount due on the item (1) according to the terms of the item at the time it was transferred, or (2) if the transfer was of an incomplete item, according to its terms when completed as stated in Sections 3115 and 3407.

**P09** The obligation of a transferor is owed to the transferee and to any subsequent collecting bank that takes the item in good faith.

**P10** A transferor cannot disclaim its obligation under this subdivision by an indorsement stating that it is made “without recourse” or otherwise disclaiming liability.

**P11** (c) A person to whom the warranties under subdivision (a) are made and who took the item in good faith may recover from the warrantor as damages for breach of warranty an amount equal to the loss suffered as a result of the breach, but not more than the amount of the item plus
expenses and loss of interest incurred as a result of the breach.

**P12** (d) The warranties stated in subdivision (a) cannot be disclaimed with respect to checks.

**P13** Unless notice of a claim for breach of warranty is given to the warrantor within 30 days after the claimant has reason to know of the breach and the identity of the warrantor, the warrantor is discharged to the extent of any loss caused by the delay in giving notice of the claim.

**P14** (e) A cause of action for breach of warranty under this section accrues when the claimant has reason to know of the breach.

**P15** (f) If the warranty in paragraph (6) of subdivision (a) is not given by a transferor or collecting bank under applicable conflict of law rules, then the warranty is not given to that transferor when that transferor is a transferee nor to any prior collecting bank of that transferee.
-/

/-!
## Choices made where the text is open

- If notice was never given at all, I treat the delay as late (same as over 30 days) and subtract lossCausedByDelayCents. The text only discharges the warrantor "to the extent of any loss caused by the delay".
- I subtract the delay loss from the loss first, then apply the cap (item amount plus expenses plus lost interest), as the header says. The text of (c) does not say which order.
- P13 sits in subdivision (d) after the check rule; I read the notice rule as applying to all items, not only checks.
- "Not more than the amount of the item plus expenses and loss of interest": I read the cap as item + expenses + interest, not a cap on loss alone.
- Warranty (6) is checked only for demand drafts and only if it is given to the claimant (P15).
- Claimant role "other" gets nothing. The text says warranties run to the transferee and subsequent collecting banks.
- Header may be missing: the claimant's own good faith is a single fact; no fact for whether a prior collecting bank (P15) is the claimant, folded into warranty6NotGivenToClaimant.
- Loss caused by delay larger than the total loss: the result after subtraction is not stated.
-/

/-!
## Points a checker marked as unclear or missing

- P11 cap versus P13 discharge order. The code removes the delay-caused loss first and then caps (loss 1200, cap 1000, delay 500 gives 700). Capping first and then discharging would give 500. The text does not fix the order, and the code's order is a fair reading.
- P15 is reduced to one flag, warranty6NotGivenToClaimant. That is a fair simplification.
- P08-P10 (duty to pay on dishonor, not disclaimable by 'without recourse') and P14 (accrual) are not modelled.
-/

namespace CaliforniaLaw.COM.S4207

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- How the claimant stands to the warrantor (P01). -/
inductive ClaimantRole where
  /-- The warrantor's transferee (P01). -/
  | transferee
  /-- A collecting bank subsequent to the warrantor (P01). -/
  | subsequentCollectingBank
  /-- Anyone else, including a prior party. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about a claim for breach of transfer warranty on an item, against one warrantor (P01-P15). -/
structure Case where
  /-- Date the warrantor transferred the item. The section is in force from 1997-01-01 (P01). -/
  transferDate : Date := { year := 2000 }
  /-- The warrantor is a customer or collecting bank that transferred the item (P01). -/
  warrantorTransferredItem : Bool := true
  /-- The warrantor received a settlement or other consideration for the transfer (P01). -/
  warrantorReceivedConsideration : Bool := true
  /-- The claimant's role relative to the warrantor (P01). -/
  claimantRole : ClaimantRole := .transferee
  /-- The claimant took the item in good faith (P11). -/
  claimantGoodFaith : Bool := true
  /-- The warrantor is a person entitled to enforce the item (P02). -/
  warrantorEntitledToEnforce : Bool := true
  /-- All signatures on the item are authentic and authorized (P03). -/
  allSignaturesAuthentic : Bool := true
  /-- The item has not been altered (P04). -/
  itemUnaltered : Bool := true
  /-- The item is subject to a defense or claim in recoupment (Section 3305(a)) of any party that can be
  asserted against the warrantor (P05). -/
  subjectToDefenseOrRecoupment : Bool := false
  /-- The warrantor had knowledge of an insolvency proceeding commenced with respect to the maker or
  acceptor or, for an unaccepted draft, the drawer (P06). Mere existence of the proceeding without the
  warrantor's knowledge is false. -/
  warrantorKnewOfInsolvency : Bool := false
  /-- The item is a demand draft (P07). -/
  isDemandDraft : Bool := false
  /-- For a demand draft: its creation according to its face terms was authorized by the person
  identified as drawer (P07). Ignored if not a demand draft. -/
  demandDraftCreationAuthorized : Bool := true
  /-- Under applicable conflict of law rules, the P07 (a)(6) warranty is not given to this claimant
  (P15). -/
  warranty6NotGivenToClaimant : Bool := false
  /-- The item is a check (a demand draft is a check) (P12). -/
  isCheck : Bool := false
  /-- The (a) warranties were validly disclaimed. Has no effect if the item is a check (P12). -/
  warrantiesDisclaimed : Bool := false
  /-- Loss suffered as a result of the breach, in cents (P11). -/
  lossCents : Nat := 0
  /-- Face amount of the item, in cents (P11). -/
  itemAmountCents : Nat := 0
  /-- Expenses incurred as a result of the breach, in cents (P11). -/
  expensesCents : Nat := 0
  /-- Loss of interest incurred as a result of the breach, in cents (P11). -/
  interestLossCents : Nat := 0
  /-- Notice of the claim was given to the warrantor (P13). -/
  noticeGiven : Bool := true
  /-- Days from when the claimant had reason to know of the breach and the warrantor's identity until
  notice was given (P13). -/
  noticeDays : Nat := 0
  /-- Part of the loss, in cents, caused by the delay in giving notice (P13). -/
  lossCausedByDelayCents : Nat := 0
  deriving DecidableEq, Repr

/- Helper: does the section apply?
   "(a) A customer or collecting bank that transfers an item and receives a settlement or other consideration
   warrants to the transferee and to any subsequent collecting bank ..."
   "(c) A person to whom the warranties under subdivision (a) are made and who took the item in good faith may recover ..."
   "(d) The warranties stated in subdivision (a) cannot be disclaimed with respect to checks."
   In force from 1997-01-01, so year >= 1997 is equivalent. -/
def applies (c : Case) : Bool :=
  decide (1997 ≤ c.transferDate.year) && c.warrantorTransferredItem && c.warrantorReceivedConsideration
    && (match c.claimantRole with
        | .other => false
        | _ => true)
    && c.claimantGoodFaith
    && !(c.warrantiesDisclaimed && !c.isCheck)

/- Helper: is at least one of warranties (1)-(6) breached?
   "(1) The warrantor is a person entitled to enforce the item. (2) All signatures ... authentic and authorized.
   (3) The item has not been altered. (4) not subject to a defense or claim in recoupment ...
   (5) no knowledge of any insolvency proceeding ... (6) If the item is a demand draft, creation ... was authorized."
   (6) counts only for demand drafts and only when given to the claimant (subdivision (f)). -/
def breachFound (c : Case) : Bool :=
  !c.warrantorEntitledToEnforce || !c.allSignaturesAuthentic || !c.itemUnaltered
    || c.subjectToDefenseOrRecoupment || c.warrantorKnewOfInsolvency
    || (c.isDemandDraft && !c.demandDraftCreationAuthorized && !c.warranty6NotGivenToClaimant)

/- Helper: notice not given within 30 days.
   "Unless notice of a claim ... is given to the warrantor within 30 days after the claimant has reason to know
   of the breach and the identity of the warrantor, the warrantor is discharged to the extent of any loss caused
   by the delay in giving notice of the claim." Exactly 30 days is in time. -/
def lateNotice (c : Case) : Bool :=
  !c.noticeGiven || decide (30 < c.noticeDays)

/-- Damages in cents the claimant may recover from the warrantor for breach of a subdivision (a)
warranty. Defined as: 0 unless the section applies (transfer on or after 1997-01-01, warrantor
transferred and received consideration, claimant is transferee or subsequent collecting bank and took
in good faith, not validly disclaimed) and at least one of warranties (1)-(6) was breached (warranty (6)
only for demand drafts and only if given to the claimant). Otherwise: the loss, minus the loss caused by
delay if notice was not given within 30 days, and then capped at item amount plus expenses plus lost
interest (subtract first, cap second). Does NOT cover (b) dishonor obligation or accrual of the cause
of action. -/
/- "(c) ... may recover from the warrantor as damages for breach of warranty an amount equal to the loss suffered
   as a result of the breach, but not more than the amount of the item plus expenses and loss of interest
   incurred as a result of the breach." -/
def recoverableDamagesCents (c : Case) : Nat :=
  if applies c && breachFound c then
    let afterDelay := if lateNotice c then c.lossCents - c.lossCausedByDelayCents else c.lossCents
    min afterDelay (c.itemAmountCents + c.expensesCents + c.interestLossCents)
  else 0

#guard recoverableDamagesCents {} = 0
#guard recoverableDamagesCents { warrantorEntitledToEnforce := false, lossCents := 100, itemAmountCents := 1000 } = 100
#guard recoverableDamagesCents { warrantorEntitledToEnforce := false, lossCents := 5000, itemAmountCents := 1000, expensesCents := 50, interestLossCents := 25 } = 1075
#guard recoverableDamagesCents { warrantorEntitledToEnforce := false, lossCents := 1075, itemAmountCents := 1000, expensesCents := 50, interestLossCents := 25 } = 1075
#guard recoverableDamagesCents { warrantorEntitledToEnforce := false, lossCents := 1076, itemAmountCents := 1000, expensesCents := 50, interestLossCents := 25 } = 1075
#guard recoverableDamagesCents { warrantorEntitledToEnforce := false, lossCents := 500, itemAmountCents := 1000, noticeDays := 30, lossCausedByDelayCents := 200 } = 500
#guard recoverableDamagesCents { warrantorEntitledToEnforce := false, lossCents := 500, itemAmountCents := 1000, noticeDays := 31, lossCausedByDelayCents := 200 } = 300
#guard recoverableDamagesCents { warrantorEntitledToEnforce := false, lossCents := 1200, itemAmountCents := 1000, noticeDays := 31, lossCausedByDelayCents := 500 } = 700
#guard recoverableDamagesCents { warrantorEntitledToEnforce := false, lossCents := 100, itemAmountCents := 1000, noticeDays := 40, lossCausedByDelayCents := 500 } = 0
#guard recoverableDamagesCents { transferDate := { year := 1996, month := 12, day := 31 }, itemUnaltered := false, lossCents := 100, itemAmountCents := 1000 } = 0
#guard recoverableDamagesCents { transferDate := { year := 1997, month := 1, day := 1 }, itemUnaltered := false, lossCents := 100, itemAmountCents := 1000 } = 100
#guard recoverableDamagesCents { itemUnaltered := false, warrantiesDisclaimed := true, lossCents := 100, itemAmountCents := 1000 } = 0
#guard recoverableDamagesCents { itemUnaltered := false, warrantiesDisclaimed := true, isCheck := true, lossCents := 100, itemAmountCents := 1000 } = 100
#guard recoverableDamagesCents { itemUnaltered := false, claimantRole := .other, lossCents := 100, itemAmountCents := 1000 } = 0
#guard recoverableDamagesCents { isDemandDraft := true, demandDraftCreationAuthorized := false, lossCents := 100, itemAmountCents := 1000 } = 100
#guard recoverableDamagesCents { isDemandDraft := true, demandDraftCreationAuthorized := false, warranty6NotGivenToClaimant := true, lossCents := 100, itemAmountCents := 1000 } = 0
#guard recoverableDamagesCents { demandDraftCreationAuthorized := false, lossCents := 100, itemAmountCents := 1000 } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no breach (P01 P11): no warranty breached
#guard (recoverableDamagesCents {lossCents := 1000, itemAmountCents := 5000} == 0)

-- altered item, loss under cap (P04 P11): loss suffered, under amount of item
#guard (recoverableDamagesCents {itemUnaltered := false, lossCents := 1000, itemAmountCents := 5000} == 1000)

-- loss above cap (P11): cap 5000+300+200 = 5500
#guard (recoverableDamagesCents {itemUnaltered := false, lossCents := 10000, itemAmountCents := 5000, expensesCents := 300, interestLossCents := 200} == 5500)

-- loss exactly at cap (P11): equals cap
#guard (recoverableDamagesCents {itemUnaltered := false, lossCents := 5500, itemAmountCents := 5000, expensesCents := 300, interestLossCents := 200} == 5500)

-- loss one over cap (P11): capped at 5500
#guard (recoverableDamagesCents {itemUnaltered := false, lossCents := 5501, itemAmountCents := 5000, expensesCents := 300, interestLossCents := 200} == 5500)

-- loss one under cap (P11): under cap
#guard (recoverableDamagesCents {itemUnaltered := false, lossCents := 5499, itemAmountCents := 5000, expensesCents := 300, interestLossCents := 200} == 5499)

-- forged signature, no good faith (P03 P11): must have taken item in good faith
#guard (recoverableDamagesCents {allSignaturesAuthentic := false, claimantGoodFaith := false, lossCents := 1000, itemAmountCents := 5000} == 0)

-- claimant is other party (P01): warranties run only to transferee and subsequent collecting bank
#guard (recoverableDamagesCents {allSignaturesAuthentic := false, claimantRole := .other, lossCents := 1000, itemAmountCents := 5000} == 0)

-- subsequent collecting bank (P01 P11): warranty to any subsequent collecting bank
#guard (recoverableDamagesCents {warrantorEntitledToEnforce := false, claimantRole := .subsequentCollectingBank, lossCents := 1000, itemAmountCents := 5000} == 1000)

-- no consideration received (P01): warranties only by transferor receiving settlement or consideration
#guard (recoverableDamagesCents {itemUnaltered := false, warrantorReceivedConsideration := false, lossCents := 1000, itemAmountCents := 5000} == 0)

-- transfer 1996-12-31 (P01): before in-force date
#guard (recoverableDamagesCents {transferDate := {year := 1996, month := 12, day := 31}, itemUnaltered := false, lossCents := 1000, itemAmountCents := 5000} == 0)

-- transfer 1997-01-01 (P01): on in-force date
#guard (recoverableDamagesCents {transferDate := {year := 1997, month := 1, day := 1}, itemUnaltered := false, lossCents := 1000, itemAmountCents := 5000} == 1000)

-- disclaimed, not a check (P12): warranties validly disclaimed
#guard (recoverableDamagesCents {itemUnaltered := false, warrantiesDisclaimed := true, isCheck := false, lossCents := 1000, itemAmountCents := 5000} == 0)

-- disclaimed, check (P12): cannot be disclaimed for checks
#guard (recoverableDamagesCents {itemUnaltered := false, warrantiesDisclaimed := true, isCheck := true, lossCents := 1000, itemAmountCents := 5000} == 1000)

-- notice on day 30 (P13): notice within 30 days, no discharge
#guard (recoverableDamagesCents {itemUnaltered := false, noticeDays := 30, lossCausedByDelayCents := 300, lossCents := 1000, itemAmountCents := 5000} == 1000)

-- notice on day 31 (P13): discharged to extent of loss caused by delay: 1000-300
#guard (recoverableDamagesCents {itemUnaltered := false, noticeDays := 31, lossCausedByDelayCents := 300, lossCents := 1000, itemAmountCents := 5000} == 700)

-- no notice given (P13): notice not given within 30 days
#guard (recoverableDamagesCents {itemUnaltered := false, noticeGiven := false, lossCausedByDelayCents := 300, lossCents := 1000, itemAmountCents := 5000} == 700)

-- late notice, subtract then cap (cap binds) (P11 P13): 6000-1000 = 5000, capped at 4500
#guard (recoverableDamagesCents {itemUnaltered := false, noticeDays := 40, lossCausedByDelayCents := 1000, lossCents := 6000, itemAmountCents := 4000, expensesCents := 500} == 4500)

-- late notice, subtract then cap (cap not binding) (P11 P13): 6000-2000 = 4000, under cap 4500
#guard (recoverableDamagesCents {itemUnaltered := false, noticeDays := 40, lossCausedByDelayCents := 2000, lossCents := 6000, itemAmountCents := 4000, expensesCents := 500} == 4000)

-- demand draft unauthorized (P07): warranty (6) breached
#guard (recoverableDamagesCents {isDemandDraft := true, demandDraftCreationAuthorized := false, lossCents := 1000, itemAmountCents := 5000} == 1000)

-- demand draft unauthorized, warranty 6 not given (P07 P15): warranty (6) not given to claimant
#guard (recoverableDamagesCents {isDemandDraft := true, demandDraftCreationAuthorized := false, warranty6NotGivenToClaimant := true, lossCents := 1000, itemAmountCents := 5000} == 0)

-- not a demand draft, flag false ignored (P07): warranty (6) only for demand drafts
#guard (recoverableDamagesCents {isDemandDraft := false, demandDraftCreationAuthorized := false, lossCents := 1000, itemAmountCents := 5000} == 0)

-- warrantor knew of insolvency (P06): warranty (5) breached
#guard (recoverableDamagesCents {warrantorKnewOfInsolvency := true, lossCents := 1000, itemAmountCents := 5000} == 1000)

-- subject to defense (P05): warranty (4) breached
#guard (recoverableDamagesCents {subjectToDefenseOrRecoupment := true, lossCents := 1000, itemAmountCents := 5000} == 1000)

end CaliforniaLaw.COM.S4207
