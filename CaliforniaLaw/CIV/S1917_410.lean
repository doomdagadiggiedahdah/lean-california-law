/-!
# Civil Code § 1917.410

Status: **passed**

## The law

Stats. 1984, Ch. 1701, Sec. 1. In force from between 1984-01-01 and 1986-01-01 (exact day not in files).

**P01** The borrower, at any time for the purpose of facilitating a sale of the property or prepaying or refinancing the loan, may request the lender to stipulate the minimum amount which the lender considers to be the fair market value of the property for the purposes of this chapter.

**P02** The lender shall advise the borrower within 10 working days of the receipt of such request of the lender’s estimate of the minimum fair market value.

**P03** The estimate shall remain effective for purposes of this section for 90 days.

**P04** For the purposes of this section and Section 1917.411, a sale of the property shall be deemed to have occurred within the 90-day period if there is a
valid contract entered by an offer and acceptance within the 90-day period for the sale of the property.

**P05** The lender’s stipulation shall remain effective for an additional 60 days following execution of the sale contract to permit completion of the sale and close of escrow.

**P06** The lender shall not be liable to the borrower or any other party on account of damages alleged as a result of providing the stipulation or estimate required by this section if such stipulation or estimate is made in good faith.

**P07** Evidence of lack of good faith shall include, but not be limited to, a showing that the lender has willfully or repeatedly overrepresented the fair market value of other properties in similar situations, applying equitable principles to those determinations.

**P08** The lender shall be conclusively presumed to have acted in good faith and no action may be brought or maintained against a lender which arises out of the provision by the lender of such stipulation or estimate, if the
lender relied upon an appraisal of an independent appraiser approved by the Federal National Mortgage Association.
-/

/-!
## Choices made where the text is open

- P05 "additional 60 days following execution of the sale contract": is the end date 60 days after the contract day (as the header states, so an early contract can make the end earlier than day 90), or 90 days plus 60? Modelled as 60 days after the contract day instead of the 90-day end.
- Is a contract on exactly day estimateDay + 90 "within the 90-day period"? Modelled as yes.
- P07 says evidence of lack of good faith "shall include, but not be limited to" overrepresentation; other evidence is for a court. Modelled: overrepresentation defeats good faith.
- Working days (P02): which days are non-working is not defined; the header uses working-day numbers, so the deadline is receipt + 10.
- Whether the lender is protected when no request was made is not addressed; requestMade is not used.
- A sale contract made exactly 90 days after the estimate day: the section doesn't say whether the 90-day period counts the estimate day itself, so it's unclear whether that day falls "within the 90-day period".
- A sale contract made early in the period, so that contract day + 60 comes before estimate day + 90: P05 calls the 60 days "additional", so the stipulation might run to the later of the two dates rather than only to contract + 60.
- Good faith is claimed but there is evidence of willful or repeated overrepresentation (P07): P07 makes that only "evidence" of lack of good faith, so the outcome without a FNMA appraisal is not fixed.
- A sale contract dated before the estimate day.
-/

/-!
## Points a checker marked as unclear or missing

- '90 days' is counted as estimateDay + 90 inclusive, and a contract on that last day counts as within the period.
- P03 talks about the 'estimate' and P05 about the 'stipulation'. The code treats them as one instrument.
- P03/P04 '90 days' - the code treats estimateDay+90 as the last day inside the period (day 0 = estimate day). Whether the period ends on day 89 or day 90 is an off-by-one choice the text does not settle.
- P05 'additional 60 days following execution of the sale contract' - the code takes the later of the 90-day end and contract day + 60. 'Additional' could also be read as 60 days added after the 90-day end; the code's reading is fair.
- willfullyOrRepeatedlyOverrepresented is only evidence (P07), so the code leaves the good-faith decision to madeInGoodFaith. That is consistent with 'evidence of'.
-/

namespace CaliforniaLaw.CIV.S1917_410

/-- One borrower request for a lender's minimum fair market value estimate (CIV 1917.410). Days are counted as consecutive calendar day numbers unless stated. -/
structure Case where
  /-- The borrower asked the lender to stipulate the minimum fair market value, to facilitate a sale or to prepay or refinance (P01). -/
  requestMade : Bool := false
  /-- Working-day number on which the lender received the request (P02). -/
  requestReceivedWorkingDay : Nat := 0
  /-- Calendar day number on which the lender gave its estimate/stipulation (P03). -/
  estimateDay : Nat := 0
  /-- Calendar day number on which a valid sale contract (offer and acceptance) was formed, if any (P04, P05). -/
  saleContractDay : Option Nat := none
  /-- The lender made the stipulation or estimate in good faith (P06). -/
  madeInGoodFaith : Bool := true
  /-- Lender willfully or repeatedly overrepresented fair market value of other similar properties (evidence of lack of good faith) (P07). -/
  willfullyOrRepeatedlyOverrepresented : Bool := false
  /-- The lender relied on an appraisal by an independent appraiser approved by the Federal National Mortgage Association (P08). -/
  reliedOnFnmaApprovedAppraisal : Bool := false
  deriving DecidableEq, Repr

/-- Last working-day number by which the lender must advise the borrower of its estimate: 10 working days after receipt (P02). -/
-- P02: "The lender shall advise the borrower within 10 working days of the receipt of such request of the lender's estimate of the minimum fair market value."
def adviseDeadlineWorkingDay (c : Case) : Nat :=
  c.requestReceivedWorkingDay + 10

/-- Last calendar day number on which the stipulation remains effective: 90 days after estimateDay; if a valid sale contract was formed within that 90 days, 60 days after the contract day instead (P03, P04, P05). Does NOT cover the effect on other sections. -/
-- P03: "The estimate shall remain effective for purposes of this section for 90 days."
-- P04: "a sale of the property shall be deemed to have occurred within the 90-day period if there is a valid contract entered by an offer and acceptance within the 90-day period"
-- P05: "The lender's stipulation shall remain effective for an additional 60 days following execution of the sale contract"
-- Reading: the 90 days always run; a contract formed within them gives an "additional" period, so the end is the later of day 90 and contract day + 60.
def effectiveThroughDay (c : Case) : Nat :=
  match c.saleContractDay with
  | some d =>
      if c.estimateDay ≤ d ∧ d ≤ c.estimateDay + 90 then max (c.estimateDay + 90) (d + 60)
      else c.estimateDay + 90
  | none => c.estimateDay + 90

/-- Whether the lender is shielded from liability/suit over giving the estimate: either conclusively presumed good faith (FNMA appraisal reliance, no action may be brought) or not liable because made in good faith (P06, P07, P08). -/
-- P06: "The lender shall not be liable ... if such stipulation or estimate is made in good faith."
-- P07: "Evidence of lack of good faith shall include ... that the lender has willfully or repeatedly overrepresented the fair market value of other properties"
-- P08: "The lender shall be conclusively presumed to have acted in good faith and no action may be brought ... if the lender relied upon an appraisal of an independent appraiser approved by the Federal National Mortgage Association."
-- Reading: P07 overrepresentation is only evidence of lack of good faith; the fact madeInGoodFaith decides P06.
def lenderProtectedFromLiability (c : Case) : Bool :=
  c.reliedOnFnmaApprovedAppraisal || c.madeInGoodFaith

#guard adviseDeadlineWorkingDay { requestReceivedWorkingDay := 5 } == 15
#guard adviseDeadlineWorkingDay {} == 10
#guard effectiveThroughDay { estimateDay := 100 } == 190
#guard effectiveThroughDay { estimateDay := 100, saleContractDay := some 110 } == 190
#guard effectiveThroughDay { estimateDay := 100, saleContractDay := some 120 } == 190
#guard effectiveThroughDay { estimateDay := 100, saleContractDay := some 130 } == 190
#guard effectiveThroughDay { estimateDay := 100, saleContractDay := some 131 } == 191
#guard effectiveThroughDay { estimateDay := 100, saleContractDay := some 190 } == 250
#guard effectiveThroughDay { estimateDay := 100, saleContractDay := some 191 } == 190
#guard effectiveThroughDay { estimateDay := 100, saleContractDay := some 100 } == 190
#guard effectiveThroughDay { estimateDay := 100, saleContractDay := some 99 } == 190
#guard lenderProtectedFromLiability {} == true
#guard lenderProtectedFromLiability { madeInGoodFaith := false } == false
#guard lenderProtectedFromLiability { madeInGoodFaith := false, reliedOnFnmaApprovedAppraisal := true } == true
#guard lenderProtectedFromLiability { willfullyOrRepeatedlyOverrepresented := true } == true
#guard lenderProtectedFromLiability { willfullyOrRepeatedlyOverrepresented := true, madeInGoodFaith := false } == false
#guard lenderProtectedFromLiability { willfullyOrRepeatedlyOverrepresented := true, reliedOnFnmaApprovedAppraisal := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- advise deadline, received working day 5 (P02): within 10 working days of receipt: 5 + 10 = 15
#guard (adviseDeadlineWorkingDay {requestMade := true, requestReceivedWorkingDay := 5} == 15)

-- advise deadline, received working day 0 (P02): 0 + 10 = 10
#guard (adviseDeadlineWorkingDay {requestMade := true, requestReceivedWorkingDay := 0} == 10)

-- advise deadline, received working day 23 (P02): 23 + 10 = 33
#guard (adviseDeadlineWorkingDay {requestMade := true, requestReceivedWorkingDay := 23} == 33)

-- no sale contract, estimate day 10 (P03): estimate effective 90 days: 10 + 90 = 100
#guard (effectiveThroughDay {requestMade := true, estimateDay := 10} == 100)

-- no sale contract, estimate day 0 (P03): 0 + 90 = 90
#guard (effectiveThroughDay {requestMade := true, estimateDay := 0} == 90)

-- contract on day 50 of estimate from day 10 (P03 P04 P05): contract within 90 days; effective 60 more days after contract: 50 + 60 = 110
#guard (effectiveThroughDay {requestMade := true, estimateDay := 10, saleContractDay := some 50} == 110)

-- contract one day before end of 90-day period (P03 P04 P05): day 99 is inside the 90-day period on any counting; 99 + 60 = 159
#guard (effectiveThroughDay {requestMade := true, estimateDay := 10, saleContractDay := some 99} == 159)

-- contract one day after the 90-day period (P03 P04): contract outside the 90 days gives no extension; 10 + 90 = 100
#guard (effectiveThroughDay {requestMade := true, estimateDay := 10, saleContractDay := some 101} == 100)

-- contract long after the period (P03 P04): no extension; 100
#guard (effectiveThroughDay {requestMade := true, estimateDay := 10, saleContractDay := some 200} == 100)

-- contract on day 30 after estimate (P03 P04 P05): 40 + 60 = 100, same as the 90-day end 10 + 90 = 100
#guard (effectiveThroughDay {requestMade := true, estimateDay := 10, saleContractDay := some 40} == 100)

-- good faith estimate (P06): not liable if made in good faith
#guard (lenderProtectedFromLiability {requestMade := true, madeInGoodFaith := true} == true)

-- bad faith, no FNMA appraisal (P06 P08): neither shield applies
#guard (lenderProtectedFromLiability {requestMade := true, madeInGoodFaith := false} == false)

-- bad faith but relied on FNMA-approved appraisal (P08): conclusively presumed good faith, no action may be brought
#guard (lenderProtectedFromLiability {requestMade := true, madeInGoodFaith := false, reliedOnFnmaApprovedAppraisal := true} == true)

-- overrepresented elsewhere but FNMA appraisal (P07 P08): conclusive presumption overrides evidence of lack of good faith
#guard (lenderProtectedFromLiability {requestMade := true, madeInGoodFaith := false, willfullyOrRepeatedlyOverrepresented := true, reliedOnFnmaApprovedAppraisal := true} == true)

-- overrepresented, bad faith, no FNMA (P06 P07): not in good faith and no FNMA appraisal
#guard (lenderProtectedFromLiability {requestMade := true, madeInGoodFaith := false, willfullyOrRepeatedlyOverrepresented := true} == false)

-- good faith and FNMA appraisal (P06 P08): both shields apply
#guard (lenderProtectedFromLiability {requestMade := true, madeInGoodFaith := true, reliedOnFnmaApprovedAppraisal := true} == true)

-- audit 1 case 0 (whole section): P03 alone keeps the estimate effective for 90 days, through day 190. P05 grants an 'additional' period to help a sale close; it does not shorten the 90 days. So the estimate is effective through at least day 190.
#guard (decide (190 ≤ effectiveThroughDay { estimateDay := 100, saleContractDay := some 110 }))

-- audit 1 case 1 (whole section): Past overrepresentation is only 'evidence of lack of good faith', not a conclusive finding. Here the fact given is that the estimate was made in good faith, so the P06 shield applies.
#guard (lenderProtectedFromLiability { madeInGoodFaith := true, willfullyOrRepeatedlyOverrepresented := true } == true)

end CaliforniaLaw.CIV.S1917_410
