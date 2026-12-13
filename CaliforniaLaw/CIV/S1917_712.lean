/-!
# Civil Code § 1917.712

Status: **passed**

## The law

Stats. 1984, Ch. 1701, Sec. 1. In force from between 1984-01-01 and 1986-01-01 (exact day not in files).

**P01** (a) Each lender making a shared appreciation loan for seniors shall also furnish to the prospective borrower, prior to the consummation of the loan, the disclosures required by Subpart C of Federal Reserve Board Regulation Z (12 C.F.R.

**P02** Part 226), including 12 C.F.R.

**P03** Section 226.18(f), to the extent applicable to the transaction.

**P04** (b) The disclosure made pursuant to subdivision (a) and Regulation Z shall be based on the fixed interest rate of the shared appreciation loan for seniors, and shall include a description of the shared appreciation feature, including (1)
the conditions for its imposition, the time at which it would be collected, and the limitations on the lender’s share, as required by the Federal Reserve Board in the information published by the board in 46 Federal Register 20877-78 (April 7, 1981), and (2) the lender’s share of the appreciated value and the prevailing interest rate as defined in Section 1917.320.

**P05** (c) The disclosure made pursuant to subdivision (a) and Regulation Z shall be accompanied by (1) several transaction-specific examples of the operation and effect of the shared appreciation loan and (2) the following charts comparing the shared appreciation loan and a conventional loan made at the prevailing interest rate, and illustrating the possible increase in the monthly payments, and the possible annual percentage rate of finance charge, on the assumptions therein stated:

**P06** Chart 1
|
CONVENTIONAL MORTGAGE AT ____%
|
| If the same loan balance were financed under a conventional, 30-year, fixed-rate, level-payment mortgage, your monthly payments would be:
|
|
Years 1–30
|
$_______/mo.
|
Chart 2
|
IF YOU REFINANCE THIS TRANSACTION AT ___%
|
| If your property appreciates at 10% per year, and if your loan obligation (including contingent interest due) at the end of __ years is refinanced at __% (the prevailing market interest rate now), your monthly payments will be:
|
|
Years 1–__ Refinancing loan
|
$_______/mo. $_______/mo.*
|
*
| Refinancing loan, assuming a conventional, 30-year, fixed-rate, level-payment mortgage.

**P07** Other mortgage instruments, e.g., graduated-payment or shared-appreciation, if available, may result in lower payments.
|
Chart 3
|
APR IF PROPERTY APPRECIATES AT 10%
|
| If your property appreciates at 10% per year, the total finance charge on your shared appreciation loan for seniors (including contingent interest) will equal $____, and the annual percentage rate of the total finance charge (including actual contingent interest) will equal ____%.
|
|

**P08** (d) The disclosures required by subdivision (c) shall be separate from the disclosures required by Regulation Z, and may be presented in the document containing the disclosures required by Regulation Z or in one or more separate documents.

**P09** (e) Except to the extent that this section requires disclosure of additional information not required by Regulation Z, compliance with the applicable credit disclosure requirements of Regulation Z shall constitute compliance with the requirements of this section.

**P10** (f) The disclosure prescribed in Section 1917.711 shall be physically attached to the disclosures required by this section and Regulation Z at the time the Regulation Z disclosures are furnished to the borrower.

**P11** (g) In the event federal law is amended so that this section is inconsistent therewith, the federal law shall prevail as to the disclosures required by this section.
-/

/-!
## Choices made where the text is open

- "Several" transaction-specific examples: no number is given. Modelled as at least 2.
- P09: compliance with Regulation Z counts as compliance except for extra information. The header has no fact for which items Reg Z already covers, so the function requires every listed item.
- P11: if federal law is amended and conflicts, federal law prevails. Not modelled; a person must decide how.
- "To the extent applicable to the transaction" (P03): whether 226.18(f) applies is folded into the single Reg Z yes/no field.
- Exactly two transaction-specific examples: "several" is not defined and may or may not include two.
-/

/-!
## Points a checker marked as unclear or missing

- 'several transaction-specific examples' (P05) is read as at least 2. Some readers would require 3 or more.
- whether the charts must contain the exact chart wording and filled-in figures is reduced to booleans saying each chart is included.
- P01-P03 require the Regulation Z disclosures only 'to the extent applicable to the transaction'. No fact says Reg Z (or 226.18(f)) does not apply, so a lender for whom some Reg Z items are inapplicable cannot be shown as compliant without setting regZDisclosuresFurnishedBeforeConsummation true.
- P11 (federal law prevails if amended so this section is inconsistent) is not modelled. A federal amendment could change what disclosures are required.
- P09 (compliance with Reg Z counts as compliance except for the additional information) is not modelled separately. Because every additional item is required anyway, it does not change any answer.
-/

namespace CaliforniaLaw.CIV.S1917_712

/-- Facts about the disclosures a lender gave for one shared appreciation loan for seniors. -/
structure Case where
  /-- Regulation Z (Subpart C) disclosures, including 12 CFR 226.18(f) where applicable, were furnished to the prospective borrower before the loan was consummated (P01-P03). -/
  regZDisclosuresFurnishedBeforeConsummation : Bool := false
  /-- The disclosures are based on the loan's fixed interest rate (P04). -/
  basedOnFixedRate : Bool := false
  /-- They describe the shared appreciation feature: conditions for imposition, time of collection, limits on lender's share (P04 (1)). -/
  describesFeatureConditionsTimingLimits : Bool := false
  /-- They state the lender's share of the appreciated value and the prevailing interest rate as defined in Section 1917.320 (P04 (2)). -/
  statesLenderShareAndPrevailingRate : Bool := false
  /-- Number of transaction-specific examples of the loan's operation and effect that accompany the disclosure (P05 (1)). "Several" is not numerically defined. -/
  exampleCount : Nat := 0
  /-- Chart 1 (conventional mortgage comparison) is included (P05, P06). -/
  chart1Included : Bool := false
  /-- Chart 2 (refinance comparison) is included (P05, P06, P07). -/
  chart2Included : Bool := false
  /-- Chart 3 (APR if property appreciates at 10%) is included (P05, P07). -/
  chart3Included : Bool := false
  /-- The subdivision (c) disclosures are separate from the Regulation Z disclosures, whether in the same document or another (P08). -/
  chartsSeparateFromRegZ : Bool := false
  /-- The Section 1917.711 disclosure was physically attached to the Regulation Z and this section's disclosures when the Regulation Z disclosures were furnished (P10). -/
  section1917_711AttachedAtFurnishing : Bool := false
  deriving DecidableEq, Repr

/-- Whether the lender made the disclosures this section requires (P01-P10), counting "several" examples as at least two. Does NOT cover federal-law conflicts under (g) or whether Regulation Z compliance alone suffices for items beyond additional information (P09). -/
-- P01: "shall also furnish to the prospective borrower, prior to the consummation of the loan, the
-- disclosures required by Subpart C of ... Regulation Z".
-- P04: disclosure "shall be based on the fixed interest rate ... and shall include a description of
-- the shared appreciation feature ... and (2) the lender's share ... and the prevailing interest rate".
-- P05: "shall be accompanied by (1) several transaction-specific examples ... and (2) the following
-- charts" (Charts 1, 2, 3; "several" read as at least two).
-- P08: "shall be separate from the disclosures required by Regulation Z".
-- P10: "shall be physically attached to the disclosures ... at the time the Regulation Z disclosures
-- are furnished to the borrower."
def disclosuresCompliant (c : Case) : Bool :=
  c.regZDisclosuresFurnishedBeforeConsummation && c.basedOnFixedRate &&
    c.describesFeatureConditionsTimingLimits && c.statesLenderShareAndPrevailingRate &&
    decide (2 ≤ c.exampleCount) && c.chart1Included && c.chart2Included && c.chart3Included &&
    c.chartsSeparateFromRegZ && c.section1917_711AttachedAtFurnishing

#guard (disclosuresCompliant { regZDisclosuresFurnishedBeforeConsummation := true, basedOnFixedRate := true, describesFeatureConditionsTimingLimits := true, statesLenderShareAndPrevailingRate := true, exampleCount := 2, chart1Included := true, chart2Included := true, chart3Included := true, chartsSeparateFromRegZ := true, section1917_711AttachedAtFurnishing := true }) == true
#guard (disclosuresCompliant { regZDisclosuresFurnishedBeforeConsummation := true, basedOnFixedRate := true, describesFeatureConditionsTimingLimits := true, statesLenderShareAndPrevailingRate := true, exampleCount := 1, chart1Included := true, chart2Included := true, chart3Included := true, chartsSeparateFromRegZ := true, section1917_711AttachedAtFurnishing := true }) == false
#guard (disclosuresCompliant { regZDisclosuresFurnishedBeforeConsummation := true, basedOnFixedRate := true, describesFeatureConditionsTimingLimits := true, statesLenderShareAndPrevailingRate := true, exampleCount := 5, chart1Included := true, chart2Included := true, chart3Included := true, chartsSeparateFromRegZ := true, section1917_711AttachedAtFurnishing := true }) == true
#guard (disclosuresCompliant { regZDisclosuresFurnishedBeforeConsummation := true, basedOnFixedRate := true, describesFeatureConditionsTimingLimits := true, statesLenderShareAndPrevailingRate := true, exampleCount := 3, chart1Included := true, chart2Included := false, chart3Included := true, chartsSeparateFromRegZ := true, section1917_711AttachedAtFurnishing := true }) == false
#guard (disclosuresCompliant { regZDisclosuresFurnishedBeforeConsummation := true, basedOnFixedRate := true, describesFeatureConditionsTimingLimits := true, statesLenderShareAndPrevailingRate := true, exampleCount := 3, chart1Included := true, chart2Included := true, chart3Included := true, chartsSeparateFromRegZ := true, section1917_711AttachedAtFurnishing := false }) == false
#guard (disclosuresCompliant { regZDisclosuresFurnishedBeforeConsummation := false, basedOnFixedRate := true, describesFeatureConditionsTimingLimits := true, statesLenderShareAndPrevailingRate := true, exampleCount := 3, chart1Included := true, chart2Included := true, chart3Included := true, chartsSeparateFromRegZ := true, section1917_711AttachedAtFurnishing := true }) == false
#guard (disclosuresCompliant { regZDisclosuresFurnishedBeforeConsummation := true, basedOnFixedRate := true, describesFeatureConditionsTimingLimits := true, statesLenderShareAndPrevailingRate := true, exampleCount := 3, chart1Included := true, chart2Included := true, chart3Included := true, chartsSeparateFromRegZ := false, section1917_711AttachedAtFurnishing := true }) == false
#guard (disclosuresCompliant {}) == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- fully compliant, 3 examples (P01 P04 P05 P08 P10): everything required provided
#guard (disclosuresCompliant {regZDisclosuresFurnishedBeforeConsummation := true, basedOnFixedRate := true, describesFeatureConditionsTimingLimits := true, statesLenderShareAndPrevailingRate := true, exampleCount := 3, chart1Included := true, chart2Included := true, chart3Included := true, chartsSeparateFromRegZ := true, section1917_711AttachedAtFurnishing := true} == true)

-- fully compliant, 5 examples (P05): several examples
#guard (disclosuresCompliant {regZDisclosuresFurnishedBeforeConsummation := true, basedOnFixedRate := true, describesFeatureConditionsTimingLimits := true, statesLenderShareAndPrevailingRate := true, exampleCount := 5, chart1Included := true, chart2Included := true, chart3Included := true, chartsSeparateFromRegZ := true, section1917_711AttachedAtFurnishing := true} == true)

-- one example (P05): one is not several
#guard (disclosuresCompliant {regZDisclosuresFurnishedBeforeConsummation := true, basedOnFixedRate := true, describesFeatureConditionsTimingLimits := true, statesLenderShareAndPrevailingRate := true, exampleCount := 1, chart1Included := true, chart2Included := true, chart3Included := true, chartsSeparateFromRegZ := true, section1917_711AttachedAtFurnishing := true} == false)

-- no examples (P05): examples required
#guard (disclosuresCompliant {regZDisclosuresFurnishedBeforeConsummation := true, basedOnFixedRate := true, describesFeatureConditionsTimingLimits := true, statesLenderShareAndPrevailingRate := true, exampleCount := 0, chart1Included := true, chart2Included := true, chart3Included := true, chartsSeparateFromRegZ := true, section1917_711AttachedAtFurnishing := true} == false)

-- Reg Z not furnished before consummation (P01): must furnish prior to consummation
#guard (disclosuresCompliant {regZDisclosuresFurnishedBeforeConsummation := false, basedOnFixedRate := true, describesFeatureConditionsTimingLimits := true, statesLenderShareAndPrevailingRate := true, exampleCount := 3, chart1Included := true, chart2Included := true, chart3Included := true, chartsSeparateFromRegZ := true, section1917_711AttachedAtFurnishing := true} == false)

-- not based on fixed rate (P04): shall be based on fixed rate
#guard (disclosuresCompliant {regZDisclosuresFurnishedBeforeConsummation := true, basedOnFixedRate := false, describesFeatureConditionsTimingLimits := true, statesLenderShareAndPrevailingRate := true, exampleCount := 3, chart1Included := true, chart2Included := true, chart3Included := true, chartsSeparateFromRegZ := true, section1917_711AttachedAtFurnishing := true} == false)

-- feature not described (P04): description (1) required
#guard (disclosuresCompliant {regZDisclosuresFurnishedBeforeConsummation := true, basedOnFixedRate := true, describesFeatureConditionsTimingLimits := false, statesLenderShareAndPrevailingRate := true, exampleCount := 3, chart1Included := true, chart2Included := true, chart3Included := true, chartsSeparateFromRegZ := true, section1917_711AttachedAtFurnishing := true} == false)

-- share and rate not stated (P04): description (2) required
#guard (disclosuresCompliant {regZDisclosuresFurnishedBeforeConsummation := true, basedOnFixedRate := true, describesFeatureConditionsTimingLimits := true, statesLenderShareAndPrevailingRate := false, exampleCount := 3, chart1Included := true, chart2Included := true, chart3Included := true, chartsSeparateFromRegZ := true, section1917_711AttachedAtFurnishing := true} == false)

-- chart 1 missing (P05 P06): charts required
#guard (disclosuresCompliant {regZDisclosuresFurnishedBeforeConsummation := true, basedOnFixedRate := true, describesFeatureConditionsTimingLimits := true, statesLenderShareAndPrevailingRate := true, exampleCount := 3, chart1Included := false, chart2Included := true, chart3Included := true, chartsSeparateFromRegZ := true, section1917_711AttachedAtFurnishing := true} == false)

-- chart 2 missing (P05 P06): charts required
#guard (disclosuresCompliant {regZDisclosuresFurnishedBeforeConsummation := true, basedOnFixedRate := true, describesFeatureConditionsTimingLimits := true, statesLenderShareAndPrevailingRate := true, exampleCount := 3, chart1Included := true, chart2Included := false, chart3Included := true, chartsSeparateFromRegZ := true, section1917_711AttachedAtFurnishing := true} == false)

-- chart 3 missing (P05 P07): charts required
#guard (disclosuresCompliant {regZDisclosuresFurnishedBeforeConsummation := true, basedOnFixedRate := true, describesFeatureConditionsTimingLimits := true, statesLenderShareAndPrevailingRate := true, exampleCount := 3, chart1Included := true, chart2Included := true, chart3Included := false, chartsSeparateFromRegZ := true, section1917_711AttachedAtFurnishing := true} == false)

-- charts mixed into Reg Z (P08): (c) disclosures shall be separate
#guard (disclosuresCompliant {regZDisclosuresFurnishedBeforeConsummation := true, basedOnFixedRate := true, describesFeatureConditionsTimingLimits := true, statesLenderShareAndPrevailingRate := true, exampleCount := 3, chart1Included := true, chart2Included := true, chart3Included := true, chartsSeparateFromRegZ := false, section1917_711AttachedAtFurnishing := true} == false)

-- 1917.711 not attached (P10): must be physically attached
#guard (disclosuresCompliant {regZDisclosuresFurnishedBeforeConsummation := true, basedOnFixedRate := true, describesFeatureConditionsTimingLimits := true, statesLenderShareAndPrevailingRate := true, exampleCount := 3, chart1Included := true, chart2Included := true, chart3Included := true, chartsSeparateFromRegZ := true, section1917_711AttachedAtFurnishing := false} == false)

-- nothing done (P01): no disclosures
#guard (disclosuresCompliant {} == false)

end CaliforniaLaw.CIV.S1917_712
