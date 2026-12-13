/-!
# Vehicle Code § 21949.5

Status: **passed**

## The law

Stats. 2022, Ch. 957, Sec. 7 (AB 2147, 2021-22 session). In force from 2023-01-01.

**P01** (a) On or before January 1, 2028, the Commissioner of the California Highway Patrol, in consultation with the Institute of Transportation Studies at the University of California, shall submit a report to the Legislature regarding statewide pedestrian-related traffic crash data and any associated impacts to traffic safety, including an evaluation of whether and how the changes made to this chapter and Article 3 (commencing with Section 21450) of Chapter 2 by the act that added this section have impacted pedestrian safety.

**P02** (b) (1) A report to be submitted pursuant to subdivision (a) shall be submitted in compliance with Section 9795
of the Government Code.

**P03** (2) Pursuant to Section 10231.5 of the Government Code, this section is repealed on January 1, 2032.
-/

/-!
## Choices made where the text is open

- The section sets no penalty and no consequence for a late or missing report; none is modelled. Is that intended?
- After repeal on 2032-01-01, `reportDutyMet` still reports on the 2028 deadline only; it does not depend on `sectionInForce`, as the header specifies.
- Plainest reading: the report must be submitted on or before 2028-01-01 inclusive, and all of consultation, content and Gov. Code 9795 compliance are required together.
- A report submitted before the section took effect (before 2023-01-01): "on or before January 1, 2028" sets no earliest date, but whether a report made before the section existed can satisfy the duty is not stated. Left out.
-/

/-!
## Points a checker marked as unclear or missing

- reportDutyMet accepts a submission dated before the section took effect (e.g. 2022-06-01). The text sets no earliest date, so treating any date on or before 2028-01-01 as timely is a fair reading.
- P02 (Gov. Code 9795 compliance) is treated as required for the duty to be 'met'. That is a fair reading of 'shall be submitted in compliance with'. Another reading treats it as a manner requirement separate from P01's duty.
- P01's content requirement has several parts (crash data, associated traffic-safety impacts, the evaluation of AB 2147's changes). It is collapsed into one Bool, coversRequiredContent, so a report covering only some parts can't be represented separately. This doesn't change any answer, as long as the field is read as 'covers all of them'.
- Date fields aren't validated (e.g. month 13 or day 0 are accepted, and dateLe compares them lexicographically). Invalid dates are outside the section's domain, so this isn't counted as a counterexample.
-/

namespace CaliforniaLaw.VEH.S21949_5

/-- A calendar date (Gregorian). -/
structure Date where
  /-- Four-digit year, e.g. 2028. -/
  year : Nat
  /-- Month of the year, 1 to 12. -/
  month : Nat
  /-- Day of the month, 1 to 31. -/
  day : Nat
  deriving DecidableEq, Repr

/-- The facts about one situation under Vehicle Code 21949.5. -/
structure Case where
  /-- The date on which the question is asked: the day we check whether the section is in force
  (P03: in force from 2023-01-01, repealed on 2032-01-01). -/
  today : Date := ⟨2023, 1, 1⟩
  /-- The date the Commissioner of the California Highway Patrol submitted the report to the
  Legislature described in P01, or `none` if it has not been submitted. -/
  submittedOn : Option Date := none
  /-- Whether the report was prepared in consultation with the Institute of Transportation
  Studies at the University of California (P01). -/
  consultedInstitute : Bool := false
  /-- Whether the report covers statewide pedestrian-related traffic crash data and associated
  traffic safety impacts, including an evaluation of whether and how the changes made by the act
  that added this section have impacted pedestrian safety (P01). -/
  coversRequiredContent : Bool := false
  /-- Whether the report was submitted in compliance with Section 9795 of the Government Code
  (P02). That compliance is decided by that other section; this is one yes/no field. -/
  compliesWithGovCode9795 : Bool := false
  deriving DecidableEq, Repr

/-- Helper: `a` is on or before `b` (calendar order). -/
def dateLe (a b : Date) : Bool :=
  a.year < b.year ||
    (a.year == b.year && (a.month < b.month || (a.month == b.month && a.day ≤ b.day)))

/-- Whether this section (VEH 21949.5) is in force on `c.today`: true from 2023-01-01 up to but
not including its repeal on 2032-01-01 (P03). Does NOT cover whether the report was made. -/
-- P03: "Pursuant to Section 10231.5 of the Government Code, this section is repealed on
-- January 1, 2032."  In force from 2023-01-01 (header note).
def sectionInForce (c : Case) : Bool :=
  dateLe ⟨2023, 1, 1⟩ c.today && !(dateLe ⟨2032, 1, 1⟩ c.today)

/-- Whether the report duty of P01 and P02 was fully met: the report was submitted (`submittedOn`
is some date) on or before 2028-01-01 (inclusive), in consultation with the Institute, with the
required content, and in compliance with Government Code 9795. Does NOT cover whether the section
is still in force, nor any penalty for failing to report.  -/
-- P01: "On or before January 1, 2028, the Commissioner of the California Highway Patrol, in
-- consultation with the Institute of Transportation Studies at the University of California,
-- shall submit a report to the Legislature regarding statewide pedestrian-related traffic crash
-- data and any associated impacts to traffic safety, including an evaluation of whether and how
-- the changes ... have impacted pedestrian safety."
-- P02: "A report to be submitted pursuant to subdivision (a) shall be submitted in compliance
-- with Section 9795 of the Government Code."
-- All four conditions must hold (plainest reading: every element is required).
def reportDutyMet (c : Case) : Bool :=
  match c.submittedOn with
  | none => false
  | some d =>
    dateLe d ⟨2028, 1, 1⟩ && c.consultedInstitute && c.coversRequiredContent &&
      c.compliesWithGovCode9795

-- Tests
#guard sectionInForce { today := ⟨2023, 1, 1⟩ } == true
#guard sectionInForce { today := ⟨2022, 12, 31⟩ } == false
#guard sectionInForce { today := ⟨2031, 12, 31⟩ } == true
#guard sectionInForce { today := ⟨2032, 1, 1⟩ } == false
#guard sectionInForce { today := ⟨2032, 1, 2⟩ } == false
/-- Test helper: a case meeting every condition except the date. -/
def okCase : Case :=
  { submittedOn := some ⟨2025, 6, 1⟩
    consultedInstitute := true
    coversRequiredContent := true
    compliesWithGovCode9795 := true }

#guard reportDutyMet { okCase with submittedOn := some ⟨2028, 1, 1⟩ } == true
#guard reportDutyMet { okCase with submittedOn := some ⟨2027, 12, 31⟩ } == true
#guard reportDutyMet { okCase with submittedOn := some ⟨2028, 1, 2⟩ } == false
#guard reportDutyMet { okCase with submittedOn := none } == false
#guard reportDutyMet okCase == true
#guard reportDutyMet { okCase with consultedInstitute := false } == false
#guard reportDutyMet { okCase with coversRequiredContent := false } == false
#guard reportDutyMet { okCase with compliesWithGovCode9795 := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- day before in force (P03): in force from 2023-01-01
#guard (sectionInForce { today := ⟨2022, 12, 31⟩ } == false)

-- first day in force (P03): in force from 2023-01-01
#guard (sectionInForce { today := ⟨2023, 1, 1⟩ } == true)

-- second day in force (P03): after start, before repeal
#guard (sectionInForce { today := ⟨2023, 1, 2⟩ } == true)

-- middle of period (P03): between start and repeal
#guard (sectionInForce { today := ⟨2028, 6, 15⟩ } == true)

-- last day before repeal (P03): repealed only on 2032-01-01
#guard (sectionInForce { today := ⟨2031, 12, 31⟩ } == true)

-- repeal day (P03): repealed on January 1, 2032
#guard (sectionInForce { today := ⟨2032, 1, 1⟩ } == false)

-- day after repeal (P03): already repealed
#guard (sectionInForce { today := ⟨2032, 1, 2⟩ } == false)

-- in force regardless of report (P01 P03): repeal date does not depend on the report
#guard (sectionInForce { today := ⟨2030, 3, 1⟩, submittedOn := none } == true)

-- all met, on deadline day (P01 P02): on or before January 1, 2028 includes that day
#guard (reportDutyMet { submittedOn := some ⟨2028, 1, 1⟩, consultedInstitute := true, coversRequiredContent := true, compliesWithGovCode9795 := true } == true)

-- all met, day before deadline (P01 P02): before the deadline
#guard (reportDutyMet { submittedOn := some ⟨2027, 12, 31⟩, consultedInstitute := true, coversRequiredContent := true, compliesWithGovCode9795 := true } == true)

-- all met, day after deadline (P01 P02): after January 1, 2028 is late
#guard (reportDutyMet { submittedOn := some ⟨2028, 1, 2⟩, consultedInstitute := true, coversRequiredContent := true, compliesWithGovCode9795 := true } == false)

-- all met, a month late (P01 P02): February 2028 is after the deadline
#guard (reportDutyMet { submittedOn := some ⟨2028, 2, 1⟩, consultedInstitute := true, coversRequiredContent := true, compliesWithGovCode9795 := true } == false)

-- all met, a year late (P01 P02): after the deadline
#guard (reportDutyMet { submittedOn := some ⟨2029, 1, 1⟩, consultedInstitute := true, coversRequiredContent := true, compliesWithGovCode9795 := true } == false)

-- all met, mid 2025 (P01 P02): well before the deadline
#guard (reportDutyMet { submittedOn := some ⟨2025, 6, 15⟩, consultedInstitute := true, coversRequiredContent := true, compliesWithGovCode9795 := true } == true)

-- not submitted (P01): shall submit a report
#guard (reportDutyMet { submittedOn := none, consultedInstitute := true, coversRequiredContent := true, compliesWithGovCode9795 := true } == false)

-- no consultation (P01): must be in consultation with the Institute of Transportation Studies
#guard (reportDutyMet { submittedOn := some ⟨2027, 6, 1⟩, consultedInstitute := false, coversRequiredContent := true, compliesWithGovCode9795 := true } == false)

-- missing content (P01): report must cover crash data and the pedestrian-safety evaluation
#guard (reportDutyMet { submittedOn := some ⟨2027, 6, 1⟩, consultedInstitute := true, coversRequiredContent := false, compliesWithGovCode9795 := true } == false)

-- not Gov Code 9795 compliant (P02): shall be submitted in compliance with Section 9795
#guard (reportDutyMet { submittedOn := some ⟨2027, 6, 1⟩, consultedInstitute := true, coversRequiredContent := true, compliesWithGovCode9795 := false } == false)

-- late and no consultation (P01): two failures
#guard (reportDutyMet { submittedOn := some ⟨2028, 1, 2⟩, consultedInstitute := false, coversRequiredContent := true, compliesWithGovCode9795 := true } == false)

-- on time, nothing else (P01 P02): submission alone is not enough
#guard (reportDutyMet { submittedOn := some ⟨2028, 1, 1⟩ } == false)

-- default case (P01 P02): nothing submitted
#guard (reportDutyMet {} == false)

-- duty met, asked after repeal (P01 P02 P03): a timely report stays timely; the section itself is repealed
#guard (reportDutyMet { today := ⟨2033, 1, 1⟩, submittedOn := some ⟨2027, 12, 1⟩, consultedInstitute := true, coversRequiredContent := true, compliesWithGovCode9795 := true } == true && sectionInForce { today := ⟨2033, 1, 1⟩, submittedOn := some ⟨2027, 12, 1⟩, consultedInstitute := true, coversRequiredContent := true, compliesWithGovCode9795 := true } == false)

end CaliforniaLaw.VEH.S21949_5
