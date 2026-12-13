/-!
# Commercial Code § 2328

Status: **passed**

## The law

Stats. 1963, Ch. 819. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** (1) In a sale by auction if goods are put up in lots each lot is the subject of a separate sale.

**P02** (2) A sale by auction is complete when the auctioneer so announces by the fall of the hammer or in other customary manner.

**P03** Where a bid is made while the hammer is falling in acceptance of a prior bid the auctioneer may in his discretion reopen the bidding or declare the goods sold under the bid on which the hammer was falling.

**P04** (3) Such a sale is with reserve unless the goods are in explicit terms put up without reserve.

**P05** In an auction with reserve the auctioneer may withdraw the goods at any time until he announces completion of the sale.

**P06** In an auction without reserve, after the auctioneer calls for bids on an article or lot, that article or lot cannot be withdrawn unless no bid is made within a reasonable time.

**P07** In either case a bidder may retract his bid until the auctioneer’s announcement of completion of the sale,
but a bidder’s retraction does not revive any previous bid.

**P08** (4) If the auctioneer knowingly receives a bid on the seller’s behalf or the seller makes or procures such a bid, and notice has not been given that liberty for such bidding is reserved, the buyer may at his option avoid the sale or take the goods at the price of the last good faith bid prior to the completion of the sale.

**P09** This subdivision shall not apply to any bid at a forced sale.
-/

/-!
## Choices made where the text is open

- Does "knowingly" in P08 apply only to the auctioneer, or also to a seller's bid? Modelled: only the auctioneer; a seller's own or procured bid always counts.
- If there was no prior good faith bid, what price may the buyer take the goods at? Modelled: the header value lastGoodFaithBidCents (default 0).
- In an auction without reserve, is withdrawal allowed only when no bid at all was made in a reasonable time? Modelled: yes (no bid made and a reasonable time passed).
- Withdrawal after the sale is announced complete is read as not allowed in either kind of auction.
- P03 (late bid while the hammer is falling) is a matter of the auctioneer's discretion and is not modelled.
- Without reserve, completion already announced: whether withdrawal is possible is not addressed directly.
-/

/-!
## Points a checker marked as unclear or missing

- the code lets a with-reserve lot be withdrawn after the call for bids, until completion. This matches P05.
- buyerMayAvoid does not require that a sale has been completed or that a buyer exists. It only decides whether the P08 option is available, given the seller-bidding facts.
- Bidder retraction (P07), including the rule that retraction does not revive an earlier bid, is not modelled.
- The bid made while the hammer is falling (P03) is not modelled.
-/

namespace CaliforniaLaw.COM.S2328

/-- One lot at an auction. Each lot is a separate sale (P01), so a Case is a single lot. -/
structure Case where
  /-- True if the goods were put up in explicit terms without reserve; otherwise the sale is with reserve (P04). -/
  explicitlyWithoutReserve : Bool := false
  /-- True if the auctioneer has announced completion of the sale, by hammer or other customary manner (P02). -/
  completionAnnounced : Bool := false
  /-- True if the auctioneer has called for bids on this lot (P06). -/
  calledForBids : Bool := false
  /-- True if some bid has been made on this lot since the call for bids (P06). -/
  bidMade : Bool := false
  /-- True if a reasonable time passed with no bid after the call for bids (P06). -/
  reasonableTimePassedNoBid : Bool := false
  /-- True if the auctioneer knowingly received a bid on the seller's behalf, or the seller made or procured a bid (P08). -/
  sellerBidMade : Bool := false
  /-- True if notice was given that liberty for seller bidding is reserved (P08). -/
  sellerBiddingReserved : Bool := false
  /-- True if the sale is a forced sale (P09). -/
  forcedSale : Bool := false
  /-- Amount in cents of the last good faith bid before completion of the sale (P08). -/
  lastGoodFaithBidCents : Nat := 0
  deriving DecidableEq, Repr

/-- May the auctioneer withdraw this lot now? With reserve: until completion is announced (P05). Without reserve: not once bids were called for, unless no bid was made within a reasonable time (P06); before the call for bids, until completion. Does NOT cover bidder retraction. -/
/- "In an auction with reserve the auctioneer may withdraw the goods at any time until he announces completion of the sale."
   "In an auction without reserve, after the auctioneer calls for bids on an article or lot, that article or lot cannot be withdrawn unless no bid is made within a reasonable time."
   "Such a sale is with reserve unless the goods are in explicit terms put up without reserve."
   Reading: once completion is announced, no withdrawal in either kind of sale. For a no-reserve lot after the call for bids,
   withdrawal is possible only if a reasonable time passed with no bid (bidMade is not consulted; the flag
   reasonableTimePassedNoBid already says "no bid"). -/
def mayWithdraw (c : Case) : Bool :=
  if c.completionAnnounced then false
  else if c.explicitlyWithoutReserve && c.calledForBids then c.reasonableTimePassedNoBid
  else true

/-- May the buyer at his option avoid the sale because of seller bidding? True if a seller bid was made, no notice of reserved liberty was given, and it is not a forced sale (P08, P09). -/
/- "If the auctioneer knowingly receives a bid on the seller's behalf or the seller makes or procures such a bid, and notice has not been given that liberty for such bidding is reserved, the buyer may at his option avoid the sale..."
   "This subdivision shall not apply to any bid at a forced sale." -/
def buyerMayAvoid (c : Case) : Bool :=
  c.sellerBidMade && !c.sellerBiddingReserved && !c.forcedSale

/-- Price in cents at which the buyer may take the goods instead of avoiding: the last good faith bid before completion when buyerMayAvoid holds (P08); none otherwise. -/
/- "...or take the goods at the price of the last good faith bid prior to the completion of the sale." -/
def priceIfTaken (c : Case) : Option Nat :=
  if buyerMayAvoid c then some c.lastGoodFaithBidCents else none

-- Tests
#guard mayWithdraw {} == true
#guard mayWithdraw { completionAnnounced := true } == false
#guard mayWithdraw { explicitlyWithoutReserve := true } == true
#guard mayWithdraw { explicitlyWithoutReserve := true, calledForBids := true, bidMade := true } == false
#guard mayWithdraw { explicitlyWithoutReserve := true, calledForBids := true, reasonableTimePassedNoBid := true } == true
#guard mayWithdraw { explicitlyWithoutReserve := true, calledForBids := true, reasonableTimePassedNoBid := true, completionAnnounced := true } == false
#guard mayWithdraw { calledForBids := true, bidMade := true } == true
#guard buyerMayAvoid { sellerBidMade := true } == true
#guard buyerMayAvoid { sellerBidMade := true, sellerBiddingReserved := true } == false
#guard buyerMayAvoid { sellerBidMade := true, forcedSale := true } == false
#guard buyerMayAvoid {} == false
#guard priceIfTaken { sellerBidMade := true, lastGoodFaithBidCents := 5000 } == some 5000
#guard priceIfTaken { sellerBidMade := true, lastGoodFaithBidCents := 0 } == some 0
#guard priceIfTaken { lastGoodFaithBidCents := 5000 } == none
#guard priceIfTaken { sellerBidMade := true, forcedSale := true, lastGoodFaithBidCents := 5000 } == none

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- with reserve, before completion (P04 P05): with reserve: withdraw any time until completion announced
#guard (mayWithdraw {} == true)

-- with reserve, bids called and made, not complete (P05): with reserve: bids do not prevent withdrawal before completion
#guard (mayWithdraw { calledForBids := true, bidMade := true } == true)

-- with reserve, completion announced (P02 P05): may withdraw only until completion announced
#guard (mayWithdraw { calledForBids := true, bidMade := true, completionAnnounced := true } == false)

-- without reserve, called, bid made (P06): cannot withdraw after call for bids once a bid is made
#guard (mayWithdraw { explicitlyWithoutReserve := true, calledForBids := true, bidMade := true } == false)

-- without reserve, called, no bid in reasonable time (P06): exception: no bid made within a reasonable time
#guard (mayWithdraw { explicitlyWithoutReserve := true, calledForBids := true, reasonableTimePassedNoBid := true } == true)

-- without reserve, called, no bid yet, reasonable time not passed (P06): reasonable time has not passed
#guard (mayWithdraw { explicitlyWithoutReserve := true, calledForBids := true } == false)

-- without reserve, before call for bids (P06): restriction starts only after call for bids
#guard (mayWithdraw { explicitlyWithoutReserve := true } == true)

-- seller bid, no notice, not forced (P08): buyer may avoid the sale
#guard (buyerMayAvoid { sellerBidMade := true } == true)

-- seller bid with reserved liberty (P08): notice given that liberty reserved
#guard (buyerMayAvoid { sellerBidMade := true, sellerBiddingReserved := true } == false)

-- seller bid at forced sale (P09): subdivision does not apply at a forced sale
#guard (buyerMayAvoid { sellerBidMade := true, forcedSale := true } == false)

-- no seller bid (P08): no seller bid made
#guard (buyerMayAvoid {} == false)

-- price at last good faith bid (P08): buyer may take goods at last good faith bid
#guard (priceIfTaken { sellerBidMade := true, lastGoodFaithBidCents := 50000 } == some 50000)

-- price when liberty reserved (P08): no option when liberty reserved
#guard (priceIfTaken { sellerBidMade := true, sellerBiddingReserved := true, lastGoodFaithBidCents := 50000 } == (none : Option Nat))

-- price at forced sale (P09): subdivision does not apply at forced sale
#guard (priceIfTaken { sellerBidMade := true, forcedSale := true, lastGoodFaithBidCents := 50000 } == (none : Option Nat))

-- price with no seller bid (P08): no seller bid
#guard (priceIfTaken { lastGoodFaithBidCents := 50000 } == (none : Option Nat))

-- seller bid, without reserve auction (P08): P08 applies in either kind of auction
#guard (buyerMayAvoid { sellerBidMade := true, explicitlyWithoutReserve := true } == true)

-- audit 1 case 0 (whole section): The goods were put up without reserve and bids were called for, but a reasonable time passed with no bid, so the exception applies. A bid made only after that time does not change the fact that no bid was made within a reasonable time, so the auctioneer may withdraw the lot.
#guard (mayWithdraw { explicitlyWithoutReserve := true, calledForBids := true, bidMade := true, reasonableTimePassedNoBid := true } == true)

end CaliforniaLaw.COM.S2328
