/-!
# Civil Code § 1954.214

Status: **passed**

## The law

Stats. 2016, Ch. 623, Sec. 2 (SB 7, 2015-16 session). In force from 2018-01-01.

**P01** This chapter does not preclude or preempt an ordinance or regulation adopted prior to January 1, 2013, that regulates the approval of submeter types or the installation, maintenance, reading, billing, or testing of submeters and associated onsite plumbing.
-/

/-!
## Choices made where the text is open

- If an ordinance adopted before January 1, 2013 was amended after that date, does the adoption date mean the original or the amendment date? Modelled as the single `adopted` date given.
- The section says "this chapter" without naming what the chapter requires; only the saving effect is modelled, never a preemption finding.
-/

namespace CaliforniaLaw.CIV.S1954_214

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month, 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about one local ordinance or regulation (CIV 1954.214). -/
structure Case where
  /-- Date the ordinance or regulation was adopted (P01). -/
  adopted : Date := {}
  /-- Whether it regulates approval of submeter types, or installation, maintenance, reading, billing, or testing of submeters and associated onsite plumbing (P01). -/
  regulatesSubmeterSubjects : Bool := false
  deriving DecidableEq, Repr

/-- What this section decides about preemption (P01). -/
inductive PreemptionResult where
  /-- The chapter does not preclude or preempt the ordinance (adopted before January 1, 2013, on the listed subjects). -/
  | notPreempted
  /-- This section does not decide; the ordinance is not saved by it. -/
  | notDecided
  deriving DecidableEq, Repr

/-- notPreempted if adopted before January 1, 2013 and it regulates the listed submeter subjects; otherwise notDecided (the section never says the chapter preempts anything). -/
-- P01: "This chapter does not preclude or preempt an ordinance or regulation adopted prior to
-- January 1, 2013, that regulates the approval of submeter types or the installation,
-- maintenance, reading, billing, or testing of submeters and associated onsite plumbing."
-- "Prior to January 1, 2013" = year < 2013 (month and day cannot matter).
def chapterPreempts (c : Case) : PreemptionResult :=
  if c.adopted.year < 2013 ∧ c.regulatesSubmeterSubjects = true then
    PreemptionResult.notPreempted
  else
    PreemptionResult.notDecided

#guard chapterPreempts { adopted := { year := 2012, month := 12, day := 31 }, regulatesSubmeterSubjects := true } == PreemptionResult.notPreempted
#guard chapterPreempts { adopted := { year := 2013, month := 1, day := 1 }, regulatesSubmeterSubjects := true } == PreemptionResult.notDecided
#guard chapterPreempts { adopted := { year := 2012, month := 6, day := 1 }, regulatesSubmeterSubjects := false } == PreemptionResult.notDecided
#guard chapterPreempts { adopted := { year := 2013, month := 1, day := 2 }, regulatesSubmeterSubjects := true } == PreemptionResult.notDecided
#guard chapterPreempts { adopted := { year := 2000, month := 1, day := 1 }, regulatesSubmeterSubjects := true } == PreemptionResult.notPreempted
#guard chapterPreempts { adopted := { year := 2012, month := 1, day := 1 } } == PreemptionResult.notDecided
#guard chapterPreempts { adopted := { year := 2020, month := 5, day := 5 } } == PreemptionResult.notDecided
#guard chapterPreempts { adopted := { year := 2012, month := 12, day := 30 }, regulatesSubmeterSubjects := true } == PreemptionResult.notPreempted

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- adopted Dec 31 2012, submeter subject (P01): adopted prior to Jan 1 2013
#guard (chapterPreempts {adopted := {year := 2012, month := 12, day := 31}, regulatesSubmeterSubjects := true} == PreemptionResult.notPreempted)

-- adopted Jan 1 2013 (P01): not prior to Jan 1 2013
#guard (chapterPreempts {adopted := {year := 2013, month := 1, day := 1}, regulatesSubmeterSubjects := true} == PreemptionResult.notDecided)

-- adopted Jan 2 2013 (P01): after the cutoff
#guard (chapterPreempts {adopted := {year := 2013, month := 1, day := 2}, regulatesSubmeterSubjects := true} == PreemptionResult.notDecided)

-- adopted Dec 30 2012 (P01): before cutoff
#guard (chapterPreempts {adopted := {year := 2012, month := 12, day := 30}, regulatesSubmeterSubjects := true} == PreemptionResult.notPreempted)

-- adopted Dec 31 2012, other subject (P01): must regulate listed submeter subjects
#guard (chapterPreempts {adopted := {year := 2012, month := 12, day := 31}, regulatesSubmeterSubjects := false} == PreemptionResult.notDecided)

-- adopted 2000 (P01): well before cutoff
#guard (chapterPreempts {adopted := {year := 2000, month := 6, day := 15}, regulatesSubmeterSubjects := true} == PreemptionResult.notPreempted)

-- adopted 2018 (P01): after cutoff
#guard (chapterPreempts {adopted := {year := 2018, month := 1, day := 1}, regulatesSubmeterSubjects := true} == PreemptionResult.notDecided)

-- adopted 2012 June, other subject (P01): not a listed subject
#guard (chapterPreempts {adopted := {year := 2012, month := 6, day := 1}, regulatesSubmeterSubjects := false} == PreemptionResult.notDecided)

-- adopted Feb 2013, other subject (P01): neither condition
#guard (chapterPreempts {adopted := {year := 2013, month := 2, day := 1}, regulatesSubmeterSubjects := false} == PreemptionResult.notDecided)

-- adopted Nov 30 2012 (P01): before cutoff
#guard (chapterPreempts {adopted := {year := 2012, month := 11, day := 30}, regulatesSubmeterSubjects := true} == PreemptionResult.notPreempted)

-- adopted Dec 1 2013 (month later, year later) (P01): after cutoff
#guard (chapterPreempts {adopted := {year := 2013, month := 12, day := 1}, regulatesSubmeterSubjects := true} == PreemptionResult.notDecided)

-- adopted Jan 31 2012 (P01): before cutoff even though day 31 > 1
#guard (chapterPreempts {adopted := {year := 2012, month := 1, day := 31}, regulatesSubmeterSubjects := true} == PreemptionResult.notPreempted)

end CaliforniaLaw.CIV.S1954_214
