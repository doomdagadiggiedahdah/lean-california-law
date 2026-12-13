/-!
# Labor Code § 922

Status: **passed**

## The law

Stats. 1937, Ch. 90. In force from between 1937-01-01 and 1939-01-01 (exact day not in files).

**P01** Any person or agent or officer thereof who coerces or compels any person to enter into an agreement, written or verbal, not to join or become a member of any labor organization, as a condition of securing employment or continuing in the employment of any such person is guilty of a misdemeanor.
-/

/-!
## Points a checker marked as unclear or missing

- P01 — 'written or verbal' places no limit, so leaving form out of the model is correct. 'coerces or compels' is one OR-field. Securing and continuing employment are ORed, as the text says.
-/

namespace CaliforniaLaw.LAB.S922

/-- Facts about an alleged coerced agreement not to join a labor organization (P01). -/
structure Case where
  /-- The actor is a person, or an agent or officer of a person (P01). -/
  actorIsPersonOrAgent : Bool := true
  /-- The actor coerced or compelled someone to enter the agreement (P01). -/
  coercedOrCompelled : Bool := false
  /-- The agreement, written or verbal, is an agreement not to join or become a member of any labor organization (P01). -/
  agreementNotToJoinUnion : Bool := false
  /-- The agreement was required as a condition of securing employment (P01). -/
  conditionOfSecuringEmployment : Bool := false
  /-- The agreement was required as a condition of continuing in employment (P01). -/
  conditionOfContinuingEmployment : Bool := false
  deriving DecidableEq, Repr

/-- Answer 1 if the actor is guilty of a misdemeanor under P01, else 0. It does NOT cover punishment. -/
-- "Any person or agent or officer thereof who coerces or compels any person to enter into an
-- agreement, written or verbal, not to join or become a member of any labor organization, as a
-- condition of securing employment or continuing in the employment of any such person is guilty
-- of a misdemeanor."
-- The "or" joins the two conditions only; the other elements are all required.
def isGuilty (c : Case) : Nat :=
  if c.actorIsPersonOrAgent && c.coercedOrCompelled && c.agreementNotToJoinUnion
      && (c.conditionOfSecuringEmployment || c.conditionOfContinuingEmployment) then 1 else 0

#guard isGuilty { coercedOrCompelled := true, agreementNotToJoinUnion := true, conditionOfSecuringEmployment := true } == 1
#guard isGuilty { coercedOrCompelled := true, agreementNotToJoinUnion := true, conditionOfContinuingEmployment := true } == 1
#guard isGuilty { coercedOrCompelled := true, agreementNotToJoinUnion := true, conditionOfSecuringEmployment := true, conditionOfContinuingEmployment := true } == 1
#guard isGuilty { coercedOrCompelled := true, agreementNotToJoinUnion := true } == 0
#guard isGuilty { coercedOrCompelled := false, agreementNotToJoinUnion := true, conditionOfSecuringEmployment := true } == 0
#guard isGuilty { coercedOrCompelled := true, agreementNotToJoinUnion := false, conditionOfSecuringEmployment := true } == 0
#guard isGuilty { actorIsPersonOrAgent := false, coercedOrCompelled := true, agreementNotToJoinUnion := true, conditionOfSecuringEmployment := true } == 0
#guard isGuilty {} == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- condition of securing employment (P01): coerced agreement not to join union as condition of hiring
#guard (isGuilty {coercedOrCompelled := true, agreementNotToJoinUnion := true, conditionOfSecuringEmployment := true} == 1)

-- condition of continuing employment (P01): condition of continuing in employment
#guard (isGuilty {coercedOrCompelled := true, agreementNotToJoinUnion := true, conditionOfContinuingEmployment := true} == 1)

-- both conditions (P01): either condition suffices
#guard (isGuilty {coercedOrCompelled := true, agreementNotToJoinUnion := true, conditionOfSecuringEmployment := true, conditionOfContinuingEmployment := true} == 1)

-- not a condition of employment (P01): must be condition of securing or continuing employment
#guard (isGuilty {coercedOrCompelled := true, agreementNotToJoinUnion := true} == 0)

-- not coerced (P01): must coerce or compel
#guard (isGuilty {coercedOrCompelled := false, agreementNotToJoinUnion := true, conditionOfSecuringEmployment := true} == 0)

-- agreement not about union (P01): must be agreement not to join labor organization
#guard (isGuilty {coercedOrCompelled := true, agreementNotToJoinUnion := false, conditionOfSecuringEmployment := true} == 0)

-- actor not person or agent (P01): applies to person or agent or officer
#guard (isGuilty {actorIsPersonOrAgent := false, coercedOrCompelled := true, agreementNotToJoinUnion := true, conditionOfSecuringEmployment := true} == 0)

-- defaults (P01): nothing done
#guard (isGuilty {} == 0)

-- not coerced, continuing (P01): no coercion
#guard (isGuilty {agreementNotToJoinUnion := true, conditionOfContinuingEmployment := true} == 0)

-- coerced, conditions but no union agreement (P01): agreement not about union
#guard (isGuilty {coercedOrCompelled := true, conditionOfSecuringEmployment := true, conditionOfContinuingEmployment := true} == 0)

-- actor not covered, continuing (P01): actor not covered
#guard (isGuilty {actorIsPersonOrAgent := false, coercedOrCompelled := true, agreementNotToJoinUnion := true, conditionOfContinuingEmployment := true} == 0)

-- coerced only (P01): no union agreement, no condition
#guard (isGuilty {coercedOrCompelled := true} == 0)

end CaliforniaLaw.LAB.S922
