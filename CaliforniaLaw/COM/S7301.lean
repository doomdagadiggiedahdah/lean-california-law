/-!
# Commercial Code § 7301

Status: **passed**

## The law

Stats. 2006, Ch. 254, Sec. 49 (SB 1481, 2005-06 session). In force from 2007-01-01.

**P01** (a) A consignee of a nonnegotiable bill of lading which has given value in good faith, or a holder to which a negotiable bill has been duly negotiated, relying upon the description of the goods in the bill or upon the date shown in the bill, may recover from the issuer damages caused by the misdating of the bill or the nonreceipt or misdescription of the goods, except to the extent that the bill indicates that the issuer does not know whether any part or all of the goods in fact were received or conform to the description, such as in a case in which the description is in terms of marks or labels or kind, quantity, or condition or the receipt or description is qualified by “contents or condition of contents of packages unknown,” “said to contain,” “shipper’s weight, load, and count,” or words of similar import, if that
indication is true.

**P02** (b) If goods are loaded by the issuer of a bill of lading:

**P03** (1) the issuer shall count the packages of goods if shipped in packages and ascertain the kind and quantity if shipped in bulk; and

**P04** (2) words such as “shipper’s weight, load, and count,” or words of similar import indicating that the description was made by the shipper are ineffective except as to goods concealed in packages.

**P05** (c) If bulk goods are loaded by a shipper that makes available to the issuer of a bill of lading adequate facilities for weighing those goods, the issuer shall ascertain the kind and quantity within a reasonable time after receiving the shipper’s request in a record to do so.

**P06** In that case, “shipper’s weight” or words of similar import are ineffective.

**P07** (d) The issuer of a bill of lading, by including in the bill the words “shipper’s weight, load, and count,” or words of
similar import, may indicate that the goods were loaded by the shipper, and, if that statement is true, the issuer is not liable for damages caused by the improper loading.

**P08** However, omission of such words does not imply liability for damages caused by improper loading.

**P09** (e) A shipper guarantees to an issuer the accuracy at the time of shipment of the description, marks, labels, number, kind, quantity, condition, and weight, as furnished by the shipper, and the shipper shall indemnify the issuer against damage caused by inaccuracies in those particulars.

**P10** This right of indemnity does not limit the issuer’s responsibility or liability under the contract of carriage to any person other than the shipper.
-/

/-!
## Choices made where the text is open

- In P01 the reliance requirement is read as applying to both the nonnegotiable consignee and the negotiated holder. Is that right?
- The "shipper's weight" ineffectiveness (P05/P06) is applied to the shipper-described kind of words, with no exception for goods concealed in packages (the exception appears only in P04). Is that right?
- The issuer's duty to count packages and ascertain kind and quantity (P03, P05) is not modelled as a rule because no signature asks for it.
- A disclaimer that covers a different particular than the one in dispute is ignored (as the header says).
- Whether "said to contain" or similar non-shipper disclaimers remain effective when the issuer loaded the goods, given its duty to count and ascertain (P03).
- Whether a weighing request (P05, P06) defeats "load and count" parts of shipper-described words, or only "shipper's weight", when the disputed particular is count rather than weight.
-/

/-!
## Points a checker marked as unclear or missing

- P06 makes only 'shipper's weight' or similar words ineffective. The code treats every shipperDescribedWords disclaimer as ineffective once the P05 facts hold, including 'load, and count'. For bulk goods, count is mostly beside the point, so this is a fair reading.
- P05/P06 are triggered by the facts plus the shipper's request in a record. Whether a reasonable time has passed, or whether the issuer complied, is not considered. The text says 'in that case', which supports this.
- P01 excepts recovery only 'to the extent' the bill disclaims knowledge. The code gives a yes/no for one disputed particular, so partial recovery amounts cannot be expressed.
-/

namespace CaliforniaLaw.COM.S7301

/-- Kind of statement on the bill of lading about the issuer's knowledge of the goods (P01, P04, P06). -/
inductive DisclaimerKind where
  /-- The bill has no statement that the issuer does not know whether goods were received or conform. -/
  | none
  /-- Words like "shipper's weight, load, and count", or similar words indicating the description was made by the shipper (P01, P04, P06). -/
  | shipperDescribedWords
  /-- Other words such as "said to contain", "contents or condition of contents of packages unknown", or marks/labels/kind/quantity/condition terms (P01). -/
  | otherUnknownWords
  deriving DecidableEq, Repr

/-- Facts about a claim against the issuer of a bill of lading (COM 7301). -/
structure Case where
  /-- The claimant is a consignee of a nonnegotiable bill who gave value in good faith (P01). -/
  nonnegotiableConsigneeGaveValueGoodFaith : Bool := false
  /-- The claimant is a holder to whom a negotiable bill was duly negotiated (P01). -/
  dulyNegotiatedHolder : Bool := false
  /-- The claimant relied on the description of the goods or the date in the bill (P01). -/
  reliedOnBill : Bool := false
  /-- The damage was caused by misdating of the bill, or nonreceipt or misdescription of the goods, in the particular now in dispute (P01). -/
  misdatedOrNotReceivedOrMisdescribed : Bool := false
  /-- The kind of statement on the bill that covers the particular in dispute; `none` if no such statement covers that particular, even if the bill disclaims other particulars (P01). -/
  disclaimerCoveringDisputedParticular : DisclaimerKind := DisclaimerKind.none
  /-- That disclaiming statement is true, that is, the issuer in fact did not know (P01). Ignore if there is no disclaimer. -/
  disclaimerTrue : Bool := false
  /-- The goods were loaded by the issuer (P02). -/
  loadedByIssuer : Bool := false
  /-- The disputed goods were concealed in packages (P04). -/
  goodsConcealedInPackages : Bool := false
  /-- Bulk goods were loaded by a shipper who made adequate weighing facilities available to the issuer and requested in a record that the issuer ascertain kind and quantity (P05). Whether the issuer complied is not relevant. -/
  shipperProvidedWeighingAndRequested : Bool := false
  /-- The bill includes "shipper's weight, load, and count" or similar words indicating the goods were loaded by the shipper (P07). -/
  billHasShipperLoadedWords : Bool := false
  /-- The goods were in fact loaded by the shipper (P07). -/
  loadedByShipper : Bool := false
  /-- The shipper furnished the description, marks, labels, number, kind, quantity, condition or weight, and it was inaccurate at the time of shipment (P09). -/
  shipperFurnishedInaccurateParticulars : Bool := false
  /-- The issuer suffered damage caused by that inaccuracy (P09). -/
  damageCausedByInaccuracy : Bool := false
  deriving DecidableEq, Repr

-- "(b)(2) words such as 'shipper's weight, load, and count,' ... are ineffective except as to
-- goods concealed in packages." (applies "If goods are loaded by the issuer")
-- "(c) ... 'shipper's weight' or words of similar import are ineffective." (after a shipper
-- with adequate weighing facilities has requested in a record that the issuer ascertain)
def disclaimerIneffective (c : Case) : Bool :=
  let shipperWords :=
    c.disclaimerCoveringDisputedParticular == DisclaimerKind.shipperDescribedWords
  (shipperWords && c.loadedByIssuer && !c.goodsConcealedInPackages)
    || (shipperWords && c.shipperProvidedWeighingAndRequested)

-- "except to the extent that the bill indicates that the issuer does not know whether any part
-- or all of the goods in fact were received or conform to the description ... if that
-- indication is true."
def disclaimerDefeats (c : Case) : Bool :=
  c.disclaimerCoveringDisputedParticular != DisclaimerKind.none
    && c.disclaimerTrue && !disclaimerIneffective c

/-- True if the claimant may recover damages from the issuer under (a) for misdating, nonreceipt or misdescription (P01). A disclaimer defeats recovery only for the particular it covers, only if true, and is ineffective: if shipper-described words are used where the issuer loaded the goods, except for goods concealed in packages (P04); and if shipper-weight words are used after a qualifying weighing request (P05, P06). Does NOT cover improper-loading damage, the shipper's indemnity, or the amount of damages. -/
-- "A consignee of a nonnegotiable bill of lading which has given value in good faith, or a
-- holder to which a negotiable bill has been duly negotiated, relying upon the description of
-- the goods in the bill or upon the date shown in the bill, may recover from the issuer
-- damages caused by the misdating of the bill or the nonreceipt or misdescription of the goods"
-- Reading: reliance is required for both kinds of claimant.
def issuerLiableForMisdescription (c : Case) : Bool :=
  (c.nonnegotiableConsigneeGaveValueGoodFaith || c.dulyNegotiatedHolder)
    && c.reliedOnBill && c.misdatedOrNotReceivedOrMisdescribed
    && !disclaimerDefeats c

/-- True if the issuer is not liable for damage caused by improper loading because the bill carries shipper-loaded words and the shipper in fact loaded the goods (P07). False means this section gives no such exemption; omission of the words does not by itself make the issuer liable (P08). Does NOT say whether liability exists otherwise. -/
-- "by including in the bill the words 'shipper's weight, load, and count,' ... may indicate
-- that the goods were loaded by the shipper, and, if that statement is true, the issuer is not
-- liable for damages caused by the improper loading."
def issuerExemptFromImproperLoading (c : Case) : Bool :=
  c.billHasShipperLoadedWords && c.loadedByShipper

/-- True if the shipper must indemnify the issuer for damage caused by inaccuracies in the particulars the shipper furnished (P09). Does NOT cover the issuer's liability to anyone other than the shipper (P10). -/
-- "the shipper shall indemnify the issuer against damage caused by inaccuracies in those
-- particulars."
def shipperMustIndemnifyIssuer (c : Case) : Bool :=
  c.shipperFurnishedInaccurateParticulars && c.damageCausedByInaccuracy

#guard issuerLiableForMisdescription { dulyNegotiatedHolder := true, reliedOnBill := true, misdatedOrNotReceivedOrMisdescribed := true } == true
#guard issuerLiableForMisdescription { nonnegotiableConsigneeGaveValueGoodFaith := true, reliedOnBill := true, misdatedOrNotReceivedOrMisdescribed := true } == true
#guard issuerLiableForMisdescription { reliedOnBill := true, misdatedOrNotReceivedOrMisdescribed := true } == false
#guard issuerLiableForMisdescription { dulyNegotiatedHolder := true, misdatedOrNotReceivedOrMisdescribed := true } == false
#guard issuerLiableForMisdescription { dulyNegotiatedHolder := true, reliedOnBill := true } == false
#guard issuerLiableForMisdescription { dulyNegotiatedHolder := true, reliedOnBill := true, misdatedOrNotReceivedOrMisdescribed := true, disclaimerCoveringDisputedParticular := DisclaimerKind.otherUnknownWords, disclaimerTrue := true } == false
#guard issuerLiableForMisdescription { dulyNegotiatedHolder := true, reliedOnBill := true, misdatedOrNotReceivedOrMisdescribed := true, disclaimerCoveringDisputedParticular := DisclaimerKind.otherUnknownWords, disclaimerTrue := false } == true
#guard issuerLiableForMisdescription { dulyNegotiatedHolder := true, reliedOnBill := true, misdatedOrNotReceivedOrMisdescribed := true, disclaimerCoveringDisputedParticular := DisclaimerKind.shipperDescribedWords, disclaimerTrue := true, loadedByIssuer := true } == true
#guard issuerLiableForMisdescription { dulyNegotiatedHolder := true, reliedOnBill := true, misdatedOrNotReceivedOrMisdescribed := true, disclaimerCoveringDisputedParticular := DisclaimerKind.shipperDescribedWords, disclaimerTrue := true, loadedByIssuer := true, goodsConcealedInPackages := true } == false
#guard issuerLiableForMisdescription { dulyNegotiatedHolder := true, reliedOnBill := true, misdatedOrNotReceivedOrMisdescribed := true, disclaimerCoveringDisputedParticular := DisclaimerKind.shipperDescribedWords, disclaimerTrue := true } == false
#guard issuerLiableForMisdescription { dulyNegotiatedHolder := true, reliedOnBill := true, misdatedOrNotReceivedOrMisdescribed := true, disclaimerCoveringDisputedParticular := DisclaimerKind.shipperDescribedWords, disclaimerTrue := true, shipperProvidedWeighingAndRequested := true } == true
#guard issuerExemptFromImproperLoading { billHasShipperLoadedWords := true, loadedByShipper := true } == true
#guard issuerExemptFromImproperLoading { billHasShipperLoadedWords := true, loadedByShipper := false } == false
#guard issuerExemptFromImproperLoading { billHasShipperLoadedWords := false, loadedByShipper := true } == false
#guard shipperMustIndemnifyIssuer { shipperFurnishedInaccurateParticulars := true, damageCausedByInaccuracy := true } == true
#guard shipperMustIndemnifyIssuer { shipperFurnishedInaccurateParticulars := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- duly negotiated holder, no disclaimer (P01): all elements of (a)
#guard (issuerLiableForMisdescription {dulyNegotiatedHolder := true, reliedOnBill := true, misdatedOrNotReceivedOrMisdescribed := true} == true)

-- nonnegotiable consignee gave value (P01): qualifying consignee
#guard (issuerLiableForMisdescription {nonnegotiableConsigneeGaveValueGoodFaith := true, reliedOnBill := true, misdatedOrNotReceivedOrMisdescribed := true} == true)

-- neither kind of claimant (P01): claimant not covered
#guard (issuerLiableForMisdescription {reliedOnBill := true, misdatedOrNotReceivedOrMisdescribed := true} == false)

-- no reliance (P01): must rely on bill
#guard (issuerLiableForMisdescription {dulyNegotiatedHolder := true, misdatedOrNotReceivedOrMisdescribed := true} == false)

-- no misdating or misdescription (P01): no covered damage
#guard (issuerLiableForMisdescription {dulyNegotiatedHolder := true, reliedOnBill := true} == false)

-- true said-to-contain disclaimer (P01): true indication of issuer's lack of knowledge
#guard (issuerLiableForMisdescription {dulyNegotiatedHolder := true, reliedOnBill := true, misdatedOrNotReceivedOrMisdescribed := true, disclaimerCoveringDisputedParticular := DisclaimerKind.otherUnknownWords, disclaimerTrue := true} == false)

-- untrue said-to-contain disclaimer (P01): only if that indication is true
#guard (issuerLiableForMisdescription {dulyNegotiatedHolder := true, reliedOnBill := true, misdatedOrNotReceivedOrMisdescribed := true, disclaimerCoveringDisputedParticular := DisclaimerKind.otherUnknownWords, disclaimerTrue := false} == true)

-- true shipper's weight words, shipper loaded (P01): effective true disclaimer
#guard (issuerLiableForMisdescription {dulyNegotiatedHolder := true, reliedOnBill := true, misdatedOrNotReceivedOrMisdescribed := true, disclaimerCoveringDisputedParticular := DisclaimerKind.shipperDescribedWords, disclaimerTrue := true, loadedByShipper := true} == false)

-- shipper words, issuer loaded, not packaged (P02 P04): shipper words ineffective when issuer loaded
#guard (issuerLiableForMisdescription {dulyNegotiatedHolder := true, reliedOnBill := true, misdatedOrNotReceivedOrMisdescribed := true, disclaimerCoveringDisputedParticular := DisclaimerKind.shipperDescribedWords, disclaimerTrue := true, loadedByIssuer := true} == true)

-- shipper words, issuer loaded, concealed in packages (P02 P04): except as to goods concealed in packages
#guard (issuerLiableForMisdescription {dulyNegotiatedHolder := true, reliedOnBill := true, misdatedOrNotReceivedOrMisdescribed := true, disclaimerCoveringDisputedParticular := DisclaimerKind.shipperDescribedWords, disclaimerTrue := true, loadedByIssuer := true, goodsConcealedInPackages := true} == false)

-- shipper weight words after weighing request (P05 P06): shipper's weight words ineffective
#guard (issuerLiableForMisdescription {dulyNegotiatedHolder := true, reliedOnBill := true, misdatedOrNotReceivedOrMisdescribed := true, disclaimerCoveringDisputedParticular := DisclaimerKind.shipperDescribedWords, disclaimerTrue := true, loadedByShipper := true, shipperProvidedWeighingAndRequested := true} == true)

-- exempt from improper loading (P07): words included and statement true
#guard (issuerExemptFromImproperLoading {billHasShipperLoadedWords := true, loadedByShipper := true} == true)

-- words but shipper did not load (P07): statement untrue
#guard (issuerExemptFromImproperLoading {billHasShipperLoadedWords := true, loadedByShipper := false, loadedByIssuer := true} == false)

-- shipper loaded, no words (P07 P08): no exemption without the words
#guard (issuerExemptFromImproperLoading {loadedByShipper := true} == false)

-- shipper must indemnify (P09): shipper guarantees accuracy and indemnifies
#guard (shipperMustIndemnifyIssuer {shipperFurnishedInaccurateParticulars := true, damageCausedByInaccuracy := true} == true)

-- inaccuracy without damage (P09): no damage caused
#guard (shipperMustIndemnifyIssuer {shipperFurnishedInaccurateParticulars := true} == false)

-- damage without shipper inaccuracy (P09): no inaccurate furnished particulars
#guard (shipperMustIndemnifyIssuer {damageCausedByInaccuracy := true} == false)

end CaliforniaLaw.COM.S7301
