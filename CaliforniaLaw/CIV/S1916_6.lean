/-!
# Civil Code § 1916.6

Status: **passed**

## The law

Stats. 1977, Ch. 575. In force from between 1977-01-01 and 1979-01-01 (exact day not in files).

**P01** A security document, or evidence of debt issued in connection therewith, executed pursuant to Section 1916.5 may provide that the rate of interest shall not change until five years after execution of such document or documents, and not more frequently than every five years thereafter.

**P02** In every security document, or evidence of debt issued in connection therewith, executed pursuant to this section all the provisions of Section 1916.5 shall be applicable, except those provisions specifying the frequency of interest rate changes and limiting rate changes to one-fourth of 1 percent in any semiannual period.

**P03** For the purposes of this section “five years” means each of the successive
periods of five years commencing with the first day of the calendar month in which the instrument creating the obligation is dated.
-/

/-!
## Choices made where the text is open

- P01: "shall not change until five years ... and not more frequently than every five years" read as at least 60 months for the first change and between later changes; it could instead mean changes only at five-year period boundaries.
- P03: the five-year periods start at the first day of the calendar month of the instrument date; the header month counts are assumed to already follow this.
- P02: the semiannual no-change-in-first-period rule is not separately checked because 60 months already satisfies it.
- Whether a prepayment window longer than 90 days (e.g. 91) satisfies the incorporated 1916.5 requirement; the section itself does not state the 1916.5 terms.
- Whether the 1/4 percent per semiannual period limit is excluded only for this field set; no field models it, so no test.
-/

/-!
## Points a checker marked as unclear or missing

- P01 + P03, 'not more frequently than every five years thereafter' with five years defined as successive periods starting on the first of the dating month. The code requires later changes to be at least 60 months apart. Another reading is 'at most one change per successive five-year period', which could allow two changes less than 60 months apart if they fall in adjacent periods. The 60-month reading is fair.
- firstChangeMonths is measured from the first day of the calendar month of the instrument date (P03), not from the actual execution day as P01's wording 'five years after execution' might suggest. The code follows P03's definition, which governs 'for the purposes of this section'.
- P02 makes 'all the provisions of Section 1916.5' apply, but the section's text does not set them out. The code hard-codes specific 1916.5 requirements: symmetric decrease, a 250 bp cap above the initial rate, a 90-day prepayment window, a notice statement, and the provision appearing in both documents. None of these can be checked against the section's text, and any 1916.5 requirement the code leaves out (or gets wrong) would change the answer.
-/

namespace CaliforniaLaw.CIV.S1916_6

/-- Facts about a variable interest rate loan instrument executed under Section 1916.5 with a five-year adjustment option. Source: CIV 1916.6 (and the 1916.5 provisions it incorporates). -/
structure Case where
  /-- Instrument was executed pursuant to Section 1916.5. P01 -/
  executedUnder1916_5 : Bool := true
  /-- Months after execution (counted from first day of calendar month of the instrument date) before the first rate change is allowed. P01, P03 -/
  firstChangeMonths : Nat := 0
  /-- Minimum months between later changes. P01 -/
  minMonthsBetweenChanges : Nat := 0
  /-- The variable rate provision is in both the security document and evidence of debt. P02 -/
  provisionInBothDocs : Bool := false
  /-- Identical decrease required on movement of the standard in the opposite direction. P02 -/
  symmetricDecrease : Bool := false
  /-- Maximum allowed rate above the rate for first payment after closing, in basis points (1/100 percentage point). P02 -/
  maxAboveInitialBp : Nat := 0
  /-- Days after notice of an increase during which borrower may prepay without charge (0 if none). P02 -/
  prepayWindowDays : Nat := 0
  /-- Required notice statement (10-point bold, exact language) attached to both documents. P02 -/
  noticeStatementCompliant : Bool := false
  deriving DecidableEq, Repr

/-- Whether the instrument qualifies for the five-year option: executed under 1916.5, first change no sooner than 60 months, later changes at least 60 months apart, and all other 1916.5 requirements met (symmetry, 2.5-point cap = 250 bp, 90-day prepayment, notice, provisions in both documents). Does NOT cover 1916.5 scope or exemptions. -/
/- P01 "may provide that the rate of interest shall not change until five years after execution ..., and not more frequently than every five years thereafter."
   P02 "all the provisions of Section 1916.5 shall be applicable, except those provisions specifying the frequency of interest rate changes and limiting rate changes to one-fourth of 1 percent in any semiannual period."
   So the 2.5-point cap, symmetry, prepayment, notice and placement still apply. -/
def meetsFiveYearRequirements (c : Case) : Bool :=
  c.executedUnder1916_5
    && decide (60 ≤ c.firstChangeMonths)
    && decide (60 ≤ c.minMonthsBetweenChanges)
    && c.provisionInBothDocs && c.symmetricDecrease
    && decide (c.maxAboveInitialBp ≤ 250)
    && decide (90 ≤ c.prepayWindowDays)
    && c.noticeStatementCompliant

def goodCase : Case :=
  { executedUnder1916_5 := true, firstChangeMonths := 60, minMonthsBetweenChanges := 60,
    provisionInBothDocs := true, symmetricDecrease := true, maxAboveInitialBp := 250,
    prepayWindowDays := 90, noticeStatementCompliant := true }

#guard meetsFiveYearRequirements goodCase == true
#guard meetsFiveYearRequirements { goodCase with firstChangeMonths := 59 } == false
#guard meetsFiveYearRequirements { goodCase with firstChangeMonths := 61 } == true
#guard meetsFiveYearRequirements { goodCase with minMonthsBetweenChanges := 59 } == false
#guard meetsFiveYearRequirements { goodCase with maxAboveInitialBp := 251 } == false
#guard meetsFiveYearRequirements { goodCase with prepayWindowDays := 89 } == false
#guard meetsFiveYearRequirements { goodCase with executedUnder1916_5 := false } == false
#guard meetsFiveYearRequirements { goodCase with noticeStatementCompliant := false } == false
#guard meetsFiveYearRequirements { goodCase with symmetricDecrease := false } == false
#guard meetsFiveYearRequirements { goodCase with provisionInBothDocs := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all met at 60/60 (P01 P02 P03): first change at five years, later every five years, other 1916.5 terms met
#guard (meetsFiveYearRequirements {firstChangeMonths := 60, minMonthsBetweenChanges := 60, provisionInBothDocs := true, symmetricDecrease := true, maxAboveInitialBp := 250, prepayWindowDays := 90, noticeStatementCompliant := true} == true)

-- first change 59 months (P01 P03): change before five years
#guard (meetsFiveYearRequirements {firstChangeMonths := 59, minMonthsBetweenChanges := 60, provisionInBothDocs := true, symmetricDecrease := true, maxAboveInitialBp := 250, prepayWindowDays := 90, noticeStatementCompliant := true} == false)

-- first change 61 months (P01 P03): not until five years: later is fine
#guard (meetsFiveYearRequirements {firstChangeMonths := 61, minMonthsBetweenChanges := 60, provisionInBothDocs := true, symmetricDecrease := true, maxAboveInitialBp := 250, prepayWindowDays := 90, noticeStatementCompliant := true} == true)

-- between changes 59 (P01): more frequent than every five years
#guard (meetsFiveYearRequirements {firstChangeMonths := 60, minMonthsBetweenChanges := 59, provisionInBothDocs := true, symmetricDecrease := true, maxAboveInitialBp := 250, prepayWindowDays := 90, noticeStatementCompliant := true} == false)

-- between changes 61 (P01): less frequent than every five years is allowed
#guard (meetsFiveYearRequirements {firstChangeMonths := 60, minMonthsBetweenChanges := 61, provisionInBothDocs := true, symmetricDecrease := true, maxAboveInitialBp := 250, prepayWindowDays := 90, noticeStatementCompliant := true} == true)

-- both 120 (P01): no more frequently than five years
#guard (meetsFiveYearRequirements {firstChangeMonths := 120, minMonthsBetweenChanges := 120, provisionInBothDocs := true, symmetricDecrease := true, maxAboveInitialBp := 250, prepayWindowDays := 90, noticeStatementCompliant := true} == true)

-- not executed under 1916.5 (P01): option only for instruments executed under 1916.5
#guard (meetsFiveYearRequirements {executedUnder1916_5 := false, firstChangeMonths := 60, minMonthsBetweenChanges := 60, provisionInBothDocs := true, symmetricDecrease := true, maxAboveInitialBp := 250, prepayWindowDays := 90, noticeStatementCompliant := true} == false)

-- first change 0 (P01): immediate change not allowed
#guard (meetsFiveYearRequirements {firstChangeMonths := 0, minMonthsBetweenChanges := 60, provisionInBothDocs := true, symmetricDecrease := true, maxAboveInitialBp := 250, prepayWindowDays := 90, noticeStatementCompliant := true} == false)

-- first 59 and between 59 (P01): both periods short
#guard (meetsFiveYearRequirements {firstChangeMonths := 59, minMonthsBetweenChanges := 59, provisionInBothDocs := true, symmetricDecrease := true, maxAboveInitialBp := 250, prepayWindowDays := 90, noticeStatementCompliant := true} == false)

-- not symmetric (P02): 1916.5 provisions apply
#guard (meetsFiveYearRequirements {firstChangeMonths := 60, minMonthsBetweenChanges := 60, provisionInBothDocs := true, symmetricDecrease := false, maxAboveInitialBp := 250, prepayWindowDays := 90, noticeStatementCompliant := true} == false)

-- provision not in both docs (P02): 1916.5 provisions apply
#guard (meetsFiveYearRequirements {firstChangeMonths := 60, minMonthsBetweenChanges := 60, provisionInBothDocs := false, symmetricDecrease := true, maxAboveInitialBp := 250, prepayWindowDays := 90, noticeStatementCompliant := true} == false)

-- notice not compliant (P02): 1916.5 provisions apply
#guard (meetsFiveYearRequirements {firstChangeMonths := 60, minMonthsBetweenChanges := 60, provisionInBothDocs := true, symmetricDecrease := true, maxAboveInitialBp := 250, prepayWindowDays := 90, noticeStatementCompliant := false} == false)

-- cap 251 bp (P02): over 2.5 point cap
#guard (meetsFiveYearRequirements {firstChangeMonths := 60, minMonthsBetweenChanges := 60, provisionInBothDocs := true, symmetricDecrease := true, maxAboveInitialBp := 251, prepayWindowDays := 90, noticeStatementCompliant := true} == false)

-- cap 249 bp (P02): under 2.5 point cap
#guard (meetsFiveYearRequirements {firstChangeMonths := 60, minMonthsBetweenChanges := 60, provisionInBothDocs := true, symmetricDecrease := true, maxAboveInitialBp := 249, prepayWindowDays := 90, noticeStatementCompliant := true} == true)

-- prepay 89 days (P02): 90-day prepayment right required
#guard (meetsFiveYearRequirements {firstChangeMonths := 60, minMonthsBetweenChanges := 60, provisionInBothDocs := true, symmetricDecrease := true, maxAboveInitialBp := 250, prepayWindowDays := 89, noticeStatementCompliant := true} == false)

-- default case (P01 P02): first change 0 months and other terms missing
#guard (meetsFiveYearRequirements {} == false)

end CaliforniaLaw.CIV.S1916_6
