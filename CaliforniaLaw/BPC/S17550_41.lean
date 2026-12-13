/-!
# Business and Professions Code § 17550.41

Status: **passed**

## The law

Stats. 2003, Ch. 196, Sec. 10 (SB 736, 2003-04 session). In force from 2004-01-01.

**P01** (a) The Board of Directors of the Travel Consumer Restitution Corporation shall be composed of six directors, as follows:

**P02** (1) One public consumer representative member appointed by the Director of Consumer Affairs.

**P03** (2) One employee of the Department of Justice, assigned by the office of the Attorney General, who shall serve as an ex officio, nonvoting member.

**P04** (3) Four directors who are participants in the Travel Consumer Restitution Fund.

**P05** (b) The director appointed pursuant to paragraph (1) of subdivision (a) shall serve until the appointment is revoked or another appointment is made, or until the director resigns.

**P06** (c) Participant directors shall be elected by a balloting of all participants in the Travel Consumer Restitution Fund in an election to be conducted by the Travel Consumer Restitution Corporation in February of each year.

**P07** Participant directors shall be elected to serve two-year terms, with two of the four participant directors being elected each year to staggered two-year terms.

**P08** (d) A person is eligible to be nominated and to serve as a participant director if the person satisfies all of the following conditions:

**P09** (1) The person’s primary occupation, at the time of nomination and continuously during the previous three years, has been as the owner or manager of a seller of travel that is and has been in good standing both as a registered seller of travel and as a participant in the Travel Consumer Restitution Fund.

**P10** (2) The person has not been convicted of a crime, including a plea or verdict of guilty or a conviction following a plea of nolo contendere.

**P11** (3) The person is not subject to a judgment or administrative order, whether entered after adjudication or stipulation, predicated on that person’s commission of an act of dishonesty, fraud, deceit, or violation of this chapter or Chapter 5 (commencing with Section 17200) of Part 2 of Division 7.

**P12** (4) The person is not
a defendant in a pending criminal or civil law enforcement action brought by a public prosecutor.

**P13** (5) The person has not served as a participant director of the Travel Consumer Restitution Fund at any time during the previous 18 months.

**P14** (6) Within five days after the end of the nomination period, the person nominated to be a director submits an application to the Travel Consumer Restitution Fund, signed under penalty of perjury, that attests to the person’s satisfaction of all of the conditions specified in paragraphs (1) to (5), inclusive.

**P15** (e) The Travel Consumer Restitution Fund may not impose requirements for nomination to be a participant director in addition to the requirements described in subdivision (d).

**P16** (f) If a nominee does not satisfy the
requirements of subdivision (d), the Travel Consumer Restitution Fund shall notify the nominee and the Attorney General in writing, within 30 days of the nominee’s application, that the person has been rejected as a nominee and the specific grounds for the rejection.

**P17** (g) The nomination period shall be open for the period beginning 90 days and ending 30 days before the election.

**P18** Any participant may nominate for election any participant who is eligible to serve as provided in subdivision (d).

**P19** (h) The Travel Consumer Restitution Fund shall enable nominees to submit, within 21 days before the election, written statements of up to 500 words in a reasonable format concerning their candidacy and shall mail those statements to participants in the Travel Consumer Restitution Fund and make those statements publicly available no later than 14 days before the election by means that may
include disseminating the information on an Internet Web site or providing the information by electronic mail to any person who has requested the information and provided a valid electronic mail address.

**P20** (i) A director who does not qualify to be a participant or who otherwise becomes unable to serve shall not continue to serve as director.

**P21** The board of the Travel Consumer Restitution Corporation shall adopt rules setting forth the procedures to determine that a director is no longer able to serve as a director and for the board to elect a successor to serve as director until the next election.
-/

/-!
## Choices made where the text is open

- (d)(6) says the application attests to conditions (1) to (5); I check that the application is signed and attests, but cannot check the truth of the attestation beyond the facts for (1) to (5).
- "Within five days after the end of the nomination period": I read it as 0 to 5 days inclusive. The header gives days after the end, so a nonnegative number.
- "Three years" is read as 36 months (as the header says). "Previous 18 months" is taken as given in the fact.
- (d)(1) "that is and has been in good standing both as a registered seller of travel and as a participant": I require both good-standing facts to be true.
- (d)(2): the conviction bar has no time limit in the text; any conviction disqualifies.
- nomineeEligible does not check that the nomination was made in the nomination period; that is the separate nominationInPeriod. A person should decide whether being in period is part of eligibility.
- (h) "submit, within 21 days before the election" is unclear (deadline or window); not modelled.
- Header fact possibly missing: the date the application was submitted relative to the nominee's application for the 30-day rejection notice in (f); not modelled.
- Whether a nomination made outside the nomination period affects `nomineeEligible` (subdivision (d) does not mention the period); left out.
- Whether "three years" is exactly 36 months when counted in months is assumed by the header; month-length edge cases are left out.
-/

/-!
## Points a checker marked as unclear or missing

- An application filed before the nomination period ends cannot be represented except as 0 days after, though 'within five days after the end' presumably allows it.
- Board composition (P01-P04), the public member's term (P05), elections (P06-P07), the rejection notice within 30 days (P16), the 500-word statements (P19), and removal of directors (P20-P21) are not modeled.
-/

namespace CaliforniaLaw.BPC.S17550_41

/-- One nominee for participant director of the Travel Consumer Restitution Fund (BPC 17550.41). -/
structure Case where
  /-- Person's primary occupation is owner or manager of a seller of travel, at nomination (P09). -/
  primaryOccupationOwnerOrManagerOfSeller : Bool := false
  /-- Continuous months, up to the nomination, that this has been the person's primary occupation (three years = 36 months needed) (P09). -/
  monthsInThatOccupation : Nat := 0
  /-- The seller of travel is and has been, throughout that period, a registered seller of travel in good standing (P09). -/
  sellerInGoodStandingAsRegistered : Bool := false
  /-- The seller of travel is and has been, throughout that period, a participant in the Fund in good standing (P09). -/
  sellerInGoodStandingAsParticipant : Bool := false
  /-- The person has been convicted of a crime, including guilty plea or verdict or conviction after nolo contendere plea (P10). -/
  convictedOfCrime : Bool := false
  /-- The person is subject to a judgment or administrative order (after adjudication or stipulation) based on the person's act of dishonesty, fraud, deceit, or violation of this chapter or Chapter 5 (Section 17200 ff) of Part 2 of Division 7 (P11). -/
  subjectToDishonestyJudgmentOrOrder : Bool := false
  /-- The person is a defendant in a pending criminal or civil law enforcement action brought by a public prosecutor (P12). -/
  defendantInPendingProsecutorAction : Bool := false
  /-- The person served as a participant director at some time in the previous 18 months (P13). -/
  servedAsParticipantDirectorWithin18Months : Bool := false
  /-- Days after the end of the nomination period that the person submitted the application; none if not submitted (P14). -/
  applicationSubmittedDaysAfterNominationEnd : Option Nat := none
  /-- The application is signed under penalty of perjury and attests to satisfaction of conditions (1) to (5) (P14). -/
  applicationSignedAndAttests : Bool := false
  /-- Days before the election on which the nomination is made (P17). -/
  nominationDaysBeforeElection : Nat := 0
  deriving DecidableEq, Repr

/-- Helper: application submitted within five days after the end of the nomination period (P14). -/
def applicationOnTime (c : Case) : Bool :=
  match c.applicationSubmittedDaysAfterNominationEnd with
  | some d => decide (d ≤ 5)
  | none => false

/-- True if the nominee satisfies all of the conditions (1) to (6) of subdivision (d) and so is eligible to be nominated and serve as participant director. Does NOT cover election results or removal of directors. -/
-- "(d) A person is eligible ... if the person satisfies all of the following conditions: (1) ... primary occupation, at the time of nomination and continuously during the previous three years ... owner or manager of a seller of travel that is and has been in good standing both as a registered seller of travel and as a participant ..."
-- "(2) not been convicted of a crime ... (3) not subject to a judgment or administrative order ... (4) not a defendant in a pending ... action ... (5) has not served ... during the previous 18 months. (6) Within five days after the end of the nomination period, ... submits an application ... signed under penalty of perjury ..."
-- Reading: three years = 36 months; "within five days" = 0 to 5 days inclusive.
def nomineeEligible (c : Case) : Bool :=
  c.primaryOccupationOwnerOrManagerOfSeller && decide (36 ≤ c.monthsInThatOccupation) &&
  c.sellerInGoodStandingAsRegistered && c.sellerInGoodStandingAsParticipant &&
  !c.convictedOfCrime && !c.subjectToDishonestyJudgmentOrOrder &&
  !c.defendantInPendingProsecutorAction && !c.servedAsParticipantDirectorWithin18Months &&
  applicationOnTime c && c.applicationSignedAndAttests

/-- True if the nomination is made within the nomination period of subdivision (g), which begins 90 days and ends 30 days before the election (both days counted). -/
-- "(g) The nomination period shall be open for the period beginning 90 days and ending 30 days before the election."
def nominationInPeriod (c : Case) : Bool :=
  decide (30 ≤ c.nominationDaysBeforeElection) && decide (c.nominationDaysBeforeElection ≤ 90)

def goodNominee : Case :=
  { primaryOccupationOwnerOrManagerOfSeller := true, monthsInThatOccupation := 36,
    sellerInGoodStandingAsRegistered := true, sellerInGoodStandingAsParticipant := true,
    applicationSubmittedDaysAfterNominationEnd := some 5, applicationSignedAndAttests := true }

#guard nomineeEligible goodNominee == true
#guard nomineeEligible { goodNominee with monthsInThatOccupation := 35 } == false
#guard nomineeEligible { goodNominee with monthsInThatOccupation := 37 } == true
#guard nomineeEligible { goodNominee with applicationSubmittedDaysAfterNominationEnd := some 6 } == false
#guard nomineeEligible { goodNominee with applicationSubmittedDaysAfterNominationEnd := some 0 } == true
#guard nomineeEligible { goodNominee with applicationSubmittedDaysAfterNominationEnd := none } == false
#guard nomineeEligible { goodNominee with applicationSignedAndAttests := false } == false
#guard nomineeEligible { goodNominee with convictedOfCrime := true } == false
#guard nomineeEligible { goodNominee with subjectToDishonestyJudgmentOrOrder := true } == false
#guard nomineeEligible { goodNominee with defendantInPendingProsecutorAction := true } == false
#guard nomineeEligible { goodNominee with servedAsParticipantDirectorWithin18Months := true } == false
#guard nomineeEligible { goodNominee with sellerInGoodStandingAsRegistered := false } == false
#guard nomineeEligible { goodNominee with sellerInGoodStandingAsParticipant := false } == false
#guard nomineeEligible { goodNominee with primaryOccupationOwnerOrManagerOfSeller := false } == false
#guard nominationInPeriod { nominationDaysBeforeElection := 90 } == true
#guard nominationInPeriod { nominationDaysBeforeElection := 91 } == false
#guard nominationInPeriod { nominationDaysBeforeElection := 30 } == true
#guard nominationInPeriod { nominationDaysBeforeElection := 29 } == false
#guard nominationInPeriod { nominationDaysBeforeElection := 60 } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- eligible at exactly 36 months, app day 5 (P08 P09 P14): all conditions met; three years; within five days
#guard (nomineeEligible {primaryOccupationOwnerOrManagerOfSeller := true, monthsInThatOccupation := 36, sellerInGoodStandingAsRegistered := true, sellerInGoodStandingAsParticipant := true, applicationSubmittedDaysAfterNominationEnd := some 5, applicationSignedAndAttests := true, nominationDaysBeforeElection := 60} == true)

-- 35 months (P09): less than three years
#guard (nomineeEligible {primaryOccupationOwnerOrManagerOfSeller := true, monthsInThatOccupation := 35, sellerInGoodStandingAsRegistered := true, sellerInGoodStandingAsParticipant := true, applicationSubmittedDaysAfterNominationEnd := some 5, applicationSignedAndAttests := true, nominationDaysBeforeElection := 60} == false)

-- 37 months (P09): more than three years
#guard (nomineeEligible {primaryOccupationOwnerOrManagerOfSeller := true, monthsInThatOccupation := 37, sellerInGoodStandingAsRegistered := true, sellerInGoodStandingAsParticipant := true, applicationSubmittedDaysAfterNominationEnd := some 5, applicationSignedAndAttests := true, nominationDaysBeforeElection := 60} == true)

-- application day 6 (P14): not within five days
#guard (nomineeEligible {primaryOccupationOwnerOrManagerOfSeller := true, monthsInThatOccupation := 36, sellerInGoodStandingAsRegistered := true, sellerInGoodStandingAsParticipant := true, applicationSubmittedDaysAfterNominationEnd := some 6, applicationSignedAndAttests := true, nominationDaysBeforeElection := 60} == false)

-- application day 4 (P14): within five days
#guard (nomineeEligible {primaryOccupationOwnerOrManagerOfSeller := true, monthsInThatOccupation := 36, sellerInGoodStandingAsRegistered := true, sellerInGoodStandingAsParticipant := true, applicationSubmittedDaysAfterNominationEnd := some 4, applicationSignedAndAttests := true, nominationDaysBeforeElection := 60} == true)

-- no application (P14): application required
#guard (nomineeEligible {primaryOccupationOwnerOrManagerOfSeller := true, monthsInThatOccupation := 36, sellerInGoodStandingAsRegistered := true, sellerInGoodStandingAsParticipant := true, applicationSubmittedDaysAfterNominationEnd := none, applicationSignedAndAttests := true, nominationDaysBeforeElection := 60} == false)

-- application not signed/attesting (P14): must be signed under penalty of perjury and attest
#guard (nomineeEligible {primaryOccupationOwnerOrManagerOfSeller := true, monthsInThatOccupation := 36, sellerInGoodStandingAsRegistered := true, sellerInGoodStandingAsParticipant := true, applicationSubmittedDaysAfterNominationEnd := some 2, applicationSignedAndAttests := false, nominationDaysBeforeElection := 60} == false)

-- not owner or manager (P09): primary occupation required
#guard (nomineeEligible {primaryOccupationOwnerOrManagerOfSeller := false, monthsInThatOccupation := 36, sellerInGoodStandingAsRegistered := true, sellerInGoodStandingAsParticipant := true, applicationSubmittedDaysAfterNominationEnd := some 5, applicationSignedAndAttests := true, nominationDaysBeforeElection := 60} == false)

-- seller not registered in good standing (P09): good standing as registered seller required
#guard (nomineeEligible {primaryOccupationOwnerOrManagerOfSeller := true, monthsInThatOccupation := 36, sellerInGoodStandingAsRegistered := false, sellerInGoodStandingAsParticipant := true, applicationSubmittedDaysAfterNominationEnd := some 5, applicationSignedAndAttests := true, nominationDaysBeforeElection := 60} == false)

-- seller not participant in good standing (P09): good standing as participant required
#guard (nomineeEligible {primaryOccupationOwnerOrManagerOfSeller := true, monthsInThatOccupation := 36, sellerInGoodStandingAsRegistered := true, sellerInGoodStandingAsParticipant := false, applicationSubmittedDaysAfterNominationEnd := some 5, applicationSignedAndAttests := true, nominationDaysBeforeElection := 60} == false)

-- convicted (P10): conviction disqualifies
#guard (nomineeEligible {primaryOccupationOwnerOrManagerOfSeller := true, monthsInThatOccupation := 36, sellerInGoodStandingAsRegistered := true, sellerInGoodStandingAsParticipant := true, convictedOfCrime := true, applicationSubmittedDaysAfterNominationEnd := some 5, applicationSignedAndAttests := true, nominationDaysBeforeElection := 60} == false)

-- dishonesty judgment (P11): judgment or order disqualifies
#guard (nomineeEligible {primaryOccupationOwnerOrManagerOfSeller := true, monthsInThatOccupation := 36, sellerInGoodStandingAsRegistered := true, sellerInGoodStandingAsParticipant := true, subjectToDishonestyJudgmentOrOrder := true, applicationSubmittedDaysAfterNominationEnd := some 5, applicationSignedAndAttests := true, nominationDaysBeforeElection := 60} == false)

-- pending prosecutor action (P12): pending action disqualifies
#guard (nomineeEligible {primaryOccupationOwnerOrManagerOfSeller := true, monthsInThatOccupation := 36, sellerInGoodStandingAsRegistered := true, sellerInGoodStandingAsParticipant := true, defendantInPendingProsecutorAction := true, applicationSubmittedDaysAfterNominationEnd := some 5, applicationSignedAndAttests := true, nominationDaysBeforeElection := 60} == false)

-- served within 18 months (P13): recent service disqualifies
#guard (nomineeEligible {primaryOccupationOwnerOrManagerOfSeller := true, monthsInThatOccupation := 36, sellerInGoodStandingAsRegistered := true, sellerInGoodStandingAsParticipant := true, servedAsParticipantDirectorWithin18Months := true, applicationSubmittedDaysAfterNominationEnd := some 5, applicationSignedAndAttests := true, nominationDaysBeforeElection := 60} == false)

-- nomination 30 days before (P17): period ends 30 days before
#guard (nominationInPeriod {nominationDaysBeforeElection := 30} == true)

-- nomination 29 days before (P17): after period ends
#guard (nominationInPeriod {nominationDaysBeforeElection := 29} == false)

-- nomination 31 days before (P17): within period
#guard (nominationInPeriod {nominationDaysBeforeElection := 31} == true)

-- nomination 90 days before (P17): period begins 90 days before
#guard (nominationInPeriod {nominationDaysBeforeElection := 90} == true)

-- nomination 91 days before (P17): before period begins
#guard (nominationInPeriod {nominationDaysBeforeElection := 91} == false)

-- nomination 89 days before (P17): within period
#guard (nominationInPeriod {nominationDaysBeforeElection := 89} == true)

end CaliforniaLaw.BPC.S17550_41
