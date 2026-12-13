/-!
# Civil Code § 1917.320

Status: **passed**

## The law

Stats. 1988, Ch. 1406, Sec. 1. In force from between 1988-01-01 and 1990-01-01 (exact day not in files).

**P01** For the purposes of this chapter:

**P02** (a) “Actual contingent interest” means the lender’s appreciation share of the net appreciated amount.

**P03** In no event, however, shall the rate of appreciation upon which actual contingent interest is calculated at the end of the loan term exceed 2 1 2 times the rate at which projected contingent interest had been calculated.

**P04** (b) “Actual life expectancy” shall be calculated based upon
actuarial tables for women only, regardless of the sex of the borrower, and acceptable to both the state and the insurance industry.

**P05** (c) “Annuity base amount” means the projected loan amount less (1) the initial advance and (2) the projected contingent interest based on the reasonable appreciation rate used in calculating the projected loan amount.

**P06** (d) “Borrower” means the recipient or recipients of a shared appreciation loan for seniors who is obligated by execution of a promissory note and who is at least 65 years of age.

**P07** (e) “Borrower’s life expectancy” means the actual life expectancy of the borrower plus no more than five years.

**P08** In the case of a loan executed by two borrowers, the actual life expectancy shall be based upon the youngest of the two.

**P09** (f) “Cessation of occupancy” means the rental to a third party of the right of exclusive occupancy of the subject property, or the abandonment by all coborrowers of the property as his or her residence.

**P10** (g) “Lender” means any corporation organized as a public benefit corporation pursuant to the Nonprofit Corporation Law (Part 2 (commencing with Section 5110), Div. 2, Title 1, Corp.

**P11** C.).
(h) “Lender’s appreciation share” means a proportion not to exceed 25 percent of the appreciation of the property securing the loan calculated in accordance with this chapter.

**P12** (i) “Shared appreciation loan for seniors” means any loan made pursuant to this chapter upon the security of owner-occupied real property of a type specified in Section 1917.330, and in connection with which the lender has a right to receive a share
of the appreciation in the value of the security property. “Shared appreciation loan” includes a deed of trust and any evidence of debt issued in connection with the loan.

**P13** (j) “Maturity event” means the earliest of any of the following:

**P14** (1) The death of the borrower.

**P15** In the case of a married couple who are coborrowers, the death of the surviving spouse.

**P16** (2) The date of sale.
(3) The date a loan made pursuant to this chapter is refinanced or repaid in full.

**P17** (4) Cessation of occupancy.

**P18** (k) “Monthly annuity” means an amount paid in equal monthly installments to the borrower which, together with interest calculated at the stated
rate, shall exhaust the annuity base amount during the borrower’s life expectancy.

**P19** In the event that the calculated monthly annuity exceeds the cap or ceiling determined in accordance with this subdivision, the lender may limit the actual monthly annuity payment to an amount not lower than the cap.

**P20** If the cap is imposed, the lender’s appreciation share shall be limited to 25 percent times the ratio between the actual capped monthly payment and the monthly payment calculated in accordance with the first sentence of this subdivision.

**P21** For example, if the monthly payment calculated in the first sentence is five thousand dollars ($5,000), but the lender applies a two thousand five hundred dollar ($2,500) ceiling, the lender’s share of the home’s appreciation shall be likewise reduced by 50 percent.

**P22** The minimum cap shall be two thousand five hundred dollars ($2,500) for loans made during the calendar year 1989.

**P23** In subsequent
calendar years, the minimum cap shall be two thousand five hundred dollars ($2,500) increased to reflect the proportional increase in the Consumer Price Index for the State of California, as determined by the United States Bureau of Labor Statistics, for the period from January 1, 1989, until the November monthly index figure for the year prior to the year in which the loan agreement is entered into.
( l ) “Net advance” means any lump-sum advance of funds by the lender to the borrower made at the time of the loan closing.

**P24** Net advance shall not exceed 15 percent of the projected loan amount.

**P25** (m) “Net appreciated value” means the difference between the fair market value of the property securing the loan at the time the loan is made and the fair market value of the property securing the loan at the time of the maturity event, less any credit for approved improvements made during
the term of the loan.

**P26** (n) “Prevailing rate” means the yield of a 30-year mortgage commitment for delivery within 30 days for a standard conventional fixed rate mortgage of the Federal Home Loan Mortgage Corporation.

**P27** (o) “Projected contingent interest” means the lender’s appreciation share of the projected appreciation of the property securing the loan from the date of the loan until the end of the borrower’s life expectancy, using the same reasonable projection of annual appreciation used in determining the projected loan amount.

**P28** (p) “Projected loan amount” means not less than 75 percent of the estimated fair market value of the borrower’s home at the end of the borrower’s life expectancy, calculated by applying to the fair market value a reasonable projection of appreciation over the borrower’s life expectancy based
on a reasonable projected annual appreciation rate of the fair market value of the home.

**P29** (q) “Sale” means any transfer of title to the property and includes the execution of an installment sale contract giving the purchaser a right to possess the property before transfer of title, refinancing, judicial sale on execution, or other legal process of foreclosure or trustee’s sale, but “sale” does not include a transfer specified in Section 2924.6 if any spouse to whom the property is transferred is also a coborrower.

**P30** (r) “Stated interest rate” means a total interest rate of not more than four-fifths of the prevailing rate.

**P31** (s) “Total loan obligation” means the net original loan and the sum total of all monthly annuity payments received by the borrower, with interest on all outstanding amounts calculated no more often
than monthly at the stated interest rate, and actual contingent interest plus interest at the prevailing rate as disclosed to the borrower at the time the loan was entered into on all of the above amounts from the date of any maturity event until the outstanding loan obligation is repaid in full.

**P32** In no event shall the total loan obligation exceed the actual fair market value of the home on the date of the maturity event.
-/

/-!
## Choices made where the text is open

- P03 (appreciation rate at end of term not above 2 1/2 times the projected rate) is not modelled because the header has no facts for it. Is a fact missing from the header? The text "2 1 2 times" is also garbled and might mean 2 1/2.
- The 25 percent limit and the agreed share both apply, and the annuity-ratio reduction applies on top; the smallest of the three is used.
- If the CPI fell, the cap stays at $2,500 ("increased"). If the January 1989 index is zero the cap is $2,500.
- Loans made before 1989 are given the $2,500 minimum; the text does not address them.
- The text says the lender may cap the annuity at "not lower than the cap"; the rules do not check that the actual annuity is at least the minimum cap.
- The 15 percent net advance limit is rounded down to whole cents.
- If the calculated annuity is zero, no ratio reduction is applied.
- The header treats the net advance limit as 15 percent of the projected loan amount; P28 says projected loan amount is at least 75 percent of future value. Not checked.
- Capped annuity with an agreed share below 25 percent (e.g. 10 percent): it's unclear whether the ratio reduction applies to 25 percent (P20 says "25 percent times the ratio") or to the agreed share.
- A CPI decrease after 1989: P23 speaks only of an "increase", so it's unclear whether the cap falls below $2,500.
- Loans made before 1989: no minimum cap is stated.
- Net advance where 15 percent of the projected loan amount is not a whole number of cents: rounding is not stated.
- Actual annuity above the calculated annuity, or a calculated annuity of zero: P20's ratio is not meant for these cases.
-/

/-!
## Points a checker marked as unclear or missing

- many definitions are not modelled, including the 2.5x appreciation-rate cap on actual contingent interest (P03), borrower age 65 (P06), life expectancy +5 years and youngest of two (P07-P08), cessation of occupancy requiring ALL coborrowers (P09), maturity event as the earliest of several events with surviving-spouse death (P13-P17), the 4/5 stated-rate ceiling (P30) and the 75% projected-loan floor (P28).
-/

namespace CaliforniaLaw.CIV.S1917_320

/-- Facts about one shared appreciation loan for seniors. -/
structure Case where
  /-- Calendar year in which the loan agreement was entered into (P22, P23). -/
  loanYear : Nat := 1989
  /-- California Consumer Price Index (BLS) value for January 1989, in thousandths of an index point (P23). -/
  cpiJan1989Milli : Nat := 0
  /-- California CPI value for the November before the loan year, in thousandths of an index point (P23). -/
  cpiNovPriorYearMilli : Nat := 0
  /-- Lender's appreciation share agreed in the loan, in basis points of the appreciation (100 = 1 percent) (P11). -/
  agreedShareBasisPoints : Nat := 0
  /-- Monthly annuity calculated under the first sentence of (k), in cents (P18, P20). -/
  calculatedMonthlyAnnuityCents : Nat := 0
  /-- Monthly annuity actually paid after any cap, in cents (P19, P20). -/
  actualMonthlyAnnuityCents : Nat := 0
  /-- Projected loan amount, in cents (P24, P28). -/
  projectedLoanAmountCents : Nat := 0
  /-- Total loan obligation as calculated under (s) before the fair market value ceiling, in cents (P31). -/
  uncappedTotalLoanObligationCents : Nat := 0
  /-- Actual fair market value of the home on the date of the maturity event, in cents (P32). -/
  fairMarketValueAtMaturityCents : Nat := 0
  deriving DecidableEq, Repr

/-- The minimum monthly annuity cap in cents (P22, P23): $2,500 (250000) for loans made in 1989; for later
years $2,500 increased in proportion to the CPI rise from January 1989 to the prior November (round down). -/
-- P22: "The minimum cap shall be two thousand five hundred dollars ($2,500) for loans made during the calendar year 1989."
-- P23: "In subsequent calendar years, the minimum cap shall be $2,500 increased to reflect the proportional
-- increase in the Consumer Price Index ..."
-- Reading: never below $2,500 (only an increase); a zero January index gives no increase.
def minimumAnnuityCapCents (c : Case) : Nat :=
  if c.loanYear ≤ 1989 || c.cpiJan1989Milli == 0 then 250000
  else max 250000 (250000 * c.cpiNovPriorYearMilli / c.cpiJan1989Milli)

/-- The maximum lender's appreciation share in basis points (P11, P20): the smaller of the agreed share and
2500 (25 percent); if the actual annuity is below the calculated one, 2500 times actual over calculated (round down). -/
-- P11: "a proportion not to exceed 25 percent of the appreciation"
-- P20: "the lender's appreciation share shall be limited to 25 percent times the ratio between the actual
-- capped monthly payment and the monthly payment calculated in accordance with the first sentence"
-- Reading: both limits apply, so the result is the smallest of the three.
def maxLenderShareBasisPoints (c : Case) : Nat :=
  let base := min c.agreedShareBasisPoints 2500
  if c.calculatedMonthlyAnnuityCents > 0 && c.actualMonthlyAnnuityCents < c.calculatedMonthlyAnnuityCents then
    min base (2500 * c.actualMonthlyAnnuityCents / c.calculatedMonthlyAnnuityCents)
  else base

/-- The maximum net advance (lump sum at closing) in cents: 15 percent of the projected loan amount (P24). -/
-- P24: "Net advance shall not exceed 15 percent of the projected loan amount."
def maxNetAdvanceCents (c : Case) : Nat :=
  c.projectedLoanAmountCents * 15 / 100

/-- The total loan obligation in cents after the ceiling: the uncapped amount but never more than the actual fair market value at the maturity event (P32). -/
-- P32: "In no event shall the total loan obligation exceed the actual fair market value of the home on the date of the maturity event."
def cappedTotalLoanObligationCents (c : Case) : Nat :=
  min c.uncappedTotalLoanObligationCents c.fairMarketValueAtMaturityCents

#guard minimumAnnuityCapCents { loanYear := 1989 } = 250000
#guard minimumAnnuityCapCents { loanYear := 1990, cpiJan1989Milli := 100000, cpiNovPriorYearMilli := 110000 } = 275000
#guard minimumAnnuityCapCents { loanYear := 1990, cpiJan1989Milli := 100000, cpiNovPriorYearMilli := 100000 } = 250000
#guard minimumAnnuityCapCents { loanYear := 1990, cpiJan1989Milli := 100000, cpiNovPriorYearMilli := 90000 } = 250000
#guard minimumAnnuityCapCents { loanYear := 1990, cpiJan1989Milli := 3, cpiNovPriorYearMilli := 4 } = 333333
#guard maxLenderShareBasisPoints { agreedShareBasisPoints := 3000, calculatedMonthlyAnnuityCents := 500000, actualMonthlyAnnuityCents := 500000 } = 2500
#guard maxLenderShareBasisPoints { agreedShareBasisPoints := 2500 } = 2500
#guard maxLenderShareBasisPoints { agreedShareBasisPoints := 2000, calculatedMonthlyAnnuityCents := 500000, actualMonthlyAnnuityCents := 500000 } = 2000
#guard maxLenderShareBasisPoints { agreedShareBasisPoints := 2500, calculatedMonthlyAnnuityCents := 500000, actualMonthlyAnnuityCents := 250000 } = 1250
#guard maxLenderShareBasisPoints { agreedShareBasisPoints := 1000, calculatedMonthlyAnnuityCents := 500000, actualMonthlyAnnuityCents := 250000 } = 1000
#guard maxLenderShareBasisPoints { agreedShareBasisPoints := 2500, calculatedMonthlyAnnuityCents := 3, actualMonthlyAnnuityCents := 2 } = 1666
#guard maxLenderShareBasisPoints { agreedShareBasisPoints := 2500, calculatedMonthlyAnnuityCents := 0, actualMonthlyAnnuityCents := 0 } = 2500
#guard maxNetAdvanceCents { projectedLoanAmountCents := 1000000 } = 150000
#guard maxNetAdvanceCents { projectedLoanAmountCents := 99 } = 14
#guard cappedTotalLoanObligationCents { uncappedTotalLoanObligationCents := 100, fairMarketValueAtMaturityCents := 100 } = 100
#guard cappedTotalLoanObligationCents { uncappedTotalLoanObligationCents := 101, fairMarketValueAtMaturityCents := 100 } = 100
#guard cappedTotalLoanObligationCents { uncappedTotalLoanObligationCents := 99, fairMarketValueAtMaturityCents := 100 } = 99

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 1989 cap (P22): $2,500 for 1989 loans
#guard (minimumAnnuityCapCents {loanYear := 1989} == 250000)

-- 1989 cap ignores CPI (P22): 1989 is fixed at $2,500
#guard (minimumAnnuityCapCents {loanYear := 1989, cpiJan1989Milli := 100000, cpiNovPriorYearMilli := 110000} == 250000)

-- 1990 cap, CPI up 3.5 percent (P23): 250000 * 103500 / 100000 = 258750
#guard (minimumAnnuityCapCents {loanYear := 1990, cpiJan1989Milli := 100000, cpiNovPriorYearMilli := 103500} == 258750)

-- 1995 cap with rounding (P23): 250000 * 123457 / 120000 = 257202.08, round down
#guard (minimumAnnuityCapCents {loanYear := 1995, cpiJan1989Milli := 120000, cpiNovPriorYearMilli := 123457} == 257202)

-- 1992 cap, CPI flat (P23): no increase
#guard (minimumAnnuityCapCents {loanYear := 1992, cpiJan1989Milli := 100000, cpiNovPriorYearMilli := 100000} == 250000)

-- agreed share under 25 percent, no cap (P11): agreed 20 percent is within the limit
#guard (maxLenderShareBasisPoints {agreedShareBasisPoints := 2000, calculatedMonthlyAnnuityCents := 500000, actualMonthlyAnnuityCents := 500000} == 2000)

-- agreed share exactly 25 percent (P11): not to exceed 25 percent
#guard (maxLenderShareBasisPoints {agreedShareBasisPoints := 2500, calculatedMonthlyAnnuityCents := 500000, actualMonthlyAnnuityCents := 500000} == 2500)

-- agreed share one under 25 percent (P11): within the limit
#guard (maxLenderShareBasisPoints {agreedShareBasisPoints := 2499, calculatedMonthlyAnnuityCents := 500000, actualMonthlyAnnuityCents := 500000} == 2499)

-- agreed share one over 25 percent (P11): limited to 25 percent
#guard (maxLenderShareBasisPoints {agreedShareBasisPoints := 2501, calculatedMonthlyAnnuityCents := 500000, actualMonthlyAnnuityCents := 500000} == 2500)

-- agreed 30 percent, no cap (P11): limited to 25 percent
#guard (maxLenderShareBasisPoints {agreedShareBasisPoints := 3000, calculatedMonthlyAnnuityCents := 500000, actualMonthlyAnnuityCents := 500000} == 2500)

-- statutory example: $5,000 capped at $2,500 (P20 P21): 25 percent * 2500/5000 = 12.5 percent
#guard (maxLenderShareBasisPoints {agreedShareBasisPoints := 2500, calculatedMonthlyAnnuityCents := 500000, actualMonthlyAnnuityCents := 250000} == 1250)

-- cap with rounding (P20): 2500 * 250000 / 300000 = 2083.33, round down
#guard (maxLenderShareBasisPoints {agreedShareBasisPoints := 2500, calculatedMonthlyAnnuityCents := 300000, actualMonthlyAnnuityCents := 250000} == 2083)

-- cap with agreed share above 25 percent (P11 P20): 25 percent times the ratio 1/2
#guard (maxLenderShareBasisPoints {agreedShareBasisPoints := 3000, calculatedMonthlyAnnuityCents := 500000, actualMonthlyAnnuityCents := 250000} == 1250)

-- net advance 15 percent (P24): 15 percent of $10,000
#guard (maxNetAdvanceCents {projectedLoanAmountCents := 1000000} == 150000)

-- net advance odd amount (P24): 333340 * 15 / 100 = 50001 exactly
#guard (maxNetAdvanceCents {projectedLoanAmountCents := 333340} == 50001)

-- net advance zero (P24): 15 percent of zero
#guard (maxNetAdvanceCents {projectedLoanAmountCents := 0} == 0)

-- obligation under value (P32): below the ceiling
#guard (cappedTotalLoanObligationCents {uncappedTotalLoanObligationCents := 300000, fairMarketValueAtMaturityCents := 500000} == 300000)

-- obligation equals value (P32): at the ceiling
#guard (cappedTotalLoanObligationCents {uncappedTotalLoanObligationCents := 500000, fairMarketValueAtMaturityCents := 500000} == 500000)

-- obligation one cent under value (P32): below the ceiling
#guard (cappedTotalLoanObligationCents {uncappedTotalLoanObligationCents := 499999, fairMarketValueAtMaturityCents := 500000} == 499999)

-- obligation one cent over value (P32): never more than fair market value
#guard (cappedTotalLoanObligationCents {uncappedTotalLoanObligationCents := 500001, fairMarketValueAtMaturityCents := 500000} == 500000)

-- obligation far over value (P32): never more than fair market value
#guard (cappedTotalLoanObligationCents {uncappedTotalLoanObligationCents := 900000, fairMarketValueAtMaturityCents := 500000} == 500000)

end CaliforniaLaw.CIV.S1917_320
