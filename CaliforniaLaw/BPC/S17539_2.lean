/-!
# Business and Professions Code § 17539.2

Status: **passed**

## The law

Stats. 1974, Ch. 1152. In force from between 1974-01-01 and 1976-01-01 (exact day not in files).

**P01** Every person who conducts any contest shall:

**P02** (a) Clearly and conspicuously disclose on each entry blank the deadline for submission of that entry.

**P03** (b) Refund all money or other consideration to contestants requesting such refund in writing within one year of payment and who are unable to participate in any aspect of any contest through no fault of the contestant.

**P04** (c) At the conclusion of the contest send to all entrants upon their request
the names of all winners, the prize or prizes won by each, the correct solution to each puzzle and the winning solutions to each puzzle (if different from the correct solution).

**P05** (d) Maintain for no less than two years after all prizes are awarded all the following:

**P06** (1) Copies of all contest solicitations and puzzles.

**P07** (2) All puzzles and correspondence sent by a contestant or copies or records disclosing details thereof and records of replies thereto.

**P08** (3) Adequate records which disclose the names and addresses of all contestants, the approximate date each contestant was sent each puzzle or game, the number of prizes awarded, the method of selecting winners, the names and addresses of the winners, and facts upon which all representations or disclosures
made in connection with the contest are based and from which the validity of the representations or disclosures can be determined.
-/

/-!
## Choices made where the text is open

- "Within one year of payment": I treated the one-year anniversary day as inclusive, and a request dated before payment as not qualifying. Is that right?
- A payment on Feb 29 has no anniversary in a non-leap year. I did not adjust for this. How should it be handled?
- "Unable to participate in any aspect": I read it as unable in at least one aspect (as the header says). Is that right?
- "No less than two years after all prizes are awarded": I read the duty as lasting through the two-year anniversary of the last prize date, inclusive. Is that right?
- "Clearly and conspicuously" is taken as a given fact (deadlineDisclosedOnEntryBlank). Who decides it?
- The (c) duty is read as arising only once the contest has concluded and the entrant has asked. No deadline for sending is stated in the text.
- The (c) duty is read as covering every entrant, not only those who took part in all aspects.
- The section's in-force date is not exact. The rules do not depend on it.
- A refund request made exactly on the one-year anniversary of payment: whether that is "within one year".
- Payment on February 29 and how the one-year / two-year anniversaries fall.
-/

/-!
## Points a checker marked as unclear or missing

- P03 'unable to participate in any aspect of any contest' — code reads it as unable in at least one aspect; it could also mean unable to take part in any aspect at all. Both are fair readings.
- P03 one year from a Feb 29 payment — addYears gives 'Feb 29' of a non-leap year, so a request on Mar 1 of the next year is refused. Whether Mar 1 is still 'within one year' is open.
- P03 a request made before payment is treated as not 'within one year of payment'. That is a fair reading.
- P04 contents (winners, prizes, correct and winning solutions) and P06-P08 record categories are not modelled; only whether the duty exists or applies is modelled.
-/

namespace CaliforniaLaw.BPC.S17539_2

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about a contest operator and a contestant (P01-P08). -/
structure Case where
  /-- Each entry blank clearly and conspicuously discloses the deadline for submission (P02). -/
  deadlineDisclosedOnEntryBlank : Bool := true
  /-- Contestant asked for a refund in writing (P03). -/
  refundRequestedInWriting : Bool := false
  /-- Date of payment of the money or other consideration (P03). -/
  paymentDate : Date := {}
  /-- Date of the written refund request (P03). -/
  refundRequestDate : Date := {}
  /-- The contestant is unable to participate in at least one aspect of the contest (even if able to
  take part in other aspects) (P03). -/
  unableToParticipateInSomeAspect : Bool := false
  /-- The inability is the contestant's own fault (P03). -/
  inabilityContestantsFault : Bool := false
  /-- The contest has concluded (P04). -/
  contestConcluded : Bool := false
  /-- The entrant asked for the winners, prizes, and solutions list (P04). -/
  entrantRequestedResults : Bool := false
  /-- All prizes have been awarded (P05). -/
  allPrizesAwarded : Bool := false
  /-- Date the last prize was awarded; meaningful only if `allPrizesAwarded` (P05). -/
  lastPrizeDate : Date := {}
  /-- The date on which the question is asked (P05). -/
  today : Date := {}
  deriving DecidableEq, Repr

/-- Helper: a date as a comparable number (year, month, day). -/
def dateKey (d : Date) : Nat := d.year * 10000 + d.month * 100 + d.day

/-- Helper: the same month and day, `n` years later. (A Feb 29 anniversary is not adjusted; see questions.) -/
def addYears (d : Date) (n : Nat) : Date := { d with year := d.year + n }

/-- "(b) Refund all money or other consideration to contestants requesting such refund in writing within
one year of payment and who are unable to participate in any aspect of any contest through no fault of
the contestant."
Reading: "any aspect" = unable in at least one aspect (per header); request must not precede payment
and must be no later than the one-year anniversary of payment (inclusive). -/
def refundOwed (c : Case) : Bool :=
  c.refundRequestedInWriting
  && dateKey c.paymentDate ≤ dateKey c.refundRequestDate
  && dateKey c.refundRequestDate ≤ dateKey (addYears c.paymentDate 1)
  && c.unableToParticipateInSomeAspect
  && !c.inabilityContestantsFault

/-- "(d) Maintain for no less than two years after all prizes are awarded all the following: (1) Copies of
all contest solicitations and puzzles. (2) All puzzles and correspondence ... (3) Adequate records ..."
Reading: must be kept until all prizes awarded, then through the two-year anniversary of the last prize
date, inclusive. -/
def recordsMustBeKept (c : Case) : Bool :=
  if c.allPrizesAwarded then
    dateKey c.today ≤ dateKey (addYears c.lastPrizeDate 2)
  else true

/-- "(c) At the conclusion of the contest send to all entrants upon their request the names of all winners,
the prize or prizes won by each, the correct solution to each puzzle and the winning solutions ..." -/
def resultsMustBeSent (c : Case) : Bool :=
  c.contestConcluded && c.entrantRequestedResults

/-- "(a) Clearly and conspicuously disclose on each entry blank the deadline for submission of that entry." -/
def entryBlankCompliant (c : Case) : Bool :=
  c.deadlineDisclosedOnEntryBlank

-- Tests
def mkD (y m d : Nat) : Date := { year := y, month := m, day := d }

def refundCase (w u f : Bool) (p r : Date) : Case :=
  { refundRequestedInWriting := w, unableToParticipateInSomeAspect := u,
    inabilityContestantsFault := f, paymentDate := p, refundRequestDate := r }

def keepCase (a : Bool) (l t : Date) : Case :=
  { allPrizesAwarded := a, lastPrizeDate := l, today := t }

#guard refundOwed (refundCase true true false (mkD 2020 3 1) (mkD 2021 3 1))
#guard !refundOwed (refundCase true true false (mkD 2020 3 1) (mkD 2021 3 2))
#guard refundOwed (refundCase true true false (mkD 2020 3 1) (mkD 2021 2 28))
#guard !refundOwed (refundCase false true false (mkD 2020 3 1) (mkD 2020 4 1))
#guard !refundOwed (refundCase true true true (mkD 2020 3 1) (mkD 2020 4 1))
#guard !refundOwed (refundCase true false false (mkD 2020 3 1) (mkD 2020 4 1))
#guard recordsMustBeKept (keepCase false (mkD 0 1 1) (mkD 2030 1 1))
#guard recordsMustBeKept (keepCase true (mkD 2020 5 5) (mkD 2022 5 5))
#guard !recordsMustBeKept (keepCase true (mkD 2020 5 5) (mkD 2022 5 6))
#guard recordsMustBeKept (keepCase true (mkD 2020 5 5) (mkD 2022 5 4))
#guard resultsMustBeSent { contestConcluded := true, entrantRequestedResults := true }
#guard !resultsMustBeSent { contestConcluded := false, entrantRequestedResults := true }
#guard !resultsMustBeSent { contestConcluded := true, entrantRequestedResults := false }
#guard entryBlankCompliant { deadlineDisclosedOnEntryBlank := true }
#guard !entryBlankCompliant { deadlineDisclosedOnEntryBlank := false }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- refund: request same day as payment (P03): written, within a year, unable, not at fault
#guard (refundOwed {refundRequestedInWriting := true, paymentDate := {year := 2020, month := 3, day := 15}, refundRequestDate := {year := 2020, month := 3, day := 15}, unableToParticipateInSomeAspect := true} == true)

-- refund: day before anniversary (P03): within one year
#guard (refundOwed {refundRequestedInWriting := true, paymentDate := {year := 2020, month := 3, day := 15}, refundRequestDate := {year := 2021, month := 3, day := 14}, unableToParticipateInSomeAspect := true} == true)

-- refund: day after anniversary (P03): more than one year after payment
#guard (refundOwed {refundRequestedInWriting := true, paymentDate := {year := 2020, month := 3, day := 15}, refundRequestDate := {year := 2021, month := 3, day := 16}, unableToParticipateInSomeAspect := true} == false)

-- refund: two years later (P03): late
#guard (refundOwed {refundRequestedInWriting := true, paymentDate := {year := 2020, month := 3, day := 15}, refundRequestDate := {year := 2022, month := 1, day := 1}, unableToParticipateInSomeAspect := true} == false)

-- refund: not in writing (P03): request must be in writing
#guard (refundOwed {paymentDate := {year := 2020, month := 3, day := 15}, refundRequestDate := {year := 2020, month := 4, day := 1}, unableToParticipateInSomeAspect := true} == false)

-- refund: own fault (P03): must be through no fault of contestant
#guard (refundOwed {refundRequestedInWriting := true, paymentDate := {year := 2020, month := 3, day := 15}, refundRequestDate := {year := 2020, month := 4, day := 1}, unableToParticipateInSomeAspect := true, inabilityContestantsFault := true} == false)

-- refund: able to participate (P03): not unable to participate
#guard (refundOwed {refundRequestedInWriting := true, paymentDate := {year := 2020, month := 3, day := 15}, refundRequestDate := {year := 2020, month := 4, day := 1}} == false)

-- records: prizes not all awarded (P05): two-year clock starts only after all prizes awarded
#guard (recordsMustBeKept {today := {year := 2030, month := 1, day := 1}} == true)

-- records: exactly two years (P05): no less than two years, inclusive
#guard (recordsMustBeKept {allPrizesAwarded := true, lastPrizeDate := {year := 2020, month := 6, day := 10}, today := {year := 2022, month := 6, day := 10}} == true)

-- records: day before two years (P05): within two years
#guard (recordsMustBeKept {allPrizesAwarded := true, lastPrizeDate := {year := 2020, month := 6, day := 10}, today := {year := 2022, month := 6, day := 9}} == true)

-- records: day after two years (P05): more than two years after
#guard (recordsMustBeKept {allPrizesAwarded := true, lastPrizeDate := {year := 2020, month := 6, day := 10}, today := {year := 2022, month := 6, day := 11}} == false)

-- records: three years after (P05): past two years
#guard (recordsMustBeKept {allPrizesAwarded := true, lastPrizeDate := {year := 2020, month := 6, day := 10}, today := {year := 2023, month := 6, day := 10}} == false)

-- results: concluded and requested (P04): at conclusion, upon request
#guard (resultsMustBeSent {contestConcluded := true, entrantRequestedResults := true} == true)

-- results: not requested (P04): only upon request
#guard (resultsMustBeSent {contestConcluded := true} == false)

-- results: not concluded (P04): at conclusion of the contest
#guard (resultsMustBeSent {entrantRequestedResults := true} == false)

-- entry blank discloses deadline (P02): deadline disclosed
#guard (entryBlankCompliant {deadlineDisclosedOnEntryBlank := true} == true)

-- entry blank lacks deadline (P02): must disclose deadline
#guard (entryBlankCompliant {deadlineDisclosedOnEntryBlank := false} == false)

end CaliforniaLaw.BPC.S17539_2
