/-!
# Commercial Code § 2706

Status: **passed**

## The law

Stats. 1963, Ch. 819. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** (1) Under the conditions stated in Section 2703 on seller’s remedies, the seller may resell the goods concerned or the undelivered balance thereof.

**P02** Where the resale is made in good faith and in a commercially reasonable manner the seller may recover the difference between the resale price and the contract price together with any incidental damages allowed under the provisions of this division (Section 2710), but less expenses saved in consequence of the buyer’s breach.

**P03** (2) Except as otherwise provided in subdivision (3) or unless otherwise agreed resale may be at public or private sale including sale by way of one or more contracts to sell or of identification to an existing contract of the seller.

**P04** Sale may be as a unit or in parcels and at any time and place and on any terms but every aspect of the sale including the method, manner, time, place and terms must be commercially reasonable.

**P05** The resale must be reasonably identified as referring
to the broken contract, but it is not necessary that the goods be in existence or that any or all of them have been identified to the contract before the breach.

**P06** (3) Where the resale is at private sale the seller must give the buyer reasonable notification of his intention to resell.

**P07** (4) Where the resale is at public sale

**P08** (a) Only identified goods can be sold except where there is a recognized market for a public sale of futures in goods of the kind; and

**P09** (b) It must be made at a usual place or market for public sale if one is reasonably available and except in the case of goods which are perishable or threaten to decline in value speedily the seller must give the buyer reasonable notice of the time and place of the resale; and

**P10** (c) If the goods are not to be within the view of those attending the sale the notification of sale must state the place where the goods are
located and provide for their reasonable inspection by prospective bidders; and

**P11** (d) The seller may buy.
(5) A purchaser who buys in good faith at a resale takes the goods free of any rights of the original buyer even though the seller fails to comply with one or more of the requirements of this section.

**P12** (6) The seller is not accountable to the buyer for any profit made on any resale.

**P13** A person in the position of a seller (Section 2707) or a buyer who has rightfully rejected or justifiably revoked acceptance must account for any excess over the amount of his security interest, as hereinafter defined (subdivision (3) of Section 2711).
-/

/-!
## Choices made where the text is open

- Missing fact: P03 says the kinds of resale are allowed "unless otherwise agreed", but the header has no field for an agreement that changes the resale rules. A person should decide whether to add one.
- P10 (notice of sale must state where goods are and allow inspection when not in view): I apply it whenever the goods are not in view, even for perishable goods where P09 excuses the time-and-place notice. A court could read P10 as applying only when some notice is given.
- P09: "if one is reasonably available" is read as attaching to the usual-place requirement only; the perishable exception is read as attaching to the notice requirement only.
- P11 (5): if the seller fails to follow this section, I return 0 recovery against the buyer, as the header says. The text only says the good-faith purchaser keeps the goods; it does not say what the seller can recover. A person should confirm.
- P13: the duty to account for excess over a security interest is not modelled (no fact for it in the header).
- Direction of "difference between the resale price and the contract price" is taken as contract price minus resale price, as the header says; a resale above contract price lowers the recovery, floored at 0.
- Resale price above contract price with incidental damages: whether the excess offsets incidental damages (Int arithmetic, giving 0) or the difference is floored at zero first (incidental still recoverable) is not fixed by the words.
- Resale not reasonably identified to the broken contract (P05): the section says "must" but does not say whether failure bars the P02 recovery.
- Public sale where a usual place was reasonably available but the sale was held elsewhere (P09): whether this bars recovery or only goes to commercial reasonableness is not stated.
- Public sale of unidentified goods with no futures market (P08): consequence for the recovery is not stated.
- Perishable goods not in view at a public sale with no notice given: whether P10's notice content requirement still applies is unclear.
-/

/-!
## Points a checker marked as unclear or missing

- P02 makes recovery depend only on 'good faith and ... commercially reasonable manner'. The code also requires the notice and procedural rules (P05, P06, P08-P10), and denies all recovery if they are not met. Treating a resale that breaks the section's 'must' rules as not qualifying is a fair reading.
- when the resale price exceeds the contract price, the code floors the price difference at 0 before adding incidental damages and subtracting expenses saved. The resale profit is therefore not offset against incidental damages. P12 ('not accountable ... for any profit') supports this, but a signed-difference reading is also possible. Neither reading is clearly required.
- making the notice requirements of P06/P09/P10 a precondition of recovery under P02 is a fair reading. P02 itself names only good faith and commercial reasonableness.
- 'unless otherwise agreed' (P03) is not modeled. That clause concerns permitted forms of sale, not the recovery formula.
-/

namespace CaliforniaLaw.COM.S2706

/-- Kind of resale (P03). -/
inductive SaleKind where
  /-- Public sale (P07). -/
  | Public
  /-- Private sale (P06). -/
  | Private
  deriving DecidableEq, Repr

/-- Facts about a seller's resale after buyer's breach (COM 2706). All money in cents. -/
structure Case where
  /-- The conditions of Section 2703 for seller's remedies are met; decided by that section (P01). -/
  conditionsOf2703Met : Bool := false
  /-- Resale was made in good faith (P02). -/
  goodFaith : Bool := false
  /-- Every aspect of the sale (method, manner, time, place, terms) was commercially reasonable (P02, P04). -/
  commerciallyReasonable : Bool := false
  /-- The resale was reasonably identified as referring to the broken contract (P05). -/
  identifiedToBrokenContract : Bool := false
  /-- Whether the resale was public or private (P03). -/
  saleKind : SaleKind := SaleKind.Private
  /-- Private sale: seller gave buyer reasonable notification of intent to resell (P06). -/
  privateSaleNoticeGiven : Bool := false
  /-- Public sale: only identified goods were sold, or there is a recognized market for public sale of futures in such goods (P08). -/
  publicOnlyIdentifiedOrFuturesMarket : Bool := true
  /-- Public sale: a usual place or market for public sale was reasonably available (P09). -/
  publicUsualPlaceAvailable : Bool := false
  /-- Public sale: the sale was made at that usual place or market (P09). -/
  publicHeldAtUsualPlace : Bool := false
  /-- The goods are perishable or threaten to decline in value speedily (P09). -/
  goodsPerishable : Bool := false
  /-- Public sale: seller gave buyer reasonable notice of time and place of the resale (P09). -/
  publicTimePlaceNoticeGiven : Bool := false
  /-- Public sale: the goods were not within the view of those attending (P10). -/
  goodsNotInView : Bool := false
  /-- Public sale, goods not in view: the notice stated where the goods are and provided for reasonable inspection by bidders (P10). -/
  noticeStatedLocationAndInspection : Bool := false
  /-- Resale price in cents (P02). -/
  resalePrice : Nat := 0
  /-- Contract price in cents (P02). -/
  contractPrice : Nat := 0
  /-- Incidental damages allowed under Section 2710, in cents (P02). -/
  incidentalDamages : Nat := 0
  /-- Expenses saved because of the buyer's breach, in cents (P02). -/
  expensesSaved : Nat := 0
  deriving DecidableEq, Repr

-- "Under the conditions stated in Section 2703 ... the seller may resell" (P01);
-- "Where the resale is made in good faith and in a commercially reasonable manner" (P02);
-- "every aspect of the sale including the method, manner, time, place and terms must be
-- commercially reasonable" (P04); "The resale must be reasonably identified as referring to the
-- broken contract" (P05);
-- "Where the resale is at private sale the seller must give the buyer reasonable notification" (P06);
-- Public sale (P08) "Only identified goods can be sold except where there is a recognized market for
-- a public sale of futures"; (P09) "It must be made at a usual place or market for public sale if one
-- is reasonably available and except in the case of goods which are perishable or threaten to decline
-- in value speedily the seller must give the buyer reasonable notice of the time and place"; (P10)
-- "If the goods are not to be within the view of those attending the sale the notification of sale
-- must state the place where the goods are located and provide for their reasonable inspection".
-- Reading of the "and"s in P09: (usual place if available) AND (notice unless perishable).
def resaleQualifies (c : Case) : Bool :=
  c.conditionsOf2703Met && c.goodFaith && c.commerciallyReasonable && c.identifiedToBrokenContract &&
  (match c.saleKind with
   | SaleKind.Private => c.privateSaleNoticeGiven
   | SaleKind.Public =>
       c.publicOnlyIdentifiedOrFuturesMarket &&
       (!c.publicUsualPlaceAvailable || c.publicHeldAtUsualPlace) &&
       (c.goodsPerishable || c.publicTimePlaceNoticeGiven) &&
       (!c.goodsNotInView || c.noticeStatedLocationAndInspection))

/-- Cents the seller may recover from the buyer under the resale remedy: (contract price - resale price) + incidental damages - expenses saved, never below 0; 0 if the resale does not qualify (good faith, commercially reasonable, notice rules). Does NOT cover market-price or other remedies, and any profit on resale is not owed to the buyer. -/
-- "the seller may recover the difference between the resale price and the contract price together
-- with any incidental damages allowed under the provisions of this division (Section 2710), but less
-- expenses saved in consequence of the buyer's breach."
-- "The seller is not accountable to the buyer for any profit made on any resale." (P12) So a resale
-- price above the contract price counts as a price difference of zero: the profit is neither charged
-- against the seller's incidental damages nor refunded. The total is floored at 0.
def resaleRecovery (c : Case) : Nat :=
  if resaleQualifies c then
    let priceDifference := c.contractPrice - c.resalePrice  -- Nat subtraction: 0 when resale >= contract
    Int.toNat ((priceDifference : Int) + (c.incidentalDamages : Int) - (c.expensesSaved : Int))
  else 0

def baseResale : Case :=
  { conditionsOf2703Met := true, goodFaith := true, commerciallyReasonable := true,
    identifiedToBrokenContract := true, privateSaleNoticeGiven := true,
    resalePrice := 80, contractPrice := 100, incidentalDamages := 10, expensesSaved := 5 }

def basePublic : Case :=
  { baseResale with saleKind := SaleKind.Public, publicTimePlaceNoticeGiven := true }

#guard resaleRecovery baseResale == 25
#guard resaleRecovery {} == 0
#guard resaleRecovery { baseResale with conditionsOf2703Met := false } == 0
#guard resaleRecovery { baseResale with goodFaith := false } == 0
#guard resaleRecovery { baseResale with commerciallyReasonable := false } == 0
#guard resaleRecovery { baseResale with identifiedToBrokenContract := false } == 0
#guard resaleRecovery { baseResale with privateSaleNoticeGiven := false } == 0
#guard resaleRecovery { baseResale with resalePrice := 100 } == 5
#guard resaleRecovery { baseResale with resalePrice := 101 } == 5
#guard resaleRecovery { baseResale with resalePrice := 99 } == 6
#guard resaleRecovery { baseResale with resalePrice := 120 } == 5
#guard resaleRecovery { baseResale with resalePrice := 120, expensesSaved := 11 } == 0
#guard resaleRecovery { contractPrice := 1000, resalePrice := 1100, incidentalDamages := 150, conditionsOf2703Met := true, goodFaith := true, commerciallyReasonable := true, identifiedToBrokenContract := true, privateSaleNoticeGiven := true } == 150
#guard resaleRecovery { baseResale with expensesSaved := 30 } == 0
#guard resaleRecovery { baseResale with expensesSaved := 29 } == 1
#guard resaleRecovery basePublic == 25
#guard resaleRecovery { basePublic with publicTimePlaceNoticeGiven := false } == 0
#guard resaleRecovery { basePublic with publicTimePlaceNoticeGiven := false, goodsPerishable := true } == 25
#guard resaleRecovery { basePublic with publicUsualPlaceAvailable := true } == 0
#guard resaleRecovery { basePublic with publicUsualPlaceAvailable := true, publicHeldAtUsualPlace := true } == 25
#guard resaleRecovery { basePublic with goodsNotInView := true } == 0
#guard resaleRecovery { basePublic with goodsNotInView := true, noticeStatedLocationAndInspection := true } == 25
#guard resaleRecovery { basePublic with publicOnlyIdentifiedOrFuturesMarket := false } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- private sale qualifying (P01 P02 P06): 10000-8000=2000; +500=2500; -300=2200
#guard (resaleRecovery {conditionsOf2703Met := true, goodFaith := true, commerciallyReasonable := true, identifiedToBrokenContract := true, saleKind := SaleKind.Private, privateSaleNoticeGiven := true, resalePrice := 8000, contractPrice := 10000, incidentalDamages := 500, expensesSaved := 300} == 2200)

-- private sale difference only (P02): 10000-8000
#guard (resaleRecovery {conditionsOf2703Met := true, goodFaith := true, commerciallyReasonable := true, identifiedToBrokenContract := true, saleKind := SaleKind.Private, privateSaleNoticeGiven := true, resalePrice := 8000, contractPrice := 10000} == 2000)

-- private sale no notice (P06): private sale requires reasonable notification
#guard (resaleRecovery {conditionsOf2703Met := true, goodFaith := true, commerciallyReasonable := true, identifiedToBrokenContract := true, saleKind := SaleKind.Private, privateSaleNoticeGiven := false, resalePrice := 8000, contractPrice := 10000, incidentalDamages := 500} == 0)

-- bad faith (P02): resale must be in good faith
#guard (resaleRecovery {conditionsOf2703Met := true, goodFaith := false, commerciallyReasonable := true, identifiedToBrokenContract := true, saleKind := SaleKind.Private, privateSaleNoticeGiven := true, resalePrice := 8000, contractPrice := 10000} == 0)

-- not commercially reasonable (P02 P04): resale must be commercially reasonable
#guard (resaleRecovery {conditionsOf2703Met := true, goodFaith := true, commerciallyReasonable := false, identifiedToBrokenContract := true, saleKind := SaleKind.Private, privateSaleNoticeGiven := true, resalePrice := 8000, contractPrice := 10000} == 0)

-- 2703 conditions not met (P01): resale remedy only under the conditions of 2703
#guard (resaleRecovery {conditionsOf2703Met := false, goodFaith := true, commerciallyReasonable := true, identifiedToBrokenContract := true, saleKind := SaleKind.Private, privateSaleNoticeGiven := true, resalePrice := 8000, contractPrice := 10000} == 0)

-- resale equals contract (P02): no difference
#guard (resaleRecovery {conditionsOf2703Met := true, goodFaith := true, commerciallyReasonable := true, identifiedToBrokenContract := true, saleKind := SaleKind.Private, privateSaleNoticeGiven := true, resalePrice := 10000, contractPrice := 10000} == 0)

-- resale one cent under contract (P02): difference 1
#guard (resaleRecovery {conditionsOf2703Met := true, goodFaith := true, commerciallyReasonable := true, identifiedToBrokenContract := true, saleKind := SaleKind.Private, privateSaleNoticeGiven := true, resalePrice := 9999, contractPrice := 10000} == 1)

-- resale above contract, nothing else (P02 P12): no loss; never below 0
#guard (resaleRecovery {conditionsOf2703Met := true, goodFaith := true, commerciallyReasonable := true, identifiedToBrokenContract := true, saleKind := SaleKind.Private, privateSaleNoticeGiven := true, resalePrice := 12000, contractPrice := 10000} == 0)

-- savings exceed total (P02): 1000-2000 below zero, result 0
#guard (resaleRecovery {conditionsOf2703Met := true, goodFaith := true, commerciallyReasonable := true, identifiedToBrokenContract := true, saleKind := SaleKind.Private, privateSaleNoticeGiven := true, resalePrice := 9000, contractPrice := 10000, expensesSaved := 2000} == 0)

-- savings exactly equal (P02): 1000+200-1200 = 0
#guard (resaleRecovery {conditionsOf2703Met := true, goodFaith := true, commerciallyReasonable := true, identifiedToBrokenContract := true, saleKind := SaleKind.Private, privateSaleNoticeGiven := true, resalePrice := 9000, contractPrice := 10000, incidentalDamages := 200, expensesSaved := 1200} == 0)

-- savings one under (P02): 1000+200-1199 = 1
#guard (resaleRecovery {conditionsOf2703Met := true, goodFaith := true, commerciallyReasonable := true, identifiedToBrokenContract := true, saleKind := SaleKind.Private, privateSaleNoticeGiven := true, resalePrice := 9000, contractPrice := 10000, incidentalDamages := 200, expensesSaved := 1199} == 1)

-- public sale with notice (P02 P07 P09): 3000+100 = 3100; no usual place available, goods in view
#guard (resaleRecovery {conditionsOf2703Met := true, goodFaith := true, commerciallyReasonable := true, identifiedToBrokenContract := true, saleKind := SaleKind.Public, publicTimePlaceNoticeGiven := true, resalePrice := 7000, contractPrice := 10000, incidentalDamages := 100} == 3100)

-- public sale no notice, not perishable (P09): must give notice of time and place unless perishable
#guard (resaleRecovery {conditionsOf2703Met := true, goodFaith := true, commerciallyReasonable := true, identifiedToBrokenContract := true, saleKind := SaleKind.Public, publicTimePlaceNoticeGiven := false, goodsPerishable := false, resalePrice := 7000, contractPrice := 10000} == 0)

-- public sale no notice, perishable (P09): perishable goods: notice of time and place not required
#guard (resaleRecovery {conditionsOf2703Met := true, goodFaith := true, commerciallyReasonable := true, identifiedToBrokenContract := true, saleKind := SaleKind.Public, publicTimePlaceNoticeGiven := false, goodsPerishable := true, resalePrice := 7000, contractPrice := 10000} == 3000)

-- public sale at usual place (P09): all public-sale rules met
#guard (resaleRecovery {conditionsOf2703Met := true, goodFaith := true, commerciallyReasonable := true, identifiedToBrokenContract := true, saleKind := SaleKind.Public, publicUsualPlaceAvailable := true, publicHeldAtUsualPlace := true, publicTimePlaceNoticeGiven := true, resalePrice := 7000, contractPrice := 10000} == 3000)

-- public sale goods not in view, notice states location (P10): P10 met
#guard (resaleRecovery {conditionsOf2703Met := true, goodFaith := true, commerciallyReasonable := true, identifiedToBrokenContract := true, saleKind := SaleKind.Public, publicTimePlaceNoticeGiven := true, goodsNotInView := true, noticeStatedLocationAndInspection := true, resalePrice := 7000, contractPrice := 10000} == 3000)

-- public sale goods not in view, notice silent (P10): notification must state location and provide for inspection
#guard (resaleRecovery {conditionsOf2703Met := true, goodFaith := true, commerciallyReasonable := true, identifiedToBrokenContract := true, saleKind := SaleKind.Public, publicTimePlaceNoticeGiven := true, goodsNotInView := true, noticeStatedLocationAndInspection := false, resalePrice := 7000, contractPrice := 10000} == 0)

-- public sale does not need private notice (P06 P09): P06 notice applies only to private sale
#guard (resaleRecovery {conditionsOf2703Met := true, goodFaith := true, commerciallyReasonable := true, identifiedToBrokenContract := true, saleKind := SaleKind.Public, privateSaleNoticeGiven := false, publicTimePlaceNoticeGiven := true, resalePrice := 7000, contractPrice := 10000} == 3000)

-- private sale does not need public notice (P06 P09): P09 notice applies only to public sale
#guard (resaleRecovery {conditionsOf2703Met := true, goodFaith := true, commerciallyReasonable := true, identifiedToBrokenContract := true, saleKind := SaleKind.Private, privateSaleNoticeGiven := true, publicTimePlaceNoticeGiven := false, resalePrice := 7000, contractPrice := 10000} == 3000)

-- nothing (P01): no conditions met, zero amounts
#guard (resaleRecovery {} == 0)

-- audit 1 case 0 (whole section): The resale was in good faith, commercially reasonable and identified to the contract, and private-sale notice was given, so the seller gets the resale remedy. The resale brought in $1 more than the contract price. Under P12 that profit is not charged against the seller, so it cannot reduce the 150 in incidental damages. The price difference counts as zero, and the recovery is 150.
#guard (resaleRecovery { conditionsOf2703Met := true, goodFaith := true, commerciallyReasonable := true, identifiedToBrokenContract := true, privateSaleNoticeGiven := true, contractPrice := 1000, resalePrice := 1100, incidentalDamages := 150 } == 150)

end CaliforniaLaw.COM.S2706
