/-!
# Code of Civil Procedure § 415.30

Status: **passed**

## The law

Stats. 1969, Ch. 1610. In force from between 1969-01-01 and 1971-01-01 (exact day not in files).

**P01** (a) A summons may be served by mail as provided in this section.

**P02** A copy of the summons and of the complaint shall be mailed (by first-class mail or airmail, postage prepaid) to the person to be served, together with two copies of the notice and acknowledgment provided for in subdivision (b) and a return envelope, postage prepaid, addressed to the sender.

**P03** (b) The notice specified in subdivision (a) shall be in substantially the following form:
(Title of court and cause, with action number, to
be inserted by the sender prior to mailing)
NOTICE
To: (Here state the name of the person to be served.)
This summons is served pursuant to Section 415.30 of the California Code of Civil Procedure.

**P04** Failure to complete this form and return it to the sender within 20 days may subject you (or the party on whose behalf you are being served) to liability for the payment of any expenses incurred in serving a summons upon you in any other manner permitted by law.

**P05** If you are served on behalf of a corporation, unincorporated association (including a partnership), or other entity, this form must be signed in the name of such entity by you or by a person authorized to receive service of process on behalf of such entity.

**P06** In all other cases, this form must be signed by you personally or by a person authorized by you to acknowledge receipt of summons.

**P07** Section 415.30 provides that
this summons is deemed served on the date of execution of an acknowledgment of receipt of summons.

**P08** Signature of sender
|
ACKNOWLEDGMENT OF RECEIPT OF SUMMONS
This acknowledges receipt on (insert date) of a copy of the summons and of the complaint at (insert address).

**P09** Date: (Date this
acknowledgement is executed)
|
|
Signature of person acknowledging receipt, with title if
acknowledgment is made on behalf of another person
|

**P10** (c) Service of a summons pursuant to this section is deemed complete on the date a written acknowledgement of receipt of summons is executed, if such acknowledgement thereafter is returned to the sender.

**P11** (d) If the person to whom a copy of the summons and of the complaint are mailed pursuant to this section fails to complete and return the acknowledgement form set forth in subdivision (b) within 20 days from the date of such mailing, the party to whom the summons was mailed shall be liable for reasonable expenses thereafter incurred in serving or attempting to serve the party by another method permitted by this chapter, and, except for good cause shown, the court in which the action is pending, upon motion, with or without notice, shall award the party such expenses whether or not he is otherwise entitled to recover his costs in the action.

**P12** (e) A notice or acknowledgment of receipt in form approved by the Judicial Council is deemed to comply with this section.
-/

/-!
## Choices made where the text is open

- "Within 20 days from the date of such mailing": I count day mailed+20 as within time. Confirm.
- P11 says the form must be completed and returned; I count an acknowledgment as valid only if signed by an acceptable signer (P05/P06). Is a defectively signed acknowledgment still a "completed and returned" form for expense purposes?
- Service is complete on the execution date even if the acknowledgment is returned after the 20 days; I do not cap the return time for completion (P10 sets no limit). Confirm.
- "Thereafter returned": I require the return day to be on or after the execution day.
- P11 "expenses thereafter incurred" is a single yes/no field; I do not check timing against the 20 days.
- P07 says "this summons is deemed served on the date of execution" while P10 says "deemed complete"; I treat them as the same.
- Whether an acknowledgment returned on the same day it was executed counts as "thereafter" returned (P10).
- Whether an acknowledgment executed within 20 days but returned after day 20 (or vice versa) counts as completed and returned within 20 days (P11) when the two days straddle the limit.
-/

/-!
## Points a checker marked as unclear or missing

- an acknowledgment returned within 20 days but signed by an unauthorized person counts as a failure to 'complete' the form, so expenses are possible. That is a fair reading.
- P11 says 'mailed pursuant to this section', and the code reads that as requiring a fully valid mailing (validMailing). That is a fair reading.
-/

namespace CaliforniaLaw.CCP.S415_30

/-- Who signed the acknowledgment of receipt (P05, P06). -/
inductive Signer where
  /-- The person to be served signed. -/
  | personServed
  /-- Someone else signed who is authorized: for an entity, a person authorized to receive service of process for the entity; otherwise a person authorized by the person served to acknowledge receipt. -/
  | authorizedPerson
  /-- Someone without such authority signed. -/
  | unauthorized
  deriving DecidableEq, Repr

/-- Facts about service of summons by mail (CCP 415.30). Days are day numbers on a single running count. -/
structure Case where
  /-- A copy of the summons and a copy of the complaint were mailed to the person to be served (P02). -/
  mailedSummonsAndComplaint : Bool := false
  /-- Mailed by first-class mail or airmail, postage prepaid (P02). -/
  firstClassOrAirmailPrepaid : Bool := false
  /-- Two copies of the notice and acknowledgment were included (P02). -/
  includedTwoNoticeCopies : Bool := false
  /-- A return envelope, postage prepaid, addressed to the sender was included (P02). -/
  includedReturnEnvelope : Bool := false
  /-- The notice and acknowledgment were substantially in the form set out in P03-P09, or in a form approved by the Judicial Council (P03, P12). -/
  noticeInProperForm : Bool := false
  /-- Day the package was mailed (P11). -/
  mailedDay : Nat := 0
  /-- The person to be served is a corporation, unincorporated association (including partnership) or other entity (P05, P06). -/
  personServedIsEntity : Bool := false
  /-- Who signed the acknowledgment (P05, P06). Ignored if no acknowledgment was executed. -/
  signer : Signer := Signer.personServed
  /-- If the person served is an entity: the acknowledgment was signed in the name of the entity (P05). Ignored otherwise. -/
  signedInEntityName : Bool := false
  /-- Day the acknowledgment of receipt was executed, if ever (P10). -/
  ackExecutedDay : Option Nat := none
  /-- Day the executed acknowledgment was returned to the sender, if ever (P10, P11). -/
  ackReturnedDay : Option Nat := none
  /-- Expenses were thereafter incurred in serving or attempting to serve by another permitted method (P11). -/
  expensesIncurredByOtherMethod : Bool := false
  /-- The party who mailed moved the court for those expenses (P11). -/
  motionForExpensesMade : Bool := false
  /-- The court finds good cause for not awarding expenses (P11). -/
  goodCauseShown : Bool := false
  deriving DecidableEq, Repr

-- "A copy of the summons and of the complaint shall be mailed (by first-class mail or
-- airmail, postage prepaid) to the person to be served, together with two copies of the
-- notice and acknowledgment ... and a return envelope, postage prepaid, addressed to the
-- sender." and the notice "shall be in substantially the following form" (or Judicial
-- Council form, P12).
def validMailing (c : Case) : Bool :=
  c.mailedSummonsAndComplaint && c.firstClassOrAirmailPrepaid && c.includedTwoNoticeCopies
    && c.includedReturnEnvelope && c.noticeInProperForm

-- "If you are served on behalf of a corporation, unincorporated association ... or other
-- entity, this form must be signed in the name of such entity by you or by a person
-- authorized to receive service of process ... In all other cases, this form must be signed
-- by you personally or by a person authorized by you to acknowledge receipt."
def validSigner (c : Case) : Bool :=
  if c.personServedIsEntity then
    c.signedInEntityName && c.signer != Signer.unauthorized
  else
    c.signer != Signer.unauthorized

-- An acknowledgment executed and returned (not earlier than executed) by a valid signer.
def validAckReturned (c : Case) : Bool :=
  match c.ackExecutedDay, c.ackReturnedDay with
  | some e, some r => validSigner c && decide (e ≤ r)
  | _, _ => false

-- Same, and returned within 20 days from the date of mailing (day 20 counts as within).
def validAckWithin20 (c : Case) : Bool :=
  match c.ackExecutedDay, c.ackReturnedDay with
  | some e, some r => validSigner c && decide (e ≤ r) && decide (r ≤ c.mailedDay + 20)
  | _, _ => false

-- "Service of a summons pursuant to this section is deemed complete on the date a written
-- acknowledgement of receipt of summons is executed, if such acknowledgement thereafter is
-- returned to the sender."
/-- Day service is deemed complete: the day the acknowledgment was executed, provided the mailing was made under this section (all of P02 and the proper form of P03-P09/P12), the acknowledgment was validly signed (P05, P06) and was thereafter returned to the sender (P10). None otherwise. Does NOT cover other methods of service. -/
def serviceCompleteDay (c : Case) : Option Nat :=
  if validMailing c && validAckReturned c then c.ackExecutedDay else none

-- "If the person ... fails to complete and return the acknowledgement form ... within 20 days
-- from the date of such mailing, [he] shall be liable for reasonable expenses thereafter
-- incurred ..., and, except for good cause shown, the court ..., upon motion ..., shall
-- award the party such expenses"
/-- True if the court must award the mailing party its reasonable expenses of serving by another method (P11): the mailing was made under this section, no valid acknowledgment was returned within 20 days from mailing, expenses were thereafter incurred, a motion was made, and no good cause is shown. Does NOT cover the amount. -/
def expensesAwardable (c : Case) : Bool :=
  validMailing c && !validAckWithin20 c && c.expensesIncurredByOtherMethod
    && c.motionForExpensesMade && !c.goodCauseShown

def goodMail : Case :=
  { mailedSummonsAndComplaint := true, firstClassOrAirmailPrepaid := true,
    includedTwoNoticeCopies := true, includedReturnEnvelope := true,
    noticeInProperForm := true, mailedDay := 10 }

#guard serviceCompleteDay goodMail == none
#guard serviceCompleteDay { goodMail with ackExecutedDay := some 15, ackReturnedDay := some 18 } == some 15
#guard serviceCompleteDay { goodMail with ackExecutedDay := some 15 } == none
#guard serviceCompleteDay { goodMail with ackExecutedDay := some 15, ackReturnedDay := some 18, includedReturnEnvelope := false } == none
#guard serviceCompleteDay { goodMail with ackExecutedDay := some 15, ackReturnedDay := some 18, signer := Signer.unauthorized } == none
#guard serviceCompleteDay { goodMail with ackExecutedDay := some 15, ackReturnedDay := some 18, personServedIsEntity := true } == none
#guard serviceCompleteDay { goodMail with ackExecutedDay := some 15, ackReturnedDay := some 18, personServedIsEntity := true, signedInEntityName := true, signer := Signer.authorizedPerson } == some 15
#guard serviceCompleteDay { goodMail with ackExecutedDay := some 15, ackReturnedDay := some 12 } == none
#guard expensesAwardable { goodMail with expensesIncurredByOtherMethod := true, motionForExpensesMade := true } == true
#guard expensesAwardable { goodMail with expensesIncurredByOtherMethod := true, motionForExpensesMade := true, goodCauseShown := true } == false
#guard expensesAwardable { goodMail with expensesIncurredByOtherMethod := true, motionForExpensesMade := true, ackExecutedDay := some 29, ackReturnedDay := some 30 } == false
#guard expensesAwardable { goodMail with expensesIncurredByOtherMethod := true, motionForExpensesMade := true, ackExecutedDay := some 29, ackReturnedDay := some 31 } == true
#guard expensesAwardable { goodMail with expensesIncurredByOtherMethod := true } == false
#guard expensesAwardable { goodMail with expensesIncurredByOtherMethod := true, motionForExpensesMade := true, noticeInProperForm := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- proper mailing, personal ack, returned (P02 P06 P10): complete on date ack executed
#guard (serviceCompleteDay {mailedSummonsAndComplaint := true, firstClassOrAirmailPrepaid := true, includedTwoNoticeCopies := true, includedReturnEnvelope := true, noticeInProperForm := true, mailedDay := 10, ackExecutedDay := some 15, ackReturnedDay := some 17} == some 15)

-- executed but never returned (P10): must be returned to sender
#guard (serviceCompleteDay {mailedSummonsAndComplaint := true, firstClassOrAirmailPrepaid := true, includedTwoNoticeCopies := true, includedReturnEnvelope := true, noticeInProperForm := true, mailedDay := 10, ackExecutedDay := some 15} == (none : Option Nat))

-- never executed (P10): no acknowledgment
#guard (serviceCompleteDay {mailedSummonsAndComplaint := true, firstClassOrAirmailPrepaid := true, includedTwoNoticeCopies := true, includedReturnEnvelope := true, noticeInProperForm := true, mailedDay := 10} == (none : Option Nat))

-- no return envelope (P02): return envelope required
#guard (serviceCompleteDay {mailedSummonsAndComplaint := true, firstClassOrAirmailPrepaid := true, includedTwoNoticeCopies := true, noticeInProperForm := true, mailedDay := 10, ackExecutedDay := some 15, ackReturnedDay := some 17} == (none : Option Nat))

-- notice not in proper form (P03 P12): form required
#guard (serviceCompleteDay {mailedSummonsAndComplaint := true, firstClassOrAirmailPrepaid := true, includedTwoNoticeCopies := true, includedReturnEnvelope := true, mailedDay := 10, ackExecutedDay := some 15, ackReturnedDay := some 17} == (none : Option Nat))

-- not first class or airmail (P02): first-class or airmail prepaid required
#guard (serviceCompleteDay {mailedSummonsAndComplaint := true, includedTwoNoticeCopies := true, includedReturnEnvelope := true, noticeInProperForm := true, mailedDay := 10, ackExecutedDay := some 15, ackReturnedDay := some 17} == (none : Option Nat))

-- entity, authorized person signs in entity name (P05 P10): valid entity signature
#guard (serviceCompleteDay {mailedSummonsAndComplaint := true, firstClassOrAirmailPrepaid := true, includedTwoNoticeCopies := true, includedReturnEnvelope := true, noticeInProperForm := true, mailedDay := 10, personServedIsEntity := true, signer := Signer.authorizedPerson, signedInEntityName := true, ackExecutedDay := some 15, ackReturnedDay := some 17} == some 15)

-- entity, not signed in entity name (P05): must be signed in name of entity
#guard (serviceCompleteDay {mailedSummonsAndComplaint := true, firstClassOrAirmailPrepaid := true, includedTwoNoticeCopies := true, includedReturnEnvelope := true, noticeInProperForm := true, mailedDay := 10, personServedIsEntity := true, signer := Signer.personServed, signedInEntityName := false, ackExecutedDay := some 15, ackReturnedDay := some 17} == (none : Option Nat))

-- entity, unauthorized signer (P05): signer must be you or authorized person
#guard (serviceCompleteDay {mailedSummonsAndComplaint := true, firstClassOrAirmailPrepaid := true, includedTwoNoticeCopies := true, includedReturnEnvelope := true, noticeInProperForm := true, mailedDay := 10, personServedIsEntity := true, signer := Signer.unauthorized, signedInEntityName := true, ackExecutedDay := some 15, ackReturnedDay := some 17} == (none : Option Nat))

-- individual, unauthorized signer (P06): must be signed personally or by authorized person
#guard (serviceCompleteDay {mailedSummonsAndComplaint := true, firstClassOrAirmailPrepaid := true, includedTwoNoticeCopies := true, includedReturnEnvelope := true, noticeInProperForm := true, mailedDay := 10, signer := Signer.unauthorized, ackExecutedDay := some 15, ackReturnedDay := some 17} == (none : Option Nat))

-- individual, authorized person signs (P06 P10): authorized person may sign
#guard (serviceCompleteDay {mailedSummonsAndComplaint := true, firstClassOrAirmailPrepaid := true, includedTwoNoticeCopies := true, includedReturnEnvelope := true, noticeInProperForm := true, mailedDay := 10, signer := Signer.authorizedPerson, ackExecutedDay := some 15, ackReturnedDay := some 17} == some 15)

-- expenses: never returned (P11): failed to return within 20 days, motion, no good cause
#guard (expensesAwardable {mailedSummonsAndComplaint := true, firstClassOrAirmailPrepaid := true, includedTwoNoticeCopies := true, includedReturnEnvelope := true, noticeInProperForm := true, mailedDay := 10, expensesIncurredByOtherMethod := true, motionForExpensesMade := true} == true)

-- expenses: good cause shown (P11): except for good cause
#guard (expensesAwardable {mailedSummonsAndComplaint := true, firstClassOrAirmailPrepaid := true, includedTwoNoticeCopies := true, includedReturnEnvelope := true, noticeInProperForm := true, mailedDay := 10, expensesIncurredByOtherMethod := true, motionForExpensesMade := true, goodCauseShown := true} == false)

-- expenses: no motion (P11): award upon motion
#guard (expensesAwardable {mailedSummonsAndComplaint := true, firstClassOrAirmailPrepaid := true, includedTwoNoticeCopies := true, includedReturnEnvelope := true, noticeInProperForm := true, mailedDay := 10, expensesIncurredByOtherMethod := true} == false)

-- expenses: none incurred (P11): no expenses to award
#guard (expensesAwardable {mailedSummonsAndComplaint := true, firstClassOrAirmailPrepaid := true, includedTwoNoticeCopies := true, includedReturnEnvelope := true, noticeInProperForm := true, mailedDay := 10, motionForExpensesMade := true} == false)

-- expenses: returned on day 20 (P11): returned within 20 days (30 - 10 = 20)
#guard (expensesAwardable {mailedSummonsAndComplaint := true, firstClassOrAirmailPrepaid := true, includedTwoNoticeCopies := true, includedReturnEnvelope := true, noticeInProperForm := true, mailedDay := 10, ackExecutedDay := some 15, ackReturnedDay := some 30, expensesIncurredByOtherMethod := true, motionForExpensesMade := true} == false)

-- expenses: returned on day 19 (P11): returned within 20 days
#guard (expensesAwardable {mailedSummonsAndComplaint := true, firstClassOrAirmailPrepaid := true, includedTwoNoticeCopies := true, includedReturnEnvelope := true, noticeInProperForm := true, mailedDay := 10, ackExecutedDay := some 15, ackReturnedDay := some 29, expensesIncurredByOtherMethod := true, motionForExpensesMade := true} == false)

-- expenses: returned on day 21 (P11): returned after 20 days (31 - 10 = 21)
#guard (expensesAwardable {mailedSummonsAndComplaint := true, firstClassOrAirmailPrepaid := true, includedTwoNoticeCopies := true, includedReturnEnvelope := true, noticeInProperForm := true, mailedDay := 10, ackExecutedDay := some 15, ackReturnedDay := some 31, expensesIncurredByOtherMethod := true, motionForExpensesMade := true} == true)

-- expenses: unauthorized signer returned in time (P06 P11): form not properly completed
#guard (expensesAwardable {mailedSummonsAndComplaint := true, firstClassOrAirmailPrepaid := true, includedTwoNoticeCopies := true, includedReturnEnvelope := true, noticeInProperForm := true, mailedDay := 10, signer := Signer.unauthorized, ackExecutedDay := some 15, ackReturnedDay := some 17, expensesIncurredByOtherMethod := true, motionForExpensesMade := true} == true)

-- expenses: mailing not under this section (P02 P11): two notice copies missing, so not mailed pursuant to this section
#guard (expensesAwardable {mailedSummonsAndComplaint := true, firstClassOrAirmailPrepaid := true, includedReturnEnvelope := true, noticeInProperForm := true, mailedDay := 10, expensesIncurredByOtherMethod := true, motionForExpensesMade := true} == false)

end CaliforniaLaw.CCP.S415_30
