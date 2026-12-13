/-!
# Civil Code § 1742

Status: **passed**

## The law

Stats. 1988, Ch. 819, Sec. 2. In force from between 1988-01-01 and 1990-01-01 (exact day not in files).

**P01** (a) An art dealer shall not sell or consign a multiple into or from this state unless a certificate of authenticity is furnished to the purchaser or consignee, at his or her request, or in any event prior to a sale or consignment, which sets forth as to each multiple, the descriptive information required by Section 1744 for any period.

**P02** If a prospective purchaser so requests, the certificate shall be transmitted to him or her prior to the payment or placing of an order for a multiple.

**P03** If payment is made by a purchaser prior to delivery of such a multiple, this certificate shall be supplied at the time of or prior to delivery.

**P04** With
respect to auctions, this information may be furnished in catalogues or other written materials which are made readily available for consultation and purchase prior to sale, provided that a bill of sale, receipt, or invoice describing the transaction is then provided which makes reference to the catalogue and lot number in which this information is supplied.

**P05** Information supplied pursuant to this subdivision shall be clearly, specifically and distinctly addressed to each of the items listed in Section 1744 unless the required data is not applicable.

**P06** This section is applicable to transactions by and between art dealers and others considered to be art dealers for the purposes of this title.

**P07** (b) An art dealer shall not cause a catalogue, prospectus, flyer, or other written material or advertisement to be distributed in, into, or from this state which solicits a direct sale, by inviting transmittal of payment for a specific multiple, unless it
clearly sets forth, in close physical proximity to the place in such material where the multiple is described, the descriptive information required by Section 1744 for any time period.

**P08** In lieu of this required information, the written material or advertising may set forth the material contained in the following quoted passage, or the passage itself, if the art dealer then supplies the required information prior to or with delivery of the multiple.

**P09** The nonobservance of the terms within the following passage shall constitute a violation of this title:
“California law provides for disclosure in writing of information concerning certain fine prints, photographs, and sculptures prior to effecting a sale of them.

**P10** This law requires disclosure of such matters as the identity of the artist, the artist’s signature, the medium, whether the multiple is a reproduction, the time when the multiple was produced, use of the plate which produced the multiple, and the number of
multiples in a “limited edition.” If a prospective purchaser so requests, the information shall be transmitted to him or her prior to payment, or the placing of an order for a multiple.

**P11** If payment is made by a purchaser prior to delivery of the multiple, this information will be supplied at the time of or prior to delivery, in which case the purchaser is entitled to a refund if, for reasons related to matter contained in such information, he or she returns the multiple in the condition in which received, within 30 days of receiving it.

**P12** In addition, if after payment and delivery, it is ascertained that the information provided is incorrect, the purchaser may be entitled to certain remedies, including refund upon return of the multiple in the condition in which received.”
This requirement is not applicable to general written material or advertising which does not constitute an offer to effect a specific sale.

**P13** (c) In each place of business in the state where an art dealer is regularly engaged in sales of multiples, the art dealer shall post in a conspicuous place, a sign which, in a legible format, contains the information included in the following passage:
“California law provides for the disclosure in writing of certain information concerning prints, photographs, and sculpture casts.

**P14** This information is available to you, and you may request to receive it prior to purchase.”

**P15** (d) If an art dealer offering multiples by means of a catalogue, prospectus, flyer or other written material or advertisement distributed in, into or from this state disclaims knowledge as to any relevant detail referred to in Section 1744, he or she shall so state specifically and categorically with regard to each such detail to the end that the purchaser shall be enabled to judge the degree of uniqueness or
scarcity of each multiple contained in the edition so offered.

**P16** Describing the edition as an edition of “reproductions” eliminates the need to furnish further informational details unless the edition was allegedly published in a signed, numbered, or limited edition, or any combination thereof, in which case all of the informational details are required to be furnished.

**P17** (e) Whenever an artist sells or consigns a multiple of his or her own creation or conception, the artist shall disclose the information required by Section 1744, but an artist shall not otherwise be regarded as an art dealer.
-/

/-!
## Choices made where the text is open

- An artist selling own work was treated as never being a dealer, even if sellerIsArtDealer is also true. If the same person is a dealer for other reasons, should the dealer duties apply? Confirm.
- At auction, the catalogue plus bill-of-sale route was treated as fully replacing the certificate, including the request and pre-delivery payment timing rules. Confirm.
- Outside auctions, a certificate furnished before sale was also required to be sent before payment on request and supplied by delivery when paid early, as separate conditions. The text could be read as these only restating the main duty.
- "At his or her request, or in any event prior to a sale" was read as: furnishing before sale is always required, whether or not requested.
- "Clearly, specifically and distinctly addressed to each of the items" is folded into the single certificateFurnishedBeforeSale fact; "unless not applicable" is left to the caller.
- The header has no facts for subdivisions (b) and (d) (advertising and disclaimers), so those were not modelled.
- The header has no fact for the "regularly engaged" test beyond the single place-of-business flag; sign content and conspicuousness are folded into signPosted.
- Payment before delivery, certificate not furnished before the sale but supplied at or before delivery: P01 says "in any event prior to a sale" while P03 allows supply at delivery.
- Seller flagged both as art dealer and as artist selling own work: whether P17 removes dealer status.
-/

/-!
## Points a checker marked as unclear or missing

- P01 ('in any event prior to a sale') vs P03 ('if payment is made prior to delivery ... supplied at the time of or prior to delivery'). The code requires BOTH before-sale furnishing and by-delivery supply. P03 could instead be read as a relaxed timing rule for prepaid sales, in which case a certificate supplied by delivery without before-sale furnishing would be compliant.
- the code treats the auction catalogue route (P04) as fully replacing the certificate, including the P02 on-request transmission. That is a fair reading, since the catalogue must be available before the sale.
- When payment comes before delivery (P03), the code still requires the certificate before the sale and also by delivery. P03 could instead be read as replacing the 'prior to sale' timing for prepaid orders. Both readings are fair.
- In the auction alternative (P04), the code ignores a P02 request for a certificate. That is fair, because P04 lets the information be furnished in catalogues.
- The artist's own duty under P17 to disclose the 1744 information is not modeled. An artist selling their own work with no disclosure yields no violation.
- Subdivisions (b) (advertising and the quoted passage, including the 30-day refund term), (d) (disclaimers) and the P16 'reproductions' rule are not modeled. P05's item-by-item requirement is folded into the certificate flag.
-/

namespace CaliforniaLaw.CIV.S1742

/-- The kind of sale transaction. -/
inductive Channel where
  /-- An ordinary (non-auction) sale or consignment. -/
  | ordinary
  /-- A sale at auction (P04). -/
  | auction
  deriving DecidableEq, Repr

/-- Facts about one multiple (print, photograph, sculpture cast) transaction (CIV 1742). -/
structure Case where
  /-- P06: the seller is an art dealer or considered an art dealer under this title. -/
  sellerIsArtDealer : Bool := false
  /-- P17 (e): the seller is the artist selling or consigning a multiple of their own creation (the artist is not otherwise an art dealer). -/
  sellerIsArtistOfOwnWork : Bool := false
  /-- P01: the multiple is sold or consigned into or from California. -/
  intoOrFromCalifornia : Bool := false
  /-- P04: whether the sale is ordinary or an auction. -/
  channel : Channel := Channel.ordinary
  /-- P01, P05: a certificate was furnished with the Section 1744 descriptive information, clearly addressed to each item (unless not applicable), before the sale or consignment. -/
  certificateFurnishedBeforeSale : Bool := false
  /-- P04: at auction, the information was in catalogues or written materials readily available before the sale. -/
  auctionInfoInCatalogueAvailable : Bool := false
  /-- P04: at auction, a bill of sale, receipt or invoice was provided referencing the catalogue and lot number. -/
  auctionBillReferencesCatalogueLot : Bool := false
  /-- P02: the prospective purchaser requested the certificate before payment or ordering. -/
  purchaserRequestedCertificate : Bool := false
  /-- P02: the certificate was transmitted before payment or placing an order (relevant when requested). -/
  certificateSentBeforePaymentOnRequest : Bool := false
  /-- P03: payment was made before delivery. -/
  paidBeforeDelivery : Bool := false
  /-- P03: the certificate was supplied at or before delivery. -/
  certificateSuppliedByDelivery : Bool := false
  /-- P13 (c): the art dealer has a place of business in California where they are regularly engaged in selling multiples. -/
  hasCaliforniaPlaceOfBusinessRegularlySelling : Bool := false
  /-- P13, P14 (c): a conspicuous, legible sign with the required passage is posted at that place of business. -/
  signPosted : Bool := false
  deriving DecidableEq, Repr

/-- Whether the certificate duties of (a) were met (helper). -/
/- P01: "unless a certificate of authenticity is furnished to the purchaser or consignee, at his or her
   request, or in any event prior to a sale or consignment".
   P02: "If a prospective purchaser so requests, the certificate shall be transmitted to him or her
   prior to the payment or placing of an order for a multiple."
   P03: "If payment is made by a purchaser prior to delivery ..., this certificate shall be supplied at
   the time of or prior to delivery."
   P04: "With respect to auctions, this information may be furnished in catalogues or other written
   materials which are made readily available ... provided that a bill of sale, receipt, or invoice
   ... makes reference to the catalogue and lot number".
   Reading: the ordinary path needs the certificate plus the P02 and P03 timing rules; the auction
   path is an alternative that needs both the catalogue and the bill. -/
def certificateOk (c : Case) : Bool :=
  (c.certificateFurnishedBeforeSale &&
    (!c.purchaserRequestedCertificate || c.certificateSentBeforePaymentOnRequest) &&
    (!c.paidBeforeDelivery || c.certificateSuppliedByDelivery)) ||
  (c.channel == Channel.auction && c.auctionInfoInCatalogueAvailable &&
    c.auctionBillReferencesCatalogueLot)

/-- Whether the dealer violated subdivision (a) (P01-P06) for this transaction: the seller is an art dealer (not merely an artist selling own work, P17), the sale is into or from California, and no certificate was furnished on time (or, at auction, the catalogue and bill-of-sale alternative was not met). Does NOT cover advertising (b) or disclaimer (d) rules. -/
/- P01: "An art dealer shall not sell or consign a multiple into or from this state unless a certificate
   of authenticity is furnished ..."
   P06: "This section is applicable to transactions by and between art dealers and others considered
   to be art dealers for the purposes of this title."
   P17: "...an artist shall not otherwise be regarded as an art dealer." -/
def certificateViolation (c : Case) : Bool :=
  c.sellerIsArtDealer && c.intoOrFromCalifornia && !certificateOk c

/-- Whether the dealer violated the sign-posting rule of subdivision (c) (P13-P14). -/
/- P13: "In each place of business in the state where an art dealer is regularly engaged in sales of
   multiples, the art dealer shall post in a conspicuous place, a sign which, in a legible format,
   contains the information included in the following passage ..." -/
def signViolation (c : Case) : Bool :=
  c.sellerIsArtDealer && c.hasCaliforniaPlaceOfBusinessRegularlySelling && !c.signPosted

#guard certificateViolation { sellerIsArtDealer := true, intoOrFromCalifornia := true } == true
#guard certificateViolation { sellerIsArtDealer := true, intoOrFromCalifornia := true, certificateFurnishedBeforeSale := true } == false
#guard certificateViolation { sellerIsArtDealer := true, certificateFurnishedBeforeSale := false } == false
#guard certificateViolation { sellerIsArtistOfOwnWork := true, intoOrFromCalifornia := true } == false
#guard certificateViolation { sellerIsArtDealer := true, intoOrFromCalifornia := true, certificateFurnishedBeforeSale := true, purchaserRequestedCertificate := true } == true
#guard certificateViolation { sellerIsArtDealer := true, intoOrFromCalifornia := true, certificateFurnishedBeforeSale := true, purchaserRequestedCertificate := true, certificateSentBeforePaymentOnRequest := true } == false
#guard certificateViolation { sellerIsArtDealer := true, intoOrFromCalifornia := true, certificateFurnishedBeforeSale := true, paidBeforeDelivery := true } == true
#guard certificateViolation { sellerIsArtDealer := true, intoOrFromCalifornia := true, certificateFurnishedBeforeSale := true, paidBeforeDelivery := true, certificateSuppliedByDelivery := true } == false
#guard certificateViolation { sellerIsArtDealer := true, intoOrFromCalifornia := true, channel := .auction, auctionInfoInCatalogueAvailable := true, auctionBillReferencesCatalogueLot := true } == false
#guard certificateViolation { sellerIsArtDealer := true, intoOrFromCalifornia := true, channel := .auction, auctionInfoInCatalogueAvailable := true } == true
#guard certificateViolation { sellerIsArtDealer := true, intoOrFromCalifornia := true, auctionInfoInCatalogueAvailable := true, auctionBillReferencesCatalogueLot := true } == true
#guard signViolation { sellerIsArtDealer := true, hasCaliforniaPlaceOfBusinessRegularlySelling := true } == true
#guard signViolation { sellerIsArtDealer := true, hasCaliforniaPlaceOfBusinessRegularlySelling := true, signPosted := true } == false
#guard signViolation { sellerIsArtDealer := true, signPosted := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- dealer furnished certificate (P01): certificate furnished before sale
#guard (certificateViolation {sellerIsArtDealer := true, intoOrFromCalifornia := true, certificateFurnishedBeforeSale := true} == false)

-- dealer no certificate (P01): no certificate furnished
#guard (certificateViolation {sellerIsArtDealer := true, intoOrFromCalifornia := true} == true)

-- artist own work, not dealer (P17): artist not otherwise regarded as art dealer
#guard (certificateViolation {sellerIsArtistOfOwnWork := true, intoOrFromCalifornia := true} == false)

-- not into or from California (P01): only sales into or from this state
#guard (certificateViolation {sellerIsArtDealer := true, intoOrFromCalifornia := false} == false)

-- auction with catalogue and bill (P04): auction alternative met
#guard (certificateViolation {sellerIsArtDealer := true, intoOrFromCalifornia := true, channel := Channel.auction, auctionInfoInCatalogueAvailable := true, auctionBillReferencesCatalogueLot := true} == false)

-- auction catalogue, no bill (P04): proviso requires bill referencing catalogue and lot
#guard (certificateViolation {sellerIsArtDealer := true, intoOrFromCalifornia := true, channel := Channel.auction, auctionInfoInCatalogueAvailable := true} == true)

-- auction bill, no catalogue (P04): information not in available catalogue
#guard (certificateViolation {sellerIsArtDealer := true, intoOrFromCalifornia := true, channel := Channel.auction, auctionBillReferencesCatalogueLot := true} == true)

-- auction with certificate (P01 P04): catalogue route is permissive; certificate satisfies P01
#guard (certificateViolation {sellerIsArtDealer := true, intoOrFromCalifornia := true, channel := Channel.auction, certificateFurnishedBeforeSale := true} == false)

-- catalogue alternative at ordinary sale (P01 P04): catalogue alternative only for auctions
#guard (certificateViolation {sellerIsArtDealer := true, intoOrFromCalifornia := true, channel := Channel.ordinary, auctionInfoInCatalogueAvailable := true, auctionBillReferencesCatalogueLot := true} == true)

-- requested but not sent before payment (P02): on request, must be transmitted before payment or order
#guard (certificateViolation {sellerIsArtDealer := true, intoOrFromCalifornia := true, certificateFurnishedBeforeSale := true, purchaserRequestedCertificate := true, certificateSentBeforePaymentOnRequest := false} == true)

-- requested and sent before payment (P02): request honoured
#guard (certificateViolation {sellerIsArtDealer := true, intoOrFromCalifornia := true, certificateFurnishedBeforeSale := true, purchaserRequestedCertificate := true, certificateSentBeforePaymentOnRequest := true} == false)

-- artist own work at auction, nothing (P17): not an art dealer
#guard (certificateViolation {sellerIsArtistOfOwnWork := true, intoOrFromCalifornia := true, channel := Channel.auction} == false)

-- sign missing (P13 P14): dealer must post sign
#guard (signViolation {sellerIsArtDealer := true, hasCaliforniaPlaceOfBusinessRegularlySelling := true, signPosted := false} == true)

-- sign posted (P13 P14): sign posted
#guard (signViolation {sellerIsArtDealer := true, hasCaliforniaPlaceOfBusinessRegularlySelling := true, signPosted := true} == false)

-- no California place of business (P13): duty only at places in the state regularly selling multiples
#guard (signViolation {sellerIsArtDealer := true, hasCaliforniaPlaceOfBusinessRegularlySelling := false} == false)

-- artist not dealer, no sign (P13 P17): sign duty is on art dealers
#guard (signViolation {sellerIsArtistOfOwnWork := true, hasCaliforniaPlaceOfBusinessRegularlySelling := true} == false)

-- audit 1 case 0 (whole section): The seller is an art dealer in its own right, so P01 applies, and no certificate was furnished for a sale into California. The other side would say P17 takes an artist selling their own work out of the dealer rules. But P17 still requires the same Section 1744 disclosure, and 'not otherwise be regarded' only stops artist status by itself from making someone a dealer. It does not excuse someone who is already a dealer.
#guard (certificateViolation { sellerIsArtDealer := true, sellerIsArtistOfOwnWork := true, intoOrFromCalifornia := true } == true)

-- audit 1 case 1 (whole section): The seller is an art dealer with a California place of business where they regularly sell multiples, and no sign is posted. P17's 'not otherwise be regarded as an art dealer' only stops artist status by itself from making someone a dealer. It does not excuse someone who is a dealer independently, so the sign rule in (c) applies.
#guard (signViolation { sellerIsArtDealer := true, sellerIsArtistOfOwnWork := true, hasCaliforniaPlaceOfBusinessRegularlySelling := true } == true)

end CaliforniaLaw.CIV.S1742
