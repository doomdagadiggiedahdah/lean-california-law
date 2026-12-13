/-!
# Commercial Code § 2720

Status: **passed**

## The law

Stats. 1963, Ch. 819. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** Unless the contrary intention clearly appears, expressions of “cancellation” or “rescission” of the contract or the like shall not be construed as a renunciation or discharge of any claim in damages for an antecedent breach.
-/

/-!
## Choices made where the text is open

- Whether a contrary intention "clearly appears" is a court question; it is taken as an input fact.
- "or the like" (expressions similar to cancellation or rescission) is left to the caller through `expressedCancellationOrRescission`.
- Whether the function should report the claim as surviving when there was an antecedent breach but no expression of cancellation or rescission at all: the section only governs how such expressions are construed.
-/

/-!
## Points a checker marked as unclear or missing

- When a contrary intention clearly appears, the code returns false (does not survive). The text only removes the protective rule; it does not itself say the claim is discharged. A Bool output has to pick one answer, and this is a fair one.
- With no cancellation expression or no antecedent breach, the code returns false. The section does not apply there. This is a scope convention stated in the docstring.
-/

namespace CaliforniaLaw.COM.S2720

/-- Facts about one contract in which a party has expressed cancellation or rescission. -/
structure Case where
  /-- The contract was cancelled or rescinded, or the parties used a similar expression (P01). -/
  expressedCancellationOrRescission : Bool := false
  /-- There was an antecedent breach of the contract giving rise to a damages claim (P01). -/
  antecedentBreach : Bool := false
  /-- A contrary intention clearly appears, i.e. that the expression was meant to renounce or discharge the damages claim (P01). -/
  contraryIntentionClearlyAppears : Bool := false
  deriving DecidableEq, Repr

/-- Whether the claim in damages for the antecedent breach survives, i.e. the expression is NOT construed as a renunciation or discharge of it (P01). False if there is no such claim or the contrary intention clearly appears. Does NOT cover the amount of damages or other remedies. -/
/- P01: "Unless the contrary intention clearly appears, expressions of "cancellation" or "rescission" of the contract or the like shall not be construed as a renunciation or discharge of any claim in damages for an antecedent breach."
   The "unless" attaches to the whole rule: a clear contrary intention removes the protection. -/
def damagesClaimSurvives (c : Case) : Bool :=
  c.expressedCancellationOrRescission && c.antecedentBreach && !c.contraryIntentionClearlyAppears

#guard damagesClaimSurvives { expressedCancellationOrRescission := true, antecedentBreach := true } == true
#guard damagesClaimSurvives { expressedCancellationOrRescission := true, antecedentBreach := true, contraryIntentionClearlyAppears := true } == false
#guard damagesClaimSurvives { expressedCancellationOrRescission := true } == false
#guard damagesClaimSurvives { antecedentBreach := true } == false
#guard damagesClaimSurvives {} == false
#guard damagesClaimSurvives { contraryIntentionClearlyAppears := true } == false
#guard damagesClaimSurvives { expressedCancellationOrRescission := true, contraryIntentionClearlyAppears := true } == false
#guard damagesClaimSurvives { antecedentBreach := true, contraryIntentionClearlyAppears := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- cancellation after breach, no contrary intent (P01): cancellation not construed as discharge
#guard (damagesClaimSurvives {expressedCancellationOrRescission := true, antecedentBreach := true} == true)

-- cancellation after breach, contrary intent (P01): contrary intention clearly appears
#guard (damagesClaimSurvives {expressedCancellationOrRescission := true, antecedentBreach := true, contraryIntentionClearlyAppears := true} == false)

-- cancellation, no breach (P01): no antecedent breach claim
#guard (damagesClaimSurvives {expressedCancellationOrRescission := true, antecedentBreach := false} == false)

-- cancellation, no breach, contrary intent (P01): no claim and contrary intent
#guard (damagesClaimSurvives {expressedCancellationOrRescission := true, antecedentBreach := false, contraryIntentionClearlyAppears := true} == false)

-- rescission after breach, explicit no contrary (P01): rescission likewise not a discharge
#guard (decide (damagesClaimSurvives {expressedCancellationOrRescission := true, antecedentBreach := true, contraryIntentionClearlyAppears := false} = true))

-- rescission with clear renunciation (P01): unless contrary intention clearly appears
#guard (decide (damagesClaimSurvives {expressedCancellationOrRescission := true, antecedentBreach := true, contraryIntentionClearlyAppears := true} = false))

-- no breach, explicit (P01): no claim exists
#guard (decide (damagesClaimSurvives {expressedCancellationOrRescission := true, antecedentBreach := false, contraryIntentionClearlyAppears := false} = false))

-- similar expression after breach (P01): 'or the like' expressions also not a discharge
#guard (damagesClaimSurvives {antecedentBreach := true, expressedCancellationOrRescission := true, contraryIntentionClearlyAppears := false} == true)

-- contrary intent, field order varied (P01): contrary intention controls
#guard (damagesClaimSurvives {contraryIntentionClearlyAppears := true, antecedentBreach := true, expressedCancellationOrRescission := true} == false)

-- contrary intent, no breach, order varied (P01): no claim
#guard (damagesClaimSurvives {contraryIntentionClearlyAppears := true, expressedCancellationOrRescission := true} == false)

-- negated check survives (P01): claim survives
#guard (!(damagesClaimSurvives {expressedCancellationOrRescission := true, antecedentBreach := true}) == false)

-- negated check discharged (P01): claim discharged by clear contrary intention
#guard (!(damagesClaimSurvives {expressedCancellationOrRescission := true, antecedentBreach := true, contraryIntentionClearlyAppears := true}) == true)

end CaliforniaLaw.COM.S2720
