/-!
# Business and Professions Code § 17550.27

Status: **passed**

## The law

Stats. 2006, Ch. 628, Sec. 8 (SB 263, 2005-06 session). In force from 2007-01-01.

**P01** (a) For the purposes of this section, the following terms shall have the following meanings:

**P02** (1) “Seller of travel discount program” means a membership, benefit program, or other arrangement that purports to entitle the purchaser of the seller of travel discount program to future transportation or any travel services at a discount or reduced price or preferential treatment not made generally available to the public.

**P03** Seller of travel discount program does not include a “travel
business discount program” as defined in Section 17550.26.

**P04** (2) “Seller” means any person who sells or offers for sale a seller of travel discount program but does not include any of the following:

**P05** (A) Any person excluded from the definition of “seller of travel” under subdivision (b) of Section 17550.1.

**P06** (B) An owner, developer, or operator of a time-share interest or time-share plan as described in subdivisions (x) and (z) of Section 11212 in connection with an offer as described in subdivision (o) of Section 11212 that complies with the Vacation Ownership and Time-Share Act of 2004 providing lodging at a time-share unit, including arranging transportation to the time-share unit.

**P07** (C) An exchange company as described in subdivision (k) of Section 11212
in connection with arranging lodging at a time-share unit, including arranging transportation to the time-share unit.

**P08** (D) A motor club subject to Part 5 (commencing with Section 12140) of Division 2 of the Insurance Code.

**P09** (E) A nonprofit organization described in Section 501(c)(3) of the Internal Revenue Code that, according to a final ruling or determination by the Internal Revenue Service, is both exempt from taxation under Section 501(a) of the Internal Revenue Code and not a private foundation as defined in Section 509 of the Internal Revenue Code.

**P10** An advance ruling or determination of tax-exempt or foundation status by the Internal Revenue Service does not meet the requirements of this paragraph.

**P11** (F) An entity or a wholly owned subsidiary of an entity that maintains a tangible net equity exceeding five million
dollars ($5,000,000) as reflected in an audited financial statement, prepared in accordance with generally accepted accounting principles, for the entity’s most recent fiscal year.

**P12** (b) A seller may sell a seller of travel discount program if the following conditions are satisfied:

**P13** (1) The seller is a duly registered seller of travel.

**P14** (2) The annual charge for the seller of travel discount program does not exceed one hundred fifty dollars ($150).

**P15** (3) The term of the seller of travel discount program does not exceed one year.

**P16** The purchaser may renew participation in the program at the end of each term for a period not to exceed one year by affirmatively providing the seller with a written express request to renew.

**P17** The seller may not seek or accept the
purchaser’s authorization for an automatic renewal or the purchaser’s renewal request more than 60 days before the expiration of an annual term or more than 15 days before the expiration of a shorter term program.

**P18** (4) The represented discounts or reduced prices offered under the seller of travel discount program are not made generally available to the public.

**P19** (5) The purchaser has the right to cancel the purchaser’s participation in the seller of travel discount program and receive a full refund of all consideration paid for the pending term of the program at either of the following times:

**P20** (A) Within five business days of purchasing or renewing the seller of travel discount program or receiving the disclosure required by paragraph (6), whichever is later.

**P21** (B) At any time based on the seller’s misrepresentation or violation of this article.

**P22** (6) The benefits and limitations of the seller of travel discount program and the purchaser’s cancellation rights described in paragraph (5) are clearly and conspicuously disclosed, in writing, before any consideration is paid by the purchaser.

**P23** (7) The discounted or reduced price for any tour package, including transportation or any travel services, offered under the seller of travel discount program shall be at least 5 percent below the price that would have been paid by a purchaser without participation in the seller of travel discount program.

**P24** (8) The seller may not offer to arrange transportation or any travel services for a specified price, time, or location unless the seller has written evidence of the commitment
of the provider of transportation, lodging, or any travel services to provide those services at the price, time, and location specified.

**P25** (9) The seller shall maintain a surety bond of one hundred thousand dollars ($100,000) issued by a surety company admitted to do business in this state.

**P26** A copy of the bond shall be filed with the Secretary of State, with a copy provided to the Attorney General.

**P27** The bond shall be in favor of the State of California for the benefit of purchasers of the seller of travel discount program harmed by a violation of this section, the seller’s misrepresentation or misapplication of funds, or the failure of the seller to comply with the terms of the seller of travel discount program.

**P28** (10) The seller shall comply with the requirements for discount buying services pursuant to Title 2.6 (commencing with Section 1812.100) of Part 4 of Division 3 of the Civil
Code.
-/

/-!
## Choices made where the text is open

- Is a bond of "$100,000" met by a larger bond? I read it as at least $100,000 (header agrees).
- Renewal timing: I read "annual term" as 12 months (60-day limit) and any shorter term as 15 days. A term over 12 months already fails (b)(3).
- Is the 60/15-day limit also a condition for selling, or only a ban on the seller's act? I treat a breach as failing maySellProgram.
- "Clearly and conspicuously" disclosure is left to a court; I use the header's yes/no.
- (b)(5)(A) "whichever is later" is not modelled; the header gives one yes/no for the cancellation right.
- Is the (a)(2)(E) nonprofit exclusion lost if both a final ruling and an advance ruling flag are set? I treat the advance-only flag as defeating the exclusion.
- The (b)(10) discount buying service duty, the (b)(1) "duly registered" test, and "generally available to the public" are taken as given yes/no facts.
- Header gap: no field for whether a 5 percent comparison price is known, nor for whether the (a)(2)(F) subsidiary is wholly owned; I assume the equity field already reflects that.
- Whether a bond larger than $100,000 satisfies (b)(9), which says "a surety bond of one hundred thousand dollars".
- Whether a program whose term is 12 months but not described as "annual" uses the 60-day window, and how a term of 0 months is treated.
- Whether the 60-day / 15-day renewal timing limits apply to a renewal request that the purchaser initiates rather than one the seller seeks.
-/

/-!
## Points a checker marked as unclear or missing

- P25 'a surety bond of one hundred thousand dollars' is read as at least $100,000. That is a fair reading.
- maySellProgram is false for persons excluded from 'seller' (P04-P11) and for arrangements that are not seller of travel discount programs. The section does not regulate them at all, so 'false' should mean 'not authorized by this section', not 'prohibited'. The docstring scopes the function to covered sellers.
- P16 limits each renewal period to one year, and P20 compares two dates ('whichever is later'). Both are folded into Bool fields, so their limits cannot be tested.
- nonprofitWithFinalRuling and nonprofitOnlyAdvanceRuling can both be true, which is an inconsistent input. The code then treats the nonprofit as not excluded.
-/

namespace CaliforniaLaw.BPC.S17550_27

/-- Facts about one seller offering a seller of travel discount program. -/
structure Case where
  /-- P02: the arrangement purports to entitle purchasers to future travel at a discount, reduced price or preferential treatment not generally available to the public. -/
  isDiscountProgram : Bool := true
  /-- P03: the arrangement is a "travel business discount program" under Section 17550.26 (then it is not covered here). -/
  isTravelBusinessProgram : Bool := false
  /-- P05 (a)(2)(A): the seller is excluded from the "seller of travel" definition by 17550.1(b). -/
  excludedUnder17550_1b : Bool := false
  /-- P06 (a)(2)(B): a time-share owner/developer/operator offering compliant lodging at a time-share unit (including transportation to it). -/
  timeshareOperatorExcluded : Bool := false
  /-- P07 (a)(2)(C): an exchange company arranging time-share lodging (including transportation). -/
  exchangeCompanyExcluded : Bool := false
  /-- P08 (a)(2)(D): a motor club subject to Insurance Code Part 5 of Division 2. -/
  motorClubExcluded : Bool := false
  /-- P09 (a)(2)(E): a 501(c)(3) nonprofit with a FINAL IRS ruling that it is exempt and not a private foundation. -/
  nonprofitWithFinalRuling : Bool := false
  /-- P10 (a)(2)(E): the nonprofit has only an advance ruling (this does not qualify). -/
  nonprofitOnlyAdvanceRuling : Bool := false
  /-- P11 (a)(2)(F): tangible net equity, in cents, in the audited GAAP statement for the most recent fiscal year, of the seller or the entity that wholly owns it. -/
  tangibleNetEquityCents : Nat := 0
  /-- P11 (a)(2)(F): the equity figure is reflected in such an audited financial statement. -/
  equityAudited : Bool := false
  /-- P13 (b)(1): the seller is a duly registered seller of travel. -/
  registeredSellerOfTravel : Bool := false
  /-- P14 (b)(2): annual charge, in cents. -/
  annualChargeCents : Nat := 0
  /-- P15 (b)(3): term of the program, in months. -/
  termMonths : Nat := 12
  /-- P16 (b)(3): renewal is only by the purchaser's affirmative written express request. -/
  renewalOnlyByWrittenRequest : Bool := true
  /-- P17 (b)(3): days before expiry of the term when the seller sought or accepted an automatic renewal authorization or renewal request; none if never done. -/
  renewalSoughtDaysBeforeExpiry : Option Nat := none
  /-- P18 (b)(4): the represented discounts are not generally available to the public. -/
  discountsNotGenerallyAvailable : Bool := true
  /-- P19-P20 (b)(5)(A): purchaser may cancel for a full refund of the pending term within five business days of purchase or renewal or of receiving the (b)(6) disclosure, whichever is later. -/
  cancelWithinFiveBusinessDays : Bool := true
  /-- P21 (b)(5)(B): purchaser may cancel with full refund at any time for the seller's misrepresentation or violation of the article. -/
  cancelForMisrepresentation : Bool := true
  /-- P22 (b)(6): benefits, limitations and cancellation rights were clearly and conspicuously disclosed in writing before any payment. -/
  disclosedInWritingBeforePayment : Bool := true
  /-- P23 (b)(7): the program offers a discounted price for a tour package or travel services. -/
  offersTourPackageDiscount : Bool := false
  /-- P23 (b)(7): the discount below the price without the program, in hundredths of a percent (500 = 5 percent). -/
  discountBasisPoints : Nat := 0
  /-- P24 (b)(8): the seller offered to arrange travel for a specified price, time or location. -/
  offeredSpecifiedArrangement : Bool := false
  /-- P24 (b)(8): the seller has written evidence of the provider's commitment at that price, time and location. -/
  hasWrittenProviderCommitment : Bool := false
  /-- P25 (b)(9): amount of the surety bond maintained, in cents. -/
  bondAmountCents : Nat := 0
  /-- P25 (b)(9): the surety company is admitted to do business in this state. -/
  suretyAdmitted : Bool := true
  /-- P26 (b)(9): a copy of the bond was filed with the Secretary of State and a copy given to the Attorney General. -/
  bondCopiesFiled : Bool := true
  /-- P27 (b)(9): the bond runs in favor of the State of California for benefit of harmed purchasers. -/
  bondInFavorOfState : Bool := true
  /-- P28 (b)(10): the seller complies with the discount buying service requirements of Civil Code Title 2.6. -/
  complies1812_100 : Bool := true
  deriving DecidableEq, Repr

/-- True when the seller is a "seller" of a "seller of travel discount program" as defined in (a): a discount program that is not a travel business program, and the seller is not within any exclusion (P02-P11). -/
-- "'Seller' means any person who sells or offers for sale a seller of travel discount program but
-- does not include any of the following: (A)...(F)". Seller of travel discount program "does not
-- include a 'travel business discount program'".
-- (E) needs a FINAL ruling; "An advance ruling ... does not meet the requirements".
-- (F) "tangible net equity exceeding five million dollars ($5,000,000) as reflected in an audited
-- financial statement" -- strictly more than 500000000 cents, and audited.
def isCoveredSeller (c : Case) : Bool :=
  c.isDiscountProgram && !c.isTravelBusinessProgram &&
  !c.excludedUnder17550_1b && !c.timeshareOperatorExcluded &&
  !c.exchangeCompanyExcluded && !c.motorClubExcluded &&
  !(c.nonprofitWithFinalRuling && !c.nonprofitOnlyAdvanceRuling) &&
  !(c.equityAudited && decide (c.tangibleNetEquityCents > 500000000))

/-- Helper: renewal solicitation timing (P17). Annual term (12 months): not more than 60 days before expiry; shorter term: not more than 15 days. -/
def renewalTimingOk (c : Case) : Bool :=
  match c.renewalSoughtDaysBeforeExpiry with
  | none => true
  | some d => if c.termMonths < 12 then decide (d ≤ 15) else decide (d ≤ 60)

/-- True when a covered seller satisfies every condition (b)(1) through (b)(10) (P12-P28): annual charge at most 15000 cents, term at most 12 months, renewal rules, 5 percent discount if a tour package, bond at least 10000000 cents. Does NOT cover the status of exclusions (see isCoveredSeller) or remedies. -/
-- "A seller may sell ... if the following conditions are satisfied": all of (1)-(10).
-- (2) "does not exceed $150"; (3) "term does not exceed one year"; (7) "at least 5 percent below";
-- (8) specified offer needs written commitment; (9) "surety bond of $100,000" read as at least.
def maySellProgram (c : Case) : Bool :=
  isCoveredSeller c &&
  c.registeredSellerOfTravel &&
  decide (c.annualChargeCents ≤ 15000) &&
  decide (c.termMonths ≤ 12) &&
  c.renewalOnlyByWrittenRequest &&
  renewalTimingOk c &&
  c.discountsNotGenerallyAvailable &&
  c.cancelWithinFiveBusinessDays &&
  c.cancelForMisrepresentation &&
  c.disclosedInWritingBeforePayment &&
  (!c.offersTourPackageDiscount || decide (c.discountBasisPoints ≥ 500)) &&
  (!c.offeredSpecifiedArrangement || c.hasWrittenProviderCommitment) &&
  decide (c.bondAmountCents ≥ 10000000) &&
  c.suretyAdmitted && c.bondCopiesFiled && c.bondInFavorOfState &&
  c.complies1812_100

-- A seller that satisfies everything.
def goodCase : Case := { registeredSellerOfTravel := true, bondAmountCents := 10000000 }

#guard maySellProgram goodCase = true
#guard maySellProgram { goodCase with annualChargeCents := 15000 } = true
#guard maySellProgram { goodCase with annualChargeCents := 15001 } = false
#guard maySellProgram { goodCase with termMonths := 13 } = false
#guard maySellProgram { goodCase with bondAmountCents := 9999999 } = false
#guard maySellProgram { goodCase with offersTourPackageDiscount := true, discountBasisPoints := 500 } = true
#guard maySellProgram { goodCase with offersTourPackageDiscount := true, discountBasisPoints := 499 } = false
#guard maySellProgram { goodCase with renewalSoughtDaysBeforeExpiry := some 60 } = true
#guard maySellProgram { goodCase with renewalSoughtDaysBeforeExpiry := some 61 } = false
#guard maySellProgram { goodCase with termMonths := 6, renewalSoughtDaysBeforeExpiry := some 15 } = true
#guard maySellProgram { goodCase with termMonths := 6, renewalSoughtDaysBeforeExpiry := some 16 } = false
#guard maySellProgram { goodCase with offeredSpecifiedArrangement := true } = false
#guard isCoveredSeller { equityAudited := true, tangibleNetEquityCents := 500000000 } = true
#guard isCoveredSeller { equityAudited := true, tangibleNetEquityCents := 500000001 } = false
#guard isCoveredSeller { equityAudited := false, tangibleNetEquityCents := 900000000 } = true
#guard isCoveredSeller { nonprofitWithFinalRuling := true } = false
#guard isCoveredSeller { nonprofitWithFinalRuling := true, nonprofitOnlyAdvanceRuling := true } = true
#guard isCoveredSeller { isTravelBusinessProgram := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- Plain discount program seller (P02 P04): discount program, no exclusion
#guard (isCoveredSeller {} == true)

-- Not a discount program (P02): not a seller of travel discount program
#guard (isCoveredSeller {isDiscountProgram := false} == false)

-- Travel business discount program (P03): excluded from definition
#guard (isCoveredSeller {isTravelBusinessProgram := true} == false)

-- Excluded under 17550.1(b) (P05): (a)(2)(A)
#guard (isCoveredSeller {excludedUnder17550_1b := true} == false)

-- Time-share operator (P06): (a)(2)(B)
#guard (isCoveredSeller {timeshareOperatorExcluded := true} == false)

-- Exchange company (P07): (a)(2)(C)
#guard (isCoveredSeller {exchangeCompanyExcluded := true} == false)

-- Motor club (P08): (a)(2)(D)
#guard (isCoveredSeller {motorClubExcluded := true} == false)

-- Nonprofit with final ruling (P09): (a)(2)(E)
#guard (isCoveredSeller {nonprofitWithFinalRuling := true} == false)

-- Nonprofit with only advance ruling (P10): advance ruling does not qualify
#guard (isCoveredSeller {nonprofitOnlyAdvanceRuling := true} == true)

-- Equity exactly $5,000,000 audited (P11): must exceed $5,000,000
#guard (isCoveredSeller {tangibleNetEquityCents := 500000000, equityAudited := true} == true)

-- Equity $5,000,000.01 audited (P11): exceeds $5,000,000 in audited statement
#guard (isCoveredSeller {tangibleNetEquityCents := 500000001, equityAudited := true} == false)

-- Equity over, not audited (P11): must be reflected in audited statement
#guard (isCoveredSeller {tangibleNetEquityCents := 900000000, equityAudited := false} == true)

-- All conditions met at limits (P12 P13 P14 P15 P25): $150 charge, one year, $100,000 bond
#guard (maySellProgram {registeredSellerOfTravel := true, annualChargeCents := 15000, termMonths := 12, bondAmountCents := 10000000} == true)

-- Charge $150.01 (P14): exceeds $150
#guard (maySellProgram {registeredSellerOfTravel := true, annualChargeCents := 15001, bondAmountCents := 10000000} == false)

-- Term 13 months (P15): exceeds one year
#guard (maySellProgram {registeredSellerOfTravel := true, termMonths := 13, bondAmountCents := 10000000} == false)

-- Not registered (P13): must be registered seller of travel
#guard (maySellProgram {registeredSellerOfTravel := false, bondAmountCents := 10000000} == false)

-- Bond one cent short (P25): bond must be $100,000
#guard (maySellProgram {registeredSellerOfTravel := true, bondAmountCents := 9999999} == false)

-- Annual term, renewal sought 60 days before (P17): not more than 60 days
#guard (maySellProgram {registeredSellerOfTravel := true, bondAmountCents := 10000000, termMonths := 12, renewalSoughtDaysBeforeExpiry := some 60} == true)

-- Annual term, renewal sought 61 days before (P17): more than 60 days before annual term ends
#guard (maySellProgram {registeredSellerOfTravel := true, bondAmountCents := 10000000, termMonths := 12, renewalSoughtDaysBeforeExpiry := some 61} == false)

-- 6-month term, renewal sought 15 days before (P17): not more than 15 days for shorter term
#guard (maySellProgram {registeredSellerOfTravel := true, bondAmountCents := 10000000, termMonths := 6, renewalSoughtDaysBeforeExpiry := some 15} == true)

-- 6-month term, renewal sought 16 days before (P17): more than 15 days before shorter term ends
#guard (maySellProgram {registeredSellerOfTravel := true, bondAmountCents := 10000000, termMonths := 6, renewalSoughtDaysBeforeExpiry := some 16} == false)

-- Tour discount 4.99 percent (P23): must be at least 5 percent below
#guard (maySellProgram {registeredSellerOfTravel := true, bondAmountCents := 10000000, offersTourPackageDiscount := true, discountBasisPoints := 499} == false)

-- Tour discount exactly 5 percent (P23): at least 5 percent
#guard (maySellProgram {registeredSellerOfTravel := true, bondAmountCents := 10000000, offersTourPackageDiscount := true, discountBasisPoints := 500} == true)

-- Specified arrangement without provider commitment (P24): needs written evidence of provider commitment
#guard (maySellProgram {registeredSellerOfTravel := true, bondAmountCents := 10000000, offeredSpecifiedArrangement := true, hasWrittenProviderCommitment := false} == false)

end CaliforniaLaw.BPC.S17550_27
