/-!
# Commercial Code § 2325

Status: **passed**

## The law

Stats. 1963, Ch. 819. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** (1) Failure of the buyer seasonably to furnish an agreed letter of credit is a breach of the contract for sale.

**P02** (2) The delivery to seller of a proper letter of credit suspends the buyer’s obligation to pay.

**P03** If the letter of credit is dishonored, the seller may on seasonable notification to the buyer require payment directly from him.

**P04** (3) Unless otherwise agreed the term “letter of credit” or “banker’s credit” in a contract for sale means an irrevocable credit issued by a financing agency of good repute and, where the shipment is overseas, of good international repute.

**P05** The term “confirmed credit” means that the credit must also carry the direct obligation of such an agency which does business in the seller’s financial market.
-/

/-!
## Choices made where the text is open

- If the parties "otherwise agreed" on what the credit must be (P04), the header has no fact saying whether the delivered credit meets that agreement. I treat the credit as proper in that case. A header fact such as "credit conforms to the parties' own agreement" seems to be missing.
- "Seasonably" (P01, P03) is not defined in this section; it is taken as given in the header facts.
- If the credit is dishonored but the seller did not seasonably notify the buyer, I keep the buyer's obligation suspended. Is that right, or does dishonor alone end the suspension?
- Breach for a non-proper credit (P01 with P04, P05) is counted even when delivered; header says so. Whether a non-conforming credit delivered is "failure to furnish an agreed letter of credit" is arguable.
- P02 suspension is not conditioned on a letter of credit having been agreed; I only require a proper credit delivered to the seller.
- Credit dishonored but seller has not (yet) seasonably notified: whether the buyer's payment obligation remains suspended is not stated.
- otherwiseAgreed true: the section does not say what the agreed alternative standard is, so whether a credit failing the default tests is proper is not forced.
-/

/-!
## Points a checker marked as unclear or missing

- sellerMayDemandPayment requires properCredit. P03 says 'If the letter of credit is dishonored' and refers back to the proper credit in P02, so the restriction is a fair reading. With an improper credit, payment was never suspended in the first place.
- when otherwiseAgreed is true, properCredit is treated as true because the facts do not record what was agreed. That is a reasonable default, but it is untestable.
- buyerInBreach counts a seasonably delivered but improper credit as a failure to furnish 'an agreed letter of credit' (P01 read with P04/P05). That is a fair reading.
- paymentSuspended ends once the credit is dishonored and the seller has notified seasonably, even before the seller actually demands payment. P03 only says the seller 'may require'. The timing is debatable.
-/

namespace CaliforniaLaw.COM.S2325

/-- Kind of credit, for the default definitions in P04, P05. -/
structure Case where
  /-- True if the contract agreed to a letter of credit (P01). -/
  letterOfCreditAgreed : Bool := true
  /-- True if the buyer seasonably furnished the agreed letter of credit (P01). -/
  buyerFurnishedSeasonably : Bool := false
  /-- True if the parties otherwise agreed on what the credit must be (P04). -/
  otherwiseAgreed : Bool := false
  /-- True if the credit is irrevocable (P04). -/
  irrevocable : Bool := true
  /-- True if the issuer is a financing agency of good repute (P04). -/
  issuerGoodRepute : Bool := true
  /-- True if the shipment is overseas (P04). -/
  overseasShipment : Bool := false
  /-- True if, for overseas shipment, the issuer is of good international repute (P04). -/
  issuerGoodInternationalRepute : Bool := true
  /-- True if the contract calls for a "confirmed credit" (P05). -/
  confirmedCreditRequired : Bool := false
  /-- True if the credit carries the direct obligation of an agency doing business in the seller's financial market (P05). -/
  confirmedByLocalAgency : Bool := false
  /-- True if the letter of credit was delivered to the seller (P02). -/
  deliveredToSeller : Bool := false
  /-- True if the letter of credit was dishonored (P03). -/
  dishonored : Bool := false
  /-- True if the seller seasonably notified the buyer (P03). -/
  sellerNotifiedSeasonably : Bool := false
  deriving DecidableEq, Repr

/- "(3) Unless otherwise agreed the term "letter of credit" or "banker's credit" in a contract for
sale means an irrevocable credit issued by a financing agency of good repute and, where the shipment
is overseas, of good international repute. The term "confirmed credit" means that the credit must
also carry the direct obligation of such an agency which does business in the seller's financial market."
If the parties otherwise agreed, the defaults do not apply; the facts do not say what they agreed, so
the credit is taken as proper (plainest reading; see the open points above). -/
def properCredit (c : Case) : Bool :=
  c.otherwiseAgreed ||
  (c.irrevocable && c.issuerGoodRepute
   && (!c.overseasShipment || c.issuerGoodInternationalRepute)
   && (!c.confirmedCreditRequired || c.confirmedByLocalAgency))

/-- 1 if the buyer is in breach of the contract for sale for failing to furnish the letter of credit (P01), counting a delivered credit that is not a proper one as a failure (P04, P05), else 0. -/
/- "(1) Failure of the buyer seasonably to furnish an agreed letter of credit is a breach of the
contract for sale." -/
def buyerInBreach (c : Case) : Nat :=
  if c.letterOfCreditAgreed && (!c.buyerFurnishedSeasonably || !properCredit c) then 1 else 0

/-- 1 if the buyer's obligation to pay is suspended by delivery of a proper letter of credit and not revived, else 0 (P02, P03). -/
/- "(2) The delivery to seller of a proper letter of credit suspends the buyer's obligation to pay.
If the letter of credit is dishonored, the seller may on seasonable notification to the buyer require
payment directly from him." Suspension ends only when dishonored and seasonably notified. -/
def paymentSuspended (c : Case) : Nat :=
  if c.deliveredToSeller && properCredit c && !(c.dishonored && c.sellerNotifiedSeasonably)
  then 1 else 0

/-- 1 if the seller may require payment directly from the buyer because a proper credit was dishonored and the seller seasonably notified (P03), else 0. -/
/- "If the letter of credit is dishonored, the seller may on seasonable notification to the buyer
require payment directly from him." -/
def sellerMayDemandPayment (c : Case) : Nat :=
  if c.deliveredToSeller && properCredit c && c.dishonored && c.sellerNotifiedSeasonably
  then 1 else 0

#guard buyerInBreach { buyerFurnishedSeasonably := false } = 1
#guard buyerInBreach { buyerFurnishedSeasonably := true } = 0
#guard buyerInBreach { letterOfCreditAgreed := false } = 0
#guard buyerInBreach { buyerFurnishedSeasonably := true, irrevocable := false } = 1
#guard buyerInBreach { buyerFurnishedSeasonably := true, irrevocable := false, otherwiseAgreed := true } = 0
#guard buyerInBreach { buyerFurnishedSeasonably := true, overseasShipment := true, issuerGoodInternationalRepute := false } = 1
#guard buyerInBreach { buyerFurnishedSeasonably := true, overseasShipment := true } = 0
#guard buyerInBreach { buyerFurnishedSeasonably := true, confirmedCreditRequired := true } = 1
#guard buyerInBreach { buyerFurnishedSeasonably := true, confirmedCreditRequired := true, confirmedByLocalAgency := true } = 0
#guard buyerInBreach { buyerFurnishedSeasonably := true, issuerGoodRepute := false } = 1
#guard paymentSuspended { deliveredToSeller := true } = 1
#guard paymentSuspended {} = 0
#guard paymentSuspended { deliveredToSeller := true, irrevocable := false } = 0
#guard paymentSuspended { deliveredToSeller := true, dishonored := true } = 1
#guard paymentSuspended { deliveredToSeller := true, dishonored := true, sellerNotifiedSeasonably := true } = 0
#guard sellerMayDemandPayment { deliveredToSeller := true, dishonored := true, sellerNotifiedSeasonably := true } = 1
#guard sellerMayDemandPayment { deliveredToSeller := true, dishonored := true } = 0
#guard sellerMayDemandPayment { deliveredToSeller := true, sellerNotifiedSeasonably := true } = 0
#guard sellerMayDemandPayment { dishonored := true, sellerNotifiedSeasonably := true } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- not furnished (P01): failure to seasonably furnish agreed letter of credit is breach
#guard (buyerInBreach ({} : Case) == 1)

-- proper credit furnished (P01 P04): irrevocable, good repute, domestic: proper
#guard (buyerInBreach ({buyerFurnishedSeasonably := true, deliveredToSeller := true} : Case) == 0)

-- no letter of credit agreed (P01): breach only for an agreed letter of credit
#guard (buyerInBreach ({letterOfCreditAgreed := false} : Case) == 0)

-- revocable credit (P04): letter of credit means irrevocable credit
#guard (buyerInBreach ({buyerFurnishedSeasonably := true, deliveredToSeller := true, irrevocable := false} : Case) == 1)

-- issuer not of good repute (P04): must be a financing agency of good repute
#guard (buyerInBreach ({buyerFurnishedSeasonably := true, deliveredToSeller := true, issuerGoodRepute := false} : Case) == 1)

-- overseas, no international repute (P04): overseas requires good international repute
#guard (buyerInBreach ({buyerFurnishedSeasonably := true, deliveredToSeller := true, overseasShipment := true, issuerGoodInternationalRepute := false} : Case) == 1)

-- overseas with international repute (P04): proper overseas credit
#guard (buyerInBreach ({buyerFurnishedSeasonably := true, deliveredToSeller := true, overseasShipment := true} : Case) == 0)

-- domestic, no international repute (P04): international repute only needed for overseas
#guard (buyerInBreach ({buyerFurnishedSeasonably := true, deliveredToSeller := true, overseasShipment := false, issuerGoodInternationalRepute := false} : Case) == 0)

-- confirmed credit required, not confirmed (P05): confirmed credit must carry obligation of agency in seller's market
#guard (buyerInBreach ({buyerFurnishedSeasonably := true, deliveredToSeller := true, confirmedCreditRequired := true, confirmedByLocalAgency := false} : Case) == 1)

-- confirmed credit required and confirmed (P05): proper confirmed credit
#guard (buyerInBreach ({buyerFurnishedSeasonably := true, deliveredToSeller := true, confirmedCreditRequired := true, confirmedByLocalAgency := true} : Case) == 0)

-- suspended by proper delivery (P02): delivery of proper letter of credit suspends obligation to pay
#guard (paymentSuspended ({buyerFurnishedSeasonably := true, deliveredToSeller := true} : Case) == 1)

-- not delivered, not suspended (P02): no delivery
#guard (paymentSuspended ({} : Case) == 0)

-- improper credit delivered (P02 P04): only a proper letter of credit suspends
#guard (paymentSuspended ({buyerFurnishedSeasonably := true, deliveredToSeller := true, irrevocable := false} : Case) == 0)

-- dishonored and notified, not suspended (P03): seller may require payment directly
#guard (paymentSuspended ({buyerFurnishedSeasonably := true, deliveredToSeller := true, dishonored := true, sellerNotifiedSeasonably := true} : Case) == 0)

-- seller may demand on dishonor with notice (P03): dishonor plus seasonable notification
#guard (sellerMayDemandPayment ({buyerFurnishedSeasonably := true, deliveredToSeller := true, dishonored := true, sellerNotifiedSeasonably := true} : Case) == 1)

-- dishonor without notice (P03): requires seasonable notification
#guard (sellerMayDemandPayment ({buyerFurnishedSeasonably := true, deliveredToSeller := true, dishonored := true, sellerNotifiedSeasonably := false} : Case) == 0)

-- no dishonor (P03): requires dishonor
#guard (sellerMayDemandPayment ({buyerFurnishedSeasonably := true, deliveredToSeller := true, sellerNotifiedSeasonably := true} : Case) == 0)

-- improper credit dishonored (P03 P04): function covers dishonor of a proper credit only
#guard (sellerMayDemandPayment ({buyerFurnishedSeasonably := true, deliveredToSeller := true, irrevocable := false, dishonored := true, sellerNotifiedSeasonably := true} : Case) == 0)

end CaliforniaLaw.COM.S2325
