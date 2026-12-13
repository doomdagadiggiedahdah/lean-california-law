/-!
# Labor Code § 1061

Status: **passed**

## The law

Stats. 2001, Ch. 795, Sec. 1 (SB 20, 2001-02 session). In force from 2002-01-01.

**P01** (a) (1) If an awarding authority notifies a contractor that the service contract between the awarding authority and the contractor has been terminated or will be terminated, the awarding authority shall indicate in that notification whether a successor service contract has been or will be awarded in its place and, if so, shall identify the name and address of the successor contractor.

**P02** The terminated contractor shall, within three working days after receiving that notification, provide to the successor contractor identified by the awarding authority, the name, date of hire, and job classification of each employee employed at the site or sites covered by the terminated service contract at the time of the contract termination.

**P03** (2) If the terminated contractor has not learned the identity of the successor contractor, if any, the terminated contractor shall provide that information to the awarding authority, which shall be responsible for providing that information to the successor contractor as soon as that contractor has been selected.

**P04** (3) The requirements of this section shall be equally applicable to all subcontractors of a terminated contractor.

**P05** (b) (1) A successor contractor or successor subcontractor shall retain, for a 60-day transition employment period, employees who have been employed by the terminated contractor or its subcontractors, if any, for the preceding four months or longer at the site or sites covered by the successor service contract unless the successor contractor or successor subcontractor has reasonable and substantiated cause not to hire a particular employee based on that employee’s performance or conduct while working under the terminated contract.

**P06** This requirement shall be stated by awarding authorities in all initial bid packages that are governed by this chapter.

**P07** (2) The successor contractor or successor subcontractor shall make a written offer of employment to each employee, as required by this section, in the employee’s primary language or another language in which the employee is literate.

**P08** That offer shall state the time within which the employee must accept that offer, but in no case may that time be less than 10 days.

**P09** Nothing in this section requires the successor contractor or successor subcontractor to pay the same wages or offer the same benefits as were provided by the prior contractor or prior subcontractor.

**P10** (3) If at any time the successor contractor or successor subcontractor determines that fewer employees are needed to perform services under the successor service contract or successor subcontract than were required by the terminated contractor under the terminated contract or terminated subcontract, the successor contractor or successor subcontractor shall retain employees by seniority within the job classification.

**P11** (c) The successor contractor or successor subcontractor, upon commencing service under the successor service contract, shall provide a list of its employees and a list of employees of its subcontractors providing services at the site or sites covered under that contract to the awarding authority.

**P12** These lists shall indicate which of these employees were employed at the site or sites by the terminated contractor or terminated subcontractor.

**P13** The successor contractor or successor subcontractor shall also provide a list of any of the terminated contractor’s employees who were not retained either by the successor contractor or successor subcontractor, stating the reason these employees were not retained.

**P14** (d) During the 60-day transition employment period, the successor contractor or successor subcontractor shall maintain a preferential hiring list of eligible covered employees not retained by the successor contractor or successor subcontractor from which the successor contractor or successor subcontractor shall hire additional employees until such time as all of the terminated contractor’s or terminated subcontractor’s employees have been offered employment with the successor contractor or successor subcontractor.

**P15** (e) During the initial 60-day transition employment period, the successor contractor or successor subcontractor shall not discharge without cause an employee retained pursuant to this chapter.

**P16** Cause shall be based only on the performance or conduct of the particular employee.

**P17** (f) At the end of the 60-day transition employment period, a successor contractor or successor subcontractor shall provide a written performance evaluation to each employee retained pursuant to this chapter.

**P18** If the employee’s performance during that 60-day period is satisfactory, the successor contractor or successor subcontractor shall offer the employee continued employment.

**P19** Any employment after the 60-day transition employment period shall be at-will employment under which the employee may be terminated without cause.
-/

/-!
## Choices made where the text is open

- What counts as "reasonable and substantiated cause" not to hire (P05)? A court or person must decide; the header takes it as a given fact per employee.
- "preceding four months or longer" (P05): I read it as at least 4 whole months at the site (monthsAtSite >= 4).
- P10 "fewer employees are needed ... than were required by the terminated contractor": I treat the successor's stated need per classification as the cap, with no separate comparison to the terminated contract's headcount.
- If the same classification appears twice in needs, I use the first entry.
- The header does not say whether employees without cause but already offered or declined are still counted; I count all eligible ones.
- A need of 0 positions in a classification: P10 says retain by seniority when fewer are needed, but does not clearly say zero may be retained.
- Whether employees with fewer than four months (or with cause) count against the needed positions when seniority ranking is applied under P10.
-/

/-!
## Points a checker marked as unclear or missing

- P10 only says to retain 'by seniority within the job classification' when fewer employees are needed. The code caps retention per classification at the successor's stated need. The section does not say how many are needed, so this is a fair reading.
- The code has no fact for how many employees the terminated contractor required (P10 compares the successor's need with that number). It assumes any stated need below the eligible count is a reduction.
- Only the retention count is modeled. The notice duties, the 3 working days (P01-P03), the language of the written offer and the 10-day minimum (P07-P08), the lists (P11-P13), the preferential hiring list (P14), discharge for cause (P15-P16) and the evaluation and continued-employment rules (P17-P19) are not modeled.
- monthsAtSite counts whole months, so it cannot show partial months near the four-month line.
-/

namespace CaliforniaLaw.LAB.S1061

/-- An employee of the terminated contractor or its subcontractors at the site (P05, P10). -/
structure Employee where
  /-- Identifier. -/
  id : Nat := 0
  /-- Job classification (P10). -/
  jobClassification : String := ""
  /-- Whole months employed at the site(s) by the terminated contractor or its subcontractors (P05: four months or longer). -/
  monthsAtSite : Nat := 0
  /-- Seniority in days within the employer; larger means more senior (P10). -/
  seniorityDays : Nat := 0
  /-- The person is a covered "employee" under Sec. 1060(c): service employee, 15+ hours/week, primary place of work in California, not managerial, supervisory or confidential. -/
  isCoveredEmployee : Bool := true
  /-- The successor has reasonable and substantiated cause not to hire this employee, based on the employee's performance or conduct under the terminated contract (P05). -/
  hasCauseNotToHire : Bool := false
  deriving DecidableEq, Repr

/-- Number of positions the successor needs in a job classification (P10). -/
structure Need where
  /-- Job classification. -/
  jobClassification : String := ""
  /-- Positions the successor needs in that classification. -/
  positionsNeeded : Nat := 0
  deriving DecidableEq, Repr

/-- A successor contract situation. -/
structure Case where
  /-- The new contract is a "successor service contract" per Sec. 1060(g) (P05; same services at same facility, previous contract ended within 30 days, or delayed to avoid the chapter). -/
  isSuccessorServiceContract : Bool := true
  /-- Employees of the terminated contractor and its subcontractors at the covered site(s). -/
  employees : List Employee := []
  /-- Successor's needs per classification (P10). A classification not listed means no reduction: all eligible employees there are needed. -/
  needs : List Need := []
  deriving DecidableEq, Repr

/- Helper: an employee is eligible for retention. -/
/- "employees who have been employed by the terminated contractor or its subcontractors, if any,
   for the preceding four months or longer at the site ... unless the successor ... has reasonable
   and substantiated cause not to hire a particular employee based on that employee’s performance
   or conduct" ("unless" attaches to the individual employee). Only covered "employees". -/
def eligible (e : Employee) : Bool :=
  e.isCoveredEmployee && decide (e.monthsAtSite ≥ 4) && !e.hasCauseNotToHire

/- Helper: distinct job classifications among employees. -/
def classesOf : List Employee → List String → List String
  | [], acc => acc
  | e :: es, acc =>
    if acc.contains e.jobClassification then classesOf es acc
    else classesOf es (e.jobClassification :: acc)

/- "If at any time the successor ... determines that fewer employees are needed ... shall retain
   employees by seniority within the job classification." The count in a class is the lesser of
   eligible employees and positions needed; seniority only decides who, not how many.
   If a classification has two Need entries the first is used. -/
def retainedInClass (elig : List Employee) (needs : List Need) (cls : String) : Nat :=
  let n := (elig.filter (fun e => e.jobClassification == cls)).length
  match needs.find? (fun d => d.jobClassification == cls) with
  | some d => Nat.min n d.positionsNeeded
  | none => n

/-- How many employees the successor contractor/subcontractor must retain for the 60-day transition period (P05, P10): for a successor contract, per job classification, the covered employees with 4+ months at the site and no cause not to hire, capped at the positions needed (chosen by seniority). Total over all classifications. Does NOT cover wages, offers, lists, discharge or evaluations (P07-P19). -/
/- "A successor contractor or successor subcontractor shall retain, for a 60-day transition
   employment period, employees who have been employed ... for the preceding four months or
   longer" -/
def mustRetainCount (c : Case) : Nat :=
  if c.isSuccessorServiceContract then
    let elig := c.employees.filter eligible
    (classesOf elig []).foldl (fun s cls => s + retainedInClass elig c.needs cls) 0
  else 0

-- Tests
#guard mustRetainCount {} == 0
#guard mustRetainCount { employees := [{ id := 1, jobClassification := "A", monthsAtSite := 4 }] } == 1
#guard mustRetainCount { employees := [{ id := 1, jobClassification := "A", monthsAtSite := 3 }] } == 0
#guard mustRetainCount { employees := [{ id := 1, jobClassification := "A", monthsAtSite := 5 }] } == 1
#guard mustRetainCount { employees := [{ id := 1, jobClassification := "A", monthsAtSite := 12, hasCauseNotToHire := true }] } == 0
#guard mustRetainCount { employees := [{ id := 1, jobClassification := "A", monthsAtSite := 12, isCoveredEmployee := false }] } == 0
#guard mustRetainCount { isSuccessorServiceContract := false, employees := [{ id := 1, jobClassification := "A", monthsAtSite := 12 }] } == 0
#guard mustRetainCount { employees := [{ id := 1, jobClassification := "A", monthsAtSite := 6, seniorityDays := 10 }, { id := 2, jobClassification := "A", monthsAtSite := 6, seniorityDays := 20 }], needs := [{ jobClassification := "A", positionsNeeded := 1 }] } == 1
#guard mustRetainCount { employees := [{ id := 1, jobClassification := "A", monthsAtSite := 6 }, { id := 2, jobClassification := "A", monthsAtSite := 6 }], needs := [{ jobClassification := "A", positionsNeeded := 2 }] } == 2
#guard mustRetainCount { employees := [{ id := 1, jobClassification := "A", monthsAtSite := 6 }, { id := 2, jobClassification := "A", monthsAtSite := 6 }], needs := [{ jobClassification := "A", positionsNeeded := 5 }] } == 2
#guard mustRetainCount { employees := [{ id := 1, jobClassification := "A", monthsAtSite := 6 }, { id := 2, jobClassification := "A", monthsAtSite := 6 }], needs := [{ jobClassification := "A", positionsNeeded := 0 }] } == 0
#guard mustRetainCount { employees := [{ id := 1, jobClassification := "A", monthsAtSite := 6 }, { id := 2, jobClassification := "A", monthsAtSite := 6 }, { id := 3, jobClassification := "B", monthsAtSite := 6 }], needs := [{ jobClassification := "A", positionsNeeded := 1 }] } == 2

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- one employee 4 months (P05): four months or longer
#guard (mustRetainCount {employees := [{id := 1, jobClassification := "janitor", monthsAtSite := 4}]} == 1)

-- one employee 3 months (P05): under four months
#guard (mustRetainCount {employees := [{id := 1, jobClassification := "janitor", monthsAtSite := 3}]} == 0)

-- one employee 5 months (P05): over four months
#guard (mustRetainCount {employees := [{id := 1, jobClassification := "janitor", monthsAtSite := 5}]} == 1)

-- not a successor contract (P05): duty is on successor contractors
#guard (mustRetainCount {isSuccessorServiceContract := false, employees := [{id := 1, jobClassification := "janitor", monthsAtSite := 12}]} == 0)

-- not covered employee (P05): only employees as defined
#guard (mustRetainCount {employees := [{id := 1, jobClassification := "janitor", monthsAtSite := 12, isCoveredEmployee := false}]} == 0)

-- cause not to hire (P05): reasonable and substantiated cause exception
#guard (mustRetainCount {employees := [{id := 1, jobClassification := "janitor", monthsAtSite := 12, hasCauseNotToHire := true}]} == 0)

-- empty list (P05): nobody to retain
#guard (mustRetainCount {employees := []} == 0)

-- mixed eligibility no needs (P05): ids 1 and 4 qualify
#guard (mustRetainCount {employees := [{id := 1, jobClassification := "janitor", monthsAtSite := 4}, {id := 2, jobClassification := "janitor", monthsAtSite := 3}, {id := 3, jobClassification := "janitor", monthsAtSite := 10, hasCauseNotToHire := true}, {id := 4, jobClassification := "janitor", monthsAtSite := 24}]} == 2)

-- fewer needed: 3 eligible need 1 (P05 P10): fewer needed, retain by seniority up to need
#guard (mustRetainCount {employees := [{id := 1, jobClassification := "janitor", monthsAtSite := 6, seniorityDays := 100}, {id := 2, jobClassification := "janitor", monthsAtSite := 6, seniorityDays := 200}, {id := 3, jobClassification := "janitor", monthsAtSite := 6, seniorityDays := 300}], needs := [{jobClassification := "janitor", positionsNeeded := 1}]} == 1)

-- need 2 of 3 eligible (P05 P10): capped at positions needed
#guard (mustRetainCount {employees := [{id := 1, jobClassification := "janitor", monthsAtSite := 6}, {id := 2, jobClassification := "janitor", monthsAtSite := 6}, {id := 3, jobClassification := "janitor", monthsAtSite := 6}], needs := [{jobClassification := "janitor", positionsNeeded := 2}]} == 2)

-- need exceeds eligible (P05 P10): only eligible employees must be retained
#guard (mustRetainCount {employees := [{id := 1, jobClassification := "janitor", monthsAtSite := 6}, {id := 2, jobClassification := "janitor", monthsAtSite := 6}], needs := [{jobClassification := "janitor", positionsNeeded := 5}]} == 2)

-- need equals eligible (P05 P10): no reduction
#guard (mustRetainCount {employees := [{id := 1, jobClassification := "janitor", monthsAtSite := 6}, {id := 2, jobClassification := "janitor", monthsAtSite := 6}], needs := [{jobClassification := "janitor", positionsNeeded := 2}]} == 2)

-- two classes, one reduced (P05 P10): per classification: janitor 1, guard unlisted 2
#guard (mustRetainCount {employees := [{id := 1, jobClassification := "janitor", monthsAtSite := 6}, {id := 2, jobClassification := "janitor", monthsAtSite := 6}, {id := 3, jobClassification := "guard", monthsAtSite := 6}, {id := 4, jobClassification := "guard", monthsAtSite := 8}], needs := [{jobClassification := "janitor", positionsNeeded := 1}]} == 3)

-- need for absent class only (P05 P10): janitor class not reduced
#guard (mustRetainCount {employees := [{id := 1, jobClassification := "janitor", monthsAtSite := 6}], needs := [{jobClassification := "guard", positionsNeeded := 0}]} == 1)

-- cap with ineligible ones present (P05 P10): min of 2 eligible and need 1
#guard (mustRetainCount {employees := [{id := 1, jobClassification := "janitor", monthsAtSite := 2, seniorityDays := 900}, {id := 2, jobClassification := "janitor", monthsAtSite := 6, seniorityDays := 100}, {id := 3, jobClassification := "janitor", monthsAtSite := 6, seniorityDays := 50}], needs := [{jobClassification := "janitor", positionsNeeded := 1}]} == 1)

end CaliforniaLaw.LAB.S1061
