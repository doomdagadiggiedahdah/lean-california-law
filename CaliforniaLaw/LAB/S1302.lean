/-!
# Labor Code § 1302

Status: **passed**

## The law

Stats. 2017, Ch. 561, Sec. 152 (AB 1516, 2017-18 session). In force from 2018-01-01.

**P01** The attendance supervisor, who is a full-time attendance supervisor performing no other duties, of any county, city and county, or school district in which any place of employment is situated, or the probation officer of the county, may at any time, enter the place of employment for the purpose of examining permits to work or to employ of all minors employed in the place of employment, or for the purpose of investigating violations of this chapter or of Chapter 2 (commencing with Section 48200), 3 (commencing with Section 48400), or 7 (commencing with Section 49100) of Part 27 of the Education Code.

**P02** If an attendance supervisor or probation officer is denied entrance to the place of employment, or if any violations of laws relating to the employment of minors are found to exist, the attendance supervisor or
probation officer shall report the denial of entrance or the violation to the Labor Commissioner.

**P03** The report shall be made within 48 hours and shall be in writing, setting forth the fact that he or she has good cause to believe that these laws are being violated in the place of employment, and describing the nature of the violation.
-/

/-!
## Choices made where the text is open

- Does the report duty in P02 apply to an attendance supervisor who is not full-time or whose jurisdiction does not cover the place? I applied it to any official of either kind.
- From what moment do the 48 hours run (denial or finding)? The text does not say; the rule only returns 48.
- Does "good cause to believe" in P03 add a condition on the duty to report? I did not model it.
- Does "the county" for a probation officer mean the county where the place is situated? I assumed yes (jurisdictionCoversPlace).
- Report duty when the official is `other`, or an attendance supervisor who is not full-time or out of jurisdiction, but was denied entrance or found violations: P02 speaks of "an attendance supervisor or probation officer" without restating P01's qualifications; left out.
-/

/-!
## Points a checker marked as unclear or missing

- P02 says 'an attendance supervisor'. The code puts the report duty on any attendance supervisor, even one who is not full-time. The words could also mean only the P01 full-time supervisor.
- the code treats the full-time/no-other-duties clause as applying to the attendance supervisor only, not to the probation officer. That is the natural grammar.
- P03's content requirements (in writing, stating good cause, describing the nature of the violation) are not modelled. Only the 48-hour deadline is returned.
-/

namespace CaliforniaLaw.LAB.S1302

/-- Which kind of official is acting (P01). -/
inductive Official where
  /-- Attendance supervisor of a county, city and county, or school district in which the place of employment is situated. -/
  | attendanceSupervisor
  /-- Probation officer of the county. -/
  | probationOfficer
  /-- Anyone else. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about one visit to a place of employment. -/
structure Case where
  /-- Who the official is (P01). -/
  official : Official := Official.other
  /-- For an attendance supervisor: is a full-time attendance supervisor performing no other duties (P01). -/
  fullTimeNoOtherDuties : Bool := false
  /-- The attendance supervisor's county, city and county, or school district is one in which the place of employment is situated; for a probation officer, the county is the one where it is situated (P01). -/
  jurisdictionCoversPlace : Bool := false
  /-- Purpose of entry is examining work permits of employed minors, or investigating violations of this chapter or Education Code Part 27 Chapters 2, 3 or 7 (P01). -/
  purposeIsPermitsOrViolations : Bool := false
  /-- The official was denied entrance to the place of employment (P02). -/
  deniedEntrance : Bool := false
  /-- Violations of laws relating to employment of minors were found to exist (P02). -/
  violationsFound : Bool := false
  /-- Hours elapsed since the denial or finding of violation (P03). -/
  hoursSinceDenialOrFinding : Nat := 0
  deriving DecidableEq, Repr

/-- Whether the official may enter the place of employment at any time for the P01 purposes. Does not cover whether the employer must admit them or any penalty. -/
-- "The attendance supervisor, who is a full-time attendance supervisor performing no other
-- duties, of any county, city and county, or school district in which any place of employment
-- is situated, or the probation officer of the county, may at any time, enter the place of
-- employment for the purpose of examining permits ... or for the purpose of investigating
-- violations ..."
-- The full-time condition is read as attaching to the attendance supervisor only.
def mayEnter (c : Case) : Bool :=
  c.jurisdictionCoversPlace && c.purposeIsPermitsOrViolations &&
  (match c.official with
   | Official.attendanceSupervisor => c.fullTimeNoOtherDuties
   | Official.probationOfficer => true
   | Official.other => false)

/-- Number of hours within which a written report to the Labor Commissioner must be made (P02, P03): `some 48` if a report is required (entrance denied or violations found), `none` if no report is required. Does not cover the report's content or penalties for late reports. -/
-- "If an attendance supervisor or probation officer is denied entrance to the place of
-- employment, or if any violations of laws relating to the employment of minors are found to
-- exist, the attendance supervisor or probation officer shall report ... to the Labor
-- Commissioner. The report shall be made within 48 hours and shall be in writing ..."
-- Plainest reading: any attendance supervisor or probation officer (by kind); the 48 hours
-- is the deadline, so hoursSinceDenialOrFinding does not change the answer.
def reportDeadlineHours (c : Case) : Option Nat :=
  match c.official with
  | Official.other => none
  | Official.attendanceSupervisor => if c.deniedEntrance || c.violationsFound then some 48 else none
  | Official.probationOfficer => if c.deniedEntrance || c.violationsFound then some 48 else none

#guard mayEnter { official := Official.attendanceSupervisor, fullTimeNoOtherDuties := true, jurisdictionCoversPlace := true, purposeIsPermitsOrViolations := true } == true
#guard mayEnter { official := Official.attendanceSupervisor, fullTimeNoOtherDuties := false, jurisdictionCoversPlace := true, purposeIsPermitsOrViolations := true } == false
#guard mayEnter { official := Official.probationOfficer, jurisdictionCoversPlace := true, purposeIsPermitsOrViolations := true } == true
#guard mayEnter { official := Official.probationOfficer, jurisdictionCoversPlace := false, purposeIsPermitsOrViolations := true } == false
#guard mayEnter { official := Official.probationOfficer, jurisdictionCoversPlace := true, purposeIsPermitsOrViolations := false } == false
#guard mayEnter { official := Official.other, fullTimeNoOtherDuties := true, jurisdictionCoversPlace := true, purposeIsPermitsOrViolations := true } == false
#guard reportDeadlineHours { official := Official.attendanceSupervisor, deniedEntrance := true } == some 48
#guard reportDeadlineHours { official := Official.probationOfficer, violationsFound := true } == some 48
#guard reportDeadlineHours { official := Official.probationOfficer } == none
#guard reportDeadlineHours { official := Official.other, deniedEntrance := true } == none
#guard reportDeadlineHours { official := Official.attendanceSupervisor, violationsFound := true, hoursSinceDenialOrFinding := 48 } == some 48

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- full-time AS, own district, proper purpose (P01): all P01 conditions met
#guard (mayEnter {official := Official.attendanceSupervisor, fullTimeNoOtherDuties := true, jurisdictionCoversPlace := true, purposeIsPermitsOrViolations := true} == true)

-- AS not full-time (P01): must be full-time performing no other duties
#guard (mayEnter {official := Official.attendanceSupervisor, fullTimeNoOtherDuties := false, jurisdictionCoversPlace := true, purposeIsPermitsOrViolations := true} == false)

-- AS other jurisdiction (P01): place must be situated in AS's jurisdiction
#guard (mayEnter {official := Official.attendanceSupervisor, fullTimeNoOtherDuties := true, jurisdictionCoversPlace := false, purposeIsPermitsOrViolations := true} == false)

-- AS wrong purpose (P01): entry is only for the stated purposes
#guard (mayEnter {official := Official.attendanceSupervisor, fullTimeNoOtherDuties := true, jurisdictionCoversPlace := true, purposeIsPermitsOrViolations := false} == false)

-- probation officer, not full-time flag (P01): full-time condition applies only to attendance supervisor
#guard (mayEnter {official := Official.probationOfficer, fullTimeNoOtherDuties := false, jurisdictionCoversPlace := true, purposeIsPermitsOrViolations := true} == true)

-- probation officer other county (P01): probation officer of the county where place is situated
#guard (mayEnter {official := Official.probationOfficer, jurisdictionCoversPlace := false, purposeIsPermitsOrViolations := true} == false)

-- other official (P01): only AS or probation officer
#guard (mayEnter {official := Official.other, fullTimeNoOtherDuties := true, jurisdictionCoversPlace := true, purposeIsPermitsOrViolations := true} == false)

-- AS denied entrance (P02 P03): denial must be reported within 48 hours
#guard (reportDeadlineHours {official := Official.attendanceSupervisor, fullTimeNoOtherDuties := true, jurisdictionCoversPlace := true, purposeIsPermitsOrViolations := true, deniedEntrance := true} == (some 48 : Option Nat))

-- PO violations found (P02 P03): violations must be reported within 48 hours
#guard (reportDeadlineHours {official := Official.probationOfficer, jurisdictionCoversPlace := true, purposeIsPermitsOrViolations := true, violationsFound := true} == (some 48 : Option Nat))

-- AS nothing found (P02): no denial, no violation, no report
#guard (reportDeadlineHours {official := Official.attendanceSupervisor, fullTimeNoOtherDuties := true, jurisdictionCoversPlace := true, purposeIsPermitsOrViolations := true} == (none : Option Nat))

-- AS both, 100 hours later (P02 P03): deadline is 48 hours regardless of elapsed time
#guard (reportDeadlineHours {official := Official.attendanceSupervisor, fullTimeNoOtherDuties := true, jurisdictionCoversPlace := true, purposeIsPermitsOrViolations := true, deniedEntrance := true, violationsFound := true, hoursSinceDenialOrFinding := 100} == (some 48 : Option Nat))

-- PO denied at 48 hours (P02 P03): deadline 48 hours
#guard (reportDeadlineHours {official := Official.probationOfficer, jurisdictionCoversPlace := true, purposeIsPermitsOrViolations := true, deniedEntrance := true, hoursSinceDenialOrFinding := 48} == (some 48 : Option Nat))

-- PO nothing found (P02): no report required
#guard (reportDeadlineHours {official := Official.probationOfficer, jurisdictionCoversPlace := true, purposeIsPermitsOrViolations := true, hoursSinceDenialOrFinding := 5} == (none : Option Nat))

end CaliforniaLaw.LAB.S1302
