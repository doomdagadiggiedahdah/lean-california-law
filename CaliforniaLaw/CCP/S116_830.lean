/-!
# Code of Civil Procedure § 116.830

Status: **passed**

## The law

Stats. 1991, Ch. 915, Sec. 30 (SB 771, 1991-92 session). In force from 1992-01-01.

**P01** (a) At the time judgment is rendered, or notice of entry of the judgment is mailed to the parties, the clerk shall deliver or mail to the judgment debtor a form containing questions regarding the nature and location of any assets of the judgment debtor.

**P02** (b) Within 30 days after the clerk has mailed notice of entry of the judgment, unless the judgment has been satisfied, the judgment debtor shall complete the form and cause it to be delivered to the judgment creditor.

**P03** (c) In the event a motion is
made to vacate the judgment or a notice of appeal is filed, a judgment debtor shall complete and deliver the form within 30 days after the clerk has delivered or mailed notice of denial of the motion to vacate, or notice of dismissal of or entry of judgment on the appeal, whichever is applicable.

**P04** (d) In case of the judgment debtor’s willful failure to comply with subdivision (b) or (c), the judgment creditor may request the court to apply the sanctions, including arrest and attorney’s fees, as provided in Section 708.170, on contempt of court.

**P05** (e) The Judicial Council shall approve or adopt the form to be used for the purpose of this section.
-/

/-!
## Choices made where the text is open

- Does P03 (motion or appeal) replace the P02 deadline entirely? I assumed yes: with a motion or appeal the due day is 30 days after the later notice, and none until that notice exists.
- P03 has no "unless the judgment has been satisfied" clause. I applied that exception only in the P02 case, as the header says. A person should confirm.
- Is a form delivered early (before any trigger) valid? I treat any delivery on or before the due day as compliance.
- A form delivered after the due day is treated as a failure to comply (still sanctionable if willful). It is unclear whether late delivery cures the failure.
- "Within 30 days after" is read as the last day being notice day + 30.
- A motion to vacate or appeal could be filed before the P02 deadline runs, but the header has only one set of days; the case with notice of denial and the original notice both present uses the P03 date.
- P01 clerk duty (deliver the form) is not modelled. Also, whether the debtor actually received the form is not a header fact; the failure rule does not depend on it.
- Willfulness is a court question; the header gives it as one yes/no.
- Judgment satisfied while a motion to vacate or appeal is pending: P03 does not repeat P02's "unless the judgment has been satisfied" exception.
- Form delivered late (after the deadline) before the creditor asks for sanctions: whether a past late delivery still counts as a failure to comply that supports a sanctions request.
- Motion to vacate or appeal filed after the P02 deadline had already passed.
-/

/-!
## Points a checker marked as unclear or missing

- P03 does not repeat P02's 'unless the judgment has been satisfied'; the code imposes the P03 duty even when the judgment is satisfied. Either reading is defensible.
- the facts have no date for when the motion to vacate / notice of appeal was made. If a motion were made after the P02 30-day deadline had already passed with a willful failure, the code (motionOrAppeal = true) erases the earlier P02 failure; the facts cannot express that timing.
- P01 (clerk's duty to deliver the form) and P05 (Judicial Council form) are not modeled; they do not change the debtor's due date or sanctions as computed.
-/

namespace CaliforniaLaw.CCP.S116_830

/-- Facts about one small-claims judgment debtor's duty to deliver the asset questionnaire. Days are day numbers on one common calendar. -/
structure Case where
  /-- P01/P02: day the clerk mailed notice of entry of judgment. -/
  noticeMailedDay : Nat := 0
  /-- P02: the judgment has been satisfied. -/
  judgmentSatisfied : Bool := false
  /-- P03: a motion to vacate was made or a notice of appeal was filed. -/
  motionOrAppeal : Bool := false
  /-- P03: day the clerk delivered or mailed notice of denial of the motion, or of dismissal of / entry of judgment on the appeal; `none` if no such notice yet. -/
  postMotionNoticeDay : Option Nat := none
  /-- P02/P03: day the debtor delivered the completed form to the judgment creditor; `none` if never. -/
  formDeliveredDay : Option Nat := none
  /-- P04: the day as of which compliance is judged. -/
  asOfDay : Nat := 0
  /-- P04: the debtor's failure to comply was willful (a court question, one yes/no). -/
  failureWillful : Bool := false
  deriving DecidableEq, Repr

/-- Last day (day number) by which the debtor must deliver the completed form to the creditor under P02/P03: 30 days after the relevant notice.
`none` if no duty (judgment satisfied in the P02 case) or the triggering notice has not yet occurred. Does not cover sanctions. -/
/- P02: "Within 30 days after the clerk has mailed notice of entry of the judgment, unless the judgment has
   been satisfied, the judgment debtor shall complete the form and cause it to be delivered to the
   judgment creditor."
   P03: "In the event a motion is made to vacate the judgment or a notice of appeal is filed, a judgment
   debtor shall complete and deliver the form within 30 days after the clerk has delivered or mailed
   notice of denial of the motion to vacate, or notice of dismissal of or entry of judgment on the
   appeal, whichever is applicable."
   "Unless satisfied" is in P02 only. With a motion or appeal, P03 governs (plainest reading). -/
def formDueDay (c : Case) : Option Nat :=
  if c.motionOrAppeal then
    c.postMotionNoticeDay.map (fun d => d + 30)
  else if c.judgmentSatisfied then
    none
  else
    some (c.noticeMailedDay + 30)

/-- Whether the creditor may ask the court for contempt sanctions (arrest, attorney's fees under Section 708.170) under P04 (true = may request).
Does not say what sanctions are imposed. -/
/- P04: "In case of the judgment debtor's willful failure to comply with subdivision (b) or (c), the
   judgment creditor may request the court to apply the sanctions, including arrest and attorney's fees,
   as provided in Section 708.170, on contempt of court."
   Failure = a due day exists, it has passed as of asOfDay, and the form was not delivered by it. -/
def mayRequestSanctions (c : Case) : Bool :=
  c.failureWillful &&
    (match formDueDay c with
     | none => false
     | some d =>
       Nat.blt d c.asOfDay &&
         !(match c.formDeliveredDay with
           | some x => Nat.ble x d
           | none => false))

#guard formDueDay { noticeMailedDay := 10 } == some 40
#guard formDueDay { noticeMailedDay := 10, judgmentSatisfied := true } == none
#guard formDueDay { noticeMailedDay := 10, motionOrAppeal := true } == none
#guard formDueDay { noticeMailedDay := 10, motionOrAppeal := true, postMotionNoticeDay := some 100 } == some 130
#guard formDueDay { noticeMailedDay := 10, motionOrAppeal := true, judgmentSatisfied := true, postMotionNoticeDay := some 100 } == some 130
#guard mayRequestSanctions { noticeMailedDay := 10, asOfDay := 41, failureWillful := true } == true
#guard mayRequestSanctions { noticeMailedDay := 10, asOfDay := 40, failureWillful := true } == false
#guard mayRequestSanctions { noticeMailedDay := 10, asOfDay := 41, failureWillful := false } == false
#guard mayRequestSanctions { noticeMailedDay := 10, asOfDay := 50, failureWillful := true, formDeliveredDay := some 40 } == false
#guard mayRequestSanctions { noticeMailedDay := 10, asOfDay := 50, failureWillful := true, formDeliveredDay := some 41 } == true
#guard mayRequestSanctions { noticeMailedDay := 10, asOfDay := 50, failureWillful := true, judgmentSatisfied := true } == false
#guard mayRequestSanctions { noticeMailedDay := 10, asOfDay := 200, failureWillful := true, motionOrAppeal := true } == false
#guard mayRequestSanctions { noticeMailedDay := 10, asOfDay := 131, failureWillful := true, motionOrAppeal := true, postMotionNoticeDay := some 100 } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- due 30 days after notice (P02): within 30 days after clerk mailed notice of entry
#guard (formDueDay {noticeMailedDay := 100} == some 130)

-- due from day 0 (P02): 30 days after notice
#guard (formDueDay {noticeMailedDay := 0} == some 30)

-- satisfied judgment no duty (P02): unless the judgment has been satisfied
#guard (formDueDay {noticeMailedDay := 100, judgmentSatisfied := true} == (none : Option Nat))

-- motion with denial notice (P03): 30 days after notice of denial/dismissal/entry
#guard (formDueDay {noticeMailedDay := 100, motionOrAppeal := true, postMotionNoticeDay := some 200} == some 230)

-- motion not yet resolved (P03): triggering notice not yet given
#guard (formDueDay {noticeMailedDay := 100, motionOrAppeal := true} == (none : Option Nat))

-- sanctions day after due (P02 P04): willful failure, form not delivered by day 130
#guard (mayRequestSanctions {noticeMailedDay := 100, asOfDay := 131, failureWillful := true} == true)

-- no sanctions on due day (P02 P04): debtor still has through day 130
#guard (mayRequestSanctions {noticeMailedDay := 100, asOfDay := 130, failureWillful := true} == false)

-- no sanctions day before due (P02 P04): time has not run
#guard (mayRequestSanctions {noticeMailedDay := 100, asOfDay := 129, failureWillful := true} == false)

-- not willful (P04): sanctions require willful failure
#guard (mayRequestSanctions {noticeMailedDay := 100, asOfDay := 131, failureWillful := false} == false)

-- delivered on due day (P02 P04): delivered within 30 days
#guard (mayRequestSanctions {noticeMailedDay := 100, formDeliveredDay := some 130, asOfDay := 200, failureWillful := true} == false)

-- delivered before due day (P02 P04): complied
#guard (mayRequestSanctions {noticeMailedDay := 100, formDeliveredDay := some 120, asOfDay := 200, failureWillful := true} == false)

-- satisfied judgment no sanctions (P02 P04): no duty once judgment satisfied
#guard (mayRequestSanctions {noticeMailedDay := 100, judgmentSatisfied := true, asOfDay := 200, failureWillful := true} == false)

-- appeal day after due (P03 P04): deadline 230 passed without delivery
#guard (mayRequestSanctions {noticeMailedDay := 100, motionOrAppeal := true, postMotionNoticeDay := some 200, asOfDay := 231, failureWillful := true} == true)

-- appeal on due day (P03 P04): deadline is day 230
#guard (mayRequestSanctions {noticeMailedDay := 100, motionOrAppeal := true, postMotionNoticeDay := some 200, asOfDay := 230, failureWillful := true} == false)

-- appeal, past P02 deadline only (P03 P04): with motion or appeal, deadline runs from P03 notice
#guard (mayRequestSanctions {noticeMailedDay := 100, motionOrAppeal := true, postMotionNoticeDay := some 200, asOfDay := 150, failureWillful := true} == false)

-- appeal pending no notice (P03 P04): P03 deadline not yet triggered
#guard (mayRequestSanctions {noticeMailedDay := 100, motionOrAppeal := true, asOfDay := 500, failureWillful := true} == false)

-- appeal delivered in time (P03 P04): delivered within 30 days of P03 notice
#guard (mayRequestSanctions {noticeMailedDay := 100, motionOrAppeal := true, postMotionNoticeDay := some 200, formDeliveredDay := some 210, asOfDay := 300, failureWillful := true} == false)

end CaliforniaLaw.CCP.S116_830
