/-!
# Vehicle Code § 23336

Status: **passed**

## The law

Stats. 1959, Ch. 3. In force from between 1959-01-01 and 1961-01-01 (exact day not in files).

**P01** It is unlawful to violate any rules or regulations adopted under Section 23334, notice of which has been given either by a sign on a vehicular crossing or by publication as provided in Section 23335.
-/

/-!
## Choices made where the text is open

- P01: "either by a sign ... or by publication" read as inclusive (either or both suffices). Does the notice have to be given before the violation? The header has no timing fact.
-/

/-!
## Points a checker marked as unclear or missing

- 'either by a sign ... or by publication' is read as inclusive, so notice by both methods also counts. This is a fair reading.
-/

namespace CaliforniaLaw.VEH.S23336

/-- Facts about one alleged violation of a vehicular crossing rule (VEH 23336). -/
structure Case where
  /-- The rule or regulation was adopted under Section 23334 (P01). -/
  adoptedUnder23334 : Bool := false
  /-- The person violated the rule or regulation (P01). -/
  violated : Bool := false
  /-- Notice of the rule was given by a sign on a vehicular crossing (P01). -/
  noticeBySign : Bool := false
  /-- Notice of the rule was given by publication as provided in Section 23335 (P01). -/
  noticeByPublication : Bool := false
  deriving DecidableEq, Repr

/-- True if the conduct is unlawful under P01. Does NOT cover penalties. -/
-- "It is unlawful to violate any rules or regulations adopted under Section 23334, notice of which
-- has been given either by a sign on a vehicular crossing or by publication as provided in Section 23335."
-- "either ... or" read as inclusive: notice by either means (or both) suffices.
def isUnlawful (c : Case) : Bool :=
  c.adoptedUnder23334 && c.violated && (c.noticeBySign || c.noticeByPublication)

-- Tests
#guard isUnlawful { adoptedUnder23334 := true, violated := true, noticeBySign := true }
#guard isUnlawful { adoptedUnder23334 := true, violated := true, noticeByPublication := true }
#guard isUnlawful { adoptedUnder23334 := true, violated := true, noticeBySign := true, noticeByPublication := true }
#guard !(isUnlawful { adoptedUnder23334 := true, violated := true })
#guard !(isUnlawful { adoptedUnder23334 := true, noticeBySign := true })
#guard !(isUnlawful { violated := true, noticeBySign := true })
#guard !(isUnlawful {})
#guard !(isUnlawful { violated := true, noticeByPublication := true })

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- violation with sign notice (P01): notice by sign
#guard (isUnlawful {adoptedUnder23334 := true, violated := true, noticeBySign := true} == true)

-- violation with publication notice (P01): notice by publication
#guard (isUnlawful {adoptedUnder23334 := true, violated := true, noticeByPublication := true} == true)

-- both notices (P01): either suffices
#guard (isUnlawful {adoptedUnder23334 := true, violated := true, noticeBySign := true, noticeByPublication := true} == true)

-- no notice (P01): notice required
#guard (isUnlawful {adoptedUnder23334 := true, violated := true} == false)

-- not violated, sign (P01): no violation
#guard (isUnlawful {adoptedUnder23334 := true, violated := false, noticeBySign := true} == false)

-- not violated, publication (P01): no violation
#guard (isUnlawful {adoptedUnder23334 := true, violated := false, noticeByPublication := true} == false)

-- rule not under 23334, sign (P01): must be a 23334 rule
#guard (isUnlawful {adoptedUnder23334 := false, violated := true, noticeBySign := true} == false)

-- rule not under 23334, publication (P01): must be a 23334 rule
#guard (isUnlawful {adoptedUnder23334 := false, violated := true, noticeByPublication := true} == false)

-- rule not under 23334, both notices (P01): must be a 23334 rule
#guard (isUnlawful {adoptedUnder23334 := false, violated := true, noticeBySign := true, noticeByPublication := true} == false)

-- not violated, both notices (P01): no violation
#guard (isUnlawful {adoptedUnder23334 := true, violated := false, noticeBySign := true, noticeByPublication := true} == false)

-- nothing (P01): nothing true
#guard (isUnlawful {} == false)

-- violated only (P01): no 23334 rule, no notice
#guard (isUnlawful {violated := true} == false)

end CaliforniaLaw.VEH.S23336
