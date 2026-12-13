/-!
# Civil Code § 1566

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** A consent which is not free is nevertheless not absolutely void, but may be rescinded by the parties, in the manner prescribed by the Chapter on Rescission.
-/

/-!
## Choices made where the text is open

- "May be rescinded by the parties": does this mean only the party whose consent was not free, or both parties together? The header has no fact for this, so I allow rescission whenever consent is not free.
- If the contract has already been rescinded, mayBeRescinded still returns 1. Should an already rescinded contract return 0?
- Consent not free and the parties have already rescinded: whether absolutelyVoid should still be 0 (the section speaks of status before rescission) is not settled.
-/

/-!
## Points a checker marked as unclear or missing

- mayBeRescinded ignores whether the rescission follows the manner the Chapter on Rescission prescribes. The function models the power to rescind, not whether a particular rescission is valid, and its docstring says so.
-/

namespace CaliforniaLaw.CIV.S1566

/-- One contract where consent may be defective (P01). -/
structure Case where
  /-- The consent of a party was not free (as defined elsewhere in the Civil Code; given here as yes/no) (P01). -/
  consentNotFree : Bool := false
  /-- The parties rescind the contract in the manner prescribed by the Chapter on Rescission (P01). -/
  rescindedPerRescissionChapter : Bool := false
  deriving DecidableEq, Repr

/-- Is the contract absolutely void because consent was not free? 1 = void, 0 = not void. Does NOT cover whether rescission is procedurally valid. -/
-- "A consent which is not free is nevertheless not absolutely void"
-- Never absolutely void, whatever the facts.
def absolutelyVoid (c : Case) : Nat :=
  let _ := c
  0

/-- May the contract be rescinded by the parties under the Chapter on Rescission because consent was not free? 1 = yes, 0 = no. -/
-- "... but may be rescinded by the parties, in the manner prescribed by the Chapter on Rescission."
-- Reading: the power to rescind exists whenever consent is not free; whether rescission has in
-- fact happened does not change it.
def mayBeRescinded (c : Case) : Nat :=
  if c.consentNotFree then 1 else 0

#guard absolutelyVoid {} == 0
#guard absolutelyVoid { consentNotFree := true } == 0
#guard absolutelyVoid { consentNotFree := true, rescindedPerRescissionChapter := true } == 0
#guard absolutelyVoid { rescindedPerRescissionChapter := true } == 0
#guard mayBeRescinded {} == 0
#guard mayBeRescinded { consentNotFree := true } == 1
#guard mayBeRescinded { consentNotFree := true, rescindedPerRescissionChapter := true } == 1
#guard mayBeRescinded { rescindedPerRescissionChapter := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- consent not free not void (P01): consent not free is nevertheless not absolutely void
#guard (absolutelyVoid {consentNotFree := true} == 0)

-- consent free not void (P01): no defect in consent
#guard (absolutelyVoid {} == 0)

-- free consent, rescinded flag, not void (P01): not void because of non-free consent when consent was free
#guard (absolutelyVoid {rescindedPerRescissionChapter := true} == 0)

-- not free may be rescinded (P01): may be rescinded by the parties
#guard (mayBeRescinded {consentNotFree := true} == 1)

-- not free and rescinded (P01): may be rescinded
#guard (mayBeRescinded {consentNotFree := true, rescindedPerRescissionChapter := true} == 1)

-- free consent not rescindable on this ground (P01): consent was free
#guard (mayBeRescinded {} == 0)

-- free consent with rescission flag (P01): ground of non-free consent absent
#guard (mayBeRescinded {rescindedPerRescissionChapter := true} == 0)

-- not free explicit not rescinded, not void (P01): not absolutely void
#guard (absolutelyVoid {consentNotFree := true, rescindedPerRescissionChapter := false} == 0)

-- not free explicit not rescinded, rescindable (P01): may be rescinded
#guard (mayBeRescinded {consentNotFree := true, rescindedPerRescissionChapter := false} == 1)

-- not free: voidable not void (P01): not void (0) but rescindable (1)
#guard (absolutelyVoid {consentNotFree := true} + mayBeRescinded {consentNotFree := true} == 1)

-- free consent both zero (P01): no defect
#guard (absolutelyVoid {consentNotFree := false} + mayBeRescinded {consentNotFree := false} == 0)

-- decide form rescindable (P01): may be rescinded
#guard (decide (mayBeRescinded {consentNotFree := true} = 1))

end CaliforniaLaw.CIV.S1566
