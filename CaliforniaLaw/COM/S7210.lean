/-!
# Commercial Code § 7210

Status: **passed**

## The law

Stats. 2006, Ch. 254, Sec. 49 (SB 1481, 2005-06 session). In force from 2007-01-01.

**P01** (a) Except as otherwise provided in subdivision (b), a warehouse’s lien may be enforced by public or private sale of the goods, in bulk or in packages, at any time or place and on any terms that are commercially reasonable, after notifying all persons known to claim an interest in the goods.

**P02** Notification may be made by mail, personal service, or verifiable electronic mail.

**P03** The notification must include a statement of the amount due, the nature of the proposed sale, and the time and place of any public sale.

**P04** The fact that a better price could have been obtained by a sale at a different time or in a method different from that selected by the warehouse is not of itself sufficient to establish that the sale was not made in a commercially reasonable manner.

**P05** The warehouse sells in a commercially reasonable manner if the warehouse
sells the goods in the usual manner in any recognized market therefor, sells at the price current in that market at the time of the sale, or otherwise sells in conformity with commercially reasonable practices among dealers in the type of goods sold.

**P06** A sale of more goods than apparently necessary to be offered to ensure satisfaction of the obligation is not commercially reasonable, except in cases covered by the preceding sentence.

**P07** (b) A warehouse may enforce its lien on goods, other than goods stored by a merchant in the course of its business, only if the following requirements are satisfied:

**P08** (1) All persons known to claim an interest in the goods must be notified.

**P09** (2) The notification must include an itemized statement of the claim, a description of the goods subject to the lien, a demand for payment within a specified time not less than 10 days after receipt of the notification, and a conspicuous statement that unless the
claim is paid within that time the goods will be advertised for sale and sold by auction at a specified time and place.

**P10** (3) The sale must conform to the terms of the notification.

**P11** (4) The sale must be held at the nearest suitable place to where the goods are held or stored.

**P12** (5) After the expiration of the time given in the notification, an advertisement of the sale must be published once a week for two weeks consecutively in a newspaper of general circulation where the sale is to be held.

**P13** The advertisement must include a description of the goods, the name of the person on whose account the goods are being held, and the time and place of the sale.

**P14** The sale must take place at least 15 days after the first publication.

**P15** If there is no newspaper of general circulation where the sale is to be held, the advertisement must be posted at least 10 days before the sale in not fewer than six conspicuous places in the neighborhood of the
proposed sale.

**P16** (c) Before any sale pursuant to this section, any person claiming a right in the goods may pay the amount necessary to satisfy the lien and the reasonable expenses incurred in complying with this section.

**P17** In that event, the goods may not be sold but must be retained by the warehouse subject to the terms of the receipt and this division.

**P18** (d) A warehouse may buy at any public sale held pursuant to this section.

**P19** (e) A purchaser in good faith of goods sold to enforce a warehouse’s lien takes the goods free of any rights of persons against which the lien was valid, despite the warehouse’s noncompliance with this section.

**P20** (f) A warehouse may satisfy its lien from the proceeds of any sale pursuant to this section but shall hold the balance, if any, for delivery on demand to any person to which the warehouse would have been bound to deliver the goods.

**P21** (g) The
rights provided by this section are in addition to all other rights allowed by law to a creditor against a debtor.

**P22** (h) If a lien is on goods stored by a merchant in the course of its business, the lien may be enforced in accordance with subdivision (a) or (b).

**P23** (i) A warehouse is liable for damages caused by failure to comply with the requirements for sale under this section and, in case of willful violation, is liable for conversion.
-/

/-!
## Choices made where the text is open

- P02 allows notice "by mail, personal service, or verifiable electronic mail". I treat any other method as invalid notice, and apply that to both (a) and (b), though P02 sits in (a). Is that right?
- Does the P03 content list (amount due, nature of sale, time and place of public sale) also apply under (b)? I applied it only to (a); (b) has its own list in P09.
- "Published once a week for two weeks consecutively": I accept two or more weeks. Should it be exactly two?
- P13's required advertisement content: I apply it to the posted advertisement under P15 as well as to the newspaper advertisement.
- The (b) "after the expiration of the time given in the notification" timing and the 15 days from first publication: the header has no field for when publication began relative to the notice period, so I did not check it.
- The header has no field for whether the person's claim was one "against which the lien was valid" (P19). I only test good faith.
- Whether a sale was commercially reasonable when no P05 ground applies is left to a court. I use the `otherwiseCommerciallyReasonable` fact and treat selling too many goods as unreasonable.
- The header has no field for whether notice was received, only the days allowed in the demand (P09). I used `demandDays` of 10 or more.
- A payment before the sale (P16) is assumed to bar any sale from complying, in every case.
- Notice under (a) given by a method other than mail, personal service, or verifiable e-mail: P02 says notification "may be made" by those methods, which may or may not exclude other methods.
- Non-merchant goods where (b) is met but the (a) notice contents or commercial reasonableness are not: unclear whether (a) requirements also apply to (b) sales.
- Advertisement published more than two consecutive weeks, or posting (no newspaper) lacking the P13 contents: unclear whether these satisfy P12/P15.
- Whether P05's "sells in the usual manner in any recognized market" and "sells at the price current in that market" are separate grounds or must both be met.
-/

/-!
## Points a checker marked as unclear or missing

- P02 (notice methods) sits in subdivision (a); the code also requires a valid method under (b). That is a fair reading.
- In the no-newspaper path (P15), the code requires the posted advertisement to have the P13 content and drops the P14 15-day-after-publication rule. Both are reasonable readings.
- P12 requires the advertisement to be published 'after the expiration of the time given in the notification'. No fact captures that timing, so an early advertisement would still pass.
- P01's 'after notifying' (notice before the sale) is not modelled as a timing fact.
- P18 (warehouse may buy only at a public sale) and P23 (damages and conversion liability) are not modelled.
-/

namespace CaliforniaLaw.COM.S7210

/-- How notification was given (P02). -/
inductive NoticeMethod where
  /-- Mail. -/
  | mail
  /-- Personal service. -/
  | personalService
  /-- Verifiable electronic mail. -/
  | verifiableEmail
  /-- Any other method. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about a warehouse's sale to enforce its lien (COM 7210). -/
structure Case where
  /-- The goods were stored by a merchant in the course of its business (P07, P22). -/
  merchantGoods : Bool := false
  /-- All persons known to claim an interest in the goods were notified (P01, P08). -/
  allKnownClaimantsNotified : Bool := false
  /-- Method of notification (P02). -/
  noticeMethod : NoticeMethod := NoticeMethod.mail
  /-- The sale was a public sale (P03). -/
  publicSale : Bool := false
  /-- Notice stated the amount due (P03). -/
  noticeStatesAmountDue : Bool := false
  /-- Notice stated the nature of the proposed sale (P03). -/
  noticeStatesNatureOfSale : Bool := false
  /-- Notice stated the time and place of the public sale (needed only for a public sale) (P03). -/
  noticeStatesTimePlace : Bool := false
  /-- The warehouse sold in the usual manner in a recognized market for the goods (P05). -/
  soldUsualMannerInMarket : Bool := false
  /-- The warehouse sold at the price current in that market at the time of sale (P05). -/
  soldAtCurrentPrice : Bool := false
  /-- The sale otherwise conformed to commercially reasonable practices among dealers in the type of goods (P05). -/
  soldPerDealerPractice : Bool := false
  /-- More goods were sold than apparently necessary to satisfy the obligation (P06). -/
  soldMoreThanNecessary : Bool := false
  /-- Whether the sale was otherwise commercially reasonable (left to a court) when none of the P05 grounds applies. A better price elsewhere alone does not make it unreasonable (P04). -/
  otherwiseCommerciallyReasonable : Bool := false
  /-- Notice included an itemized statement of the claim (P09). -/
  noticeItemized : Bool := false
  /-- Notice included a description of the goods subject to the lien (P09). -/
  noticeDescribesGoods : Bool := false
  /-- Days from receipt of notice allowed in the demand for payment (P09). -/
  demandDays : Nat := 0
  /-- Notice conspicuously stated that unless paid in time the goods will be advertised and sold by auction at a specified time and place (P09). -/
  noticeConspicuousAuctionStatement : Bool := false
  /-- The sale conformed to the terms of the notification (P10). -/
  saleConformsToNotice : Bool := false
  /-- The sale was held at the nearest suitable place to where the goods are held or stored (P11). -/
  saleAtNearestSuitablePlace : Bool := false
  /-- A newspaper of general circulation exists where the sale is held (P12, P15). -/
  newspaperAvailable : Bool := false
  /-- Number of consecutive weeks the advertisement was published once a week, after the notice period expired (P12). -/
  adWeeksPublished : Nat := 0
  /-- Advertisement described the goods, named the person on whose account they are held, and gave time and place of sale (P13). -/
  adHasRequiredContent : Bool := false
  /-- Days from first publication to the sale (P14). -/
  daysFirstPublicationToSale : Nat := 0
  /-- If no newspaper: number of conspicuous places near the sale where the advertisement was posted (P15). -/
  postedPlaces : Nat := 0
  /-- If no newspaper: days before the sale the advertisement was posted (P15). -/
  postedDaysBeforeSale : Nat := 0
  /-- A person claiming a right in the goods paid the lien amount and reasonable expenses before the sale (P16). -/
  lienPaidBeforeSale : Bool := false
  /-- The purchaser bought in good faith (P19). -/
  purchaserGoodFaith : Bool := false
  /-- Gross sale proceeds, in cents (P20). -/
  saleProceedsCents : Nat := 0
  /-- Amount of the lien the warehouse may satisfy from proceeds, in cents (P20). -/
  lienAmountCents : Nat := 0
  deriving DecidableEq, Repr

-- Law (P02): "Notification may be made by mail, personal service, or verifiable electronic mail."
-- Plainest reading: any other method is not valid notification. Applied to both (a) and (b); see the open points above.
def validNoticeMethod (m : NoticeMethod) : Bool :=
  match m with
  | NoticeMethod.mail => true
  | NoticeMethod.personalService => true
  | NoticeMethod.verifiableEmail => true
  | NoticeMethod.other => false

-- Law (P04-P06): "The fact that a better price could have been obtained ... is not of itself sufficient to establish
-- that the sale was not made in a commercially reasonable manner." "The warehouse sells in a commercially reasonable
-- manner if the warehouse sells the goods in the usual manner in any recognized market therefor, sells at the price
-- current in that market at the time of the sale, or otherwise sells in conformity with commercially reasonable
-- practices among dealers in the type of goods sold." "A sale of more goods than apparently necessary ... is not
-- commercially reasonable, except in cases covered by the preceding sentence."
-- So a P05 ground makes the sale reasonable even if too many goods were sold; otherwise too many goods makes it
-- unreasonable; otherwise the court's finding decides. Price alone is never considered (P04).
def commerciallyReasonable (c : Case) : Bool :=
  (c.soldUsualMannerInMarket || c.soldAtCurrentPrice || c.soldPerDealerPractice) ||
    (!c.soldMoreThanNecessary && c.otherwiseCommerciallyReasonable)

-- Law (P01, P03): "a warehouse's lien may be enforced by public or private sale ... that are commercially reasonable,
-- after notifying all persons known to claim an interest in the goods." "The notification must include a statement of
-- the amount due, the nature of the proposed sale, and the time and place of any public sale."
def subdivisionA (c : Case) : Bool :=
  c.allKnownClaimantsNotified && validNoticeMethod c.noticeMethod &&
    c.noticeStatesAmountDue && c.noticeStatesNatureOfSale &&
    (!c.publicSale || c.noticeStatesTimePlace) &&
    commerciallyReasonable c

-- Law (P08-P15): the (b) requirements, all of which "must" be satisfied:
-- notice to all known claimants; itemized statement, description of goods, demand for payment within a time
-- "not less than 10 days after receipt", conspicuous statement; sale conforms to notice; nearest suitable place;
-- ad published once a week for two weeks in a newspaper, with required content, sale "at least 15 days after the
-- first publication"; if no newspaper, posted "at least 10 days before the sale in not fewer than six" places.
-- Reading: "two weeks consecutively" is met by two or more weeks.
def subdivisionB (c : Case) : Bool :=
  c.allKnownClaimantsNotified && validNoticeMethod c.noticeMethod &&
    c.noticeItemized && c.noticeDescribesGoods &&
    decide (c.demandDays ≥ 10) && c.noticeConspicuousAuctionStatement &&
    c.saleConformsToNotice && c.saleAtNearestSuitablePlace &&
    c.adHasRequiredContent &&
    (if c.newspaperAvailable then
       decide (c.adWeeksPublished ≥ 2) && decide (c.daysFirstPublicationToSale ≥ 15)
     else
       decide (c.postedPlaces ≥ 6) && decide (c.postedDaysBeforeSale ≥ 10))

/-- True if the sale satisfies this section's requirements for enforcing the lien: subdivision (a) (commercially reasonable sale after notice) or, if the goods are merchant goods, either (a) or (b), and otherwise (b) in full. False if the lien was paid before the sale (P16-P17).
Does NOT cover damages or conversion liability (P23) or the effect on the purchaser. -/
-- Law (P07, P22): "A warehouse may enforce its lien on goods, other than goods stored by a merchant in the course of
-- its business, only if the following requirements are satisfied" (b). "If a lien is on goods stored by a merchant
-- in the course of its business, the lien may be enforced in accordance with subdivision (a) or (b)."
-- Law (P16-P17): "the goods may not be sold but must be retained by the warehouse" once a claimant pays before the sale.
def saleComplies (c : Case) : Bool :=
  if c.lienPaidBeforeSale then false
  else if c.merchantGoods then subdivisionA c || subdivisionB c
  else subdivisionB c

/-- True if the purchaser takes the goods free of rights of persons against whom the lien was valid: a good-faith purchaser, even if the warehouse did not comply (P19). Does NOT cover other defenses. -/
-- Law (P19): "A purchaser in good faith of goods sold to enforce a warehouse's lien takes the goods free of any
-- rights of persons against which the lien was valid, despite the warehouse's noncompliance with this section."
def purchaserTakesFree (c : Case) : Bool :=
  c.purchaserGoodFaith

/-- Cents of sale proceeds the warehouse must hold for delivery on demand after satisfying its lien: proceeds minus the lien amount, not below zero (P20). Does NOT cover who is entitled to it. -/
-- Law (P20): "may satisfy its lien from the proceeds of any sale ... but shall hold the balance, if any".
def balanceHeldCents (c : Case) : Nat :=
  c.saleProceedsCents - c.lienAmountCents

def goodA : Case :=
  { allKnownClaimantsNotified := true, noticeStatesAmountDue := true,
    noticeStatesNatureOfSale := true, soldUsualMannerInMarket := true }

def goodB : Case :=
  { allKnownClaimantsNotified := true, noticeItemized := true, noticeDescribesGoods := true,
    demandDays := 10, noticeConspicuousAuctionStatement := true, saleConformsToNotice := true,
    saleAtNearestSuitablePlace := true, newspaperAvailable := true, adWeeksPublished := 2,
    adHasRequiredContent := true, daysFirstPublicationToSale := 15 }

#guard saleComplies goodA = false
#guard saleComplies { goodA with merchantGoods := true } = true
#guard saleComplies goodB = true
#guard saleComplies { goodB with demandDays := 9 } = false
#guard saleComplies { goodB with daysFirstPublicationToSale := 14 } = false
#guard saleComplies { goodB with newspaperAvailable := false, postedPlaces := 6, postedDaysBeforeSale := 10 } = true
#guard saleComplies { goodB with newspaperAvailable := false, postedPlaces := 5, postedDaysBeforeSale := 10 } = false
#guard saleComplies { goodB with newspaperAvailable := false, postedPlaces := 6, postedDaysBeforeSale := 9 } = false
#guard saleComplies { goodB with lienPaidBeforeSale := true } = false
#guard saleComplies { goodA with merchantGoods := true, soldUsualMannerInMarket := false, soldMoreThanNecessary := true, otherwiseCommerciallyReasonable := true } = false
#guard saleComplies { goodA with merchantGoods := true, noticeMethod := NoticeMethod.other } = false
#guard purchaserTakesFree { purchaserGoodFaith := true } = true
#guard balanceHeldCents { saleProceedsCents := 1000, lienAmountCents := 1500 } = 0
#guard balanceHeldCents { saleProceedsCents := 1500, lienAmountCents := 1000 } = 500

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- non-merchant, (b) fully met at limits (P07 P08 P09 P10 P11 P12 P13 P14): 10 days demand and 15 days after first publication meet 'not less than' and 'at least'
#guard (saleComplies {allKnownClaimantsNotified := true, publicSale := true, noticeStatesAmountDue := true, noticeStatesNatureOfSale := true, noticeStatesTimePlace := true, soldUsualMannerInMarket := true, soldAtCurrentPrice := true, noticeItemized := true, noticeDescribesGoods := true, demandDays := 10, noticeConspicuousAuctionStatement := true, saleConformsToNotice := true, saleAtNearestSuitablePlace := true, newspaperAvailable := true, adWeeksPublished := 2, adHasRequiredContent := true, daysFirstPublicationToSale := 15} == true)

-- demand 9 days (P09): demand period must be not less than 10 days
#guard (saleComplies {allKnownClaimantsNotified := true, publicSale := true, noticeStatesAmountDue := true, noticeStatesNatureOfSale := true, noticeStatesTimePlace := true, soldUsualMannerInMarket := true, soldAtCurrentPrice := true, noticeItemized := true, noticeDescribesGoods := true, demandDays := 9, noticeConspicuousAuctionStatement := true, saleConformsToNotice := true, saleAtNearestSuitablePlace := true, newspaperAvailable := true, adWeeksPublished := 2, adHasRequiredContent := true, daysFirstPublicationToSale := 15} == false)

-- demand 11 days (P09): more than 10 days is fine
#guard (saleComplies {allKnownClaimantsNotified := true, publicSale := true, noticeStatesAmountDue := true, noticeStatesNatureOfSale := true, noticeStatesTimePlace := true, soldUsualMannerInMarket := true, soldAtCurrentPrice := true, noticeItemized := true, noticeDescribesGoods := true, demandDays := 11, noticeConspicuousAuctionStatement := true, saleConformsToNotice := true, saleAtNearestSuitablePlace := true, newspaperAvailable := true, adWeeksPublished := 2, adHasRequiredContent := true, daysFirstPublicationToSale := 15} == true)

-- sale 14 days after first publication (P14): must be at least 15 days after first publication
#guard (saleComplies {allKnownClaimantsNotified := true, publicSale := true, noticeStatesAmountDue := true, noticeStatesNatureOfSale := true, noticeStatesTimePlace := true, soldUsualMannerInMarket := true, soldAtCurrentPrice := true, noticeItemized := true, noticeDescribesGoods := true, demandDays := 10, noticeConspicuousAuctionStatement := true, saleConformsToNotice := true, saleAtNearestSuitablePlace := true, newspaperAvailable := true, adWeeksPublished := 2, adHasRequiredContent := true, daysFirstPublicationToSale := 14} == false)

-- sale 16 days after first publication (P14): over 15 days
#guard (saleComplies {allKnownClaimantsNotified := true, publicSale := true, noticeStatesAmountDue := true, noticeStatesNatureOfSale := true, noticeStatesTimePlace := true, soldUsualMannerInMarket := true, soldAtCurrentPrice := true, noticeItemized := true, noticeDescribesGoods := true, demandDays := 10, noticeConspicuousAuctionStatement := true, saleConformsToNotice := true, saleAtNearestSuitablePlace := true, newspaperAvailable := true, adWeeksPublished := 2, adHasRequiredContent := true, daysFirstPublicationToSale := 16} == true)

-- advertised only one week (P12): once a week for two weeks consecutively
#guard (saleComplies {allKnownClaimantsNotified := true, publicSale := true, noticeStatesAmountDue := true, noticeStatesNatureOfSale := true, noticeStatesTimePlace := true, soldUsualMannerInMarket := true, soldAtCurrentPrice := true, noticeItemized := true, noticeDescribesGoods := true, demandDays := 10, noticeConspicuousAuctionStatement := true, saleConformsToNotice := true, saleAtNearestSuitablePlace := true, newspaperAvailable := true, adWeeksPublished := 1, adHasRequiredContent := true, daysFirstPublicationToSale := 15} == false)

-- no newspaper, posted 6 places 10 days before (P15): posting at least 10 days before in not fewer than six places replaces publication
#guard (saleComplies {allKnownClaimantsNotified := true, publicSale := true, noticeStatesAmountDue := true, noticeStatesNatureOfSale := true, noticeStatesTimePlace := true, soldUsualMannerInMarket := true, soldAtCurrentPrice := true, noticeItemized := true, noticeDescribesGoods := true, demandDays := 10, noticeConspicuousAuctionStatement := true, saleConformsToNotice := true, saleAtNearestSuitablePlace := true, newspaperAvailable := false, adWeeksPublished := 0, adHasRequiredContent := true, daysFirstPublicationToSale := 0, postedPlaces := 6, postedDaysBeforeSale := 10} == true)

-- no newspaper, posted 5 places (P15): not fewer than six places
#guard (saleComplies {allKnownClaimantsNotified := true, publicSale := true, noticeStatesAmountDue := true, noticeStatesNatureOfSale := true, noticeStatesTimePlace := true, soldUsualMannerInMarket := true, soldAtCurrentPrice := true, noticeItemized := true, noticeDescribesGoods := true, demandDays := 10, noticeConspicuousAuctionStatement := true, saleConformsToNotice := true, saleAtNearestSuitablePlace := true, newspaperAvailable := false, adWeeksPublished := 0, adHasRequiredContent := true, daysFirstPublicationToSale := 0, postedPlaces := 5, postedDaysBeforeSale := 10} == false)

-- no newspaper, posted 9 days before (P15): posting must be at least 10 days before the sale
#guard (saleComplies {allKnownClaimantsNotified := true, publicSale := true, noticeStatesAmountDue := true, noticeStatesNatureOfSale := true, noticeStatesTimePlace := true, soldUsualMannerInMarket := true, soldAtCurrentPrice := true, noticeItemized := true, noticeDescribesGoods := true, demandDays := 10, noticeConspicuousAuctionStatement := true, saleConformsToNotice := true, saleAtNearestSuitablePlace := true, newspaperAvailable := false, adWeeksPublished := 0, adHasRequiredContent := true, daysFirstPublicationToSale := 0, postedPlaces := 7, postedDaysBeforeSale := 9} == false)

-- not at nearest suitable place (P11): (b)(4) requirement unmet for non-merchant goods
#guard (saleComplies {allKnownClaimantsNotified := true, publicSale := true, noticeStatesAmountDue := true, noticeStatesNatureOfSale := true, noticeStatesTimePlace := true, soldUsualMannerInMarket := true, soldAtCurrentPrice := true, noticeItemized := true, noticeDescribesGoods := true, demandDays := 10, noticeConspicuousAuctionStatement := true, saleConformsToNotice := true, saleAtNearestSuitablePlace := false, newspaperAvailable := true, adWeeksPublished := 2, adHasRequiredContent := true, daysFirstPublicationToSale := 15} == false)

-- lien paid before sale (P16 P17): goods may not be sold once the lien is paid
#guard (saleComplies {allKnownClaimantsNotified := true, publicSale := true, noticeStatesAmountDue := true, noticeStatesNatureOfSale := true, noticeStatesTimePlace := true, soldUsualMannerInMarket := true, soldAtCurrentPrice := true, noticeItemized := true, noticeDescribesGoods := true, demandDays := 10, noticeConspicuousAuctionStatement := true, saleConformsToNotice := true, saleAtNearestSuitablePlace := true, newspaperAvailable := true, adWeeksPublished := 2, adHasRequiredContent := true, daysFirstPublicationToSale := 15, lienPaidBeforeSale := true} == false)

-- merchant goods, private sale under (a) (P01 P02 P03 P05 P22): notice by verifiable e-mail with amount and nature; time and place only needed for public sale; dealer practice is commercially reasonable
#guard (saleComplies {merchantGoods := true, allKnownClaimantsNotified := true, noticeMethod := NoticeMethod.verifiableEmail, publicSale := false, noticeStatesAmountDue := true, noticeStatesNatureOfSale := true, soldPerDealerPractice := true} == true)

-- merchant public sale missing time and place (P03 P22): notice must state time and place of a public sale; (b) not met either
#guard (saleComplies {merchantGoods := true, allKnownClaimantsNotified := true, noticeMethod := NoticeMethod.mail, publicSale := true, noticeStatesAmountDue := true, noticeStatesNatureOfSale := true, noticeStatesTimePlace := false, soldPerDealerPractice := true} == false)

-- merchant, sold too much, no P05 ground (P06 P22): selling more than necessary is not commercially reasonable outside P05 cases
#guard (saleComplies {merchantGoods := true, allKnownClaimantsNotified := true, noticeMethod := NoticeMethod.mail, noticeStatesAmountDue := true, noticeStatesNatureOfSale := true, otherwiseCommerciallyReasonable := true, soldMoreThanNecessary := true} == false)

-- merchant, sold too much but per dealer practice (P05 P06 P22): P06 excepts cases covered by P05
#guard (saleComplies {merchantGoods := true, allKnownClaimantsNotified := true, noticeMethod := NoticeMethod.mail, noticeStatesAmountDue := true, noticeStatesNatureOfSale := true, soldPerDealerPractice := true, soldMoreThanNecessary := true} == true)

-- merchant, otherwise commercially reasonable (P01 P04 P22): commercially reasonable sale after proper notice
#guard (saleComplies {merchantGoods := true, allKnownClaimantsNotified := true, noticeMethod := NoticeMethod.personalService, noticeStatesAmountDue := true, noticeStatesNatureOfSale := true, otherwiseCommerciallyReasonable := true} == true)

-- non-merchant with only (a) satisfied (P07): non-merchant goods only if (b) requirements met
#guard (saleComplies {merchantGoods := false, allKnownClaimantsNotified := true, noticeMethod := NoticeMethod.mail, noticeStatesAmountDue := true, noticeStatesNatureOfSale := true, soldPerDealerPractice := true} == false)

-- merchant meeting (b) only (P22 P07-P14): merchant may enforce under (a) or (b)
#guard (saleComplies {merchantGoods := true, allKnownClaimantsNotified := true, publicSale := true, noticeStatesAmountDue := true, noticeStatesNatureOfSale := true, noticeStatesTimePlace := true, soldUsualMannerInMarket := false, soldAtCurrentPrice := false, otherwiseCommerciallyReasonable := false, noticeItemized := true, noticeDescribesGoods := true, demandDays := 10, noticeConspicuousAuctionStatement := true, saleConformsToNotice := true, saleAtNearestSuitablePlace := true, newspaperAvailable := true, adWeeksPublished := 2, adHasRequiredContent := true, daysFirstPublicationToSale := 15} == true)

-- merchant, claimants not notified (P01 P08): both (a) and (b) require notifying all known claimants
#guard (saleComplies {merchantGoods := true, allKnownClaimantsNotified := false, noticeMethod := NoticeMethod.mail, noticeStatesAmountDue := true, noticeStatesNatureOfSale := true, soldPerDealerPractice := true} == false)

-- good-faith purchaser (P19): takes free despite noncompliance
#guard (purchaserTakesFree {purchaserGoodFaith := true} == true)

-- not good-faith purchaser (P19): protection only for good-faith purchasers
#guard (purchaserTakesFree {purchaserGoodFaith := false} == false)

-- surplus proceeds (P20): 100000 - 60000
#guard (balanceHeldCents {saleProceedsCents := 100000, lienAmountCents := 60000} == 40000)

-- proceeds equal lien (P20): no balance
#guard (balanceHeldCents {saleProceedsCents := 60000, lienAmountCents := 60000} == 0)

-- proceeds below lien (P20): balance 'if any', not below zero
#guard (balanceHeldCents {saleProceedsCents := 50000, lienAmountCents := 60000} == 0)

end CaliforniaLaw.COM.S7210
