/-!
# Civil Code § 1917.412

Status: **passed**

## The law

Stats. 1984, Ch. 1701, Sec. 1. In force from between 1984-01-01 and 1986-01-01 (exact day not in files).

**P01** When Section 1917.411 requires the application of this section, the fair market value shall be determined by averaging two appraisals of the property performed as described in this section.

**P02** If possible, the appraisals shall be based on the sale prices of comparable properties in the market area sold within the preceding three-month period.

**P03** The appraisals shall be made upon request of the lender by two independent residential appraisers, one to be selected by the lender and one by the borrower.

**P04** Each appraiser shall be approved by the Federal National Mortgage Association.

**P05** The cost of the appraiser selected by the lender shall be borne by the lender,
and the cost of the appraiser selected by the borrower shall be borne by the borrower, unless the average of the two appraisals equals or is less than the gross sale price of the property, in which case the lender shall also pay the fee of the borrower’s appraiser up to two hundred dollars ($200).

**P06** If either of the appraisers determines that the gross sale price does not reasonably reflect the fair market value of the property, or, in the case of a sale for which appraisal is required by this section, then the fair market value of the property shall be determined as the average of the two appraisals.

**P07** If the borrower fails to select a qualified appraiser within 15 days after the lender has notified the borrower in writing of the lender’s request for an appraisal of the property, the reasons therefor, and the borrower’s option to select an independent appraiser within 15 days after the lender’s request is submitted to the borrower, the lender may designate the second appraiser, provided the lender’s request
informs the borrower of this time limitation, and that the lender will select an appraiser on behalf of the borrower in the event the borrower fails to designate an appraiser, with consequent cost to the borrower.

**P08** If pursuant to this section the lender designates the second appraiser, the cost of both appraisals shall be borne equally by the borrower and lender.

**P09** If in any case the property has been damaged (other than normal wear and tear) and the damage has not been fully repaired, the determination of fair market value shall be based on the condition of the property not including the damage.

**P10** Nothing in this section shall preclude the borrower and lender from establishing the fair market value of the property by mutual agreement in lieu of appraisals pursuant to this section.
-/

/-!
## Choices made where the text is open

- P06 is incomplete ("or, in the case of a sale for which appraisal is required by this section, then ..."). Read as: the value is always the average of the two appraisals.
- P05 "average ... equals or is less than the gross sale price" is compared unrounded (sum of appraisals ≤ twice the sale price), per the header.
- P05 fee cap of $200 is applied to the borrower's appraiser fee (second appraiser fee) when lender is not the designator.
- Whether the lender-designated second appraiser's cost split (P08) also covers the case where the designation was invalid is left as none.
- The header has no fact for whether the lender requested the appraisal or whether the 15-day notice was in writing; the "lenderNoticeComplete" field is relied on.
- Whether the P09 damage adjustment uses the header's damageAmount added back to the average (as the header says) is accepted without check.
- When the lender validly designates the second appraiser (P08) and the average is at or below the gross sale price: whether P05's extra up-to-$200 lender payment also applies on top of the equal split.
- Rounding when the sum of the appraisals, or of the two fees under P08, is odd: the section gives no rounding rule.
- An agreed value (P10) where appraisal fees were nonetheless incurred: who pays is not addressed.
- The lender designating the second appraiser while the borrower had already timely selected a qualified one: P07 gives no authority, but the section does not say whether the appraisals become invalid.
-/

/-!
## Points a checker marked as unclear or missing

- When the lender validly designates the second appraiser, the code splits both fees equally (P08) and does not also apply the P05 $200 rule. P08 says 'shall be borne equally', so this is a fair reading.
- The average is rounded down to the cent. The comparison for the P05 fee rule is done exactly as 2*price >= sum, which matches 'equals or is less than'.
- When value is set by mutual agreement (P10), the code says the lender owes 0 in appraisal fees. It cannot represent appraisals that were already performed before the agreement.
- The code does not model P02 (comparables from the last three months, where possible).
-/

namespace CaliforniaLaw.CIV.S1917_412

/-- A property whose fair market value is set under this section (P01). All money in cents. -/
structure Case where
  /-- Borrower and lender agreed on a fair market value instead of appraisals (P10). None if no agreement. -/
  agreedValue : Option Nat := none
  /-- Gross sale price of the property, in cents (P05). -/
  grossSalePrice : Nat := 0
  /-- Lender's appraiser's value, in cents, of the property in its actual current condition (including any unrepaired damage) (P01, P09). -/
  appraisalLender : Nat := 0
  /-- Second appraiser's value, in cents, of the property in its actual current condition (including any unrepaired damage) (P01, P09). -/
  appraisalSecond : Nat := 0
  /-- Fee of the lender's appraiser, in cents (P05). -/
  lenderAppraiserFee : Nat := 0
  /-- Fee of the second appraiser, in cents (P05, P08). -/
  secondAppraiserFee : Nat := 0
  /-- Lender's appraiser is an independent residential appraiser approved by the Federal National Mortgage Association (P03, P04). -/
  lenderAppraiserQualified : Bool := true
  /-- Second appraiser is an independent residential appraiser approved by FNMA, so qualified (P03, P04, P07). -/
  secondAppraiserQualified : Bool := true
  /-- The borrower selected a qualified appraiser within 15 days after the lender's written request (P07). -/
  borrowerSelectedQualifiedIn15Days : Bool := true
  /-- The lender designated the second appraiser (P07). -/
  lenderDesignatedSecond : Bool := false
  /-- The lender's written request told the borrower of the request, the reasons, the option to select an independent appraiser within 15 days, and that the lender would select one at the borrower's cost on failure (P07). -/
  lenderNoticeComplete : Bool := false
  /-- Property has damage (not normal wear and tear) not fully repaired (P09). -/
  unrepairedDamage : Bool := false
  /-- Reduction in value, in cents, caused by the unrepaired damage, already reflected in the two appraisals (P09). 0 if none. -/
  damageAmount : Nat := 0
  deriving DecidableEq, Repr

/-- Helper: the appraisals are valid (qualified appraisers; lender designation only with complete notice and no timely borrower selection). -/
def appraisalsValid (c : Case) : Bool :=
  c.lenderAppraiserQualified && c.secondAppraiserQualified
    && (!c.lenderDesignatedSecond || (c.lenderNoticeComplete && !c.borrowerSelectedQualifiedIn15Days))

/-- The fair market value in cents. If agreedValue is some, that value (P10). Else none if the appraisals are not valid (an appraiser not qualified, or the lender designated the second appraiser without a complete notice or while the borrower had selected a qualified one, P07). Else the average of the two appraisals rounded down (P01, P06, always the average, never the sale price), plus damageAmount if unrepairedDamage, since value is taken without the damage (P09). Does NOT cover who pays. -/
-- P01: "the fair market value shall be determined by averaging two appraisals"
-- P03/P04: two independent residential appraisers, each FNMA-approved
-- P07: lender may designate the second appraiser only after 15 days and with the notice
-- P09: "determination of fair market value shall be based on the condition of the property not including the damage"
-- P10: "Nothing ... shall preclude the borrower and lender from establishing the fair market value ... by mutual agreement"
def fairMarketValue (c : Case) : Option Nat :=
  match c.agreedValue with
  | some v => some v
  | none =>
    if appraisalsValid c then
      some ((c.appraisalLender + c.appraisalSecond) / 2 + (if c.unrepairedDamage then c.damageAmount else 0))
    else none

/-- Amount in cents the lender pays toward appraisal fees, none if the appraisals are not valid (as in fairMarketValue) or the lender designated the second appraiser without authority under P07. If agreedValue is some: 0. If lender validly designated (P07, P08): half of both fees added, rounded down. Otherwise the lender's fee plus, if twice the gross sale price is at least the sum of the two appraisals (unrounded), the second appraiser's fee up to 20000 (P05). Does NOT cover the borrower's share. -/
-- P05: "cost of the appraiser selected by the lender shall be borne by the lender ... unless the average of the
--   two appraisals equals or is less than the gross sale price ..., in which case the lender shall also pay the
--   fee of the borrower's appraiser up to two hundred dollars ($200)"
-- P08: "If ... the lender designates the second appraiser, the cost of both appraisals shall be borne equally"
def lenderFeeShare (c : Case) : Option Nat :=
  match c.agreedValue with
  | some _ => some 0
  | none =>
    if !appraisalsValid c then none
    else if c.lenderDesignatedSecond then
      some ((c.lenderAppraiserFee + c.secondAppraiserFee) / 2)
    else
      some (c.lenderAppraiserFee +
        (if c.appraisalLender + c.appraisalSecond ≤ 2 * c.grossSalePrice
         then Nat.min c.secondAppraiserFee 20000 else 0))

#guard fairMarketValue { appraisalLender := 100000, appraisalSecond := 120001 } == some 110000
#guard fairMarketValue { appraisalLender := 100000, appraisalSecond := 120000, agreedValue := some 5 } == some 5
#guard fairMarketValue { appraisalLender := 100000, appraisalSecond := 120000, secondAppraiserQualified := false } == none
#guard fairMarketValue { appraisalLender := 100000, appraisalSecond := 120000, unrepairedDamage := true, damageAmount := 7 } == some 110007
#guard fairMarketValue { appraisalLender := 100000, appraisalSecond := 120000, lenderDesignatedSecond := true, lenderNoticeComplete := true, borrowerSelectedQualifiedIn15Days := false } == some 110000
#guard fairMarketValue { appraisalLender := 100000, appraisalSecond := 120000, lenderDesignatedSecond := true, lenderNoticeComplete := false, borrowerSelectedQualifiedIn15Days := false } == none
#guard lenderFeeShare { grossSalePrice := 55000, appraisalLender := 50000, appraisalSecond := 60000, lenderAppraiserFee := 10000, secondAppraiserFee := 30000 } == some 30000
#guard lenderFeeShare { grossSalePrice := 54999, appraisalLender := 50000, appraisalSecond := 60000, lenderAppraiserFee := 10000, secondAppraiserFee := 30000 } == some 10000
#guard lenderFeeShare { grossSalePrice := 55000, appraisalLender := 50000, appraisalSecond := 59999, lenderAppraiserFee := 10000, secondAppraiserFee := 15000 } == some 25000
#guard lenderFeeShare { lenderDesignatedSecond := true, lenderNoticeComplete := true, borrowerSelectedQualifiedIn15Days := false, lenderAppraiserFee := 10001, secondAppraiserFee := 20000 } == some 15000
#guard lenderFeeShare { lenderDesignatedSecond := true, lenderNoticeComplete := false, borrowerSelectedQualifiedIn15Days := false } == none
#guard lenderFeeShare { agreedValue := some 1, lenderAppraiserFee := 100 } == some 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- FMV average of two appraisals (P01 P06): (40,000,000 + 50,000,000)/2 = 45,000,000
#guard (fairMarketValue {grossSalePrice := 60000000, appraisalLender := 40000000, appraisalSecond := 50000000} == some 45000000)

-- FMV average even when below sale price (P01 P06): value is the average, not the sale price
#guard (fairMarketValue {grossSalePrice := 30000000, appraisalLender := 40000000, appraisalSecond := 50000000} == some 45000000)

-- FMV by agreement (P10): mutual agreement in lieu of appraisals
#guard (fairMarketValue {agreedValue := some 33000000, appraisalLender := 40000000, appraisalSecond := 50000000} == some 33000000)

-- FMV with unrepaired damage (P09): 45,000,000 + 1,000,000 damage excluded = 46,000,000
#guard (fairMarketValue {appraisalLender := 40000000, appraisalSecond := 50000000, unrepairedDamage := true, damageAmount := 1000000} == some 46000000)

-- FMV lender appraiser not FNMA approved (P04): each appraiser must be FNMA approved
#guard (fairMarketValue {appraisalLender := 40000000, appraisalSecond := 50000000, lenderAppraiserQualified := false} == (none : Option Nat))

-- FMV lender validly designated second (P07): borrower failed after complete notice; lender may designate
#guard (fairMarketValue {appraisalLender := 40000000, appraisalSecond := 50000000, borrowerSelectedQualifiedIn15Days := false, lenderDesignatedSecond := true, lenderNoticeComplete := true} == some 45000000)

-- FMV lender designated without complete notice (P07): proviso: request must inform borrower
#guard (fairMarketValue {appraisalLender := 40000000, appraisalSecond := 50000000, borrowerSelectedQualifiedIn15Days := false, lenderDesignatedSecond := true, lenderNoticeComplete := false} == (none : Option Nat))

-- fee: average below sale price, fee capped at 200 (P05): avg 45M <= 50M: 30000 + min(25000, 20000) = 50000
#guard (lenderFeeShare {grossSalePrice := 50000000, appraisalLender := 40000000, appraisalSecond := 50000000, lenderAppraiserFee := 30000, secondAppraiserFee := 25000} == some 50000)

-- fee: average above sale price (P05): avg 45M > 40M: lender pays only own appraiser
#guard (lenderFeeShare {grossSalePrice := 40000000, appraisalLender := 40000000, appraisalSecond := 50000000, lenderAppraiserFee := 30000, secondAppraiserFee := 25000} == some 30000)

-- fee: average equals sale price (P05): equals: 30000 + 15000 = 45000
#guard (lenderFeeShare {grossSalePrice := 45000000, appraisalLender := 40000000, appraisalSecond := 50000000, lenderAppraiserFee := 30000, secondAppraiserFee := 15000} == some 45000)

-- fee: sale price one cent under average (P05): avg 45,000,000 > 44,999,999
#guard (lenderFeeShare {grossSalePrice := 44999999, appraisalLender := 40000000, appraisalSecond := 50000000, lenderAppraiserFee := 30000, secondAppraiserFee := 15000} == some 30000)

-- fee: sale price one cent over average (P05): avg below sale: 30000 + 15000
#guard (lenderFeeShare {grossSalePrice := 45000001, appraisalLender := 40000000, appraisalSecond := 50000000, lenderAppraiserFee := 30000, secondAppraiserFee := 15000} == some 45000)

-- fee: borrower fee exactly 200 (P05): 30000 + 20000
#guard (lenderFeeShare {grossSalePrice := 50000000, appraisalLender := 40000000, appraisalSecond := 50000000, lenderAppraiserFee := 30000, secondAppraiserFee := 20000} == some 50000)

-- fee: borrower fee 200.01 (P05): capped at 20000: 30000 + 20000
#guard (lenderFeeShare {grossSalePrice := 50000000, appraisalLender := 40000000, appraisalSecond := 50000000, lenderAppraiserFee := 30000, secondAppraiserFee := 20001} == some 50000)

-- fee: borrower fee 199.99 (P05): 30000 + 19999 = 49999
#guard (lenderFeeShare {grossSalePrice := 50000000, appraisalLender := 40000000, appraisalSecond := 50000000, lenderAppraiserFee := 30000, secondAppraiserFee := 19999} == some 49999)

-- fee: lender validly designated, split equally (P07 P08): (30000 + 25000)/2 = 27500
#guard (lenderFeeShare {grossSalePrice := 40000000, appraisalLender := 40000000, appraisalSecond := 50000000, lenderAppraiserFee := 30000, secondAppraiserFee := 25000, borrowerSelectedQualifiedIn15Days := false, lenderDesignatedSecond := true, lenderNoticeComplete := true} == some 27500)

-- fee: lender designated without notice (P07): designation not authorized
#guard (lenderFeeShare {grossSalePrice := 40000000, appraisalLender := 40000000, appraisalSecond := 50000000, lenderAppraiserFee := 30000, secondAppraiserFee := 25000, borrowerSelectedQualifiedIn15Days := false, lenderDesignatedSecond := true, lenderNoticeComplete := false} == (none : Option Nat))

-- fee: agreed value, no appraisals (P10): no appraisals made
#guard (lenderFeeShare {agreedValue := some 33000000} == some 0)

end CaliforniaLaw.CIV.S1917_412
