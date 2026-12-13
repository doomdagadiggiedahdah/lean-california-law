/-!
# Business and Professions Code § 17550.44

Status: **passed**

## The law

Stats. 2026, Ch. 201, Sec. 1 (AB 1758, 2025-26 session). In force from 2026-09-14.

**P01** (a) In addition to the assessments required by Section 17550.43, the Travel Consumer Restitution Corporation shall bill and collect from each participant an annual assessment that in the aggregate shall consist of assessments for the operations fund and the restitution fund.

**P02** For each participant, the due date of that annual assessment shall be 30 days prior to the annual renewal date for registration pursuant to Section 17550.20 or 45 days after billing, whichever is later.

**P03** For a participant registering for the first time, the assessments required by Section 17550.43 shall be due 10 days prior to the seller of travel doing business in this state.

**P04** A late fee of five dollars ($5) per day, up to a maximum of five hundred dollars ($500), shall be paid
for each day after the due date specified in this section until the assessment is paid.

**P05** (b) The annual assessment for the operations fund shall be determined no later than January 15 of each year for the next fiscal year in an amount that does not exceed the amount necessary to fund the operations and administration of the corporation, based upon the annual operational budget required by subdivision (a) of Section 17550.43, and shall become effective immediately.

**P06** The annual assessment for the operations fund shall not exceed sixty dollars ($60) per year for each location in the state from which a participant does business.

**P07** The
corporation may increase the maximum amount of this assessment no more than once per fiscal year in an amount not to exceed any one-year increase in the California Consumer Price Index for the immediately preceding year as compiled and reported by the Department of Industrial Relations.

**P08** (c) If, as of January 15 of any year, the balance in the restitution fund is less than one million six hundred thousand dollars ($1,600,000), the Travel Consumer Restitution Corporation shall make an assessment of participants, up to a maximum amount of two hundred dollars ($200) for each location in the state from which a participant does business, to bring the restitution fund to an expected balance of one million six hundred thousand dollars ($1,600,000).

**P09** Every participant’s assessment shall be determined pro rata
based upon the ratio of the number of locations in the state from which the participant does business to the total number of locations for all participants as of the preceding December 15.

**P10** (d) If, on May 1 or October 15 of any year, the balance in the restitution fund is less than nine hundred thousand dollars ($900,000), the corporation shall make an emergency assessment of participants, not more than twice per year, up to a maximum amount of one hundred fifty dollars ($150) per year for each location in the state from which the participant does business, for deposit in the trust account to return the level of the restitution fund to an expected balance of one million six hundred thousand dollars ($1,600,000).

**P11** The corporation shall estimate the total cost of billing, collecting, and processing the emergency restitution fund assessment and
shall assess and collect, together with the emergency restitution fund assessment, an emergency operations fund assessment that is in the aggregate sufficient to offset the estimated cost.

**P12** Each participant’s assessments shall be determined pro rata based upon the ratio of the number of locations in the state from which the participant does business to the total number of locations for all participants as of the first day of the preceding month.

**P13** The board of directors shall adopt rules for the notification of emergency assessments.

**P14** (e) In addition to the assessments required by Section 17550.43 and subdivision (d), if at any time during the fiscal year the board of directors of the Travel Consumer Restitution Corporation determines that the operations fund will be insufficient to pay the costs of operations and administration for the
current or next fiscal year, the corporation, as determined by the board of directors, shall do either or both of the following:

**P15** (1) Make an emergency assessment of participants, not more than once per fiscal year, up to a maximum amount of sixty-five dollars ($65) per year for each location in the state from which a participant does business.

**P16** The emergency assessment may be billed and collected either on an emergency basis from all participants upon the making of the assessment, or in conjunction with each participant’s annual assessment pursuant to subdivision (a).

**P17** (2) Transfer any or all interest earned on the Restitution Fund to the Operations Fund, provided that no transfer results in a restitution fund balance of less than one million two hundred thousand dollars ($1,200,000).

**P18** (f) The assessment required by subdivision (d) or (e) shall be due 45 days from the date the bill for that assessment is sent to the seller of travel by the Travel Consumer Restitution Corporation.

**P19** A late fee of five dollars ($5) per day, up to a maximum of five hundred dollars ($500), shall be paid for each day after the due date specified in this section until the assessment is paid.

**P20** (g) The Travel Consumer Restitution Fund shall report to the office of the Attorney General each levy of assessment within 10 business days after the levy.

**P21** (h) This section shall remain in effect only until January 1, 2031, and as of that date is repealed.
-/

/-!
## Choices made where the text is open

- P16 vs P18: an (e)(1) assessment "billed ... in conjunction with each participant's annual assessment" may be due on the P02 date, but P18 says any (e) assessment is due 45 days after the bill is sent. I followed the header (P02 date when billed with the annual assessment). Confirm.
- P04 and P19: "$5 per day, up to a maximum of $500" is read as a cap on the total late fee (100 days), not a per-day cap.
- P02: the due date "30 days prior to renewal or 45 days after billing, whichever is later" is applied to the restitution top-up as well, as the header says.
- P03: "10 days prior to the seller of travel doing business" is read as 10 days before the day business starts.
- P08 and P10: "up to a maximum" combined with "to bring the fund to $1,600,000" is read as the lesser of the per-location cap and the pro rata share of the shortfall.
- P10: the $150 cap is per year; the header gives prior per-location cents already assessed this year and I subtract it.
- P07: the CPI increase to the $60 cap is taken as given in the header's field; it is not computed or checked as at most one per fiscal year.
- P21: the in-effect window uses the event date; for a late fee I used the bill or assessment date, not the payment date.
- P10 and P12 timing: the header has no field for whether the trigger is the May 1 or October 15 date specifically, or for the measurement dates of the pro rata totals; I took the header's yes/no and totals as given.
- Pro rata share when totalLocationsAllParticipants is 0: the section gives no ratio, so left out.
- Annual due date when renewalDay is less than 30 (a renewal date before the origin): left out.
-/

/-!
## Points a checker marked as unclear or missing

- the (c) restitution top-up is treated as part of the P01 annual assessment, so it gets the P02 due date. P01 says the annual assessment includes the restitution fund part, so this is a fair reading.
- an (e)(1) emergency operations assessment billed together with the annual assessment (P16) gets the P02 due date in the code. P18 says (e) assessments are due 45 days from the bill. The two pieces conflict; the code's choice is defensible.
- the code treats the (c) restitution top-up as part of the annual assessment and gives it the P02 due date. P01 says the annual assessment is made up of operations-fund and restitution-fund parts, and P18 lists only (d) and (e), so this reading is fair.
- audit 2 case 0: One reading: P18 sets the due date for every (e) assessment with no exception, so it was due on day 45 and paying on day 46 owes one day's fee, 500 cents (claim true). The other reading: P16 lets the (e) assessment be collected along with the annual assessment, so it takes the P02 due date, the later of day 170 and day 45. On that reading paying on day 46 is on time and the fee is 0 (claim false). Both readings are fair.
- the P11 cost-recovery add-on to the emergency operations fund, the P05 'not exceed amount necessary' limit, the P07 CPI increase, and the P17 interest-transfer floor of $1,200,000 are not computed.
- P03 sets only a due date for first-time registrants. The amount (Section 17550.43) is outside this section, so maxAssessmentCents returns 0 for them.
-/

namespace CaliforniaLaw.BPC.S17550_44

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 2027
  /-- Month, 1 to 12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Kind of assessment (BPC 17550.44). -/
inductive Kind where
  /-- P01-P02, P05-P07: annual assessment (operations fund part) billed with annual renewal. -/
  | annualOperations
  /-- P03: assessment due from a participant registering for the first time. -/
  | firstTime
  /-- P08-P09: restitution fund top-up assessment under (c); part of the annual assessment (P01), so it takes the P02 due date. -/
  | restitutionTopUp
  /-- P10-P12: emergency restitution fund assessment under (d). -/
  | emergencyRestitution
  /-- P14-P16: emergency operations fund assessment under (e)(1). -/
  | emergencyOperations
  deriving DecidableEq, Repr

/-- Facts about one participant's assessment. Day numbers count days from one common arbitrary origin; money is in cents. -/
structure Case where
  /-- Kind of assessment asked about. -/
  kind : Kind := Kind.annualOperations
  /-- P21: calendar date on which the assessment is made or the bill is sent. The section is in effect only from 2026-09-14 and repealed as of 2031-01-01. -/
  eventDate : Date := {}
  /-- P02: day number of the annual renewal date for registration under Section 17550.20 (annual-type assessments). -/
  renewalDay : Nat := 0
  /-- P02, P18: day number the bill was sent to the participant. -/
  billSentDay : Nat := 0
  /-- P03: day number the seller of travel begins doing business in this state (first-time registrants). -/
  businessStartDay : Nat := 0
  /-- P04, P19: day number on which the assessment is paid (or the day the late fee is measured to). -/
  paidDay : Nat := 0
  /-- P16: for an emergency operations assessment, it is billed in conjunction with the participant's annual assessment (then P02 due date) rather than on an emergency basis (then P18 due date: 45 days after the bill is sent). -/
  billedWithAnnualAssessment : Bool := false
  /-- P06, P08, P10, P15: number of locations in the state from which this participant does business (for pro rata, as of the preceding December 15 for (c), or the first day of the preceding month for (d)). -/
  participantLocations : Nat := 0
  /-- P09, P12: total locations of all participants on that same measuring date. -/
  totalLocationsAllParticipants : Nat := 0
  /-- P08, P10: restitution fund balance in cents on the trigger date. -/
  restitutionBalanceCents : Nat := 0
  /-- P08, P10: the balance was measured on a trigger date (January 15 for (c); May 1 or October 15 for (d)). -/
  balanceDateIsTriggerDate : Bool := false
  /-- P10: number of (d) emergency restitution assessments already made this year (at most two per year). -/
  priorEmergencyRestitutionCountThisYear : Nat := 0
  /-- P10: cents per location already assessed this year under (d); the $150 per location cap is per year. -/
  priorEmergencyRestitutionPerLocationCentsThisYear : Nat := 0
  /-- P15: number of (e)(1) emergency operations assessments already made this fiscal year (at most one). -/
  priorEmergencyOperationsCountThisFiscalYear : Nat := 0
  /-- P14: the board of directors has determined that the operations fund will be insufficient to pay operations and administration costs for the current or next fiscal year. -/
  boardDeterminedOperationsInsufficient : Bool := false
  /-- P06-P07: the annual operations assessment cap per location in cents in effect this fiscal year: 6000 plus any one-time-per-fiscal-year CPI increase the corporation adopted (the increase itself is not computed here). -/
  operationsCapPerLocationCents : Nat := 6000
  deriving DecidableEq, Repr

/-- Leap year test (helper). -/
def isLeap (y : Nat) : Bool :=
  (y % 4 == 0 && y % 100 != 0) || y % 400 == 0

/-- Days in the year before the first of month m (non-leap) (helper). -/
def monthStart (m : Nat) : Nat :=
  match m with
  | 1 => 0
  | 2 => 31
  | 3 => 59
  | 4 => 90
  | 5 => 120
  | 6 => 151
  | 7 => 181
  | 8 => 212
  | 9 => 243
  | 10 => 273
  | 11 => 304
  | 12 => 334
  | _ => 0

/-- A day number for a date (helper). -/
def dayNum (d : Date) : Nat :=
  365 * d.year + (d.year + 3) / 4 - (d.year + 99) / 100 + (d.year + 399) / 400
    + monthStart d.month + (if d.month > 2 then (if isLeap d.year then 1 else 0) else 0) + d.day

/-- P21: event date is from 2026-09-14 up to (not including) 2031-01-01 (helper). -/
def inEffect (c : Case) : Bool :=
  decide (dayNum { year := 2026, month := 9, day := 14 } ≤ dayNum c.eventDate) &&
    decide (dayNum c.eventDate < dayNum { year := 2031, month := 1, day := 1 })

/-- P02: later of 30 days before renewal and 45 days after billing; may be negative (helper). -/
def annualDue (c : Case) : Int :=
  max ((c.renewalDay : Int) - 30) ((c.billSentDay : Int) + 45)

/-- Due day by kind; an Int because "10 days prior" can fall before the day-number origin (helper). -/
def dueDay (c : Case) : Int :=
  match c.kind with
  | Kind.annualOperations => annualDue c
  | Kind.restitutionTopUp => annualDue c
  | Kind.firstTime => (c.businessStartDay : Int) - 10
  | Kind.emergencyRestitution => (c.billSentDay : Int) + 45
  | Kind.emergencyOperations =>
    if c.billedWithAnnualAssessment then annualDue c else (c.billSentDay : Int) + 45

/-- Late fee owed in cents (P04, P19): 500 cents per day after the due date until paid, at most 50000 cents; 0 if paid on or before the due date or if the event date is outside 2026-09-14 up to (not including) 2031-01-01. Due date: annualOperations, restitutionTopUp, and emergencyOperations billed with the annual assessment = the later of (renewalDay minus 30) and (billSentDay plus 45); firstTime = businessStartDay minus 10; emergencyRestitution and other emergencyOperations = billSentDay plus 45. Does not cover the assessment amount. -/
-- P02: "the due date ... shall be 30 days prior to the annual renewal date ... or 45 days after billing,
--       whichever is later."  P03: "due 10 days prior to the seller of travel doing business in this state."
-- P04/P19: "A late fee of five dollars ($5) per day, up to a maximum of five hundred dollars ($500), shall
--       be paid for each day after the due date ... until the assessment is paid."
-- P18: due "45 days from the date the bill ... is sent". P21: repealed January 1, 2031.
-- Due dates are computed as integers, so a due date before day 0 still counts the days really late.
def lateFeeCents (c : Case) : Nat :=
  if !inEffect c then 0
  else min (500 * ((c.paidDay : Int) - dueDay c).toNat) 50000

/-- Pro rata share of the shortfall to $1,600,000, rounded down (helper). -/
def proRataShare (c : Case) : Nat :=
  (160000000 - c.restitutionBalanceCents) * c.participantLocations / c.totalLocationsAllParticipants

/-- Maximum total assessment in cents for this participant and kind (0 if the event date is outside 2026-09-14 up to 2031-01-01, or the trigger does not hold). annualOperations: operationsCapPerLocationCents times locations. restitutionTopUp: needs balance under 160000000 on a trigger date; the lesser of 20000 times locations and the participant's pro rata share of the shortfall to 160000000 (shortfall times locations divided by total locations, rounded down). emergencyRestitution: needs balance under 90000000 on a trigger date and fewer than 2 prior this year; the lesser of (15000 minus prior per-location cents, floored at 0) times locations and the pro rata share of the shortfall to 160000000; the P11 cost-recovery operations add-on is NOT included. emergencyOperations: needs the board's insufficiency determination and no prior this fiscal year; 6500 times locations. firstTime: 0 (amount set under Section 17550.43, not covered). The (e)(2) interest transfer is not covered. -/
-- P06: "shall not exceed sixty dollars ($60) per year for each location"; P08: "less than $1,600,000 ...
--   up to a maximum amount of $200 for each location"; P09/P12: pro rata by locations;
-- P10: "less than $900,000 ... not more than twice per year, up to a maximum amount of $150 per year for
--   each location"; P15: "not more than once per fiscal year, up to a maximum amount of $65 per year
--   for each location". P21: section repealed January 1, 2031.
def maxAssessmentCents (c : Case) : Nat :=
  if !inEffect c then 0
  else
    match c.kind with
    | Kind.annualOperations => c.operationsCapPerLocationCents * c.participantLocations
    | Kind.firstTime => 0
    | Kind.restitutionTopUp =>
      if c.balanceDateIsTriggerDate && decide (c.restitutionBalanceCents < 160000000) then
        min (20000 * c.participantLocations) (proRataShare c)
      else 0
    | Kind.emergencyRestitution =>
      if c.balanceDateIsTriggerDate && decide (c.restitutionBalanceCents < 90000000)
          && decide (c.priorEmergencyRestitutionCountThisYear < 2) then
        min ((15000 - c.priorEmergencyRestitutionPerLocationCentsThisYear) * c.participantLocations)
          (proRataShare c)
      else 0
    | Kind.emergencyOperations =>
      if c.boardDeterminedOperationsInsufficient
          && decide (c.priorEmergencyOperationsCountThisFiscalYear = 0) then
        6500 * c.participantLocations
      else 0

-- late fee tests
#guard lateFeeCents { kind := Kind.firstTime, businessStartDay := 5, paidDay := 0 } = 2500
#guard lateFeeCents { kind := Kind.firstTime, businessStartDay := 50, paidDay := 40 } = 0
#guard lateFeeCents { kind := Kind.firstTime, businessStartDay := 50, paidDay := 41 } = 500
#guard lateFeeCents { renewalDay := 100, paidDay := 70 } = 0
#guard lateFeeCents { renewalDay := 100, paidDay := 71 } = 500
#guard lateFeeCents { renewalDay := 100, paidDay := 170 } = 50000
#guard lateFeeCents { renewalDay := 100, paidDay := 300 } = 50000
#guard lateFeeCents { renewalDay := 100, billSentDay := 100, paidDay := 146 } = 500
#guard lateFeeCents { kind := Kind.emergencyRestitution, billSentDay := 10, paidDay := 55 } = 0
#guard lateFeeCents { kind := Kind.emergencyRestitution, billSentDay := 10, paidDay := 56 } = 500
#guard lateFeeCents { kind := Kind.emergencyOperations, billedWithAnnualAssessment := true, renewalDay := 200, paidDay := 171 } = 500
#guard lateFeeCents { kind := Kind.emergencyOperations, renewalDay := 200, paidDay := 171 } = 50000
#guard lateFeeCents { kind := Kind.restitutionTopUp, renewalDay := 100, paidDay := 72 } = 1000
#guard lateFeeCents { eventDate := { year := 2026, month := 9, day := 13 }, renewalDay := 100, paidDay := 300 } = 0
#guard lateFeeCents { eventDate := { year := 2026, month := 9, day := 14 }, renewalDay := 100, paidDay := 71 } = 500
#guard lateFeeCents { eventDate := { year := 2030, month := 12, day := 31 }, renewalDay := 100, paidDay := 71 } = 500
#guard lateFeeCents { eventDate := { year := 2031, month := 1, day := 1 }, renewalDay := 100, paidDay := 71 } = 0
-- max assessment tests
#guard maxAssessmentCents { participantLocations := 3 } = 18000
#guard maxAssessmentCents { participantLocations := 3, operationsCapPerLocationCents := 6100 } = 18300
#guard maxAssessmentCents { eventDate := { year := 2031, month := 1, day := 1 }, participantLocations := 3 } = 0
#guard maxAssessmentCents { kind := Kind.firstTime, participantLocations := 3 } = 0
#guard maxAssessmentCents { kind := Kind.restitutionTopUp, balanceDateIsTriggerDate := true, restitutionBalanceCents := 160000000, participantLocations := 1, totalLocationsAllParticipants := 1 } = 0
#guard maxAssessmentCents { kind := Kind.restitutionTopUp, balanceDateIsTriggerDate := true, restitutionBalanceCents := 159999999, participantLocations := 1, totalLocationsAllParticipants := 1 } = 1
#guard maxAssessmentCents { kind := Kind.restitutionTopUp, balanceDateIsTriggerDate := true, restitutionBalanceCents := 159999000, participantLocations := 1, totalLocationsAllParticipants := 3 } = 333
#guard maxAssessmentCents { kind := Kind.restitutionTopUp, balanceDateIsTriggerDate := true, restitutionBalanceCents := 150000000, participantLocations := 1, totalLocationsAllParticipants := 10 } = 20000
#guard maxAssessmentCents { kind := Kind.restitutionTopUp, balanceDateIsTriggerDate := false, restitutionBalanceCents := 150000000, participantLocations := 1, totalLocationsAllParticipants := 10 } = 0
#guard maxAssessmentCents { kind := Kind.emergencyRestitution, balanceDateIsTriggerDate := true, restitutionBalanceCents := 90000000, participantLocations := 1, totalLocationsAllParticipants := 1 } = 0
#guard maxAssessmentCents { kind := Kind.emergencyRestitution, balanceDateIsTriggerDate := true, restitutionBalanceCents := 89999999, participantLocations := 1, totalLocationsAllParticipants := 1 } = 15000
#guard maxAssessmentCents { kind := Kind.emergencyRestitution, balanceDateIsTriggerDate := true, restitutionBalanceCents := 89999999, participantLocations := 1, totalLocationsAllParticipants := 1, priorEmergencyRestitutionCountThisYear := 1, priorEmergencyRestitutionPerLocationCentsThisYear := 5000 } = 10000
#guard maxAssessmentCents { kind := Kind.emergencyRestitution, balanceDateIsTriggerDate := true, restitutionBalanceCents := 89999999, participantLocations := 1, totalLocationsAllParticipants := 1, priorEmergencyRestitutionCountThisYear := 2 } = 0
#guard maxAssessmentCents { kind := Kind.emergencyRestitution, balanceDateIsTriggerDate := true, restitutionBalanceCents := 89999999, participantLocations := 1, totalLocationsAllParticipants := 1, priorEmergencyRestitutionCountThisYear := 1, priorEmergencyRestitutionPerLocationCentsThisYear := 15000 } = 0
#guard maxAssessmentCents { kind := Kind.emergencyOperations, boardDeterminedOperationsInsufficient := true, participantLocations := 2 } = 13000
#guard maxAssessmentCents { kind := Kind.emergencyOperations, boardDeterminedOperationsInsufficient := true, priorEmergencyOperationsCountThisFiscalYear := 1, participantLocations := 2 } = 0
#guard maxAssessmentCents { kind := Kind.emergencyOperations, participantLocations := 2 } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- annual paid on due date (renewal-30 later) (P02 P04): due = later of day 70 and day 45 = 70; paid on due date, no late fee
#guard (lateFeeCents {renewalDay := 100, billSentDay := 0, paidDay := 70} == 0)

-- annual one day late (P02 P04): one day after due date 70: $5
#guard (lateFeeCents {renewalDay := 100, billSentDay := 0, paidDay := 71} == 500)

-- annual ten days late (P02 P04): 10 days x $5 = $50
#guard (lateFeeCents {renewalDay := 100, billSentDay := 0, paidDay := 80} == 5000)

-- billing+45 is later (P02 P04): due = max(70, 75) = 75; paid 75 none; paid 85 is 10 days late
#guard (lateFeeCents {renewalDay := 100, billSentDay := 30, paidDay := 75} == 0 && lateFeeCents {renewalDay := 100, billSentDay := 30, paidDay := 85} == 5000)

-- late fee cap one under/at/over (P04): 99, 100, 101 days late; $500 maximum
#guard (lateFeeCents {renewalDay := 100, paidDay := 169} == 49500 && lateFeeCents {renewalDay := 100, paidDay := 170} == 50000 && lateFeeCents {renewalDay := 100, paidDay := 171} == 50000)

-- first-time due 10 days before business (P03 P04): due day 90; paid day 95 is 5 days late = $25
#guard (lateFeeCents {kind := Kind.firstTime, businessStartDay := 100, paidDay := 90} == 0 && lateFeeCents {kind := Kind.firstTime, businessStartDay := 100, paidDay := 95} == 2500)

-- restitution top-up uses annual due date (P02 P04 P08): due day 70, 10 days late
#guard (lateFeeCents {kind := Kind.restitutionTopUp, renewalDay := 100, billSentDay := 0, paidDay := 80} == 5000)

-- emergency restitution due 45 days after bill (P18 P19): due day 55 regardless of renewal date; 10 days late = $50
#guard (lateFeeCents {kind := Kind.emergencyRestitution, renewalDay := 1000, billSentDay := 10, paidDay := 55} == 0 && lateFeeCents {kind := Kind.emergencyRestitution, renewalDay := 1000, billSentDay := 10, paidDay := 65} == 5000)

-- emergency operations billed on emergency basis (P16 P18 P19): due day 55; 10 days = $50; 125 days capped at $500
#guard (lateFeeCents {kind := Kind.emergencyOperations, billedWithAnnualAssessment := false, renewalDay := 200, billSentDay := 10, paidDay := 65} == 5000 && lateFeeCents {kind := Kind.emergencyOperations, billedWithAnnualAssessment := false, renewalDay := 200, billSentDay := 10, paidDay := 180} == 50000)

-- emergency operations billed with annual (P16 P02 P04): due = max(170, 55) = 170; paid 180 is 10 days late
#guard (lateFeeCents {kind := Kind.emergencyOperations, billedWithAnnualAssessment := true, renewalDay := 200, billSentDay := 10, paidDay := 65} == 0 && lateFeeCents {kind := Kind.emergencyOperations, billedWithAnnualAssessment := true, renewalDay := 200, billSentDay := 10, paidDay := 180} == 5000)

-- repeal date boundary for late fee (P21): in effect until January 1, 2031, repealed as of that date
#guard (lateFeeCents {eventDate := {year := 2030, month := 12, day := 31}, renewalDay := 100, paidDay := 80} == 5000 && lateFeeCents {eventDate := {year := 2031, month := 1, day := 1}, renewalDay := 100, paidDay := 80} == 0)

-- effective date boundary for late fee (P21): in force from 2026-09-14
#guard (lateFeeCents {eventDate := {year := 2026, month := 9, day := 13}, renewalDay := 100, paidDay := 80} == 0 && lateFeeCents {eventDate := {year := 2026, month := 9, day := 14}, renewalDay := 100, paidDay := 80} == 5000)

-- annual operations cap $60 per location (P06): 3 x $60
#guard (maxAssessmentCents {participantLocations := 3} == 18000)

-- annual operations cap after CPI increase (P06 P07): 3 x $62
#guard (maxAssessmentCents {participantLocations := 3, operationsCapPerLocationCents := 6200} == 18600)

-- annual operations after repeal (P21): section repealed
#guard (maxAssessmentCents {eventDate := {year := 2031, month := 1, day := 1}, participantLocations := 3} == 0)

-- top-up limited by $200 per location (P08 P09): pro rata share of $100,000 shortfall = 2/100 x $100,000 = $2,000; cap 2 x $200 = $400
#guard (maxAssessmentCents {kind := Kind.restitutionTopUp, balanceDateIsTriggerDate := true, restitutionBalanceCents := 150000000, participantLocations := 2, totalLocationsAllParticipants := 100} == 40000)

-- top-up limited by pro rata share (P08 P09): 10,000,000 x 2 / 2000 = 10,000 cents < 40,000
#guard (maxAssessmentCents {kind := Kind.restitutionTopUp, balanceDateIsTriggerDate := true, restitutionBalanceCents := 150000000, participantLocations := 2, totalLocationsAllParticipants := 2000} == 10000)

-- top-up balance at/one under $1.6M (P08): only if less than $1,600,000; shortfall of 1 cent
#guard (maxAssessmentCents {kind := Kind.restitutionTopUp, balanceDateIsTriggerDate := true, restitutionBalanceCents := 160000000, participantLocations := 1, totalLocationsAllParticipants := 1} == 0 && maxAssessmentCents {kind := Kind.restitutionTopUp, balanceDateIsTriggerDate := true, restitutionBalanceCents := 159999999, participantLocations := 1, totalLocationsAllParticipants := 1} == 1)

-- top-up not measured on January 15 (P08): trigger is the balance as of January 15
#guard (maxAssessmentCents {kind := Kind.restitutionTopUp, balanceDateIsTriggerDate := false, restitutionBalanceCents := 150000000, participantLocations := 2, totalLocationsAllParticipants := 100} == 0)

-- emergency restitution at/one under $900k (P10): less than $900,000 required; shortfall to $1.6M is huge so $150 per location cap binds
#guard (maxAssessmentCents {kind := Kind.emergencyRestitution, balanceDateIsTriggerDate := true, restitutionBalanceCents := 90000000, participantLocations := 1, totalLocationsAllParticipants := 1} == 0 && maxAssessmentCents {kind := Kind.emergencyRestitution, balanceDateIsTriggerDate := true, restitutionBalanceCents := 89999999, participantLocations := 1, totalLocationsAllParticipants := 1} == 15000)

-- emergency restitution twice-per-year and per-year cap (P10): no third in a year; $150 - $100 already = $50 x 3 = $150; nothing left after $150
#guard (maxAssessmentCents {kind := Kind.emergencyRestitution, balanceDateIsTriggerDate := true, restitutionBalanceCents := 80000000, participantLocations := 3, totalLocationsAllParticipants := 3, priorEmergencyRestitutionCountThisYear := 2} == 0 && maxAssessmentCents {kind := Kind.emergencyRestitution, balanceDateIsTriggerDate := true, restitutionBalanceCents := 80000000, participantLocations := 3, totalLocationsAllParticipants := 3, priorEmergencyRestitutionCountThisYear := 1, priorEmergencyRestitutionPerLocationCentsThisYear := 10000} == 15000 && maxAssessmentCents {kind := Kind.emergencyRestitution, balanceDateIsTriggerDate := true, restitutionBalanceCents := 80000000, participantLocations := 3, totalLocationsAllParticipants := 3, priorEmergencyRestitutionCountThisYear := 1, priorEmergencyRestitutionPerLocationCentsThisYear := 15000} == 0)

-- emergency restitution pro rata binds (P10 P12): shortfall 80,000,000 x 1/10000 = 8,000 < 15,000
#guard (maxAssessmentCents {kind := Kind.emergencyRestitution, balanceDateIsTriggerDate := true, restitutionBalanceCents := 80000000, participantLocations := 1, totalLocationsAllParticipants := 10000} == 8000)

-- emergency operations once per fiscal year, $65 per location (P14 P15): 4 x $65; not more than once per fiscal year; needs board determination
#guard (maxAssessmentCents {kind := Kind.emergencyOperations, boardDeterminedOperationsInsufficient := true, participantLocations := 4} == 26000 && maxAssessmentCents {kind := Kind.emergencyOperations, boardDeterminedOperationsInsufficient := true, participantLocations := 4, priorEmergencyOperationsCountThisFiscalYear := 1} == 0 && maxAssessmentCents {kind := Kind.emergencyOperations, boardDeterminedOperationsInsufficient := false, participantLocations := 4} == 0)

-- first-time amount not covered (P03): amount set under 17550.43
#guard (maxAssessmentCents {kind := Kind.firstTime, participantLocations := 4} == 0)

-- audit 1 case 0 (whole section): Business starts on day 5, so the assessment is due on day -5. Paying on day 0 is 5 days late, and 5 days at $5 is $25 (2500 cents), well under the $500 cap. Capping the due date at day 0, which is just a counting artifact, would wrongly erase days that really were late, and P04 applies to every due date 'specified in this section', including P03's.
#guard (lateFeeCents { kind := Kind.firstTime, businessStartDay := 5, paidDay := 0 } == 2500)

end CaliforniaLaw.BPC.S17550_44
