/-!
# Civil Code § 1785.25

Status: **passed**

## The law

Stats. 1993, Ch. 285, Sec. 8 (AB 1340, 1993-94 session). In force from 1993-08-02.

**P01** (a) A person shall not furnish information on a specific transaction or experience to any consumer credit reporting agency if the person knows or should know the information is incomplete or inaccurate.

**P02** (b) A person who (1) in the ordinary course of business regularly and on a routine basis furnishes information to one or more consumer credit reporting agencies about the person’s own transactions or experiences with one or more consumers and (2) determines that
information on a specific transaction or experience so provided to a consumer credit reporting agency is not complete or accurate, shall promptly notify the consumer credit reporting agency of that determination and provide to the consumer credit reporting agency any corrections to that information, or any additional information, that is necessary to make the information provided by the person to the consumer credit reporting agency complete and accurate.

**P03** (c) So long as the completeness or accuracy of any information on a specific transaction or experience furnished by any person to a consumer credit reporting agency is subject to a continuing dispute between the affected consumer and that person, the person may not furnish the information to any consumer credit reporting agency without also including a notice that the information is disputed by the consumer.

**P04** (d) A person who
regularly furnishes information to a consumer credit reporting agency regarding a consumer who has an open-end credit account with that person, and which is closed by the consumer, shall notify the consumer credit reporting agency of the closure of that account by the consumer, in the information regularly furnished for the period in which the account is closed.

**P05** (e) A person who places a delinquent account for collection (internally or by referral to a third party), charges the delinquent account to profit or loss, or takes similar action, and subsequently furnishes information to a credit reporting agency regarding that action, shall include within the information furnished the approximate commencement date of the delinquency which gave rise to that action, unless that date was previously reported to the credit reporting agency.

**P06** Nothing in this provision shall require that a delinquency must be reported to a credit reporting agency.

**P07** (f) Upon receiving notice of a dispute noticed pursuant to subdivision (a) of Section 1785.16 with regard to the completeness or accuracy of any information provided to a consumer credit reporting agency, the person that provided the information shall (1) complete an investigation with respect to the disputed information and report to the consumer credit reporting agency the results of that investigation before the end of the 30-business-day period beginning on the date the consumer credit reporting agency receives the notice of dispute from the consumer in accordance with subdivision (a) of Section 1785.16 and (2) review relevant information submitted to it.

**P08** (g) A person who furnishes information to a consumer credit reporting agency is liable for failure to comply with this section, unless the furnisher establishes by a preponderance of the evidence that, at the time of the failure
to comply with this section, the furnisher maintained reasonable procedures to comply with those provisions.
-/

/-!
## Choices made where the text is open

- P07: the review of relevant information has no stated deadline. I count a missing review as a failure only once results were reported or more than 30 business days have elapsed. Is that right?
- P07: I read "before the end of the 30-business-day period" as day 30 being on time and day 31 late (matches the header note).
- P02: "promptly" and "determines" are taken from the header facts, not tested by me.
- P04: I applied the closure duty to a regular furnisher whether or not it is furnishing in the period; the text says "regularly furnishes".
- P03: the dispute-notice duty applies only when the person furnishes the information (furnishesInfo).
- P05: "or takes similar action" is left to the header fact furnishesCollectionOrChargeOff.
- Report of investigation results at exactly 30 business days counted from the agency's receipt date: whether the receipt date counts as day 1 of the period ("beginning on the date") makes day 30 either on time or late.
- When a failure to review submitted information (P07(2)) counts as noncompliance, since no deadline is given for the review.
-/

/-!
## Points a checker marked as unclear or missing

- P07's '30-business-day period beginning on the date the agency receives the notice' could count the receipt date as day 1. The code treats a report at 30 business days after receipt as timely. Fair.
- P04 covers a person who 'regularly furnishes information ... regarding a consumer'. The code reuses the P02 regularFurnisher flag (own transactions, ordinary course), which is close but narrower in wording.
-/

namespace CaliforniaLaw.CIV.S1785_25

/-- Facts about one furnisher and one item of information it furnishes about a specific transaction or experience. -/
structure Case where
  /-- The person furnishes (or is about to furnish) the information to a consumer credit reporting agency (P01). -/
  furnishesInfo : Bool := true
  /-- The person knows or should know the information is incomplete or inaccurate (P01). -/
  knowsOrShouldKnowFaulty : Bool := false
  /-- The person, in the ordinary course of business, regularly and routinely furnishes information to agencies about its own transactions with consumers (P02, P04). -/
  regularFurnisher : Bool := false
  /-- The person has determined that information it provided is not complete or accurate (P02). -/
  determinedFaulty : Bool := false
  /-- The person promptly notified the agency of that determination and gave the corrections or additional information needed (P02). -/
  promptlyNotifiedAndCorrected : Bool := false
  /-- The completeness or accuracy is subject to a continuing dispute between the consumer and the person (P03). -/
  continuingDispute : Bool := false
  /-- The information furnished includes a notice that it is disputed by the consumer (P03). -/
  includesDisputeNotice : Bool := false
  /-- The consumer has an open-end credit account with the person that the consumer closed (P04). -/
  consumerClosedOpenEndAccount : Bool := false
  /-- The closure by the consumer was reported in the information regularly furnished for the period of closure (P04). -/
  closureReported : Bool := false
  /-- The person placed a delinquent account for collection, charged it to profit or loss, or took similar action, and furnishes information to an agency about that action (P05). -/
  furnishesCollectionOrChargeOff : Bool := false
  /-- The furnished information includes the approximate commencement date of the delinquency (P05). -/
  includesDelinquencyDate : Bool := false
  /-- That commencement date was previously reported to the agency (P05). -/
  delinquencyDatePreviouslyReported : Bool := false
  /-- The person received notice of a dispute under Section 1785.16(a) about the information (P07). -/
  receivedDisputeNotice : Bool := false
  /-- Business days from the date the agency received the consumer's notice of dispute until the person completed its investigation and reported the results to the agency; none if not yet reported (P07). -/
  businessDaysToReportResults : Option Nat := none
  /-- Business days elapsed since the agency received the notice, as of the time being judged (P07). -/
  businessDaysElapsed : Nat := 0
  /-- The person reviewed relevant information submitted to it (P07). -/
  reviewedSubmittedInfo : Bool := false
  /-- The person establishes by a preponderance of the evidence that, at the time of the failure, it maintained reasonable procedures to comply (P08). -/
  hadReasonableProcedures : Bool := false
  deriving DecidableEq, Repr

/-- P07: results not reported within the 30-business-day period. -/
def reportLate (c : Case) : Bool :=
  match c.businessDaysToReportResults with
  | some d => decide (d > 30)
  | none => decide (c.businessDaysElapsed > 30)

/-- P07: failure under subdivision (f). The text sets no deadline for the review, so a missing review counts only once results were reported or the 30 days passed. -/
def disputeFailure (c : Case) : Bool :=
  c.receivedDisputeNotice
    && (reportLate c
        || (!c.reviewedSubmittedInfo
            && (c.businessDaysToReportResults.isSome || decide (c.businessDaysElapsed > 30))))

/-- Whether the person has failed to comply with any of subdivisions (a) to (f) (P01-P07): includes a failure to report results within 30 business days (still unreported once businessDaysElapsed exceeds 30). Does not consider the reasonable-procedures defense. -/
/- P01: "A person shall not furnish information ... if the person knows or should know the information is incomplete or inaccurate."
   P02: a regular furnisher that determines information is not complete or accurate "shall promptly notify ... and provide ... any corrections".
   P03: during a continuing dispute, "may not furnish the information ... without also including a notice that the information is disputed".
   P04: a regular furnisher "shall notify ... of the closure of that account by the consumer".
   P05: one who furnishes about a collection or charge-off "shall include ... the approximate commencement date of the delinquency ..., unless that date was previously reported".
   P07: "complete an investigation ... and report ... before the end of the 30-business-day period ... and (2) review relevant information submitted to it." -/
def failsToComply (c : Case) : Bool :=
  (c.furnishesInfo && c.knowsOrShouldKnowFaulty)
    || (c.regularFurnisher && c.determinedFaulty && !c.promptlyNotifiedAndCorrected)
    || (c.furnishesInfo && c.continuingDispute && !c.includesDisputeNotice)
    || (c.regularFurnisher && c.consumerClosedOpenEndAccount && !c.closureReported)
    || (c.furnishesCollectionOrChargeOff && !c.includesDelinquencyDate && !c.delinquencyDatePreviouslyReported)
    || disputeFailure c

/-- Whether the person is liable under subdivision (g): it failed to comply and cannot establish the reasonable-procedures defense (P08). -/
/- P08: "A person who furnishes information ... is liable for failure to comply with this section, unless the furnisher establishes by a preponderance of the evidence that, at the time of the failure to comply ..., the furnisher maintained reasonable procedures to comply." -/
def isLiable (c : Case) : Bool :=
  failsToComply c && !c.hadReasonableProcedures

#guard failsToComply {} == false
#guard failsToComply { knowsOrShouldKnowFaulty := true } == true
#guard failsToComply { knowsOrShouldKnowFaulty := true, furnishesInfo := false } == false
#guard failsToComply { regularFurnisher := true, determinedFaulty := true } == true
#guard failsToComply { regularFurnisher := true, determinedFaulty := true, promptlyNotifiedAndCorrected := true } == false
#guard failsToComply { continuingDispute := true } == true
#guard failsToComply { continuingDispute := true, includesDisputeNotice := true } == false
#guard failsToComply { regularFurnisher := true, consumerClosedOpenEndAccount := true } == true
#guard failsToComply { regularFurnisher := true, consumerClosedOpenEndAccount := true, closureReported := true } == false
#guard failsToComply { furnishesCollectionOrChargeOff := true } == true
#guard failsToComply { furnishesCollectionOrChargeOff := true, delinquencyDatePreviouslyReported := true } == false
#guard failsToComply { furnishesCollectionOrChargeOff := true, includesDelinquencyDate := true } == false
#guard failsToComply { receivedDisputeNotice := true, businessDaysToReportResults := some 30, businessDaysElapsed := 30, reviewedSubmittedInfo := true } == false
#guard failsToComply { receivedDisputeNotice := true, businessDaysToReportResults := some 31, businessDaysElapsed := 31, reviewedSubmittedInfo := true } == true
#guard failsToComply { receivedDisputeNotice := true, businessDaysElapsed := 30, reviewedSubmittedInfo := true } == false
#guard failsToComply { receivedDisputeNotice := true, businessDaysElapsed := 31, reviewedSubmittedInfo := true } == true
#guard failsToComply { receivedDisputeNotice := true, businessDaysElapsed := 10 } == false
#guard failsToComply { receivedDisputeNotice := true, businessDaysToReportResults := some 10, businessDaysElapsed := 10 } == true
#guard isLiable { knowsOrShouldKnowFaulty := true } == true
#guard isLiable { knowsOrShouldKnowFaulty := true, hadReasonableProcedures := true } == false
#guard isLiable { hadReasonableProcedures := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nothing wrong (P01): no duty breached
#guard (failsToComply {} == false)

-- furnishes known-faulty info (P01): P01 prohibition
#guard (failsToComply {knowsOrShouldKnowFaulty := true} == true)

-- known-faulty but not furnishing (P01): only furnishing is barred
#guard (failsToComply {furnishesInfo := false, knowsOrShouldKnowFaulty := true} == false)

-- regular furnisher fails to correct (P02): must promptly notify and correct
#guard (failsToComply {regularFurnisher := true, determinedFaulty := true, promptlyNotifiedAndCorrected := false} == true)

-- regular furnisher corrects (P02): complied
#guard (failsToComply {regularFurnisher := true, determinedFaulty := true, promptlyNotifiedAndCorrected := true} == false)

-- non-regular furnisher determined faulty (P02): P02 only applies to regular furnishers
#guard (failsToComply {regularFurnisher := false, determinedFaulty := true, promptlyNotifiedAndCorrected := false} == false)

-- dispute without notice (P03): must include dispute notice
#guard (failsToComply {continuingDispute := true, includesDisputeNotice := false} == true)

-- dispute with notice (P03): complied
#guard (failsToComply {continuingDispute := true, includesDisputeNotice := true} == false)

-- closure not reported (P04): must report consumer closure
#guard (failsToComply {regularFurnisher := true, consumerClosedOpenEndAccount := true, closureReported := false} == true)

-- closure reported (P04): complied
#guard (failsToComply {regularFurnisher := true, consumerClosedOpenEndAccount := true, closureReported := true} == false)

-- charge-off without date (P05): must include commencement date
#guard (failsToComply {furnishesCollectionOrChargeOff := true, includesDelinquencyDate := false} == true)

-- charge-off date previously reported (P05): unless previously reported
#guard (failsToComply {furnishesCollectionOrChargeOff := true, includesDelinquencyDate := false, delinquencyDatePreviouslyReported := true} == false)

-- charge-off with date (P05): complied
#guard (failsToComply {furnishesCollectionOrChargeOff := true, includesDelinquencyDate := true} == false)

-- dispute investigated in 29 business days (P07): within 30-business-day period
#guard (failsToComply {receivedDisputeNotice := true, businessDaysToReportResults := some 29, businessDaysElapsed := 40, reviewedSubmittedInfo := true} == false)

-- dispute reported at 31 business days (P07): after the 30-business-day period
#guard (failsToComply {receivedDisputeNotice := true, businessDaysToReportResults := some 31, businessDaysElapsed := 40, reviewedSubmittedInfo := true} == true)

-- unreported, 20 days elapsed (P07): period not over
#guard (failsToComply {receivedDisputeNotice := true, businessDaysToReportResults := none, businessDaysElapsed := 20, reviewedSubmittedInfo := true} == false)

-- unreported, 31 days elapsed (P07): period ended without report
#guard (failsToComply {receivedDisputeNotice := true, businessDaysToReportResults := none, businessDaysElapsed := 31, reviewedSubmittedInfo := true} == true)

-- liable without procedures (P01 P08): failed, no defense
#guard (isLiable {knowsOrShouldKnowFaulty := true, hadReasonableProcedures := false} == true)

-- not liable with procedures (P01 P08): defense established
#guard (isLiable {knowsOrShouldKnowFaulty := true, hadReasonableProcedures := true} == false)

-- not liable when compliant (P08): no failure
#guard (isLiable {} == false)

-- liable late investigation (P07 P08): late, no defense
#guard (isLiable {receivedDisputeNotice := true, businessDaysToReportResults := some 31, businessDaysElapsed := 40, reviewedSubmittedInfo := true} == true)

-- dispute plus correction combo (P02 P03): P03 still violated
#guard (failsToComply {regularFurnisher := true, determinedFaulty := true, promptlyNotifiedAndCorrected := true, continuingDispute := true, includesDisputeNotice := false} == true)

end CaliforniaLaw.CIV.S1785_25
