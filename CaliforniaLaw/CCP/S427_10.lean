/-!
# Code of Civil Procedure § 427.10

Status: **passed**

## The law

Stats. 1971, Ch. 244. In force from between 1971-01-01 and 1973-01-01 (exact day not in files).

**P01** (a) A plaintiff who in a complaint, alone or with coplaintiffs, alleges a cause of action against one or more defendants may unite with such cause any other causes which he has either alone or with any coplaintiffs against any of such defendants.

**P02** (b) Causes of action may be joined in a cross-complaint in accordance with Sections 428.10 and 428.30.
-/

/-!
## Choices made where the text is open

- A cross-complaint that does not accord with Sections 428.10 and 428.30 but whose facts otherwise meet the P01 conditions: P01 speaks of a "complaint", but whether it bars or permits joinder in a cross-complaint on those facts is not stated.
-/

namespace CaliforniaLaw.CCP.S427_10

/-- Facts about joining a further cause of action (P01-P02). -/
structure Case where
  /-- The pleading is a complaint (true) rather than a cross-complaint (false) (P01, P02). -/
  isComplaint : Bool := true
  /-- The pleader already alleges a cause of action against at least one defendant (P01). -/
  allegesCauseAgainstDefendant : Bool := false
  /-- The other cause is one the plaintiff has, alone or with coplaintiffs (P01). -/
  otherCauseHeldByPlaintiffAloneOrWithCoplaintiffs : Bool := false
  /-- The other cause is against one of the defendants named in the first cause (P01). -/
  otherCauseAgainstSameDefendant : Bool := false
  /-- For a cross-complaint: the joinder is in accordance with Sections 428.10 and 428.30. Left to those sections as one yes/no field (P02). -/
  accordsWith428_10And428_30 : Bool := false
  deriving DecidableEq, Repr

/-- True if the other cause of action may be joined in the pleading under this section. Does not cover severance, procedure or other limits. -/
/- (a) "A plaintiff who in a complaint ... alleges a cause of action against one or more defendants may
unite with such cause any other causes which he has either alone or with any coplaintiffs against any of
such defendants." (b) "Causes of action may be joined in a cross-complaint in accordance with Sections
428.10 and 428.30." -/
def mayJoin (c : Case) : Bool :=
  if c.isComplaint then
    c.allegesCauseAgainstDefendant
    && c.otherCauseHeldByPlaintiffAloneOrWithCoplaintiffs
    && c.otherCauseAgainstSameDefendant
  else
    c.accordsWith428_10And428_30

#guard mayJoin {} = false
#guard mayJoin { allegesCauseAgainstDefendant := true, otherCauseHeldByPlaintiffAloneOrWithCoplaintiffs := true, otherCauseAgainstSameDefendant := true } = true
#guard mayJoin { allegesCauseAgainstDefendant := true, otherCauseHeldByPlaintiffAloneOrWithCoplaintiffs := true } = false
#guard mayJoin { allegesCauseAgainstDefendant := true, otherCauseAgainstSameDefendant := true } = false
#guard mayJoin { otherCauseHeldByPlaintiffAloneOrWithCoplaintiffs := true, otherCauseAgainstSameDefendant := true } = false
#guard mayJoin { isComplaint := false, accordsWith428_10And428_30 := true } = true
#guard mayJoin { isComplaint := false } = false
#guard mayJoin { isComplaint := false, allegesCauseAgainstDefendant := true, otherCauseHeldByPlaintiffAloneOrWithCoplaintiffs := true, otherCauseAgainstSameDefendant := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- complaint, all P01 conditions (P01): plaintiff alleging a cause may unite other causes it has against any of those defendants
#guard (mayJoin {isComplaint := true, allegesCauseAgainstDefendant := true, otherCauseHeldByPlaintiffAloneOrWithCoplaintiffs := true, otherCauseAgainstSameDefendant := true} == true)

-- complaint, no cause alleged (P01): joinder is to a cause alleged in the complaint
#guard (mayJoin {isComplaint := true, allegesCauseAgainstDefendant := false, otherCauseHeldByPlaintiffAloneOrWithCoplaintiffs := true, otherCauseAgainstSameDefendant := true} == false)

-- complaint, other cause not plaintiff's (P01): only causes which he has alone or with coplaintiffs
#guard (mayJoin {isComplaint := true, allegesCauseAgainstDefendant := true, otherCauseHeldByPlaintiffAloneOrWithCoplaintiffs := false, otherCauseAgainstSameDefendant := true} == false)

-- complaint, other cause against a stranger (P01): must be against any of such defendants
#guard (mayJoin {isComplaint := true, allegesCauseAgainstDefendant := true, otherCauseHeldByPlaintiffAloneOrWithCoplaintiffs := true, otherCauseAgainstSameDefendant := false} == false)

-- complaint, all conditions, 428 field irrelevant (P01 P02): P01 alone governs complaints
#guard (mayJoin {isComplaint := true, allegesCauseAgainstDefendant := true, otherCauseHeldByPlaintiffAloneOrWithCoplaintiffs := true, otherCauseAgainstSameDefendant := true, accordsWith428_10And428_30 := false} == true)

-- complaint, all conditions plus 428 true (P01 P02): P01 met
#guard (mayJoin {isComplaint := true, allegesCauseAgainstDefendant := true, otherCauseHeldByPlaintiffAloneOrWithCoplaintiffs := true, otherCauseAgainstSameDefendant := true, accordsWith428_10And428_30 := true} == true)

-- complaint, only 428 field true (P01 P02): P02 covers cross-complaints only; P01 not met
#guard (mayJoin {isComplaint := true, accordsWith428_10And428_30 := true} == false)

-- complaint, nothing (P01): no P01 condition met
#guard (mayJoin {isComplaint := true} == false)

-- complaint, two conditions missing (P01): other cause neither plaintiff's nor against same defendant
#guard (mayJoin {isComplaint := true, allegesCauseAgainstDefendant := true} == false)

-- cross-complaint in accordance with 428.10/428.30 (P02): P02
#guard (mayJoin {isComplaint := false, accordsWith428_10And428_30 := true} == true)

-- cross-complaint, all fields true (P02): P02 met
#guard (mayJoin {isComplaint := false, allegesCauseAgainstDefendant := true, otherCauseHeldByPlaintiffAloneOrWithCoplaintiffs := true, otherCauseAgainstSameDefendant := true, accordsWith428_10And428_30 := true} == true)

-- cross-complaint, nothing (P02): not in accordance with 428.10 and 428.30
#guard (mayJoin {isComplaint := false} == false)

end CaliforniaLaw.CCP.S427_10
