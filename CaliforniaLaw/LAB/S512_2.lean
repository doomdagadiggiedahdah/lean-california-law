/-!
# Labor Code § 512.2

Status: **passed**

## The law

Stats. 2023, Ch. 2, Sec. 1 (SB 41, 2023-24 session). In force from 2023-03-23.

**P01** (a) Notwithstanding any other provision of law, including applicable wage orders, the requirement to provide a meal or rest period pursuant to an applicable statute, regulation, ordinance, standard, or order shall not apply to an airline cabin crew employee if the employee meets either of the following conditions:

**P02** (1) The employee
is covered by a valid collective bargaining agreement under the Railway Labor Act (45 U.S.C.

**P03** Sec. 151 et seq.) and that agreement contains any provision addressing meal and rest periods for airline cabin crew employees.

**P04** (2) The employee is
part of a craft or class of employees that is represented by a labor organization pursuant to the Railway Labor Act (45 U.S.C.

**P05** Sec. 151 et seq.) but is not yet covered by a valid collective bargaining agreement described in paragraph (1).

**P06** This paragraph shall apply for the first 12 months that the craft or class of employees is represented by a labor organization and may apply for longer than the first 12 months
only if agreed upon in writing by the employer and the labor organization representing the employee’s craft or class.

**P07** (b) For purposes of this section, a collective bargaining agreement “contains any provision addressing meal and rest periods” if the agreement contains any provision providing for meal and rest periods; providing compensation in lieu of meals, or per diem, which may be in lieu of meals; or providing a recognition of a right to eat on board an aircraft during the course of a duty day.

**P08** (c) Notwithstanding any other law, commencing December 5,
2022, a person shall not file a new legal action by or on behalf of a person covered by a collective bargaining agreement meeting the requirements of paragraph (1) of subdivision (a) asserting a claim for alleged meal or rest break violations.

**P09** (d) This section shall not affect a settlement agreement or final judgment of any civil action brought by an airline cabin crew employee, or class thereof, against an employer on a claim of a meal or rest break violation.
-/

/-!
## Choices made where the text is open

- P06: "first 12 months" - I treat monthsRepresented = 12 as still inside the first 12 months. Is that right?
- P06: a written agreement to go past 12 months is taken as a plain yes/no (extendedInWriting); how long it extends and whether it can be signed late is not modelled.
- P08: I require the person to be an airline cabin crew employee as well as covered by an agreement with a meal/rest provision. The text says only "a person covered by a collective bargaining agreement meeting the requirements of paragraph (1)".
- P08: "commencing December 5, 2022" - I include December 5 itself.
- P08 bars filing; I did not model what happens to actions filed before that date or to claims after a bar (P09 only says settlements and judgments are unaffected).
- Header: no field says whether the agreement was valid on the filing date or the date of the alleged violation; I use the single coveredByValidRLACBA flag.
- monthsRepresented exactly 12 without a written extension: whether 12 months represented is still within "the first 12 months".
- Whether newActionBarred requires the person to be an airline cabin crew employee, and how a prior settlement or final judgment (P09) interacts with it.
- Paragraph (2) where the employee is also covered by a valid CBA that lacks any meal/rest provision.
-/

/-!
## Points a checker marked as unclear or missing

- monthsRepresented <= 12 counts as within 'the first 12 months'. Whether a value of 12 (a full 12 months elapsed) is still inside that period depends on how months are counted.
- newActionBarred additionally requires the person to be airline cabin crew. P08 says 'a person covered by a [paragraph (1)] agreement', and such an agreement addresses cabin crew meal periods. The extra condition is plausible but not stated.
- P09 (settlements and final judgments are unaffected) has a field, settledOrFinalJudgment, that is never used. It does not change any computed answer.
-/

namespace CaliforniaLaw.LAB.S512_2

/-- A calendar date. -/
structure CalDate where
  /-- Year. -/
  year : Nat := 0
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- An airline cabin crew employee (LAB 512.2). -/
structure Case where
  /-- P01: the person is an airline cabin crew employee. -/
  isAirlineCabinCrew : Bool := false
  /-- P02: covered by a valid collective bargaining agreement under the Railway Labor Act. -/
  coveredByValidRLACBA : Bool := false
  /-- P07: the agreement has a provision providing for meal and rest periods. -/
  cbaProvidesMealRestPeriods : Bool := false
  /-- P07: the agreement has a provision providing compensation in lieu of meals, or per diem. -/
  cbaProvidesInLieuCompensation : Bool := false
  /-- P07: the agreement recognizes a right to eat on board an aircraft during the duty day. -/
  cbaRecognizesRightToEatOnBoard : Bool := false
  /-- P04: employee is part of a craft or class represented by a labor organization under the Railway Labor Act. -/
  craftRepresentedUnderRLA : Bool := false
  /-- P05: the craft or class is not yet covered by a valid agreement of type (a)(1). -/
  notYetCoveredByCBA : Bool := false
  /-- P06: months the craft or class has been represented by the labor organization. -/
  monthsRepresented : Nat := 0
  /-- P06: employer and labor organization agreed in writing to apply the exemption beyond the first 12 months. -/
  extendedInWriting : Bool := false
  /-- P08: date a new legal action is filed. -/
  filingDate : CalDate := {}
  /-- P08: the action asserts a claim for alleged meal or rest break violations. -/
  claimIsMealOrRestBreak : Bool := false
  /-- P09: the claim is already the subject of a settlement agreement or final judgment. -/
  settledOrFinalJudgment : Bool := false
  deriving DecidableEq, Repr

/-- True if the meal and rest period requirement does not apply to this employee (P01-P07). -/
-- P01: "Notwithstanding any other provision of law, including applicable wage orders, the requirement to provide a meal or rest period ... shall not apply to an airline cabin crew employee if the employee meets either of the following conditions:"
-- P02/P03: "(1) The employee is covered by a valid collective bargaining agreement under the Railway Labor Act ... and that agreement contains any provision addressing meal and rest periods for airline cabin crew employees."
-- P04/P05: "(2) The employee is part of a craft or class of employees that is represented by a labor organization pursuant to the Railway Labor Act ... but is not yet covered by a valid collective bargaining agreement described in paragraph (1)."
-- P06: "This paragraph shall apply for the first 12 months that the craft or class of employees is represented ... and may apply for longer than the first 12 months only if agreed upon in writing by the employer and the labor organization ..."
-- P07: "'contains any provision addressing meal and rest periods' if the agreement contains any provision providing for meal and rest periods; providing compensation in lieu of meals, or per diem ...; or providing a recognition of a right to eat on board an aircraft during the course of a duty day."
-- Plain reading: "first 12 months" includes monthsRepresented = 12.
def requirementExempt (c : Case) : Bool :=
  let anyProvision := c.cbaProvidesMealRestPeriods || c.cbaProvidesInLieuCompensation || c.cbaRecognizesRightToEatOnBoard
  let cond1 := c.coveredByValidRLACBA && anyProvision
  let cond2 := c.craftRepresentedUnderRLA && c.notYetCoveredByCBA && (decide (c.monthsRepresented ≤ 12) || c.extendedInWriting)
  c.isAirlineCabinCrew && (cond1 || cond2)

/-- True if filing the new action asserting a meal or rest break violation is prohibited under P08 (filed on or after December 5, 2022, by or on behalf of a person covered by an (a)(1) agreement). Does not cover settlements or judgments (P09). -/
-- P08: "Notwithstanding any other law, commencing December 5, 2022, a person shall not file a new legal action by or on behalf of a person covered by a collective bargaining agreement meeting the requirements of paragraph (1) of subdivision (a) asserting a claim for alleged meal or rest break violations."
-- Plain reading: the person must also be an airline cabin crew employee (paragraph (1) concerns them).
def newActionBarred (c : Case) : Bool :=
  let anyProvision := c.cbaProvidesMealRestPeriods || c.cbaProvidesInLieuCompensation || c.cbaRecognizesRightToEatOnBoard
  let d := c.filingDate
  let onOrAfter := decide (d.year > 2022 ∨ (d.year = 2022 ∧ (d.month > 12 ∨ (d.month = 12 ∧ d.day ≥ 5))))
  c.isAirlineCabinCrew && c.coveredByValidRLACBA && anyProvision && c.claimIsMealOrRestBreak && onOrAfter

def tBase : Case :=
  { isAirlineCabinCrew := true, coveredByValidRLACBA := true, cbaProvidesMealRestPeriods := true,
    claimIsMealOrRestBreak := true, filingDate := { year := 2022, month := 12, day := 5 } }

#guard requirementExempt tBase = true
#guard requirementExempt { tBase with isAirlineCabinCrew := false } = false
#guard requirementExempt { tBase with cbaProvidesMealRestPeriods := false } = false
#guard requirementExempt { tBase with cbaProvidesMealRestPeriods := false, cbaProvidesInLieuCompensation := true } = true
#guard requirementExempt { tBase with cbaProvidesMealRestPeriods := false, cbaRecognizesRightToEatOnBoard := true } = true
#guard requirementExempt { tBase with coveredByValidRLACBA := false } = false
#guard requirementExempt { isAirlineCabinCrew := true, craftRepresentedUnderRLA := true, notYetCoveredByCBA := true, monthsRepresented := 12 } = true
#guard requirementExempt { isAirlineCabinCrew := true, craftRepresentedUnderRLA := true, notYetCoveredByCBA := true, monthsRepresented := 13 } = false
#guard requirementExempt { isAirlineCabinCrew := true, craftRepresentedUnderRLA := true, notYetCoveredByCBA := true, monthsRepresented := 13, extendedInWriting := true } = true
#guard requirementExempt { isAirlineCabinCrew := true, craftRepresentedUnderRLA := true, notYetCoveredByCBA := false, monthsRepresented := 3 } = false
#guard newActionBarred tBase = true
#guard newActionBarred { tBase with filingDate := { year := 2022, month := 12, day := 4 } } = false
#guard newActionBarred { tBase with filingDate := { year := 2023, month := 1, day := 1 } } = true
#guard newActionBarred { tBase with claimIsMealOrRestBreak := false } = false
#guard newActionBarred { tBase with cbaProvidesMealRestPeriods := false } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- CBA with meal/rest provision (P01 P02 P03 P07): condition (1) met
#guard (requirementExempt {isAirlineCabinCrew := true, coveredByValidRLACBA := true, cbaProvidesMealRestPeriods := true} == true)

-- CBA with per diem provision only (P02 P07): per diem counts as addressing meal and rest
#guard (requirementExempt {isAirlineCabinCrew := true, coveredByValidRLACBA := true, cbaProvidesInLieuCompensation := true} == true)

-- CBA with right to eat on board only (P02 P07): right to eat on board counts
#guard (requirementExempt {isAirlineCabinCrew := true, coveredByValidRLACBA := true, cbaRecognizesRightToEatOnBoard := true} == true)

-- CBA with no relevant provision (P02 P03 P07): agreement must contain a provision addressing meal and rest
#guard (requirementExempt {isAirlineCabinCrew := true, coveredByValidRLACBA := true} == false)

-- not cabin crew (P01): applies only to airline cabin crew employees
#guard (requirementExempt {isAirlineCabinCrew := false, coveredByValidRLACBA := true, cbaProvidesMealRestPeriods := true} == false)

-- represented, no CBA yet, month 6 (P04 P05 P06): within first 12 months
#guard (requirementExempt {isAirlineCabinCrew := true, craftRepresentedUnderRLA := true, notYetCoveredByCBA := true, monthsRepresented := 6} == true)

-- represented, no CBA yet, month 11 (P06): within first 12 months
#guard (requirementExempt {isAirlineCabinCrew := true, craftRepresentedUnderRLA := true, notYetCoveredByCBA := true, monthsRepresented := 11} == true)

-- represented, no CBA yet, month 13, no written extension (P06): beyond 12 months only if agreed in writing
#guard (requirementExempt {isAirlineCabinCrew := true, craftRepresentedUnderRLA := true, notYetCoveredByCBA := true, monthsRepresented := 13} == false)

-- represented, month 13, written extension (P06): extended in writing
#guard (requirementExempt {isAirlineCabinCrew := true, craftRepresentedUnderRLA := true, notYetCoveredByCBA := true, monthsRepresented := 13, extendedInWriting := true} == true)

-- represented, month 30, written extension (P06): extended in writing
#guard (requirementExempt {isAirlineCabinCrew := true, craftRepresentedUnderRLA := true, notYetCoveredByCBA := true, monthsRepresented := 30, extendedInWriting := true} == true)

-- not represented (P04): must be represented by labor organization
#guard (requirementExempt {isAirlineCabinCrew := true, craftRepresentedUnderRLA := false, notYetCoveredByCBA := true, monthsRepresented := 3} == false)

-- represented, nothing else (P04 P05): neither condition met
#guard (requirementExempt {isAirlineCabinCrew := true, craftRepresentedUnderRLA := true, notYetCoveredByCBA := false, monthsRepresented := 3} == false)

-- action filed Dec 5 2022 (P08): commencing December 5, 2022
#guard (newActionBarred {isAirlineCabinCrew := true, coveredByValidRLACBA := true, cbaProvidesMealRestPeriods := true, filingDate := {year := 2022, month := 12, day := 5}, claimIsMealOrRestBreak := true} == true)

-- action filed Dec 4 2022 (P08): before the start date
#guard (newActionBarred {isAirlineCabinCrew := true, coveredByValidRLACBA := true, cbaProvidesMealRestPeriods := true, filingDate := {year := 2022, month := 12, day := 4}, claimIsMealOrRestBreak := true} == false)

-- action filed Dec 6 2022 (P08): after start date
#guard (newActionBarred {isAirlineCabinCrew := true, coveredByValidRLACBA := true, cbaProvidesMealRestPeriods := true, filingDate := {year := 2022, month := 12, day := 6}, claimIsMealOrRestBreak := true} == true)

-- action filed Jan 1 2023 (P08): after start date
#guard (newActionBarred {isAirlineCabinCrew := true, coveredByValidRLACBA := true, cbaProvidesInLieuCompensation := true, filingDate := {year := 2023, month := 1, day := 1}, claimIsMealOrRestBreak := true} == true)

-- action filed Nov 30 2022 (P08): before start date
#guard (newActionBarred {isAirlineCabinCrew := true, coveredByValidRLACBA := true, cbaProvidesMealRestPeriods := true, filingDate := {year := 2022, month := 11, day := 30}, claimIsMealOrRestBreak := true} == false)

-- action filed Dec 10 2021 (P08): earlier year
#guard (newActionBarred {isAirlineCabinCrew := true, coveredByValidRLACBA := true, cbaProvidesMealRestPeriods := true, filingDate := {year := 2021, month := 12, day := 10}, claimIsMealOrRestBreak := true} == false)

-- not a meal/rest claim (P08): bar covers meal or rest break claims
#guard (newActionBarred {isAirlineCabinCrew := true, coveredByValidRLACBA := true, cbaProvidesMealRestPeriods := true, filingDate := {year := 2023, month := 6, day := 1}, claimIsMealOrRestBreak := false} == false)

-- only represented, no CBA (P08 P04): bar covers persons under a paragraph (1) agreement only
#guard (newActionBarred {isAirlineCabinCrew := true, craftRepresentedUnderRLA := true, notYetCoveredByCBA := true, monthsRepresented := 3, filingDate := {year := 2023, month := 6, day := 1}, claimIsMealOrRestBreak := true} == false)

-- CBA without meal provision (P08 P07): agreement does not meet paragraph (1)
#guard (newActionBarred {isAirlineCabinCrew := true, coveredByValidRLACBA := true, filingDate := {year := 2023, month := 6, day := 1}, claimIsMealOrRestBreak := true} == false)

end CaliforniaLaw.LAB.S512_2
