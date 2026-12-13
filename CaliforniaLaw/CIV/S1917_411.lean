/-!
# Civil Code § 1917.411

Status: **passed**

## The law

Stats. 1984, Ch. 1701, Sec. 1. In force from between 1984-01-01 and 1986-01-01 (exact day not in files).

**P01** (a) In the case of a sale for cash within 90 days after the lender stipulates, under the provisions of Section 1917.410, a minimum amount which the lender considers to be the fair market value of the property, the fair market value shall be the gross sale price, unless the gross sale price is below the minimum amount stipulated by the lender and the lender contests in writing the reasonableness of the gross sale price in relation to the fair market value within 10 working days of the lender’s receipt of notice of the gross sale price from the borrower, in which case fair market value shall be the greater of gross sale price or
the amount determined under Section 1917.412.

**P02** (b) In the case of a sale for cash where the borrower has not requested the lender under the provisions of Section 1917.410 to stipulate to the minimum amount which the lender considers to be the fair market value of the property or where the stipulated minimum amount was provided by the lender more than 90 days prior to the date of sale, fair market value shall be the gross sale price, unless the lender contests in writing the reasonableness of the gross sale price in relation to the fair market value within 10 working days of the lender’s receipt of notice of the gross sale price from borrower, in which case fair market value shall be the greater of the gross sale price or the amount determined under Section 1917.412.

**P03** (c) In the case of a sale which includes consideration to the seller other than cash, fair market value shall be as
determined under Section 1917.412.

**P04** (d) If the shared appreciation loan is prepaid in full, or upon the occurrence of a maturity event, fair market value shall be as determined under Section 1917.412.
-/

/-!
## Choices made where the text is open

- A sale that is neither a cash sale nor stated as including non-cash consideration (cashSale false) is not addressed by the text; it is treated as per1917412. Please confirm.
- P01: the "unless" (gross price below the stipulated minimum AND lender contests in writing in time) is read as requiring both; the contest condition in P02 has no below-minimum requirement.
- P01: "10 working days" timing is supplied as one yes/no fact (lenderContestedInTime); counting working days is not modelled.
- P02: a stipulation provided more than 90 days before the sale is treated the same as no stipulation.
- P04 vs cash-sale rules: prepayment/maturity is treated as overriding, per the header note.
- A sale that is not for cash, has no non-cash consideration, and has no prepayment or maturity event: the section gives no basis.
-/

/-!
## Points a checker marked as unclear or missing

- a sale that is not a cash sale but has no non-cash consideration flagged is treated as per 1917.412. The text gives no rule for this case, and the code's choice is reasonable.
- lenderStipulatedMinimum merges 'borrower requested' with 'lender stipulated'. If the borrower requested a stipulation and the lender never gave one, neither P01 ('within 90 days after the lender stipulates') nor P02 ('borrower has not requested') literally applies, but the code applies the P02 rule.
- daysStipulationToSale is a Nat, so a stipulation given after the sale cannot be expressed.
-/

namespace CaliforniaLaw.CIV.S1917_411

/-- How fair market value is determined. -/
inductive Basis where
  /-- Fair market value is the gross sale price (P01, P02). -/
  | grossSalePrice
  /-- Fair market value is the greater of gross sale price and the amount determined under Section 1917.412 (P01, P02). -/
  | greaterOfGrossAnd1917412
  /-- Fair market value is as determined under Section 1917.412 (P03, P04). -/
  | per1917412
  deriving DecidableEq, Repr

/-- Facts about one sale or event under a shared appreciation loan. -/
structure Case where
  /-- The shared appreciation loan is prepaid in full, or a maturity event occurs (P04). -/
  prepaidOrMaturity : Bool := false
  /-- The sale includes consideration to the seller other than cash (P03). -/
  nonCashConsideration : Bool := false
  /-- The sale is for cash (P01, P02). -/
  cashSale : Bool := false
  /-- The borrower requested, under Section 1917.410, that the lender stipulate a minimum fair market value, and the lender did so (P01, P02). -/
  lenderStipulatedMinimum : Bool := false
  /-- Days from the lender's stipulation to the date of sale; only meaningful if lenderStipulatedMinimum (P01, P02). Within 90 days counts as "within". -/
  daysStipulationToSale : Nat := 0
  /-- Minimum amount stipulated by the lender, in cents (P01). -/
  stipulatedMinimumCents : Nat := 0
  /-- Gross sale price, in cents (P01, P02). -/
  grossSalePriceCents : Nat := 0
  /-- The lender contested the reasonableness of the gross sale price in writing within 10 working days of receiving the borrower's notice of the gross sale price (P01, P02). -/
  lenderContestedInTime : Bool := false
  deriving DecidableEq, Repr

/-- Which basis fixes fair market value. Does NOT compute the Section 1917.412 amount. Prepayment/maturity and non-cash consideration take precedence over the cash-sale rules. -/
/- P04: "If the shared appreciation loan is prepaid in full, or upon the occurrence of a maturity event, fair market value shall be as determined under Section 1917.412."
   P03: "In the case of a sale which includes consideration to the seller other than cash, fair market value shall be as determined under Section 1917.412."
   P01: "within 90 days after the lender stipulates ... fair market value shall be the gross sale price, unless the gross sale price is below the minimum amount stipulated by the lender and the lender contests in writing ... within 10 working days ..., in which case ... the greater of gross sale price or the amount determined under Section 1917.412."
   P02: "where the borrower has not requested ... or where the stipulated minimum amount was provided by the lender more than 90 days prior to the date of sale, fair market value shall be the gross sale price, unless the lender contests in writing ..., in which case ... the greater".
   Choice: a sale that is not a cash sale is treated like P03 (per1917412), since the text gives no other rule for it. -/
def fairMarketValueBasis (c : Case) : Basis :=
  if c.prepaidOrMaturity || c.nonCashConsideration || !c.cashSale then
    Basis.per1917412
  else if c.lenderStipulatedMinimum && decide (c.daysStipulationToSale ≤ 90) then
    (if decide (c.grossSalePriceCents < c.stipulatedMinimumCents) && c.lenderContestedInTime then
      Basis.greaterOfGrossAnd1917412
    else Basis.grossSalePrice)
  else
    (if c.lenderContestedInTime then Basis.greaterOfGrossAnd1917412 else Basis.grossSalePrice)

def base1917 : Case :=
  { cashSale := true, lenderStipulatedMinimum := true, daysStipulationToSale := 90,
    stipulatedMinimumCents := 1000, grossSalePriceCents := 999, lenderContestedInTime := true }

#guard fairMarketValueBasis base1917 == Basis.greaterOfGrossAnd1917412
#guard fairMarketValueBasis { base1917 with grossSalePriceCents := 1000 } == Basis.grossSalePrice
#guard fairMarketValueBasis { base1917 with grossSalePriceCents := 1001 } == Basis.grossSalePrice
#guard fairMarketValueBasis { base1917 with lenderContestedInTime := false } == Basis.grossSalePrice
#guard fairMarketValueBasis { base1917 with daysStipulationToSale := 91 } == Basis.greaterOfGrossAnd1917412
#guard fairMarketValueBasis { base1917 with daysStipulationToSale := 91, grossSalePriceCents := 5000 } == Basis.greaterOfGrossAnd1917412
#guard fairMarketValueBasis { base1917 with daysStipulationToSale := 91, lenderContestedInTime := false } == Basis.grossSalePrice
#guard fairMarketValueBasis { base1917 with lenderStipulatedMinimum := false, grossSalePriceCents := 5000 } == Basis.greaterOfGrossAnd1917412
#guard fairMarketValueBasis { base1917 with nonCashConsideration := true } == Basis.per1917412
#guard fairMarketValueBasis { base1917 with prepaidOrMaturity := true } == Basis.per1917412
#guard fairMarketValueBasis { base1917 with cashSale := false } == Basis.per1917412

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- within 90, below min, contested (P01): day 90 is within 90; price below minimum and contested
#guard (fairMarketValueBasis {cashSale := true, lenderStipulatedMinimum := true, daysStipulationToSale := 90, stipulatedMinimumCents := 10000000, grossSalePriceCents := 9999999, lenderContestedInTime := true} == Basis.greaterOfGrossAnd1917412)

-- within 90, equal to min, contested (P01): not below minimum, so gross sale price
#guard (fairMarketValueBasis {cashSale := true, lenderStipulatedMinimum := true, daysStipulationToSale := 90, stipulatedMinimumCents := 10000000, grossSalePriceCents := 10000000, lenderContestedInTime := true} == Basis.grossSalePrice)

-- within 90, above min, contested (P01): above minimum
#guard (fairMarketValueBasis {cashSale := true, lenderStipulatedMinimum := true, daysStipulationToSale := 30, stipulatedMinimumCents := 10000000, grossSalePriceCents := 10000001, lenderContestedInTime := true} == Basis.grossSalePrice)

-- within 90, below min, not contested (P01): lender did not contest
#guard (fairMarketValueBasis {cashSale := true, lenderStipulatedMinimum := true, daysStipulationToSale := 89, stipulatedMinimumCents := 10000000, grossSalePriceCents := 5000000, lenderContestedInTime := false} == Basis.grossSalePrice)

-- 91 days, equal to min, contested (P02): stipulation more than 90 days old; contest alone suffices
#guard (fairMarketValueBasis {cashSale := true, lenderStipulatedMinimum := true, daysStipulationToSale := 91, stipulatedMinimumCents := 10000000, grossSalePriceCents := 10000000, lenderContestedInTime := true} == Basis.greaterOfGrossAnd1917412)

-- 91 days, above min, contested (P02): subdivision (b) ignores the minimum
#guard (fairMarketValueBasis {cashSale := true, lenderStipulatedMinimum := true, daysStipulationToSale := 91, stipulatedMinimumCents := 10000000, grossSalePriceCents := 20000000, lenderContestedInTime := true} == Basis.greaterOfGrossAnd1917412)

-- 91 days, not contested (P02): no contest
#guard (fairMarketValueBasis {cashSale := true, lenderStipulatedMinimum := true, daysStipulationToSale := 91, stipulatedMinimumCents := 10000000, grossSalePriceCents := 5000000, lenderContestedInTime := false} == Basis.grossSalePrice)

-- no stipulation, contested (P02): no stipulation requested; contested
#guard (fairMarketValueBasis {cashSale := true, lenderStipulatedMinimum := false, grossSalePriceCents := 20000000, lenderContestedInTime := true} == Basis.greaterOfGrossAnd1917412)

-- no stipulation, not contested (P02): not contested
#guard (fairMarketValueBasis {cashSale := true, lenderStipulatedMinimum := false, grossSalePriceCents := 20000000, lenderContestedInTime := false} == Basis.grossSalePrice)

-- non-cash consideration (P03): non-cash consideration
#guard (fairMarketValueBasis {nonCashConsideration := true, grossSalePriceCents := 20000000, lenderContestedInTime := false} == Basis.per1917412)

-- non-cash with cash part, within 90 (P03): non-cash takes precedence
#guard (fairMarketValueBasis {nonCashConsideration := true, cashSale := true, lenderStipulatedMinimum := true, daysStipulationToSale := 10, stipulatedMinimumCents := 10000000, grossSalePriceCents := 20000000} == Basis.per1917412)

-- prepaid in full (P04): prepayment or maturity event
#guard (fairMarketValueBasis {prepaidOrMaturity := true} == Basis.per1917412)

-- maturity with cash sale facts (P04): prepayment or maturity takes precedence
#guard (fairMarketValueBasis {prepaidOrMaturity := true, cashSale := true, lenderStipulatedMinimum := true, daysStipulationToSale := 10, stipulatedMinimumCents := 10000000, grossSalePriceCents := 20000000, lenderContestedInTime := false} == Basis.per1917412)

-- within 90, 1 cent below min, contested (P01): below minimum, contested
#guard (fairMarketValueBasis {cashSale := true, lenderStipulatedMinimum := true, daysStipulationToSale := 0, stipulatedMinimumCents := 100, grossSalePriceCents := 99, lenderContestedInTime := true} == Basis.greaterOfGrossAnd1917412)

end CaliforniaLaw.CIV.S1917_411
