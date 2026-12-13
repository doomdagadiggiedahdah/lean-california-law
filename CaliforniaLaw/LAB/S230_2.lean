/-!
# Labor Code § 230.2

Status: **passed**

## The law

Stats. 2025, Ch. 148, Sec. 4 (AB 406, 2025-26 session). In force from 2025-10-01.

**P01** (a) As used in this section:

**P02** (1) “Immediate family member” means spouse, child, stepchild, brother, stepbrother, sister, stepsister, mother, stepmother, father, or stepfather.

**P03** (2) “Registered domestic partner” means a domestic partner, as defined in Section 297 of the Family Code, and registered pursuant to Part 2 (commencing with Section 298) of Division 2.5 of the Family Code.

**P04** (3) “Victim” means a person against whom one of the following crimes has been committed:

**P05** (A) A violent felony, as defined in subdivision (c) of Section 667.5 of the Penal Code.

**P06** (B) A serious felony, as defined in subdivision (c) of Section 1192.7 of the Penal Code.

**P07** (C) A felony provision of law proscribing theft or embezzlement.

**P08** (b) An employer, and any agent of an employer, shall allow an employee who is a victim of a crime, an immediate family member of a victim, a registered domestic partner of a victim, or the child of a registered domestic partner of a victim to be absent from work in order to attend judicial proceedings related to that crime.

**P09** (c) Before an employee may be absent from work pursuant to subdivision (b), the employee shall give the employer a copy of the notice of each scheduled proceeding that is provided to the victim by the agency responsible for providing notice, unless advance notice is not feasible.

**P10** When
advance notice is not feasible or an unscheduled absence occurs, the employer shall not take any action against the employee if the employee, within a reasonable time after the absence, provides the employer with documentation evidencing the judicial proceeding from any of the following entities:

**P11** (1) The court or government agency setting the hearing.

**P12** (2) The district attorney or prosecuting attorney’s office.

**P13** (3) The victim/witness office that is advocating on behalf of the victim.

**P14** (d) An employee who is absent from work pursuant to subdivision (b) may elect to use the employee’s accrued paid vacation time, personal leave time, sick leave time, compensatory time off that is otherwise available to the employee, or unpaid leave time, unless otherwise
provided by a collective bargaining agreement, for an absence pursuant to subdivision (b).

**P15** The entitlement of any employee under this section shall not be diminished by any collective bargaining agreement term or condition.

**P16** (e) An employer shall keep confidential any records regarding the employee’s absence from work pursuant to subdivision (b).

**P17** (f) An employer may not discharge from employment or in any manner discriminate against an employee, in compensation or other terms, conditions, or privileges of employment, including, but not limited to, the loss of seniority or precedence, because the employee is absent from work pursuant to this section.

**P18** (g) (1) Any employee who is discharged, threatened with discharge, demoted, suspended, or in any other manner discriminated or retaliated against in
the terms and conditions of employment by their employer because the employee has exercised their rights as set forth in subdivision (b) may file a complaint with the Division of Labor Standards Enforcement of the Department of Industrial Relations pursuant to Section 98.7.

**P19** (2) Notwithstanding any time limitation in Section 98.7, an employee filing a complaint with the division based upon a violation of subdivision (b) shall have one year from the date of occurrence of the violation to file a complaint.

**P20** (h) District attorney and victim/witness offices are encouraged to make information regarding this section available for distribution at their offices.

**P21** (i) This section shall apply only to alleged actions or inactions occurring on or before December 31, 2025.

**P22** (j) This section shall remain in effect only until January 1, 2035, and as of that date is repealed.
-/

/-!
## Choices made where the text is open

- (c) "Before an employee may be absent ... shall give the employer a copy of the notice": is this a condition of the right to be absent, or only a duty? I treated it as a condition, excused if advance notice is not feasible or the absence is unscheduled.
- Does an unscheduled absence excuse the notice copy even where advance notice was feasible? I assumed yes (P10 treats the two alike).
- canFileComplaint: I require an adverse action, 365 days or fewer, and a date in scope, but not that the employee qualifies under (b), since the header's doc lists only P18-P19 and P21. If eligibility under (b) should be required, this needs changing.
- "One year" is modelled as 365 days, which ignores leap years.
- The scope window is 2025-10-01 (in force) to 2025-12-31 (P21 cutoff). Is the date of the absence or of the employer's action the relevant date? The header has one date.
- P21 "alleged actions or inactions occurring on or before December 31, 2025" and P22 repeal in 2035 conflict in spirit; I let P21 govern since it is narrower.
- Whether "felony provision of law proscribing theft or embezzlement" is fully captured by one yes/no flag is for the header's authors.
- employerBarredFromAction applies only if the employee is otherwise entitled; "reasonable time" for documentation is a header fact.
- Whether 366 days after the violation is "within one year" (depends on whether a leap day falls in the period).
- Whether an unscheduled absence (with advance notice otherwise feasible and no notice copy) still triggers the duty to allow absence under P08-P09.
- Whether actions dated before the 2025-10-01 operative date are covered.
-/

/-!
## Points a checker marked as unclear or missing

- dateInScope also requires the action date to be on or after 2025-10-01, taken from the stated in-force date rather than the text of P21, which sets only an upper limit. Using the in-force date as a lower bound for this version is a fair reading.
- mustAllowAbsence excuses the advance-notice copy for any unscheduled absence; P09 excuses it only when advance notice is not feasible, but P10 treats unscheduled absences alongside infeasible notice, so this is a defensible reading.
- P14-P17 (choice of leave type, CBA limits, confidentiality, non-discrimination) are not modeled as outputs.
-/

namespace CaliforniaLaw.LAB.S230_2

/-- A calendar date. -/
structure Date where
  /-- Year, e.g. 2025. -/
  year : Nat := 2025
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month 1-31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- The employee's relationship to the crime victim (P02, P08). -/
inductive Relation where
  /-- The employee is the victim. -/
  | victimSelf
  /-- Spouse, child, stepchild, brother, stepbrother, sister, stepsister, mother, stepmother, father, or stepfather of the victim (P02). -/
  | immediateFamily
  /-- A registered domestic partner of the victim (P03). -/
  | registeredPartner
  /-- The child of a registered domestic partner of the victim. -/
  | childOfRegisteredPartner
  /-- Anyone else. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about an employee's absence to attend judicial proceedings. -/
structure Case where
  /-- P08: employee's relationship to the victim. -/
  relation : Relation := Relation.other
  /-- P05: the crime is a violent felony per Penal Code 667.5(c). -/
  violentFelony : Bool := false
  /-- P06: the crime is a serious felony per Penal Code 1192.7(c). -/
  seriousFelony : Bool := false
  /-- P07: the crime is a felony theft or embezzlement offense. -/
  felonyTheftOrEmbezzlement : Bool := false
  /-- P08: the absence is to attend judicial proceedings related to that crime. -/
  absenceForRelatedProceeding : Bool := true
  /-- P09: employee gave the employer a copy of the notice of each scheduled proceeding. -/
  noticeCopyGiven : Bool := false
  /-- P09-P10: advance notice was feasible. -/
  advanceNoticeFeasible : Bool := true
  /-- P10: the absence was unscheduled. -/
  unscheduledAbsence : Bool := false
  /-- P10-P13: within a reasonable time after the absence, employee gave documentation from the court/agency, district attorney/prosecutor's office, or victim/witness office. -/
  documentationProvidedInReasonableTime : Bool := false
  /-- Date of the alleged action or inaction (P21: applies only on or before 2025-12-31; P22 repealed 2035-01-01). -/
  actionDate : Date := {}
  /-- P17-P18: employer discharged, discriminated against, or retaliated against the employee because of the absence. -/
  adverseActionTaken : Bool := false
  /-- Days from the date of the violation to the complaint filing with the Division of Labor Standards Enforcement (P19: one year). -/
  daysSinceViolation : Nat := 0
  deriving DecidableEq, Repr

/-- Helper: date as a comparable number yyyymmdd. -/
def dateNum (d : Date) : Nat := d.year * 10000 + d.month * 100 + d.day

/- Section in force from 2025-10-01; (i) "shall apply only to alleged actions or inactions occurring
   on or before December 31, 2025." (j) repeal on 2035-01-01 is later than (i)'s cutoff, so (i) governs. -/
/-- Helper: the action date lies within 2025-10-01 .. 2025-12-31 inclusive. -/
def dateInScope (d : Date) : Bool :=
  decide (20251001 ≤ dateNum d) && decide (dateNum d ≤ 20251231)

/- (b) "shall allow an employee who is a victim of a crime, an immediate family member of a victim, a
   registered domestic partner of a victim, or the child of a registered domestic partner of a victim
   to be absent from work in order to attend judicial proceedings related to that crime."
   (a)(3) "Victim": violent felony, serious felony, OR felony theft/embezzlement. -/
/-- Helper: employee is a covered person for a covered crime attending a related proceeding, in scope by date. -/
def entitledBase (c : Case) : Bool :=
  (c.relation != Relation.other)
    && (c.violentFelony || c.seriousFelony || c.felonyTheftOrEmbezzlement)
    && c.absenceForRelatedProceeding && dateInScope c.actionDate

/- (c) "Before an employee may be absent ..., the employee shall give the employer a copy of the notice
   of each scheduled proceeding ..., unless advance notice is not feasible." Read as a condition of the
   right; an unscheduled absence is handled by the documentation route, so it is also excused. -/
/-- Whether the employer must allow the employee to be absent for the proceeding (P04-P09, P21). Does NOT cover pay options, confidentiality or remedies. -/
def mustAllowAbsence (c : Case) : Bool :=
  entitledBase c && (c.noticeCopyGiven || !c.advanceNoticeFeasible || c.unscheduledAbsence)

/- "When advance notice is not feasible or an unscheduled absence occurs, the employer shall not take
   any action against the employee if the employee, within a reasonable time after the absence,
   provides the employer with documentation ... from any of the following entities". -/
/-- Whether the employer is barred from taking any action against the employee over an absence where advance notice was not feasible or the absence was unscheduled, because documentation was timely provided (P10). Does NOT cover scheduled, properly noticed absences. -/
def employerBarredFromAction (c : Case) : Bool :=
  entitledBase c && (!c.advanceNoticeFeasible || c.unscheduledAbsence)
    && c.documentationProvidedInReasonableTime

/- (g)(2) "an employee filing a complaint ... shall have one year from the date of occurrence of the
   violation to file a complaint." Read as 365 days inclusive. -/
/-- Whether the employee can file a timely complaint with the Division of Labor Standards Enforcement (P18-P19, P21): true if within one year. -/
def canFileComplaint (c : Case) : Bool :=
  c.adverseActionTaken && decide (c.daysSinceViolation ≤ 365) && dateInScope c.actionDate

def victim : Case :=
  { relation := Relation.victimSelf, violentFelony := true,
    actionDate := { year := 2025, month := 11, day := 1 } }

#guard mustAllowAbsence ({} : Case) == false
#guard mustAllowAbsence { victim with noticeCopyGiven := true } == true
#guard mustAllowAbsence victim == false
#guard mustAllowAbsence { victim with advanceNoticeFeasible := false } == true
#guard mustAllowAbsence { victim with unscheduledAbsence := true } == true
#guard mustAllowAbsence { victim with noticeCopyGiven := true, relation := Relation.other } == false
#guard mustAllowAbsence { victim with noticeCopyGiven := true, relation := Relation.childOfRegisteredPartner } == true
#guard mustAllowAbsence { victim with noticeCopyGiven := true, violentFelony := false } == false
#guard mustAllowAbsence { victim with noticeCopyGiven := true, violentFelony := false, felonyTheftOrEmbezzlement := true } == true
#guard mustAllowAbsence { victim with noticeCopyGiven := true, actionDate := { year := 2025, month := 12, day := 31 } } == true
#guard mustAllowAbsence { victim with noticeCopyGiven := true, actionDate := { year := 2026, month := 1, day := 1 } } == false
#guard mustAllowAbsence { victim with noticeCopyGiven := true, actionDate := { year := 2025, month := 10, day := 1 } } == true
#guard mustAllowAbsence { victim with noticeCopyGiven := true, actionDate := { year := 2025, month := 9, day := 30 } } == false
#guard mustAllowAbsence { victim with noticeCopyGiven := true, absenceForRelatedProceeding := false } == false
#guard employerBarredFromAction { victim with advanceNoticeFeasible := false, documentationProvidedInReasonableTime := true } == true
#guard employerBarredFromAction { victim with unscheduledAbsence := true, documentationProvidedInReasonableTime := true } == true
#guard employerBarredFromAction { victim with advanceNoticeFeasible := false } == false
#guard employerBarredFromAction { victim with noticeCopyGiven := true, documentationProvidedInReasonableTime := true } == false
#guard canFileComplaint { victim with adverseActionTaken := true, daysSinceViolation := 365 } == true
#guard canFileComplaint { victim with adverseActionTaken := true, daysSinceViolation := 366 } == false
#guard canFileComplaint { victim with adverseActionTaken := false, daysSinceViolation := 10 } == false
#guard canFileComplaint { victim with adverseActionTaken := true, daysSinceViolation := 0 } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- victim, violent felony, notice given (P04 P05 P08 P09): victim attending proceedings with notice
#guard (mustAllowAbsence {relation := Relation.victimSelf, violentFelony := true, noticeCopyGiven := true, actionDate := {year := 2025, month := 11, day := 1}} == true)

-- immediate family (P02 P08): immediate family member covered
#guard (mustAllowAbsence {relation := Relation.immediateFamily, violentFelony := true, noticeCopyGiven := true, actionDate := {year := 2025, month := 11, day := 1}} == true)

-- registered partner (P03 P08): registered domestic partner covered
#guard (mustAllowAbsence {relation := Relation.registeredPartner, violentFelony := true, noticeCopyGiven := true, actionDate := {year := 2025, month := 11, day := 1}} == true)

-- child of partner, serious felony (P06 P08): child of registered partner covered; serious felony
#guard (mustAllowAbsence {relation := Relation.childOfRegisteredPartner, seriousFelony := true, noticeCopyGiven := true, actionDate := {year := 2025, month := 11, day := 1}} == true)

-- other relation (P08): not a listed person
#guard (mustAllowAbsence {relation := Relation.other, violentFelony := true, noticeCopyGiven := true, actionDate := {year := 2025, month := 11, day := 1}} == false)

-- no qualifying crime (P04): not a victim as defined
#guard (mustAllowAbsence {relation := Relation.victimSelf, noticeCopyGiven := true, actionDate := {year := 2025, month := 11, day := 1}} == false)

-- felony theft only (P07): felony theft counts
#guard (mustAllowAbsence {relation := Relation.victimSelf, felonyTheftOrEmbezzlement := true, noticeCopyGiven := true, actionDate := {year := 2025, month := 11, day := 1}} == true)

-- no notice, feasible (P09): must give notice copy before absence
#guard (mustAllowAbsence {relation := Relation.victimSelf, violentFelony := true, noticeCopyGiven := false, advanceNoticeFeasible := true, actionDate := {year := 2025, month := 11, day := 1}} == false)

-- no notice, not feasible, documentation (P09 P10): notice excused when not feasible
#guard (mustAllowAbsence {relation := Relation.victimSelf, violentFelony := true, noticeCopyGiven := false, advanceNoticeFeasible := false, documentationProvidedInReasonableTime := true, actionDate := {year := 2025, month := 11, day := 1}} == true)

-- action 2025-12-31 (P21): on or before December 31, 2025
#guard (mustAllowAbsence {relation := Relation.victimSelf, violentFelony := true, noticeCopyGiven := true, actionDate := {year := 2025, month := 12, day := 31}} == true)

-- action 2026-01-01 (P21): after December 31, 2025
#guard (mustAllowAbsence {relation := Relation.victimSelf, violentFelony := true, noticeCopyGiven := true, actionDate := {year := 2026, month := 1, day := 1}} == false)

-- unrelated proceeding (P08): proceedings must relate to the crime
#guard (mustAllowAbsence {relation := Relation.victimSelf, violentFelony := true, noticeCopyGiven := true, absenceForRelatedProceeding := false, actionDate := {year := 2025, month := 11, day := 1}} == false)

-- barred: notice not feasible, docs (P10): timely documentation
#guard (employerBarredFromAction {relation := Relation.victimSelf, violentFelony := true, advanceNoticeFeasible := false, documentationProvidedInReasonableTime := true, actionDate := {year := 2025, month := 11, day := 1}} == true)

-- barred: unscheduled, docs (P10): unscheduled absence with documentation
#guard (employerBarredFromAction {relation := Relation.victimSelf, violentFelony := true, unscheduledAbsence := true, documentationProvidedInReasonableTime := true, actionDate := {year := 2025, month := 11, day := 1}} == true)

-- not feasible, no docs (P10): documentation required
#guard (employerBarredFromAction {relation := Relation.victimSelf, violentFelony := true, advanceNoticeFeasible := false, documentationProvidedInReasonableTime := false, actionDate := {year := 2025, month := 11, day := 1}} == false)

-- scheduled, feasible, docs only (P09 P10): P10 applies only when notice not feasible or absence unscheduled
#guard (employerBarredFromAction {relation := Relation.victimSelf, violentFelony := true, advanceNoticeFeasible := true, unscheduledAbsence := false, documentationProvidedInReasonableTime := true, actionDate := {year := 2025, month := 11, day := 1}} == false)

-- barred: after 2025 (P10 P21): section applies only through 2025-12-31
#guard (employerBarredFromAction {relation := Relation.victimSelf, violentFelony := true, advanceNoticeFeasible := false, documentationProvidedInReasonableTime := true, actionDate := {year := 2026, month := 1, day := 1}} == false)

-- complaint same day (P18 P19): within one year
#guard (canFileComplaint {relation := Relation.victimSelf, violentFelony := true, noticeCopyGiven := true, adverseActionTaken := true, daysSinceViolation := 0, actionDate := {year := 2025, month := 11, day := 1}} == true)

-- complaint 364 days (P19): within one year
#guard (canFileComplaint {relation := Relation.victimSelf, violentFelony := true, noticeCopyGiven := true, adverseActionTaken := true, daysSinceViolation := 364, actionDate := {year := 2025, month := 11, day := 1}} == true)

-- complaint 365 days (P19): one year is at least 365 days
#guard (canFileComplaint {relation := Relation.victimSelf, violentFelony := true, noticeCopyGiven := true, adverseActionTaken := true, daysSinceViolation := 365, actionDate := {year := 2025, month := 11, day := 1}} == true)

-- complaint 367 days (P19): beyond any one-year period
#guard (canFileComplaint {relation := Relation.victimSelf, violentFelony := true, noticeCopyGiven := true, adverseActionTaken := true, daysSinceViolation := 367, actionDate := {year := 2025, month := 11, day := 1}} == false)

-- complaint, action after 2025 (P21): section applies only through 2025-12-31
#guard (canFileComplaint {relation := Relation.victimSelf, violentFelony := true, noticeCopyGiven := true, adverseActionTaken := true, daysSinceViolation := 10, actionDate := {year := 2026, month := 1, day := 1}} == false)

-- no adverse action (P18): complaint requires discharge, discrimination or retaliation
#guard (canFileComplaint {relation := Relation.victimSelf, violentFelony := true, noticeCopyGiven := true, adverseActionTaken := false, daysSinceViolation := 10, actionDate := {year := 2025, month := 11, day := 1}} == false)

end CaliforniaLaw.LAB.S230_2
