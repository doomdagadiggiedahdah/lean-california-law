/-!
# Labor Code § 1075

Status: **passed**

## The law

Stats. 2016, Ch. 874, Sec. 5 (AB 1669, 2015-16 session). In force from 2017-01-01.

**P01** Notwithstanding any other provision of this chapter, the following shall apply to service contracts for the collection and transportation of solid waste:

**P02** (a) A successor contractor or subcontractor shall be required to retain only employees of a contractor or subcontractor under a prior service contract whose employment would be terminated if the service contract were awarded to another contractor or subcontractor.

**P03** (b) A successor contractor or subcontractor shall not be required to retain an employee of a contractor or subcontractor under a prior service contract under any of the following circumstances:

**P04** (1) If the employee of the prior contractor or subcontractor does not meet any standard hiring qualification lawfully required by the successor contractor or subcontractor for the position.

**P05** (2) If the successor contractor or subcontractor would be required to terminate or reassign an existing employee covered under a collective bargaining agreement with the successor contractor or subcontractor in order to hire the employee of the prior contractor or subcontractor.

**P06** (3) If, and to the extent, the actual number of employees meeting the requirements of this chapter exceeds the number of those employees communicated to bona fide bidders in accordance with paragraph (1) of subdivision (c) of Section 1072.

**P07** (c) An employee or his or her agent shall not bring an action against a successor contractor or subcontractor under subdivision (a) of Section 1073 without first giving the successor contractor or subcontractor written notice of the violation or breach and 30 days to cure the violation or breach.

**P08** An awarding authority shall not terminate a service contract under subdivision (a) of Section 1074 without first giving the successor contractor or subcontractor written notice of the violation or breach and 30 days to cure the violation or breach.

**P09** (d) This chapter shall only apply to service contracts for the collection and transportation of solid waste when an awarding agency decides to let an exclusive solid waste collection and
transportation contract out to bid.

**P10** It is not intended to determine whether or not a local agency should procure a service contract by inviting bids, extend an existing service contract, renegotiate its service contract with the prior contractor, or exercise any other right it possesses pursuant to Section 40059 of the Public Resources Code to determine aspects of solid waste handling that are of local concern.

**P11** (e) This chapter does not modify, limit, or abrogate in any manner any franchise, contract, license, or permit granted or extended by a city, county, or other local government agency before January 1, 2017.
-/

/-!
## Choices made where the text is open

- "30 days to cure": I read this as at least 30 whole days elapsed since written notice (day 30 allowed). Is it more than 30?
- P06 caps the retained count at the number communicated to bidders. Which employees fall outside the cap is not decided; I only count.
- P05 (CBA exception) is a per-employee fact in the header; if several hires together would displace a CBA employee, the header cannot show it.
- P10 (no intent to decide procurement questions) is not modelled.
- What mustRetainCount should be for a contract that is not a solid waste contract (the chapter may apply generally, outside this section's rules).
- Whether the P06 cap compares the communicated number against all employees "meeting the requirements of this chapter" before or after the P04/P05 exclusions, when those differ.
-/

/-!
## Points a checker marked as unclear or missing

- the code applies P11 to the successor's own franchise or contract granted or extended before 2017. P11 does not say whose franchise it means; the code's choice is a fair reading.
- for contracts that are not solid-waste contracts, mustRetainCount returns 0. This section does not govern those contracts, so the output is out of scope, not wrong.
- P10 (no decision about whether to bid, extend, or renegotiate) is a statement of intent with no model effect.
-/

namespace CaliforniaLaw.LAB.S1075

/-- One employee of the contractor or subcontractor under the prior service contract. -/
structure Employee where
  /-- The employee's employment would be terminated if the service contract were awarded to another contractor (P02). -/
  wouldBeTerminated : Bool := false
  /-- The employee meets every standard hiring qualification lawfully required by the successor for the position (P04). -/
  meetsQualifications : Bool := true
  /-- Hiring this employee would require the successor to terminate or reassign an existing employee covered by a collective bargaining agreement with the successor (P05). -/
  displacesCbaEmployee : Bool := false
  deriving DecidableEq, Repr

/-- A successor contractor situation for a service contract. -/
structure Case where
  /-- The contract is a service contract for collection and transportation of solid waste (P01). -/
  solidWasteContract : Bool := false
  /-- The awarding agency decided to let an exclusive solid waste collection and transportation contract out to bid (P09). -/
  exclusiveContractLetOutToBid : Bool := false
  /-- The successor's own franchise, contract, license or permit (the new one being awarded) was granted or extended by a local government before January 1, 2017 (P11). An older prior contractor's contract does NOT make this true. -/
  successorContractGrantedBefore2017 : Bool := false
  /-- All employees of the prior contractor or subcontractor under the prior service contract (P02-P05). -/
  employees : List Employee := []
  /-- Number of employees communicated to bona fide bidders under Sec. 1072(c)(1); none if no number was communicated, meaning no limit applies (P06). -/
  communicatedToBidders : Option Nat := none
  /-- Written notice of the violation or breach was given to the successor (P07, P08). -/
  noticeGiven : Bool := false
  /-- Whole days elapsed since the written notice (P07, P08). -/
  daysSinceNotice : Nat := 0
  deriving DecidableEq, Repr

/-- Number of employees the successor is required to retain (count of people). Employees who would be terminated, meet qualifications and do not displace a CBA employee are eligible; the count is capped at the number communicated to bidders if any (P02-P06, P09, P11). Zero if the chapter does not apply. Does NOT say which employees are chosen. -/
-- (a) "A successor contractor or subcontractor shall be required to retain only
-- employees ... whose employment would be terminated if the service contract were
-- awarded to another contractor or subcontractor."
-- (b) "shall not be required to retain an employee ... (1) [who] does not meet any
-- standard hiring qualification lawfully required ... (2) If the successor ... would be
-- required to terminate or reassign an existing employee covered under a collective
-- bargaining agreement ... (3) If, and to the extent, the actual number of employees
-- meeting the requirements of this chapter exceeds the number of those employees
-- communicated to bona fide bidders".
-- (d) "This chapter shall only apply ... when an awarding agency decides to let an
-- exclusive solid waste collection and transportation contract out to bid."
-- (e) "This chapter does not modify, limit, or abrogate ... any franchise, contract,
-- license, or permit granted or extended ... before January 1, 2017."
-- Reading: eligible count is capped at the communicated number when one exists.
def mustRetainCount (c : Case) : Nat :=
  if c.solidWasteContract && c.exclusiveContractLetOutToBid && !c.successorContractGrantedBefore2017 then
    let n := (c.employees.filter fun e =>
      e.wouldBeTerminated && e.meetsQualifications && !e.displacesCbaEmployee).length
    match c.communicatedToBidders with
    | some k => Nat.min n k
    | none => n
  else
    0

/-- True if an employee may bring an action under Sec. 1073(a) against the successor as far as the notice-and-cure condition of P07 goes (written notice given and 30 days allowed). Does NOT cover the merits or whether the chapter applies. -/
-- "An employee or his or her agent shall not bring an action ... without first giving
-- the successor contractor or subcontractor written notice of the violation or breach
-- and 30 days to cure the violation or breach."
-- Reading: notice given and at least 30 whole days have elapsed.
def mayEmployeeSue (c : Case) : Bool :=
  c.noticeGiven && decide (30 ≤ c.daysSinceNotice)

/-- True if the awarding authority may terminate the contract under Sec. 1074(a) as far as the notice-and-cure condition of P08 goes (written notice given and 30 days allowed). Does NOT cover the merits. -/
-- "An awarding authority shall not terminate a service contract under subdivision (a)
-- of Section 1074 without first giving the successor contractor or subcontractor
-- written notice of the violation or breach and 30 days to cure the violation or breach."
def mayTerminateContract (c : Case) : Bool :=
  c.noticeGiven && decide (30 ≤ c.daysSinceNotice)

#guard mustRetainCount { solidWasteContract := true, exclusiveContractLetOutToBid := true, employees := [{ wouldBeTerminated := true }, { wouldBeTerminated := true }] } == 2
#guard mustRetainCount { solidWasteContract := true, exclusiveContractLetOutToBid := true, employees := [{ wouldBeTerminated := true }, { wouldBeTerminated := true }], communicatedToBidders := some 1 } == 1
#guard mustRetainCount { solidWasteContract := true, exclusiveContractLetOutToBid := true, employees := [{ wouldBeTerminated := true }, { wouldBeTerminated := true }], communicatedToBidders := some 2 } == 2
#guard mustRetainCount { solidWasteContract := true, exclusiveContractLetOutToBid := true, employees := [{ wouldBeTerminated := true }], communicatedToBidders := some 5 } == 1
#guard mustRetainCount { solidWasteContract := true, exclusiveContractLetOutToBid := true, employees := [{ wouldBeTerminated := true }], communicatedToBidders := some 0 } == 0
#guard mustRetainCount { solidWasteContract := true, exclusiveContractLetOutToBid := true, employees := [{}] } == 0
#guard mustRetainCount { solidWasteContract := true, exclusiveContractLetOutToBid := true, employees := [{ wouldBeTerminated := true, meetsQualifications := false }] } == 0
#guard mustRetainCount { solidWasteContract := true, exclusiveContractLetOutToBid := true, employees := [{ wouldBeTerminated := true, displacesCbaEmployee := true }] } == 0
#guard mustRetainCount { exclusiveContractLetOutToBid := true, employees := [{ wouldBeTerminated := true }] } == 0
#guard mustRetainCount { solidWasteContract := true, employees := [{ wouldBeTerminated := true }] } == 0
#guard mustRetainCount { solidWasteContract := true, exclusiveContractLetOutToBid := true, successorContractGrantedBefore2017 := true, employees := [{ wouldBeTerminated := true }] } == 0
#guard mayEmployeeSue { noticeGiven := true, daysSinceNotice := 30 } == true
#guard mayEmployeeSue { noticeGiven := true, daysSinceNotice := 29 } == false
#guard mayEmployeeSue { noticeGiven := false, daysSinceNotice := 60 } == false
#guard mayTerminateContract { noticeGiven := true, daysSinceNotice := 30 } == true
#guard mayTerminateContract { noticeGiven := true, daysSinceNotice := 29 } == false
#guard mayTerminateContract { noticeGiven := false, daysSinceNotice := 60 } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- three eligible, no cap (P02 P09): all would be terminated and qualify
#guard (mustRetainCount {solidWasteContract := true, exclusiveContractLetOutToBid := true, employees := [({wouldBeTerminated := true} : Employee), ({wouldBeTerminated := true} : Employee), ({wouldBeTerminated := true} : Employee)]} == 3)

-- one not terminated (P02): only those whose employment would be terminated
#guard (mustRetainCount {solidWasteContract := true, exclusiveContractLetOutToBid := true, employees := [({wouldBeTerminated := true} : Employee), ({wouldBeTerminated := false} : Employee), ({wouldBeTerminated := true} : Employee)]} == 2)

-- one unqualified (P04): standard hiring qualification not met
#guard (mustRetainCount {solidWasteContract := true, exclusiveContractLetOutToBid := true, employees := [({wouldBeTerminated := true, meetsQualifications := false} : Employee), ({wouldBeTerminated := true} : Employee), ({wouldBeTerminated := true} : Employee)]} == 2)

-- one displaces CBA employee (P05): would displace CBA employee
#guard (mustRetainCount {solidWasteContract := true, exclusiveContractLetOutToBid := true, employees := [({wouldBeTerminated := true, displacesCbaEmployee := true} : Employee), ({wouldBeTerminated := true} : Employee), ({wouldBeTerminated := true} : Employee)]} == 2)

-- cap 2 below eligible 3 (P06): to the extent actual exceeds communicated
#guard (mustRetainCount {solidWasteContract := true, exclusiveContractLetOutToBid := true, communicatedToBidders := some 2, employees := [({wouldBeTerminated := true} : Employee), ({wouldBeTerminated := true} : Employee), ({wouldBeTerminated := true} : Employee)]} == 2)

-- cap equals eligible 3 (P06): does not exceed
#guard (mustRetainCount {solidWasteContract := true, exclusiveContractLetOutToBid := true, communicatedToBidders := some 3, employees := [({wouldBeTerminated := true} : Employee), ({wouldBeTerminated := true} : Employee), ({wouldBeTerminated := true} : Employee)]} == 3)

-- cap 4 above eligible 3 (P06): does not exceed
#guard (mustRetainCount {solidWasteContract := true, exclusiveContractLetOutToBid := true, communicatedToBidders := some 4, employees := [({wouldBeTerminated := true} : Employee), ({wouldBeTerminated := true} : Employee), ({wouldBeTerminated := true} : Employee)]} == 3)

-- cap 2 with one ineligible among 3 (P04 P06): 2 eligible, not exceeding cap 2
#guard (mustRetainCount {solidWasteContract := true, exclusiveContractLetOutToBid := true, communicatedToBidders := some 2, employees := [({wouldBeTerminated := true, meetsQualifications := false} : Employee), ({wouldBeTerminated := true} : Employee), ({wouldBeTerminated := true} : Employee)]} == 2)

-- not let out to bid (P09): chapter applies only when let out to bid
#guard (mustRetainCount {solidWasteContract := true, exclusiveContractLetOutToBid := false, employees := [({wouldBeTerminated := true} : Employee), ({wouldBeTerminated := true} : Employee)]} == 0)

-- successor contract granted before 2017 (P11): chapter does not modify pre-2017 franchise
#guard (mustRetainCount {solidWasteContract := true, exclusiveContractLetOutToBid := true, successorContractGrantedBefore2017 := true, employees := [({wouldBeTerminated := true} : Employee), ({wouldBeTerminated := true} : Employee)]} == 0)

-- no employees (P02): nobody to retain
#guard (mustRetainCount {solidWasteContract := true, exclusiveContractLetOutToBid := true, employees := ([] : List Employee)} == 0)

-- employee sue at day 30 (P07): 30 days to cure given
#guard (mayEmployeeSue {noticeGiven := true, daysSinceNotice := 30} == true)

-- employee sue at day 29 (P07): 30 days not yet given
#guard (mayEmployeeSue {noticeGiven := true, daysSinceNotice := 29} == false)

-- employee sue at day 31 (P07): over 30 days
#guard (mayEmployeeSue {noticeGiven := true, daysSinceNotice := 31} == true)

-- employee sue without notice (P07): written notice required
#guard (mayEmployeeSue {noticeGiven := false, daysSinceNotice := 60} == false)

-- terminate at day 30 (P08): 30 days to cure given
#guard (mayTerminateContract {noticeGiven := true, daysSinceNotice := 30} == true)

-- terminate at day 29 (P08): not yet
#guard (mayTerminateContract {noticeGiven := true, daysSinceNotice := 29} == false)

-- terminate at day 31 (P08): over 30
#guard (mayTerminateContract {noticeGiven := true, daysSinceNotice := 31} == true)

-- terminate without notice (P08): written notice required
#guard (mayTerminateContract {noticeGiven := false, daysSinceNotice := 60} == false)

end CaliforniaLaw.LAB.S1075
