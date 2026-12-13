/-!
# Labor Code § 1173

Status: **passed**

## The law

Stats. 1998, Ch. 150, Sec. 1 (AB 1307, 1997-98 session). In force from 1999-01-01.

**P01** It is the continuing duty of the Industrial Welfare Commission, hereinafter referred to in this chapter as the commission, to ascertain the wages paid to all employees in this state, to ascertain the hours and conditions of labor and employment in the various occupations, trades, and industries in which employees are employed in this state, and to investigate the health, safety, and welfare of those employees.

**P02** The commission shall conduct a full review of the adequacy of the minimum wage at least once every two years.

**P03** The commission may, upon its own motion or upon petition, amend or rescind any order or portion of any order or adopt an order covering any occupation, trade, or industry not covered by an existing order pursuant to this chapter.

**P04** Before adopting any new rules, regulations, or policies, the commission shall consult with the Occupational Safety and Health Standards Board to determine those areas and subject matters where the respective jurisdictions of the commission and the Occupational Safety and Health Standards Board overlap.

**P05** This consultation need not take the form of a joint meeting.

**P06** In the case of such overlapping jurisdiction, the Occupational Safety and Health Standards Board shall have exclusive jurisdiction, and rules, regulations, or policies of the commission on the same subject have no force or effect.
-/

/-!
## Choices made where the text is open

- P02 "at least once every two years": I read the deadline as the second anniversary of the last completed review, and overdue only strictly after it. A person should confirm this (versus, say, a fixed calendar cycle).
- P02 with a last review on 29 February: the header gives "same month and day, year plus 2", and that date does not exist in a non-leap year. My code compares dates in order, so 29 Feb 2022 is never reached. A review on 29 Feb 2020 is then overdue from 1 Mar 2022 (28 Feb 2022 is before the nominal deadline, so not overdue). A person should say whether the deadline should be 28 Feb or 1 Mar.
- P06 "such overlapping jurisdiction": the header gives a single fact for overlap. The law ties overlap to what the consultation in P04 determines. I did not model who decides whether jurisdictions overlap, or what happens if the commission skips consultation and the subject does overlap. In my rules, force depends only on overlap, and the consultation duty is separate.
- P06 applies to "rules, regulations, or policies ... on the same subject", and I treat that as covering all such rules, including ones adopted before this section took effect. A person should confirm this.
- P01 and P03 are not modelled: P01 is a general duty and P03 is a power ("may") with no testable condition.
- Review done on February 29 (e.g. 2024-02-29): the date "two years later" does not exist (2026-02-28 or 2026-03-01?), so whether the review is overdue on 2026-03-01 is not settled by P02.
- New rule on a non-overlapping subject adopted without the required consultation (P04): the section does not say whether failing to consult deprives the rule of force; P06 only removes force for overlapping subjects. Left out of ruleHasForce answers.
- Whether "at least once every two years" (P02) is counted from the last review date or by fixed two-year periods (e.g. calendar biennia); the answers follow the anniversary reading defined in the list of facts.
-/

/-!
## Points a checker marked as unclear or missing

- P02 'at least once every two years'. The code counts from the date of the last full review and treats the review as overdue only after the second anniversary; the anniversary itself is not overdue. The section doesn't fix the starting point or say whether the anniversary is the last allowed day. The code's reading is fair.
- P02 with a review on 29 February. The code puts the deadline at 29 Feb of year+2, which may not exist. In effect, 28 Feb is not overdue and 1 Mar is overdue. If 'two years' instead ended on 1 Mar, then 1 Mar would not be overdue. The section doesn't settle this.
- P04/P06 the code makes the loss of force in ruleHasForce depend only on overlap, not on whether the consultation happened or whether the rule is new. That matches my reading of P06, which states no consequence for failing to consult and applies to any commission rule on an overlapping subject.
- P02 Date fields are not checked (e.g. month 13 or day 40 are allowed). dateAfter compares these field by field, so impossible dates give answers the section can't support. A case built only from real dates is not affected.
- P02 the model records only the last review date. It can't express whether a review was a 'full' review of minimum wage adequacy. A partial review would be wrongly counted if entered as lastMinWageReview.
- P04/P06 'overlap' is a single Bool given as input. The section says overlap is identified through the P04 consultation, but P06 is phrased in terms of overlap itself. The model can't tell overlap that was determined from overlap that wasn't. Under my reading this doesn't change any answer.
- P01 (continuing duty to ascertain wages, hours and conditions, and to investigate health, safety and welfare) and P03 (power to amend or rescind orders, or adopt orders for uncovered industries, on own motion or petition) are not modelled at all. Questions about them can't be asked of this code.
- the in-force date (1999-01-01) is not modelled. Questions about events before that date would still get answers.
-/

namespace CaliforniaLaw.LAB.S1173

/-- A calendar date. -/
structure Date where
  /-- Four-digit year, e.g. 2026. -/
  year : Nat := 2000
  /-- Month number, 1 to 12. -/
  month : Nat := 1
  /-- Day of month, 1 to 31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about the Industrial Welfare Commission ("the commission") and one proposed or adopted
rule of it. -/
structure Case where
  /-- Today's date, the date on which the question is asked (P02). -/
  today : Date := {}
  /-- Date on which the commission last finished a full review of the adequacy of the minimum wage
  (P02). -/
  lastMinWageReview : Date := {}
  /-- True if the commission has adopted, or is about to adopt, a new rule, regulation, or policy
  (P04). False if no such adoption is in question. -/
  adoptingNewRule : Bool := false
  /-- True if, before adopting that rule, the commission consulted with the Occupational Safety and
  Health Standards Board to determine the areas and subject matters where their jurisdictions
  overlap (P04). The consultation need not have been a joint meeting (P05), so any form of
  consultation (letters, calls, meetings) counts. -/
  consultedBoardBeforeAdopting : Bool := false
  /-- True if the subject of that rule, regulation, or policy is one on which the jurisdictions of
  the commission and the Occupational Safety and Health Standards Board overlap (P06). -/
  subjectOverlapsBoardJurisdiction : Bool := false
  deriving DecidableEq, Repr

/-- Helper: is date `a` strictly later than date `b`? Compares year, then month, then day. -/
def dateAfter (a b : Date) : Bool :=
  a.year > b.year ||
  (a.year == b.year && (a.month > b.month ||
    (a.month == b.month && a.day > b.day)))

/-- Is the commission's full review of minimum wage adequacy overdue on `today`? True if `today` is
strictly later than the date exactly two years after `lastMinWageReview` (same month and day, year
plus 2; P02). False if today is on or before that date. Does NOT cover whether a review is of good
quality, or any consequence of being overdue. -/
-- P02: "The commission shall conduct a full review of the adequacy of the minimum wage at least
-- once every two years."
-- Plainest reading: the deadline is the second anniversary of the last review; overdue only after it.
def reviewOverdue (c : Case) : Bool :=
  dateAfter c.today
    { year := c.lastMinWageReview.year + 2
      month := c.lastMinWageReview.month
      day := c.lastMinWageReview.day }

/-- Does the commission's rule, regulation, or policy on the subject in the case have legal force
and effect? False if the subject overlaps the Occupational Safety and Health Standards Board's
jurisdiction (that Board has exclusive jurisdiction, P06); true otherwise. Does NOT cover validity
on any ground other than this section. -/
-- P06: "In the case of such overlapping jurisdiction, the Occupational Safety and Health Standards
-- Board shall have exclusive jurisdiction, and rules, regulations, or policies of the commission on
-- the same subject have no force or effect."
def ruleHasForce (c : Case) : Bool :=
  !c.subjectOverlapsBoardJurisdiction

/-- Has the commission met its duty to consult the Occupational Safety and Health Standards Board
before adopting a new rule (P04, P05)? True if no new rule is being adopted, or if consultation
took place before adoption. False if a new rule is being adopted without prior consultation. Does
NOT cover whether the rule has force (see ruleHasForce). -/
-- P04: "Before adopting any new rules, regulations, or policies, the commission shall consult with
-- the Occupational Safety and Health Standards Board ..."
-- P05: "This consultation need not take the form of a joint meeting."
def consultationDutyMet (c : Case) : Bool :=
  !c.adoptingNewRule || c.consultedBoardBeforeAdopting

-- Tests
-- exactly two years later: not overdue
#guard reviewOverdue { lastMinWageReview := { year := 2020, month := 6, day := 15 }, today := { year := 2022, month := 6, day := 15 } } == false
-- one day over: overdue
#guard reviewOverdue { lastMinWageReview := { year := 2020, month := 6, day := 15 }, today := { year := 2022, month := 6, day := 16 } } == true
-- one day under: not overdue
#guard reviewOverdue { lastMinWageReview := { year := 2020, month := 6, day := 15 }, today := { year := 2022, month := 6, day := 14 } } == false
-- next month in the second year: overdue
#guard reviewOverdue { lastMinWageReview := { year := 2020, month := 6, day := 15 }, today := { year := 2022, month := 7, day := 1 } } == true
-- earlier month in the second year: not overdue
#guard reviewOverdue { lastMinWageReview := { year := 2020, month := 6, day := 15 }, today := { year := 2022, month := 5, day := 31 } } == false
-- first day of year three, after a December review: overdue
#guard reviewOverdue { lastMinWageReview := { year := 2020, month := 12, day := 31 }, today := { year := 2023, month := 1, day := 1 } } == true
-- overlap: no force
#guard ruleHasForce { subjectOverlapsBoardJurisdiction := true } == false
-- no overlap: force
#guard ruleHasForce { subjectOverlapsBoardJurisdiction := false } == true
-- new rule without consultation: duty not met
#guard consultationDutyMet { adoptingNewRule := true, consultedBoardBeforeAdopting := false } == false
-- new rule with consultation: duty met
#guard consultationDutyMet { adoptingNewRule := true, consultedBoardBeforeAdopting := true } == true
-- no new rule: duty met
#guard consultationDutyMet { adoptingNewRule := false, consultedBoardBeforeAdopting := false } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- review exactly two years later (P02): on the two-year date the review is still within 'once every two years'
#guard (reviewOverdue {today := {year := 2026, month := 3, day := 15}, lastMinWageReview := {year := 2024, month := 3, day := 15}} == false)

-- review one day before two years (P02): under two years since the last review
#guard (reviewOverdue {today := {year := 2026, month := 3, day := 14}, lastMinWageReview := {year := 2024, month := 3, day := 15}} == false)

-- review one day after two years (P02): more than two years have passed without a full review
#guard (reviewOverdue {today := {year := 2026, month := 3, day := 16}, lastMinWageReview := {year := 2024, month := 3, day := 15}} == true)

-- review same day as last review (P02): review just done
#guard (reviewOverdue {today := {year := 2024, month := 3, day := 15}, lastMinWageReview := {year := 2024, month := 3, day := 15}} == false)

-- review one year later, later month (P02): less than two years even though month and day are later
#guard (reviewOverdue {today := {year := 2025, month := 12, day := 31}, lastMinWageReview := {year := 2024, month := 3, day := 15}} == false)

-- review two years later, next month (P02): past the two-year date by a later month, despite an earlier day number
#guard (reviewOverdue {today := {year := 2026, month := 4, day := 1}, lastMinWageReview := {year := 2024, month := 3, day := 15}} == true)

-- review two years later, earlier month (P02): before the two-year date despite a later day number
#guard (reviewOverdue {today := {year := 2026, month := 2, day := 28}, lastMinWageReview := {year := 2024, month := 3, day := 15}} == false)

-- review month boundary on time (P02): exactly two years
#guard (reviewOverdue {today := {year := 2026, month := 1, day := 31}, lastMinWageReview := {year := 2024, month := 1, day := 31}} == false)

-- review month boundary overdue (P02): one day past two years
#guard (reviewOverdue {today := {year := 2026, month := 2, day := 1}, lastMinWageReview := {year := 2024, month := 1, day := 31}} == true)

-- review year boundary on time (P02): exactly two years
#guard (reviewOverdue {today := {year := 2025, month := 12, day := 31}, lastMinWageReview := {year := 2023, month := 12, day := 31}} == false)

-- review year boundary overdue (P02): one day past two years
#guard (reviewOverdue {today := {year := 2026, month := 1, day := 1}, lastMinWageReview := {year := 2023, month := 12, day := 31}} == true)

-- review many years late (P02): far more than two years
#guard (reviewOverdue {today := {year := 2030, month := 1, day := 1}, lastMinWageReview := {year := 2024, month := 3, day := 15}} == true)

-- overlap with consultation has no force (P04 P06): Board has exclusive jurisdiction over overlapping subjects; consulting does not change that
#guard (ruleHasForce {adoptingNewRule := true, consultedBoardBeforeAdopting := true, subjectOverlapsBoardJurisdiction := true} == false)

-- overlap without consultation has no force (P04 P06): overlapping subject: commission rule has no force or effect
#guard (ruleHasForce {adoptingNewRule := true, consultedBoardBeforeAdopting := false, subjectOverlapsBoardJurisdiction := true} == false)

-- existing rule on overlapping subject has no force (P06): P06 applies to any commission rule on the same subject, not only new ones
#guard (ruleHasForce {adoptingNewRule := false, subjectOverlapsBoardJurisdiction := true} == false)

-- no overlap, consulted, has force (P04 P06): no overlap so P06 does not remove force
#guard (ruleHasForce {adoptingNewRule := true, consultedBoardBeforeAdopting := true, subjectOverlapsBoardJurisdiction := false} == true)

-- existing rule, no overlap, has force (P06): no overlap and no new adoption
#guard (ruleHasForce {adoptingNewRule := false, subjectOverlapsBoardJurisdiction := false} == true)

-- no new rule, duty met (P04): duty arises only before adopting new rules
#guard (consultationDutyMet {adoptingNewRule := false, consultedBoardBeforeAdopting := false} == true)

-- new rule with consultation, duty met (P04 P05): consulted before adopting; no joint meeting needed
#guard (consultationDutyMet {adoptingNewRule := true, consultedBoardBeforeAdopting := true} == true)

-- new rule without consultation, duty not met (P04): shall consult before adopting
#guard (consultationDutyMet {adoptingNewRule := true, consultedBoardBeforeAdopting := false} == false)

-- new rule without consultation, overlap, duty not met (P04 P06): overlap does not excuse the duty to consult
#guard (consultationDutyMet {adoptingNewRule := true, consultedBoardBeforeAdopting := false, subjectOverlapsBoardJurisdiction := true} == false)

-- new rule with consultation, no overlap, duty met (P04 P05): duty to consult applies regardless of whether overlap is found, and was met
#guard (consultationDutyMet {adoptingNewRule := true, consultedBoardBeforeAdopting := true, subjectOverlapsBoardJurisdiction := false} == true)

end CaliforniaLaw.LAB.S1173
