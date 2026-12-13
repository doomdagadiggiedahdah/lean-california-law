/-!
# Civil Code § 1785.26

Status: **passed**

## The law

Stats. 2024, Ch. 80, Sec. 20 (SB 1525, 2023-24 session). In force from 2025-01-01.

**P01** (a) As used in this section:

**P02** (1) “Creditor” includes an agent or assignee of a creditor, including an agent engaged in administering or collecting the creditor’s accounts.

**P03** (2) “Negative credit information” means information concerning the credit history of a consumer that, because of the consumer’s past delinquencies, late or irregular payment history, insolvency, or any form of default, would reasonably be expected to affect adversely the consumer’s ability to obtain or maintain credit. “Negative credit information” does not include information or credit histories arising from a
nonconsumer transaction or any other credit transaction outside the scope of this title, nor does it include inquiries about a consumer’s credit record.

**P04** (b) A creditor may submit negative credit information concerning a consumer to a consumer credit reporting agency, only if the creditor notifies the consumer affected.

**P05** After providing this notice, a creditor may submit additional information to a credit reporting agency respecting the same transaction or extension of credit that gave rise to the original negative credit information without providing additional notice.

**P06** (c) The notice shall be in writing and shall be delivered in person or mailed first class, postage prepaid, to the party’s last known address, prior to or within 30 days after the transmission of the negative
credit information.

**P07** (1) The notice may be part of any notice of default, billing statement, or other correspondence, and may be included as preprinted or standard form language in any of these from the creditor to the consumer.

**P08** (2) The notice is sufficient if it is in substantially the following form:
“As required by law, you are hereby notified that a negative credit report reflecting on your credit record may be submitted to a credit reporting agency if you fail to fulfill the terms of your credit obligations.”

**P09** (3) The notice may, in the creditor’s discretion, be more specific than the form given in paragraph (2).

**P10** The notice may include, but shall not be limited to,
particular information regarding an account or information respecting the approximate date on which the creditor submitted or intends to submit a negative credit report.

**P11** (4) The giving of notice by a creditor as provided in this
subdivision does not create any requirement for the creditor to actually submit negative credit information to a consumer credit reporting agency.

**P12** However, this section shall not be construed to authorize the use of notice as provided in this subdivision in violation of the federal Fair Debt Collection Practices Act (15 U.S.C., Sec. 1692 et seq.).

**P13** (d) A creditor is liable for failure to provide notice pursuant to this section, unless the creditor establishes, by a preponderance of the evidence, that at the time of that failure to give notice the creditor maintained reasonable procedures to comply with this section.
-/

/-!
## Choices made where the text is open

- Is the statutory wording (P08) required, or is it only a safe harbour so that other notice text could also do? I required "substantially in the form or more specific".
- If the notice is sent by a method other than in person or first class mail (for example email), is it never sufficient? I treated it as insufficient.
- Does a prior notice (P05) cover a later submission that is a different extension of credit? I treated it as covering only the same transaction, as the header field says.
- P13 says reasonable procedures "at the time of that failure". I treated reasonableProceduresProved as already tied to that time.
- A timely, written, properly delivered notice that is NOT substantially in the P08 form: P08 says that form is "sufficient", not that it is required, so whether such a notice satisfies the section is not settled by the words.
- noticeGiven true but noticeDaysAfterTransmission none (or the reverse): the facts conflict, so the result is not determined.
-/

/-!
## Points a checker marked as unclear or missing

- the P08 form is treated as sufficient, not mandatory, so noticeSubstantiallyInForm is not required; this follows 'is sufficient if'.
- P12 (FDCPA) is not modeled; the section does not say an FDCPA-violating notice fails as notice under this section, so liability under (d) is unaffected.
-/

namespace CaliforniaLaw.CIV.S1785_26

/-- How a notice to the consumer was delivered (P06). -/
inductive Delivery where
  | inPerson
  | firstClassMailToLastKnownAddress
  | other
  deriving DecidableEq, Repr

/-- One submission of information by a creditor to a consumer credit reporting agency. -/
structure Case where
  /-- P03: information is about the consumer's credit history and, because of past delinquency, late/irregular payment, insolvency or default, would reasonably be expected to adversely affect ability to obtain or maintain credit. -/
  adverseHistory : Bool := false
  /-- P03: the information arises from a nonconsumer transaction or other credit transaction outside this title. -/
  nonconsumerOrOutsideTitle : Bool := false
  /-- P03: the information is only an inquiry about the consumer's credit record. -/
  inquiryOnly : Bool := false
  /-- P04: the creditor (including its agent or assignee, P02) submitted the information to a consumer credit reporting agency. -/
  submitted : Bool := false
  /-- P05: an earlier notice was properly given for the same transaction or extension of credit that gave rise to the original negative information. -/
  priorNoticeSameTransaction : Bool := false
  /-- P06: a notice was given to the consumer for this submission. -/
  noticeGiven : Bool := false
  /-- P06: the notice was in writing. -/
  noticeInWriting : Bool := false
  /-- P06: how the notice was delivered. -/
  delivery : Delivery := Delivery.other
  /-- P06: days from transmission of the negative information to the notice; negative means before transmission, 0 same day. None if no notice. -/
  noticeDaysAfterTransmission : Option Int := none
  /-- P08-P10: the notice is substantially in the statutory form or more specific than it. -/
  noticeSubstantiallyInForm : Bool := false
  /-- P13: the creditor proves by a preponderance that when the failure occurred it maintained reasonable procedures to comply. -/
  reasonableProceduresProved : Bool := false
  deriving DecidableEq, Repr

/- "'Negative credit information' means information concerning the credit history of a consumer that, because of the consumer's past delinquencies, ... would reasonably be expected to affect adversely the consumer's ability to obtain or maintain credit. 'Negative credit information' does not include information or credit histories arising from a nonconsumer transaction or any other credit transaction outside the scope of this title, nor does it include inquiries about a consumer's credit record."
Negative = adverse history, and neither outside-title nor inquiry-only. -/
def isNegativeInfo (c : Case) : Bool :=
  c.adverseHistory && !c.nonconsumerOrOutsideTitle && !c.inquiryOnly

/-- Helper: delivery is in person or first class mail to last known address. -/
def deliveryOk (d : Delivery) : Bool :=
  match d with
  | Delivery.inPerson => true
  | Delivery.firstClassMailToLastKnownAddress => true
  | Delivery.other => false

/-- Helper: the notice was given prior to, or within 30 days after, transmission. -/
def timingOk (c : Case) : Bool :=
  match c.noticeDaysAfterTransmission with
  | some n => decide (n ≤ 30)
  | none => false

/- "(c) The notice shall be in writing and shall be delivered in person or mailed first class, postage prepaid, to the party's last known address, prior to or within 30 days after the transmission of the negative credit information."
"(2) The notice is sufficient if it is in substantially the following form: ..." This says the form is sufficient, not that it is required, so noticeSubstantiallyInForm is NOT a condition: a notice that is in writing, delivered properly and on time meets (c).
"(b) ... After providing this notice, a creditor may submit additional information ... respecting the same transaction ... without providing additional notice." A prior notice for the same transaction suffices. -/
def noticeSufficient (c : Case) : Bool :=
  c.priorNoticeSameTransaction
    || (c.noticeGiven && c.noticeInWriting && deliveryOk c.delivery && timingOk c)

/- "(d) A creditor is liable for failure to provide notice pursuant to this section, unless the creditor establishes, by a preponderance of the evidence, that at the time of that failure to give notice the creditor maintained reasonable procedures to comply with this section."
"(b) A creditor may submit negative credit information ... only if the creditor notifies the consumer affected."
Liable = submitted negative information AND no sufficient notice AND reasonable procedures not proved. -/
/-- Whether the creditor is liable under subdivision (d) (P13) for failing to give notice as required for this submission. True means liable. Does NOT cover damages amount, FDCPA violations (P12), or remedies. -/
def creditorLiable (c : Case) : Bool :=
  c.submitted && isNegativeInfo c && !noticeSufficient c && !c.reasonableProceduresProved

def late : Case :=
  { adverseHistory := true, submitted := true }

def good : Case :=
  { late with noticeGiven := true, noticeInWriting := true, delivery := Delivery.inPerson,
              noticeDaysAfterTransmission := some 0 }

#guard creditorLiable late = true
#guard creditorLiable {} = false
#guard creditorLiable good = false
#guard creditorLiable { good with noticeDaysAfterTransmission := some 30 } = false
#guard creditorLiable { good with noticeDaysAfterTransmission := some 31 } = true
#guard creditorLiable { good with noticeDaysAfterTransmission := some (-5) } = false
#guard creditorLiable { good with noticeDaysAfterTransmission := none } = true
#guard creditorLiable { good with noticeInWriting := false } = true
#guard creditorLiable { good with noticeGiven := false } = true
#guard creditorLiable { good with delivery := Delivery.other } = true
#guard creditorLiable { good with delivery := Delivery.firstClassMailToLastKnownAddress } = false
#guard creditorLiable { good with noticeSubstantiallyInForm := false } = false
#guard creditorLiable { late with reasonableProceduresProved := true } = false
#guard creditorLiable { late with priorNoticeSameTransaction := true } = false
#guard creditorLiable { late with inquiryOnly := true } = false
#guard creditorLiable { late with nonconsumerOrOutsideTitle := true } = false
#guard creditorLiable { late with adverseHistory := false } = false
#guard creditorLiable { late with submitted := false } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- negative info submitted, no notice (P03 P04 P13): negative info submitted without notifying consumer, no reasonable-procedures defense
#guard (creditorLiable {adverseHistory := true, submitted := true} == true)

-- no notice but reasonable procedures proved (P04 P13): P13 defense: reasonable procedures proved by preponderance
#guard (creditorLiable {adverseHistory := true, submitted := true, reasonableProceduresProved := true} == false)

-- proper notice exactly 30 days after (P04 P06 P08): within 30 days after transmission includes day 30
#guard (creditorLiable {adverseHistory := true, submitted := true, noticeGiven := true, noticeInWriting := true, delivery := Delivery.firstClassMailToLastKnownAddress, noticeDaysAfterTransmission := some 30, noticeSubstantiallyInForm := true} == false)

-- notice 29 days after (P06): within 30 days
#guard (creditorLiable {adverseHistory := true, submitted := true, noticeGiven := true, noticeInWriting := true, delivery := Delivery.firstClassMailToLastKnownAddress, noticeDaysAfterTransmission := some 29, noticeSubstantiallyInForm := true} == false)

-- notice 31 days after (P06 P13): later than 30 days after transmission, notice not timely
#guard (creditorLiable {adverseHistory := true, submitted := true, noticeGiven := true, noticeInWriting := true, delivery := Delivery.firstClassMailToLastKnownAddress, noticeDaysAfterTransmission := some 31, noticeSubstantiallyInForm := true} == true)

-- notice 31 days after but reasonable procedures (P06 P13): late notice, but P13 defense
#guard (creditorLiable {adverseHistory := true, submitted := true, noticeGiven := true, noticeInWriting := true, delivery := Delivery.firstClassMailToLastKnownAddress, noticeDaysAfterTransmission := some 31, noticeSubstantiallyInForm := true, reasonableProceduresProved := true} == false)

-- notice 10 days before transmission (P06): prior to transmission is allowed
#guard (creditorLiable {adverseHistory := true, submitted := true, noticeGiven := true, noticeInWriting := true, delivery := Delivery.firstClassMailToLastKnownAddress, noticeDaysAfterTransmission := some (-10), noticeSubstantiallyInForm := true} == false)

-- in-person notice same day (P06): delivered in person, in writing, in time
#guard (creditorLiable {adverseHistory := true, submitted := true, noticeGiven := true, noticeInWriting := true, delivery := Delivery.inPerson, noticeDaysAfterTransmission := some 0, noticeSubstantiallyInForm := true} == false)

-- notice delivered by other method (P06 P13): must be delivered in person or mailed first class
#guard (creditorLiable {adverseHistory := true, submitted := true, noticeGiven := true, noticeInWriting := true, delivery := Delivery.other, noticeDaysAfterTransmission := some 5, noticeSubstantiallyInForm := true} == true)

-- notice not in writing (P06 P13): notice shall be in writing
#guard (creditorLiable {adverseHistory := true, submitted := true, noticeGiven := true, noticeInWriting := false, delivery := Delivery.inPerson, noticeDaysAfterTransmission := some 0, noticeSubstantiallyInForm := true} == true)

-- nonconsumer transaction (P03 P04): not negative credit information, no notice needed
#guard (creditorLiable {adverseHistory := true, nonconsumerOrOutsideTitle := true, submitted := true} == false)

-- inquiry only (P03 P04): inquiries excluded from negative credit information
#guard (creditorLiable {adverseHistory := true, inquiryOnly := true, submitted := true} == false)

-- not adverse history (P03 P04): not negative credit information
#guard (creditorLiable {adverseHistory := false, submitted := true} == false)

-- additional info on same transaction after prior notice (P05): no additional notice required for same transaction
#guard (creditorLiable {adverseHistory := true, submitted := true, priorNoticeSameTransaction := true} == false)

-- nothing submitted (P04 P11): duty to notify arises only on submission
#guard (creditorLiable {adverseHistory := true, submitted := false} == false)

-- nonconsumer, late notice (P03): not negative credit information, timing irrelevant
#guard (creditorLiable {adverseHistory := true, nonconsumerOrOutsideTitle := true, submitted := true, noticeGiven := true, noticeInWriting := true, delivery := Delivery.inPerson, noticeDaysAfterTransmission := some 45, noticeSubstantiallyInForm := true} == false)

-- audit 1 case 0 (whole section): The statutory form is a safe harbor for sufficiency, not a mandatory requirement. The notice met every requirement in (c): it was in writing, delivered in person, and given within 30 days of transmission. So the creditor did not fail to give notice and is not liable.
#guard (creditorLiable { adverseHistory := true, submitted := true, noticeGiven := true, noticeInWriting := true, delivery := Delivery.inPerson, noticeDaysAfterTransmission := some 0, noticeSubstantiallyInForm := false } == false)

end CaliforniaLaw.CIV.S1785_26
