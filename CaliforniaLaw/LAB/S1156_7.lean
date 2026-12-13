/-!
# Labor Code § 1156.7

Status: **passed**

## The law

Stats. 1975, 3 Ex. Sess., Ch. 1. In force from between 1975-01-01 and 1977-01-01 (exact day not in files).

**P01** (a) No collective-bargaining agreement executed prior to the effective date of this chapter shall bar a petition for an election.

**P02** (b) A collective-bargaining agreement executed by an employer and a labor organization certified as the exclusive bargaining representative of his employees pursuant to this chapter shall be a bar to a petition for an election among such employees for the term of the agreement, but in any event such bar shall not exceed three years, provided that both the following conditions are met:

**P03** (1) The agreement is in writing and executed by all parties thereto.

**P04** (2) It incorporates the substantive terms and conditions of employment of such employees.

**P05** (c) Upon the filing with the board by an employee or group of employees of a petition signed by 30 percent or more of the agricultural employees in a bargaining unit represented by a certified labor organization which is a party to a valid collective-bargaining agreement, requesting that such labor organization be decertified, the board shall conduct an election by secret ballot pursuant to the applicable provisions of this chapter, and shall certify the results to such labor organization and employer.

**P06** However, such a petition shall not be deemed timely unless it is filed during the year preceding the expiration of a collective-bargaining agreement which would otherwise bar the holding of an election, and when the number of agricultural employees is not less than 50 percent of the employer’s peak agricultural employment for the current calendar year.

**P07** (d) Upon the filing with the board of a signed petition by an agricultural employee or group of agricultural employees, or any individual or labor organization acting in their behalf, accompanied by authorization cards signed by a majority of the employees in an appropriate bargaining unit, and alleging all the conditions of paragraphs (1), (2), and (3), the board shall immediately investigate such petition and, if it has reasonable cause to believe that a bona fide question of representation exists, it shall direct an election by secret ballot pursuant to the applicable provisions of this chapter:

**P08** (1) That the number of agricultural employees currently employed by the employer named in the petition, as determined from his payroll immediately preceding the filing of the petition, is not less than 50 percent of his peak agricultural employment for the current calendar year.

**P09** (2) That no valid election pursuant to this section has been conducted among the agricultural employees of the employer named in the petition within the 12 months immediately preceding the filing thereof.

**P10** (3) That a labor organization, certified for an appropriate unit, has a collective-bargaining agreement with the employer which would otherwise bar the holding of an election and that this agreement will expire within the next 12 months.
-/

/-!
## Choices made where the text is open

- P02 "shall not exceed three years": read as the bar lasting through the third anniversary of execution, inclusive. Confirm.
- P06 "during the year preceding the expiration": read as the 12 months up to and including the stated term end date; boundaries inclusive.
- P10 "will expire within the next 12 months": read as term end on or after the filing date and no later than one year after it.
- P09 "within the 12 months immediately preceding the filing": an election exactly one year before filing counts as within.
- P07 "majority of the employees": read as more than half of the unit size.
- P10 and P07: the (d) petition rule also requires the agreement to still bar on the petition date (agreementBars), so an agreement past three years does not count even if its stated term has not ended. Confirm.
- P07 "shall immediately investigate": timing not modelled.
- P01 only denies a bar to pre-chapter agreements; the header has no fact for the chapter's effective date, so executedBeforeChapter is taken as given.
- Whether a petition filed exactly on the three-year anniversary of execution is still barred ("shall not exceed three years").
- Exact edges of "during the year preceding the expiration" (petition exactly one year before the term end date) and "within the next 12 months" / "within the 12 months immediately preceding" (exact anniversary dates).
- Whether a petition filed before the agreement's execution date, or a petition filed on the term end date itself, falls within the decertification window.
-/

/-!
## Points a checker marked as unclear or missing

- P06/P10 'expiration' of the agreement is read as the stated term end, and the code also requires that the agreement still bars on the filing date (within 3 years). If an agreement's term runs past 3 years, a petition in its last year is never timely under the code. Reading 'expiration' as the end of the bar would give a different result.
- P09 an election held exactly one year (same calendar date) before filing counts as 'within the 12 months immediately preceding'. The P06 year and P10 12-month windows are likewise inclusive at both ends. These are fair boundary choices.
- P05 percent is a whole number, so fractions such as 29.6% cannot be expressed. Dates are not validated (e.g. Feb 29 + 1 year).
-/

namespace CaliforniaLaw.LAB.S1156_7

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month, 1 to 12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about one collective-bargaining agreement and one petition (LAB 1156.7). -/
structure Case where
  /-- P01: the agreement was executed before the effective date of this chapter. -/
  executedBeforeChapter : Bool := false
  /-- P02: the agreement is between the employer and a labor organization certified under this chapter as exclusive bargaining representative of the employees. -/
  unionCertifiedExclusiveRep : Bool := false
  /-- P03: the agreement is in writing. -/
  inWriting : Bool := false
  /-- P03: the agreement is executed by all parties to it. -/
  executedByAllParties : Bool := false
  /-- P04: the agreement incorporates the substantive terms and conditions of employment of the employees. -/
  incorporatesSubstantiveTerms : Bool := false
  /-- P02: date the agreement was executed. -/
  executionDate : Date := {}
  /-- P02, P06, P10: last day of the agreement's stated term. "Expiration of the agreement" in P06 and P10 means this stated term end, not the earlier end of the three-year bar. -/
  termEndDate : Date := {}
  /-- P02, P05-P07: date the petition is filed with the board. -/
  petitionDate : Date := {}
  /-- P05: the petition asks to decertify the labor organization and is filed by an employee or group of employees (a P05 petition). -/
  isDecertPetition : Bool := false
  /-- P05: percent (0-100, whole) of the agricultural employees in the bargaining unit who signed the decertification petition. -/
  decertSignerPercent : Nat := 0
  /-- P05: the unit is represented by a certified labor organization that is a party to a valid collective-bargaining agreement. -/
  unitHasValidAgreementWithCertifiedUnion : Bool := false
  /-- P06, P08: number of agricultural employees currently employed, from payroll immediately preceding the filing. -/
  currentEmployees : Nat := 0
  /-- P06, P08: employer's peak agricultural employment for the current calendar year. -/
  peakEmployment : Nat := 0
  /-- P07: the petition is a (d) petition signed by an agricultural employee(s) or an individual or labor organization acting for them. -/
  isMajorityPetition : Bool := false
  /-- P07: number of valid authorization cards signed by employees in the appropriate bargaining unit, filed with the petition. -/
  authCardsSigned : Nat := 0
  /-- P07: number of employees in the appropriate bargaining unit. -/
  unitSize : Nat := 0
  /-- P07: the petition alleges all of the conditions in paragraphs (1), (2), and (3). -/
  allegesAllThreeConditions : Bool := false
  /-- P09: date of the most recent valid election conducted among the employer's agricultural employees pursuant to this section (ANY election under 1156.7, including a decertification election under (c) or an election under (d)); none if no such election. -/
  lastValidElectionDate : Option Date := none
  /-- P10: a labor organization certified for an appropriate unit has the agreement with the employer (the agreement of this Case). -/
  unionCertifiedForAppropriateUnit : Bool := false
  /-- P07: the board has reasonable cause to believe a bona fide question of representation exists (left to the board; one yes/no). -/
  reasonableCauseBonaFideQuestion : Bool := false
  deriving DecidableEq, Repr

/-- Helper: a sortable number for a date (year, month, day). -/
def dateKey (d : Date) : Nat := d.year * 10000 + d.month * 100 + d.day

/-- Helper: the same month and day, n years later. -/
def addYears (d : Date) (n : Nat) : Date := { d with year := d.year + n }

/-- Helper: a is on or before b. -/
def dateLe (a b : Date) : Bool := decide (dateKey a ≤ dateKey b)

/-- Helper: employment is not less than 50 percent of peak. -/
def employmentAtLeastHalf (c : Case) : Bool :=
  decide (c.currentEmployees * 2 ≥ c.peakEmployment)

/-- 1 if the agreement bars a petition for an election on the petition date (P01-P04): it was not executed before the chapter, the union is certified, it is in writing, executed by all parties, incorporates the substantive terms, and the petition date is within the stated term and within three years of execution. 0 otherwise. This is the test of whether an agreement "would otherwise bar" an election. Does not cover the decertification window of P06. -/
-- P01: "No collective-bargaining agreement executed prior to the effective date of this chapter
-- shall bar a petition for an election."
-- P02: "... shall be a bar ... for the term of the agreement, but in any event such bar shall not
-- exceed three years, provided that both the following conditions are met:"
-- P03: "The agreement is in writing and executed by all parties thereto."
-- P04: "It incorporates the substantive terms and conditions of employment of such employees."
-- Reading: bar runs from execution through the earlier of term end and the third anniversary,
-- both inclusive.
def agreementBars (c : Case) : Nat :=
  if !c.executedBeforeChapter && c.unionCertifiedExclusiveRep && c.inWriting
      && c.executedByAllParties && c.incorporatesSubstantiveTerms
      && dateLe c.executionDate c.petitionDate
      && dateLe c.petitionDate c.termEndDate
      && dateLe c.petitionDate (addYears c.executionDate 3)
  then 1 else 0

/-- 1 if a decertification petition is timely (P05-P06): it is a decertification petition, signed by at least 30 percent, the unit has a valid agreement with a certified union that would otherwise bar an election (per agreementBars), it is filed during the year preceding the stated term end, and current employees are at least 50 percent of peak. 0 otherwise. Does not cover the election itself. -/
-- P05: "a petition signed by 30 percent or more of the agricultural employees in a bargaining
-- unit represented by a certified labor organization which is a party to a valid
-- collective-bargaining agreement, requesting that such labor organization be decertified"
-- P06: "such a petition shall not be deemed timely unless it is filed during the year preceding
-- the expiration of a collective-bargaining agreement which would otherwise bar the holding of
-- an election, and when the number of agricultural employees is not less than 50 percent of the
-- employer's peak agricultural employment for the current calendar year."
-- Reading: the year is the 12 months ending on the term end date, inclusive at both ends.
def decertTimely (c : Case) : Nat :=
  if c.isDecertPetition && decide (c.decertSignerPercent ≥ 30)
      && c.unitHasValidAgreementWithCertifiedUnion
      && decide (agreementBars c = 1)
      && dateLe c.petitionDate c.termEndDate
      && dateLe c.termEndDate (addYears c.petitionDate 1)
      && employmentAtLeastHalf c
  then 1 else 0

/-- 1 if the board must direct a secret-ballot election on a (d) petition (P07-P10): majority authorization cards, all three conditions alleged and true (employment at least 50 percent of peak; no valid election under this section in the prior 12 months; a barring agreement with a certified union that expires within 12 months of filing), and reasonable cause exists. 0 otherwise. -/
-- P07: "accompanied by authorization cards signed by a majority of the employees in an
-- appropriate bargaining unit, and alleging all the conditions of paragraphs (1), (2), and (3),
-- the board shall immediately investigate ... and, if it has reasonable cause to believe that a
-- bona fide question of representation exists, it shall direct an election"
-- P08: employment "not less than 50 percent of his peak agricultural employment"
-- P09: "no valid election pursuant to this section has been conducted ... within the 12 months
-- immediately preceding the filing"
-- P10: "a labor organization, certified for an appropriate unit, has a collective-bargaining
-- agreement with the employer which would otherwise bar ... and that this agreement will expire
-- within the next 12 months."
def electionWithin12Months (c : Case) : Bool :=
  match c.lastValidElectionDate with
  | none => false
  | some e => dateLe e c.petitionDate && dateLe c.petitionDate (addYears e 1)

def boardMustDirectElection (c : Case) : Nat :=
  if c.isMajorityPetition && decide (c.authCardsSigned * 2 > c.unitSize)
      && c.allegesAllThreeConditions
      && employmentAtLeastHalf c
      && !electionWithin12Months c
      && c.unionCertifiedForAppropriateUnit
      && decide (agreementBars c = 1)
      && dateLe c.petitionDate c.termEndDate
      && dateLe c.termEndDate (addYears c.petitionDate 1)
      && c.reasonableCauseBonaFideQuestion
  then 1 else 0

def barCase : Case :=
  { unionCertifiedExclusiveRep := true, inWriting := true, executedByAllParties := true,
    incorporatesSubstantiveTerms := true,
    executionDate := { year := 2000, month := 1, day := 1 },
    termEndDate := { year := 2005, month := 1, day := 1 },
    petitionDate := { year := 2001, month := 6, day := 1 } }

#guard agreementBars barCase = 1
#guard agreementBars { barCase with executedBeforeChapter := true } = 0
#guard agreementBars { barCase with inWriting := false } = 0
#guard agreementBars { barCase with petitionDate := { year := 2003, month := 1, day := 1 } } = 1
#guard agreementBars { barCase with petitionDate := { year := 2003, month := 1, day := 2 } } = 0
#guard agreementBars { barCase with termEndDate := { year := 2001, month := 6, day := 1 } } = 1
#guard agreementBars { barCase with termEndDate := { year := 2001, month := 5, day := 31 } } = 0

def decertCase : Case :=
  { barCase with
    isDecertPetition := true, decertSignerPercent := 30,
    unitHasValidAgreementWithCertifiedUnion := true,
    currentEmployees := 50, peakEmployment := 100,
    executionDate := { year := 2000, month := 1, day := 1 },
    termEndDate := { year := 2002, month := 12, day := 31 },
    petitionDate := { year := 2002, month := 6, day := 1 } }

#guard decertTimely decertCase = 1
#guard decertTimely { decertCase with decertSignerPercent := 29 } = 0
#guard decertTimely { decertCase with currentEmployees := 49 } = 0
#guard decertTimely { decertCase with petitionDate := { year := 2001, month := 12, day := 30 } } = 0
#guard decertTimely { decertCase with petitionDate := { year := 2001, month := 12, day := 31 } } = 1

def electCase : Case :=
  { barCase with
    isMajorityPetition := true, authCardsSigned := 51, unitSize := 100,
    allegesAllThreeConditions := true, unionCertifiedForAppropriateUnit := true,
    reasonableCauseBonaFideQuestion := true,
    currentEmployees := 50, peakEmployment := 100,
    termEndDate := { year := 2002, month := 1, day := 1 } }

#guard boardMustDirectElection electCase = 1
#guard boardMustDirectElection { electCase with authCardsSigned := 50 } = 0
#guard boardMustDirectElection { electCase with currentEmployees := 49 } = 0
#guard boardMustDirectElection { electCase with reasonableCauseBonaFideQuestion := false } = 0
#guard boardMustDirectElection { electCase with lastValidElectionDate := some { year := 2000, month := 6, day := 2 } } = 0
#guard boardMustDirectElection { electCase with lastValidElectionDate := some { year := 2000, month := 6, day := 1 } } = 0
#guard boardMustDirectElection { electCase with lastValidElectionDate := some { year := 2000, month := 5, day := 31 } } = 1
#guard boardMustDirectElection { electCase with termEndDate := { year := 2002, month := 6, day := 2 } } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- valid agreement bars mid-term petition (P02 P03 P04): all conditions, within term and three years
#guard (agreementBars {unionCertifiedExclusiveRep := true, inWriting := true, executedByAllParties := true, incorporatesSubstantiveTerms := true, executionDate := {year := 2020, month := 1, day := 15}, termEndDate := {year := 2022, month := 6, day := 30}, petitionDate := {year := 2021, month := 6, day := 1}} == 1)

-- agreement executed before chapter (P01): pre-chapter agreements never bar
#guard (agreementBars {executedBeforeChapter := true, unionCertifiedExclusiveRep := true, inWriting := true, executedByAllParties := true, incorporatesSubstantiveTerms := true, executionDate := {year := 2020, month := 1, day := 15}, termEndDate := {year := 2022, month := 6, day := 30}, petitionDate := {year := 2021, month := 6, day := 1}} == 0)

-- union not certified (P02): only certified representative's agreement bars
#guard (agreementBars {unionCertifiedExclusiveRep := false, inWriting := true, executedByAllParties := true, incorporatesSubstantiveTerms := true, executionDate := {year := 2020, month := 1, day := 15}, termEndDate := {year := 2022, month := 6, day := 30}, petitionDate := {year := 2021, month := 6, day := 1}} == 0)

-- not in writing (P03): must be in writing
#guard (agreementBars {unionCertifiedExclusiveRep := true, inWriting := false, executedByAllParties := true, incorporatesSubstantiveTerms := true, executionDate := {year := 2020, month := 1, day := 15}, termEndDate := {year := 2022, month := 6, day := 30}, petitionDate := {year := 2021, month := 6, day := 1}} == 0)

-- lacks substantive terms (P04): must incorporate substantive terms
#guard (agreementBars {unionCertifiedExclusiveRep := true, inWriting := true, executedByAllParties := true, incorporatesSubstantiveTerms := false, executionDate := {year := 2020, month := 1, day := 15}, termEndDate := {year := 2022, month := 6, day := 30}, petitionDate := {year := 2021, month := 6, day := 1}} == 0)

-- petition on last day of term (P02): still within the term
#guard (agreementBars {unionCertifiedExclusiveRep := true, inWriting := true, executedByAllParties := true, incorporatesSubstantiveTerms := true, executionDate := {year := 2020, month := 1, day := 15}, termEndDate := {year := 2022, month := 6, day := 30}, petitionDate := {year := 2022, month := 6, day := 30}} == 1)

-- petition day after term ends (P02): bar only for the term
#guard (agreementBars {unionCertifiedExclusiveRep := true, inWriting := true, executedByAllParties := true, incorporatesSubstantiveTerms := true, executionDate := {year := 2020, month := 1, day := 15}, termEndDate := {year := 2022, month := 6, day := 30}, petitionDate := {year := 2022, month := 7, day := 1}} == 0)

-- long term, petition just under three years (P02): within three years
#guard (agreementBars {unionCertifiedExclusiveRep := true, inWriting := true, executedByAllParties := true, incorporatesSubstantiveTerms := true, executionDate := {year := 2020, month := 1, day := 15}, termEndDate := {year := 2025, month := 12, day := 31}, petitionDate := {year := 2023, month := 1, day := 14}} == 1)

-- long term, petition just over three years (P02): bar shall not exceed three years
#guard (agreementBars {unionCertifiedExclusiveRep := true, inWriting := true, executedByAllParties := true, incorporatesSubstantiveTerms := true, executionDate := {year := 2020, month := 1, day := 15}, termEndDate := {year := 2025, month := 12, day := 31}, petitionDate := {year := 2023, month := 1, day := 16}} == 0)

-- decert petition timely, 30 percent, 50 of 100 (P05 P06): 30 percent or more; not less than 50 percent of peak; in final year
#guard (decertTimely {unionCertifiedExclusiveRep := true, inWriting := true, executedByAllParties := true, incorporatesSubstantiveTerms := true, executionDate := {year := 2020, month := 1, day := 15}, termEndDate := {year := 2022, month := 6, day := 30}, petitionDate := {year := 2022, month := 1, day := 10}, isDecertPetition := true, decertSignerPercent := 30, unitHasValidAgreementWithCertifiedUnion := true, currentEmployees := 50, peakEmployment := 100} == 1)

-- decert 29 percent (P05): under 30 percent
#guard (decertTimely {unionCertifiedExclusiveRep := true, inWriting := true, executedByAllParties := true, incorporatesSubstantiveTerms := true, executionDate := {year := 2020, month := 1, day := 15}, termEndDate := {year := 2022, month := 6, day := 30}, petitionDate := {year := 2022, month := 1, day := 10}, isDecertPetition := true, decertSignerPercent := 29, unitHasValidAgreementWithCertifiedUnion := true, currentEmployees := 50, peakEmployment := 100} == 0)

-- decert 31 percent (P05): over 30 percent
#guard (decertTimely {unionCertifiedExclusiveRep := true, inWriting := true, executedByAllParties := true, incorporatesSubstantiveTerms := true, executionDate := {year := 2020, month := 1, day := 15}, termEndDate := {year := 2022, month := 6, day := 30}, petitionDate := {year := 2022, month := 1, day := 10}, isDecertPetition := true, decertSignerPercent := 31, unitHasValidAgreementWithCertifiedUnion := true, currentEmployees := 50, peakEmployment := 100} == 1)

-- decert, 49 of 100 employed (P06): less than 50 percent of peak
#guard (decertTimely {unionCertifiedExclusiveRep := true, inWriting := true, executedByAllParties := true, incorporatesSubstantiveTerms := true, executionDate := {year := 2020, month := 1, day := 15}, termEndDate := {year := 2022, month := 6, day := 30}, petitionDate := {year := 2022, month := 1, day := 10}, isDecertPetition := true, decertSignerPercent := 30, unitHasValidAgreementWithCertifiedUnion := true, currentEmployees := 49, peakEmployment := 100} == 0)

-- decert filed more than a year before expiration (P06): not during the year preceding expiration
#guard (decertTimely {unionCertifiedExclusiveRep := true, inWriting := true, executedByAllParties := true, incorporatesSubstantiveTerms := true, executionDate := {year := 2020, month := 1, day := 15}, termEndDate := {year := 2022, month := 6, day := 30}, petitionDate := {year := 2021, month := 6, day := 1}, isDecertPetition := true, decertSignerPercent := 30, unitHasValidAgreementWithCertifiedUnion := true, currentEmployees := 50, peakEmployment := 100} == 0)

-- not a decert petition (P05): rule is for decertification petitions
#guard (decertTimely {unionCertifiedExclusiveRep := true, inWriting := true, executedByAllParties := true, incorporatesSubstantiveTerms := true, executionDate := {year := 2020, month := 1, day := 15}, termEndDate := {year := 2022, month := 6, day := 30}, petitionDate := {year := 2022, month := 1, day := 10}, isDecertPetition := false, decertSignerPercent := 30, unitHasValidAgreementWithCertifiedUnion := true, currentEmployees := 50, peakEmployment := 100} == 0)

-- decert in last year of 5-year agreement past 3-year bar (P02 P06): agreement no longer would otherwise bar an election
#guard (decertTimely {unionCertifiedExclusiveRep := true, inWriting := true, executedByAllParties := true, incorporatesSubstantiveTerms := true, executionDate := {year := 2020, month := 1, day := 15}, termEndDate := {year := 2024, month := 12, day := 31}, petitionDate := {year := 2024, month := 3, day := 1}, isDecertPetition := true, decertSignerPercent := 30, unitHasValidAgreementWithCertifiedUnion := true, currentEmployees := 50, peakEmployment := 100} == 0)

-- (d) petition, all conditions (P07 P08 P09 P10): majority cards, 50 percent of peak, no prior election, agreement expires within 12 months
#guard (boardMustDirectElection {unionCertifiedExclusiveRep := true, inWriting := true, executedByAllParties := true, incorporatesSubstantiveTerms := true, executionDate := {year := 2020, month := 1, day := 15}, termEndDate := {year := 2022, month := 6, day := 30}, petitionDate := {year := 2022, month := 1, day := 10}, isMajorityPetition := true, authCardsSigned := 6, unitSize := 10, allegesAllThreeConditions := true, currentEmployees := 50, peakEmployment := 100, unionCertifiedForAppropriateUnit := true, reasonableCauseBonaFideQuestion := true} == 1)

-- (d) cards exactly half (P07): half is not a majority
#guard (boardMustDirectElection {unionCertifiedExclusiveRep := true, inWriting := true, executedByAllParties := true, incorporatesSubstantiveTerms := true, executionDate := {year := 2020, month := 1, day := 15}, termEndDate := {year := 2022, month := 6, day := 30}, petitionDate := {year := 2022, month := 1, day := 10}, isMajorityPetition := true, authCardsSigned := 5, unitSize := 10, allegesAllThreeConditions := true, currentEmployees := 50, peakEmployment := 100, unionCertifiedForAppropriateUnit := true, reasonableCauseBonaFideQuestion := true} == 0)

-- (d) no reasonable cause (P07): election directed only if reasonable cause
#guard (boardMustDirectElection {unionCertifiedExclusiveRep := true, inWriting := true, executedByAllParties := true, incorporatesSubstantiveTerms := true, executionDate := {year := 2020, month := 1, day := 15}, termEndDate := {year := 2022, month := 6, day := 30}, petitionDate := {year := 2022, month := 1, day := 10}, isMajorityPetition := true, authCardsSigned := 6, unitSize := 10, allegesAllThreeConditions := true, currentEmployees := 50, peakEmployment := 100, unionCertifiedForAppropriateUnit := true, reasonableCauseBonaFideQuestion := false} == 0)

-- (d) prior election over 12 months ago (P09): election more than 12 months before filing
#guard (boardMustDirectElection {unionCertifiedExclusiveRep := true, inWriting := true, executedByAllParties := true, incorporatesSubstantiveTerms := true, executionDate := {year := 2020, month := 1, day := 15}, termEndDate := {year := 2022, month := 6, day := 30}, petitionDate := {year := 2022, month := 1, day := 10}, isMajorityPetition := true, authCardsSigned := 6, unitSize := 10, allegesAllThreeConditions := true, currentEmployees := 50, peakEmployment := 100, lastValidElectionDate := some {year := 2020, month := 12, day := 1}, unionCertifiedForAppropriateUnit := true, reasonableCauseBonaFideQuestion := true} == 1)

-- (d) prior election within 12 months (P09): valid election within preceding 12 months
#guard (boardMustDirectElection {unionCertifiedExclusiveRep := true, inWriting := true, executedByAllParties := true, incorporatesSubstantiveTerms := true, executionDate := {year := 2020, month := 1, day := 15}, termEndDate := {year := 2022, month := 6, day := 30}, petitionDate := {year := 2022, month := 1, day := 10}, isMajorityPetition := true, authCardsSigned := 6, unitSize := 10, allegesAllThreeConditions := true, currentEmployees := 50, peakEmployment := 100, lastValidElectionDate := some {year := 2021, month := 6, day := 1}, unionCertifiedForAppropriateUnit := true, reasonableCauseBonaFideQuestion := true} == 0)

-- (d) agreement expires more than 12 months out (P10): agreement must expire within next 12 months
#guard (boardMustDirectElection {unionCertifiedExclusiveRep := true, inWriting := true, executedByAllParties := true, incorporatesSubstantiveTerms := true, executionDate := {year := 2020, month := 1, day := 15}, termEndDate := {year := 2022, month := 6, day := 30}, petitionDate := {year := 2021, month := 6, day := 1}, isMajorityPetition := true, authCardsSigned := 6, unitSize := 10, allegesAllThreeConditions := true, currentEmployees := 50, peakEmployment := 100, unionCertifiedForAppropriateUnit := true, reasonableCauseBonaFideQuestion := true} == 0)

-- (d) 49 of 100 employed (P08): less than 50 percent of peak
#guard (boardMustDirectElection {unionCertifiedExclusiveRep := true, inWriting := true, executedByAllParties := true, incorporatesSubstantiveTerms := true, executionDate := {year := 2020, month := 1, day := 15}, termEndDate := {year := 2022, month := 6, day := 30}, petitionDate := {year := 2022, month := 1, day := 10}, isMajorityPetition := true, authCardsSigned := 6, unitSize := 10, allegesAllThreeConditions := true, currentEmployees := 49, peakEmployment := 100, unionCertifiedForAppropriateUnit := true, reasonableCauseBonaFideQuestion := true} == 0)

-- (d) conditions not alleged (P07): petition must allege all three conditions
#guard (boardMustDirectElection {unionCertifiedExclusiveRep := true, inWriting := true, executedByAllParties := true, incorporatesSubstantiveTerms := true, executionDate := {year := 2020, month := 1, day := 15}, termEndDate := {year := 2022, month := 6, day := 30}, petitionDate := {year := 2022, month := 1, day := 10}, isMajorityPetition := true, authCardsSigned := 6, unitSize := 10, allegesAllThreeConditions := false, currentEmployees := 50, peakEmployment := 100, unionCertifiedForAppropriateUnit := true, reasonableCauseBonaFideQuestion := true} == 0)

end CaliforniaLaw.LAB.S1156_7
