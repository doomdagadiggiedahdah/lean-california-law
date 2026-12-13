/-!
# Labor Code § 1182.1

Status: **passed**

## The law

Stats. 1999, Ch. 134, Sec. 15 (AB 60, 1999-00 session). In force from 2000-01-01.

**P01** Any action taken by the commission pursuant to Sections 517 and 1182 shall be published in at least one newspaper in each of the Cities of Los Angeles, Sacramento, Oakland, San Jose, Fresno, San Diego, and San Francisco.

**P02** A summary of the action taken and notice of where the complete text of the new or amended order may be obtained may be published in lieu of the complete text when the commission determines such summary and notice will adequately inform the public.

**P03** The statement as to the basis of the order need not be published.
-/

/-!
## Choices made where the text is open

- P01: "pursuant to Sections 517 and 1182" could mean actions under both sections together or under either; the header uses one fact, so it is read as that single fact.
- P02: the summary option is read as available only for actions under this section; the text says "the action taken" so this is the plainest reading.
- P02: the commission's determination that a summary "will adequately inform the public" is taken as a given fact; whether it can be reviewed by a court is not stated.
- Whether summary_may_replace_full_text is true when the commission determined a summary adequate but the action is not one under Sections 517 and 1182 (P02 refers to "the action taken" without restating the scope).
-/

/-!
## Points a checker marked as unclear or missing

- the model returns only a count (7) of cities, not which cities or whether a given publication complied; it cannot detect a missing city.
- P03 (statement of basis need not be published) is not modeled.
- P02 requires both a summary and a notice of where the complete text can be obtained; the model checks only the commission's determination, not that the notice was included.
-/

namespace CaliforniaLaw.LAB.S1182_1

/-- Facts about publishing an action of the Industrial Welfare Commission (LAB 1182.1). -/
structure Case where
  /-- The action was taken under Sections 517 and 1182 (P01). -/
  actionUnder517And1182 : Bool := false
  /-- The commission determined that a summary plus notice of where the full text can be obtained will adequately inform the public (P02). -/
  commissionDeterminedSummaryAdequate : Bool := false
  deriving DecidableEq, Repr

/-- Number of the named cities (Los Angeles, Sacramento, Oakland, San Jose, Fresno, San Diego, San Francisco) in each of which at least one newspaper must publish the action (P01). 0 if the action is not one under Sections 517 and 1182.
Does NOT cover which newspapers or the timing. -/
/- "Any action taken by the commission pursuant to Sections 517 and 1182 shall be published in at least one newspaper in each of the Cities of Los Angeles, Sacramento, Oakland, San Jose, Fresno, San Diego, and San Francisco."
   Seven cities are named. "pursuant to Sections 517 and 1182" is read as a single condition (the header fact). -/
def cities_requiring_publication (c : Case) : Nat :=
  if c.actionUnder517And1182 then 7 else 0

/-- Whether publishing only a summary and notice of where the complete text may be obtained is allowed instead of the complete text (P02).
Does NOT cover publishing the statement of the basis of the order, which need not be published (P03). -/
/- "A summary of the action taken and notice of where the complete text of the new or amended order may be obtained may be published in lieu of the complete text when the commission determines such summary and notice will adequately inform the public."
   Allowed only for an action covered by this section and only when the commission has so determined. -/
def summary_may_replace_full_text (c : Case) : Bool :=
  c.actionUnder517And1182 && c.commissionDeterminedSummaryAdequate

#guard cities_requiring_publication { actionUnder517And1182 := true } == 7
#guard cities_requiring_publication {} == 0
#guard cities_requiring_publication { actionUnder517And1182 := false, commissionDeterminedSummaryAdequate := true } == 0
#guard cities_requiring_publication { actionUnder517And1182 := true, commissionDeterminedSummaryAdequate := true } == 7
#guard summary_may_replace_full_text { actionUnder517And1182 := true, commissionDeterminedSummaryAdequate := true } == true
#guard summary_may_replace_full_text { actionUnder517And1182 := true, commissionDeterminedSummaryAdequate := false } == false
#guard summary_may_replace_full_text { actionUnder517And1182 := false, commissionDeterminedSummaryAdequate := true } == false
#guard summary_may_replace_full_text {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- action under 517 and 1182 (P01): seven named cities
#guard (cities_requiring_publication {actionUnder517And1182 := true} == 7)

-- action with summary determination still 7 cities (P01 P02): summary changes content, not the cities
#guard (cities_requiring_publication {actionUnder517And1182 := true, commissionDeterminedSummaryAdequate := true} == 7)

-- not an action under those sections (P01): publication duty covers only those actions
#guard (cities_requiring_publication {actionUnder517And1182 := false} == 0)

-- not an action, determination made (P01): no duty under P01
#guard (cities_requiring_publication {actionUnder517And1182 := false, commissionDeterminedSummaryAdequate := true} == 0)

-- summary allowed with determination (P02): commission determined summary adequate
#guard (summary_may_replace_full_text {actionUnder517And1182 := true, commissionDeterminedSummaryAdequate := true} == true)

-- summary not allowed without determination (P02): requires commission determination
#guard (summary_may_replace_full_text {actionUnder517And1182 := true, commissionDeterminedSummaryAdequate := false} == false)

-- no action, no determination (P02): no determination
#guard (summary_may_replace_full_text {} == false)

-- cities not 6 or 8 (P01): exactly seven cities listed
#guard ((cities_requiring_publication {actionUnder517And1182 := true} != 6) && (cities_requiring_publication {actionUnder517And1182 := true} != 8))

-- combined: action and determination (P01 P02): seven cities, summary may be used
#guard (cities_requiring_publication {actionUnder517And1182 := true, commissionDeterminedSummaryAdequate := true} == 7 && summary_may_replace_full_text {actionUnder517And1182 := true, commissionDeterminedSummaryAdequate := true} == true)

-- combined: action without determination (P01 P02): seven cities, full text required
#guard (cities_requiring_publication {actionUnder517And1182 := true, commissionDeterminedSummaryAdequate := false} == 7 && summary_may_replace_full_text {actionUnder517And1182 := true, commissionDeterminedSummaryAdequate := false} == false)

-- default case no cities (P01): default is not an action under 517 and 1182
#guard (cities_requiring_publication {} == 0)

-- determination flips summary only (P02): determination is the condition in P02
#guard (summary_may_replace_full_text {actionUnder517And1182 := true, commissionDeterminedSummaryAdequate := true} != summary_may_replace_full_text {actionUnder517And1182 := true, commissionDeterminedSummaryAdequate := false})

end CaliforniaLaw.LAB.S1182_1
