/-!
# Vehicle Code § 22651.1

Status: **passed**

## The law

Stats. 2009, Ch. 322, Sec. 9 (AB 515, 2009-10 session). In force from 2010-01-01.

**P01** Persons operating or in charge of any storage facility where vehicles are stored pursuant to Section 22651 shall accept a valid bank credit card or cash for payment of towing and storage by the registered owner, legal owner, or the owner’s agent claiming the vehicle.

**P02** A credit card shall be in the name of the person presenting the card. “Credit card” means “credit card” as defined in subdivision (a) of Section 1747.02 of the
Civil Code, except, for the purposes of this section, credit card does not include a credit card issued by a retail seller.

**P03** A person operating or in charge of any storage facility who refuses to accept a valid bank credit card shall be liable to the owner of the vehicle or to the person who tendered the fees for four times the amount of the towing and storage charges, but not to exceed five hundred dollars ($500).

**P04** In addition, persons operating or in charge of the storage facility shall have sufficient funds on the premises to accommodate and make change in a reasonable monetary transaction.

**P05** Credit charges for towing and storage services shall comply with Section 1748.1 of the Civil Code.

**P06** Law enforcement agencies may include the costs of providing for payment by credit when agreeing with a towing or storage provider on rates.
-/

/-!
## Choices made where the text is open

- P01 vs P03: The duty to accept is listed for the registered owner, legal owner or owner's agent, but liability runs to "the owner ... or the person who tendered the fees". I treated a payer of kind otherTenderer as having no acceptance duty and no refusal liability. A person should decide if a non-agent tenderer is covered.
- P03: Liability applies only to refusing a valid bank credit card. I gave no liability for refusing cash, a retail-seller card, or a card not in the presenter's name.
- P03: I read "four times the charges, not to exceed $500" as min(4 x charges, 50000 cents) and did not model the case where several persons are liable.
- P02: "valid" is a given fact (cardValid); what makes a card valid is not defined.
- Liability under P03 when the card is tendered by someone other than the owner or owner's agent (Payer.otherTenderer): P03 makes the operator liable to "the person who tendered the fees", which may extend beyond the P01 payers.
- Liability under P03 when the bank card is not in the presenter's name: whether such a card is a "valid bank credit card" for P03 is not stated.
- Liability under P03 when the vehicle is not stored pursuant to Section 22651: P03 refers to "any storage facility" without repeating that limit.
-/

/-!
## Points a checker marked as unclear or missing

- P03 says 'any storage facility'. The code also requires the vehicle to be stored under Section 22651 before liability applies. Read in context with P01, that is a fair choice.
- P03 liability is paid even when the payer is an 'otherTenderer' to whom mustAccept gives 0. P03 makes the operator liable to 'the person who tendered the fees', so the code's reading is fair.
- refusalLiabilityCents requires storedUnder22651, but P03 says 'any storage facility'. Reading P03 in the context of P01 is fair.
-/

namespace CaliforniaLaw.VEH.S22651_1

/-- Kind of payment offered at the storage facility (P01, P02). -/
inductive PayKind where
  /-- Cash. -/
  | cash
  /-- A credit card issued by a bank (not a retail seller). -/
  | bankCard
  /-- A credit card issued by a retail seller (excluded, P02). -/
  | retailCard
  /-- Any other payment method. -/
  | other
  deriving DecidableEq, Repr

/-- Who is presenting payment (P01). -/
inductive Payer where
  /-- Registered owner. -/
  | registeredOwner
  /-- Legal owner. -/
  | legalOwner
  /-- Agent of the owner. -/
  | ownerAgent
  /-- Someone else, e.g. a person who tendered the fees for the owner (P03). -/
  | otherTenderer
  deriving DecidableEq, Repr

/-- One attempt to pay for a stored vehicle. -/
structure Case where
  /-- The vehicle is stored at the facility pursuant to Section 22651 (P01). -/
  storedUnder22651 : Bool := true
  /-- Who is claiming the vehicle and paying (P01). -/
  payer : Payer := Payer.registeredOwner
  /-- Kind of payment tendered (P01, P02). -/
  payKind : PayKind := PayKind.bankCard
  /-- The card is valid (P01). -/
  cardValid : Bool := true
  /-- The card is in the name of the person presenting it (P02). -/
  cardInPayerName : Bool := true
  /-- Towing and storage charges, in cents (P03). -/
  chargesCents : Nat := 0
  /-- The facility operator refused to accept the payment (P03). -/
  refused : Bool := false
  deriving DecidableEq, Repr

-- "... by the registered owner, legal owner, or the owner's agent claiming the vehicle."
def payerIsClaimant (p : Payer) : Bool :=
  match p with
  | Payer.otherTenderer => false
  | _ => true

-- "A credit card shall be in the name of the person presenting the card." and "valid bank
-- credit card"; a retail seller's card is excluded.
def validBankCardTendered (c : Case) : Bool :=
  c.payKind == PayKind.bankCard && c.cardValid && c.cardInPayerName

/-- Amount in cents the facility operator is liable for under P03 for refusing a
valid bank credit card: four times the towing and storage charges, capped at
50000 cents; 0 if no such liability. Does NOT cover the cash-on-hand/change duty (P04),
Civil Code 1748.1 compliance (P05), or any other remedy. -/
-- "A person operating or in charge of any storage facility who refuses to accept a valid
-- bank credit card shall be liable to the owner of the vehicle or to the person who
-- tendered the fees for four times the amount of the towing and storage charges, but not
-- to exceed five hundred dollars ($500)."
-- Reading: liability also covers a tenderer who is not an owner or agent (P03 wording).
def refusalLiabilityCents (c : Case) : Nat :=
  if c.storedUnder22651 && c.refused && validBankCardTendered c then
    Nat.min (4 * c.chargesCents) 50000
  else 0

/-- Whether the facility was required to accept the tendered payment (1 = yes, 0 = no)
under P01 and P02. Does NOT cover P04–P06. -/
-- "shall accept a valid bank credit card or cash for payment of towing and storage by the
-- registered owner, legal owner, or the owner's agent claiming the vehicle."
-- Reading: cash needs no further validity check; the card rules apply to cards only.
def mustAccept (c : Case) : Nat :=
  if c.storedUnder22651 && payerIsClaimant c.payer
     && (c.payKind == PayKind.cash || validBankCardTendered c) then 1 else 0

#guard mustAccept {} = 1
#guard mustAccept { payKind := PayKind.cash } = 1
#guard mustAccept { payKind := PayKind.retailCard } = 0
#guard mustAccept { payKind := PayKind.other } = 0
#guard mustAccept { cardValid := false } = 0
#guard mustAccept { cardInPayerName := false } = 0
#guard mustAccept { payer := Payer.otherTenderer } = 0
#guard mustAccept { payer := Payer.ownerAgent } = 1
#guard mustAccept { storedUnder22651 := false } = 0
#guard refusalLiabilityCents { refused := true, chargesCents := 10000 } = 40000
#guard refusalLiabilityCents { refused := true, chargesCents := 12500 } = 50000
#guard refusalLiabilityCents { refused := true, chargesCents := 12499 } = 49996
#guard refusalLiabilityCents { refused := true, chargesCents := 12501 } = 50000
#guard refusalLiabilityCents { refused := true, chargesCents := 0 } = 0
#guard refusalLiabilityCents { refused := false, chargesCents := 10000 } = 0
#guard refusalLiabilityCents { refused := true, chargesCents := 10000, payKind := PayKind.retailCard } = 0
#guard refusalLiabilityCents { refused := true, chargesCents := 10000, cardValid := false } = 0
#guard refusalLiabilityCents { refused := true, chargesCents := 10000, payer := Payer.otherTenderer } = 40000

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- owner with valid bank card (P01 P02): valid bank credit card in presenter's name
#guard (mustAccept {} == 1)

-- cash (P01): cash must be accepted
#guard (mustAccept {payKind := PayKind.cash} == 1)

-- cash with card flag invalid (P01): card validity irrelevant to cash
#guard (mustAccept {payKind := PayKind.cash, cardValid := false} == 1)

-- retail seller card (P02): retail-seller cards excluded
#guard (mustAccept {payKind := PayKind.retailCard} == 0)

-- other payment (P01): only bank card or cash
#guard (mustAccept {payKind := PayKind.other} == 0)

-- invalid bank card (P01): card must be valid
#guard (mustAccept {cardValid := false} == 0)

-- card not in presenter's name (P02): card shall be in name of person presenting
#guard (mustAccept {cardInPayerName := false} == 0)

-- legal owner bank card (P01): legal owner listed
#guard (mustAccept {payer := Payer.legalOwner} == 1)

-- owner's agent cash (P01): owner's agent listed
#guard (mustAccept {payer := Payer.ownerAgent, payKind := PayKind.cash} == 1)

-- other tenderer (P01): duty is to registered owner, legal owner, or agent
#guard (mustAccept {payer := Payer.otherTenderer} == 0)

-- not stored under 22651 (P01): applies to vehicles stored pursuant to 22651
#guard (mustAccept {storedUnder22651 := false} == 0)

-- refused, charges $100 (P03): 4 x 10000 = 40000, under cap
#guard (refusalLiabilityCents {refused := true, chargesCents := 10000} == 40000)

-- refused, exactly at cap (P03): 4 x 12500 = 50000
#guard (refusalLiabilityCents {refused := true, chargesCents := 12500} == 50000)

-- refused, one under cap (P03): 4 x 12499 = 49996
#guard (refusalLiabilityCents {refused := true, chargesCents := 12499} == 49996)

-- refused, one over cap (P03): 4 x 12501 = 50004, capped at 50000
#guard (refusalLiabilityCents {refused := true, chargesCents := 12501} == 50000)

-- refused, large charges (P03): capped at $500
#guard (refusalLiabilityCents {refused := true, chargesCents := 100000} == 50000)

-- refused, zero charges (P03): 4 x 0
#guard (refusalLiabilityCents {refused := true, chargesCents := 0} == 0)

-- not refused (P03): no refusal
#guard (refusalLiabilityCents {chargesCents := 10000} == 0)

-- refused cash (P03): P03 penalty covers refusing a bank credit card
#guard (refusalLiabilityCents {refused := true, payKind := PayKind.cash, chargesCents := 10000} == 0)

-- refused retail card (P02 P03): retail card is not a credit card for this section
#guard (refusalLiabilityCents {refused := true, payKind := PayKind.retailCard, chargesCents := 10000} == 0)

-- refused invalid card (P03): only refusing a valid card
#guard (refusalLiabilityCents {refused := true, cardValid := false, chargesCents := 10000} == 0)

-- refused other payment (P03): not a bank credit card
#guard (refusalLiabilityCents {refused := true, payKind := PayKind.other, chargesCents := 10000} == 0)

-- audit 1 case 0 (whole section): The other side would say P03 only enforces P01's duty, which runs to the registered owner, legal owner, or owner's agent. But P03 sets no payer limit. It attaches liability to any refusal of a valid bank card and expressly makes the operator liable to 'the person who tendered the fees', so a third-party tenderer is covered. Liability is 4 x 10000 = 40000 cents, under the 50000 cap.
#guard (refusalLiabilityCents { refused := true, chargesCents := 10000, payer := Payer.otherTenderer } == 40000)

end CaliforniaLaw.VEH.S22651_1
