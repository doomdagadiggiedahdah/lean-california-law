/-!
# Civil Code § 1940.2

Status: **passed**

## The law

Stats. 2017, Ch. 489, Sec. 3 (AB 291, 2017-18 session). In force from 2018-01-01.

**P01** (a) It is unlawful for a landlord to do any of the following for the purpose of influencing a tenant to vacate a dwelling:

**P02** (1) Engage in conduct that violates subdivision (a) of Section 484 of the Penal Code.

**P03** (2) Engage in conduct that violates Section 518 of the Penal Code.

**P04** (3) Use, or threaten to use, force, willful threats, or menacing conduct constituting a course of conduct that interferes with the tenant’s quiet enjoyment of the premises in violation of Section 1927 that would create an apprehension of harm in a reasonable person.

**P05** Nothing in this paragraph requires a tenant to be actually or constructively evicted in order to obtain relief.

**P06** (4) Commit a significant and intentional violation of Section 1954.

**P07** (5) Threaten to disclose information regarding or relating to the immigration or citizenship status of a tenant, occupant, or other person known to the landlord to be associated with a tenant or occupant.

**P08** This paragraph does not require a tenant to be actually or constructively evicted in order to obtain relief.

**P09** (b) A
tenant who prevails in a civil action, including an action in small claims court, to enforce his or her rights under this section is entitled to a civil penalty in an amount not to exceed two thousand dollars ($2,000) for each violation.

**P10** (c) An oral or written warning notice, given in good faith, regarding conduct by a tenant, occupant, or guest that violates, may violate, or violated the applicable rental agreement, rules, regulations, lease, or laws, is not a violation of this section.

**P11** An oral or written explanation of the rental agreement, rules, regulations, lease, or laws given in the normal course of business is not a violation of this section.

**P12** (d) This section does not enlarge or diminish a landlord’s right to terminate a tenancy pursuant to existing state or local law; nor does this section enlarge or diminish any ability of local government to regulate or enforce a
prohibition against a landlord’s harassment of a tenant.
-/

/-!
## Choices made where the text is open

- Is each separate act a separate "violation" for the $2,000 cap (P09)? I counted one violation per unlawful act, as the header says.
- Does the penalty depend on the prevailed action covering the specific violations counted? I assumed all unlawful acts in the case count once the tenant prevails.
- The good-faith warning and normal-course explanation exceptions (P10, P11) are read as removing the act from being a violation even if its kind and elements would otherwise match.
- Elements such as "significant and intentional" or "apprehension of harm in a reasonable person" are decided outside the model (one yes/no field), as the header says.
- Is the purpose-to-influence-vacating requirement (P01) read as applying to all five kinds, including (a)(5) immigration threats? I applied it to all.
-/

/-!
## Points a checker marked as unclear or missing

- P09 'for each violation' is read as one violation per listed act. The section doesn't say how to count violations, e.g. for a course of conduct under (a)(3).
- P10 needs the warning to be about conduct 'by a tenant, occupant, or guest' violating the agreement/rules/lease/laws. That, together with good faith, is folded into goodFaithWarning.
-/

namespace CaliforniaLaw.CIV.S1940_2

/-- Kind of landlord conduct listed in subdivision (a). -/
inductive ActKind where
  /-- (a)(1) P02: conduct violating Penal Code 484(a). -/
  | theftPC484a
  /-- (a)(2) P03: conduct violating Penal Code 518. -/
  | extortionPC518
  /-- (a)(3) P04: force, willful threats or menacing conduct, as a course of conduct interfering with quiet enjoyment (Section 1927), creating apprehension of harm in a reasonable person. -/
  | forceOrThreats
  /-- (a)(4) P06: significant and intentional violation of Section 1954. -/
  | violation1954
  /-- (a)(5) P07: threat to disclose immigration or citizenship status of a tenant, occupant, or known associate. -/
  | immigrationThreat
  /-- Any other conduct. -/
  | other
  deriving DecidableEq, Repr

/-- One act by the landlord. Each act is counted as one violation when unlawful. -/
structure Act where
  /-- Kind of conduct (P02-P07). -/
  kind : ActKind := ActKind.other
  /-- True if the conduct meets all the elements described for its kind (including whatever the cross-referenced section requires, "significant and intentional", or "creating apprehension of harm in a reasonable person"). Left as one yes/no because those are decided under other sections or by a court. -/
  elementsMet : Bool := false
  /-- True if the act was done for the purpose of influencing a tenant to vacate the dwelling (P01). -/
  toInfluenceVacate : Bool := false
  /-- True if the act is an oral or written warning notice about tenant/occupant/guest conduct that violates, may violate, or violated the lease, rules or laws, given in good faith (P10). -/
  goodFaithWarning : Bool := false
  /-- True if the act is an oral or written explanation of the rental agreement, rules, lease or laws given in the normal course of business (P11). -/
  normalExplanation : Bool := false
  deriving DecidableEq, Repr

structure Case where
  /-- The landlord's acts toward the tenant. -/
  acts : List Act := []
  /-- True if the tenant prevailed in a civil action (including small claims) to enforce rights under this section (P09). -/
  tenantPrevailed : Bool := false
  deriving DecidableEq, Repr

/-- Helper: one act is unlawful under subdivision (a).
"It is unlawful for a landlord to do any of the following for the purpose of influencing a tenant to vacate a dwelling: (1)...(5)".
"An oral or written warning notice, given in good faith, ... is not a violation of this section. An oral or written explanation of the rental agreement, rules, regulations, lease, or laws given in the normal course of business is not a violation of this section." -/
def actUnlawful (a : Act) : Bool :=
  a.kind != ActKind.other && a.elementsMet && a.toInfluenceVacate
    && !a.goodFaithWarning && !a.normalExplanation

/-- Number of acts that are unlawful under subdivision (a) (elements met, purpose to influence vacating, and not a good-faith warning or normal-course explanation). Does not cover eviction rights or local regulation (P12). -/
/- Quotation: see actUnlawful. Each unlawful act counts as one violation. -/
def violationCount (c : Case) : Nat :=
  (c.acts.filter actUnlawful).length

/-- Maximum total civil penalty in cents the tenant can get (P09): up to $2,000 (200000 cents) per violation; 0 if the tenant did not prevail. A court may award less; this is the cap only. Does not cover other remedies. -/
/- "A tenant who prevails in a civil action, including an action in small claims court, to enforce his or her rights under this section is entitled to a civil penalty in an amount not to exceed two thousand dollars ($2,000) for each violation." -/
def maxPenaltyCents (c : Case) : Nat :=
  if c.tenantPrevailed then 200000 * violationCount c else 0

#guard violationCount {} == 0
#guard violationCount { acts := [{ kind := ActKind.theftPC484a, elementsMet := true, toInfluenceVacate := true }] } == 1
#guard violationCount { acts := [{ kind := ActKind.immigrationThreat, elementsMet := true, toInfluenceVacate := true }] } == 1
#guard violationCount { acts := [{ kind := ActKind.other, elementsMet := true, toInfluenceVacate := true }] } == 0
#guard violationCount { acts := [{ kind := ActKind.forceOrThreats, elementsMet := false, toInfluenceVacate := true }] } == 0
#guard violationCount { acts := [{ kind := ActKind.forceOrThreats, elementsMet := true, toInfluenceVacate := false }] } == 0
#guard violationCount { acts := [{ kind := ActKind.violation1954, elementsMet := true, toInfluenceVacate := true, goodFaithWarning := true }] } == 0
#guard violationCount { acts := [{ kind := ActKind.extortionPC518, elementsMet := true, toInfluenceVacate := true, normalExplanation := true }] } == 0
#guard violationCount { acts := [{ kind := ActKind.extortionPC518, elementsMet := true, toInfluenceVacate := true }, { kind := ActKind.violation1954, elementsMet := true, toInfluenceVacate := true }, { kind := ActKind.other }] } == 2
#guard maxPenaltyCents { acts := [{ kind := ActKind.extortionPC518, elementsMet := true, toInfluenceVacate := true }, { kind := ActKind.violation1954, elementsMet := true, toInfluenceVacate := true }], tenantPrevailed := true } == 400000
#guard maxPenaltyCents { acts := [{ kind := ActKind.extortionPC518, elementsMet := true, toInfluenceVacate := true }] } == 0
#guard maxPenaltyCents { tenantPrevailed := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no acts (P01): nothing
#guard (violationCount {} == 0)

-- theft act (P01 P02): (a)(1)
#guard (violationCount {acts := [{kind := ActKind.theftPC484a, elementsMet := true, toInfluenceVacate := true}]} == 1)

-- extortion act (P01 P03): (a)(2)
#guard (violationCount {acts := [{kind := ActKind.extortionPC518, elementsMet := true, toInfluenceVacate := true}]} == 1)

-- force or threats (P01 P04): (a)(3)
#guard (violationCount {acts := [{kind := ActKind.forceOrThreats, elementsMet := true, toInfluenceVacate := true}]} == 1)

-- 1954 violation (P01 P06): (a)(4)
#guard (violationCount {acts := [{kind := ActKind.violation1954, elementsMet := true, toInfluenceVacate := true}]} == 1)

-- immigration threat (P01 P07): (a)(5)
#guard (violationCount {acts := [{kind := ActKind.immigrationThreat, elementsMet := true, toInfluenceVacate := true}]} == 1)

-- other conduct (P01): not listed
#guard (violationCount {acts := [{kind := ActKind.other, elementsMet := true, toInfluenceVacate := true}]} == 0)

-- no purpose to make vacate (P01): purpose required
#guard (violationCount {acts := [{kind := ActKind.theftPC484a, elementsMet := true}]} == 0)

-- elements not met (P01 P02): conduct must violate
#guard (violationCount {acts := [{kind := ActKind.extortionPC518, toInfluenceVacate := true}]} == 0)

-- good faith warning (P10): not a violation
#guard (violationCount {acts := [{kind := ActKind.forceOrThreats, elementsMet := true, toInfluenceVacate := true, goodFaithWarning := true}]} == 0)

-- normal explanation (P11): not a violation
#guard (violationCount {acts := [{kind := ActKind.violation1954, elementsMet := true, toInfluenceVacate := true, normalExplanation := true}]} == 0)

-- mixed list (P01 P10): theft and immigration threat count
#guard (violationCount {acts := [{kind := ActKind.theftPC484a, elementsMet := true, toInfluenceVacate := true}, {kind := ActKind.other, elementsMet := true, toInfluenceVacate := true}, {kind := ActKind.immigrationThreat, elementsMet := true, toInfluenceVacate := true}, {kind := ActKind.forceOrThreats, elementsMet := true, toInfluenceVacate := true, goodFaithWarning := true}]} == 2)

-- penalty one violation (P09): $2,000 per violation
#guard (maxPenaltyCents {acts := [{kind := ActKind.theftPC484a, elementsMet := true, toInfluenceVacate := true}], tenantPrevailed := true} == 200000)

-- penalty three violations (P09): 3 x $2,000
#guard (maxPenaltyCents {acts := [{kind := ActKind.theftPC484a, elementsMet := true, toInfluenceVacate := true}, {kind := ActKind.extortionPC518, elementsMet := true, toInfluenceVacate := true}, {kind := ActKind.immigrationThreat, elementsMet := true, toInfluenceVacate := true}], tenantPrevailed := true} == 600000)

-- two same-kind acts (P09): each act is a violation
#guard (maxPenaltyCents {acts := [{kind := ActKind.immigrationThreat, elementsMet := true, toInfluenceVacate := true}, {kind := ActKind.immigrationThreat, elementsMet := true, toInfluenceVacate := true}], tenantPrevailed := true} == 400000)

-- did not prevail (P09): must prevail
#guard (maxPenaltyCents {acts := [{kind := ActKind.theftPC484a, elementsMet := true, toInfluenceVacate := true}], tenantPrevailed := false} == 0)

-- prevailed but no violations (P09 P10): zero violations
#guard (maxPenaltyCents {acts := [{kind := ActKind.forceOrThreats, elementsMet := true, toInfluenceVacate := true, goodFaithWarning := true}], tenantPrevailed := true} == 0)

end CaliforniaLaw.CIV.S1940_2
