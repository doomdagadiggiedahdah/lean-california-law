/-!
# Code of Civil Procedure § 454

Status: **passed**

## The law

Stats. 1939, Ch. 63. In force from between 1939-01-01 and 1941-01-01 (exact day not in files).

**P01** It is not necessary for a party to set forth in a pleading the items of an account therein alleged, but he must deliver to the adverse party, within ten days after a demand thereof in writing, a copy of the account, or be precluded from giving evidence thereof.

**P02** The court or judge thereof may order a further account when the one delivered is too general, or is defective in any particular.

**P03** If the pleading is verified the account must be verified by the affidavit of the party to the effect that he believes it to be true; or if the facts are within the personal knowledge of the agent or attorney for the party, or the party is not
within the county where the attorney has his office or from some cause unable to make the affidavit, by the affidavit of the agent or attorney.
-/

/-!
## Choices made where the text is open

- Does "within ten days after a demand" include day 10? I read it as yes (delivery on day 10 is timely, day 11 is late).
- In P03 the agent/attorney affidavit is allowed when facts are in the agent's knowledge, OR the party is outside the county, OR the party is otherwise unable. I read these as three alternatives. It could instead be read as "facts within knowledge" only, with the other two attaching to the attorney's office location.
- Whether the account is "too general or defective" and whether a further account is ordered is left to the court (P02), so it is not modelled.
- Is the preclusion absolute, or can the court relieve a party from it? The text does not say; I treated it as absolute.
-/

/-!
## Points a checker marked as unclear or missing

- P02 (the court's discretion to order a further account when the delivered one is too general or defective) is not modelled. Whether a delivered but defective account still avoids preclusion cannot be expressed.
-/

namespace CaliforniaLaw.CCP.S454

/-- Facts about an account alleged in a pleading (P01-P03). -/
structure Case where
  /-- The adverse party made a written demand for a copy of the account (P01). -/
  writtenDemandMade : Bool := false
  /-- Days from the written demand until the party delivered a copy of the account; none if never delivered (P01). -/
  daysUntilDelivered : Option Nat := none
  /-- The pleading is verified (P03). -/
  pleadingVerified : Bool := false
  /-- The account was verified by the party's affidavit that they believe it to be true (P03). -/
  verifiedByPartyAffidavit : Bool := false
  /-- The facts are within the personal knowledge of the party's agent or attorney (P03). -/
  factsKnownToAgentOrAttorney : Bool := false
  /-- The party is not within the county where the attorney has their office (P03). -/
  partyOutsideAttorneyCounty : Bool := false
  /-- The party is from some other cause unable to make the affidavit (P03). -/
  partyUnableToMakeAffidavit : Bool := false
  /-- The account was verified by the affidavit of the agent or attorney (P03). -/
  verifiedByAgentOrAttorneyAffidavit : Bool := false
  deriving DecidableEq, Repr

/- "he must deliver to the adverse party, within ten days after a demand thereof in writing, a
   copy of the account, or be precluded from giving evidence thereof."
   Day 10 is still within ten days; day 11 is late. No demand means no duty. -/
/-- True if the party is precluded from giving evidence of the account because it was not delivered within ten days after a written demand (P01). It does NOT cover further-account orders (P02) or verification (P03). -/
def precludedFromEvidence (c : Case) : Bool :=
  c.writtenDemandMade &&
    (match c.daysUntilDelivered with
     | none => true
     | some d => decide (10 < d))

/- "If the pleading is verified the account must be verified by the affidavit of the party to the
   effect that he believes it to be true; or if the facts are within the personal knowledge of the
   agent or attorney for the party, or the party is not within the county where the attorney has
   his office or from some cause unable to make the affidavit, by the affidavit of the agent or
   attorney."
   Reading: the three conditions are alternatives; any one allows the agent/attorney affidavit. -/
/-- True if the delivered account meets the verification rule in P03 (affidavit of the party, or of the agent or attorney in the stated situations). True also if the pleading is not verified. It does NOT cover delivery timing. -/
def accountVerificationSatisfied (c : Case) : Bool :=
  !c.pleadingVerified || c.verifiedByPartyAffidavit ||
    (c.verifiedByAgentOrAttorneyAffidavit &&
      (c.factsKnownToAgentOrAttorney || c.partyOutsideAttorneyCounty || c.partyUnableToMakeAffidavit))

-- Tests
#guard precludedFromEvidence {} = false
#guard precludedFromEvidence { writtenDemandMade := true } = true
#guard precludedFromEvidence { writtenDemandMade := true, daysUntilDelivered := some 10 } = false
#guard precludedFromEvidence { writtenDemandMade := true, daysUntilDelivered := some 11 } = true
#guard precludedFromEvidence { writtenDemandMade := true, daysUntilDelivered := some 9 } = false
#guard precludedFromEvidence { writtenDemandMade := true, daysUntilDelivered := some 0 } = false
#guard accountVerificationSatisfied {} = true
#guard accountVerificationSatisfied { pleadingVerified := true } = false
#guard accountVerificationSatisfied { pleadingVerified := true, verifiedByPartyAffidavit := true } = true
#guard accountVerificationSatisfied { pleadingVerified := true, verifiedByAgentOrAttorneyAffidavit := true } = false
#guard accountVerificationSatisfied { pleadingVerified := true, verifiedByAgentOrAttorneyAffidavit := true,factsKnownToAgentOrAttorney := true } = true
#guard accountVerificationSatisfied { pleadingVerified := true, verifiedByAgentOrAttorneyAffidavit := true,partyOutsideAttorneyCounty := true } = true
#guard accountVerificationSatisfied { pleadingVerified := true, verifiedByAgentOrAttorneyAffidavit := true,partyUnableToMakeAffidavit := true } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no demand, never delivered (P01): preclusion follows only a written demand
#guard (precludedFromEvidence {} == false)

-- no demand, delivered day 30 (P01): no written demand made
#guard (precludedFromEvidence {daysUntilDelivered := some 30} == false)

-- demand, never delivered (P01): not delivered within ten days
#guard (precludedFromEvidence {writtenDemandMade := true} == true)

-- demand, delivered day 10 (P01): within ten days includes day ten
#guard (precludedFromEvidence {writtenDemandMade := true, daysUntilDelivered := some 10} == false)

-- demand, delivered day 9 (P01): within ten days
#guard (precludedFromEvidence {writtenDemandMade := true, daysUntilDelivered := some 9} == false)

-- demand, delivered day 11 (P01): after ten days
#guard (precludedFromEvidence {writtenDemandMade := true, daysUntilDelivered := some 11} == true)

-- demand, delivered day 0 (P01): delivered at once
#guard (precludedFromEvidence {writtenDemandMade := true, daysUntilDelivered := some 0} == false)

-- pleading not verified (P03): verification needed only if pleading verified
#guard (accountVerificationSatisfied {} == true)

-- verified pleading, party affidavit (P03): party's affidavit of belief
#guard (accountVerificationSatisfied {pleadingVerified := true, verifiedByPartyAffidavit := true} == true)

-- verified pleading, no affidavit (P03): account must be verified
#guard (accountVerificationSatisfied {pleadingVerified := true} == false)

-- agent affidavit, facts known to agent (P03): personal-knowledge case allows agent affidavit
#guard (accountVerificationSatisfied {pleadingVerified := true, factsKnownToAgentOrAttorney := true, verifiedByAgentOrAttorneyAffidavit := true} == true)

-- attorney affidavit, party out of county (P03): party not in attorney's county
#guard (accountVerificationSatisfied {pleadingVerified := true, partyOutsideAttorneyCounty := true, verifiedByAgentOrAttorneyAffidavit := true} == true)

-- attorney affidavit, party unable (P03): party unable from some cause
#guard (accountVerificationSatisfied {pleadingVerified := true, partyUnableToMakeAffidavit := true, verifiedByAgentOrAttorneyAffidavit := true} == true)

-- agent affidavit with no permitting condition (P03): agent affidavit allowed only in stated situations
#guard (accountVerificationSatisfied {pleadingVerified := true, verifiedByAgentOrAttorneyAffidavit := true} == false)

-- condition present but no affidavit (P03): still needs an affidavit
#guard (accountVerificationSatisfied {pleadingVerified := true, partyOutsideAttorneyCounty := true} == false)

-- party affidavit when agent knows facts (P03): party affidavit always suffices
#guard (accountVerificationSatisfied {pleadingVerified := true, verifiedByPartyAffidavit := true, factsKnownToAgentOrAttorney := true} == true)

end CaliforniaLaw.CCP.S454
