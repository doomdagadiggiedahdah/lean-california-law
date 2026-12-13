/-!
# Code of Civil Procedure § 116.860

Status: **passed**

## The law

Stats. 2005, Ch. 75, Sec. 25 (AB 145, 2005-06 session). In force from 2006-01-01.

**P01** (a) A judgment debtor who desires to make payment to the court in which the judgment was entered may file a request to make payment, which shall be made on a form approved or adopted by the Judicial Council.

**P02** (b) Upon the filing of the request to make payment and the payment to the clerk of the amount of the judgment and any accrued interest and costs after judgment, plus any required fee authorized by this section, the clerk shall enter
satisfaction of the judgment and shall remit payment to the judgment creditor as provided in this section.

**P03** (c) If partial payment of the judgment has been made to the judgment creditor, and the judgment debtor files the declaration and evidence of partial payment described in subdivision (d) of Section 116.850, the clerk shall enter satisfaction of the judgment upon receipt by the clerk of the balance owing on the judgment, including any accrued interest and costs after judgment, and the fee required by this section.

**P04** (d) If payment is made by means other than money order, certified or cashier’s check, or cash, entry of satisfaction of the judgment shall be delayed for 30 days.

**P05** (e) The clerk shall notify the judgment creditor, at his or her last known address, that the judgment debtor has satisfied the judgment by
making payment to the court.

**P06** The notification shall explain the procedures which the judgment creditor has to follow to receive payment.

**P07** (f) For purposes of this section, “costs after judgment” consist of only those costs itemized in a memorandum of costs filed by the judgment creditor or otherwise authorized by the court.

**P08** (g) Payments that remain unclaimed for three years shall go to the superior court pursuant to Section 68084.1 of the Government Code.

**P09** (h) A fee of twenty dollars ($20) shall be paid by the judgment debtor for the costs of administering this section.
-/

/-!
## Choices made where the text is open

- (g) P08: I read "unclaimed for three years" as three whole years or more.
- (c) P03: if the partial payment is more than the judgment, I let the principal fall to zero (no negative amount), and still add interest, costs and the fee.
- (d) P04: the 30-day delay applies to any payment that is not cash, money order, certified check or cashier's check. Does a card or electronic transfer count as "other"? I treated it as other.
- (b) P02: I always add the $20 fee, as the header says, even if the request was not filed.
- Total due when the partial payment (with declaration) exceeds the judgment amount: the section does not say whether the balance floors at zero or how any excess is treated.
- Whether `totalDueCents` should differ when no request to make payment was filed.
-/

/-!
## Points a checker marked as unclear or missing

- P08 'unclaimed for three years' is read as 3 or more whole years.
- totalDueCents takes off the partial payment only when the 116.850(d) declaration is filed, and floors the balance at zero. Both follow P02/P03.
- No function decides whether satisfaction is actually entered (request filed AND full amount paid). requestFiled is never used, so an underpayment is never checked against totalDueCents.
- The duty to notify the creditor (P05-P06) is not modelled.
-/

namespace CaliforniaLaw.CCP.S116_860

/-- How the judgment debtor pays the court clerk (P04). -/
inductive PayMethod where
  /-- Cash. -/
  | cash
  /-- Money order. -/
  | moneyOrder
  /-- Certified check. -/
  | certifiedCheck
  /-- Cashier's check. -/
  | cashierCheck
  /-- Any other means (e.g. personal check, card). -/
  | other
  deriving DecidableEq, Repr

/-- A cost after judgment (P07). -/
structure CostItem where
  /-- Amount in cents. -/
  cents : Nat := 0
  /-- Itemized in a memorandum of costs filed by the judgment creditor (P07). -/
  inMemorandum : Bool := false
  /-- Otherwise authorized by the court (P07). -/
  courtAuthorized : Bool := false
  deriving DecidableEq, Repr

/-- Facts about a judgment debtor paying through the court (P01 to P09). -/
structure Case where
  /-- Debtor filed a request to make payment on the approved form (P01). -/
  requestFiled : Bool := false
  /-- Amount of the judgment, in cents, before any partial payment (P02). -/
  judgmentCents : Nat := 0
  /-- Partial payment already made directly to the judgment creditor, in cents (P03). -/
  partialPaidCents : Nat := 0
  /-- Debtor filed the declaration and evidence of partial payment under Section 116.850(d) (P03). -/
  partialDeclarationFiled : Bool := false
  /-- Accrued interest after judgment, in cents (P02). -/
  interestCents : Nat := 0
  /-- Costs after judgment claimed (P07). -/
  costs : List CostItem := []
  /-- Means of payment to the clerk (P04). -/
  method : PayMethod := PayMethod.cash
  /-- Whole years a payment has remained unclaimed by the creditor (P08). -/
  yearsUnclaimed : Nat := 0
  deriving DecidableEq, Repr

-- Helper: sum of the costs that count as "costs after judgment".
-- (f) "'costs after judgment' consist of only those costs itemized in a memorandum of costs filed by
-- the judgment creditor or otherwise authorized by the court."
def allowedCostsCents (c : Case) : Nat :=
  c.costs.foldl (fun acc i => if i.inMemorandum || i.courtAuthorized then acc + i.cents else acc) 0

/-- Total in cents the debtor must pay the clerk: judgment (less partial payment only if the declaration was filed) plus interest, plus only costs itemized in a memorandum or court-authorized, plus the $20 fee (2000 cents). Does NOT cover whether satisfaction is entered. -/
/- (b) "the payment to the clerk of the amount of the judgment and any accrued interest and costs after
   judgment, plus any required fee authorized by this section"
   (c) "the balance owing on the judgment, including any accrued interest and costs after judgment, and
   the fee required by this section"
   (h) "A fee of twenty dollars ($20) shall be paid by the judgment debtor"
   The balance owing is one figure: judgment plus interest, less the declared partial payment
   (never below zero); then the allowed costs and the fee are added. -/
def totalDueCents (c : Case) : Nat :=
  (if c.partialDeclarationFiled
    then (c.judgmentCents + c.interestCents) - c.partialPaidCents
    else c.judgmentCents + c.interestCents) + allowedCostsCents c + 2000

/-- Days entry of satisfaction is delayed: 30 if paid by means other than money order, certified or cashier's check, or cash; otherwise 0. Does NOT cover other delays. -/
/- (d) "If payment is made by means other than money order, certified or cashier's check, or cash,
   entry of satisfaction of the judgment shall be delayed for 30 days." -/
def satisfactionDelayDays (c : Case) : Nat :=
  match c.method with
  | PayMethod.other => 30
  | _ => 0

/-- True if the payment has remained unclaimed three years or more and so goes to the superior court under Government Code 68084.1. -/
/- (g) "Payments that remain unclaimed for three years shall go to the superior court" -/
def unclaimedGoesToCourt (c : Case) : Bool :=
  decide (c.yearsUnclaimed ≥ 3)

#guard totalDueCents { judgmentCents := 10000 } = 12000
#guard totalDueCents { judgmentCents := 10000, interestCents := 500 } = 12500
#guard totalDueCents { judgmentCents := 10000, interestCents := 500, costs := [{ cents := 300, inMemorandum := true }, { cents := 200 }] } = 12800
#guard totalDueCents { judgmentCents := 10000, costs := [{ cents := 200, courtAuthorized := true }] } = 12200
#guard totalDueCents { judgmentCents := 10000, partialPaidCents := 4000, partialDeclarationFiled := true } = 8000
#guard totalDueCents { judgmentCents := 10000, partialPaidCents := 4000 } = 12000
#guard totalDueCents { judgmentCents := 1000, interestCents := 500, partialPaidCents := 1200, partialDeclarationFiled := true } = 2300
#guard totalDueCents { judgmentCents := 1000, partialPaidCents := 5000, partialDeclarationFiled := true } = 2000
#guard satisfactionDelayDays { method := PayMethod.other } = 30
#guard satisfactionDelayDays { method := PayMethod.cash } = 0
#guard satisfactionDelayDays { method := PayMethod.moneyOrder } = 0
#guard satisfactionDelayDays { method := PayMethod.certifiedCheck } = 0
#guard satisfactionDelayDays { method := PayMethod.cashierCheck } = 0
#guard unclaimedGoesToCourt { yearsUnclaimed := 2 } = false
#guard unclaimedGoesToCourt { yearsUnclaimed := 3 } = true
#guard unclaimedGoesToCourt { yearsUnclaimed := 4 } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- judgment only plus fee (P02 P09): 100000 + 2000 fee
#guard (totalDueCents {requestFiled := true, judgmentCents := 100000} == 102000)

-- interest added (P02 P09): 100000 + 500 + 2000
#guard (totalDueCents {requestFiled := true, judgmentCents := 100000, interestCents := 500} == 102500)

-- partial with declaration (P03 P09): balance 70000 + 2000 fee
#guard (totalDueCents {requestFiled := true, judgmentCents := 100000, partialPaidCents := 30000, partialDeclarationFiled := true} == 72000)

-- partial without declaration (P02 P03 P09): partial counts only with declaration
#guard (totalDueCents {requestFiled := true, judgmentCents := 100000, partialPaidCents := 30000, partialDeclarationFiled := false} == 102000)

-- cost in memorandum (P02 P07 P09): 10000 + 1000 + 2000
#guard (totalDueCents {requestFiled := true, judgmentCents := 10000, costs := [{cents := 1000, inMemorandum := true}]} == 13000)

-- cost court authorized (P02 P07 P09): 10000 + 1000 + 2000
#guard (totalDueCents {requestFiled := true, judgmentCents := 10000, costs := [{cents := 1000, courtAuthorized := true}]} == 13000)

-- cost neither (P07 P09): unitemized, unauthorized cost excluded
#guard (totalDueCents {requestFiled := true, judgmentCents := 10000, costs := [{cents := 1000}]} == 12000)

-- mixed costs (P02 P07 P09): 100000 + 1000 + 2000 + 300 + 2000; 4000 excluded
#guard (totalDueCents {requestFiled := true, judgmentCents := 100000, costs := [{cents := 1000, inMemorandum := true}, {cents := 2000, courtAuthorized := true}, {cents := 4000}, {cents := 300, inMemorandum := true, courtAuthorized := true}]} == 105300)

-- all combined (P03 P07 P09): 40000 + 250 + 1500 + 2000
#guard (totalDueCents {requestFiled := true, judgmentCents := 50000, partialPaidCents := 10000, partialDeclarationFiled := true, interestCents := 250, costs := [{cents := 1500, inMemorandum := true}, {cents := 700}]} == 43750)

-- method irrelevant to total (P02 P09): delay does not change amount
#guard (totalDueCents {requestFiled := true, judgmentCents := 100000, method := PayMethod.other} == 102000)

-- cash no delay (P04): cash listed
#guard (satisfactionDelayDays {method := PayMethod.cash} == 0)

-- money order no delay (P04): money order listed
#guard (satisfactionDelayDays {method := PayMethod.moneyOrder} == 0)

-- certified check no delay (P04): certified check listed
#guard (satisfactionDelayDays {method := PayMethod.certifiedCheck} == 0)

-- cashier check no delay (P04): cashier's check listed
#guard (satisfactionDelayDays {method := PayMethod.cashierCheck} == 0)

-- other means 30 days (P04): other means delayed 30 days
#guard (satisfactionDelayDays {method := PayMethod.other} == 30)

-- other means with partial (P03 P04): delay applies regardless
#guard (satisfactionDelayDays {method := PayMethod.other, partialPaidCents := 500, partialDeclarationFiled := true, judgmentCents := 1000} == 30)

-- unclaimed 3 years (P08): exactly three years
#guard (unclaimedGoesToCourt {yearsUnclaimed := 3} == true)

-- unclaimed 2 years (P08): one under
#guard (unclaimedGoesToCourt {yearsUnclaimed := 2} == false)

-- unclaimed 4 years (P08): one over
#guard (unclaimedGoesToCourt {yearsUnclaimed := 4} == true)

-- unclaimed 0 years (P08): not unclaimed long enough
#guard (unclaimedGoesToCourt {yearsUnclaimed := 0} == false)

-- audit 1 case 0 (whole section): The balance owing is one figure that includes interest. Judgment plus interest is 1500, the declared partial payment of 1200 leaves 300, and adding the $20 fee (2000 cents) gives 2300. Throwing away the 200 cents of overpayment against the principal would make the debtor pay more than the balance owing.
#guard (totalDueCents ({ judgmentCents := 1000, interestCents := 500, partialPaidCents := 1200, partialDeclarationFiled := true } : Case) == 2300)

end CaliforniaLaw.CCP.S116_860
