/-!
# Commercial Code § 4401

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 40 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** (a) A bank may charge against the account of a customer an item that is properly payable from that account even though the charge creates an overdraft.

**P02** An item is properly payable if it is authorized by the customer and is in accordance with any agreement between the customer and bank.

**P03** (b) A customer is not liable for the amount of an overdraft if the customer neither signed the item nor benefited from the proceeds of the item.

**P04** (c) A bank may charge against the account of a customer a check that is otherwise properly payable from the account, even though payment was made before the date of the check, unless the customer has given notice to the bank of the postdating describing the check with reasonable certainty.

**P05** The notice is effective for the period stated in subdivision (b) of Section 4403 for stop-payment orders, and shall be received at such time and in such manner as to afford the bank a reasonable
opportunity to act on it before the bank takes any action with respect to the check described in Section 4303.

**P06** If a bank charges against the account of a customer a check before the date stated in the notice of postdating, the bank is liable for damages for the loss resulting from its act.

**P07** The loss may include damages for dishonor of subsequent items under Section 4402.

**P08** (d) A bank that in good faith makes payment to a holder may charge the indicated account of its customer according to either:

**P09** (1) The original terms of the altered item.

**P10** (2) The terms of the completed item, even though the bank knows the item has been completed unless the bank has notice that the completion was improper.
-/

/-!
## Choices made where the text is open

- P03: the text says only that the customer is NOT liable if neither signed nor benefited. When the customer signed or benefited, I return 1 (liable) as the header asks; the section does not itself create liability. Confirm.
- P02: "authorized by the customer and in accordance with any agreement" - I require both. I did not treat a missing authorization as making the item chargeable on any other ground.
- P04: for a check paid before its date, the bank may charge it unless an effective notice exists; I use the single fact effectivePostdatingNotice for notice, timeliness and period.
- P03 with a not-properly-payable item: I did not test whether the item is properly payable before deciding liability.
- Overdraft on an item the customer signed or benefited from but that was not properly payable (unauthorized, or charged against effective postdating notice): whether the customer is liable.
-/

/-!
## Points a checker marked as unclear or missing

- P03 only says when a customer is NOT liable. The code returns 1 (liable) when the customer signed or benefited, but the section does not itself impose liability. The doc-comment limits the claim, so this is acceptable.
- subdivision (d) (P08-P10), on charging an altered item by its original terms or a completed item by its completed terms on good-faith payment to a holder, is not modelled. bankMayCharge would answer 0 for an altered item that was not authorized as altered, although (d) lets the bank charge it per the original terms.
- the damages rules (P06-P07) are not modelled.
-/

namespace CaliforniaLaw.COM.S4401

/-- Facts about one item presented against a customer's account. -/
structure Case where
  /-- The item is authorized by the customer (P02). -/
  authorizedByCustomer : Bool := false
  /-- The item is in accordance with any agreement between customer and bank (P02). -/
  accordsWithAgreement : Bool := true
  /-- The item is a check dated later than the day the bank paid it (P04). -/
  paidBeforeCheckDate : Bool := false
  /-- The customer gave notice of postdating describing the check with reasonable certainty,
  received in time to give the bank a reasonable opportunity to act, and still within the
  effective period (P04, P05). -/
  effectivePostdatingNotice : Bool := false
  /-- Charging the item would create an overdraft (P01, P03). -/
  createsOverdraft : Bool := false
  /-- The customer signed the item (P03). -/
  customerSigned : Bool := false
  /-- The customer benefited from the proceeds of the item (P03). -/
  customerBenefited : Bool := false
  deriving DecidableEq, Repr

/-- Answer 1 if the bank may charge the item to the customer's account (properly payable,
even if it creates an overdraft; a postdated check paid early after effective notice may not
be charged) (P01, P02, P04, P05), else 0. Does NOT cover altered or completed items (P08-P10)
or damages (P06, P07). -/
-- "A bank may charge against the account of a customer an item that is properly payable from that
-- account even though the charge creates an overdraft. An item is properly payable if it is
-- authorized by the customer and is in accordance with any agreement between the customer and bank."
-- "A bank may charge ... a check that is otherwise properly payable from the account, even though
-- payment was made before the date of the check, unless the customer has given notice to the bank
-- of the postdating"
-- Reading: "authorized ... and in accordance" are both needed; an overdraft does not block charging.
def bankMayCharge (c : Case) : Nat :=
  if c.authorizedByCustomer && c.accordsWithAgreement &&
      !(c.paidBeforeCheckDate && c.effectivePostdatingNotice)
  then 1 else 0

/-- Answer 1 if the customer is liable for the overdraft amount, 0 if not liable (P03: not
liable if neither signed nor benefited). Returns 0 when there is no overdraft. Does NOT cover
liability on other grounds. -/
-- "A customer is not liable for the amount of an overdraft if the customer neither signed the item
-- nor benefited from the proceeds of the item."
-- Reading: with an overdraft, the customer who signed or who benefited is not relieved, so 1.
def customerLiableForOverdraft (c : Case) : Nat :=
  if c.createsOverdraft && (c.customerSigned || c.customerBenefited) then 1 else 0

#guard bankMayCharge { authorizedByCustomer := true } = 1
#guard bankMayCharge { authorizedByCustomer := true, createsOverdraft := true } = 1
#guard bankMayCharge {} = 0
#guard bankMayCharge { authorizedByCustomer := true, accordsWithAgreement := false } = 0
#guard bankMayCharge { authorizedByCustomer := true, paidBeforeCheckDate := true } = 1
#guard bankMayCharge { authorizedByCustomer := true, paidBeforeCheckDate := true, effectivePostdatingNotice := true } = 0
#guard bankMayCharge { authorizedByCustomer := true, effectivePostdatingNotice := true } = 1
#guard customerLiableForOverdraft { createsOverdraft := true, customerSigned := true } = 1
#guard customerLiableForOverdraft { createsOverdraft := true, customerBenefited := true } = 1
#guard customerLiableForOverdraft { createsOverdraft := true } = 0
#guard customerLiableForOverdraft { customerSigned := true, customerBenefited := true } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- authorized, per agreement (P01 P02): properly payable
#guard (bankMayCharge {authorizedByCustomer := true, accordsWithAgreement := true} == 1)

-- not authorized (P02): not properly payable
#guard (bankMayCharge {authorizedByCustomer := false} == 0)

-- authorized, against agreement (P02): not in accordance with agreement
#guard (bankMayCharge {authorizedByCustomer := true, accordsWithAgreement := false} == 0)

-- properly payable, overdraft (P01): may charge even though overdraft
#guard (bankMayCharge {authorizedByCustomer := true, createsOverdraft := true} == 1)

-- postdated paid early, no notice (P04): early payment allowed absent notice
#guard (bankMayCharge {authorizedByCustomer := true, paidBeforeCheckDate := true} == 1)

-- postdated paid early, effective notice (P04 P05): notice of postdating bars the charge
#guard (bankMayCharge {authorizedByCustomer := true, paidBeforeCheckDate := true, effectivePostdatingNotice := true} == 0)

-- notice given, not paid early (P04): paid on/after check date
#guard (bankMayCharge {authorizedByCustomer := true, effectivePostdatingNotice := true} == 1)

-- unauthorized, paid early, no notice (P02 P04): must be otherwise properly payable
#guard (bankMayCharge {authorizedByCustomer := false, paidBeforeCheckDate := true} == 0)

-- postdated early with notice and overdraft (P01 P04): notice bars charge
#guard (bankMayCharge {authorizedByCustomer := true, paidBeforeCheckDate := true, effectivePostdatingNotice := true, createsOverdraft := true} == 0)

-- overdraft, neither signed nor benefited (P03): not liable
#guard (customerLiableForOverdraft {authorizedByCustomer := true, createsOverdraft := true} == 0)

-- overdraft, unauthorized, neither (P03): not liable
#guard (customerLiableForOverdraft {createsOverdraft := true} == 0)

-- no overdraft (P03): no overdraft amount
#guard (customerLiableForOverdraft {authorizedByCustomer := true, customerSigned := true, customerBenefited := true, createsOverdraft := false} == 0)

-- overdraft, signed (P01 P03): customer signed; exemption does not apply
#guard (customerLiableForOverdraft {authorizedByCustomer := true, customerSigned := true, createsOverdraft := true} == 1)

-- overdraft, benefited only (P01 P03): benefited from proceeds
#guard (customerLiableForOverdraft {authorizedByCustomer := true, customerBenefited := true, createsOverdraft := true} == 1)

-- overdraft, signed and benefited (P01 P03): exemption does not apply
#guard (customerLiableForOverdraft {authorizedByCustomer := true, customerSigned := true, customerBenefited := true, createsOverdraft := true} == 1)

end CaliforniaLaw.COM.S4401
