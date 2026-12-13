/-!
# Labor Code § 1060

Status: **passed**

## The law

Stats. 2001, Ch. 795, Sec. 1 (SB 20, 2001-02 session). In force from 2002-01-01.

**P01** The following definitions shall apply throughout this chapter:

**P02** (a) “Awarding authority” means any person that awards or otherwise enters into contracts for janitorial or building maintenance services performed within the State of California, including any subcontracts for janitorial or building maintenance services.

**P03** (b) “Contractor” means any person that employs 25 or more individuals and that enters into a service contract with the awarding authority.

**P04** (c) “Employee” means any person employed as a service employee of a contractor or subcontractor who works at least 15 hours per week and whose primary place of employment is in the State of California under a contract to provide janitorial or building maintenance services. “Employee” does not include a person who is a managerial, supervisory, or confidential employee, including those employees who would be so defined under the federal Fair Labor Standards Act.

**P05** (d) “Person” means any individual, proprietorship, partnership, joint venture, corporation, limited liability company, trust, association, or other entity that may employ individuals or enter into contracts.

**P06** (e) “Service contract” means any contract that has the principal purpose of providing services through the use of service employees.

**P07** (f) “Subcontractor” means any person who is not an employee who enters into a contract with a contractor to assist the contractor in performing a service contract.

**P08** (g) “Successor service contract” means a service contract for the performance of essentially the same services as were previously performed pursuant to a different service contract at the same facility that terminated within the previous 30 days.

**P09** A service contract entered into more than 30 days after the termination of a predecessor service contract shall be considered a “successor service contract” if its execution was delayed for the purpose of avoiding application of this chapter.
-/

/-!
## Choices made where the text is open

- Is a "contractor" required to hold a janitorial/building-maintenance contract in California? I required it, because "awarding authority" is defined by such contracts (P02).
- Does the P09 anti-avoidance rule (more than 30 days after termination) still require the same services at the same facility? I assumed yes, since it refers to a "predecessor service contract".
- Is a contract 30 days after termination "within the previous 30 days"? I assumed yes (30 or fewer days).
- Does "successor service contract" itself require the principal-purpose test of a service contract (P06)? The header has no fact for it in this check, so I did not require it.
- The header has no fact for "subcontractor" or "person"; I did not model them. Is a subcontractor's own headcount or status needed?
- Whether "contractor" (P03) also requires the contract to be for janitorial/building maintenance or have principal purpose of service employees, beyond entering a service contract with the awarding authority; tests keep those true.
- Whether P09 (delayed execution, more than 30 days) still requires essentially the same services at the same facility; P09 does not repeat that condition.
- Whether a contract with no principal purpose of service employees can be a successor service contract; tests keep it true.
-/

/-!
## Points a checker marked as unclear or missing

- isContractor also requires the contract to be for janitorial/building maintenance services in California. P03 only says 'a service contract with the awarding authority'. P02 defines the awarding authority by such contracts, so requiring the contract itself to be janitorial is a fair reading.
- P09 is applied only when there is a predecessor at the same facility for the same services. The words 'predecessor service contract' support this.
- isContractor requires the contract itself to be janitorial/building maintenance in CA (janitorialOrBuildingMaintenanceInCA). P02 makes a counterparty an 'awarding authority' because it awards such contracts, so requiring the contract to be of that kind is a fair reading.
- in P09, the code still requires same services at the same facility (P08) when the delay was to avoid the chapter. That is a fair reading of 'successor service contract'.
-/

namespace CaliforniaLaw.LAB.S1060

/-- A situation about one employer/contract/worker under LAB-1060 definitions. -/
structure Case where
  /-- Number of individuals the person (the possible contractor) employs (P03). -/
  employerHeadcount : Nat := 0
  /-- The person enters into a service contract with an awarding authority (P03). -/
  entersContractWithAwardingAuthority : Bool := false
  /-- The contract's principal purpose is providing services through the use of service employees (P06). -/
  principalPurposeServiceEmployees : Bool := false
  /-- The contract is for janitorial or building maintenance services performed in California (P02, P04). -/
  janitorialOrBuildingMaintenanceInCA : Bool := false
  /-- The worker is a service employee of a contractor or subcontractor (P04). -/
  workerIsServiceEmployee : Bool := false
  /-- The worker's hours worked per week (P04). -/
  workerHoursPerWeek : Nat := 0
  /-- The worker's primary place of employment is in California under such a contract (P04). -/
  workerPrimaryPlaceCalifornia : Bool := false
  /-- The worker is a managerial, supervisory or confidential employee, including as so defined under the federal FLSA (P04). -/
  workerManagerialSupervisoryConfidential : Bool := false
  /-- The new contract is for essentially the same services as a previous different service contract at the same facility (P08). -/
  sameServicesSameFacilityAsPredecessor : Bool := false
  /-- Days between termination of the predecessor contract and the new contract being entered; none if no predecessor (P08, P09). -/
  daysAfterPredecessorTerminated : Option Nat := none
  /-- The new contract's execution was delayed for the purpose of avoiding application of the chapter (P09). -/
  executionDelayedToAvoidChapter : Bool := false
  deriving DecidableEq, Repr

/-- 1 if the person is a "contractor" (P03), else 0. Does not cover any other duty under the chapter. -/
-- "Contractor" means any person that employs 25 or more individuals and that enters
-- into a service contract with the awarding authority." (P03)
-- "Service contract" means any contract that has the principal purpose of providing
-- services through the use of service employees." (P06)
-- "Awarding authority" ... contracts for janitorial or building maintenance services
-- performed within the State of California (P02)
-- Reading: all of these must hold (plainest reading; see the open points above).
def isContractor (c : Case) : Nat :=
  if c.employerHeadcount >= 25 && c.entersContractWithAwardingAuthority
      && c.principalPurposeServiceEmployees && c.janitorialOrBuildingMaintenanceInCA
  then 1 else 0

/-- 1 if the worker is an "employee" as defined (P04), else 0. Does not cover subcontractor status or rights. -/
-- "'Employee' means any person employed as a service employee of a contractor or
-- subcontractor who works at least 15 hours per week and whose primary place of
-- employment is in the State of California under a contract to provide janitorial or
-- building maintenance services. 'Employee' does not include a person who is a
-- managerial, supervisory, or confidential employee ..." (P04)
def isEmployee (c : Case) : Nat :=
  if c.workerIsServiceEmployee && c.workerHoursPerWeek >= 15
      && c.workerPrimaryPlaceCalifornia && c.janitorialOrBuildingMaintenanceInCA
      && !c.workerManagerialSupervisoryConfidential
  then 1 else 0

/-- 1 if the new contract is a "successor service contract" (P08, P09), else 0. Does not cover obligations that follow. -/
-- "'Successor service contract' means a service contract for the performance of
-- essentially the same services as were previously performed pursuant to a different
-- service contract at the same facility that terminated within the previous 30 days." (P08)
-- "A service contract entered into more than 30 days after the termination of a
-- predecessor service contract shall be considered a 'successor service contract' if its
-- execution was delayed for the purpose of avoiding application of this chapter." (P09)
-- Reading: exactly 30 days counts as "within" 30 days; P09 also needs same services/facility.
def isSuccessorContract (c : Case) : Nat :=
  match c.daysAfterPredecessorTerminated with
  | none => 0
  | some d =>
    if c.principalPurposeServiceEmployees && c.sameServicesSameFacilityAsPredecessor
        && (d <= 30 || (d > 30 && c.executionDelayedToAvoidChapter))
    then 1 else 0

#guard isContractor { employerHeadcount := 25, entersContractWithAwardingAuthority := true, principalPurposeServiceEmployees := true, janitorialOrBuildingMaintenanceInCA := true } == 1
#guard isContractor { employerHeadcount := 24, entersContractWithAwardingAuthority := true, principalPurposeServiceEmployees := true, janitorialOrBuildingMaintenanceInCA := true } == 0
#guard isContractor { employerHeadcount := 26, entersContractWithAwardingAuthority := false, principalPurposeServiceEmployees := true, janitorialOrBuildingMaintenanceInCA := true } == 0
#guard isEmployee { workerIsServiceEmployee := true, workerHoursPerWeek := 15, workerPrimaryPlaceCalifornia := true, janitorialOrBuildingMaintenanceInCA := true } == 1
#guard isEmployee { workerIsServiceEmployee := true, workerHoursPerWeek := 14, workerPrimaryPlaceCalifornia := true, janitorialOrBuildingMaintenanceInCA := true } == 0
#guard isEmployee { workerIsServiceEmployee := true, workerHoursPerWeek := 16, workerPrimaryPlaceCalifornia := true, janitorialOrBuildingMaintenanceInCA := true, workerManagerialSupervisoryConfidential := true } == 0
#guard isSuccessorContract { principalPurposeServiceEmployees := true, sameServicesSameFacilityAsPredecessor := true, daysAfterPredecessorTerminated := some 30 } == 1
#guard isSuccessorContract { principalPurposeServiceEmployees := true, sameServicesSameFacilityAsPredecessor := true, daysAfterPredecessorTerminated := some 31 } == 0
#guard isSuccessorContract { principalPurposeServiceEmployees := true, sameServicesSameFacilityAsPredecessor := true, daysAfterPredecessorTerminated := some 31, executionDelayedToAvoidChapter := true } == 1
#guard isSuccessorContract { principalPurposeServiceEmployees := true, sameServicesSameFacilityAsPredecessor := true, daysAfterPredecessorTerminated := none } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- contractor exactly 25 (P03): 25 or more individuals and a service contract with the awarding authority
#guard (isContractor {employerHeadcount := 25, entersContractWithAwardingAuthority := true, principalPurposeServiceEmployees := true, janitorialOrBuildingMaintenanceInCA := true} == 1)

-- contractor 24 (P03): under 25
#guard (isContractor {employerHeadcount := 24, entersContractWithAwardingAuthority := true, principalPurposeServiceEmployees := true, janitorialOrBuildingMaintenanceInCA := true} == 0)

-- contractor 26 (P03): over 25
#guard (isContractor {employerHeadcount := 26, entersContractWithAwardingAuthority := true, principalPurposeServiceEmployees := true, janitorialOrBuildingMaintenanceInCA := true} == 1)

-- contractor 100 without contract (P03): must enter into a service contract with the awarding authority
#guard (isContractor {employerHeadcount := 100, entersContractWithAwardingAuthority := false, principalPurposeServiceEmployees := true, janitorialOrBuildingMaintenanceInCA := true} == 0)

-- employee exactly 15 hours (P04): at least 15 hours per week
#guard (isEmployee {workerIsServiceEmployee := true, workerHoursPerWeek := 15, workerPrimaryPlaceCalifornia := true, janitorialOrBuildingMaintenanceInCA := true} == 1)

-- employee 14 hours (P04): under 15 hours
#guard (isEmployee {workerIsServiceEmployee := true, workerHoursPerWeek := 14, workerPrimaryPlaceCalifornia := true, janitorialOrBuildingMaintenanceInCA := true} == 0)

-- employee 16 hours (P04): over 15 hours
#guard (isEmployee {workerIsServiceEmployee := true, workerHoursPerWeek := 16, workerPrimaryPlaceCalifornia := true, janitorialOrBuildingMaintenanceInCA := true} == 1)

-- supervisor 40 hours (P04): managerial, supervisory, confidential excluded
#guard (isEmployee {workerIsServiceEmployee := true, workerHoursPerWeek := 40, workerPrimaryPlaceCalifornia := true, janitorialOrBuildingMaintenanceInCA := true, workerManagerialSupervisoryConfidential := true} == 0)

-- not service employee (P04): must be a service employee
#guard (isEmployee {workerIsServiceEmployee := false, workerHoursPerWeek := 40, workerPrimaryPlaceCalifornia := true, janitorialOrBuildingMaintenanceInCA := true} == 0)

-- primary place outside CA (P04): primary place of employment must be in California
#guard (isEmployee {workerIsServiceEmployee := true, workerHoursPerWeek := 40, workerPrimaryPlaceCalifornia := false, janitorialOrBuildingMaintenanceInCA := true} == 0)

-- successor at 30 days (P08): terminated within the previous 30 days
#guard (isSuccessorContract {principalPurposeServiceEmployees := true, janitorialOrBuildingMaintenanceInCA := true, sameServicesSameFacilityAsPredecessor := true, daysAfterPredecessorTerminated := some 30} == 1)

-- successor at 29 days (P08): within 30 days
#guard (isSuccessorContract {principalPurposeServiceEmployees := true, janitorialOrBuildingMaintenanceInCA := true, sameServicesSameFacilityAsPredecessor := true, daysAfterPredecessorTerminated := some 29} == 1)

-- 31 days no delay (P08 P09): more than 30 days and not delayed to avoid the chapter
#guard (isSuccessorContract {principalPurposeServiceEmployees := true, janitorialOrBuildingMaintenanceInCA := true, sameServicesSameFacilityAsPredecessor := true, daysAfterPredecessorTerminated := some 31} == 0)

-- 31 days delayed to avoid (P08 P09): P09 delay to avoid chapter
#guard (isSuccessorContract {principalPurposeServiceEmployees := true, janitorialOrBuildingMaintenanceInCA := true, sameServicesSameFacilityAsPredecessor := true, daysAfterPredecessorTerminated := some 31, executionDelayedToAvoidChapter := true} == 1)

-- 90 days delayed to avoid (P09): P09 has no outer limit
#guard (isSuccessorContract {principalPurposeServiceEmployees := true, janitorialOrBuildingMaintenanceInCA := true, sameServicesSameFacilityAsPredecessor := true, daysAfterPredecessorTerminated := some 90, executionDelayedToAvoidChapter := true} == 1)

-- no predecessor (P08): needs a previous contract that terminated
#guard (isSuccessorContract {principalPurposeServiceEmployees := true, janitorialOrBuildingMaintenanceInCA := true, sameServicesSameFacilityAsPredecessor := true, daysAfterPredecessorTerminated := (none : Option Nat)} == 0)

-- different services within 10 days (P08): must be essentially the same services at the same facility
#guard (isSuccessorContract {principalPurposeServiceEmployees := true, janitorialOrBuildingMaintenanceInCA := true, sameServicesSameFacilityAsPredecessor := false, daysAfterPredecessorTerminated := some 10} == 0)

-- same day (P08): within 30 days
#guard (isSuccessorContract {principalPurposeServiceEmployees := true, janitorialOrBuildingMaintenanceInCA := true, sameServicesSameFacilityAsPredecessor := true, daysAfterPredecessorTerminated := some 0} == 1)

-- audit 1 case 0 (whole section): A successor service contract must first be a "service contract", which is a defined term requiring the principal purpose of providing services through service employees. This contract lacks that purpose, so it is not a successor contract even though the services and facility match and only 10 days passed. The result is 0.
#guard (isSuccessorContract { sameServicesSameFacilityAsPredecessor := true, daysAfterPredecessorTerminated := some 10, principalPurposeServiceEmployees := false } == 0)

end CaliforniaLaw.LAB.S1060
