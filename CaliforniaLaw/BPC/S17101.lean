/-!
# Business and Professions Code § 17101

Status: **passed**

## The law

Stats. 1941, Ch. 526. In force from between 1941-01-01 and 1943-01-01 (exact day not in files).

**P01** In the prosecution of any person as officer, director or agent, it is sufficient to allege and prove the unlawful intent of the person, firm or corporation for which he acts.
-/

/-!
## Choices made where the text is open

- "Sufficient to allege and prove": I read it as requiring both allegation and proof of the principal's intent. Please confirm.
- Whether "sufficient" also displaces any need to show the defendant's own intent is left as the plain reading (principal's intent is enough for the intent element).
-/

/-!
## Points a checker marked as unclear or missing

- P01 'allege and prove' is read as requiring both allegation and proof of the principal's intent; the code requires both, which is a fair reading of the conjunctive phrase.
- 'sufficient' means proving the principal's intent is enough, not the only way. The code returns false when the principal's intent was not shown, which only means this route was not used; it does not decide whether the defendant's own intent was shown, and that is outside this section.
-/

namespace CaliforniaLaw.BPC.S17101

/-- Facts about a prosecution under the chapter (P01). -/
structure Case where
  /-- The defendant is prosecuted as an officer, director or agent of a person, firm or corporation (P01). -/
  prosecutedAsOfficerDirectorOrAgent : Bool := false
  /-- The prosecution alleged the unlawful intent of the person, firm or corporation for which the defendant acts (P01). -/
  allegedPrincipalIntent : Bool := false
  /-- The prosecution proved the unlawful intent of the person, firm or corporation for which the defendant acts (P01). -/
  provedPrincipalIntent : Bool := false
  deriving DecidableEq, Repr

/-- True if the intent element is sufficiently alleged and proved by showing the principal's unlawful intent rather than the defendant's own (P01). Does not cover other elements of the offense or guilt. -/
-- "In the prosecution of any person as officer, director or agent, it is sufficient to
-- allege and prove the unlawful intent of the person, firm or corporation for which he acts."
-- Reading: both allegation AND proof are needed ("allege and prove").
def intentSufficient (c : Case) : Bool :=
  c.prosecutedAsOfficerDirectorOrAgent && c.allegedPrincipalIntent && c.provedPrincipalIntent

#guard intentSufficient { prosecutedAsOfficerDirectorOrAgent := true, allegedPrincipalIntent := true, provedPrincipalIntent := true } = true
#guard intentSufficient { prosecutedAsOfficerDirectorOrAgent := true, allegedPrincipalIntent := true, provedPrincipalIntent := false } = false
#guard intentSufficient { prosecutedAsOfficerDirectorOrAgent := true, allegedPrincipalIntent := false, provedPrincipalIntent := true } = false
#guard intentSufficient { prosecutedAsOfficerDirectorOrAgent := false, allegedPrincipalIntent := true, provedPrincipalIntent := true } = false
#guard intentSufficient {} = false
#guard intentSufficient { prosecutedAsOfficerDirectorOrAgent := true } = false
#guard intentSufficient { allegedPrincipalIntent := true } = false
#guard intentSufficient { provedPrincipalIntent := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- agent, alleged and proved (P01): sufficient to allege and prove principal's intent
#guard (intentSufficient {prosecutedAsOfficerDirectorOrAgent := true, allegedPrincipalIntent := true, provedPrincipalIntent := true} == true)

-- agent, alleged only (P01): must both allege and prove
#guard (intentSufficient {prosecutedAsOfficerDirectorOrAgent := true, allegedPrincipalIntent := true, provedPrincipalIntent := false} == false)

-- agent, proved only (P01): must both allege and prove
#guard (intentSufficient {prosecutedAsOfficerDirectorOrAgent := true, allegedPrincipalIntent := false, provedPrincipalIntent := true} == false)

-- agent, neither (P01): nothing alleged or proved
#guard (intentSufficient {prosecutedAsOfficerDirectorOrAgent := true} == false)

-- not as agent, alleged and proved (P01): rule only applies to prosecution as officer, director or agent
#guard (intentSufficient {prosecutedAsOfficerDirectorOrAgent := false, allegedPrincipalIntent := true, provedPrincipalIntent := true} == false)

-- not as agent, alleged only (P01): not agent and not proved
#guard (intentSufficient {allegedPrincipalIntent := true} == false)

-- not as agent, proved only (P01): not agent and not alleged
#guard (intentSufficient {provedPrincipalIntent := true} == false)

-- all defaults (P01): nothing applies
#guard (intentSufficient {} == false)

-- full case via decide (P01): same as first, field order changed
#guard (decide (intentSufficient {provedPrincipalIntent := true, allegedPrincipalIntent := true, prosecutedAsOfficerDirectorOrAgent := true} = true))

-- dropping allegation flips result (P01): allegation is required
#guard (intentSufficient {prosecutedAsOfficerDirectorOrAgent := true, allegedPrincipalIntent := true, provedPrincipalIntent := true} != intentSufficient {prosecutedAsOfficerDirectorOrAgent := true, provedPrincipalIntent := true})

-- dropping proof flips result (P01): proof is required
#guard (intentSufficient {prosecutedAsOfficerDirectorOrAgent := true, allegedPrincipalIntent := true, provedPrincipalIntent := true} != intentSufficient {prosecutedAsOfficerDirectorOrAgent := true, allegedPrincipalIntent := true})

-- dropping agent capacity flips result (P01): rule limited to officer, director or agent
#guard (intentSufficient {prosecutedAsOfficerDirectorOrAgent := true, allegedPrincipalIntent := true, provedPrincipalIntent := true} != intentSufficient {allegedPrincipalIntent := true, provedPrincipalIntent := true})

end CaliforniaLaw.BPC.S17101
