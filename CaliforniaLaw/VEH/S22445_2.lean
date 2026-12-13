/-!
# Vehicle Code § 22445.2

Status: **passed**

## The law

Stats. 2025, Ch. 684, Sec. 3 (AB 289, 2025-26 session). In force from 2026-01-01.

**P01** (a) No later than 30 calendar days from the date of mailing of a notice of violation, the recipient may request an initial review of the notice by the department.

**P02** The request may be made by telephone, in writing, electronically, or in person.

**P03** There shall be no charge for this review.

**P04** If, following the initial review, the department is satisfied that the violation did not occur, or that extenuating circumstances make cancellation of the notice of violation appropriate in the interest of justice, the department shall cancel the notice of violation.

**P05** The department shall mail the results of the initial review to the person contesting the notice within 60 days of receipt of the recipient’s request for an initial review, and, if
cancellation of the notice does not occur following that review, include a reason for that denial, notification of the ability to request an administrative hearing, and notice of the procedures adopted by the department for the administrative hearing, including for waiving prepayment of the civil penalty based upon an inability to pay pursuant to paragraph (2) of subdivision (b).

**P06** (b) (1) If the person contesting the notice of violation is dissatisfied with the results of the initial review, the person may, no later than 21 calendar days following the mailing of the results of the department’s initial review, request an administrative hearing of the violation.

**P07** The request may be made by telephone, in writing, electronically, or in person.

**P08** (2) The person
requesting an administrative hearing shall pay the amount of the civil penalty to the department.

**P09** There shall be no additional charge for this hearing.

**P10** The department shall adopt a written procedure to allow a person to request an administrative hearing without payment of the civil penalty upon satisfactory proof of an inability to pay the amount due.

**P11** (3) The administrative hearing shall be held within 90 calendar days following the receipt of a request for an administrative hearing.

**P12** The person requesting the hearing may request one continuance, not to exceed 21 calendar days.

**P13** (c) The administrative hearing process shall include all of the following:

**P14** (1) The person requesting a hearing shall have the choice of a hearing
upon written declaration, video conference, or in person.

**P15** An in-person hearing shall be conducted within the department district where the violation was issued.

**P16** (2) If the person requesting a hearing is an unemancipated minor, that person shall be permitted to appear at a hearing or admit responsibility for the automated speed violation without the appointment of a guardian.

**P17** The department may proceed against the minor in the same manner as against an adult.

**P18** (3) The administrative hearing shall be conducted in accordance with written procedures established by the department.

**P19** The hearing shall provide an independent, objective, fair, and impartial review of contested automated speed violations.

**P20** (4) (A) The department shall appoint or contract with qualified independent examiners or administrative hearing providers that employ qualified independent examiners to conduct the administrative hearings.

**P21** Examiners shall demonstrate the qualifications, training, and objectivity necessary to conduct a fair and impartial review, and shall meet the minimum requirements specified in subparagraph (B).

**P22** The examiner shall be separate and independent from the notice of violation issuing and processing functions.

**P23** An examiner’s continued employment, performance evaluation, compensation, and benefits shall not, directly or indirectly, be linked to the amount of civil penalties upheld by the examiner or the number or percentage of violations upheld by the examiner.

**P24** (B) (i) Examiners shall have a minimum of 20 hours of
training.

**P25** The examiner, unless an employee of the department, is responsible for the costs of the training.

**P26** The department may reimburse the examiner for those costs.

**P27** Training may be provided through any of the following:

**P28** (I) An accredited college or university.

**P29** (II) A program conducted by the Commission on Peace Officer Standards and Training.

**P30** (III) A program conducted by the American Arbitration Association or a similar organization.

**P31** (IV) Any program approved by the department, including a program developed and provided by, or for, the department.

**P32** (ii) Training programs shall include topics relevant
to the administrative hearing, including, but not limited to, applicable laws and regulations, enforcement procedures, due process, evaluation of evidence, hearing procedures, and effective oral and written communication.

**P33** Upon the approval of the department, up to 12 hours of relevant experience may be substituted for up to 12 hours of training.

**P34** Up to eight hours of the training requirements described in this subparagraph may be credited to an individual, at the discretion of the department, based upon training programs or courses described in this subparagraph that the individual attended within the last five years.

**P35** (5) The employee of the department who issues a notice of violation shall not be required to participate in an administrative hearing.

**P36** To establish a violation, the department shall not be required to produce any evidence
other than, in proper form, the notice of violation or copy thereof, including the photograph of the vehicle’s license plate, and information received from the Department of Motor Vehicles identifying the registered owner of the vehicle.

**P37** The documentation in proper form shall be prima facie evidence of the violation.

**P38** If the department meets its initial burden, the recipient of the notice of violation may present any evidence and argument in defense.

**P39** (6) The examiner’s final decision following the administrative hearing may be personally delivered to the person by the examiner or sent by first-class mail within 60 days of the date of the conclusion of the administrative hearing.

**P40** (7) Following a determination by the examiner that a person has committed the violation, the
examiner or the department shall offer violation recipients who are indigent or who otherwise provide evidence satisfactory to the examiner or the department of an inability to pay the civil penalty in full, the option to pay applicable fines and penalties over a period of time under a payment plan with monthly installments not to exceed twenty-five dollars ($25).

**P41** Any processing fee to participate in a payment plan shall not exceed five dollars ($5).

**P42** (8) If a notice of violation is dismissed following an administrative hearing, any civil penalty, if paid, shall be refunded by the department within 30 days.
-/

/-!
## Choices made where the text is open

- P01 and P06: "no later than 30 (or 21) calendar days" is read as including day 30 (or 21). The day of mailing is day 0.
- P12: the continuance is read as extending the 90-day hearing deadline by its days, capped at 21. The text does not say whether the 90 days run from the original date or are extended.
- P06: I required that the review results were mailed; a person "dissatisfied" with the results is assumed.
- P40: "indigent or who otherwise provide evidence" is read as either condition, together with a violation finding by the examiner.
- The header has no fact on the processing fee ($5, P41), refund timing (P42), or the 60-day decision mailing (P05, P39); these are not modelled.
- A continuance requested for more than 21 days (e.g. 30): whether the latest day is capped at 111 or the request is simply not allowed (90).
-/

/-!
## Points a checker marked as unclear or missing

- latestHearingDay assumes a continuance adds its days to the 90-day deadline. That is a fair reading of P11/P12.
- The P41 $5 payment-plan fee cap, the P42 30-day refund, the P39 decision timing, the P05 60-day review-results timing, and the examiner training rules (P24-P34) are not modelled.
-/

namespace CaliforniaLaw.VEH.S22445_2

/-- Facts about a contested automated speed notice of violation. -/
structure Case where
  /-- Calendar days from the date of mailing of the notice of violation to the recipient's request for initial review (P01). -/
  daysNoticeMailedToReviewRequest : Nat := 0
  /-- The department has mailed the results of the initial review (P05, P06). -/
  reviewResultMailed : Bool := false
  /-- Calendar days from mailing of the initial review results to the request for an administrative hearing (P06). -/
  daysReviewResultToHearingRequest : Nat := 0
  /-- The person requested one continuance of the hearing (P12). -/
  continuanceRequested : Bool := false
  /-- Calendar days of continuance requested (P12: not to exceed 21). -/
  continuanceDays : Nat := 0
  /-- The examiner determined, after the hearing, that the person committed the violation (P40). -/
  violationFoundAtHearing : Bool := false
  /-- The person is indigent (meets Government Code 68632 income criteria or receives listed public benefits) (P40). -/
  indigent : Bool := false
  /-- The person otherwise provided evidence satisfactory to the examiner or department of inability to pay in full (P40). -/
  provedInabilityToPay : Bool := false
  deriving DecidableEq, Repr

/-- Whether the request for initial review was timely: made no later than 30 calendar days from mailing of the notice (P01). 1 = timely, 0 = not. -/
/- "(a) No later than 30 calendar days from the date of mailing of a notice of violation, the recipient may
   request an initial review of the notice by the department." Day 30 is timely. -/
def initialReviewTimely (c : Case) : Nat :=
  if c.daysNoticeMailedToReviewRequest ≤ 30 then 1 else 0

/-- Whether the request for an administrative hearing was timely: after the review results were mailed, no later than 21 calendar days following that mailing (P06). 1 = timely, 0 = not. Does NOT cover payment of the penalty. -/
/- "(b)(1) ... the person may, no later than 21 calendar days following the mailing of the results of the
   department's initial review, request an administrative hearing of the violation." Day 21 is timely;
   the results must have been mailed. -/
def hearingRequestTimely (c : Case) : Nat :=
  if c.reviewResultMailed && decide (c.daysReviewResultToHearingRequest ≤ 21) then 1 else 0

/-- Latest day, in calendar days after receipt of the hearing request, by which the hearing must be held: 90 days (P11) plus any one continuance of up to 21 days (P12). -/
/- "(3) The administrative hearing shall be held within 90 calendar days following the receipt of a request
   ... The person requesting the hearing may request one continuance, not to exceed 21 calendar days."
   Reading: a continuance extends the deadline by its days, capped at 21. -/
def latestHearingDay (c : Case) : Nat :=
  90 + (if c.continuanceRequested then Nat.min c.continuanceDays 21 else 0)

/-- Maximum monthly installment, in cents, of a payment plan that must be offered after a violation finding to an indigent person or one proving inability to pay (P40: $25 = 2500); none if no such offer is required. Does NOT cover the processing fee cap ($5) or total penalty. -/
/- "(7) Following a determination by the examiner that a person has committed the violation, the examiner
   or the department shall offer violation recipients who are indigent or who otherwise provide evidence
   satisfactory ... of an inability to pay the civil penalty in full, the option to pay ... under a
   payment plan with monthly installments not to exceed twenty-five dollars ($25)." -/
def maxMonthlyInstallmentCents (c : Case) : Option Nat :=
  if c.violationFoundAtHearing && (c.indigent || c.provedInabilityToPay) then some 2500 else none

#guard initialReviewTimely { daysNoticeMailedToReviewRequest := 30 } == 1
#guard initialReviewTimely { daysNoticeMailedToReviewRequest := 31 } == 0
#guard initialReviewTimely { daysNoticeMailedToReviewRequest := 0 } == 1
#guard initialReviewTimely { daysNoticeMailedToReviewRequest := 29 } == 1
#guard hearingRequestTimely { reviewResultMailed := true, daysReviewResultToHearingRequest := 21 } == 1
#guard hearingRequestTimely { reviewResultMailed := true, daysReviewResultToHearingRequest := 22 } == 0
#guard hearingRequestTimely { reviewResultMailed := true, daysReviewResultToHearingRequest := 20 } == 1
#guard hearingRequestTimely { reviewResultMailed := false, daysReviewResultToHearingRequest := 5 } == 0
#guard latestHearingDay {} == 90
#guard latestHearingDay { continuanceRequested := true, continuanceDays := 21 } == 111
#guard latestHearingDay { continuanceRequested := true, continuanceDays := 22 } == 111
#guard latestHearingDay { continuanceRequested := true, continuanceDays := 10 } == 100
#guard latestHearingDay { continuanceRequested := false, continuanceDays := 10 } == 90
#guard maxMonthlyInstallmentCents { violationFoundAtHearing := true, indigent := true } == some 2500
#guard maxMonthlyInstallmentCents { violationFoundAtHearing := true, provedInabilityToPay := true } == some 2500
#guard maxMonthlyInstallmentCents { violationFoundAtHearing := true } == none
#guard maxMonthlyInstallmentCents { indigent := true } == none

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- review requested day 30 (P01): no later than 30 days
#guard (initialReviewTimely {daysNoticeMailedToReviewRequest := 30} == 1)

-- review requested day 31 (P01): late
#guard (initialReviewTimely {daysNoticeMailedToReviewRequest := 31} == 0)

-- review requested day 29 (P01): in time
#guard (initialReviewTimely {daysNoticeMailedToReviewRequest := 29} == 1)

-- hearing request day 21 (P06): no later than 21 days
#guard (hearingRequestTimely {reviewResultMailed := true, daysReviewResultToHearingRequest := 21} == 1)

-- hearing request day 22 (P06): late
#guard (hearingRequestTimely {reviewResultMailed := true, daysReviewResultToHearingRequest := 22} == 0)

-- hearing request day 20 (P06): in time
#guard (hearingRequestTimely {reviewResultMailed := true, daysReviewResultToHearingRequest := 20} == 1)

-- hearing request before results mailed (P06): results not yet mailed
#guard (hearingRequestTimely {daysReviewResultToHearingRequest := 5} == 0)

-- no continuance (P11): 90 days
#guard (latestHearingDay {} == 90)

-- 21-day continuance (P11 P12): 90 + 21
#guard (latestHearingDay {continuanceRequested := true, continuanceDays := 21} == 111)

-- 10-day continuance (P11 P12): 90 + 10
#guard (latestHearingDay {continuanceRequested := true, continuanceDays := 10} == 100)

-- continuance days set but not requested (P11 P12): no continuance requested
#guard (latestHearingDay {continuanceDays := 10} == 90)

-- violation found, indigent (P40): $25 installments
#guard (maxMonthlyInstallmentCents {violationFoundAtHearing := true, indigent := true} == some 2500)

-- violation found, proved inability (P40): $25 installments
#guard (maxMonthlyInstallmentCents {violationFoundAtHearing := true, provedInabilityToPay := true} == some 2500)

-- violation found, able to pay (P40): no plan required
#guard (maxMonthlyInstallmentCents {violationFoundAtHearing := true} == (none : Option Nat))

-- no violation found, indigent (P40): offer follows a violation finding
#guard (maxMonthlyInstallmentCents {indigent := true} == (none : Option Nat))

end CaliforniaLaw.VEH.S22445_2
