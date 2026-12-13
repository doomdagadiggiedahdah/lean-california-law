/-!
# Civil Code § 1623

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** Where a contract, which is required by law to be in writing, is prevented from being put into writing by the fraud of a party thereto, any other party who is by such fraud led to believe that it is in writing, and acts upon such belief to his prejudice, may enforce it against the fraudulent party.
-/

/-!
## Choices made where the text is open

- "Acts upon such belief to his prejudice" is modelled as two required facts: acting on the belief, and the prejudice. Please confirm that both are needed.
- Whether the fraud was by "a party" and the claimant is "any other party" is taken from the flags as given.
-/

namespace CaliforniaLaw.CIV.S1623

/-- Facts about a contract that law requires to be in writing but was not put in writing (CIV 1623). -/
structure Case where
  /-- The contract is one required by law to be in writing (P01). Decided by other law; one yes/no. -/
  requiredByLawToBeInWriting : Bool := false
  /-- The contract was prevented from being put into writing by the fraud of a party to it (P01). -/
  preventedFromWritingByFraudOfAParty : Bool := false
  /-- The claimant is a party to the contract other than the fraudulent party (P01). -/
  claimantIsOtherParty : Bool := false
  /-- The claimant was led by that fraud to believe the contract was in writing (P01). -/
  claimantLedByFraudToBelieveInWriting : Bool := false
  /-- The claimant acted upon that belief (P01). -/
  claimantActedOnBelief : Bool := false
  /-- The claimant's acting on the belief was to the claimant's prejudice (P01). -/
  actedToPrejudice : Bool := false
  /-- The claimant seeks to enforce the contract against the fraudulent party (not another party) (P01). -/
  enforcedAgainstFraudulentParty : Bool := false
  deriving DecidableEq, Repr

/-- True if the claimant may enforce the unwritten contract against the fraudulent party under this section. Does NOT cover other defenses, proof, or remedies. (P01) -/
-- "Where a contract, which is required by law to be in writing, is prevented from being put into writing by
-- the fraud of a party thereto, any other party who is by such fraud led to believe that it is in writing,
-- and acts upon such belief to his prejudice, may enforce it against the fraudulent party."
def mayEnforce (c : Case) : Bool :=
  c.requiredByLawToBeInWriting && c.preventedFromWritingByFraudOfAParty &&
  c.claimantIsOtherParty && c.claimantLedByFraudToBelieveInWriting &&
  c.claimantActedOnBelief && c.actedToPrejudice && c.enforcedAgainstFraudulentParty

#guard mayEnforce { requiredByLawToBeInWriting := true, preventedFromWritingByFraudOfAParty := true, claimantIsOtherParty := true, claimantLedByFraudToBelieveInWriting := true, claimantActedOnBelief := true, actedToPrejudice := true, enforcedAgainstFraudulentParty := true } = true
#guard mayEnforce { preventedFromWritingByFraudOfAParty := true, claimantIsOtherParty := true, claimantLedByFraudToBelieveInWriting := true, claimantActedOnBelief := true, actedToPrejudice := true, enforcedAgainstFraudulentParty := true } = false
#guard mayEnforce { requiredByLawToBeInWriting := true, claimantIsOtherParty := true, claimantLedByFraudToBelieveInWriting := true, claimantActedOnBelief := true, actedToPrejudice := true, enforcedAgainstFraudulentParty := true } = false
#guard mayEnforce { requiredByLawToBeInWriting := true, preventedFromWritingByFraudOfAParty := true, claimantLedByFraudToBelieveInWriting := true, claimantActedOnBelief := true, actedToPrejudice := true, enforcedAgainstFraudulentParty := true } = false
#guard mayEnforce { requiredByLawToBeInWriting := true, preventedFromWritingByFraudOfAParty := true, claimantIsOtherParty := true, claimantActedOnBelief := true, actedToPrejudice := true, enforcedAgainstFraudulentParty := true } = false
#guard mayEnforce { requiredByLawToBeInWriting := true, preventedFromWritingByFraudOfAParty := true, claimantIsOtherParty := true, claimantLedByFraudToBelieveInWriting := true, actedToPrejudice := true, enforcedAgainstFraudulentParty := true } = false
#guard mayEnforce { requiredByLawToBeInWriting := true, preventedFromWritingByFraudOfAParty := true, claimantIsOtherParty := true, claimantLedByFraudToBelieveInWriting := true, claimantActedOnBelief := true, enforcedAgainstFraudulentParty := true } = false
#guard mayEnforce { requiredByLawToBeInWriting := true, preventedFromWritingByFraudOfAParty := true, claimantIsOtherParty := true, claimantLedByFraudToBelieveInWriting := true, claimantActedOnBelief := true, actedToPrejudice := true } = false
#guard mayEnforce {} = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all elements met (P01): every element of the section is present
#guard (mayEnforce {requiredByLawToBeInWriting := true, preventedFromWritingByFraudOfAParty := true, claimantIsOtherParty := true, claimantLedByFraudToBelieveInWriting := true, claimantActedOnBelief := true, actedToPrejudice := true, enforcedAgainstFraudulentParty := true} == true)

-- contract not required to be in writing (P01): section covers only contracts required by law to be in writing
#guard (mayEnforce {requiredByLawToBeInWriting := false, preventedFromWritingByFraudOfAParty := true, claimantIsOtherParty := true, claimantLedByFraudToBelieveInWriting := true, claimantActedOnBelief := true, actedToPrejudice := true, enforcedAgainstFraudulentParty := true} == false)

-- not prevented by fraud of a party (P01): writing must have been prevented by a party's fraud
#guard (mayEnforce {requiredByLawToBeInWriting := true, preventedFromWritingByFraudOfAParty := false, claimantIsOtherParty := true, claimantLedByFraudToBelieveInWriting := true, claimantActedOnBelief := true, actedToPrejudice := true, enforcedAgainstFraudulentParty := true} == false)

-- claimant is not another party (P01): only any other party may enforce
#guard (mayEnforce {requiredByLawToBeInWriting := true, preventedFromWritingByFraudOfAParty := true, claimantIsOtherParty := false, claimantLedByFraudToBelieveInWriting := true, claimantActedOnBelief := true, actedToPrejudice := true, enforcedAgainstFraudulentParty := true} == false)

-- claimant not led to believe it was in writing (P01): claimant must be led by the fraud to believe it is in writing
#guard (mayEnforce {requiredByLawToBeInWriting := true, preventedFromWritingByFraudOfAParty := true, claimantIsOtherParty := true, claimantLedByFraudToBelieveInWriting := false, claimantActedOnBelief := true, actedToPrejudice := true, enforcedAgainstFraudulentParty := true} == false)

-- claimant did not act on belief (P01): claimant must act upon the belief
#guard (mayEnforce {requiredByLawToBeInWriting := true, preventedFromWritingByFraudOfAParty := true, claimantIsOtherParty := true, claimantLedByFraudToBelieveInWriting := true, claimantActedOnBelief := false, actedToPrejudice := true, enforcedAgainstFraudulentParty := true} == false)

-- no prejudice (P01): acting must be to the claimant's prejudice
#guard (mayEnforce {requiredByLawToBeInWriting := true, preventedFromWritingByFraudOfAParty := true, claimantIsOtherParty := true, claimantLedByFraudToBelieveInWriting := true, claimantActedOnBelief := true, actedToPrejudice := false, enforcedAgainstFraudulentParty := true} == false)

-- enforcement against a non-fraudulent party (P01): enforceable only against the fraudulent party
#guard (mayEnforce {requiredByLawToBeInWriting := true, preventedFromWritingByFraudOfAParty := true, claimantIsOtherParty := true, claimantLedByFraudToBelieveInWriting := true, claimantActedOnBelief := true, actedToPrejudice := true, enforcedAgainstFraudulentParty := false} == false)

-- nothing established (P01): no element present
#guard (mayEnforce {} == false)

-- no belief and no acting (P01): reliance elements missing
#guard (mayEnforce {requiredByLawToBeInWriting := true, preventedFromWritingByFraudOfAParty := true, claimantIsOtherParty := true, claimantLedByFraudToBelieveInWriting := false, claimantActedOnBelief := false, actedToPrejudice := false, enforcedAgainstFraudulentParty := true} == false)

-- fraud but contract need not be written and no prejudice (P01): two elements missing
#guard (mayEnforce {requiredByLawToBeInWriting := false, preventedFromWritingByFraudOfAParty := true, claimantIsOtherParty := true, claimantLedByFraudToBelieveInWriting := true, claimantActedOnBelief := true, actedToPrejudice := false, enforcedAgainstFraudulentParty := true} == false)

-- all elements met, checked with decide (P01): every element present
#guard (decide (mayEnforce {requiredByLawToBeInWriting := true, preventedFromWritingByFraudOfAParty := true, claimantIsOtherParty := true, claimantLedByFraudToBelieveInWriting := true, claimantActedOnBelief := true, actedToPrejudice := true, enforcedAgainstFraudulentParty := true} = true))

end CaliforniaLaw.CIV.S1623
