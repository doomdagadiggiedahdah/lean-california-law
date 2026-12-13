/-!
# Vehicle Code § 22439

Status: **passed**

## The law

Stats. 2024, Ch. 631, Sec. 3 (SB 1297, 2023-24 session). In force from 2025-01-01.

**P01** (a) A designated jurisdiction shall offer a diversion program for indigent speed safety system violation recipients, to perform community service in lieu of paying the penalty for a speed system violation.

**P02** (b) A designated jurisdiction shall offer the ability for indigent speed safety system violation recipients to pay applicable fines and penalties over a period of time under a payment plan with monthly installments of no more than twenty-five dollars ($25) and shall limit the processing fee to participate in a payment plan to five dollars ($5) or less.

**P03** (c) Notwithstanding subdivisions (a) and (b), a
designated jurisdiction shall reduce the applicable fines and penalties by 80
percent for indigent persons, and by 50 percent for individuals up to 250 percent above the federal poverty level.

**P04** (d) The person may demonstrate that they are indigent or make up to 250 percent above the poverty level or less by providing either of the following information, as applicable:

**P05** (1) Proof of income from a pay stub or another form of proof of earnings, such as a bank statement, that shows that the person meets the income criteria set forth in subdivision (b) of Section 68632 of the Government Code, subject to review and approval by the processing agency or its designee.

**P06** The processing agency or its designee shall not unreasonably withhold its approval.

**P07** (2) Proof of receipt of benefits under the
programs described in subdivision (a) of Section 68632 of the Government Code, including, but not limited to, an electronic benefits transfer card or another card, subject to review and approval by the processing agency.

**P08** The processing agency or its designee shall not unreasonably withhold its approval.
-/

/-!
## Choices made where the text is open

- "Up to 250 percent above the federal poverty level" is read as income of at most 250 percent of the level (as the header does). It could instead mean 250 percent above the level, which is 350 percent of it.
- "Notwithstanding subdivisions (a) and (b)" is unclear. It may mean the percentage reduction replaces the diversion program and payment plan, or applies alongside them. They are modelled independently.
- Diversion and the payment plan are offered only to indigent persons, as (a) and (b) say. The 50 percent tier gets only the reduction.
- Demonstrating eligibility is read as: proof offered, and the agency either approved it or refused it unreasonably. An indigent person who offers no proof gets nothing.
- Anyone who is in fact indigent gets the 80 percent tier, whatever their income percentage.
- "up to 250 percent above the federal poverty level" could mean income up to 350 percent of the level; the header fixes the reading as at most 250 percent, so tests follow the header, but the boundary is a reading choice.
-/

/-!
## Points a checker marked as unclear or missing

- 'up to 250 percent above the federal poverty level' could mean income up to 350% of the poverty level. The code reads it as at most 250% of the poverty level.
- The code requires proof to be offered and approved (or unreasonably refused) before any duty arises. P04 says the person 'may demonstrate' by that proof, so making proof a precondition is a fair reading.
- An indigent person gets 80%, not 50%, even if their income is also at or below 250%. That fits P03.
-/

namespace CaliforniaLaw.VEH.S22439

/-- One recipient of a speed safety system violation. -/
structure Case where
  /-- The jurisdiction processing the violation is a "designated jurisdiction". All duties in the
  section fall only on such a jurisdiction (P01-P03). -/
  isDesignatedJurisdiction : Bool := true
  /-- In fact, the person is indigent: meets the income criteria of Gov. Code 68632(b) or receives
  benefits under the programs in Gov. Code 68632(a). Independent of any proof offered (P01, P04-P07). -/
  isIndigent : Bool := false
  /-- The person's income as a whole-number percent of the federal poverty level (for example 250
  means income equal to 2.5 times the poverty level). The section's "up to 250 percent above the
  federal poverty level" is read here as income of at most 250 percent of the level (P03, P04). -/
  incomePercentOfPovertyLevel : Nat := 1000
  /-- The person offered proof: a pay stub or other proof of earnings, or proof of receipt of benefits
  such as an EBT card (P04, P05, P07). -/
  proofOffered : Bool := false
  /-- The processing agency or its designee approved the proof (P05, P07). -/
  agencyApprovedProof : Bool := false
  /-- If the agency did not approve, its refusal was unreasonable (P06, P08). -/
  refusalWasUnreasonable : Bool := false
  deriving DecidableEq, Repr

-- "The person may demonstrate that they are indigent or make up to 250 percent above the poverty
-- level or less by providing either of the following ... proof of income ... subject to review and
-- approval ... shall not unreasonably withhold its approval." (P04-P08)
-- Helper: designated jurisdiction, qualifying (indigent or income <= 250), proof offered, and
-- approved or unreasonably refused.
def isEligible (c : Case) : Bool :=
  c.isDesignatedJurisdiction
    && (c.isIndigent || decide (c.incomePercentOfPovertyLevel ≤ 250))
    && c.proofOffered
    && (c.agencyApprovedProof || c.refusalWasUnreasonable)

/-- Percent by which the jurisdiction must reduce fines and penalties: 80 if the person is indigent,
50 if not indigent but income is at most 250 percent of the poverty level, else 0. Requires a
designated jurisdiction and that the person demonstrated eligibility (proof offered and either
approved or unreasonably refused) (P03-P08). Does NOT give a dollar amount. -/
-- "a designated jurisdiction shall reduce the applicable fines and penalties by 80 percent for
-- indigent persons, and by 50 percent for individuals up to 250 percent above the federal poverty
-- level." (P03)
-- Reading: indigent -> 80, otherwise income <= 250 -> 50 (see the open points above).
def reductionPercent (c : Case) : Nat :=
  if isEligible c then (if c.isIndigent then 80 else 50) else 0

/-- Whether the jurisdiction must offer this person a community-service diversion program in lieu of
paying the penalty (P01): indigent person, designated jurisdiction, eligibility demonstrated
as above. -/
-- "A designated jurisdiction shall offer a diversion program for indigent speed safety system
-- violation recipients, to perform community service in lieu of paying the penalty" (P01)
def mustOfferDiversion (c : Case) : Bool :=
  isEligible c && c.isIndigent

/-- Maximum monthly payment-plan installment in cents (P02): `some 2500` for an eligible indigent
person in a designated jurisdiction, `none` if the section sets no such cap for them. -/
-- "payment plan with monthly installments of no more than twenty-five dollars ($25)" (P02)
def maxMonthlyInstallmentCents (c : Case) : Option Nat :=
  if isEligible c && c.isIndigent then some 2500 else none

/-- Maximum processing fee in cents to join the payment plan (P02): `some 500` for an eligible
indigent person in a designated jurisdiction, `none` if no cap applies. -/
-- "shall limit the processing fee to participate in a payment plan to five dollars ($5) or less" (P02)
def maxPlanFeeCents (c : Case) : Option Nat :=
  if isEligible c && c.isIndigent then some 500 else none

#guard reductionPercent { isIndigent := true, proofOffered := true, agencyApprovedProof := true } == 80
#guard reductionPercent { incomePercentOfPovertyLevel := 250, proofOffered := true, agencyApprovedProof := true } == 50
#guard reductionPercent { incomePercentOfPovertyLevel := 251, proofOffered := true, agencyApprovedProof := true } == 0
#guard reductionPercent { incomePercentOfPovertyLevel := 249, proofOffered := true, agencyApprovedProof := true } == 50
#guard reductionPercent { isIndigent := true } == 0
#guard reductionPercent { isIndigent := true, proofOffered := true, refusalWasUnreasonable := true } == 80
#guard reductionPercent { isIndigent := true, proofOffered := true } == 0
#guard reductionPercent { isDesignatedJurisdiction := false, isIndigent := true, proofOffered := true, agencyApprovedProof := true } == 0
#guard mustOfferDiversion { isIndigent := true, proofOffered := true, agencyApprovedProof := true } == true
#guard mustOfferDiversion { incomePercentOfPovertyLevel := 100, proofOffered := true, agencyApprovedProof := true } == false
#guard maxMonthlyInstallmentCents { isIndigent := true, proofOffered := true, agencyApprovedProof := true } == some 2500
#guard maxMonthlyInstallmentCents { proofOffered := true, agencyApprovedProof := true } == none
#guard maxPlanFeeCents { isIndigent := true, proofOffered := true, agencyApprovedProof := true } == some 500
#guard maxPlanFeeCents { isIndigent := true } == none

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- indigent, proof approved (P03 P04 P05): 80 percent for indigent
#guard (reductionPercent {isIndigent := true, proofOffered := true, agencyApprovedProof := true} == 80)

-- indigent with low income percent (P03): indigent takes 80, not 50
#guard (reductionPercent {isIndigent := true, incomePercentOfPovertyLevel := 100, proofOffered := true, agencyApprovedProof := true} == 80)

-- income 250 percent (P03 P04): at the limit
#guard (reductionPercent {incomePercentOfPovertyLevel := 250, proofOffered := true, agencyApprovedProof := true} == 50)

-- income 249 percent (P03): under the limit
#guard (reductionPercent {incomePercentOfPovertyLevel := 249, proofOffered := true, agencyApprovedProof := true} == 50)

-- income 251 percent (P03): over the limit
#guard (reductionPercent {incomePercentOfPovertyLevel := 251, proofOffered := true, agencyApprovedProof := true} == 0)

-- indigent, no proof (P04): not demonstrated
#guard (reductionPercent {isIndigent := true} == 0)

-- indigent, proof reasonably refused (P05 P06): not approved
#guard (reductionPercent {isIndigent := true, proofOffered := true} == 0)

-- indigent, proof unreasonably refused (P06 P08): approval may not be unreasonably withheld
#guard (reductionPercent {isIndigent := true, proofOffered := true, refusalWasUnreasonable := true} == 80)

-- not designated jurisdiction (P03): duty only on designated jurisdiction
#guard (reductionPercent {isDesignatedJurisdiction := false, isIndigent := true, proofOffered := true, agencyApprovedProof := true} == 0)

-- diversion for indigent (P01): community service diversion
#guard (mustOfferDiversion {isIndigent := true, proofOffered := true, agencyApprovedProof := true} == true)

-- no diversion for 200 percent non-indigent (P01): only indigent
#guard (mustOfferDiversion {incomePercentOfPovertyLevel := 200, proofOffered := true, agencyApprovedProof := true} == false)

-- no diversion, not designated (P01): only designated jurisdictions
#guard (mustOfferDiversion {isDesignatedJurisdiction := false, isIndigent := true, proofOffered := true, agencyApprovedProof := true} == false)

-- installment cap indigent (P02): $25
#guard (maxMonthlyInstallmentCents {isIndigent := true, proofOffered := true, agencyApprovedProof := true} == some 2500)

-- installment cap non-indigent 200 percent (P02): plan only for indigent
#guard (maxMonthlyInstallmentCents {incomePercentOfPovertyLevel := 200, proofOffered := true, agencyApprovedProof := true} == (none : Option Nat))

-- installment cap not designated (P02): only designated jurisdictions
#guard (maxMonthlyInstallmentCents {isDesignatedJurisdiction := false, isIndigent := true, proofOffered := true, agencyApprovedProof := true} == (none : Option Nat))

-- fee cap indigent (P02): $5
#guard (maxPlanFeeCents {isIndigent := true, proofOffered := true, agencyApprovedProof := true} == some 500)

-- fee cap indigent unreasonable refusal (P02 P08): eligibility demonstrated
#guard (maxPlanFeeCents {isIndigent := true, proofOffered := true, refusalWasUnreasonable := true} == some 500)

-- fee cap indigent no proof (P02 P04): not demonstrated
#guard (maxPlanFeeCents {isIndigent := true} == (none : Option Nat))

end CaliforniaLaw.VEH.S22439
