/-!
# Vehicle Code § 22437

Status: **passed**

## The law

Stats. 2024, Ch. 631, Sec. 3 (SB 1297, 2023-24 session). In force from 2025-01-01.

**P01** (a) No later than 30 calendar days from the date of mailing of a notice of violation, the recipient may request an initial review of the notice by the issuing agency.

**P02** The request may be made by telephone, in writing, electronically, or in person.

**P03** There shall be no charge for this review.

**P04** If, following the initial review, the issuing agency is satisfied that the violation did not occur, or that extenuating circumstances make cancellation of the notice of violation appropriate in the interest of justice, the issuing agency shall cancel the notice of violation.

**P05** The issuing agency shall advise the processing agency, if any, of the cancellation.

**P06** The issuing agency or the processing agency shall mail the results of the initial review
to the person contesting the notice within 60 days of receipt of the recipient’s request for an initial review, and, if cancellation of the notice does not occur following that review, include a reason for that denial, notification of the ability to request an administrative hearing, and notice of the procedures adopted by the designated jurisdiction for the administrative hearing, including for waiving prepayment of the civil penalty based upon an inability to pay pursuant to paragraph (2) of subdivision (b).

**P07** (b) (1) If the person contesting the notice of violation is dissatisfied with the results of the initial review, the person may, no later than 21 calendar days following the mailing of the results of the issuing agency’s initial review, request an administrative hearing of the violation.

**P08** The request may be made by
telephone, in writing, electronically, or in person.

**P09** (2) The person requesting an administrative hearing shall pay the amount of the civil penalty to the processing agency.

**P10** The issuing agency shall adopt a written procedure to allow a person to request an administrative hearing without payment of the civil penalty upon satisfactory proof of an inability to pay the amount due.

**P11** (3) The administrative hearing shall be held within 90 calendar days following the receipt of a request for an administrative hearing.

**P12** The person requesting the hearing may request one continuance, not to exceed 21 calendar days.

**P13** (c) The administrative hearing process shall include all of the following:

**P14** (1) The person requesting a hearing shall have the choice of a hearing upon written declaration, video conference, or in person.

**P15** An in-person hearing shall be conducted within the jurisdiction of the issuing agency.

**P16** (2) If the person requesting a hearing is an unemancipated minor, that person shall be permitted to appear at a hearing or admit responsibility for the automated speed violation without the appointment of a guardian.

**P17** The processing agency may proceed against the minor in the same manner as against an adult.

**P18** (3) The administrative hearing shall be conducted in accordance with written procedures established by the issuing agency and approved by the governing body or chief executive officer of the issuing
agency.

**P19** The hearing shall provide an independent, objective, fair, and impartial review of contested automated speed violations.

**P20** (4) (A) The issuing agency’s governing body or chief executive officer of the designated jurisdiction shall appoint or contract with qualified independent examiners or administrative hearing providers that employ qualified independent examiners to conduct the administrative hearings.

**P21** Examiners shall demonstrate the qualifications, training, and objectivity necessary to conduct a fair and impartial review, and shall meet the minimum requirements specified in subparagraph (B).

**P22** The examiner shall be separate and independent from the notice of violation issuing and processing functions.

**P23** An examiner’s continued employment, performance evaluation, compensation, and benefits shall not, directly or indirectly,
be linked to the amount of civil penalties upheld by the examiner or the number or percentage of violations upheld by the examiner.

**P24** (B) (i) Examiners shall have a minimum of 20 hours of training.

**P25** The examiner, unless an employee of the designated jurisdiction, is responsible for the costs of the training.

**P26** The issuing agency may reimburse the examiner for those costs.

**P27** Training may be provided through any of the following:

**P28** (I) An accredited college or university.

**P29** (II) A program conducted by the Commission on Peace Officer Standards and Training.

**P30** (III) A program conducted by the American Arbitration Association or a similar
organization.

**P31** (IV) Any program approved by the governing body or chief executive officer of the issuing agency, including a program developed and provided by, or for, the agency.

**P32** (ii) Training programs shall include topics relevant to the administrative hearing, including, but not limited to, applicable laws and regulations, enforcement procedures, due process, evaluation of evidence, hearing procedures, and effective oral and written communication.

**P33** Upon the approval of the governing body or chief executive officer of the issuing agency, up to 12 hours of relevant experience may be substituted for up to 12 hours of training.

**P34** Up to eight hours of the training requirements described in this subparagraph may be credited to an individual, at the discretion of the governing body or
chief executive officer of the issuing agency, based upon training programs or courses described in this subparagraph that the individual attended within the last five years.

**P35** (5) The employee of the designated jurisdiction who issues a notice of violation shall not be required to participate in an administrative hearing.

**P36** To establish a violation, the issuing agency shall not be required to produce any evidence other than, in proper form, the notice of violation or copy thereof, including the photograph of the vehicle’s license plate, and information received from the Department of Motor Vehicles identifying the registered owner of the vehicle.

**P37** The documentation in proper form shall be prima facie evidence of the violation.

**P38** If the designated jurisdiction meets its initial burden, the recipient of the notice of violation may present any
evidence and argument in defense.

**P39** (6) The examiner’s final decision following the administrative hearing may be personally delivered to the person by the examiner or sent by first-class mail within 60 days of the date of the conclusion of the administrative hearing.

**P40** (7) Following a determination by the examiner that a person has committed the violation, the examiner may, consistent with the written guidelines established by the issuing agency, allow payment of the civil penalty in installments, or an issuing agency may allow for deferred payment or payments in installments, if the person provides evidence satisfactory to the examiner or the issuing agency, as the case may be, of an inability to pay the civil penalty in full.

**P41** If authorized by the governing body of the issuing agency,
the examiner may permit the performance of community service in lieu of payment of the civil penalty.

**P42** (8) If a notice of violation is dismissed following an administrative hearing, any civil penalty, if paid, shall be refunded by the issuing agency within 30 days.
-/

/-!
## Choices made where the text is open

- P33/P34: the header gives one approved-hours field for each. I read the 12-hour experience cap and the 8-hour prior-credit cap as separate, so up to 20 hours could be covered; trainingHours is added to both. Should the credit under P34 apply only to the training hours and not to substituted hours?
- P12: a continuance longer than 21 days is capped at 21. The text only says it may not exceed 21.
- P01/P07: "no later than 30/21 calendar days" is read as the last day being timely.
- P11: the 90 days run from receipt of the request, but the header has no receipt date, so the result is a day count only.
- P42: the header has the field dismissedAfterHearingAndPaid but no function for the 30-day refund, so it is not modelled. Should one be added?
- P24: "minimum of 20 hours" and P33 "approval of the governing body" are assumed to be already reflected in the numeric fields.
- Continuance requested for more than 21 days: whether the deadline is capped at 111 or the over-long continuance is disregarded (90).
- Zero training hours with 12 experience and 8 prior credit: whether substitution and credit may together replace all training.
-/

/-!
## Points a checker marked as unclear or missing

- examinerQualified lets the P33 experience (up to 12) and P34 prior credit (up to 8) stack, so 0 new training hours + 12 + 8 counts as qualified. The text sets each cap separately and does not forbid stacking.
- A requested continuance over 21 days is capped at 21 in hearingDeadlineDays, rather than being treated as not allowed (P12).
- Cancellation grounds (P04), the 60-day results and decision mailings (P06, P39), prepayment and the inability-to-pay waiver (P09-P10), the minor rules, the evidence rules, installments and community service (P40-P41), and the refund timing (P42; the field exists but is unused) are not modeled.
-/

namespace CaliforniaLaw.VEH.S22437

/-- Facts about one contested notice of violation and one hearing examiner. -/
structure Case where
  /-- Calendar days from the mailing of the notice of violation to the request for initial review (P01). -/
  daysNoticeToReviewRequest : Nat := 0
  /-- Calendar days from the mailing of the initial review results to the request for an administrative hearing (P07). -/
  daysResultsToHearingRequest : Nat := 0
  /-- Calendar days of the one continuance the requester asked for; 0 if none (P12). -/
  continuanceDays : Nat := 0
  /-- Hours of training the examiner completed (P24). -/
  trainingHours : Nat := 0
  /-- Hours of relevant experience the governing body or chief executive approved for substitution (P33). -/
  approvedExperienceHours : Nat := 0
  /-- Hours of training credit, from programs attended in the last five years, that the governing body or chief executive approved (P34). -/
  priorCreditHours : Nat := 0
  /-- The examiner is separate and independent from notice issuing and processing functions (P22). -/
  examinerIndependent : Bool := true
  /-- The examiner's employment, evaluation, pay or benefits are linked to penalties or violations upheld (P23). -/
  payLinkedToUpheld : Bool := false
  /-- The notice is dismissed after the administrative hearing and the civil penalty was paid (P42). -/
  dismissedAfterHearingAndPaid : Bool := false
  deriving DecidableEq, Repr

/-- Whether the request for initial review is timely (P01): within 30 calendar days of mailing. -/
-- P01: "No later than 30 calendar days from the date of mailing of a notice of violation, the
-- recipient may request an initial review". Day 30 is timely.
def reviewRequestTimely (c : Case) : Bool :=
  decide (c.daysNoticeToReviewRequest ≤ 30)

/-- Whether the request for an administrative hearing is timely (P07): within 21 calendar days after the results were mailed. -/
-- P07: "no later than 21 calendar days following the mailing of the results". Day 21 is timely.
def hearingRequestTimely (c : Case) : Bool :=
  decide (c.daysResultsToHearingRequest ≤ 21)

/-- Latest day, in calendar days after receipt of the hearing request, by which the hearing must be held (P11-P12): 90 plus the continuance, which cannot exceed 21. -/
-- P11: "held within 90 calendar days following the receipt of a request".
-- P12: "one continuance, not to exceed 21 calendar days." A longer continuance is capped at 21.
def hearingDeadlineDays (c : Case) : Nat :=
  90 + Nat.min c.continuanceDays 21

/-- Whether the examiner meets the minimum requirements (P22-P24, P33-P34): independent, not pay-linked, and at least 20 hours of training counting up to 12 hours of approved experience and up to 8 hours of approved prior credit. Does NOT cover whether the training topics or provider qualify. -/
-- P22: "The examiner shall be separate and independent from the notice of violation issuing and processing functions."
-- P23: pay "shall not ... be linked to the amount of civil penalties upheld".
-- P24: "Examiners shall have a minimum of 20 hours of training."
-- P33: "up to 12 hours of relevant experience may be substituted for up to 12 hours of training."
-- P34: "Up to eight hours of the training requirements ... may be credited".
def examinerQualified (c : Case) : Bool :=
  c.examinerIndependent && !c.payLinkedToUpheld
    && decide (c.trainingHours + Nat.min c.approvedExperienceHours 12
                + Nat.min c.priorCreditHours 8 ≥ 20)

#guard reviewRequestTimely ({ daysNoticeToReviewRequest := 30 } : Case) == true
#guard reviewRequestTimely ({ daysNoticeToReviewRequest := 31 } : Case) == false
#guard reviewRequestTimely ({ daysNoticeToReviewRequest := 0 } : Case) == true
#guard hearingRequestTimely ({ daysResultsToHearingRequest := 21 } : Case) == true
#guard hearingRequestTimely ({ daysResultsToHearingRequest := 22 } : Case) == false
#guard hearingRequestTimely ({ daysResultsToHearingRequest := 20 } : Case) == true
#guard hearingDeadlineDays ({} : Case) == 90
#guard hearingDeadlineDays ({ continuanceDays := 21 } : Case) == 111
#guard hearingDeadlineDays ({ continuanceDays := 22 } : Case) == 111
#guard hearingDeadlineDays ({ continuanceDays := 10 } : Case) == 100
#guard examinerQualified ({ trainingHours := 20 } : Case) == true
#guard examinerQualified ({ trainingHours := 19 } : Case) == false
#guard examinerQualified ({ trainingHours := 8, approvedExperienceHours := 12 } : Case) == true
#guard examinerQualified ({ trainingHours := 7, approvedExperienceHours := 12 } : Case) == false
#guard examinerQualified ({ trainingHours := 7, approvedExperienceHours := 20 } : Case) == false
#guard examinerQualified ({ trainingHours := 12, priorCreditHours := 8 } : Case) == true
#guard examinerQualified ({ trainingHours := 11, priorCreditHours := 20 } : Case) == false
#guard examinerQualified ({ trainingHours := 20, examinerIndependent := false } : Case) == false
#guard examinerQualified ({ trainingHours := 20, payLinkedToUpheld := true } : Case) == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- review request day 30 (P01): no later than 30 calendar days
#guard (reviewRequestTimely {daysNoticeToReviewRequest := 30} == true)

-- review request day 31 (P01): after 30 days
#guard (reviewRequestTimely {daysNoticeToReviewRequest := 31} == false)

-- review request day 0 (P01): same day
#guard (reviewRequestTimely {daysNoticeToReviewRequest := 0} == true)

-- hearing request day 21 (P07): no later than 21 calendar days
#guard (hearingRequestTimely {daysResultsToHearingRequest := 21} == true)

-- hearing request day 22 (P07): after 21 days
#guard (hearingRequestTimely {daysResultsToHearingRequest := 22} == false)

-- no continuance (P11): within 90 days
#guard (hearingDeadlineDays {continuanceDays := 0} == 90)

-- 10-day continuance (P11 P12): 90 + 10
#guard (hearingDeadlineDays {continuanceDays := 10} == 100)

-- 21-day continuance (P12): 90 + 21, maximum allowed
#guard (hearingDeadlineDays {continuanceDays := 21} == 111)

-- 20 hours training (P24): minimum 20 hours
#guard (examinerQualified {trainingHours := 20} == true)

-- 19 hours training (P24): below 20
#guard (examinerQualified {trainingHours := 19} == false)

-- 8 training + 12 experience (P33): 8 + 12 = 20
#guard (examinerQualified {trainingHours := 8, approvedExperienceHours := 12} == true)

-- 7 training + 12 experience (P33): 7 + 12 = 19
#guard (examinerQualified {trainingHours := 7, approvedExperienceHours := 12} == false)

-- 8 training + 20 experience (P33): experience capped at 12: 8 + 12 = 20
#guard (examinerQualified {trainingHours := 8, approvedExperienceHours := 20} == true)

-- 7 training + 20 experience (P33): capped at 12: 7 + 12 = 19
#guard (examinerQualified {trainingHours := 7, approvedExperienceHours := 20} == false)

-- 12 training + 8 prior credit (P34): 12 + 8 = 20
#guard (examinerQualified {trainingHours := 12, priorCreditHours := 8} == true)

-- 11 training + 10 prior credit (P34): prior credit capped at 8: 11 + 8 = 19
#guard (examinerQualified {trainingHours := 11, priorCreditHours := 10} == false)

-- not independent (P22): examiner must be separate and independent
#guard (examinerQualified {trainingHours := 40, examinerIndependent := false} == false)

-- pay linked (P23): compensation must not be linked to upheld violations
#guard (examinerQualified {trainingHours := 40, payLinkedToUpheld := true} == false)

end CaliforniaLaw.VEH.S22437
