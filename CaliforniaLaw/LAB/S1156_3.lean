/-!
# Labor Code § 1156.3

Status: **passed**

## The law

Stats. 2022, Ch. 48, Sec. 59 (SB 189, 2021-22 session). In force from 2022-06-30.

**P01** (a) A petition that is either signed by, or accompanied by authorization cards signed by, a majority of the currently employed employees in the bargaining unit may be filed by an agricultural employee or group of agricultural employees, or any individual or labor organization acting on behalf of those agricultural employees, in accordance with any rules and regulations prescribed by the board.

**P02** The petition shall allege all of the following:

**P03** (1) That the number of agricultural employees currently employed by the employer named in the petition, as determined from the employer’s payroll immediately preceding the filing of the petition, is not less than 50 percent of the employer’s peak agricultural employment for the current calendar year.

**P04** (2) That no valid election pursuant to this section has been conducted among the agricultural employees of the employer named in the petition within the 12 months immediately preceding the filing of the petition.

**P05** (3) That no labor organization is currently certified as the exclusive collective bargaining representative of the agricultural employees of the employer named in the petition.

**P06** (4) That the petition is not barred by an existing collective bargaining agreement.

**P07** (b) Upon receipt of a signed petition, as described in subdivision (a), the board shall immediately investigate the petition.

**P08** If the board has reasonable cause to believe that a bona fide question of representation exists, it shall direct a representation election by secret ballot to be
held, upon due notice to all interested parties and within a maximum of seven days of the filing of the petition.

**P09** If, at the time the election petition is filed, a majority of the employees in a bargaining unit are engaged in a strike, the board shall, with all due diligence, attempt to hold a secret ballot election within 48 hours of the filing of the petition.

**P10** The holding of elections under strike circumstances shall take precedence over the holding of other secret ballot elections.

**P11** (c) The board shall make available at any election held under this chapter ballots printed in English and Spanish.

**P12** The board may also make available at the election ballots printed in any other language as may be requested by an agricultural labor organization or any agricultural employee eligible to vote under this part.

**P13** Every election ballot, except ballots in runoff elections where the choice is between labor organizations, shall provide the employee with the
opportunity to vote against representation by a labor organization by providing an appropriate space designated “No Labor Organizations.”

**P14** (d) Any other labor organization shall be qualified to appear on the ballot if it presents authorization cards signed by at least 20 percent of the employees in the bargaining unit at least 24 hours prior to the election.

**P15** (e) (1) Within five days after an election, any person may file with the board a signed petition asserting that allegations made in the petition filed pursuant to subdivision (a) were incorrect, asserting that the board improperly determined the geographical scope of the bargaining unit, or objecting to the conduct of the election or conduct affecting the results of the election.

**P16** (2) Upon receipt of a petition under this subdivision, the
board, upon due notice, shall conduct a hearing to determine whether the election shall be certified.

**P17** This hearing may be conducted by an officer or employee of a regional office of the board.

**P18** The officer may not make any recommendations with respect to the certification of the election.

**P19** The board may refuse to certify the election if it finds, on the record of the hearing, that any of the assertions made in the petition filed pursuant to this subdivision are correct, that the election was not conducted properly, or that misconduct affecting the results of the election occurred.

**P20** The board shall certify the election unless it determines that there are sufficient grounds to refuse to do so.

**P21** (f) Notwithstanding any other provision of law, if the board refuses to certify an election because of employer misconduct that, in addition to affecting the results of the election, would render slight the chances of a new election reflecting the free and
fair choice of employees, the labor organization shall be certified as the exclusive bargaining representative for the bargaining unit.

**P22** (g) If no petition is filed pursuant to subdivision (e) within five days of the election, the board shall certify the election.

**P23** (h) The board shall decertify a labor organization if either of the following occur:

**P24** (1) The Civil Rights Department finds that the labor organization engaged in discrimination on any basis listed in subdivision (a) of Section 12940 of the Government Code, as those bases are defined in Sections 12926 and 12926.1 of the
Government Code, except as otherwise provided in Section 12940 of the Government Code.

**P25** (2) The United States Equal Employment Opportunity Commission finds, pursuant to Section 2000e-5 of Title 42 of the United States Code, that the labor organization engaged in discrimination on the basis of race, color, national origin, religion, sex, or any other arbitrary or invidious classification in violation of Subchapter VI of Chapter 21 of Title 42 of the United States Code during the period of the labor organization’s present certification.

**P26** (i) (1) With regard to elections held pursuant to this section or Section 1156.7, the following time limits apply for action by the board, and agents acting pursuant to authority delegated by the board:

**P27** (A) (i) The board shall, within 21 days
of the filing of election objections or the submittal of evidence in support of challenges to ballots, evaluate the election objections or challenged ballots and issue a decision determining which, if any, must be set for hearing.

**P28** (ii) The hearing on election objections or challenged ballots set pursuant to clause (i) shall be scheduled to commence within 28 days of the date of the board’s decision to set a hearing.

**P29** (B) The investigative hearing examiner (IHE) appointed pursuant to Section 1145 shall issue a recommended decision within 60 days of the close of the hearing on the matters described in subparagraph (A).

**P30** Upon mutual agreement of the parties, the IHE may extend the time period to issue a recommended decision by 30 days.

**P31** (C) The board shall issue a decision regarding the election objections or challenged
ballots within 45 days of receipt of any exceptions to the decision of the IHE.

**P32** (2) The board may consolidate a challenged ballot hearing with a hearing on objections to an election.

**P33** (3) The board may grant extensions on the time limits specified in this subdivision upon a showing of good cause or by stipulation of all affected parties.
-/

/-!
## Choices made where the text is open

- P01: "majority" read as strictly more than half of currently employed unit employees.
- P03: "not less than 50 percent" read as currentEmployees * 2 >= peak.
- P01 counts "currently employed employees in the bargaining unit" while P14 says "employees in the bargaining unit"; the same unitEmployees fact is used for both.
- P14: zero cards in a zero-employee unit would pass the 20 percent test; no minimum count is stated.
- P08 vs P09: P08 says the election "shall" be held within seven days; P09 says the board shall "attempt" an election within 48 hours. The 48-hour limit is treated as the limit when a majority strike.
- P15: "within five days after an election" read as day 5 still in time.
- P19 vs P20: "may refuse" (discretion) versus "shall certify unless sufficient grounds"; modelled as refusal exactly when the board found grounds.
- P21: the header outcome certifyLaborOrganization is used only when the board also refuses certification; employer-misconduct flag is assumed to capture both conditions in P21.
- P22 vs P15: a petition filed after five days is treated as not filed (header says so).
- Whether 20 percent of the unit is computed with rounding when the unit size is not a multiple of 5.
-/

/-!
## Points a checker marked as unclear or missing

- P19 says the board 'may' refuse to certify when it makes the findings. The code treats boardFoundGroundsToRefuse as the board's P20 determination that there are sufficient grounds, so it always refuses in that case. That is a fair reading of P19 and P20 together.
- P09 only requires the board to 'attempt' an election within 48 hours of filing when a majority are on strike. electionHoursLimit reports 48 as the target. Seven days (168 hours) remains the P08 maximum.
- P08 (reasonable cause, a bona fide question of representation), P10-P13 (strike precedence, ballot languages, the 'No Labor Organizations' space except in runoffs between unions), P16-P18 (hearing procedure), P23-P25 (decertification on CRD/EEOC findings) and P26-P33 (21/28/60+30/45-day limits, consolidation, extensions) are not modeled.
-/

namespace CaliforniaLaw.LAB.S1156_3

/-- Outcome of the board's certification decision (P19-P22). -/
inductive Certification where
  /-- The board certifies the election. -/
  | certifyElection
  /-- The board refuses to certify the election. -/
  | refuseCertification
  /-- Refusal because of employer misconduct that makes a fair new election unlikely: the labor organization is certified as exclusive representative (P21). -/
  | certifyLaborOrganization
  deriving DecidableEq, Repr

/-- Facts about an agricultural representation petition and election (LAB 1156.3). -/
structure Case where
  /-- Employees in the bargaining unit who are currently employed (P01). -/
  unitEmployees : Nat := 0
  /-- Number of those employees who signed the petition or authorization cards (P01). -/
  signaturesOrCards : Nat := 0
  /-- Filed by an agricultural employee or group, or an individual or labor organization acting for them (P01). -/
  filedByEligiblePerson : Bool := true
  /-- Agricultural employees currently employed by the employer, per payroll immediately before filing (P03). -/
  currentEmployerAgEmployees : Nat := 0
  /-- Employer's peak agricultural employment for the current calendar year (P03). -/
  peakAgEmployment : Nat := 0
  /-- A valid election under this section was conducted among the employer's agricultural employees within the 12 months before filing (P04). -/
  validElectionWithin12Months : Bool := false
  /-- A labor organization is currently certified as exclusive representative (P05). -/
  labOrgCurrentlyCertified : Bool := false
  /-- The petition is barred by an existing collective bargaining agreement (P06). -/
  barredByCBA : Bool := false
  /-- At filing, a majority of employees in the unit are on strike (P09). -/
  majorityOnStrike : Bool := false
  /-- Another labor organization presented authorization cards from this number of employees in the unit (P14). -/
  otherOrgCardCount : Nat := 0
  /-- Hours before the election that those cards were presented (P14). -/
  otherOrgCardsHoursBeforeElection : Nat := 0
  /-- Days after the election that a post-election petition was filed under (e)(1); none if none was filed (P15, P22). -/
  objectionPetitionDaysAfter : Option Nat := none
  /-- The board found on the hearing record sufficient grounds to refuse certification (incorrect allegations, improper unit, improper conduct, or misconduct) (P19, P20). -/
  boardFoundGroundsToRefuse : Bool := false
  /-- The refusal is because of employer misconduct that affected the result and would render slight the chances of a new election reflecting free and fair choice (P21). -/
  employerMisconductMakesNewElectionUnlikely : Bool := false
  deriving DecidableEq, Repr

/-- Whether a petition under subdivision (a) is validly fileable: filed by eligible person, majority of unit employees signed, current employees at least 50 percent of peak, no valid election in 12 months, no certified union, no CBA bar. Does NOT cover whether the board finds reasonable cause (P08). -/
-- P01: "signed by, or accompanied by authorization cards signed by, a majority of the currently employed employees in the bargaining unit"; majority = more than half.
-- P03: current employees "not less than 50 percent of the employer's peak agricultural employment".
-- P04: no valid election within 12 months. P05: no labor organization currently certified. P06: "not barred by an existing collective bargaining agreement".
def petitionFileable (c : Case) : Bool :=
  c.filedByEligiblePerson
    && decide (c.unitEmployees < 2 * c.signaturesOrCards)
    && decide (c.peakAgEmployment ≤ 2 * c.currentEmployerAgEmployees)
    && !c.validElectionWithin12Months
    && !c.labOrgCurrentlyCertified
    && !c.barredByCBA

/-- Maximum hours from filing within which the board is to hold the election: 168 (seven days), or 48 if a majority are on strike (P08, P09). Does NOT cover post-election deadlines. -/
-- P08: "within a maximum of seven days of the filing of the petition."
-- P09: "within 48 hours of the filing of the petition" if a majority are on strike.
def electionHoursLimit (c : Case) : Nat :=
  if c.majorityOnStrike then 48 else 168

/-- Whether another labor organization qualifies to appear on the ballot: cards from at least 20 percent of the unit employees presented at least 24 hours before the election (P14). -/
-- P14: "if it presents authorization cards signed by at least 20 percent of the employees in the bargaining unit at least 24 hours prior to the election."
def otherOrgOnBallot (c : Case) : Bool :=
  decide (c.unitEmployees * 20 ≤ c.otherOrgCardCount * 100)
    && decide (24 ≤ c.otherOrgCardsHoursBeforeElection)

/-- The certification result. If no petition was filed within five days after the election, certify the election (P22). If one was filed in time: refuse only if grounds were found; if so and employer misconduct makes a new election unlikely, certify the labor organization (P20, P21). A petition filed after five days is treated as not filed. -/
-- P15: "Within five days after an election, any person may file ... a signed petition" (day 5 counts as in time).
-- P20: "The board shall certify the election unless it determines that there are sufficient grounds to refuse to do so."
-- P21: refusal for employer misconduct that would render slight the chances of a new election: "the labor organization shall be certified".
-- P22: "If no petition is filed ... within five days of the election, the board shall certify the election."
def certificationResult (c : Case) : Certification :=
  match c.objectionPetitionDaysAfter with
  | none => Certification.certifyElection
  | some d =>
    if d > 5 then Certification.certifyElection
    else if !c.boardFoundGroundsToRefuse then Certification.certifyElection
    else if c.employerMisconductMakesNewElectionUnlikely then Certification.certifyLaborOrganization
    else Certification.refuseCertification

#guard petitionFileable { unitEmployees := 10, signaturesOrCards := 6, currentEmployerAgEmployees := 5, peakAgEmployment := 10 } == true
#guard petitionFileable { unitEmployees := 10, signaturesOrCards := 5, currentEmployerAgEmployees := 5, peakAgEmployment := 10 } == false
#guard petitionFileable { unitEmployees := 10, signaturesOrCards := 6, currentEmployerAgEmployees := 4, peakAgEmployment := 10 } == false
#guard petitionFileable { unitEmployees := 10, signaturesOrCards := 6, currentEmployerAgEmployees := 5, peakAgEmployment := 10, validElectionWithin12Months := true } == false
#guard petitionFileable { unitEmployees := 10, signaturesOrCards := 6, currentEmployerAgEmployees := 5, peakAgEmployment := 10, labOrgCurrentlyCertified := true } == false
#guard petitionFileable { unitEmployees := 10, signaturesOrCards := 6, currentEmployerAgEmployees := 5, peakAgEmployment := 10, barredByCBA := true } == false
#guard petitionFileable { unitEmployees := 10, signaturesOrCards := 6, currentEmployerAgEmployees := 5, peakAgEmployment := 10, filedByEligiblePerson := false } == false
#guard electionHoursLimit {} == 168
#guard electionHoursLimit { majorityOnStrike := true } == 48
#guard otherOrgOnBallot { unitEmployees := 100, otherOrgCardCount := 20, otherOrgCardsHoursBeforeElection := 24 } == true
#guard otherOrgOnBallot { unitEmployees := 100, otherOrgCardCount := 19, otherOrgCardsHoursBeforeElection := 24 } == false
#guard otherOrgOnBallot { unitEmployees := 100, otherOrgCardCount := 20, otherOrgCardsHoursBeforeElection := 23 } == false
#guard certificationResult {} == Certification.certifyElection
#guard certificationResult { objectionPetitionDaysAfter := some 5, boardFoundGroundsToRefuse := true } == Certification.refuseCertification
#guard certificationResult { objectionPetitionDaysAfter := some 6, boardFoundGroundsToRefuse := true } == Certification.certifyElection
#guard certificationResult { objectionPetitionDaysAfter := some 2 } == Certification.certifyElection
#guard certificationResult { objectionPetitionDaysAfter := some 2, boardFoundGroundsToRefuse := true, employerMisconductMakesNewElectionUnlikely := true } == Certification.certifyLaborOrganization

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- fileable basic (P01 P03 P04 P05 P06): 6 of 10 majority; 50 is 50% of peak
#guard (petitionFileable {unitEmployees := 10, signaturesOrCards := 6, currentEmployerAgEmployees := 50, peakAgEmployment := 100} == true)

-- exactly half signed (P01): half is not a majority
#guard (petitionFileable {unitEmployees := 10, signaturesOrCards := 5, currentEmployerAgEmployees := 50, peakAgEmployment := 100} == false)

-- odd unit, bare majority (P01): 6 of 11 majority
#guard (petitionFileable {unitEmployees := 11, signaturesOrCards := 6, currentEmployerAgEmployees := 50, peakAgEmployment := 100} == true)

-- current 49% of peak (P03): less than 50 percent
#guard (petitionFileable {unitEmployees := 10, signaturesOrCards := 6, currentEmployerAgEmployees := 49, peakAgEmployment := 100} == false)

-- current 51% of peak (P03): not less than 50 percent
#guard (petitionFileable {unitEmployees := 10, signaturesOrCards := 6, currentEmployerAgEmployees := 51, peakAgEmployment := 100} == true)

-- election within 12 months (P04): barred
#guard (petitionFileable {unitEmployees := 10, signaturesOrCards := 6, currentEmployerAgEmployees := 50, peakAgEmployment := 100, validElectionWithin12Months := true} == false)

-- union certified (P05): barred
#guard (petitionFileable {unitEmployees := 10, signaturesOrCards := 6, currentEmployerAgEmployees := 50, peakAgEmployment := 100, labOrgCurrentlyCertified := true} == false)

-- CBA bar (P06): barred
#guard (petitionFileable {unitEmployees := 10, signaturesOrCards := 6, currentEmployerAgEmployees := 50, peakAgEmployment := 100, barredByCBA := true} == false)

-- ineligible filer (P01): filer not listed
#guard (petitionFileable {filedByEligiblePerson := false, unitEmployees := 10, signaturesOrCards := 6, currentEmployerAgEmployees := 50, peakAgEmployment := 100} == false)

-- election limit normal (P08): seven days
#guard (electionHoursLimit {} == 168)

-- election limit strike (P09): 48 hours under strike
#guard (electionHoursLimit {majorityOnStrike := true} == 48)

-- other org 20% at 24 hours (P14): at least 20 percent, at least 24 hours
#guard (otherOrgOnBallot {unitEmployees := 100, otherOrgCardCount := 20, otherOrgCardsHoursBeforeElection := 24} == true)

-- other org 19% (P14): under 20 percent
#guard (otherOrgOnBallot {unitEmployees := 100, otherOrgCardCount := 19, otherOrgCardsHoursBeforeElection := 24} == false)

-- other org 21% (P14): over 20 percent
#guard (otherOrgOnBallot {unitEmployees := 100, otherOrgCardCount := 21, otherOrgCardsHoursBeforeElection := 30} == true)

-- other org 23 hours (P14): less than 24 hours prior
#guard (otherOrgOnBallot {unitEmployees := 100, otherOrgCardCount := 30, otherOrgCardsHoursBeforeElection := 23} == false)

-- other org 25 hours (P14): more than 24 hours
#guard (otherOrgOnBallot {unitEmployees := 100, otherOrgCardCount := 20, otherOrgCardsHoursBeforeElection := 25} == true)

-- no objection petition (P22): no petition, certify
#guard (certificationResult {} == Certification.certifyElection)

-- petition day 5, grounds found (P15 P19): timely petition and grounds
#guard (certificationResult {objectionPetitionDaysAfter := some 5, boardFoundGroundsToRefuse := true} == Certification.refuseCertification)

-- petition day 5, grounds and employer misconduct (P21): labor organization certified
#guard (certificationResult {objectionPetitionDaysAfter := some 5, boardFoundGroundsToRefuse := true, employerMisconductMakesNewElectionUnlikely := true} == Certification.certifyLaborOrganization)

-- petition day 6, grounds (P15 P22): late petition treated as not filed
#guard (certificationResult {objectionPetitionDaysAfter := some 6, boardFoundGroundsToRefuse := true} == Certification.certifyElection)

-- petition day 4, no grounds (P20): certify unless sufficient grounds
#guard (certificationResult {objectionPetitionDaysAfter := some 4} == Certification.certifyElection)

-- misconduct flag without grounds (P20 P21): P21 needs a refusal
#guard (certificationResult {objectionPetitionDaysAfter := some 2, employerMisconductMakesNewElectionUnlikely := true} == Certification.certifyElection)

-- petition day 4, grounds and misconduct (P21): labor organization certified
#guard (certificationResult {objectionPetitionDaysAfter := some 4, boardFoundGroundsToRefuse := true, employerMisconductMakesNewElectionUnlikely := true} == Certification.certifyLaborOrganization)

end CaliforniaLaw.LAB.S1156_3
