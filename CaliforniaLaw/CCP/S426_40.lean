/-!
# Code of Civil Procedure § 426.40

Status: **passed**

## The law

Stats. 1971, Ch. 244. In force from between 1971-01-01 and 1973-01-01 (exact day not in files).

**P01** This article does not apply if any of the following are established:

**P02** (a) The cause of action not pleaded requires for its adjudication the presence of additional parties over whom the court cannot acquire jurisdiction.

**P03** (b) Both the court in which the action is pending and any other court to which the action is transferrable pursuant to Section 396 are prohibited by the federal or state constitution or by a statute from entertaining the cause of action not pleaded.

**P04** (c) At the time
the action was commenced, the cause of action not pleaded was the subject of another pending action.
-/

/-!
## Choices made where the text is open

- P03: "any other court to which the action is transferrable" could mean every such court or at least one. The header fact says every one; I follow it. If there is no transferable court at all, the text does not say whether the second limb is met.
- "Established" is treated as the fact being true; who must establish it is not modelled.
-/

/-!
## Points a checker marked as unclear or missing

- when no court exists to which the action can be transferred under Section 396, (b) should turn on the pending court alone. The code needs transferableCourtsProhibited to be set true in that case; the field description ('every other court') allows it as vacuously true.
-/

namespace CaliforniaLaw.CCP.S426_40

/-- Facts about an unpleaded cause of action (CCP 426.40). -/
structure Case where
  /-- P02: adjudicating the unpleaded claim requires additional parties over whom the court cannot acquire jurisdiction. -/
  needsPartiesBeyondJurisdiction : Bool := false
  /-- P03: the court where the action is pending is prohibited by constitution or statute from entertaining the claim. -/
  pendingCourtProhibited : Bool := false
  /-- P03: every other court to which the action is transferable under Section 396 is likewise prohibited. -/
  transferableCourtsProhibited : Bool := false
  /-- P04: when the action was commenced, the unpleaded claim was the subject of another pending action. -/
  subjectOfOtherPendingAction : Bool := false
  deriving DecidableEq, Repr

/-- Answer: 1 if the article (the compulsory cross-complaint rule) does not apply because an exception is established, else 0. -/
-- P01 "This article does not apply if any of the following are established:" -- any one is enough.
-- P02 "(a) The cause of action not pleaded requires for its adjudication the presence of additional parties over
-- whom the court cannot acquire jurisdiction."
-- P03 "(b) Both the court in which the action is pending and any other court to which the action is transferrable
-- pursuant to Section 396 are prohibited ..." -- both limbs needed (and).
-- P04 "(c) At the time the action was commenced, the cause of action not pleaded was the subject of another pending action."
def articleInapplicable (c : Case) : Nat :=
  if c.needsPartiesBeyondJurisdiction
      || (c.pendingCourtProhibited && c.transferableCourtsProhibited)
      || c.subjectOfOtherPendingAction
  then 1 else 0

#guard articleInapplicable {} == 0
#guard articleInapplicable { needsPartiesBeyondJurisdiction := true } == 1
#guard articleInapplicable { subjectOfOtherPendingAction := true } == 1
#guard articleInapplicable { pendingCourtProhibited := true } == 0
#guard articleInapplicable { transferableCourtsProhibited := true } == 0
#guard articleInapplicable { pendingCourtProhibited := true, transferableCourtsProhibited := true } == 1
#guard articleInapplicable { needsPartiesBeyondJurisdiction := true, subjectOfOtherPendingAction := true } == 1
#guard articleInapplicable { pendingCourtProhibited := true, subjectOfOtherPendingAction := true } == 1
#guard articleInapplicable { pendingCourtProhibited := true, needsPartiesBeyondJurisdiction := false } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no exception (P01): nothing established
#guard (articleInapplicable {} == 0)

-- needs absent parties (P01 P02): exception (a)
#guard (articleInapplicable {needsPartiesBeyondJurisdiction := true} == 1)

-- only pending court prohibited (P01 P03): (b) needs both
#guard (articleInapplicable {pendingCourtProhibited := true} == 0)

-- only transferee courts prohibited (P01 P03): (b) needs both
#guard (articleInapplicable {transferableCourtsProhibited := true} == 0)

-- both courts prohibited (P01 P03): exception (b)
#guard (articleInapplicable {pendingCourtProhibited := true, transferableCourtsProhibited := true} == 1)

-- other pending action (P01 P04): exception (c)
#guard (articleInapplicable {subjectOfOtherPendingAction := true} == 1)

-- needs parties + pending court prohibited (P02 P03): (a) alone suffices
#guard (articleInapplicable {needsPartiesBeyondJurisdiction := true, pendingCourtProhibited := true} == 1)

-- needs parties + other action (P02 P04): any of
#guard (articleInapplicable {needsPartiesBeyondJurisdiction := true, subjectOfOtherPendingAction := true} == 1)

-- pending court + other action (P03 P04): (c) suffices
#guard (articleInapplicable {pendingCourtProhibited := true, subjectOfOtherPendingAction := true} == 1)

-- transferee courts + other action (P03 P04): (c) suffices
#guard (articleInapplicable {transferableCourtsProhibited := true, subjectOfOtherPendingAction := true} == 1)

-- needs parties + transferee courts (P02 P03): (a) suffices
#guard (articleInapplicable {needsPartiesBeyondJurisdiction := true, transferableCourtsProhibited := true} == 1)

-- all (P01 P02 P03 P04): any of
#guard (articleInapplicable {needsPartiesBeyondJurisdiction := true, pendingCourtProhibited := true, transferableCourtsProhibited := true, subjectOfOtherPendingAction := true} == 1)

end CaliforniaLaw.CCP.S426_40
