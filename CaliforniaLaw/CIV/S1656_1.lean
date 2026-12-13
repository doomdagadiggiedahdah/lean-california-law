/-!
# Civil Code § 1656.1

Status: **passed**

## The law

Stats. 1990, Ch. 1528, Sec. 1 (SB 2196, 1989-90 session). In force from 1991-01-01.

**P01** (a) Whether a retailer may add sales tax reimbursement to the sales price of the tangible personal property sold at retail to a purchaser depends solely upon the terms of the agreement of sale.

**P02** It shall be presumed that the parties agreed to the addition of sales tax reimbursement to the sales price of tangible personal property sold at retail to a purchaser if:

**P03** (1) The agreement of sale expressly provides for such addition of sales tax reimbursement;

**P04** (2) Sales tax reimbursement is shown on the sales
check or other proof of sale; or

**P05** (3) The retailer posts in his or her premises in a location visible to purchasers, or includes on a price tag or in an advertisement or other printed material directed to purchasers, a notice to the effect that reimbursement for sales tax will be added to the sales price of all items or certain items, whichever is applicable.

**P06** (b) It shall be presumed that the property, the gross receipts from the sale of which is subject to the sales tax, is sold at a price which includes tax reimbursement if the retailer posts in his or her premises, or includes on a price tag or in an advertisement (whichever is applicable) one of the following notices:

**P07** (1) “All prices of taxable items include sales tax reimbursement computed to the nearest mill.”

**P08** (2) “The price of this item includes sales tax reimbursement computed to the nearest mill.”

**P09** (c) (1) The State Board of Equalization shall prepare and make available for inspection and duplication or reproduction a sales tax reimbursement schedule which shall be identical with the following tables up to the amounts specified therein:
4 3 4 percent
|
Price Tax
|
.01– .10 .00
|
.11– .31 .01
|
.32– .52 .02
|
.53– .73 .03
|
.74– .94 .04
|
.95–1.15 .05
|
5 percent
|
Price Tax
|
.01– .09 .00
|
.10– .29 .01
|
.30– .49 .02
|
.50– .69 .03
|
.70– .89 .04
|
.90–1.09 .05
|
5 1 4 percent
|
Price Tax
|
.01– .09 .00
|
.10– .28 .01
|
.29– .47 .02
|
.48– .66 .03
|
.67– .85 .04
|
.86–1.04 .05
|
5 1 2 percent
|
Price Tax
|
.01– .09 .00
|
.10– .27 .01
|
.28– .45 .02
|
.46– .63 .03
|
.64– .81 .04
|
.82– .99 .05
|
1.00–1.18 .06
|
5 3 4 percent
|
Price Tax
|
.01– .08 .00
|
.09– .26 .01
|
.27– .43 .02
|
.44– .60 .03
|
.61– .78 .04
|
.79– .95 .05
|
.96–1.13 .06
|
6 percent
|
Price Tax
|
.01– .08 .00
|
.09– .24 .01
|
.25– .41 .02
|
.42– .58 .03
|
.59– .74 .04
|
.75– .91 .05
|
.92–1.08 .06
|
6 1 4 percent
|
Price Tax
|
.01– .07 .00
|
.08– .23 .01
|
.24– .39 .02
|
.40– .55 .03
|
.56– .71 .04
|
.72– .87 .05
|
.88–1.03 .06
|
6 1 2 percent
|
Price Tax
|
.01– .07 .00
|
.08– .23 .01
|
.24– .38 .02
|
.39– .53 .03
|
.54– .69 .04
|
.70– .84 .05
|
.85– .99 .06
|
1.00–1.15 .07
|
6 3 4 percent
|
Price Tax
|
.01– .07 .00
|
.08– .22 .01
|
.23– .3 7 .02
|
.38– .5 1 .03
|
.52– .66 .04
|
.67– .81 .05
|
.82– .96 .06
|
.97–1.11 .07
|
7 percent
|
Price Tax
|
.01– .07 .00
|
.08– .21 .01
|
.22– .35 .02
|
.36– .49 .03
|
.50– .64 .04
|
.65– .78 .05
|
.79– .92 .06
|
.93–1.07 .07
|
7 1 4 percent
|
Price Tax
|
.01– .06 .00
|
.07– .20 .01
|
.21– .34 .02
|
.35– .48 .03
|
.49– .62 .04
|
.63– .75 .05
|
.76– .89 .06
|
.90–1.03 .07
|
7 1 2 percent
|
Price Tax
|
.01– .06 .00
|
.07– .19 .01
|
.20– .33 .02
|
.34– .46 .03
|
.47– .59 .04
|
.60– .73 .05
|
.74– .86 .06
|
.87– .99 .07
|
1.00–1.13 .08
|

**P10** (2) Reimbursement on sales prices in excess of those shown in the schedules may be computed by applying the applicable tax rate to the sales price, rounded off to the nearest cent by eliminating any fraction less than one-half cent and increasing any fraction of one-half cent or over to the next higher cent.

**P11** (3) If sales tax reimbursement is added to the sales price of tangible personal property sold at retail, the retailer shall use a schedule provided by the board, or a schedule approved by the board.

**P12** (d) The presumptions created by this section are rebuttable presumptions.
-/

/-!
## Choices made where the text is open

- P11 (retailer shall use a board schedule or approved schedule) is not modelled: the header has no fact for whether a schedule was used, and the consequence of not using one is not stated.
- P01 says whether tax may be added "depends solely upon the terms of the agreement"; I model only the presumptions (P02-P08), not a final answer on the agreement itself.
- The header has one `presumptionRebutted` flag for both presumptions; I apply it to both. If they can be rebutted separately, a second flag is needed.
- The P09 schedules are not coded as tables; I rely on the header's statement that they agree with the P10 rounding.
- Both a notice that reimbursement will be added (P05) and a notice that prices include reimbursement (P06-P08) are present: the section creates two conflicting presumptions and does not say which prevails, so both functions' outputs in that situation are left out.
- Whether a rebuttal of one presumption (single `presumptionRebutted` flag) defeats the other presumption when both arise is not addressed.
-/

/-!
## Points a checker marked as unclear or missing

- A single presumptionRebutted flag controls both the (a) added-to-price presumption and the (b) price-includes-tax presumption. If one presumption is rebutted while the other stands, the facts cannot express that. Each function is still correct for its own presumption.
- P06's presumption applies only to property whose gross receipts are subject to sales tax. No fact captures that.
- P11 (the retailer must use a board-provided or board-approved schedule) is not modeled.
-/

namespace CaliforniaLaw.CIV.S1656_1

/-- Facts about a retail sale of tangible personal property (P01-P12). -/
structure Case where
  /-- The agreement of sale expressly provides for adding sales tax reimbursement (P03). -/
  agreementExpress : Bool := false
  /-- Sales tax reimbursement is shown on the sales check or other proof of sale (P04). -/
  shownOnSalesCheck : Bool := false
  /-- The retailer posted in the premises visibly, or put on a price tag, advertisement or printed material to purchasers, a notice that sales tax reimbursement will be added (P05). -/
  noticeReimbursementAdded : Bool := false
  /-- The retailer posted or included (on price tag or advertisement) one of the P07/P08 notices that prices include sales tax reimbursement computed to the nearest mill (P06-P08). -/
  noticePriceIncludesTax : Bool := false
  /-- The presumption has been rebutted, e.g. by the terms of the agreement (P12). -/
  presumptionRebutted : Bool := false
  /-- Sales price in cents, used for P10 computation. -/
  priceCents : Nat := 0
  /-- Applicable sales tax rate in hundredths of a percent (e.g. 7.25% = 725). -/
  rateHundredthsPercent : Nat := 0
  deriving DecidableEq, Repr

/-- True if it is presumed the parties agreed to add sales tax reimbursement to the price (P02-P05, P12).
Does NOT cover the price-includes-tax presumption. -/
/- "It shall be presumed that the parties agreed to the addition of sales tax reimbursement ... if:
(1) The agreement of sale expressly provides for such addition ...; (2) Sales tax reimbursement is
shown on the sales check or other proof of sale; or (3) The retailer posts ... a notice ..."
The conditions are alternatives ("or"). "The presumptions ... are rebuttable presumptions." (P12) -/
def presumedAddedToPrice (c : Case) : Bool :=
  (c.agreementExpress || c.shownOnSalesCheck || c.noticeReimbursementAdded) && !c.presumptionRebutted

/-- True if it is presumed the price already includes sales tax reimbursement (P06-P08, P12). -/
/- "It shall be presumed that the property ... is sold at a price which includes tax reimbursement
if the retailer posts ... one of the following notices: ..." and (d) rebuttable. -/
def presumedPriceIncludesTax (c : Case) : Bool :=
  c.noticePriceIncludesTax && !c.presumptionRebutted

/-- Reimbursement in cents for the sale: the rate applied to the price, rounded to the nearest cent,
with half a cent or more rounded up (P10; the P09 schedules agree with this rounding for their ranges). -/
/- "...computed by applying the applicable tax rate to the sales price, rounded off to the nearest
cent by eliminating any fraction less than one-half cent and increasing any fraction of one-half
cent or over to the next higher cent." Price (cents) * rate (hundredths of percent) / 10000,
adding 5000 before dividing rounds half up. -/
def reimbursementCents (c : Case) : Nat :=
  (c.priceCents * c.rateHundredthsPercent + 5000) / 10000

#guard presumedAddedToPrice { agreementExpress := true }
#guard presumedAddedToPrice { shownOnSalesCheck := true }
#guard presumedAddedToPrice { noticeReimbursementAdded := true }
#guard !presumedAddedToPrice {}
#guard !presumedAddedToPrice { agreementExpress := true, presumptionRebutted := true }
#guard presumedPriceIncludesTax { noticePriceIncludesTax := true }
#guard !presumedPriceIncludesTax { noticePriceIncludesTax := true, presumptionRebutted := true }
#guard !presumedPriceIncludesTax { agreementExpress := true }
#guard reimbursementCents { priceCents := 10, rateHundredthsPercent := 500 } = 1
#guard reimbursementCents { priceCents := 9, rateHundredthsPercent := 500 } = 0
#guard reimbursementCents { priceCents := 100, rateHundredthsPercent := 550 } = 6
#guard reimbursementCents { priceCents := 99, rateHundredthsPercent := 550 } = 5
#guard reimbursementCents { priceCents := 0, rateHundredthsPercent := 725 } = 0
#guard reimbursementCents { priceCents := 10000, rateHundredthsPercent := 725 } = 725

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- express agreement only (P02 P03): agreement expressly provides for addition
#guard (presumedAddedToPrice {agreementExpress := true} == true)

-- shown on sales check only (P02 P04): reimbursement shown on proof of sale
#guard (presumedAddedToPrice {shownOnSalesCheck := true} == true)

-- added notice only (P02 P05): notice that reimbursement will be added
#guard (presumedAddedToPrice {noticeReimbursementAdded := true} == true)

-- no trigger (P02): none of (1)-(3)
#guard (presumedAddedToPrice {} == false)

-- express agreement but rebutted (P03 P12): presumption is rebuttable and has been rebutted
#guard (presumedAddedToPrice {agreementExpress := true, presumptionRebutted := true} == false)

-- all three triggers but rebutted (P02 P03 P04 P05 P12): rebutted
#guard (presumedAddedToPrice {agreementExpress := true, shownOnSalesCheck := true, noticeReimbursementAdded := true, presumptionRebutted := true} == false)

-- price-includes notice does not trigger added presumption (P02 P06): only (1)-(3) trigger the added presumption
#guard (presumedAddedToPrice {noticePriceIncludesTax := true} == false)

-- price-includes notice (P06 P07): P07/P08 notice posted
#guard (presumedPriceIncludesTax {noticePriceIncludesTax := true} == true)

-- price-includes notice but rebutted (P06 P12): rebutted
#guard (presumedPriceIncludesTax {noticePriceIncludesTax := true, presumptionRebutted := true} == false)

-- no notice, no includes presumption (P06): no notice
#guard (presumedPriceIncludesTax {} == false)

-- express add agreement does not create includes presumption (P06): includes presumption needs a P07/P08 notice
#guard (presumedPriceIncludesTax {agreementExpress := true} == false)

-- 5% at .09 (P09 P10): 0.45 cents rounds down; table .01-.09 -> .00
#guard (reimbursementCents {priceCents := 9, rateHundredthsPercent := 500} == 0)

-- 5% at .10 exact half (P09 P10): 0.5 cents rounds up; table .10-.29 -> .01
#guard (reimbursementCents {priceCents := 10, rateHundredthsPercent := 500} == 1)

-- 5% at .29 (P09 P10): 1.45 rounds down
#guard (reimbursementCents {priceCents := 29, rateHundredthsPercent := 500} == 1)

-- 5% at .30 (P09 P10): 1.5 rounds up
#guard (reimbursementCents {priceCents := 30, rateHundredthsPercent := 500} == 2)

-- 7.25% at .06 (P09 P10): 0.435 rounds down
#guard (reimbursementCents {priceCents := 6, rateHundredthsPercent := 725} == 0)

-- 7.25% at .07 (P09 P10): 0.5075 rounds up
#guard (reimbursementCents {priceCents := 7, rateHundredthsPercent := 725} == 1)

-- 6% at .09 (P09 P10): 0.54 rounds up; table .09-.24 -> .01
#guard (reimbursementCents {priceCents := 9, rateHundredthsPercent := 600} == 1)

-- 6.75% at .37 and .38 (P09 P10): 2.4975 -> 2, 2.565 -> 3
#guard (reimbursementCents {priceCents := 37, rateHundredthsPercent := 675} == 2 && reimbursementCents {priceCents := 38, rateHundredthsPercent := 675} == 3)

-- 7.5% at .99 and 1.00 (P09 P10): 7.425 -> 7, 7.5 -> 8
#guard (reimbursementCents {priceCents := 99, rateHundredthsPercent := 750} == 7 && reimbursementCents {priceCents := 100, rateHundredthsPercent := 750} == 8)

-- 7.25% at $10.00 exact half (P10): 72.5 cents rounds up
#guard (reimbursementCents {priceCents := 1000, rateHundredthsPercent := 725} == 73)

-- 7.25% at $123.45 (P10): 895.0125 rounds down
#guard (reimbursementCents {priceCents := 12345, rateHundredthsPercent := 725} == 895)

-- 8.25% at $12.34 (P10): 101.805 rounds up
#guard (reimbursementCents {priceCents := 1234, rateHundredthsPercent := 825} == 102)

end CaliforniaLaw.CIV.S1656_1
