/-!
# Vehicle Code § 23593

Status: **passed**

## The law

Stats. 2005, Ch. 279, Sec. 24 (SB 1107, 2005-06 session). In force from 2006-01-01.

**P01** (a) The court shall advise a person convicted of a violation of Section 23103, as specified in Section 23103.5, or a violation of Section 23152 or 23153, as follows:
“You are hereby advised that being under the influence of alcohol or drugs, or both, impairs your ability to safely operate a motor vehicle.

**P02** Therefore, it is extremely dangerous to human life to drive while under the influence of alcohol or drugs, or both.

**P03** If you continue to drive while under the influence of alcohol
or drugs, or both, and, as a result of that driving, someone is killed, you can be charged with murder.”

**P04** (b) The advisory statement may be included in a plea form, if used, or the fact that the advice was given may be specified on the record.

**P05** (c) The court shall include on the abstract of the conviction or violation submitted to the department under Section 1803 or 1816, the fact that the person has been advised as required under subdivision (a).
-/

/-!
## Choices made where the text is open

- P05: the abstract duty applies "submitted to the department under Section 1803 or 1816". I read it as arising only when an advisory was required and an abstract is submitted; it does not depend on whether the advice was actually given.
- P01 "a violation of Section 23103, as specified in Section 23103.5": I read the qualifier as limiting 23103 convictions to those under 23103.5; the phrase could also be read to attach to all three offenses, but 23152 and 23153 are not mentioned in 23103.5, so I did not.
-/

/-!
## Points a checker marked as unclear or missing

- the model cannot express the three-part content of the advisement (P01-P03), or the permissive delivery and recording options in P04.
-/

namespace CaliforniaLaw.VEH.S23593

/-- What the person was convicted of. -/
inductive Conviction where
  /-- P01: a violation of Vehicle Code 23103 as specified in Section 23103.5. -/
  | section23103As23103_5
  /-- P01: a violation of Vehicle Code 23103 that is not one specified in Section 23103.5. -/
  | section23103Other
  /-- P01: a violation of Section 23152. -/
  | section23152
  /-- P01: a violation of Section 23153. -/
  | section23153
  /-- Any other offense. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about one conviction (VEH 23593). -/
structure Case where
  /-- P01: the offense of conviction. -/
  conviction : Conviction := Conviction.other
  /-- P01, P04: the court gave the advisory statement (in the plea form or orally with the fact of advice on the record). -/
  advisoryGiven : Bool := false
  /-- P05: an abstract of the conviction is submitted to the department under Section 1803 or 1816. -/
  abstractSubmittedToDepartment : Bool := false
  deriving DecidableEq, Repr

/-- 1 if the court must advise the person with the statement in (a) (P01): the conviction is 23103 as specified in 23103.5, 23152, or 23153; 0 otherwise. Does not cover the form of advice (P04) or the wording. -/
/- "The court shall advise a person convicted of a violation of Section 23103, as specified in
Section 23103.5, or a violation of Section 23152 or 23153" -/
def advisoryRequired (c : Case) : Nat :=
  match c.conviction with
  | Conviction.section23103As23103_5 => 1
  | Conviction.section23152 => 1
  | Conviction.section23153 => 1
  | Conviction.section23103Other => 0
  | Conviction.other => 0

/-- 1 if the court must include on the abstract the fact that the person has been advised (P05): advisory is required (see advisoryRequired) and an abstract is submitted to the department; 0 otherwise. Does not cover whether the advice was in fact given. -/
/- "The court shall include on the abstract of the conviction or violation submitted to the department
under Section 1803 or 1816, the fact that the person has been advised as required under subdivision (a)." -/
def abstractMustRecordAdvice (c : Case) : Nat :=
  if advisoryRequired c = 1 && c.abstractSubmittedToDepartment then 1 else 0

-- Tests
#guard advisoryRequired { conviction := Conviction.section23103As23103_5 } = 1
#guard advisoryRequired { conviction := Conviction.section23103Other } = 0
#guard advisoryRequired { conviction := Conviction.section23152 } = 1
#guard advisoryRequired { conviction := Conviction.section23153 } = 1
#guard advisoryRequired { conviction := Conviction.other } = 0
#guard abstractMustRecordAdvice { conviction := Conviction.section23152, abstractSubmittedToDepartment := true } = 1
#guard abstractMustRecordAdvice { conviction := Conviction.section23152, abstractSubmittedToDepartment := false } = 0
#guard abstractMustRecordAdvice { conviction := Conviction.other, abstractSubmittedToDepartment := true } = 0
#guard abstractMustRecordAdvice { conviction := Conviction.section23153, advisoryGiven := true, abstractSubmittedToDepartment := true } = 1
#guard abstractMustRecordAdvice { conviction := Conviction.section23103Other, abstractSubmittedToDepartment := true } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 23103 as specified in 23103.5 (P01): listed in (a)
#guard (advisoryRequired { conviction := Conviction.section23103As23103_5 } == 1)

-- 23103 not as in 23103.5 (P01): 23103 only as specified in 23103.5
#guard (advisoryRequired { conviction := Conviction.section23103Other } == 0)

-- 23152 (P01): listed in (a)
#guard (advisoryRequired { conviction := Conviction.section23152 } == 1)

-- 23153 (P01): listed in (a)
#guard (advisoryRequired { conviction := Conviction.section23153 } == 1)

-- other offense (P01): not listed
#guard (advisoryRequired { conviction := Conviction.other } == 0)

-- 23152, advice already given (P01 P04): requirement does not depend on whether given
#guard (advisoryRequired { conviction := Conviction.section23152, advisoryGiven := true } == 1)

-- abstract, 23103.5 submitted (P01 P05): advisory required and abstract submitted
#guard (abstractMustRecordAdvice { conviction := Conviction.section23103As23103_5, abstractSubmittedToDepartment := true } == 1)

-- abstract, 23152 submitted (P01 P05): advisory required and abstract submitted
#guard (abstractMustRecordAdvice { conviction := Conviction.section23152, abstractSubmittedToDepartment := true, advisoryGiven := true } == 1)

-- abstract, 23153 submitted, advice not recorded given (P01 P05): function does not depend on advice given
#guard (abstractMustRecordAdvice { conviction := Conviction.section23153, abstractSubmittedToDepartment := true, advisoryGiven := false } == 1)

-- abstract, 23153 not submitted (P05): no abstract submitted
#guard (abstractMustRecordAdvice { conviction := Conviction.section23153, abstractSubmittedToDepartment := false } == 0)

-- abstract, 23152 not submitted, given (P05): no abstract submitted
#guard (abstractMustRecordAdvice { conviction := Conviction.section23152, abstractSubmittedToDepartment := false, advisoryGiven := true } == 0)

-- abstract, other offense submitted (P01 P05): advisory not required
#guard (abstractMustRecordAdvice { conviction := Conviction.other, abstractSubmittedToDepartment := true } == 0)

-- abstract, 23103 other submitted (P01 P05): advisory not required
#guard (abstractMustRecordAdvice { conviction := Conviction.section23103Other, abstractSubmittedToDepartment := true, advisoryGiven := true } == 0)

-- abstract, 23103.5 not submitted (P05): no abstract submitted
#guard (abstractMustRecordAdvice { conviction := Conviction.section23103As23103_5, abstractSubmittedToDepartment := false } == 0)

end CaliforniaLaw.VEH.S23593
