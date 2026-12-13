/-!
# Business and Professions Code § 17051

Status: **passed**

## The law

Stats. 1941, Ch. 526. In force from between 1941-01-01 and 1943-01-01 (exact day not in files).

**P01** Any contract, express or implied, made by any person, firm, or corporation in violation of this chapter is an illegal contract and no recovery thereon shall be had.
-/

/-!
## Points a checker marked as unclear or missing

- what counts as a 'violation of this chapter' is defined outside the section's text and enters only as the boolean violatesChapter.
-/

namespace CaliforniaLaw.BPC.S17051

/-- Facts about one contract (P01). -/
structure Case where
  /-- The contract was made in violation of this chapter (P01). Applies to express or implied contracts, by any person, firm or corporation. -/
  violatesChapter : Bool := false
  /-- Amount sought in an action on the contract, in cents (P01). -/
  claimCents : Nat := 0
  deriving DecidableEq, Repr

/-- Maximum amount, in cents, that may be recovered on the contract itself (P01). Returns 0 if the contract is illegal (no recovery); otherwise the amount claimed. Does NOT cover recovery on other grounds, or whether the claim is otherwise valid. -/
/- "Any contract, express or implied, made by any person, firm, or corporation in violation of this chapter is an illegal contract and no recovery thereon shall be had." -/
def recoverableCents (c : Case) : Nat :=
  if c.violatesChapter then 0 else c.claimCents

-- Tests
#guard recoverableCents {} == 0
#guard recoverableCents { claimCents := 1 } == 1
#guard recoverableCents { claimCents := 100000 } == 100000
#guard recoverableCents { violatesChapter := true } == 0
#guard recoverableCents { violatesChapter := true, claimCents := 1 } == 0
#guard recoverableCents { violatesChapter := true, claimCents := 100000 } == 0
#guard recoverableCents { violatesChapter := false, claimCents := 5000 } == 5000
#guard recoverableCents { violatesChapter := false, claimCents := 0 } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- illegal contract, claim 0 (P01): no recovery on an illegal contract
#guard (recoverableCents {violatesChapter := true, claimCents := 0} == 0)

-- illegal contract, claim 1 cent (P01): no recovery, even one cent
#guard (recoverableCents {violatesChapter := true, claimCents := 1} == 0)

-- illegal contract, claim $1,000 (P01): no recovery thereon
#guard (recoverableCents {violatesChapter := true, claimCents := 100000} == 0)

-- illegal contract, huge claim (P01): no recovery regardless of size
#guard (recoverableCents {violatesChapter := true, claimCents := 999999999} == 0)

-- legal contract, claim 0 (P01): nothing claimed
#guard (recoverableCents {violatesChapter := false, claimCents := 0} == 0)

-- legal contract, claim 1 cent (P01): section does not bar recovery
#guard (recoverableCents {violatesChapter := false, claimCents := 1} == 1)

-- legal contract, claim $1,000 (P01): not in violation, amount claimed
#guard (recoverableCents {violatesChapter := false, claimCents := 100000} == 100000)

-- legal contract, huge claim (P01): no cap in the section
#guard (recoverableCents {violatesChapter := false, claimCents := 999999999} == 999999999)

-- defaults (P01): no claim
#guard (recoverableCents {} == 0)

-- legal, claim 99 cents (P01): default not violating
#guard (recoverableCents {claimCents := 99} == 99)

-- illegal vs legal differ (P01): illegality alone bars recovery
#guard (recoverableCents {violatesChapter := true, claimCents := 5000} != recoverableCents {violatesChapter := false, claimCents := 5000})

-- illegal, claim $50 (P01): illegal contract
#guard (recoverableCents {violatesChapter := true, claimCents := 5000} == 0)

end CaliforniaLaw.BPC.S17051
