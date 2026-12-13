/-!
# Business and Professions Code § 17044

Status: **passed**

## The law

Stats. 1953, Ch. 334. In force from between 1953-01-01 and 1955-01-01 (exact day not in files).

**P01** It is unlawful for any person engaged in business within this State to sell or use any article or product as a “loss leader” as defined in Section 17030 of this chapter.
-/

/-!
## Points a checker marked as unclear or missing

- what counts as a loss leader depends on Section 17030, which is not in the file. It is taken as a single given fact.
-/

namespace CaliforniaLaw.BPC.S17044

/-- Facts about a seller. -/
structure Case where
  /-- Person is engaged in business within California (P01). -/
  engagedInBusinessInState : Bool := true
  /-- Person sells the article or product (P01). -/
  sells : Bool := false
  /-- Person uses the article or product (P01). -/
  uses : Bool := false
  /-- The article or product is a "loss leader" as defined in Section 17030. Decided by that
  section; single yes/no (P01). -/
  isLossLeader : Bool := false
  deriving DecidableEq, Repr

/-- True if the person's sale or use of the article is unlawful (P01). Does NOT cover penalties. -/
-- "It is unlawful for any person engaged in business within this State to sell or use any
-- article or product as a 'loss leader' as defined in Section 17030 of this chapter."
-- Reading: selling or using (either) a loss leader, while engaged in business in the State.
def isUnlawful (c : Case) : Bool :=
  c.engagedInBusinessInState && (c.sells || c.uses) && c.isLossLeader

#guard isUnlawful { sells := true, isLossLeader := true } = true
#guard isUnlawful { uses := true, isLossLeader := true } = true
#guard isUnlawful { sells := true, uses := true, isLossLeader := true } = true
#guard isUnlawful { sells := true, isLossLeader := false } = false
#guard isUnlawful { isLossLeader := true } = false
#guard isUnlawful { sells := true, isLossLeader := true, engagedInBusinessInState := false } = false
#guard isUnlawful { uses := true, isLossLeader := true, engagedInBusinessInState := false } = false
#guard isUnlawful {} = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- sells loss leader (P01): sale of loss leader in business in state
#guard (isUnlawful {sells := true, isLossLeader := true} == true)

-- uses loss leader (P01): use of loss leader
#guard (isUnlawful {uses := true, isLossLeader := true} == true)

-- sells and uses loss leader (P01): both
#guard (isUnlawful {sells := true, uses := true, isLossLeader := true} == true)

-- loss leader, neither sells nor uses (P01): no sale or use
#guard (isUnlawful {isLossLeader := true} == false)

-- sells, not loss leader (P01): not a loss leader
#guard (isUnlawful {sells := true} == false)

-- uses, not loss leader (P01): not a loss leader
#guard (isUnlawful {uses := true} == false)

-- sells, not in-state business (P01): must be engaged in business within this State
#guard (isUnlawful {engagedInBusinessInState := false, sells := true, isLossLeader := true} == false)

-- uses, not in-state business (P01): must be engaged in business within this State
#guard (isUnlawful {engagedInBusinessInState := false, uses := true, isLossLeader := true} == false)

-- default (P01): nothing
#guard (isUnlawful {} == false)

-- both, not in-state (P01): not in-state business
#guard (isUnlawful {engagedInBusinessInState := false, sells := true, uses := true, isLossLeader := true} == false)

-- both, not loss leader (P01): not a loss leader
#guard (isUnlawful {sells := true, uses := true} == false)

-- not in-state, nothing (P01): fails two conditions
#guard (isUnlawful {engagedInBusinessInState := false, isLossLeader := true} == false)

end CaliforniaLaw.BPC.S17044
