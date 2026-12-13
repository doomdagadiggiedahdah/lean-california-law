/-!
# Vehicle Code § 22427

Status: **passed**

## The law

Stats. 2023, Ch. 808, Sec. 4 (AB 645, 2023-24 session). In force from 2024-01-01.

**P01** (a) No later than 30 calendar days from the date of mailing of a notice of violation, the recipient may request an initial review of the notice by the issuing agency.

**P02** The request may be made by telephone, in writing, electronically, or in person.

**P03** There shall be no charge
for this review.

**P04** If, following the initial review, the issuing agency is satisfied that the violation did not occur, or that extenuating circumstances make cancellation of the notice of violation appropriate in the interest of justice, the issuing agency shall cancel the notice of violation.

**P05** The issuing agency shall advise the processing agency, if any, of the cancellation.

**P06** The issuing agency or the processing agency shall mail the results of the initial review to the person contesting the notice within 60 days of receipt of the recipient’s request for an initial review,
and, if cancellation of the notice does not occur following that review, include a reason for that denial, notification of the ability to request an administrative hearing, and notice of the procedures adopted by the designated jurisdiction for the administrative hearing, including for waiving prepayment of the civil penalty based upon an inability to pay pursuant to paragraph (2) of subdivision (b).

**P07** (b) (1) If the person contesting the notice of violation is dissatisfied with the results of the initial
review, the person may, no later than 21 calendar days following the mailing of the results of the issuing agency’s initial review, request an administrative hearing of the violation.

**P08** The request may be made by telephone, in writing, electronically, or in person.

**P09** (2) The person requesting an administrative hearing shall pay the amount of the civil penalty to the processing agency.

**P10** The issuing agency shall adopt a written procedure to allow a person to request an administrative hearing without payment of the civil penalty upon satisfactory proof of an inability to pay the amount due.

**P11** (3) The administrative hearing shall be held within 90 calendar days following the receipt of a request for an administrative hearing.

**P12** The person requesting the hearing may request one continuance,
not to exceed 21 calendar days.

**P13** (c) The administrative hearing process shall include all of the following:

**P14** (1) The person requesting a hearing shall have the choice of a hearing upon written declaration, video conference, or in person.

**P15** An in-person hearing shall be conducted within the jurisdiction of the issuing agency.

**P16** (2) If the person requesting a hearing is an unemancipated
minor, that person shall be permitted to appear at a hearing or admit responsibility for the automated speed violation without the appointment of a guardian.

**P17** The processing agency may proceed against the minor in the same manner as against an adult.

**P18** (3) The administrative hearing shall be conducted in accordance with written procedures established by the issuing agency and approved by the governing body or chief executive officer of the issuing agency.

**P19** The hearing shall provide an independent, objective, fair, and impartial review of contested automated speed violations.

**P20** (4) (A) The issuing agency’s governing body or chief executive officer of the designated
jurisdiction
shall appoint or contract with qualified independent examiners or administrative hearing providers that employ qualified independent examiners to conduct the administrative hearings.

**P21** Examiners shall demonstrate the qualifications, training, and objectivity necessary to conduct a fair and impartial review, and shall meet the minimum requirements specified in subparagraph (B).

**P22** The examiner shall be separate and independent from the notice of violation issuing and processing functions.

**P23** An examiner’s continued
employment, performance evaluation, compensation, and benefits shall not, directly or indirectly, be linked to the amount of civil penalties upheld by the examiner or the number or percentage of violations upheld by the examiner.

**P24** (B) (i) Examiners shall have a minimum of 20 hours of training.

**P25** The examiner, unless an employee of the designated jurisdiction, is responsible for the costs of the training.

**P26** The issuing agency may reimburse the examiner for those costs.

**P27** Training may be
provided through any of the following:

**P28** (I) An accredited college or university.

**P29** (II) A program conducted by the Commission on Peace Officer Standards and Training.

**P30** (III) A program conducted by the American Arbitration Association or a similar organization.

**P31** (IV) Any program approved by the governing body or chief executive officer of the issuing agency, including a program developed and provided by, or for, the agency.

**P32** (ii) Training programs shall
include topics relevant to the administrative hearing, including, but not limited to, applicable laws and regulations, enforcement procedures, due process, evaluation of evidence, hearing procedures, and effective oral and written communication.

**P33** Upon the approval of the governing body or chief executive officer of the issuing agency, up to 12 hours of relevant experience may be substituted for up to 12 hours of training.

**P34** Up to eight hours of the training requirements described in this subparagraph may be credited to an individual, at the discretion of the governing body or chief executive officer of the issuing agency, based upon training programs or courses described in this subparagraph that the individual attended within the last five years.

**P35** (5) The
employee of the designated jurisdiction who issues a notice of violation shall not be required to participate in an administrative hearing.

**P36** To establish a violation, the issuing agency shall not be required to produce any evidence other than, in proper form, the notice of violation or copy thereof, including the photograph of the vehicle’s license plate, and information received from the Department of Motor Vehicles identifying the registered owner of the vehicle.

**P37** The documentation in proper form shall be prima facie evidence of the violation.

**P38** If
the designated jurisdiction meets its initial burden the recipient of the notice of violation may present any evidence and argument in defense.

**P39** (6) The examiner’s final decision following the administrative hearing may be personally delivered to the person by the examiner or sent by first-class mail within 60 days of the date of the conclusion of the administrative hearing.

**P40** (7) Following a determination by the examiner that a person has committed the violation, the examiner may, consistent with the written
guidelines established by the issuing agency, allow payment of the civil penalty in installments, or an issuing agency may allow for deferred payment or payments in installments, if the person provides evidence satisfactory to the examiner or the issuing agency, as the case may be, of an inability to pay the civil penalty in full.

**P41** If authorized by the governing body of the issuing agency, the examiner may permit the performance of community service in lieu of payment of the civil penalty.

**P42** (8) If a notice of violation is dismissed following an administrative hearing, any civil penalty, if paid, shall be refunded by the issuing agency within 30 days.
-/

/-!
## Choices made where the text is open

- Is the continuance added to the 90-day limit? The text says the hearing is held within 90 days and one continuance of up to 21 days may be requested; I added it, as the header describes.
- If a continuance of more than 21 days is requested, I cap it at 21 rather than treating it as invalid.
- P42's "within 30 days" has no stated start; I report only the 30 and not the start day.
- Treatment of a continuance request over 21 days: the section says the continuance may "not exceed 21 calendar days" without saying whether an excess request is capped or refused; the answer above follows the header's stated cap.
-/

/-!
## Points a checker marked as unclear or missing

- latestHearingDay adds the continuance to the 90 days. The words allow one continuance of no more than 21 days, and adding it is a fair reading.
- a continuance request of more than 21 days is capped at 21 instead of being treated as not allowed.
- the code does not model the 60-day deadline to mail review results (P06), the 60-day deadline to deliver the decision (P39), the examiner training hours and credits (P24, P33-P34), or the payment and waiver of the hearing prepayment (P09-P10).
-/

namespace CaliforniaLaw.VEH.S22427

/-- Facts about one contested automated speed violation notice (VEH 22427). -/
structure Case where
  /-- Whole calendar days from the date of mailing of the notice of violation to the day the recipient requested an initial review (P01). -/
  daysNoticeMailingToReviewRequest : Nat := 0
  /-- Whole calendar days from the mailing of the results of the initial review to the day the person requested an administrative hearing (P07). -/
  daysResultsMailingToHearingRequest : Nat := 0
  /-- Calendar days of continuance the person requested for the hearing; 0 if none requested. Only one continuance may be requested (P12). -/
  continuanceDaysRequested : Nat := 0
  /-- True if the notice was dismissed following an administrative hearing (P42). -/
  dismissedAfterHearing : Bool := false
  /-- True if any civil penalty was paid (P09, P42). -/
  civilPenaltyPaid : Bool := false
  deriving DecidableEq, Repr

/-- True if the request for an initial review was made no later than 30 calendar days from the mailing of the notice (P01). Does not cover the manner of request or the outcome of review. -/
-- (a) "No later than 30 calendar days from the date of mailing of a notice of violation, the recipient may request an initial review of the notice by the issuing agency."
def initialReviewRequestTimely (c : Case) : Bool :=
  decide (c.daysNoticeMailingToReviewRequest ≤ 30)

/-- True if the request for an administrative hearing was made no later than 21 calendar days after the mailing of the initial review results (P07). Does not cover payment or inability-to-pay waiver. -/
-- (b)(1) "...may, no later than 21 calendar days following the mailing of the results of the issuing agency's initial review, request an administrative hearing of the violation."
def hearingRequestTimely (c : Case) : Bool :=
  decide (c.daysResultsMailingToHearingRequest ≤ 21)

/-- The latest day, in calendar days after receipt of the hearing request, by which the hearing must be held: 90 days (P11) plus any one continuance requested, capped at 21 days (P12). Does not cover when the decision is delivered. -/
-- (b)(3) "The administrative hearing shall be held within 90 calendar days following the receipt of a request for an administrative hearing. The person requesting the hearing may request one continuance, not to exceed 21 calendar days."
-- Reading: the continuance is added to the 90 days.
def latestHearingDay (c : Case) : Nat :=
  90 + Nat.min c.continuanceDaysRequested 21

/-- Days after dismissal within which the issuing agency must refund a paid civil penalty (P42): `some 30` if dismissed after a hearing and a penalty was paid, otherwise `none` (no refund obligation under this section). -/
-- (8) "If a notice of violation is dismissed following an administrative hearing, any civil penalty, if paid, shall be refunded by the issuing agency within 30 days."
def refundDeadlineDays (c : Case) : Option Nat :=
  if c.dismissedAfterHearing && c.civilPenaltyPaid then some 30 else none

#guard initialReviewRequestTimely { daysNoticeMailingToReviewRequest := 30 }
#guard !initialReviewRequestTimely { daysNoticeMailingToReviewRequest := 31 }
#guard initialReviewRequestTimely { daysNoticeMailingToReviewRequest := 29 }
#guard hearingRequestTimely { daysResultsMailingToHearingRequest := 21 }
#guard !hearingRequestTimely { daysResultsMailingToHearingRequest := 22 }
#guard hearingRequestTimely { daysResultsMailingToHearingRequest := 20 }
#guard latestHearingDay {} == 90
#guard latestHearingDay { continuanceDaysRequested := 10 } == 100
#guard latestHearingDay { continuanceDaysRequested := 21 } == 111
#guard latestHearingDay { continuanceDaysRequested := 22 } == 111
#guard refundDeadlineDays { dismissedAfterHearing := true, civilPenaltyPaid := true } == some 30
#guard refundDeadlineDays { dismissedAfterHearing := true, civilPenaltyPaid := false } == none
#guard refundDeadlineDays { dismissedAfterHearing := false, civilPenaltyPaid := true } == none

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- review request day 30 (P01): no later than 30 days
#guard (initialReviewRequestTimely {daysNoticeMailingToReviewRequest := 30} == true)

-- review request day 29 (P01): within 30
#guard (initialReviewRequestTimely {daysNoticeMailingToReviewRequest := 29} == true)

-- review request day 31 (P01): after 30 days
#guard (initialReviewRequestTimely {daysNoticeMailingToReviewRequest := 31} == false)

-- review request day 0 (P01): same day
#guard (initialReviewRequestTimely {daysNoticeMailingToReviewRequest := 0} == true)

-- hearing request day 21 (P07): no later than 21 days
#guard (hearingRequestTimely {daysResultsMailingToHearingRequest := 21} == true)

-- hearing request day 20 (P07): within 21
#guard (hearingRequestTimely {daysResultsMailingToHearingRequest := 20} == true)

-- hearing request day 22 (P07): after 21 days
#guard (hearingRequestTimely {daysResultsMailingToHearingRequest := 22} == false)

-- hearing request day 30 is late though review allows 30 (P01 P07): hearing deadline is 21 not 30
#guard (hearingRequestTimely {daysNoticeMailingToReviewRequest := 30, daysResultsMailingToHearingRequest := 30} == false)

-- no continuance (P11): within 90 days
#guard (latestHearingDay {} == 90)

-- continuance 20 days (P11 P12): 90 + 20
#guard (latestHearingDay {continuanceDaysRequested := 20} == 110)

-- continuance 21 days (P11 P12): 90 + 21
#guard (latestHearingDay {continuanceDaysRequested := 21} == 111)

-- continuance 22 days capped (P12): continuance not to exceed 21; header says capped
#guard (latestHearingDay {continuanceDaysRequested := 22} == 111)

-- continuance 1 day (P11 P12): 90 + 1
#guard (latestHearingDay {continuanceDaysRequested := 1} == 91)

-- dismissed and paid (P42): refund within 30 days
#guard (refundDeadlineDays {dismissedAfterHearing := true, civilPenaltyPaid := true} == some 30)

-- dismissed, not paid (P42): nothing to refund
#guard (refundDeadlineDays {dismissedAfterHearing := true, civilPenaltyPaid := false} == (none : Option Nat))

-- paid, not dismissed (P42): violation upheld
#guard (refundDeadlineDays {dismissedAfterHearing := false, civilPenaltyPaid := true} == (none : Option Nat))

-- neither (P42): no refund
#guard (refundDeadlineDays {} == (none : Option Nat))

end CaliforniaLaw.VEH.S22427
