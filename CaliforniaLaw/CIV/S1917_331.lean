/-!
# Civil Code § 1917.331

Status: **passed**

## The law

Stats. 1988, Ch. 1406, Sec. 3. In force from between 1988-01-01 and 1990-01-01 (exact day not in files).

**P01** (a) A shared appreciation loan for seniors shall include all of the following:

**P02** (1) The term of the loan shall be for an open-ended term, terminating upon the occurrence of a maturity event, or the failure of the borrower to meet the terms of a deed of trust granted by the borrower to the lender which are normally and customarily used by mortgage lenders in this state for loans secured by residential real property.

**P03** However, if the maturity event is either cessation of occupancy of the property by the borrower or death of the borrower, the term shall be extended
until the earlier of the sale or refinancing of the property or 12 months after the occurrence of the maturity event.

**P04** (2) An initial advance, if desired by the borrower.

**P05** (3) Monthly annuity payments which shall continue until the occurrence of a maturity event, or earlier termination in accordance with paragraph (1).

**P06** (4) Interest on (2) and (3), calculated no more often than monthly at the stated interest rate.

**P07** (5) Actual contingent interest.

**P08** (6) Interest on paragraphs (2) to (5), inclusive, compounded no more often than monthly, from the date of a maturity event until the loan is repaid in full.

**P09** (b) The loan shall be
secured by a deed of trust on the real property financed.

**P10** (c) The aggregate amount of any fee charged to the borrower by the lender for processing an application, preparing any necessary documents, obtaining a credit report, or any other costs incurred by the lender in connection with originating a shared appreciation loan for seniors shall not exceed five hundred dollars ($500).

**P11** No prepaid interest shall be charged to the borrower.
-/

/-!
## Choices made where the text is open

- "shall not exceed $500": I allow exactly $500 (50000 cents). Please confirm.
- P10 "any other costs incurred by the lender": whether third-party costs passed through to the borrower count toward the cap is unclear; I count whatever the header gives as originationFeesCents.
- P03: the extension lasts until the EARLIER of sale/refinancing or 12 months, so 12 months is the maximum; the header has no sale or refinancing date, so the actual end date cannot be computed.
- Header may be missing facts: date of sale or refinancing, and whether the borrower failed deed-of-trust terms (a P02 maturity trigger).
- Header fields openEndedTerm, monthlyAnnuity, securedByDeedOfTrust have no signature function, so P01, P02, P04, P05 and P09 are marked out.
- Whether a maturity event of "other" kind (e.g. default) gets any extension: the text gives none; I return none.
- Whether third-party costs passed through to the borrower (e.g. appraisal, title) count toward the $500 aggregate under "any other costs incurred by the lender"; not tested.
- Whether a cessation of occupancy caused by the borrower's death counts as one or two events for extension purposes; not tested.
-/

/-!
## Points a checker marked as unclear or missing

- P03 extends the term until the EARLIER of sale/refinancing or 12 months after the event. The code returns only the 12-month maximum and has no sale or refinancing date, so the actual end of an extension that is cut short by a sale cannot be computed.
- Default on the deed-of-trust terms (P02) as a way the term ends, and the requirement that annuity payments stop at such an earlier termination (P05), are not modelled. Neither are P04, P06, P07 or P08 (the optional advance, the monthly-or-less interest calculation and compounding, and contingent interest).
-/

namespace CaliforniaLaw.CIV.S1917_331

/-- What ended the loan's term. -/
inductive MaturityEvent where
  /-- Borrower ceased to occupy the property. -/
  | cessationOfOccupancy
  /-- Borrower died. -/
  | death
  /-- Any other maturity event. -/
  | other
  /-- No maturity event has occurred. -/
  | none
  deriving DecidableEq, Repr

/-- A shared appreciation loan for seniors. -/
structure Case where
  /-- Maturity event that occurred (P02-P03). -/
  maturityEvent : MaturityEvent := MaturityEvent.none
  /-- Total fees in cents charged to the borrower by the lender for application processing, document preparation, credit report or other origination costs (P10). -/
  originationFeesCents : Nat := 0
  /-- Prepaid interest in cents charged to the borrower (P10). -/
  prepaidInterestCents : Nat := 0
  /-- True if the loan is secured by a deed of trust on the real property financed (P09). -/
  securedByDeedOfTrust : Bool := true
  /-- True if the loan term is open-ended (P02). -/
  openEndedTerm : Bool := true
  /-- True if the loan provides monthly annuity payments until a maturity event (P05). -/
  monthlyAnnuity : Bool := true
  deriving DecidableEq, Repr

/-- Largest total origination fee in cents the lender may charge (P10). Does NOT cover prepaid interest. -/
-- "The aggregate amount of any fee charged to the borrower by the lender for processing an
-- application, preparing any necessary documents, obtaining a credit report, or any other costs
-- incurred by the lender in connection with originating a shared appreciation loan for seniors
-- shall not exceed five hundred dollars ($500)." $500 = 50000 cents; exactly $500 is allowed.
def maxOriginationFeesCents (c : Case) : Nat :=
  50000

/-- Maximum months the term is extended after the maturity event when the event is cessation of occupancy or death (until the earlier of sale or refinancing, or 12 months after) (P03). None when the maturity event is something else or none has occurred. -/
-- "if the maturity event is either cessation of occupancy of the property by the borrower or death
-- of the borrower, the term shall be extended until the earlier of the sale or refinancing of the
-- property or 12 months after the occurrence of the maturity event."
-- The most the extension can last is 12 months.
def maxTermExtensionMonths (c : Case) : Option Nat :=
  match c.maturityEvent with
  | MaturityEvent.cessationOfOccupancy => some 12
  | MaturityEvent.death => some 12
  | MaturityEvent.other => none
  | MaturityEvent.none => none

/-- Whether the loan meets the fee limits of subdivision (c): total fees within the cap and no prepaid interest. True means compliant. Does NOT cover other requirements. -/
-- "shall not exceed five hundred dollars ($500). No prepaid interest shall be charged to the
-- borrower."  Both conditions must hold.
def feesCompliant (c : Case) : Bool :=
  decide (c.originationFeesCents ≤ maxOriginationFeesCents c) && decide (c.prepaidInterestCents = 0)

#guard maxOriginationFeesCents {} = 50000
#guard maxTermExtensionMonths { maturityEvent := MaturityEvent.death } = some 12
#guard maxTermExtensionMonths { maturityEvent := MaturityEvent.cessationOfOccupancy } = some 12
#guard maxTermExtensionMonths { maturityEvent := MaturityEvent.other } = none
#guard maxTermExtensionMonths {} = none
#guard feesCompliant {} = true
#guard feesCompliant { originationFeesCents := 50000 } = true
#guard feesCompliant { originationFeesCents := 50001 } = false
#guard feesCompliant { originationFeesCents := 49999 } = true
#guard feesCompliant { prepaidInterestCents := 1 } = false
#guard feesCompliant { originationFeesCents := 50000, prepaidInterestCents := 1 } = false
#guard feesCompliant { originationFeesCents := 0, prepaidInterestCents := 0 } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- fee cap $500 (P10): aggregate fees shall not exceed $500
#guard (maxOriginationFeesCents {} == 50000)

-- fee cap unaffected by maturity event or prepaid interest (P10): cap is fixed
#guard (maxOriginationFeesCents {maturityEvent := MaturityEvent.death, prepaidInterestCents := 100, originationFeesCents := 90000} == 50000)

-- fees exactly $500 compliant (P10): not exceed means equal is allowed
#guard (feesCompliant {originationFeesCents := 50000} == true)

-- fees $499.99 compliant (P10): under cap
#guard (feesCompliant {originationFeesCents := 49999} == true)

-- fees $500.01 not compliant (P10): exceeds cap
#guard (feesCompliant {originationFeesCents := 50001} == false)

-- no fees compliant (P10 P11): zero fees and no prepaid interest
#guard (feesCompliant {} == true)

-- prepaid interest 1 cent not compliant (P11): no prepaid interest shall be charged
#guard (feesCompliant {prepaidInterestCents := 1} == false)

-- fees at cap plus prepaid interest (P10 P11): prepaid interest is barred even when fees are within cap
#guard (feesCompliant {originationFeesCents := 50000, prepaidInterestCents := 1} == false)

-- fees over cap and prepaid interest (P10 P11): both limits broken
#guard (feesCompliant {originationFeesCents := 50001, prepaidInterestCents := 500} == false)

-- fees compliant regardless of other requirements (P10): function covers only subdivision (c)
#guard (feesCompliant {originationFeesCents := 30000, securedByDeedOfTrust := false, openEndedTerm := false, monthlyAnnuity := false} == true)

-- extension after death 12 months (P03): term extended up to 12 months after death
#guard (maxTermExtensionMonths {maturityEvent := MaturityEvent.death} == some 12)

-- extension after cessation of occupancy 12 months (P03): term extended up to 12 months after cessation of occupancy
#guard (maxTermExtensionMonths {maturityEvent := MaturityEvent.cessationOfOccupancy} == some 12)

-- no extension for other maturity event (P02 P03): extension only for cessation of occupancy or death
#guard (maxTermExtensionMonths {maturityEvent := MaturityEvent.other} == (none : Option Nat))

-- no extension when no maturity event (P03): no maturity event has occurred
#guard (maxTermExtensionMonths {} == (none : Option Nat))

-- extension unaffected by fees (P03): extension depends only on maturity event
#guard (maxTermExtensionMonths {maturityEvent := MaturityEvent.death, originationFeesCents := 90000, prepaidInterestCents := 10} == some 12)

end CaliforniaLaw.CIV.S1917_331
