/-!
# Code of Civil Procedure § 435

Status: **passed**

## The law

Stats. 1993, Ch. 456, Sec. 3.5 (AB 58, 1993-94 session). In force from 1994-01-01.

**P01** (a) As used in this section:

**P02** (1) The term “complaint” includes a cross-complaint.

**P03** (2) The term “pleading” means a demurrer, answer, complaint, or cross-complaint.

**P04** (b) (1) Any party, within the time allowed to respond to a pleading may serve and file a notice of motion to strike the whole or any part thereof, but this time
limitation shall not apply to motions specified in subdivision (e).

**P05** (2) A notice of motion to strike the answer or the complaint, or a portion thereof, shall specify a hearing date set in accordance with Section 1005.

**P06** (3) A notice of motion to strike a demurrer, or a portion thereof, shall set the hearing thereon concurrently with the hearing on the demurrer.

**P07** (c) If a party serves and files a notice of motion to strike without demurring to the complaint, the time to answer is extended and no default may be entered against that defendant, except as provided in Sections 585 and 586.

**P08** (d) The filing of a notice of motion to strike an answer or complaint, or portion thereof, shall not extend the time within which to demur.

**P09** (e) A motion to strike, as specified in this section, may be made as part of a motion pursuant to subparagraph (A) of paragraph (1) of subdivision (i) of Section 438.
-/

/-!
## Choices made where the text is open

- Is the last day of the response period inside "within the time allowed"? Assumed yes.
- A motion to strike aimed at something that is not a pleading is treated as not timely (0); the section does not say.
- P07 (time to answer extended, no default except under Sections 585 and 586) is not modelled: the header has no function for it. Header seems to lack a time-to-answer output.
- Whether the P09 exemption also requires a valid Section 438 motion is left to the asker's flag.
- A motion to strike something that is not a pleading (`targetIsPleading := false`): the section does not say whether such a motion is "untimely" or simply outside the section.
- `lastDayToDemur` when the motion targets a demurrer rather than an answer or complaint (P08 speaks only of answers and complaints).
-/

/-!
## Points a checker marked as unclear or missing

- P04 'within the time allowed' is read as including the last day (filedDay <= deadline).
- lastDayToDemur never extends the time to demur, for any target. P08 speaks only of motions to strike an answer or complaint, but the section gives no extension for any other case either, so the result is consistent with the text.
- P05/P06 hearing-date rules and P07 (time to answer extended / no default except under 585 and 586) are not modeled; filedWithoutDemurring and targetIsAnswerOrComplaint are never used.
-/

namespace CaliforniaLaw.CCP.S435

/-- Facts about one motion to strike under Section 435. Time in days counted from one
common day 0 chosen by the asker. -/
structure Case where
  /-- The pleading targeted is a demurrer, answer, complaint or cross-complaint (P02, P03). -/
  targetIsPleading : Bool := true
  /-- Day on which the notice of motion to strike was served and filed (P04). -/
  motionFiledDay : Nat := 0
  /-- Last day of the time allowed to respond to the pleading (P04). Set by other law. -/
  responseDeadlineDay : Nat := 0
  /-- The motion is made as part of a motion under Section 438(i)(1)(A) (P09), to which the
  response-time limit does not apply. -/
  madeWithSection438Motion : Bool := false
  /-- The moving party filed the motion to strike without demurring to the complaint (P07). -/
  filedWithoutDemurring : Bool := false
  /-- The motion is aimed at an answer or complaint (not a demurrer) (P05, P06, P08). -/
  targetIsAnswerOrComplaint : Bool := true
  /-- Day the original deadline to demur falls (P08). -/
  demurDeadlineDay : Nat := 0
  deriving DecidableEq, Repr

/-- Answer 1 if the motion to strike is timely (filed within the time allowed to respond to
the pleading, or exempt under P09), else 0 (P04). Does NOT cover hearing-date rules (P05,
P06) or the meet-and-confer rules of Section 435.5. -/
/- "(b)(1) Any party, within the time allowed to respond to a pleading may serve and file a
notice of motion to strike the whole or any part thereof, but this time limitation shall not
apply to motions specified in subdivision (e)." "(e) A motion to strike ... may be made as part
of a motion pursuant to subparagraph (A) of paragraph (1) of subdivision (i) of Section 438."
"(a)(2) The term 'pleading' means a demurrer, answer, complaint, or cross-complaint."
The last day of the response time is counted as inside the time. A target that is not a
pleading gets 0 (assumption). -/
def motionTimely (c : Case) : Nat :=
  if c.targetIsPleading && (c.madeWithSection438Motion || Nat.ble c.motionFiledDay c.responseDeadlineDay)
  then 1 else 0

/-- The last day to demur after the motion is filed. Filing a motion to strike an answer or
complaint does not extend the time to demur (P08); returns `demurDeadlineDay` unchanged.
Does NOT cover the time to answer (P07). -/
/- "(d) The filing of a notice of motion to strike an answer or complaint, or portion thereof,
shall not extend the time within which to demur." -/
def lastDayToDemur (c : Case) : Nat :=
  c.demurDeadlineDay

#guard motionTimely { motionFiledDay := 10, responseDeadlineDay := 10 } == 1
#guard motionTimely { motionFiledDay := 11, responseDeadlineDay := 10 } == 0
#guard motionTimely { motionFiledDay := 9, responseDeadlineDay := 10 } == 1
#guard motionTimely { motionFiledDay := 50, responseDeadlineDay := 10, madeWithSection438Motion := true } == 1
#guard motionTimely { targetIsPleading := false, motionFiledDay := 1, responseDeadlineDay := 10 } == 0
#guard motionTimely { motionFiledDay := 0, responseDeadlineDay := 0 } == 1
#guard lastDayToDemur { demurDeadlineDay := 30, motionFiledDay := 5 } == 30
#guard lastDayToDemur { demurDeadlineDay := 30, filedWithoutDemurring := true } == 30
#guard lastDayToDemur { demurDeadlineDay := 0 } == 0
#guard lastDayToDemur { demurDeadlineDay := 30, targetIsAnswerOrComplaint := false } == 30

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- filed on last day (P04): within the time allowed to respond
#guard (motionTimely {motionFiledDay := 10, responseDeadlineDay := 10} == 1)

-- filed one day before deadline (P04): within time
#guard (motionTimely {motionFiledDay := 9, responseDeadlineDay := 10} == 1)

-- filed one day late (P04): outside time allowed
#guard (motionTimely {motionFiledDay := 11, responseDeadlineDay := 10} == 0)

-- late but with 438 motion (P04 P09): time limit does not apply to (e) motions
#guard (motionTimely {motionFiledDay := 11, responseDeadlineDay := 10, madeWithSection438Motion := true} == 1)

-- very late with 438 motion (P04 P09): no time limit
#guard (motionTimely {motionFiledDay := 50, responseDeadlineDay := 10, madeWithSection438Motion := true} == 1)

-- day zero (P04): filed on the last day
#guard (motionTimely {motionFiledDay := 0, responseDeadlineDay := 0} == 1)

-- late, filed without demurring (P04 P07): P07 extends time to answer, not time to move to strike
#guard (motionTimely {motionFiledDay := 11, responseDeadlineDay := 10, filedWithoutDemurring := true} == 0)

-- strike a demurrer, timely (P03 P04): a demurrer is a pleading
#guard (motionTimely {motionFiledDay := 5, responseDeadlineDay := 10, targetIsAnswerOrComplaint := false} == 1)

-- strike a demurrer, late (P03 P04): outside time
#guard (motionTimely {motionFiledDay := 12, responseDeadlineDay := 10, targetIsAnswerOrComplaint := false} == 0)

-- demur deadline unchanged (P08): motion does not extend time to demur
#guard (lastDayToDemur {demurDeadlineDay := 20, motionFiledDay := 15} == 20)

-- demur deadline unchanged, no demurrer filed (P07 P08): P07 extends only time to answer
#guard (lastDayToDemur {demurDeadlineDay := 20, motionFiledDay := 15, filedWithoutDemurring := true} == 20)

-- demur deadline unchanged with 438 motion (P08 P09): no extension
#guard (lastDayToDemur {demurDeadlineDay := 20, motionFiledDay := 25, madeWithSection438Motion := true} == 20)

-- demur deadline, motion filed after it (P08): no extension
#guard (lastDayToDemur {demurDeadlineDay := 7, motionFiledDay := 9, responseDeadlineDay := 10} == 7)

end CaliforniaLaw.CCP.S435
