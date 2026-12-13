/-!
# Code of Civil Procedure § 340

Status: **passed**

## The law

Stats. 2002, Ch. 448, Sec. 3 (SB 688, 2001-02 session). In force from 2003-01-01.

**P01** Within one year:
(a) An action upon a statute for a penalty or forfeiture, if the action is given to an individual, or to an individual and the state, except if the statute imposing it prescribes a different limitation.

**P02** (b) An action upon a statute for a forfeiture or penalty to the people of this state.

**P03** (c) An action for libel, slander, false imprisonment, seduction of a
person below the age of legal consent, or by a depositor against a bank for the payment of a forged or raised check, or a check that bears a forged or unauthorized endorsement, or against any person who boards or feeds an animal or fowl or who engages in the practice of veterinary medicine as defined in Section 4826 of the Business and Professions Code, for that person’s neglect resulting in injury or death to an animal or fowl in the course of boarding or feeding the animal or fowl or in the course of the practice of veterinary medicine on that animal or fowl.

**P04** (d) An action against an officer to recover damages for the seizure of any property for a statutory forfeiture to the state, or for the detention of, or injury to property so seized, or for damages done to any person in making that seizure.

**P05** (e) An action by a good faith improver for relief under Chapter 10 (commencing with
Section 871.1) of Title 10 of Part 2.

**P06** The time begins to run from the date upon which the good faith improver discovers that the good faith improver is not the owner of the land upon which the improvements have been made.
-/

/-!
## Choices made where the text is open

- "Within one year" is read as: filed on or before the same month and day one year after the start date. A Feb 29 start date is not adjusted. Please confirm.
- The exception "except if the statute imposing it prescribes a different limitation" is read as attaching to subdivision (a) only, not (b).
- Only the discovery date (not accrual) starts the clock for a good faith improver, per the second sentence of subdivision (e).
- Tolling and other limitation periods are outside this section and not modelled.
- Filing on the exact one-year anniversary of the start date: the section does not say how "within one year" is counted, so whether the anniversary day itself is in time is not settled by the words.
- Filing dated before the start date: not addressed.
-/

/-!
## Points a checker marked as unclear or missing

- The section gives no start date except for (e). The code uses an accrual date for the other branches, which is a fair default.
- When the start date is Feb 29, the anniversary is compared as a non-existent Feb 29, so the last good day is Feb 28. The section does not resolve this.
-/

namespace CaliforniaLaw.CCP.S340

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 2000
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month 1-31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Kind of action (P01-P05). -/
inductive ActionKind where
  /-- Action upon a statute for a penalty or forfeiture given to an individual, or to an individual and the state (P01). -/
  | penaltyToIndividual
  /-- Action upon a statute for a forfeiture or penalty to the people of California (P02). -/
  | penaltyToState
  /-- Libel, slander, false imprisonment, or seduction of a person below the age of legal consent (P03). -/
  | libelSlanderEtc
  /-- Depositor against a bank for payment of a forged or raised check or one with a forged or unauthorized endorsement (P03). -/
  | forgedCheck
  /-- Against a person who boards or feeds an animal or fowl, or practices veterinary medicine, for neglect causing injury or death to the animal (P03). -/
  | animalNeglect
  /-- Against an officer for damages for seizure of property for a statutory forfeiture to the state, or detention of or injury to it, or damages to a person in the seizure (P04). -/
  | officerSeizure
  /-- By a good faith improver for relief under CCP Title 10 of Part 2, Chapter 10 (P05). -/
  | goodFaithImprover
  /-- Any other action not listed here. -/
  | other
  deriving DecidableEq, Repr

/-- An action and its dates. -/
structure Case where
  /-- Kind of action (P01-P05). -/
  kind : ActionKind := .other
  /-- For penaltyToIndividual: the statute imposing the penalty prescribes a different limitation (P01). -/
  statutePrescribesDifferentLimit : Bool := false
  /-- Date the cause of action accrued (the normal start) (P01-P05). -/
  accrued : Date := {}
  /-- For goodFaithImprover: date the improver discovers they are not the owner of the land; time runs from this date instead (P06). -/
  improverDiscovered : Date := {}
  /-- Date the action was filed. -/
  filed : Date := {}
  deriving DecidableEq, Repr

/-- Helper: a sortable number for a date. -/
def dateKey (d : Date) : Nat := d.year * 10000 + d.month * 100 + d.day

/-- Helper: same month and day, n years later (Feb 29 not adjusted; see the open points above). -/
def addYears (d : Date) (n : Nat) : Date := { d with year := d.year + n }

/-- Number of years allowed to file under this section: 1 if the section sets a one-year period for the action, 0 if this section does not apply. Does NOT cover tolling or other periods. -/
/- "Within one year: (a) An action upon a statute for a penalty or forfeiture, if the action is
   given to an individual, or to an individual and the state, except if the statute imposing it
   prescribes a different limitation. (b) ... forfeiture or penalty to the people of this state.
   (c) libel, slander, false imprisonment, seduction ..., forged check ..., animal neglect ...
   (d) action against an officer ... (e) action by a good faith improver ..."
   The "except" attaches only to (a). -/
def limitationYears (c : Case) : Nat :=
  match c.kind with
  | ActionKind.penaltyToIndividual => if c.statutePrescribesDifferentLimit then 0 else 1
  | ActionKind.other => 0
  | _ => 1

/-- Helper: the date the one-year period starts. -/
/- (e)/P06 "The time begins to run from the date upon which the good faith improver discovers
   that the good faith improver is not the owner of the land". Others run from accrual. -/
def startDate (c : Case) : Date :=
  match c.kind with
  | ActionKind.goodFaithImprover => c.improverDiscovered
  | _ => c.accrued

/-- Whether the action was filed within the one-year period of this section (1 = within one year of the start date, 0 = too late or section does not apply). Start date is accrual, or discovery date for a good faith improver (P06). -/
/- "Within one year" - filed on or before the first anniversary of the start date. -/
def filedInTime (c : Case) : Nat :=
  if limitationYears c == 1 && decide (dateKey c.filed ≤ dateKey (addYears (startDate c) 1)) then 1 else 0

#guard limitationYears ({ kind := ActionKind.libelSlanderEtc } : Case) == 1
#guard limitationYears ({ kind := ActionKind.other } : Case) == 0
#guard limitationYears ({ kind := ActionKind.penaltyToIndividual } : Case) == 1
#guard limitationYears ({ kind := ActionKind.penaltyToIndividual, statutePrescribesDifferentLimit := true } : Case) == 0
#guard limitationYears ({ kind := ActionKind.penaltyToState, statutePrescribesDifferentLimit := true } : Case) == 1
#guard filedInTime ({ kind := ActionKind.libelSlanderEtc, accrued := { year := 2020, month := 5, day := 1 }, filed := { year := 2021, month := 5, day := 1 } } : Case) == 1
#guard filedInTime ({ kind := ActionKind.libelSlanderEtc, accrued := { year := 2020, month := 5, day := 1 }, filed := { year := 2021, month := 5, day := 2 } } : Case) == 0
#guard filedInTime ({ kind := ActionKind.forgedCheck, accrued := { year := 2020, month := 5, day := 1 }, filed := { year := 2021, month := 4, day := 30 } } : Case) == 1
#guard filedInTime ({ kind := ActionKind.goodFaithImprover, accrued := { year := 2010, month := 1, day := 1 }, improverDiscovered := { year := 2022, month := 3, day := 10 }, filed := { year := 2023, month := 3, day := 10 } } : Case) == 1
#guard filedInTime ({ kind := ActionKind.goodFaithImprover, accrued := { year := 2010, month := 1, day := 1 }, improverDiscovered := { year := 2022, month := 3, day := 10 }, filed := { year := 2023, month := 3, day := 11 } } : Case) == 0
#guard filedInTime ({ kind := ActionKind.other, accrued := { year := 2020, month := 5, day := 1 }, filed := { year := 2020, month := 5, day := 2 } } : Case) == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- penalty to individual (P01): (a)
#guard (limitationYears {kind := .penaltyToIndividual} == 1)

-- penalty to individual, statute sets other limit (P01): exception in (a)
#guard (limitationYears {kind := .penaltyToIndividual, statutePrescribesDifferentLimit := true} == 0)

-- penalty to state (P02): (b)
#guard (limitationYears {kind := .penaltyToState} == 1)

-- penalty to state, flag set (P02): (b) has no different-limit exception
#guard (limitationYears {kind := .penaltyToState, statutePrescribesDifferentLimit := true} == 1)

-- libel (P03): (c)
#guard (limitationYears {kind := .libelSlanderEtc} == 1)

-- forged check (P03): (c)
#guard (limitationYears {kind := .forgedCheck} == 1)

-- animal neglect (P03): (c)
#guard (limitationYears {kind := .animalNeglect} == 1)

-- officer seizure (P04): (d)
#guard (limitationYears {kind := .officerSeizure} == 1)

-- good faith improver (P05): (e)
#guard (limitationYears {kind := .goodFaithImprover} == 1)

-- other action (P01-P05): not listed
#guard (limitationYears {kind := .other} == 0)

-- libel filed one day before anniversary (P03): within one year
#guard (filedInTime {kind := .libelSlanderEtc, accrued := {year := 2020, month := 3, day := 15}, filed := {year := 2021, month := 3, day := 14}} == 1)

-- libel filed one day after anniversary (P03): more than one year
#guard (filedInTime {kind := .libelSlanderEtc, accrued := {year := 2020, month := 3, day := 15}, filed := {year := 2021, month := 3, day := 16}} == 0)

-- libel filed same day (P03): within one year
#guard (filedInTime {kind := .libelSlanderEtc, accrued := {year := 2020, month := 3, day := 15}, filed := {year := 2020, month := 3, day := 15}} == 1)

-- forged check two years late (P03): two years
#guard (filedInTime {kind := .forgedCheck, accrued := {year := 2018, month := 5, day := 10}, filed := {year := 2020, month := 5, day := 10}} == 0)

-- improver within year of discovery (P05 P06): time runs from discovery
#guard (filedInTime {kind := .goodFaithImprover, accrued := {year := 2015, month := 6, day := 1}, improverDiscovered := {year := 2020, month := 6, day := 1}, filed := {year := 2021, month := 5, day := 31}} == 1)

-- improver day after discovery anniversary (P05 P06): more than a year after discovery
#guard (filedInTime {kind := .goodFaithImprover, accrued := {year := 2015, month := 6, day := 1}, improverDiscovered := {year := 2020, month := 6, day := 1}, filed := {year := 2021, month := 6, day := 2}} == 0)

-- improver late from accrual but timely from discovery (P06): discovery date governs
#guard (filedInTime {kind := .goodFaithImprover, accrued := {year := 2020, month := 1, day := 10}, improverDiscovered := {year := 2022, month := 1, day := 10}, filed := {year := 2022, month := 6, day := 1}} == 1)

-- other action filed next day (P01-P05): section does not apply
#guard (filedInTime {kind := .other, accrued := {year := 2020, month := 3, day := 15}, filed := {year := 2020, month := 3, day := 16}} == 0)

-- penalty to individual with different limit, filed quickly (P01): section does not apply
#guard (filedInTime {kind := .penaltyToIndividual, statutePrescribesDifferentLimit := true, accrued := {year := 2020, month := 3, day := 15}, filed := {year := 2020, month := 4, day := 15}} == 0)

-- officer seizure within year (P04): within one year
#guard (filedInTime {kind := .officerSeizure, accrued := {year := 2020, month := 3, day := 15}, filed := {year := 2020, month := 12, day := 1}} == 1)

end CaliforniaLaw.CCP.S340
