/-!
# Business and Professions Code § 17070

Status: **passed**

## The law

Stats. 1941, Ch. 526. In force from between 1941-01-01 and 1943-01-01 (exact day not in files).

**P01** Any person or trade association may bring an action to enjoin and restrain any violation of this chapter and, in addition thereto, for the recovery of damages.
-/

/-!
## Points a checker marked as unclear or missing

- The code requires an actual violation of the chapter before an action may be brought. The text says an action may be brought to enjoin 'any violation', which fairly presupposes a violation.
- The text does not say whether damages need actual injury. The code treats injunction and damages together as one permission.
-/

namespace CaliforniaLaw.BPC.S17070

/-- Facts about one prospective plaintiff. -/
structure Case where
  /-- The plaintiff is a person or a trade association (P01). -/
  isPersonOrTradeAssociation : Bool := false
  /-- There is a violation of this chapter (P01). -/
  violationOfChapter : Bool := false
  deriving DecidableEq, Repr

/-- Whether the plaintiff may bring an action to enjoin the violation and also recover damages (P01). 1 = may, 0 = may not. Does NOT cover amount of damages or whether the plaintiff wins. -/
/- "Any person or trade association may bring an action to enjoin and restrain any violation of this chapter and, in addition thereto, for the recovery of damages." -/
def mayBringAction (c : Case) : Nat :=
  if c.isPersonOrTradeAssociation && c.violationOfChapter then 1 else 0

-- Tests
#guard mayBringAction { isPersonOrTradeAssociation := true, violationOfChapter := true } == 1
#guard mayBringAction { isPersonOrTradeAssociation := true, violationOfChapter := false } == 0
#guard mayBringAction { isPersonOrTradeAssociation := false, violationOfChapter := true } == 0
#guard mayBringAction { isPersonOrTradeAssociation := false, violationOfChapter := false } == 0
#guard mayBringAction {} == 0
#guard mayBringAction { violationOfChapter := true } == 0
#guard mayBringAction { isPersonOrTradeAssociation := true } == 0
#guard mayBringAction { violationOfChapter := true, isPersonOrTradeAssociation := true } == 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- person and violation (P01): any person or trade association may sue for a violation
#guard (mayBringAction {isPersonOrTradeAssociation := true, violationOfChapter := true} == 1)

-- no violation (P01): action is to enjoin a violation of this chapter
#guard (mayBringAction {isPersonOrTradeAssociation := true, violationOfChapter := false} == 0)

-- not person or trade association (P01): only a person or trade association
#guard (mayBringAction {isPersonOrTradeAssociation := false, violationOfChapter := true} == 0)

-- neither (P01): no condition met
#guard (mayBringAction {} == 0)

-- result is at most 1 when allowed (P01): 1 = may
#guard (decide (mayBringAction {isPersonOrTradeAssociation := true, violationOfChapter := true} = 1))

-- allowed is nonzero (P01): may bring action
#guard (mayBringAction {isPersonOrTradeAssociation := true, violationOfChapter := true} != 0)

-- no violation is not 1 (P01): no violation
#guard (mayBringAction {isPersonOrTradeAssociation := true} != 1)

-- non-person is not 1 (P01): not a person or trade association
#guard (mayBringAction {violationOfChapter := true} != 1)

-- explicit all false (P01): nothing met
#guard (decide (mayBringAction {isPersonOrTradeAssociation := false, violationOfChapter := false} = 0))

-- allowed minus disallowed (P01): 1 + 0
#guard (mayBringAction {isPersonOrTradeAssociation := true, violationOfChapter := true} + mayBringAction {isPersonOrTradeAssociation := true} == 1)

-- sum of all four combos (P01): only the combination of both conditions allows suit
#guard (mayBringAction {} + mayBringAction {isPersonOrTradeAssociation := true} + mayBringAction {violationOfChapter := true} + mayBringAction {isPersonOrTradeAssociation := true, violationOfChapter := true} == 1)

-- trade association suing over violation (P01): trade association may sue to enjoin and for damages
#guard (mayBringAction {violationOfChapter := true, isPersonOrTradeAssociation := true} == 1)

end CaliforniaLaw.BPC.S17070
