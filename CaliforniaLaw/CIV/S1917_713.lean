/-!
# Civil Code § 1917.713

Status: **passed**

## The law

Stats. 1984, Ch. 1701, Sec. 1. In force from between 1984-01-01 and 1986-01-01 (exact day not in files).

**P01** Each lender making a shared appreciation loan for seniors shall additionally furnish to the prospective borrower, prior to consummation of the loan, a statement containing the following information:

**P02** IMPORTANT INFORMATION ABOUT YOUR SHARED APPRECIATION LOAN FOR SENIORS
You are being offered a shared appreciation loan.

**P03** Before you decide to accept this loan, read this statement, which is designed to provide important information you should consider.
1.

**P04** Prevailing interest rate: __%.
2.

**P05** Stated interest rate on this loan: __%.
3.

**P06** Projected contingent interest: __%.
4.

**P07** Initial amount of this loan: $__.
5.

**P08** Amount of the monthly annuity payments you will receive: $__.
6.

**P09** Projected term of this loan: __ years.
7.

**P10** Projected total loan obligation you will have to pay, assuming the loan continues to the end of the “borrower’s” life expectancy: $__.
-/

/-!
## Choices made where the text is open

- Must the statement use the exact wording of the heading and items, or is a statement with the same content enough? I followed the header: a single flag per element.
- Does "additionally furnish" mean in addition to other required disclosures only, with no separate duty here? I assumed no extra condition.
- The text gives no consequence for non-compliance; only the duty is modelled.
-/

/-!
## Points a checker marked as unclear or missing

- Case does not record whether the statement went to the prospective borrower (as opposed to someone else). statementFurnished is read as furnished to the borrower, per its docstring.
- the model cannot tell whether the figures are accurate or filled in (the blanks). Only the presence of each item is checked.
-/

namespace CaliforniaLaw.CIV.S1917_713

/-- A lender and the statement it gave a prospective borrower (P01). -/
structure Case where
  /-- The loan is a shared appreciation loan for seniors made by the lender (P01). -/
  isSharedAppreciationLoanForSeniors : Bool := true
  /-- The lender furnished a statement to the prospective borrower (P01). -/
  statementFurnished : Bool := false
  /-- It was furnished before the loan was consummated (P01). -/
  furnishedBeforeConsummation : Bool := false
  /-- Statement carries the heading and introductory text: "IMPORTANT INFORMATION ABOUT YOUR SHARED APPRECIATION LOAN FOR SENIORS", that a shared appreciation loan is offered, and to read the statement before deciding (P02, P03). -/
  hasHeadingAndIntro : Bool := false
  /-- Item 1: prevailing interest rate stated (P04). -/
  hasPrevailingRate : Bool := false
  /-- Item 2: stated interest rate on this loan (P05). -/
  hasStatedRate : Bool := false
  /-- Item 3: projected contingent interest (P06). -/
  hasProjectedContingentInterest : Bool := false
  /-- Item 4: initial amount of the loan (P07). -/
  hasInitialAmount : Bool := false
  /-- Item 5: amount of the monthly annuity payments the borrower will receive (P08). -/
  hasMonthlyAnnuity : Bool := false
  /-- Item 6: projected term of the loan in years (P09). -/
  hasProjectedTerm : Bool := false
  /-- Item 7: projected total loan obligation, assuming the loan continues to the end of the borrower's life expectancy (P10). -/
  hasProjectedTotalObligation : Bool := false
  deriving DecidableEq, Repr

/-- True if the lender met the duty to furnish the statement: it is a covered loan, a statement with the heading/intro and all seven items was furnished before consummation (P01-P10). If the loan is not covered, true (no duty). Does NOT cover accuracy of the figures or remedies. -/
-- "Each lender making a shared appreciation loan for seniors shall additionally furnish to the prospective borrower, prior to consummation of the loan, a statement containing the following information:" followed by the heading, intro, and items 1-7.
-- Reading: the heading/intro and all seven items are required.
def lenderComplied (c : Case) : Bool :=
  if c.isSharedAppreciationLoanForSeniors then
    c.statementFurnished && c.furnishedBeforeConsummation && c.hasHeadingAndIntro
      && c.hasPrevailingRate && c.hasStatedRate && c.hasProjectedContingentInterest
      && c.hasInitialAmount && c.hasMonthlyAnnuity && c.hasProjectedTerm
      && c.hasProjectedTotalObligation
  else true

def fullCase : Case :=
  { statementFurnished := true, furnishedBeforeConsummation := true, hasHeadingAndIntro := true,
    hasPrevailingRate := true, hasStatedRate := true, hasProjectedContingentInterest := true,
    hasInitialAmount := true, hasMonthlyAnnuity := true, hasProjectedTerm := true,
    hasProjectedTotalObligation := true }

#guard lenderComplied fullCase == true
#guard lenderComplied {} == false
#guard lenderComplied { isSharedAppreciationLoanForSeniors := false } == true
#guard lenderComplied { fullCase with furnishedBeforeConsummation := false } == false
#guard lenderComplied { fullCase with statementFurnished := false } == false
#guard lenderComplied { fullCase with hasHeadingAndIntro := false } == false
#guard lenderComplied { fullCase with hasPrevailingRate := false } == false
#guard lenderComplied { fullCase with hasStatedRate := false } == false
#guard lenderComplied { fullCase with hasProjectedContingentInterest := false } == false
#guard lenderComplied { fullCase with hasInitialAmount := false } == false
#guard lenderComplied { fullCase with hasMonthlyAnnuity := false } == false
#guard lenderComplied { fullCase with hasProjectedTerm := false } == false
#guard lenderComplied { fullCase with hasProjectedTotalObligation := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- complete statement before consummation (P01 P02 P03 P04 P05 P06 P07 P08 P09 P10): everything required furnished in time
#guard (lenderComplied {statementFurnished := true, furnishedBeforeConsummation := true, hasHeadingAndIntro := true, hasPrevailingRate := true, hasStatedRate := true, hasProjectedContingentInterest := true, hasInitialAmount := true, hasMonthlyAnnuity := true, hasProjectedTerm := true, hasProjectedTotalObligation := true} == true)

-- no statement (P01): covered loan, no statement
#guard (lenderComplied {} == false)

-- not a covered loan (P01): duty only for shared appreciation loans for seniors
#guard (lenderComplied {isSharedAppreciationLoanForSeniors := false} == true)

-- furnished after consummation (P01): must be prior to consummation
#guard (lenderComplied {statementFurnished := true, furnishedBeforeConsummation := false, hasHeadingAndIntro := true, hasPrevailingRate := true, hasStatedRate := true, hasProjectedContingentInterest := true, hasInitialAmount := true, hasMonthlyAnnuity := true, hasProjectedTerm := true, hasProjectedTotalObligation := true} == false)

-- missing heading (P02 P03): heading and intro required
#guard (lenderComplied {statementFurnished := true, furnishedBeforeConsummation := true, hasHeadingAndIntro := false, hasPrevailingRate := true, hasStatedRate := true, hasProjectedContingentInterest := true, hasInitialAmount := true, hasMonthlyAnnuity := true, hasProjectedTerm := true, hasProjectedTotalObligation := true} == false)

-- missing prevailing rate (P04): item 1 missing
#guard (lenderComplied {statementFurnished := true, furnishedBeforeConsummation := true, hasHeadingAndIntro := true, hasPrevailingRate := false, hasStatedRate := true, hasProjectedContingentInterest := true, hasInitialAmount := true, hasMonthlyAnnuity := true, hasProjectedTerm := true, hasProjectedTotalObligation := true} == false)

-- missing stated rate (P05): item 2 missing
#guard (lenderComplied {statementFurnished := true, furnishedBeforeConsummation := true, hasHeadingAndIntro := true, hasPrevailingRate := true, hasStatedRate := false, hasProjectedContingentInterest := true, hasInitialAmount := true, hasMonthlyAnnuity := true, hasProjectedTerm := true, hasProjectedTotalObligation := true} == false)

-- missing contingent interest (P06): item 3 missing
#guard (lenderComplied {statementFurnished := true, furnishedBeforeConsummation := true, hasHeadingAndIntro := true, hasPrevailingRate := true, hasStatedRate := true, hasProjectedContingentInterest := false, hasInitialAmount := true, hasMonthlyAnnuity := true, hasProjectedTerm := true, hasProjectedTotalObligation := true} == false)

-- missing initial amount (P07): item 4 missing
#guard (lenderComplied {statementFurnished := true, furnishedBeforeConsummation := true, hasHeadingAndIntro := true, hasPrevailingRate := true, hasStatedRate := true, hasProjectedContingentInterest := true, hasInitialAmount := false, hasMonthlyAnnuity := true, hasProjectedTerm := true, hasProjectedTotalObligation := true} == false)

-- missing monthly annuity (P08): item 5 missing
#guard (lenderComplied {statementFurnished := true, furnishedBeforeConsummation := true, hasHeadingAndIntro := true, hasPrevailingRate := true, hasStatedRate := true, hasProjectedContingentInterest := true, hasInitialAmount := true, hasMonthlyAnnuity := false, hasProjectedTerm := true, hasProjectedTotalObligation := true} == false)

-- missing projected term (P09): item 6 missing
#guard (lenderComplied {statementFurnished := true, furnishedBeforeConsummation := true, hasHeadingAndIntro := true, hasPrevailingRate := true, hasStatedRate := true, hasProjectedContingentInterest := true, hasInitialAmount := true, hasMonthlyAnnuity := true, hasProjectedTerm := false, hasProjectedTotalObligation := true} == false)

-- missing total obligation (P10): item 7 missing
#guard (lenderComplied {statementFurnished := true, furnishedBeforeConsummation := true, hasHeadingAndIntro := true, hasPrevailingRate := true, hasStatedRate := true, hasProjectedContingentInterest := true, hasInitialAmount := true, hasMonthlyAnnuity := true, hasProjectedTerm := true, hasProjectedTotalObligation := false} == false)

-- not covered, partial statement (P01): no duty for other loans
#guard (lenderComplied {isSharedAppreciationLoanForSeniors := false, statementFurnished := true, hasPrevailingRate := true} == true)

end CaliforniaLaw.CIV.S1917_713
