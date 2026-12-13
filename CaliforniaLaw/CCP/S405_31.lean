/-!
# Code of Civil Procedure § 405.31

Status: **passed**

## The law

Stats. 1992, Ch. 883, Sec. 2 (AB 3620, 1991-92 session). In force from 1993-01-01.

**P01** In proceedings under this chapter, the court shall order the notice expunged if the court finds that the pleading on which the notice is based does not contain a real property claim.

**P02** The court shall not order an undertaking to be given as a condition of expunging the notice where the court finds the pleading does not contain a real property claim.
-/

/-!
## Choices made where the text is open

- P02 does not repeat "in proceedings under this chapter". I applied the undertaking bar whenever the court finds no real property claim, whatever the underChapter field says. Should it also require the proceeding to be under this chapter?
- `undertakingRule` when the proceeding is not under this chapter but no real property claim is found: P02 is not expressly limited to proceedings under the chapter; left out.
-/

/-!
## Points a checker marked as unclear or missing

- undertakingRule ignores underChapter. P02 has no express chapter condition, so this is a fair reading; in practice both arise in the same proceeding.
-/

namespace CaliforniaLaw.CCP.S405_31

/-- Facts about a proceeding to expunge a notice of pendency of action (CCP 405.31). -/
structure Case where
  /-- P01: the proceeding is under this chapter. -/
  underChapter : Bool := true
  /-- P01-P02: the pleading on which the notice is based contains a real property claim (the court's finding; one yes/no field). -/
  pleadingContainsRealPropertyClaim : Bool := true
  deriving DecidableEq, Repr

/-- What this section says about requiring an undertaking (P02). -/
inductive UndertakingRule where
  /-- The court shall not order an undertaking as a condition of expunging. -/
  | prohibited
  /-- This section does not address it. -/
  | notAddressed
  deriving DecidableEq, Repr

/-- True if the court must order the notice expunged under this section (P01: no real property claim). False means this section does not require it, not that it is forbidden. -/
-- "In proceedings under this chapter, the court shall order the notice expunged if the
-- court finds that the pleading on which the notice is based does not contain a real
-- property claim."
def mustExpunge (c : Case) : Bool :=
  c.underChapter && !c.pleadingContainsRealPropertyClaim

/-- Whether this section bars an undertaking as a condition of expunging (P02). -/
-- "The court shall not order an undertaking to be given as a condition of expunging the
-- notice where the court finds the pleading does not contain a real property claim."
-- Plainest reading: P02 has no "under this chapter" condition, so only the finding matters.
def undertakingRule (c : Case) : UndertakingRule :=
  if c.pleadingContainsRealPropertyClaim then UndertakingRule.notAddressed
  else UndertakingRule.prohibited

#guard mustExpunge { underChapter := true, pleadingContainsRealPropertyClaim := false } == true
#guard mustExpunge { underChapter := true, pleadingContainsRealPropertyClaim := true } == false
#guard mustExpunge { underChapter := false, pleadingContainsRealPropertyClaim := false } == false
#guard mustExpunge {} == false
#guard undertakingRule { pleadingContainsRealPropertyClaim := false } == UndertakingRule.prohibited
#guard undertakingRule { pleadingContainsRealPropertyClaim := true } == UndertakingRule.notAddressed
#guard undertakingRule { underChapter := false, pleadingContainsRealPropertyClaim := false } == UndertakingRule.prohibited
#guard undertakingRule {} == UndertakingRule.notAddressed

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- under chapter, no real property claim (P01): shall order expunged
#guard (mustExpunge {underChapter := true, pleadingContainsRealPropertyClaim := false} == true)

-- under chapter, real property claim (P01): P01 condition not met
#guard (mustExpunge {underChapter := true, pleadingContainsRealPropertyClaim := true} == false)

-- not under chapter, no claim (P01): only in proceedings under this chapter
#guard (mustExpunge {underChapter := false, pleadingContainsRealPropertyClaim := false} == false)

-- not under chapter, claim (P01): neither condition
#guard (mustExpunge {underChapter := false, pleadingContainsRealPropertyClaim := true} == false)

-- defaults (P01): default pleading contains a claim
#guard (mustExpunge {} == false)

-- undertaking barred when no claim (P02): shall not order undertaking where no real property claim
#guard (undertakingRule {underChapter := true, pleadingContainsRealPropertyClaim := false} == UndertakingRule.prohibited)

-- undertaking not addressed when claim (P02): P02 applies only where no claim found
#guard (undertakingRule {underChapter := true, pleadingContainsRealPropertyClaim := true} == UndertakingRule.notAddressed)

-- undertaking default (P02): claim present by default
#guard (undertakingRule {} == UndertakingRule.notAddressed)

-- not under chapter, claim present: not addressed (P02): P02 condition not met
#guard (undertakingRule {underChapter := false, pleadingContainsRealPropertyClaim := true} == UndertakingRule.notAddressed)

-- no claim: both results together (P01 P02): expunge, no undertaking
#guard (mustExpunge {pleadingContainsRealPropertyClaim := false} && undertakingRule {pleadingContainsRealPropertyClaim := false} == UndertakingRule.prohibited)

-- claim: neither result (P01 P02): section silent
#guard (!(mustExpunge {pleadingContainsRealPropertyClaim := true}) && undertakingRule {pleadingContainsRealPropertyClaim := true} == UndertakingRule.notAddressed)

-- no claim, explicitly under chapter, via decide (P02): P02 bar
#guard (decide (undertakingRule {underChapter := true, pleadingContainsRealPropertyClaim := false} = UndertakingRule.prohibited))

end CaliforniaLaw.CCP.S405_31
