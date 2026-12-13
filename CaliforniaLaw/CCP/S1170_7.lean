/-!
# Code of Civil Procedure § 1170.7

Status: **passed**

## The law

Stats. 1982, Ch. 1620, Sec. 3. In force from between 1982-01-01 and 1984-01-01 (exact day not in files).

**P01** A motion for summary judgment may be made at any time after the answer is filed upon giving five days notice.

**P02** Summary judgment shall be granted or denied on the same basis as a motion under Section 437c.
-/

/-!
## Choices made where the text is open

- "Five days notice" does not say whether these are calendar days or court days, or how service method affects the count. I used the header's whole-days count, at least 5.
- "At any time after the answer is filed" could allow the motion on the same day as the answer. I took only "answer filed" as the condition.
-/

/-!
## Points a checker marked as unclear or missing

- 'five days notice' is read as at least five days. That is the natural reading.
- P02 (granting or denying on the Section 437c basis) depends on an outside section and is not modeled.
-/

namespace CaliforniaLaw.CCP.S1170_7

/-- Facts about a motion for summary judgment (CCP 1170.7). -/
structure Case where
  /-- The answer has been filed in the action (P01). -/
  answerFiled : Bool := false
  /-- Whole days of notice given to the other side of the motion (P01). -/
  noticeDays : Nat := 0
  deriving DecidableEq, Repr

/-- Whether the motion for summary judgment may be made now: true if the answer has been filed and at least five days notice is given (P01).
Does NOT cover whether the motion is granted or denied (that follows Section 437c, P02). -/
/- "A motion for summary judgment may be made at any time after the answer is filed upon
   giving five days notice."
   Plainest reading: answer filed and at least five days notice. -/
def motion_may_be_made (c : Case) : Bool :=
  c.answerFiled && decide (5 ≤ c.noticeDays)

#guard motion_may_be_made { answerFiled := true, noticeDays := 5 } == true
#guard motion_may_be_made { answerFiled := true, noticeDays := 4 } == false
#guard motion_may_be_made { answerFiled := true, noticeDays := 6 } == true
#guard motion_may_be_made { answerFiled := true, noticeDays := 0 } == false
#guard motion_may_be_made { answerFiled := false, noticeDays := 5 } == false
#guard motion_may_be_made { answerFiled := false, noticeDays := 100 } == false
#guard motion_may_be_made { } == false
#guard motion_may_be_made { answerFiled := true, noticeDays := 30 } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- answer filed, 5 days (P01): exactly five days notice
#guard (motion_may_be_made {answerFiled := true, noticeDays := 5} == true)

-- answer filed, 4 days (P01): less than five days
#guard (motion_may_be_made {answerFiled := true, noticeDays := 4} == false)

-- answer filed, 6 days (P01): more than five days
#guard (motion_may_be_made {answerFiled := true, noticeDays := 6} == true)

-- answer filed, 0 days (P01): no notice
#guard (motion_may_be_made {answerFiled := true, noticeDays := 0} == false)

-- answer filed, 1 day (P01): too little notice
#guard (motion_may_be_made {answerFiled := true, noticeDays := 1} == false)

-- answer filed, 30 days (P01): ample notice
#guard (motion_may_be_made {answerFiled := true, noticeDays := 30} == true)

-- no answer, 5 days (P01): only after answer is filed
#guard (motion_may_be_made {answerFiled := false, noticeDays := 5} == false)

-- no answer, 6 days (P01): only after answer is filed
#guard (motion_may_be_made {answerFiled := false, noticeDays := 6} == false)

-- no answer, 4 days (P01): both missing
#guard (motion_may_be_made {answerFiled := false, noticeDays := 4} == false)

-- no answer, 100 days (P01): only after answer is filed
#guard (motion_may_be_made {answerFiled := false, noticeDays := 100} == false)

-- defaults (P01): nothing filed, no notice
#guard (motion_may_be_made {} == false)

-- answer filed, 3 days (P01): less than five
#guard (motion_may_be_made {answerFiled := true, noticeDays := 3} == false)

end CaliforniaLaw.CCP.S1170_7
