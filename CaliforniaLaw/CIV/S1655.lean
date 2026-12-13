/-!
# Civil Code § 1655

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** Stipulations which are necessary to make a contract reasonable, or conformable to usage, are implied, in respect to matters concerning which the contract manifests no contrary intention.
-/

/-!
## Choices made where the text is open

- "necessary", "reasonable" and "usage" are left to a court; the rule takes them as given facts.
- "or" read as either kind of necessity suffices; "contrary intention" defeats both.
-/

namespace CaliforniaLaw.CIV.S1655

/-- Facts about one possible implied stipulation in a contract. -/
structure Case where
  /-- The stipulation is necessary to make the contract reasonable (P01). -/
  necessaryForReasonableness : Bool := false
  /-- The stipulation is necessary to make the contract conformable to usage (P01). -/
  necessaryForConformityToUsage : Bool := false
  /-- The contract manifests a contrary intention on the matter the stipulation concerns (P01). -/
  contraryIntentionManifested : Bool := false
  deriving DecidableEq, Repr

/-- True when the stipulation is implied in the contract (P01).
Does NOT decide whether it is in fact necessary; that is given by the fields. -/
/- "Stipulations which are necessary to make a contract reasonable, or conformable to usage, are implied, in respect to
   matters concerning which the contract manifests no contrary intention."
   "or": either necessity suffices. "no contrary intention" is a condition on the matter. -/
def stipulationImplied (c : Case) : Bool :=
  (c.necessaryForReasonableness || c.necessaryForConformityToUsage) && !c.contraryIntentionManifested

#guard stipulationImplied {} == false
#guard stipulationImplied { necessaryForReasonableness := true } == true
#guard stipulationImplied { necessaryForConformityToUsage := true } == true
#guard stipulationImplied { necessaryForReasonableness := true, necessaryForConformityToUsage := true } == true
#guard stipulationImplied { necessaryForReasonableness := true, contraryIntentionManifested := true } == false
#guard stipulationImplied { necessaryForConformityToUsage := true, contraryIntentionManifested := true } == false
#guard stipulationImplied { contraryIntentionManifested := true } == false
#guard stipulationImplied { necessaryForReasonableness := true, necessaryForConformityToUsage := true, contraryIntentionManifested := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- Necessary for reasonableness, no contrary intent (P01): implied
#guard (stipulationImplied { necessaryForReasonableness := true } == true)

-- Necessary for usage, no contrary intent (P01): implied
#guard (stipulationImplied { necessaryForConformityToUsage := true } == true)

-- Both necessities, no contrary intent (P01): implied
#guard (stipulationImplied { necessaryForReasonableness := true, necessaryForConformityToUsage := true } == true)

-- Not necessary (P01): only necessary stipulations implied
#guard (stipulationImplied {} == false)

-- Reasonableness but contrary intent (P01): contract manifests contrary intention
#guard (stipulationImplied { necessaryForReasonableness := true, contraryIntentionManifested := true } == false)

-- Usage but contrary intent (P01): contrary intention
#guard (stipulationImplied { necessaryForConformityToUsage := true, contraryIntentionManifested := true } == false)

-- Both but contrary intent (P01): contrary intention
#guard (stipulationImplied { necessaryForReasonableness := true, necessaryForConformityToUsage := true, contraryIntentionManifested := true } == false)

-- Not necessary, contrary intent (P01): neither necessary nor allowed
#guard (stipulationImplied { contraryIntentionManifested := true } == false)

-- Reasonableness (decide form) (P01): implied
#guard (decide (stipulationImplied { necessaryForReasonableness := true, contraryIntentionManifested := false } = true))

-- Usage with explicit false fields (P01): implied
#guard (stipulationImplied { necessaryForReasonableness := false, necessaryForConformityToUsage := true, contraryIntentionManifested := false } == true)

-- Explicit all false (P01): not necessary
#guard (stipulationImplied { necessaryForReasonableness := false, necessaryForConformityToUsage := false, contraryIntentionManifested := false } == false)

-- Usage, contrary intent (decide form) (P01): contrary intention
#guard (decide (stipulationImplied { necessaryForConformityToUsage := true, contraryIntentionManifested := true } = false))

end CaliforniaLaw.CIV.S1655
