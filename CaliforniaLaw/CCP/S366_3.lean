/-!
# Code of Civil Procedure § 366.3

Status: **passed**

## The law

Stats. 2009, Ch. 348, Sec. 3 (SB 308, 2009-10 session). In force from 2010-01-01.

**P01** (a) If a person has a claim that arises from a promise or agreement with a decedent to distribution from an estate or trust or under another instrument, whether the promise or agreement was made orally or in writing, an action to enforce the claim to distribution may be commenced within one year after the date of death, and the limitations period that would have been applicable does not apply.

**P02** (b) The limitations period provided in this section for commencement of an action shall not be tolled or extended for any reason except as provided in Sections 12, 12a, and 12b of this code, and former Part 3 (commencing with Section 21300) of Division 11 of the Probate Code, as that part read prior to its repeal by Chapter 174 of the Statutes of 2008.

**P03** (c) This section applies to actions brought on claims concerning persons dying on or after the effective date of this section.
-/

/-!
## Choices made where the text is open

- "Within one year after the date of death": the rule counts the last day as the same month and day one year later (as the header says). Whether that day is included, and what happens when it falls on a holiday, is left to the computation-of-time sections.
- The effective date of the section is taken as 2010-01-01 (the header gives it); the section text itself does not state it.
- Does the tolling flag apply even when the claim would otherwise be out of time? The rule only reports extendedByListedProvision, without computing the new end date.
-/

/-!
## Points a checker marked as unclear or missing

- for a death on Feb 29, the code ends the one-year period on Feb 28 of the next year; Mar 1 is the other possible reading. The section gives no computation rule (it defers to CCP 12/12a/12b), so this is a fair choice.
- whether a claim is 'from a promise or agreement ... to distribution' is a single Bool; oral and written promises are not distinguished, which matches P01.
-/

namespace CaliforniaLaw.CCP.S366_3

/-- A calendar date. -/
structure Date where
  /-- Year, e.g. 2010. -/
  year : Nat := 0
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month 1-31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- What the section says about the time to sue on a promise to make a distribution. -/
inductive Deadline where
  /-- The section does not apply (P01, P03). -/
  | notApplicable
  /-- An action may be commenced up to and including the date one year after the date of death (P01); the date given is the same month and day one year later (Feb 29 becomes Feb 28). No tolling applies. -/
  | oneYearAfterDeath (lastDay : Date)
  /-- The one-year period applies but is tolled or extended by a provision listed in P02, so the end date depends on those provisions. -/
  | extendedByListedProvision
  deriving DecidableEq, Repr

/-- Facts for a claim to distribution based on a promise or agreement with a decedent (CCP 366.3). -/
structure Case where
  /-- P01: the claim arises from a promise or agreement with the decedent (oral or written) to a distribution from an estate or trust or under another instrument. -/
  claimFromPromiseToDistribute : Bool := false
  /-- P01, P03: date of death of the decedent. -/
  dateOfDeath : Date := {}
  /-- P02: tolling or extension applies under Sections 12, 12a or 12b of THIS code (the Code of Civil Procedure: computation of time), or under former Part 3 (commencing with Section 21300) of Division 11 of the Probate Code (as it read before repeal in 2008). Nothing else may toll. -/
  listedTollingApplies : Bool := false
  deriving DecidableEq, Repr

-- Orderable key for comparing dates.
def dateKey (d : Date) : Nat := d.year * 10000 + d.month * 100 + d.day

-- Same month and day one year later; Feb 29 becomes Feb 28.
def oneYearLater (d : Date) : Date :=
  if d.month == 2 && d.day == 29 then { year := d.year + 1, month := 2, day := 28 }
  else { year := d.year + 1, month := d.month, day := d.day }

/-- The time limit to commence the action to enforce the claim to distribution. `notApplicable` unless the claim is of the P01 kind and the death was on or after 2010-01-01 (the date this section took effect, P03; compute from `dateOfDeath`); otherwise one year after death, or `extendedByListedProvision` when P02 applies. Does NOT compute the length of any listed tolling. -/
-- (a) "an action to enforce the claim to distribution may be commenced within one year after the
-- date of death, and the limitations period that would have been applicable does not apply."
-- (b) "shall not be tolled or extended for any reason except as provided in Sections 12, 12a, and
-- 12b of this code, and former Part 3 ... of Division 11 of the Probate Code"
-- (c) "applies to actions brought on claims concerning persons dying on or after the effective date"
def deadline (c : Case) : Deadline :=
  if !c.claimFromPromiseToDistribute then Deadline.notApplicable
  else if dateKey c.dateOfDeath < 20100101 then Deadline.notApplicable
  else if c.listedTollingApplies then Deadline.extendedByListedProvision
  else Deadline.oneYearAfterDeath (oneYearLater c.dateOfDeath)

def claimOn (y m d : Nat) : Case :=
  { claimFromPromiseToDistribute := true, dateOfDeath := { year := y, month := m, day := d } }

#guard deadline {} == Deadline.notApplicable
#guard deadline (claimOn 2010 1 1) == Deadline.oneYearAfterDeath { year := 2011, month := 1, day := 1 }
#guard deadline (claimOn 2009 12 31) == Deadline.notApplicable
#guard deadline (claimOn 2010 1 2) == Deadline.oneYearAfterDeath { year := 2011, month := 1, day := 2 }
#guard deadline (claimOn 2012 2 29) == Deadline.oneYearAfterDeath { year := 2013, month := 2, day := 28 }
#guard deadline (claimOn 2011 2 28) == Deadline.oneYearAfterDeath { year := 2012, month := 2, day := 28 }
#guard deadline (claimOn 2015 12 31) == Deadline.oneYearAfterDeath { year := 2016, month := 12, day := 31 }
#guard deadline { claimOn 2015 6 1 with listedTollingApplies := true } == Deadline.extendedByListedProvision
#guard deadline { claimOn 2009 6 1 with listedTollingApplies := true } == Deadline.notApplicable
#guard deadline { dateOfDeath := { year := 2015, month := 6, day := 1 } } == Deadline.notApplicable

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- death on effective date (P01 P03): on or after effective date
#guard (deadline {claimFromPromiseToDistribute := true, dateOfDeath := ⟨2010, 1, 1⟩} == Deadline.oneYearAfterDeath ⟨2011, 1, 1⟩)

-- death day before effective date (P03): died before 2010-01-01
#guard (deadline {claimFromPromiseToDistribute := true, dateOfDeath := ⟨2009, 12, 31⟩} == Deadline.notApplicable)

-- death day after effective date (P01 P03): one year after
#guard (deadline {claimFromPromiseToDistribute := true, dateOfDeath := ⟨2010, 1, 2⟩} == Deadline.oneYearAfterDeath ⟨2011, 1, 2⟩)

-- death early 2009 (P03): before effective date
#guard (deadline {claimFromPromiseToDistribute := true, dateOfDeath := ⟨2009, 1, 1⟩} == Deadline.notApplicable)

-- mid-year death (P01): one year after
#guard (deadline {claimFromPromiseToDistribute := true, dateOfDeath := ⟨2015, 6, 15⟩} == Deadline.oneYearAfterDeath ⟨2016, 6, 15⟩)

-- end of 2010 (P01): one year after
#guard (deadline {claimFromPromiseToDistribute := true, dateOfDeath := ⟨2010, 12, 31⟩} == Deadline.oneYearAfterDeath ⟨2011, 12, 31⟩)

-- leap day death (P01): Feb 29 becomes Feb 28
#guard (deadline {claimFromPromiseToDistribute := true, dateOfDeath := ⟨2012, 2, 29⟩} == Deadline.oneYearAfterDeath ⟨2013, 2, 28⟩)

-- March in leap year (P01): one year after
#guard (deadline {claimFromPromiseToDistribute := true, dateOfDeath := ⟨2016, 3, 1⟩} == Deadline.oneYearAfterDeath ⟨2017, 3, 1⟩)

-- not a promise claim (P01): claim must arise from promise to distribute
#guard (deadline {claimFromPromiseToDistribute := false, dateOfDeath := ⟨2015, 6, 15⟩} == Deadline.notApplicable)

-- not a promise claim, tolling (P01): section does not apply
#guard (deadline {claimFromPromiseToDistribute := false, dateOfDeath := ⟨2015, 6, 15⟩, listedTollingApplies := true} == Deadline.notApplicable)

-- listed tolling (P02): listed provision extends
#guard (deadline {claimFromPromiseToDistribute := true, dateOfDeath := ⟨2015, 6, 15⟩, listedTollingApplies := true} == Deadline.extendedByListedProvision)

-- listed tolling on effective date (P02 P03): applies and tolled
#guard (deadline {claimFromPromiseToDistribute := true, dateOfDeath := ⟨2010, 1, 1⟩, listedTollingApplies := true} == Deadline.extendedByListedProvision)

-- tolling but pre-2010 death (P03): section does not apply
#guard (deadline {claimFromPromiseToDistribute := true, dateOfDeath := ⟨2009, 12, 31⟩, listedTollingApplies := true} == Deadline.notApplicable)

end CaliforniaLaw.CCP.S366_3
