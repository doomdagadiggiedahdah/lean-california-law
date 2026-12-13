/-!
# Civil Code § 1631

Status: **passed**

## The law

Stats. 1959, Ch. 222. In force from between 1959-01-01 and 1961-01-01 (exact day not in files).

**P01** Every person in this State who sells machinery used or to be used for mining purposes shall, at the time of sale, give to the buyer a bill of sale for the machinery.

**P02** The seller shall keep a written record of the sale, giving the date thereof, describing the machinery, and showing the name and address of the buyer, and the buyer, if in this State, shall keep a record of his purchase, giving the name and address of the seller, describing the machinery, and showing the date of the purchase.
-/

/-!
## Choices made where the text is open

- Does the buyer's record duty apply when the seller is outside this State? The text says "the buyer, if in this State" and does not mention the seller's location; I followed the header and tied it only to buyer location and mining machinery.
- Does the seller's record duty (P02) apply to out-of-state sellers? I read "The seller" as the seller in P01 (a person in this State).
- Does the buyer's record have to be written? The text says only "a record" for the buyer, so I did not require it.
- In-state buyer purchasing mining machinery from an out-of-state seller: the section covers sales by persons in this State, so whether the buyer's record duty arises is unclear.
-/

/-!
## Points a checker marked as unclear or missing

- sellerDutiesMet returns false when the section does not apply (non-mining machinery or an out-of-state seller). buyerDutyMet returns true in the matching not-applicable case. The seller-side convention is documented, but 'duties met = false' for a seller who owes no duty reads oddly.
- P02 says 'written' only for the seller's record. The buyer's record is modeled only as 'kept', which matches the text.
- buyerDutyMet treats the buyer's record duty (P02) as arising only when the seller is in this State, because 'the buyer' refers back to the P01 sale by a person in this State. That is a fair reading; the other reading would impose the duty on an in-State buyer purchasing from an out-of-State seller.
- there is no fact for when the bill of sale was given beyond 'at the time of sale', and no fact for whether the record is 'written' for the buyer (P02 only says 'record' for the buyer, and the code does not require it to be written, which matches the text).
-/

namespace CaliforniaLaw.CIV.S1631

/-- Facts about one sale of machinery (P01, P02). -/
structure Case where
  /-- P01: the machinery is used or to be used for mining purposes. -/
  machineryForMining : Bool := true
  /-- P01: the seller is a person in this State. -/
  sellerInState : Bool := true
  /-- P01: the seller gave the buyer a bill of sale at the time of sale. -/
  billOfSaleGivenAtSale : Bool := false
  /-- P02: the seller keeps a written record of the sale. -/
  sellerRecordWritten : Bool := false
  /-- P02: the seller's record gives the date of the sale. -/
  sellerRecordHasDate : Bool := false
  /-- P02: the seller's record describes the machinery. -/
  sellerRecordDescribesMachinery : Bool := false
  /-- P02: the seller's record shows the buyer's name and address. -/
  sellerRecordHasBuyerNameAddress : Bool := false
  /-- P02: the buyer is in this State. -/
  buyerInState : Bool := true
  /-- P02: the buyer keeps a record of the purchase. -/
  buyerRecordKept : Bool := false
  /-- P02: the buyer's record gives the seller's name and address. -/
  buyerRecordHasSellerNameAddress : Bool := false
  /-- P02: the buyer's record describes the machinery. -/
  buyerRecordDescribesMachinery : Bool := false
  /-- P02: the buyer's record shows the date of purchase. -/
  buyerRecordHasDate : Bool := false
  deriving DecidableEq, Repr

/-- True if the seller has met both duties: bill of sale at time of sale (P01) and the complete written record (P02). False also if the section does not apply to the seller. Does NOT cover penalties. -/
/- "Every person in this State who sells machinery used or to be used for mining purposes shall, at the time of sale, give to the buyer a bill of sale for the machinery."
   "The seller shall keep a written record of the sale, giving the date thereof, describing the machinery, and showing the name and address of the buyer"
   All listed items are required (the "and"s are cumulative). Not applicable (seller out of State or not mining) gives false, as the header says. -/
def sellerDutiesMet (c : Case) : Bool :=
  c.machineryForMining && c.sellerInState && c.billOfSaleGivenAtSale
    && c.sellerRecordWritten && c.sellerRecordHasDate
    && c.sellerRecordDescribesMachinery && c.sellerRecordHasBuyerNameAddress

/-- True if the buyer has met the duty to keep a complete record of the purchase (P02), or the duty does not apply (buyer not in this State, or not mining machinery). Does NOT cover penalties. -/
/- "the buyer, if in this State, shall keep a record of his purchase, giving the name and address of the seller, describing the machinery, and showing the date of the purchase."
   Reading: "the buyer" and "the sale" point back to the sale in P01, which is a sale by a person in this State. If the seller is out of State the buyer's duty never arises (met by default). -/
def buyerDutyMet (c : Case) : Bool :=
  !(c.machineryForMining && c.sellerInState && c.buyerInState)
    || (c.buyerRecordKept && c.buyerRecordHasSellerNameAddress
        && c.buyerRecordDescribesMachinery && c.buyerRecordHasDate)

def fullSeller : Case :=
  { billOfSaleGivenAtSale := true, sellerRecordWritten := true, sellerRecordHasDate := true,
    sellerRecordDescribesMachinery := true, sellerRecordHasBuyerNameAddress := true }

def fullBuyer : Case :=
  { buyerRecordKept := true, buyerRecordHasSellerNameAddress := true,
    buyerRecordDescribesMachinery := true, buyerRecordHasDate := true }

#guard sellerDutiesMet fullSeller == true
#guard sellerDutiesMet { fullSeller with billOfSaleGivenAtSale := false } == false
#guard sellerDutiesMet { fullSeller with sellerRecordWritten := false } == false
#guard sellerDutiesMet { fullSeller with sellerRecordHasDate := false } == false
#guard sellerDutiesMet { fullSeller with sellerRecordDescribesMachinery := false } == false
#guard sellerDutiesMet { fullSeller with sellerRecordHasBuyerNameAddress := false } == false
#guard sellerDutiesMet { fullSeller with machineryForMining := false } == false
#guard sellerDutiesMet { fullSeller with sellerInState := false } == false
#guard buyerDutyMet fullBuyer == true
#guard buyerDutyMet {} == false
#guard buyerDutyMet { fullBuyer with buyerRecordHasDate := false } == false
#guard buyerDutyMet { fullBuyer with buyerRecordHasSellerNameAddress := false } == false
#guard buyerDutyMet { buyerInState := false } == true
#guard buyerDutyMet { sellerInState := false } == true
#guard buyerDutyMet { machineryForMining := false } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- seller all done (P01 P02): bill and full record
#guard (sellerDutiesMet {billOfSaleGivenAtSale := true, sellerRecordWritten := true, sellerRecordHasDate := true, sellerRecordDescribesMachinery := true, sellerRecordHasBuyerNameAddress := true} == true)

-- seller no bill of sale (P01): bill required
#guard (sellerDutiesMet {billOfSaleGivenAtSale := false, sellerRecordWritten := true, sellerRecordHasDate := true, sellerRecordDescribesMachinery := true, sellerRecordHasBuyerNameAddress := true} == false)

-- seller no written record (P02): written record required
#guard (sellerDutiesMet {billOfSaleGivenAtSale := true, sellerRecordWritten := false, sellerRecordHasDate := true, sellerRecordDescribesMachinery := true, sellerRecordHasBuyerNameAddress := true} == false)

-- seller record no date (P02): date required
#guard (sellerDutiesMet {billOfSaleGivenAtSale := true, sellerRecordWritten := true, sellerRecordHasDate := false, sellerRecordDescribesMachinery := true, sellerRecordHasBuyerNameAddress := true} == false)

-- seller record no description (P02): description required
#guard (sellerDutiesMet {billOfSaleGivenAtSale := true, sellerRecordWritten := true, sellerRecordHasDate := true, sellerRecordDescribesMachinery := false, sellerRecordHasBuyerNameAddress := true} == false)

-- seller record no buyer name (P02): buyer name and address required
#guard (sellerDutiesMet {billOfSaleGivenAtSale := true, sellerRecordWritten := true, sellerRecordHasDate := true, sellerRecordDescribesMachinery := true, sellerRecordHasBuyerNameAddress := false} == false)

-- seller not mining machinery (P01): section does not apply: false per header
#guard (sellerDutiesMet {machineryForMining := false, billOfSaleGivenAtSale := true, sellerRecordWritten := true, sellerRecordHasDate := true, sellerRecordDescribesMachinery := true, sellerRecordHasBuyerNameAddress := true} == false)

-- seller out of state (P01): section does not apply: false per header
#guard (sellerDutiesMet {sellerInState := false, billOfSaleGivenAtSale := true, sellerRecordWritten := true, sellerRecordHasDate := true, sellerRecordDescribesMachinery := true, sellerRecordHasBuyerNameAddress := true} == false)

-- buyer all done (P02): full record
#guard (buyerDutyMet {buyerRecordKept := true, buyerRecordHasSellerNameAddress := true, buyerRecordDescribesMachinery := true, buyerRecordHasDate := true} == true)

-- buyer no record (P02): in-state buyer must keep record
#guard (buyerDutyMet {} == false)

-- buyer record no seller name (P02): seller name and address required
#guard (buyerDutyMet {buyerRecordKept := true, buyerRecordHasSellerNameAddress := false, buyerRecordDescribesMachinery := true, buyerRecordHasDate := true} == false)

-- buyer record no description (P02): description required
#guard (buyerDutyMet {buyerRecordKept := true, buyerRecordHasSellerNameAddress := true, buyerRecordDescribesMachinery := false, buyerRecordHasDate := true} == false)

-- buyer record no date (P02): date required
#guard (buyerDutyMet {buyerRecordKept := true, buyerRecordHasSellerNameAddress := true, buyerRecordDescribesMachinery := true, buyerRecordHasDate := false} == false)

-- buyer out of state (P02): duty only if buyer in this State
#guard (buyerDutyMet {buyerInState := false} == true)

-- buyer not mining machinery (P01 P02): duty does not apply
#guard (buyerDutyMet {machineryForMining := false} == true)

-- seller duty independent of buyer (P02): seller's duty not conditioned on buyer location
#guard (sellerDutiesMet {buyerInState := false, billOfSaleGivenAtSale := true, sellerRecordWritten := true, sellerRecordHasDate := true, sellerRecordDescribesMachinery := true, sellerRecordHasBuyerNameAddress := true} == true)

-- audit 1 case 0 (whole section): P02's "the seller", "the sale" and "the buyer" point back to the sale described in P01, which is only a sale by a person in this State. So when the seller is out of state, the buyer's record-keeping duty never arises and is met by default. The other side would say an in-state buyer must keep a record of any purchase. But "if in this State" only narrows which buyers in P01's sales are covered; it does not add sales by out-of-state sellers.
#guard (buyerDutyMet ({ sellerInState := false } : Case) == true)

end CaliforniaLaw.CIV.S1631
