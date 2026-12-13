/-!
# Labor Code § 2810.7

Status: **passed**

## The law

Stats. 2019, Ch. 195, Sec. 1 (AB 1554, 2019-20 session). In force from 2020-01-01.

**P01** (a) An employer shall notify an employee who participates in a flexible spending account, including, but not limited to, a dependent care flexible spending account, a health flexible spending account, or adoption assistance flexible spending account, of any deadline to withdraw funds before the end of the plan year.

**P02** Notice shall be by two
different forms, one of which may be electronic.

**P03** (b) Notices made pursuant to subdivision (a) may include, but are not limited to the following:

**P04** (1) Electronic mail communication.

**P05** (2) Telephone communication.

**P06** (3) Text message notification.

**P07** (4) Postal mail notification.

**P08** (5) In-person notification.
-/

/-!
## Choices made where the text is open

- Is a telephone call an "electronic" form? The model says no (so phone plus email is compliant). A person should decide.
- "One of which may be electronic" is read as at most one of the two forms is electronic. It could also mean only that electronic is allowed for one of them, which is the same result; a person should confirm no form may be a second electronic one.
- "Different forms" is read as different NoticeForm values. Two separate "other electronic" notices count as one form. A person should decide.
- The section gives no deadline or timing for the notice ("any deadline ... before the end of the plan year"); timing is not modelled.
- The header has no fact for whether the notice actually reached the employee or was about the correct deadline; only the list of forms is checked.
- Whether telephone communication or text message counts as an "electronic" form.
- A list with two electronic forms plus one non-electronic form (e.g. email, other electronic, postal): whether giving an extra electronic notice spoils compliance.
-/

/-!
## Points a checker marked as unclear or missing

- P02 'one of which may be electronic' is read as allowing at most one electronic form, so at least one distinct form must be non-electronic. Email plus text therefore fails. That is a fair reading. The other reading, where 'may' only permits electronic forms and does not cap them, would allow two electronic forms.
- Telephone (P05) is treated as not electronic. The section does not say either way.
- otherElectronic and otherNonElectronic are single constructors. Two genuinely different unlisted forms, such as courier delivery and a posted notice, collapse into one and are counted as a single form. Since P03 says the list is 'not limited to' its items, such a notice could comply but the code says it does not.
- Timing ('before the end of the plan year') is not modeled.
-/

namespace CaliforniaLaw.LAB.S2810_7

/-- Form of notice (P03-P08). -/
inductive NoticeForm where
  | email
  | phone
  | textMessage
  | postalMail
  | inPerson
  | otherElectronic
  | otherNonElectronic
  deriving DecidableEq, Repr

structure Case where
  /-- The employee participates in a flexible spending account (dependent care, health, adoption assistance, or other) (P01). -/
  participatesInFSA : Bool := true
  /-- The plan has a deadline to withdraw funds before the end of the plan year (P01). -/
  hasWithdrawalDeadline : Bool := true
  /-- Forms of notice the employer actually gave the employee about the deadline (P01, P02). -/
  noticesGiven : List NoticeForm := []
  deriving DecidableEq, Repr

/-- Whether a notice form is electronic. Email, text message and other electronic forms are electronic.
Telephone is treated as NOT electronic (the section does not say; see the open points above). -/
-- (b)(1) "Electronic mail communication", (3) "Text message notification" are electronic.
def isElectronic (f : NoticeForm) : Bool :=
  match f with
  | NoticeForm.email => true
  | NoticeForm.textMessage => true
  | NoticeForm.otherElectronic => true
  | _ => false

/-- The distinct forms in a list, in first-seen order. -/
def distinctForms (l : List NoticeForm) : List NoticeForm :=
  l.foldl (fun acc x => if acc.any (fun y => decide (y = x)) then acc else acc ++ [x]) []

/-- Number of different notice forms the employer must use for this employee (0 if no notice duty). Does NOT cover penalties or timing. -/
-- "An employer shall notify an employee who participates in a flexible spending account ...
-- of any deadline to withdraw funds before the end of the plan year. Notice shall be by two
-- different forms, one of which may be electronic."
def requiredNoticeForms (c : Case) : Nat :=
  if c.participatesInFSA && c.hasWithdrawalDeadline then 2 else 0

/-- True if the employer met the notice requirement: two different forms of notice, at most one of which is electronic (or no notice duty applies). Does NOT cover timing. -/
-- "Notice shall be by two different forms, one of which may be electronic." Read as: at least
-- two different forms were used, and some pair of them has at most one electronic form,
-- which holds exactly when at least one distinct form is non-electronic.
def noticeCompliant (c : Case) : Bool :=
  if requiredNoticeForms c = 0 then true
  else
    let d := distinctForms c.noticesGiven
    decide (d.length ≥ 2) && d.any (fun f => !isElectronic f)

#guard requiredNoticeForms ({} : Case) = 2
#guard requiredNoticeForms ({ participatesInFSA := false } : Case) = 0
#guard requiredNoticeForms ({ hasWithdrawalDeadline := false } : Case) = 0
#guard noticeCompliant ({ participatesInFSA := false } : Case)
#guard noticeCompliant ({ noticesGiven := [NoticeForm.email, NoticeForm.postalMail] } : Case)
#guard !noticeCompliant ({ noticesGiven := [NoticeForm.email, NoticeForm.textMessage] } : Case)
#guard !noticeCompliant ({ noticesGiven := [NoticeForm.email, NoticeForm.email] } : Case)
#guard !noticeCompliant ({ noticesGiven := [NoticeForm.postalMail] } : Case)
#guard !noticeCompliant ({} : Case)
#guard noticeCompliant ({ noticesGiven := [NoticeForm.postalMail, NoticeForm.inPerson] } : Case)
#guard noticeCompliant ({ noticesGiven := [NoticeForm.email, NoticeForm.textMessage, NoticeForm.inPerson] } : Case)
#guard !noticeCompliant ({ noticesGiven := [NoticeForm.otherElectronic, NoticeForm.email] } : Case)
#guard noticeCompliant ({ noticesGiven := [NoticeForm.phone, NoticeForm.email] } : Case)

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- duty applies: two forms (P01 P02): participant with a deadline needs two forms
#guard (requiredNoticeForms {} == 2)

-- not a participant (P01): no duty
#guard (requiredNoticeForms {participatesInFSA := false} == 0)

-- no deadline (P01): notice is of any deadline
#guard (requiredNoticeForms {hasWithdrawalDeadline := false} == 0)

-- no notice given (P01 P02): zero forms
#guard (noticeCompliant {} == false)

-- email only (P02): one form, needs two
#guard (noticeCompliant {noticesGiven := [NoticeForm.email]} == false)

-- email and postal (P02 P04 P07): two different forms, one electronic
#guard (noticeCompliant {noticesGiven := [NoticeForm.email, NoticeForm.postalMail]} == true)

-- postal and in person (P02 P07 P08): two different non-electronic forms
#guard (noticeCompliant {noticesGiven := [NoticeForm.postalMail, NoticeForm.inPerson]} == true)

-- email twice (P02): forms must be different
#guard (noticeCompliant {noticesGiven := [NoticeForm.email, NoticeForm.email]} == false)

-- postal twice (P02): forms must be different
#guard (noticeCompliant {noticesGiven := [NoticeForm.postalMail, NoticeForm.postalMail]} == false)

-- two electronic (P02): only one may be electronic
#guard (noticeCompliant {noticesGiven := [NoticeForm.email, NoticeForm.otherElectronic]} == false)

-- three forms (P02): at least two different, one electronic
#guard (noticeCompliant {noticesGiven := [NoticeForm.email, NoticeForm.postalMail, NoticeForm.inPerson]} == true)

-- email twice plus postal (P02): two different forms present
#guard (noticeCompliant {noticesGiven := [NoticeForm.email, NoticeForm.email, NoticeForm.postalMail]} == true)

-- other non-electronic and in person (P02 P03): list is not exhaustive
#guard (noticeCompliant {noticesGiven := [NoticeForm.otherNonElectronic, NoticeForm.inPerson]} == true)

-- non participant no notice (P01): no duty
#guard (noticeCompliant {participatesInFSA := false} == true)

-- no deadline no notice (P01): no duty
#guard (noticeCompliant {hasWithdrawalDeadline := false} == true)

end CaliforniaLaw.LAB.S2810_7
