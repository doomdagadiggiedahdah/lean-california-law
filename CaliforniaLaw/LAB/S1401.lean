/-!
# Labor Code § 1401

Status: **passed**

## The law

Stats. 2025, Ch. 229, Sec. 1 (SB 617, 2025-26 session). In force from 2026-01-01.

**P01** (a) An employer may not order a mass layoff, relocation, or termination at a covered establishment unless, 60 days before the order takes effect, the employer gives written notice of the order to the following:

**P02** (1) The employees of the covered establishment affected by the order.

**P03** (2) The Employment Development Department, the local workforce development board, and the chief elected official of each city and county government within which the
termination, relocation, or mass layoff occurs.

**P04** (b) An employer required to give notice of any mass layoff, relocation, or termination under this chapter shall include in its notice the elements required by the federal Worker Adjustment and Retraining Notification Act (29 U.S.C.

**P05** Sec. 2101 et seq.).
(c) An employer required to give notice of any mass layoff, relocation, or termination under this chapter shall include in the notice whether the employer plans to coordinate services, such as a rapid response orientation, through the local workforce development board, the employer plans to coordinate services through a different entity, or the employer does not plan to coordinate services with any entity.

**P06** (1) Regardless of whether the employer chooses to coordinate services with the local workforce development board or another entity, the employer shall include in the notice a functioning email and telephone number of the board and the following description of the rapid response activities offered by the local workforce development board in accordance with Chapter 32 (commencing with Section 3102) of Title 29 of the United States Code:
“Local Workforce Development Boards and their partners help laid off workers find new jobs.

**P07** Visit an America’s Job Center of California location near you.

**P08** You can get help with your resume, practice interviewing, search for jobs, and more.

**P09** You can also learn about training programs to help start a new career.”

**P10** (2) If the employer chooses to coordinate services with the local workforce development board or another entity, the employer shall arrange services within 30 days from the date of the notice.

**P11** (d) An employer required to give notice of any mass layoff, relocation, or termination under this chapter shall include in the
notice a description of the statewide food assistance program known as CalFresh (Chapter 10 (commencing with Section 18900) of Part 6 of Division 9 of the Welfare and Institutions Code), the CalFresh benefits helpline, and a link to the CalFresh internet website.

**P12** (e) An employer required to give notice of any mass layoff, relocation, or termination under this chapter shall include in the notice a functioning email and telephone number of the employer for contact.

**P13** (f) Notwithstanding the requirements of subdivision (a), an employer is not required to provide notice if a mass layoff, relocation, or termination is necessitated by a physical calamity or act of war.
-/

/-!
## Choices made where the text is open

- "60 days before the order takes effect" is read as at least 60 days (60 exactly complies). Please confirm.
- Services "within 30 days from the date of the notice" is read as 30 days or fewer; if the employer chose to coordinate but did not arrange services, it is non-compliant.
- The board's email/telephone and the rapid-response description are required in every notice, whichever coordination choice the employer makes (P06 "Regardless").
- The calamity/war exception (P13) is read as removing the whole duty to give notice, including the content requirements.
- Header: no fact records that the notice stated the correct coordination choice matches the chosen one; only a single yes/no is modelled.
- Header: the "30 days from the date of the notice" is measured by servicesArrangedAfterDays; if no coordination is chosen but services days is present, it is ignored.
-/

/-!
## Points a checker marked as unclear or missing

- The code reads '60 days before the order takes effect' as 'at least 60 days' (giving notice earlier also complies). That is a fair reading.
- Whether the order is at a covered establishment and whether the notice is addressed to each city AND county official are each one yes/no input. The content of the WARN Act elements is outside this text.
-/

namespace CaliforniaLaw.LAB.S1401

/-- Who the employer plans to coordinate services (rapid response) with (P05). -/
inductive Coordination where
  /-- P05: the local workforce development board. -/
  | localBoard
  /-- P05: a different entity. -/
  | otherEntity
  /-- P05: no entity. -/
  | none
  deriving DecidableEq, Repr

/-- Facts about an employer's mass layoff, relocation or termination order and its notice. -/
structure Case where
  /-- P01: the employer orders a mass layoff, relocation or termination (false if no such order). -/
  orderMade : Bool := true
  /-- P01: the order is at a covered establishment (the term is defined elsewhere in the chapter; one yes/no). -/
  atCoveredEstablishment : Bool := true
  /-- P13 (f): the order is necessitated by a physical calamity or act of war. -/
  necessitatedByCalamityOrWar : Bool := false
  /-- P01: days between the written notice and the date the order takes effect (0 if no notice given). -/
  noticeDaysBeforeEffect : Nat := 0
  /-- P01: the notice was in writing. -/
  noticeInWriting : Bool := true
  /-- P02: notice was given to the affected employees of the establishment. -/
  givenToAffectedEmployees : Bool := false
  /-- P03: notice was given to the Employment Development Department. -/
  givenToEDD : Bool := false
  /-- P03: notice was given to the local workforce development board. -/
  givenToLocalBoard : Bool := false
  /-- P03: notice was given to the chief elected official of each city and county where the order occurs. -/
  givenToAllChiefElectedOfficials : Bool := false
  /-- P04-P05 (b): the notice includes the elements required by the federal WARN Act. -/
  includesWarnElements : Bool := false
  /-- P05 (c): the notice states whether the employer plans to coordinate services and with whom. -/
  includesCoordinationStatement : Bool := false
  /-- P06 (c)(1): the notice includes a functioning email and telephone number of the local board. -/
  includesBoardContact : Bool := false
  /-- P06-P09 (c)(1): the notice includes the quoted description of rapid response activities. -/
  includesRapidResponseDescription : Bool := false
  /-- P05, P10: whom the employer chose to coordinate services with. -/
  coordination : Coordination := Coordination.none
  /-- P10 (c)(2): days from the date of the notice until services were arranged (none if not arranged). -/
  servicesArrangedAfterDays : Option Nat := none
  /-- P11 (d): the notice includes a description of CalFresh, the CalFresh benefits helpline and a link to the CalFresh website. -/
  includesCalFreshInfo : Bool := false
  /-- P12 (e): the notice includes a functioning email and telephone number of the employer. -/
  includesEmployerContact : Bool := false
  deriving DecidableEq, Repr

/-- True when the employer must give notice under (a): an order at a covered establishment, not excused by calamity or war (P01, P13). Does NOT cover whether notice was given correctly. -/
/- P01: "An employer may not order a mass layoff, relocation, or termination at a covered establishment unless ..."
   P13: "Notwithstanding the requirements of subdivision (a), an employer is not required to provide notice
   if a mass layoff, relocation, or termination is necessitated by a physical calamity or act of war." -/
def noticeRequired (c : Case) : Bool :=
  c.orderMade && c.atCoveredEstablishment && !c.necessitatedByCalamityOrWar

/-- Helper: services were arranged within 30 days when the employer chose to coordinate (P10).
    If the employer chose no coordination, nothing is required. -/
def servicesOk (c : Case) : Bool :=
  if c.coordination == Coordination.none then true
  else
    match c.servicesArrangedAfterDays with
    | Option.some n => decide (n ≤ 30)
    | Option.none => false

/-- True when the employer complied with the chapter: either no notice was required, or notice was given in time (at least 60 days before effect), to all recipients, with all required contents, and services arranged within 30 days if the employer chose to coordinate (P01-P12). -/
/- P01: "unless, 60 days before the order takes effect, the employer gives written notice"
   P02-P03: recipients; P04: WARN elements; P05: coordination statement;
   P06: "Regardless of whether the employer chooses to coordinate ... shall include ... email and telephone number
   of the board and the following description"; P10: "shall arrange services within 30 days";
   P11: CalFresh; P12: employer contact. -/
def compliesWithNoticeRules (c : Case) : Bool :=
  !noticeRequired c ||
    (c.noticeInWriting && decide (60 ≤ c.noticeDaysBeforeEffect) &&
     c.givenToAffectedEmployees && c.givenToEDD && c.givenToLocalBoard &&
     c.givenToAllChiefElectedOfficials && c.includesWarnElements &&
     c.includesCoordinationStatement && c.includesBoardContact &&
     c.includesRapidResponseDescription && c.includesCalFreshInfo &&
     c.includesEmployerContact && servicesOk c)

/-- Helper for tests: a fully compliant case (no coordination). -/
def okCase : Case :=
  { noticeDaysBeforeEffect := 60, givenToAffectedEmployees := true, givenToEDD := true,
    givenToLocalBoard := true, givenToAllChiefElectedOfficials := true,
    includesWarnElements := true, includesCoordinationStatement := true,
    includesBoardContact := true, includesRapidResponseDescription := true,
    includesCalFreshInfo := true, includesEmployerContact := true }

#guard compliesWithNoticeRules okCase == true
#guard compliesWithNoticeRules { okCase with noticeDaysBeforeEffect := 59 } == false
#guard compliesWithNoticeRules { okCase with noticeDaysBeforeEffect := 61 } == true
#guard compliesWithNoticeRules { okCase with noticeInWriting := false } == false
#guard compliesWithNoticeRules { okCase with givenToEDD := false } == false
#guard compliesWithNoticeRules { okCase with includesBoardContact := false } == false
#guard compliesWithNoticeRules { okCase with includesCalFreshInfo := false } == false
#guard compliesWithNoticeRules { okCase with coordination := Coordination.localBoard, servicesArrangedAfterDays := some 30 } == true
#guard compliesWithNoticeRules { okCase with coordination := Coordination.otherEntity, servicesArrangedAfterDays := some 31 } == false
#guard compliesWithNoticeRules { okCase with coordination := Coordination.localBoard } == false
#guard compliesWithNoticeRules { okCase with noticeDaysBeforeEffect := 0, givenToEDD := false, necessitatedByCalamityOrWar := true } == true
#guard noticeRequired { orderMade := false } == false
#guard noticeRequired { atCoveredEstablishment := false } == false
#guard noticeRequired {} == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- default order at covered establishment needs notice (P01): order at a covered establishment, no calamity: notice required
#guard (noticeRequired {} == true)

-- calamity or war excuses notice (P01 P13): (f) no notice required if necessitated by physical calamity or act of war
#guard (noticeRequired {necessitatedByCalamityOrWar := true} == false)

-- not a covered establishment (P01): (a) applies only at a covered establishment
#guard (noticeRequired {atCoveredEstablishment := false} == false)

-- no order made (P01): (a) applies only when employer orders a layoff, relocation or termination
#guard (noticeRequired {orderMade := false} == false)

-- full notice exactly 60 days (P01 P02 P03 P04 P05 P06 P11 P12): 60 days before, all recipients, all contents, no coordination chosen
#guard (compliesWithNoticeRules {noticeDaysBeforeEffect := 60, givenToAffectedEmployees := true, givenToEDD := true, givenToLocalBoard := true, givenToAllChiefElectedOfficials := true, includesWarnElements := true, includesCoordinationStatement := true, includesBoardContact := true, includesRapidResponseDescription := true, includesCalFreshInfo := true, includesEmployerContact := true} == true)

-- full notice 59 days (P01): less than 60 days before the order takes effect
#guard (compliesWithNoticeRules {noticeDaysBeforeEffect := 59, givenToAffectedEmployees := true, givenToEDD := true, givenToLocalBoard := true, givenToAllChiefElectedOfficials := true, includesWarnElements := true, includesCoordinationStatement := true, includesBoardContact := true, includesRapidResponseDescription := true, includesCalFreshInfo := true, includesEmployerContact := true} == false)

-- full notice 61 days (P01): more than 60 days notice is enough
#guard (compliesWithNoticeRules {noticeDaysBeforeEffect := 61, givenToAffectedEmployees := true, givenToEDD := true, givenToLocalBoard := true, givenToAllChiefElectedOfficials := true, includesWarnElements := true, includesCoordinationStatement := true, includesBoardContact := true, includesRapidResponseDescription := true, includesCalFreshInfo := true, includesEmployerContact := true} == true)

-- calamity, no notice at all (P13): no notice required, so nothing given still complies
#guard (compliesWithNoticeRules {necessitatedByCalamityOrWar := true} == true)

-- calamity, 0 days but full contents (P13): timing does not matter when notice not required
#guard (compliesWithNoticeRules {necessitatedByCalamityOrWar := true, givenToAffectedEmployees := true, givenToEDD := true, givenToLocalBoard := true, givenToAllChiefElectedOfficials := true, includesWarnElements := true, includesCoordinationStatement := true, includesBoardContact := true, includesRapidResponseDescription := true, includesCalFreshInfo := true, includesEmployerContact := true} == true)

-- not covered, nothing given (P01): no notice required
#guard (compliesWithNoticeRules {atCoveredEstablishment := false} == true)

-- required, nothing given (P01): notice required and none given
#guard (compliesWithNoticeRules {} == false)

-- EDD not notified (P03): EDD is a required recipient
#guard (compliesWithNoticeRules {noticeDaysBeforeEffect := 60, givenToAffectedEmployees := true, givenToEDD := false, givenToLocalBoard := true, givenToAllChiefElectedOfficials := true, includesWarnElements := true, includesCoordinationStatement := true, includesBoardContact := true, includesRapidResponseDescription := true, includesCalFreshInfo := true, includesEmployerContact := true} == false)

-- chief elected officials not notified (P03): each city and county chief elected official is a required recipient
#guard (compliesWithNoticeRules {noticeDaysBeforeEffect := 60, givenToAffectedEmployees := true, givenToEDD := true, givenToLocalBoard := true, givenToAllChiefElectedOfficials := false, includesWarnElements := true, includesCoordinationStatement := true, includesBoardContact := true, includesRapidResponseDescription := true, includesCalFreshInfo := true, includesEmployerContact := true} == false)

-- employees not notified (P02): affected employees are required recipients
#guard (compliesWithNoticeRules {noticeDaysBeforeEffect := 60, givenToAffectedEmployees := false, givenToEDD := true, givenToLocalBoard := true, givenToAllChiefElectedOfficials := true, includesWarnElements := true, includesCoordinationStatement := true, includesBoardContact := true, includesRapidResponseDescription := true, includesCalFreshInfo := true, includesEmployerContact := true} == false)

-- notice not in writing (P01): notice must be written
#guard (compliesWithNoticeRules {noticeInWriting := false, noticeDaysBeforeEffect := 60, givenToAffectedEmployees := true, givenToEDD := true, givenToLocalBoard := true, givenToAllChiefElectedOfficials := true, includesWarnElements := true, includesCoordinationStatement := true, includesBoardContact := true, includesRapidResponseDescription := true, includesCalFreshInfo := true, includesEmployerContact := true} == false)

-- missing WARN elements (P04): (b) WARN elements required
#guard (compliesWithNoticeRules {noticeDaysBeforeEffect := 60, givenToAffectedEmployees := true, givenToEDD := true, givenToLocalBoard := true, givenToAllChiefElectedOfficials := true, includesWarnElements := false, includesCoordinationStatement := true, includesBoardContact := true, includesRapidResponseDescription := true, includesCalFreshInfo := true, includesEmployerContact := true} == false)

-- missing CalFresh info (P11): (d) CalFresh description required
#guard (compliesWithNoticeRules {noticeDaysBeforeEffect := 60, givenToAffectedEmployees := true, givenToEDD := true, givenToLocalBoard := true, givenToAllChiefElectedOfficials := true, includesWarnElements := true, includesCoordinationStatement := true, includesBoardContact := true, includesRapidResponseDescription := true, includesCalFreshInfo := false, includesEmployerContact := true} == false)

-- missing employer contact (P12): (e) employer email and phone required
#guard (compliesWithNoticeRules {noticeDaysBeforeEffect := 60, givenToAffectedEmployees := true, givenToEDD := true, givenToLocalBoard := true, givenToAllChiefElectedOfficials := true, includesWarnElements := true, includesCoordinationStatement := true, includesBoardContact := true, includesRapidResponseDescription := true, includesCalFreshInfo := true, includesEmployerContact := false} == false)

-- no coordination, board contact missing (P06): board contact required regardless of coordination choice
#guard (compliesWithNoticeRules {noticeDaysBeforeEffect := 60, givenToAffectedEmployees := true, givenToEDD := true, givenToLocalBoard := true, givenToAllChiefElectedOfficials := true, includesWarnElements := true, includesCoordinationStatement := true, includesBoardContact := false, includesRapidResponseDescription := true, includesCalFreshInfo := true, includesEmployerContact := true, coordination := Coordination.none} == false)

-- rapid response description missing (P06 P07 P08 P09): quoted description required
#guard (compliesWithNoticeRules {noticeDaysBeforeEffect := 60, givenToAffectedEmployees := true, givenToEDD := true, givenToLocalBoard := true, givenToAllChiefElectedOfficials := true, includesWarnElements := true, includesCoordinationStatement := true, includesBoardContact := true, includesRapidResponseDescription := false, includesCalFreshInfo := true, includesEmployerContact := true} == false)

-- local board coordination, arranged at day 30 (P10): within 30 days includes day 30
#guard (compliesWithNoticeRules {noticeDaysBeforeEffect := 60, givenToAffectedEmployees := true, givenToEDD := true, givenToLocalBoard := true, givenToAllChiefElectedOfficials := true, includesWarnElements := true, includesCoordinationStatement := true, includesBoardContact := true, includesRapidResponseDescription := true, includesCalFreshInfo := true, includesEmployerContact := true, coordination := Coordination.localBoard, servicesArrangedAfterDays := some 30} == true)

-- local board coordination, arranged at day 31 (P10): past 30 days
#guard (compliesWithNoticeRules {noticeDaysBeforeEffect := 60, givenToAffectedEmployees := true, givenToEDD := true, givenToLocalBoard := true, givenToAllChiefElectedOfficials := true, includesWarnElements := true, includesCoordinationStatement := true, includesBoardContact := true, includesRapidResponseDescription := true, includesCalFreshInfo := true, includesEmployerContact := true, coordination := Coordination.localBoard, servicesArrangedAfterDays := some 31} == false)

-- other entity coordination, never arranged (P10): chose to coordinate, services must be arranged within 30 days
#guard (compliesWithNoticeRules {noticeDaysBeforeEffect := 60, givenToAffectedEmployees := true, givenToEDD := true, givenToLocalBoard := true, givenToAllChiefElectedOfficials := true, includesWarnElements := true, includesCoordinationStatement := true, includesBoardContact := true, includesRapidResponseDescription := true, includesCalFreshInfo := true, includesEmployerContact := true, coordination := Coordination.otherEntity, servicesArrangedAfterDays := none} == false)

-- other entity coordination, arranged at day 29 (P10): arranged within 30 days
#guard (compliesWithNoticeRules {noticeDaysBeforeEffect := 60, givenToAffectedEmployees := true, givenToEDD := true, givenToLocalBoard := true, givenToAllChiefElectedOfficials := true, includesWarnElements := true, includesCoordinationStatement := true, includesBoardContact := true, includesRapidResponseDescription := true, includesCalFreshInfo := true, includesEmployerContact := true, coordination := Coordination.otherEntity, servicesArrangedAfterDays := some 29} == true)

end CaliforniaLaw.LAB.S1401
