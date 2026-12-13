/-!
# Civil Code § 1784

Status: **passed**

## The law

Stats. 1970, Ch. 1550. In force from between 1970-01-01 and 1972-01-01 (exact day not in files).

**P01** No award of damages may be given in any action based on a method, act, or practice declared to be unlawful by Section 1770 if the person alleged to have employed or committed such method, act, or practice (a) proves that such violation was not intentional and resulted from a bona fide error notwithstanding the use of reasonable procedures adopted to avoid any such error and (b) makes an appropriate correction, repair or replacement or other remedy of the goods and services according to the provisions of subdivisions (b) and (c) of Section 1782.
-/

/-!
## Choices made where the text is open

- Does the defendant have to prove the "reasonable procedures" element, or only the lack of intent and bona fide error? I treated all of (a) as required and proved by the defendant.
- Are "not intentional" and "bona fide error" two separate elements or one? I required both.
-/

namespace CaliforniaLaw.CIV.S1784

/-- Facts about one action under the Consumers Legal Remedies Act, for the bar on damages (P01). -/
structure Case where
  /-- The action is based on a method, act, or practice declared unlawful by Section 1770 (P01). -/
  basedOnSection1770Practice : Bool := false
  /-- The person alleged to have committed the practice proves the violation was not intentional (P01(a)). -/
  provesNotIntentional : Bool := false
  /-- The person proves the violation resulted from a bona fide error (P01(a)). -/
  provesBonaFideError : Bool := false
  /-- The person used reasonable procedures adopted to avoid any such error (P01(a)). -/
  usedReasonableProcedures : Bool := false
  /-- The person made an appropriate correction, repair, replacement or other remedy of the goods and services according to Section 1782(b) and (c) (P01(b)). -/
  madeAppropriateRemedy : Bool := false
  deriving DecidableEq, Repr

/-- True if the court may NOT give any award of damages in this action under P01. False means this section does not bar damages. It does not cover other relief (injunction, restitution) or whether the practice was in fact unlawful. -/
-- "No award of damages may be given in any action based on a method, act, or practice declared to
-- be unlawful by Section 1770 if the person alleged to have employed or committed such method,
-- act, or practice (a) proves that such violation was not intentional and resulted from a bona
-- fide error notwithstanding the use of reasonable procedures adopted to avoid any such error and
-- (b) makes an appropriate correction, repair or replacement or other remedy ..."
-- Both (a) and (b) are required ("and"); within (a) every element is required.
def damagesBarred (c : Case) : Bool :=
  c.basedOnSection1770Practice && c.provesNotIntentional && c.provesBonaFideError
    && c.usedReasonableProcedures && c.madeAppropriateRemedy

#guard damagesBarred { basedOnSection1770Practice := true, provesNotIntentional := true, provesBonaFideError := true, usedReasonableProcedures := true, madeAppropriateRemedy := true } = true
#guard damagesBarred { provesNotIntentional := true, provesBonaFideError := true, usedReasonableProcedures := true, madeAppropriateRemedy := true } = false
#guard damagesBarred { basedOnSection1770Practice := true, provesBonaFideError := true, usedReasonableProcedures := true, madeAppropriateRemedy := true } = false
#guard damagesBarred { basedOnSection1770Practice := true, provesNotIntentional := true, usedReasonableProcedures := true, madeAppropriateRemedy := true } = false
#guard damagesBarred { basedOnSection1770Practice := true, provesNotIntentional := true, provesBonaFideError := true, madeAppropriateRemedy := true } = false
#guard damagesBarred { basedOnSection1770Practice := true, provesNotIntentional := true, provesBonaFideError := true, usedReasonableProcedures := true } = false
#guard damagesBarred {} = false
#guard damagesBarred { madeAppropriateRemedy := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all elements proved (P01): (a) and (b) both satisfied
#guard (damagesBarred {basedOnSection1770Practice := true, provesNotIntentional := true, provesBonaFideError := true, usedReasonableProcedures := true, madeAppropriateRemedy := true} == true)

-- not a 1770 action (P01): bar only applies to actions based on 1770
#guard (damagesBarred {basedOnSection1770Practice := false, provesNotIntentional := true, provesBonaFideError := true, usedReasonableProcedures := true, madeAppropriateRemedy := true} == false)

-- intentional (P01): must prove not intentional
#guard (damagesBarred {basedOnSection1770Practice := true, provesNotIntentional := false, provesBonaFideError := true, usedReasonableProcedures := true, madeAppropriateRemedy := true} == false)

-- no bona fide error (P01): must result from bona fide error
#guard (damagesBarred {basedOnSection1770Practice := true, provesNotIntentional := true, provesBonaFideError := false, usedReasonableProcedures := true, madeAppropriateRemedy := true} == false)

-- no reasonable procedures (P01): error must occur notwithstanding use of reasonable procedures
#guard (damagesBarred {basedOnSection1770Practice := true, provesNotIntentional := true, provesBonaFideError := true, usedReasonableProcedures := false, madeAppropriateRemedy := true} == false)

-- no remedy (P01): (b) requires appropriate correction
#guard (damagesBarred {basedOnSection1770Practice := true, provesNotIntentional := true, provesBonaFideError := true, usedReasonableProcedures := true, madeAppropriateRemedy := false} == false)

-- all false (P01): nothing proved
#guard (damagesBarred {} == false)

-- 1770 only (P01): no defense elements
#guard (damagesBarred {basedOnSection1770Practice := true} == false)

-- (a) only, no remedy (P01): (a) and (b) are both required
#guard (damagesBarred {basedOnSection1770Practice := true, provesNotIntentional := true, provesBonaFideError := true, usedReasonableProcedures := true} == false)

-- remedy only (P01): (b) alone insufficient
#guard (damagesBarred {basedOnSection1770Practice := true, madeAppropriateRemedy := true} == false)

-- not intentional and remedy, no error proof (P01): bona fide error and procedures missing
#guard (damagesBarred {basedOnSection1770Practice := true, provesNotIntentional := true, madeAppropriateRemedy := true} == false)

-- all defense elements, not 1770 (P01): section limited to 1770 actions
#guard (damagesBarred {provesNotIntentional := true, provesBonaFideError := true, usedReasonableProcedures := true, madeAppropriateRemedy := true} == false)

end CaliforniaLaw.CIV.S1784
