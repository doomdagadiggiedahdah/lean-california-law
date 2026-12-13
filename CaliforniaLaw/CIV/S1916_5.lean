/-!
# Civil Code § 1916.5

Status: **passed**

## The law

Stats. 2022, Ch. 452, Sec. 27 (SB 1498, 2021-22 session). In force from 2023-01-01.

**P01** (a) No increase in interest provided for in any provision for a variable interest rate contained in a security document, or evidence of debt issued in connection therewith, by a lender other than a supervised financial organization is valid unless that provision is set forth in the security document, and in any evidence of debt issued in connection therewith, and the document or documents contain the following provisions:

**P02** (1) A requirement that when an increase in the interest rate is required or permitted by a movement in a particular direction of a prescribed standard an identical decrease is required in the interest rate by a movement in the opposite direction of the prescribed standard.

**P03** (2) The
rate of interest shall not change more often than once during any semiannual period, and at least six months shall elapse between any two changes.

**P04** (3) The change in the interest rate shall not exceed one-fourth of 1 percent in any semiannual period, and shall not result in a rate more than 2.5 percentage points greater than the rate for the first loan payment due after the closing of the loan.

**P05** (4) The rate of interest shall not change during the first semiannual period.

**P06** (5) The borrower is permitted to prepay the loan in whole or in part without a prepayment charge within 90 days of notification of any increase in the rate of interest.

**P07** (6) A statement attached to the security document and to any evidence of debt issued in connection therewith printed or
written in a size equal to at least 10-point boldface type, consisting of the following language:

**P08** NOTICE TO BORROWER: THIS DOCUMENT CONTAINS PROVISIONS FOR A VARIABLE INTEREST RATE.

**P09** (b) (1) This section shall be applicable only to a mortgage contract, deed of trust, real estate sales contract, or any note or negotiable instrument issued in connection therewith, when its purpose is to finance the purchase or construction of real property containing four or fewer residential units or on which four or fewer residential units are to be constructed.

**P10** (2) This section does not apply to unamortized construction loans with an original term of two years or less or to loans made for the purpose of the purchase or construction of improvements to
existing residential dwellings.

**P11** (c) Regulations setting forth the prescribed standard upon which variations in the interest rate shall be based may be adopted by the Commissioner of Financial Protection and Innovation with respect to savings associations and by the Insurance Commissioner with respect to insurers.

**P12** Regulations adopted by the Commissioner of Financial Protection and Innovation shall apply to all loans made by savings associations pursuant to this section before January 1, 1990.

**P13** (d) As used in this section:

**P14** (1) “Supervised financial organization” means a state or federally regulated bank, savings association, savings bank, or credit union, or state regulated industrial loan company, a licensed finance lender under the California Financing Law, a licensed residential mortgage lender under the California
Residential Mortgage Lending Act, or holding company, affiliate, or subsidiary thereof, or institution of the Farm Credit System, as specified in Section 2002 of Title 12 of the United States Code.

**P15** (2) “Insurer” includes, but is not limited to, a nonadmitted insurance company.

**P16** (3) “Semiannual period” means each of the successive periods of six calendar months commencing with the first day of the calendar month in which the instrument creating the obligation is dated.

**P17** (4) “Security document” means a mortgage contract, deed of trust, or real estate sales contract.

**P18** (5) “Evidence of debt” means a note or negotiable instrument.

**P19** (e) This section is applicable only to instruments executed on and
after the effective date of this section.

**P20** (f) This section does not apply to nonprofit public corporations.

**P21** (g) This section is not intended to apply to a loan made where the rate of interest provided for is less than the then current market rate for a similar loan in order to accommodate the borrower because of a special relationship, including, but not limited to, an employment or business relationship, of the borrower with the lender or with a customer of the lender and the sole increase in interest provided for with respect to the loan will result only by reason of the termination of that relationship or upon the sale, deed, or transfer of the property securing the loan to a person not having that relationship.
-/

/-!
## Choices made where the text is open

- P06: "within 90 days of notification" read as a prepayment window of at least 90 days; could mean exactly 90 or a different starting point.
- P01: the text makes only the rate increase invalid, not the whole instrument; meetsRequirements only reports whether the conditions are met.
- P04: "one-fourth of 1 percent" read as at most 25 basis points per semiannual period and 250 bp above the first-payment rate.
- P07: "at least 10-point boldface" read as size >= 10 and bold.
- P14: it is unclear whether "holding company, affiliate, or subsidiary thereof" attaches to every listed lender type or only some; the header fact lenderIsSupervised settles it.
- P21: "sole increase ... only by reason of the termination ... or transfer" is taken as the single header flag specialRelationshipLoan.
- P20: "nonprofit public corporations" read as the lender being one; the text does not say whether it means lender or borrower.
- Header: no fact for whether the instrument is a security document or evidence of debt of the listed kinds (P17, P18); assumed true.
- Whether provisionInEvidenceOfDebt / noticeAttachedToBoth must be true when no evidence of debt was issued ("any evidence of debt issued").
- Terms allowing zero changes per semiannual period (maxChangesPerSemiannual = 0) with other fields compliant.
-/

/-!
## Points a checker marked as unclear or missing

- the code reads (f) as 'the lender is a nonprofit public corporation'. The text does not say which party it refers to.
- (a)(5) is read as a prepayment window of at least 90 days after notification, which is a fair reading.
- there is no field for the case where no evidence of debt was issued. P01 requires the provision 'in any evidence of debt issued', which is met automatically if none exists. The code still requires provisionInEvidenceOfDebt and noticeAttachedToBoth to be true, so a security document alone that meets every requirement cannot be shown as compliant.
- the instrument type in (b)(1) (mortgage contract, deed of trust, real estate sales contract, or related note) is folded into financesSmallResidential, and so is the four-or-fewer-units test.
- the special-relationship exception (g) and the (b)(2) exclusions are single booleans, so their parts (below-market rate, sole increase on termination or transfer, unamortized, term of two years or less) are not checked separately.
-/

namespace CaliforniaLaw.CIV.S1916_5

/-- Facts about a variable interest rate loan instrument. Source: CIV 1916.5. -/
structure Case where
  /-- Lender is a supervised financial organization (regulated bank, savings association, credit union, licensed lender, affiliate, Farm Credit institution, etc.). P01, P14 -/
  lenderIsSupervised : Bool := false
  /-- Lender is a nonprofit public corporation. P20 -/
  lenderIsNonprofitPublic : Bool := false
  /-- Instrument was executed on or after the effective date of this section. P19 -/
  executedAfterEffectiveDate : Bool := true
  /-- Purpose is to finance purchase or construction of real property with four or fewer residential units (or on which four or fewer are to be built). P09 -/
  financesSmallResidential : Bool := true
  /-- Loan is an unamortized construction loan with original term of two years or less. P10 -/
  unamortizedConstructionTwoYearsOrLess : Bool := false
  /-- Loan is for purchase or construction of improvements to existing residential dwellings. P10 -/
  forImprovementsToExisting : Bool := false
  /-- Special-relationship exception: rate is below market because of a special relationship, and the sole increase arises only from termination of that relationship or transfer of the property. P21 -/
  specialRelationshipLoan : Bool := false
  /-- The variable rate provision is set forth in the security document. P01 -/
  provisionInSecurityDoc : Bool := false
  /-- The variable rate provision is set forth in the evidence of debt. P01 -/
  provisionInEvidenceOfDebt : Bool := false
  /-- Any required increase/permitted increase from the standard's movement is matched by an identical decrease on opposite movement. P02 -/
  symmetricDecrease : Bool := false
  /-- Maximum number of rate changes the terms allow in any semiannual period. P03 -/
  maxChangesPerSemiannual : Nat := 0
  /-- Minimum months required to elapse between any two changes. P03 -/
  minMonthsBetweenChanges : Nat := 0
  /-- Maximum change allowed in any semiannual period, in basis points (1/100 percentage point). P04 -/
  maxChangePerSemiannualBp : Nat := 0
  /-- Maximum allowed rate above the rate for the first payment after closing, in basis points. P04 -/
  maxAboveInitialBp : Nat := 0
  /-- The terms allow a rate change during the first semiannual period. P05 -/
  changeAllowedInFirstSemiannual : Bool := false
  /-- Days after notice of an increase during which borrower may prepay without charge, in whole or part (0 if none). P06 -/
  prepayWindowDays : Nat := 0
  /-- Notice statement attached to both the security document and evidence of debt. P07 -/
  noticeAttachedToBoth : Bool := false
  /-- Notice size in points. P07 -/
  noticePointSize : Nat := 0
  /-- Notice is boldface. P07 -/
  noticeBoldface : Bool := false
  /-- Notice contains the exact required language "NOTICE TO BORROWER: THIS DOCUMENT CONTAINS PROVISIONS FOR A VARIABLE INTEREST RATE." P08 -/
  noticeExactLanguage : Bool := false
  deriving DecidableEq, Repr

/-- Whether this section applies to the instrument (scope in (b), (e), (f), (g), and lender not supervised). Does NOT say whether requirements are met. -/
/- (a) "...by a lender other than a supervised financial organization..."
   (b)(1) "applicable only to a mortgage contract, deed of trust, real estate sales contract, ... when its purpose is to finance the purchase or construction of real property containing four or fewer residential units..."
   (b)(2) "does not apply to unamortized construction loans with an original term of two years or less or to loans made for the purpose of the purchase or construction of improvements to existing residential dwellings."
   (e) "applicable only to instruments executed on and after the effective date"
   (f) "does not apply to nonprofit public corporations." (read as: lender is one; header field)
   (g) special relationship loans: "not intended to apply". -/
def sectionApplies (c : Case) : Bool :=
  !c.lenderIsSupervised && !c.lenderIsNonprofitPublic && c.executedAfterEffectiveDate
    && c.financesSmallResidential && !c.unamortizedConstructionTwoYearsOrLess
    && !c.forImprovementsToExisting && !c.specialRelationshipLoan

/-- Whether the instrument satisfies every requirement of (a)(1)-(6) and the placement requirement, ignoring whether the section applies. Does NOT say whether the section applies. -/
/- (a) "unless that provision is set forth in the security document, and in any evidence of debt ... and the document or documents contain the following provisions:"
   (1) identical decrease; (2) "shall not change more often than once during any semiannual period, and at least six months shall elapse between any two changes";
   (3) "shall not exceed one-fourth of 1 percent in any semiannual period, and shall not result in a rate more than 2.5 percentage points greater";
   (4) "shall not change during the first semiannual period";
   (5) "prepay ... without a prepayment charge within 90 days of notification" -- read as window of at least 90 days (see questions);
   (6) "at least 10-point boldface type" with the exact language, attached to both. -/
def meetsRequirements (c : Case) : Bool :=
  c.provisionInSecurityDoc && c.provisionInEvidenceOfDebt
    && c.symmetricDecrease
    && decide (c.maxChangesPerSemiannual ≤ 1)
    && decide (6 ≤ c.minMonthsBetweenChanges)
    && decide (c.maxChangePerSemiannualBp ≤ 25)
    && decide (c.maxAboveInitialBp ≤ 250)
    && !c.changeAllowedInFirstSemiannual
    && decide (90 ≤ c.prepayWindowDays)
    && c.noticeAttachedToBoth && decide (10 ≤ c.noticePointSize)
    && c.noticeBoldface && c.noticeExactLanguage

def goodCase : Case :=
  { provisionInSecurityDoc := true, provisionInEvidenceOfDebt := true,
    symmetricDecrease := true, maxChangesPerSemiannual := 1,
    minMonthsBetweenChanges := 6, maxChangePerSemiannualBp := 25,
    maxAboveInitialBp := 250, changeAllowedInFirstSemiannual := false,
    prepayWindowDays := 90, noticeAttachedToBoth := true, noticePointSize := 10,
    noticeBoldface := true, noticeExactLanguage := true }

#guard sectionApplies {} == true
#guard sectionApplies { lenderIsSupervised := true } == false
#guard sectionApplies { lenderIsNonprofitPublic := true } == false
#guard sectionApplies { executedAfterEffectiveDate := false } == false
#guard sectionApplies { financesSmallResidential := false } == false
#guard sectionApplies { forImprovementsToExisting := true } == false
#guard sectionApplies { unamortizedConstructionTwoYearsOrLess := true } == false
#guard meetsRequirements goodCase == true
#guard meetsRequirements {} == false
#guard meetsRequirements { goodCase with prepayWindowDays := 89 } == false
#guard meetsRequirements { goodCase with prepayWindowDays := 91 } == true
#guard meetsRequirements { goodCase with maxChangePerSemiannualBp := 26 } == false
#guard meetsRequirements { goodCase with maxAboveInitialBp := 251 } == false
#guard meetsRequirements { goodCase with minMonthsBetweenChanges := 5 } == false
#guard meetsRequirements { goodCase with noticePointSize := 9 } == false
#guard meetsRequirements { goodCase with changeAllowedInFirstSemiannual := true } == false
#guard meetsRequirements { goodCase with maxChangesPerSemiannual := 2 } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- plain covered loan (P01 P09 P19): unsupervised lender, small residential, executed after effective date
#guard (sectionApplies {} == true)

-- supervised lender (P01 P14): lender other than supervised financial organization only
#guard (sectionApplies {lenderIsSupervised := true} == false)

-- nonprofit public corporation (P20): does not apply to nonprofit public corporations
#guard (sectionApplies {lenderIsNonprofitPublic := true} == false)

-- executed before effective date (P19): only instruments executed on and after effective date
#guard (sectionApplies {executedAfterEffectiveDate := false} == false)

-- more than four units (P09): only four or fewer residential units
#guard (sectionApplies {financesSmallResidential := false} == false)

-- short unamortized construction loan (P10): excluded
#guard (sectionApplies {unamortizedConstructionTwoYearsOrLess := true} == false)

-- improvements to existing dwelling (P10): excluded
#guard (sectionApplies {forImprovementsToExisting := true} == false)

-- special relationship loan (P21): not intended to apply
#guard (sectionApplies {specialRelationshipLoan := true} == false)

-- all requirements at limits (P01 P02 P03 P04 P05 P06 P07 P08): once per semiannual, 6 months, 0.25%, 2.5 points, 90 days, 10-point bold
#guard (meetsRequirements {provisionInSecurityDoc := true, provisionInEvidenceOfDebt := true, symmetricDecrease := true, maxChangesPerSemiannual := 1, minMonthsBetweenChanges := 6, maxChangePerSemiannualBp := 25, maxAboveInitialBp := 250, prepayWindowDays := 90, noticeAttachedToBoth := true, noticePointSize := 10, noticeBoldface := true, noticeExactLanguage := true} == true)

-- two changes per semiannual period (P03): not more than once per semiannual period
#guard (meetsRequirements {provisionInSecurityDoc := true, provisionInEvidenceOfDebt := true, symmetricDecrease := true, maxChangesPerSemiannual := 2, minMonthsBetweenChanges := 6, maxChangePerSemiannualBp := 25, maxAboveInitialBp := 250, prepayWindowDays := 90, noticeAttachedToBoth := true, noticePointSize := 10, noticeBoldface := true, noticeExactLanguage := true} == false)

-- five months between changes (P03): at least six months between changes
#guard (meetsRequirements {provisionInSecurityDoc := true, provisionInEvidenceOfDebt := true, symmetricDecrease := true, maxChangesPerSemiannual := 1, minMonthsBetweenChanges := 5, maxChangePerSemiannualBp := 25, maxAboveInitialBp := 250, prepayWindowDays := 90, noticeAttachedToBoth := true, noticePointSize := 10, noticeBoldface := true, noticeExactLanguage := true} == false)

-- seven months between changes (P03): more than six months is fine
#guard (meetsRequirements {provisionInSecurityDoc := true, provisionInEvidenceOfDebt := true, symmetricDecrease := true, maxChangesPerSemiannual := 1, minMonthsBetweenChanges := 7, maxChangePerSemiannualBp := 25, maxAboveInitialBp := 250, prepayWindowDays := 90, noticeAttachedToBoth := true, noticePointSize := 10, noticeBoldface := true, noticeExactLanguage := true} == true)

-- 26 bp per semiannual (P04): exceeds one-fourth of 1 percent
#guard (meetsRequirements {provisionInSecurityDoc := true, provisionInEvidenceOfDebt := true, symmetricDecrease := true, maxChangesPerSemiannual := 1, minMonthsBetweenChanges := 6, maxChangePerSemiannualBp := 26, maxAboveInitialBp := 250, prepayWindowDays := 90, noticeAttachedToBoth := true, noticePointSize := 10, noticeBoldface := true, noticeExactLanguage := true} == false)

-- 24 bp per semiannual (P04): within limit
#guard (meetsRequirements {provisionInSecurityDoc := true, provisionInEvidenceOfDebt := true, symmetricDecrease := true, maxChangesPerSemiannual := 1, minMonthsBetweenChanges := 6, maxChangePerSemiannualBp := 24, maxAboveInitialBp := 250, prepayWindowDays := 90, noticeAttachedToBoth := true, noticePointSize := 10, noticeBoldface := true, noticeExactLanguage := true} == true)

-- 251 bp above initial (P04): more than 2.5 points above initial
#guard (meetsRequirements {provisionInSecurityDoc := true, provisionInEvidenceOfDebt := true, symmetricDecrease := true, maxChangesPerSemiannual := 1, minMonthsBetweenChanges := 6, maxChangePerSemiannualBp := 25, maxAboveInitialBp := 251, prepayWindowDays := 90, noticeAttachedToBoth := true, noticePointSize := 10, noticeBoldface := true, noticeExactLanguage := true} == false)

-- 249 bp above initial (P04): within cap
#guard (meetsRequirements {provisionInSecurityDoc := true, provisionInEvidenceOfDebt := true, symmetricDecrease := true, maxChangesPerSemiannual := 1, minMonthsBetweenChanges := 6, maxChangePerSemiannualBp := 25, maxAboveInitialBp := 249, prepayWindowDays := 90, noticeAttachedToBoth := true, noticePointSize := 10, noticeBoldface := true, noticeExactLanguage := true} == true)

-- change in first semiannual period (P05): no change in first semiannual period
#guard (meetsRequirements {provisionInSecurityDoc := true, provisionInEvidenceOfDebt := true, symmetricDecrease := true, maxChangesPerSemiannual := 1, minMonthsBetweenChanges := 6, maxChangePerSemiannualBp := 25, maxAboveInitialBp := 250, changeAllowedInFirstSemiannual := true, prepayWindowDays := 90, noticeAttachedToBoth := true, noticePointSize := 10, noticeBoldface := true, noticeExactLanguage := true} == false)

-- 89-day prepay window (P06): must allow prepayment within 90 days
#guard (meetsRequirements {provisionInSecurityDoc := true, provisionInEvidenceOfDebt := true, symmetricDecrease := true, maxChangesPerSemiannual := 1, minMonthsBetweenChanges := 6, maxChangePerSemiannualBp := 25, maxAboveInitialBp := 250, prepayWindowDays := 89, noticeAttachedToBoth := true, noticePointSize := 10, noticeBoldface := true, noticeExactLanguage := true} == false)

-- 91-day prepay window (P06): longer window covers the 90 days
#guard (meetsRequirements {provisionInSecurityDoc := true, provisionInEvidenceOfDebt := true, symmetricDecrease := true, maxChangesPerSemiannual := 1, minMonthsBetweenChanges := 6, maxChangePerSemiannualBp := 25, maxAboveInitialBp := 250, prepayWindowDays := 91, noticeAttachedToBoth := true, noticePointSize := 10, noticeBoldface := true, noticeExactLanguage := true} == true)

-- 9-point notice (P07): at least 10-point
#guard (meetsRequirements {provisionInSecurityDoc := true, provisionInEvidenceOfDebt := true, symmetricDecrease := true, maxChangesPerSemiannual := 1, minMonthsBetweenChanges := 6, maxChangePerSemiannualBp := 25, maxAboveInitialBp := 250, prepayWindowDays := 90, noticeAttachedToBoth := true, noticePointSize := 9, noticeBoldface := true, noticeExactLanguage := true} == false)

-- 11-point notice not bold (P07): must be boldface
#guard (meetsRequirements {provisionInSecurityDoc := true, provisionInEvidenceOfDebt := true, symmetricDecrease := true, maxChangesPerSemiannual := 1, minMonthsBetweenChanges := 6, maxChangePerSemiannualBp := 25, maxAboveInitialBp := 250, prepayWindowDays := 90, noticeAttachedToBoth := true, noticePointSize := 11, noticeBoldface := false, noticeExactLanguage := true} == false)

-- no symmetric decrease (P02): identical decrease required
#guard (meetsRequirements {provisionInSecurityDoc := true, provisionInEvidenceOfDebt := true, symmetricDecrease := false, maxChangesPerSemiannual := 1, minMonthsBetweenChanges := 6, maxChangePerSemiannualBp := 25, maxAboveInitialBp := 250, prepayWindowDays := 90, noticeAttachedToBoth := true, noticePointSize := 10, noticeBoldface := true, noticeExactLanguage := true} == false)

-- provision missing from note (P01): provision must be in security document and evidence of debt
#guard (meetsRequirements {provisionInSecurityDoc := true, provisionInEvidenceOfDebt := false, symmetricDecrease := true, maxChangesPerSemiannual := 1, minMonthsBetweenChanges := 6, maxChangePerSemiannualBp := 25, maxAboveInitialBp := 250, prepayWindowDays := 90, noticeAttachedToBoth := true, noticePointSize := 10, noticeBoldface := true, noticeExactLanguage := true} == false)

-- notice wording wrong (P08): required language
#guard (meetsRequirements {provisionInSecurityDoc := true, provisionInEvidenceOfDebt := true, symmetricDecrease := true, maxChangesPerSemiannual := 1, minMonthsBetweenChanges := 6, maxChangePerSemiannualBp := 25, maxAboveInitialBp := 250, prepayWindowDays := 90, noticeAttachedToBoth := true, noticePointSize := 10, noticeBoldface := true, noticeExactLanguage := false} == false)

end CaliforniaLaw.CIV.S1916_5
