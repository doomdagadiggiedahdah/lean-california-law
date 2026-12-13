/-!
# Business and Professions Code § 17509

Status: **passed**

## The law

Stats. 1998, Ch. 599, Sec. 4 (SB 597, 1997-98 session). In force from 1999-01-01.

**P01** (a) Any advertisement, including any advertisement over the Internet, soliciting the purchase or lease of a product or service, or any combination thereof, that requires, as a condition of sale, the purchase or lease of a different product or service, or any combination thereof, shall conspicuously disclose in the advertisement the price of all those products or services.

**P02** This requirement shall not in any way affect the provisions of Sections 16726 and 16727, with respect to unlawful buying arrangements.

**P03** (b) Subdivision (a) does not apply to any of the following:

**P04** (1) Contractual plans or arrangements complying with this paragraph under which the seller periodically provides the consumer with a form or announcement card which the consumer may use to instruct the seller not to ship the offered merchandise.

**P05** Any instructions not to ship merchandise included on the form or card shall be printed in type as large as all other instructions and terms stated on the form or card.

**P06** The form or card shall specify a date by which it shall be mailed by the consumer (the “mailing date”) or received by the seller (the “return date”) to prevent shipment of the offered merchandise.

**P07** The seller shall mail the form or card either at least 25 days prior to the return date or at least 20 days prior to the mailing date, or provide a mailing date of at least 10 days after receipt by the consumer, except that
whichever system the seller chooses for mailing the form or card, shall be calculated to afford the consumer at least 10 days in which to mail his or her form or card.

**P08** The form or card shall be preaddressed to the seller so that it may serve as a postal reply card or, alternatively, the form or card shall be accompanied by a return envelope addressed to seller.

**P09** Upon the membership contract or application form or on the same page and immediately adjacent to the contract or form, and in clear and conspicuous language, there shall be disclosed the material terms of the plan or arrangement including all of the following:

**P10** (A) That aspect of the plan under which the subscriber shall notify the seller, in the manner provided for by the seller, if the seller does not wish to purchase or receive the selection.

**P11** (B) Any obligation assumed by the subscriber to purchase a minimum quantity of
merchandise.

**P12** (C) The right of a contract-complete subscriber to cancel his or her membership at any time.

**P13** (D) Whether billing charges will include an amount for postage and handling.

**P14** (2) Other contractual plans or arrangements not covered under subdivision (a), such as continuity plans, subscription arrangements, standing order arrangements, supplements, and series arrangements under which the seller periodically ships merchandise to a consumer who has consented in advance to receive that merchandise on a periodic basis.

**P15** (c) This section shall not apply to the publisher of any newspaper, periodical, or other publication, or any radio or television broadcaster, or the owner or operator of any cable, satellite, or other medium of communication who
broadcasts or publishes, including over the Internet, an advertisement or offer in good faith, without knowledge of its violation of subdivision (a).
-/

/-!
## Choices made where the text is open

- P07: I paired "25 days prior" with a return date and "20 days prior" with a mailing date, and allowed the "10 days after receipt" option only with a mailing date. The 10-day minimum for the consumer applies to all systems ("except that whichever system"). Is that the right reading?
- P14: "Other contractual plans ... not covered under subdivision (a)" is circular, since (a) is the rule being exempted from. I read all advance-consent periodic-shipment plans as exempt, as the header does. Is that right?
- P09-P13: the disclosure items (A)-(D) are all required for the negative-option exemption. "Contract-complete subscriber" in (C) is not defined here and is left to the header's yes/no field.
- P15: the media exemption is applied when the entity published in good faith without knowledge. Who proves lack of knowledge is not stated.
- Section is read as applying to the advertisement as a whole; header has no field for who the defendant is other than the media flag.
- Whether a seller using a mailing date may combine the 20-days-before test and the 10-days-after-receipt test, or must pick one system; only cases where both point the same way are included.
-/

/-!
## Points a checker marked as unclear or missing

- P14 says 'not covered under subdivision (a)', which probably means 'not covered under paragraph (1)'. The code exempts every advance-consent plan without conditions, which is a fair reading.
-/

namespace CaliforniaLaw.BPC.S17509

/-- Which kind of date the seller's form or card gives the consumer (P06). -/
inductive DateKind where
  /-- No date is specified on the form or card. -/
  | none
  /-- A mailing date: the date by which the consumer must mail the form. -/
  | mailingDate
  /-- A return date: the date by which the seller must receive the form. -/
  | returnDate
  deriving DecidableEq, Repr

/-- Facts about one advertisement (BPC 17509). -/
structure Case where
  /-- P01: the advertisement (including over the Internet) solicits the purchase or lease of a product or service. -/
  solicitsPurchaseOrLease : Bool := true
  /-- P01: the advertised offer requires, as a condition of sale, the purchase or lease of a different product or service. -/
  requiresTiedPurchase : Bool := false
  /-- P01: the advertisement conspicuously discloses the price of all the products or services involved. -/
  conspicuouslyDisclosesAllPrices : Bool := false
  /-- P04-P13: the offer is a plan under which the seller periodically sends a form or announcement card the consumer may use to instruct the seller not to ship the offered merchandise. -/
  isNegativeOptionPlan : Bool := false
  /-- P05: the no-ship instructions on the form or card are printed in type as large as all other instructions and terms on it. -/
  instructionsTypeAsLarge : Bool := false
  /-- P06: the kind of date the form or card specifies. -/
  dateKind : DateKind := DateKind.none
  /-- P07: days before the specified mailing date or return date on which the seller mails the form or card (the date itself minus the mailing day). -/
  daysMailedBeforeDate : Nat := 0
  /-- P07: if the seller instead gives a mailing date measured from receipt: days between the consumer's receipt of the form and the mailing date. Use 0 if the seller does not use this system. -/
  daysFromReceiptToMailingDate : Nat := 0
  /-- P07: the number of days the consumer actually has in which to mail his or her form or card under the seller's chosen system. -/
  consumerDaysToMail : Nat := 0
  /-- P08: the form or card is preaddressed to the seller as a postal reply card, or comes with a return envelope addressed to the seller. -/
  preaddressedOrReturnEnvelope : Bool := false
  /-- P09: the material terms are disclosed in clear and conspicuous language on the membership contract or application form, or on the same page immediately adjacent to it. -/
  termsDisclosedOnOrAdjacentToContract : Bool := false
  /-- P10: the disclosure covers how the subscriber must notify the seller if he or she does not wish to receive the selection. -/
  disclosesNoticeProcedure : Bool := false
  /-- P11: the disclosure covers any obligation to purchase a minimum quantity of merchandise (true also if there is no such obligation). -/
  disclosesMinimumPurchase : Bool := false
  /-- P12: the disclosure covers the right of a contract-complete subscriber to cancel membership at any time. -/
  disclosesCancellationRight : Bool := false
  /-- P13: the disclosure covers whether billing charges include an amount for postage and handling. -/
  disclosesPostageAndHandling : Bool := false
  /-- P14: the offer is another plan (continuity, subscription, standing order, supplement, series) under which the seller periodically ships merchandise to a consumer who consented in advance to receive it periodically. -/
  isAdvanceConsentPlan : Bool := false
  /-- P15: the defendant is the publisher of a newspaper, periodical or other publication, a radio or television broadcaster, or the owner or operator of a cable, satellite or other communication medium. -/
  isMediaPublisherOrBroadcaster : Bool := false
  /-- P15: that media entity published or broadcast the advertisement in good faith, without knowledge of its violation of subdivision (a). -/
  publishedInGoodFaithWithoutKnowledge : Bool := false
  deriving DecidableEq, Repr

/- P07: "The seller shall mail the form or card either at least 25 days prior to the return date or
   at least 20 days prior to the mailing date, or provide a mailing date of at least 10 days after
   receipt by the consumer, except that whichever system the seller chooses ... shall be calculated
   to afford the consumer at least 10 days in which to mail his or her form or card."
   Reading: 25 days pairs with a return date, 20 days with a mailing date, the third option needs a
   mailing date; the 10-day minimum applies to every system. Listed in questions. -/
def negOptionTimingOk (c : Case) : Bool :=
  ((c.dateKind == DateKind.returnDate && decide (c.daysMailedBeforeDate ≥ 25)) ||
   (c.dateKind == DateKind.mailingDate && decide (c.daysMailedBeforeDate ≥ 20)) ||
   (c.dateKind == DateKind.mailingDate && decide (c.daysFromReceiptToMailingDate ≥ 10))) &&
  decide (c.consumerDaysToMail ≥ 10)

/- P04-P13: "Contractual plans or arrangements complying with this paragraph": instructions in type
   as large as other terms (P05); a mailing or return date (P06); timing (P07); preaddressed card or
   envelope (P08); terms disclosed on or beside the contract including all of (A)-(D) (P09-P13). -/
def negOptionExempt (c : Case) : Bool :=
  c.isNegativeOptionPlan &&
  c.instructionsTypeAsLarge &&
  (c.dateKind != DateKind.none) &&
  negOptionTimingOk c &&
  c.preaddressedOrReturnEnvelope &&
  c.termsDisclosedOnOrAdjacentToContract &&
  c.disclosesNoticeProcedure &&
  c.disclosesMinimumPurchase &&
  c.disclosesCancellationRight &&
  c.disclosesPostageAndHandling

/- P15: "This section shall not apply to the publisher of any newspaper ... who broadcasts or
   publishes ... an advertisement or offer in good faith, without knowledge of its violation of
   subdivision (a)." -/
def mediaExempt (c : Case) : Bool :=
  c.isMediaPublisherOrBroadcaster && c.publishedInGoodFaithWithoutKnowledge

/-- True if the advertisement violates the price-disclosure requirement of subdivision (a) (P01): it is a tied-purchase solicitation without conspicuous disclosure of all prices, and neither the negative-option plan exemption (P03-P13), the advance-consent plan exemption (P14), nor the media good-faith exemption (P15) applies. Does NOT cover the unlawful buying arrangements of Sections 16726 and 16727 (P02) or any penalty. -/
/- P01: "Any advertisement ... soliciting the purchase or lease of a product or service ... that
   requires, as a condition of sale, the purchase or lease of a different product or service ...
   shall conspicuously disclose in the advertisement the price of all those products or services."
   P03: "Subdivision (a) does not apply to any of the following: (1) ... (2) Other contractual plans
   ... under which the seller periodically ships merchandise to a consumer who has consented in
   advance ..." -/
def violatesDisclosure (c : Case) : Bool :=
  c.solicitsPurchaseOrLease &&
  c.requiresTiedPurchase &&
  !c.conspicuouslyDisclosesAllPrices &&
  !negOptionExempt c &&
  !c.isAdvanceConsentPlan &&
  !mediaExempt c

/-- Helper test case: a fully compliant negative-option plan with a tied purchase. -/
def noOk : Case :=
  { requiresTiedPurchase := true, isNegativeOptionPlan := true, instructionsTypeAsLarge := true,
    dateKind := DateKind.returnDate, daysMailedBeforeDate := 25, consumerDaysToMail := 10,
    preaddressedOrReturnEnvelope := true, termsDisclosedOnOrAdjacentToContract := true,
    disclosesNoticeProcedure := true, disclosesMinimumPurchase := true,
    disclosesCancellationRight := true, disclosesPostageAndHandling := true }

#guard violatesDisclosure { requiresTiedPurchase := true }
#guard !violatesDisclosure { requiresTiedPurchase := true, conspicuouslyDisclosesAllPrices := true }
#guard !violatesDisclosure { }
#guard !violatesDisclosure { requiresTiedPurchase := true, solicitsPurchaseOrLease := false }
#guard !violatesDisclosure { requiresTiedPurchase := true, isMediaPublisherOrBroadcaster := true, publishedInGoodFaithWithoutKnowledge := true }
#guard violatesDisclosure { requiresTiedPurchase := true, isMediaPublisherOrBroadcaster := true }
#guard !violatesDisclosure { requiresTiedPurchase := true, isAdvanceConsentPlan := true }
#guard !violatesDisclosure noOk
#guard violatesDisclosure { noOk with daysMailedBeforeDate := 24 }
#guard violatesDisclosure { noOk with consumerDaysToMail := 9 }
#guard !violatesDisclosure { noOk with dateKind := DateKind.mailingDate, daysMailedBeforeDate := 20 }
#guard violatesDisclosure { noOk with dateKind := DateKind.mailingDate, daysMailedBeforeDate := 19 }
#guard !violatesDisclosure { noOk with dateKind := DateKind.mailingDate, daysMailedBeforeDate := 19, daysFromReceiptToMailingDate := 10 }
#guard violatesDisclosure { noOk with dateKind := DateKind.mailingDate, daysMailedBeforeDate := 19, daysFromReceiptToMailingDate := 9 }
#guard violatesDisclosure { noOk with disclosesPostageAndHandling := false }
#guard violatesDisclosure { noOk with dateKind := DateKind.none }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- tied purchase, no price disclosure (P01): must disclose price of all products
#guard (violatesDisclosure {requiresTiedPurchase := true} == true)

-- tied purchase, prices disclosed (P01): complies
#guard (violatesDisclosure {requiresTiedPurchase := true, conspicuouslyDisclosesAllPrices := true} == false)

-- no tied purchase (P01): requirement only for tied offers
#guard (violatesDisclosure {requiresTiedPurchase := false} == false)

-- not a solicitation (P01): only ads soliciting purchase or lease
#guard (violatesDisclosure {solicitsPurchaseOrLease := false, requiresTiedPurchase := true} == false)

-- media in good faith (P15): media good-faith exemption
#guard (violatesDisclosure {requiresTiedPurchase := true, isMediaPublisherOrBroadcaster := true, publishedInGoodFaithWithoutKnowledge := true} == false)

-- media with knowledge (P15): exemption needs good faith without knowledge
#guard (violatesDisclosure {requiresTiedPurchase := true, isMediaPublisherOrBroadcaster := true, publishedInGoodFaithWithoutKnowledge := false} == true)

-- good faith but not media (P15): exemption only for publishers/broadcasters
#guard (violatesDisclosure {requiresTiedPurchase := true, publishedInGoodFaithWithoutKnowledge := true} == true)

-- advance consent plan (P14): (b)(2) exemption
#guard (violatesDisclosure {requiresTiedPurchase := true, isAdvanceConsentPlan := true} == false)

-- compliant negative option, return date 25 days (P04-P13): at least 25 days before return date, 10 days to mail
#guard (violatesDisclosure {requiresTiedPurchase := true, isNegativeOptionPlan := true, instructionsTypeAsLarge := true, dateKind := .returnDate, daysMailedBeforeDate := 25, consumerDaysToMail := 10, preaddressedOrReturnEnvelope := true, termsDisclosedOnOrAdjacentToContract := true, disclosesNoticeProcedure := true, disclosesMinimumPurchase := true, disclosesCancellationRight := true, disclosesPostageAndHandling := true} == false)

-- return date 24 days (P07): under 25 days before return date, plan not complying
#guard (violatesDisclosure {requiresTiedPurchase := true, isNegativeOptionPlan := true, instructionsTypeAsLarge := true, dateKind := .returnDate, daysMailedBeforeDate := 24, consumerDaysToMail := 10, preaddressedOrReturnEnvelope := true, termsDisclosedOnOrAdjacentToContract := true, disclosesNoticeProcedure := true, disclosesMinimumPurchase := true, disclosesCancellationRight := true, disclosesPostageAndHandling := true} == true)

-- mailing date 20 days (P07): at least 20 days before mailing date
#guard (violatesDisclosure {requiresTiedPurchase := true, isNegativeOptionPlan := true, instructionsTypeAsLarge := true, dateKind := .mailingDate, daysMailedBeforeDate := 20, consumerDaysToMail := 10, preaddressedOrReturnEnvelope := true, termsDisclosedOnOrAdjacentToContract := true, disclosesNoticeProcedure := true, disclosesMinimumPurchase := true, disclosesCancellationRight := true, disclosesPostageAndHandling := true} == false)

-- mailing date 19 days (P07): under 20 days and no receipt-based system
#guard (violatesDisclosure {requiresTiedPurchase := true, isNegativeOptionPlan := true, instructionsTypeAsLarge := true, dateKind := .mailingDate, daysMailedBeforeDate := 19, consumerDaysToMail := 10, preaddressedOrReturnEnvelope := true, termsDisclosedOnOrAdjacentToContract := true, disclosesNoticeProcedure := true, disclosesMinimumPurchase := true, disclosesCancellationRight := true, disclosesPostageAndHandling := true} == true)

-- mailing date 10 days after receipt (P07): mailing date at least 10 days after receipt
#guard (violatesDisclosure {requiresTiedPurchase := true, isNegativeOptionPlan := true, instructionsTypeAsLarge := true, dateKind := .mailingDate, daysMailedBeforeDate := 0, daysFromReceiptToMailingDate := 10, consumerDaysToMail := 10, preaddressedOrReturnEnvelope := true, termsDisclosedOnOrAdjacentToContract := true, disclosesNoticeProcedure := true, disclosesMinimumPurchase := true, disclosesCancellationRight := true, disclosesPostageAndHandling := true} == false)

-- mailing date 9 days after receipt (P07): under 10 days after receipt
#guard (violatesDisclosure {requiresTiedPurchase := true, isNegativeOptionPlan := true, instructionsTypeAsLarge := true, dateKind := .mailingDate, daysMailedBeforeDate := 0, daysFromReceiptToMailingDate := 9, consumerDaysToMail := 9, preaddressedOrReturnEnvelope := true, termsDisclosedOnOrAdjacentToContract := true, disclosesNoticeProcedure := true, disclosesMinimumPurchase := true, disclosesCancellationRight := true, disclosesPostageAndHandling := true} == true)

-- 25 days but consumer only 9 days (P07): any system must afford at least 10 days to mail
#guard (violatesDisclosure {requiresTiedPurchase := true, isNegativeOptionPlan := true, instructionsTypeAsLarge := true, dateKind := .returnDate, daysMailedBeforeDate := 25, consumerDaysToMail := 9, preaddressedOrReturnEnvelope := true, termsDisclosedOnOrAdjacentToContract := true, disclosesNoticeProcedure := true, disclosesMinimumPurchase := true, disclosesCancellationRight := true, disclosesPostageAndHandling := true} == true)

-- no date on card (P06): card must specify a mailing or return date
#guard (violatesDisclosure {requiresTiedPurchase := true, isNegativeOptionPlan := true, instructionsTypeAsLarge := true, dateKind := .none, daysMailedBeforeDate := 25, consumerDaysToMail := 10, preaddressedOrReturnEnvelope := true, termsDisclosedOnOrAdjacentToContract := true, disclosesNoticeProcedure := true, disclosesMinimumPurchase := true, disclosesCancellationRight := true, disclosesPostageAndHandling := true} == true)

-- not preaddressed (P08): card must be preaddressed or have return envelope
#guard (violatesDisclosure {requiresTiedPurchase := true, isNegativeOptionPlan := true, instructionsTypeAsLarge := true, dateKind := .returnDate, daysMailedBeforeDate := 25, consumerDaysToMail := 10, preaddressedOrReturnEnvelope := false, termsDisclosedOnOrAdjacentToContract := true, disclosesNoticeProcedure := true, disclosesMinimumPurchase := true, disclosesCancellationRight := true, disclosesPostageAndHandling := true} == true)

-- instructions small type (P05): no-ship instructions must be in type as large
#guard (violatesDisclosure {requiresTiedPurchase := true, isNegativeOptionPlan := true, instructionsTypeAsLarge := false, dateKind := .returnDate, daysMailedBeforeDate := 25, consumerDaysToMail := 10, preaddressedOrReturnEnvelope := true, termsDisclosedOnOrAdjacentToContract := true, disclosesNoticeProcedure := true, disclosesMinimumPurchase := true, disclosesCancellationRight := true, disclosesPostageAndHandling := true} == true)

-- postage not disclosed (P13): material term (D) missing
#guard (violatesDisclosure {requiresTiedPurchase := true, isNegativeOptionPlan := true, instructionsTypeAsLarge := true, dateKind := .returnDate, daysMailedBeforeDate := 25, consumerDaysToMail := 10, preaddressedOrReturnEnvelope := true, termsDisclosedOnOrAdjacentToContract := true, disclosesNoticeProcedure := true, disclosesMinimumPurchase := true, disclosesCancellationRight := true, disclosesPostageAndHandling := false} == true)

-- terms not on or adjacent to contract (P09): disclosure must be on or adjacent to contract
#guard (violatesDisclosure {requiresTiedPurchase := true, isNegativeOptionPlan := true, instructionsTypeAsLarge := true, dateKind := .returnDate, daysMailedBeforeDate := 25, consumerDaysToMail := 10, preaddressedOrReturnEnvelope := true, termsDisclosedOnOrAdjacentToContract := false, disclosesNoticeProcedure := true, disclosesMinimumPurchase := true, disclosesCancellationRight := true, disclosesPostageAndHandling := true} == true)

end CaliforniaLaw.BPC.S17509
