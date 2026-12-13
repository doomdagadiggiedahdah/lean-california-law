/-!
# Vehicle Code § 23335

Status: **passed**

## The law

Stats. 1974, Ch. 545. In force from between 1974-01-01 and 1976-01-01 (exact day not in files).

**P01** The Department of Transportation shall cause to be published and made available to the public at the tollgates of each vehicular crossing copies of those traffic laws and rules and regulations particularly applicable thereto.
-/

/-!
## Choices made where the text is open

- P01: the duty is stated for "each vehicular crossing"; I read it as applying only to crossings that have tollgates and have particularly applicable laws or rules. "Made available" does not say how, so it is not modelled.
-/

/-!
## Points a checker marked as unclear or missing

- The duty applies to 'each vehicular crossing' at 'the tollgates'. The code requires tollgates and laws particularly applicable to the crossing. Where there are no tollgates, or nothing particular to publish, the duty has nothing to act on, so returning false is a fair reading.
- The code does not separate 'published' from 'made available' (both are required). It answers only whether the duty exists.
-/

namespace CaliforniaLaw.VEH.S23335

/-- Facts about a vehicular crossing (P01). -/
structure Case where
  /-- The crossing has tollgates (P01). -/
  hasTollgates : Bool := false
  /-- There exist traffic laws and rules and regulations particularly applicable to this crossing (P01). -/
  hasApplicableLawsOrRules : Bool := false
  deriving DecidableEq, Repr

/-- True if the Department of Transportation must publish and make available to the public, at the tollgates, copies of the particularly applicable traffic laws and rules (P01). Does not cover format or cost. -/
-- P01: "The Department of Transportation shall cause to be published and made available to the public at the
-- tollgates of each vehicular crossing copies of those traffic laws and rules and regulations particularly
-- applicable thereto."
def mustPublishAtTollgates (c : Case) : Bool :=
  c.hasTollgates && c.hasApplicableLawsOrRules

#guard mustPublishAtTollgates { hasTollgates := true, hasApplicableLawsOrRules := true } == true
#guard mustPublishAtTollgates { hasTollgates := true } == false
#guard mustPublishAtTollgates { hasApplicableLawsOrRules := true } == false
#guard mustPublishAtTollgates {} == false
#guard mustPublishAtTollgates { hasTollgates := false, hasApplicableLawsOrRules := false } == false
#guard mustPublishAtTollgates { hasTollgates := true, hasApplicableLawsOrRules := false } == false
#guard mustPublishAtTollgates { hasTollgates := false, hasApplicableLawsOrRules := true } == false
#guard mustPublishAtTollgates { hasTollgates := true, hasApplicableLawsOrRules := true } != false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- tollgates and applicable rules (P01): shall publish copies at the tollgates
#guard (mustPublishAtTollgates { hasTollgates := true, hasApplicableLawsOrRules := true } == true)

-- no tollgates (P01): duty is to make copies available at the tollgates
#guard (mustPublishAtTollgates { hasApplicableLawsOrRules := true } == false)

-- no particularly applicable rules (P01): copies of those laws particularly applicable; none exist
#guard (mustPublishAtTollgates { hasTollgates := true } == false)

-- neither (P01): no condition met
#guard (mustPublishAtTollgates {} == false)

-- both, decide form (P01): both conditions
#guard (decide (mustPublishAtTollgates { hasTollgates := true, hasApplicableLawsOrRules := true } = true))

-- tollgates only, explicit (P01): nothing to publish
#guard (mustPublishAtTollgates { hasTollgates := true, hasApplicableLawsOrRules := false } == false)

-- rules only, explicit (P01): no tollgates
#guard (mustPublishAtTollgates { hasTollgates := false, hasApplicableLawsOrRules := true } == false)

-- both explicit false (P01): no condition met
#guard (mustPublishAtTollgates { hasTollgates := false, hasApplicableLawsOrRules := false } == false)

-- both vs tollgates only differ (P01): applicable rules matter
#guard (mustPublishAtTollgates { hasTollgates := true, hasApplicableLawsOrRules := true } != mustPublishAtTollgates { hasTollgates := true })

-- both vs rules only differ (P01): tollgates matter
#guard (mustPublishAtTollgates { hasTollgates := true, hasApplicableLawsOrRules := true } != mustPublishAtTollgates { hasApplicableLawsOrRules := true })

-- both, plain (P01): both conditions
#guard (mustPublishAtTollgates { hasTollgates := true, hasApplicableLawsOrRules := true })

-- neither, negated (P01): no condition met
#guard (!(mustPublishAtTollgates {}))

end CaliforniaLaw.VEH.S23335
