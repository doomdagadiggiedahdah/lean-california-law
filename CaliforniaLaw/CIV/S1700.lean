/-!
# Civil Code § 1700

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** The intentional destruction, cancellation, or material alteration of a written contract, by a party entitled to any benefit under it, or with his consent, extinguishes all the executory obligations of the contract in his favor, against parties who do not consent to the act.
-/

/-!
## Choices made where the text is open

- Does "intentional" apply to cancellation and material alteration as well as destruction? I assumed it applies to all three.
- Does "with his consent" mean the consent of the benefited party? I assumed yes ("his" refers to the party entitled to the benefit).
- Does the header need a field to say that the act was done in good faith, or whether a material alteration by a stranger counts? I did not model it.
-/

/-!
## Points a checker marked as unclear or missing

- there is no field for whether the contract is written. The code assumes every contract is written.
- the obligations list is assumed to hold only obligations 'in his favor'. There is no field for obligations owed to other parties, so those can't be excluded by the facts.
-/

namespace CaliforniaLaw.CIV.S1700

/-- The act done to the written contract (P01). -/
inductive Act where
  /-- Destruction of the contract. -/
  | destruction
  /-- Cancellation of the contract. -/
  | cancellation
  /-- Material alteration of the contract. -/
  | materialAlteration
  /-- Any other act (not covered). -/
  | other
  deriving DecidableEq, Repr

/-- One obligation under the contract, owed against one party. -/
structure Obligation where
  /-- The obligation is still executory (not yet performed) (P01). -/
  executory : Bool := true
  /-- The obligor consented to the act (P01). -/
  obligorConsented : Bool := false
  deriving DecidableEq, Repr

/-- Facts about an act on a written contract. -/
structure Case where
  /-- What was done to the written contract (P01). -/
  act : Act := Act.other
  /-- The act was intentional (P01). -/
  intentional : Bool := false
  /-- The act was done by a party entitled to any benefit under the contract (P01). -/
  byBeneficiaryParty : Bool := false
  /-- The act was done with the consent of a party entitled to a benefit (P01). -/
  withBeneficiaryConsent : Bool := false
  /-- The obligations running in favor of that party, each against one party (P01). -/
  obligations : List Obligation := []
  deriving DecidableEq, Repr

-- "The intentional destruction, cancellation, or material alteration of a written contract"
def isQualifyingAct (a : Act) : Bool :=
  match a with
  | Act.other => false
  | _ => true

/-- Number of obligations in `obligations` that are extinguished: executory ones against non-consenting parties, when the act is a qualifying intentional act by or with consent of a benefited party. Counts obligations; does not cover consenting parties or non-executory obligations (not extinguished by this section). -/
-- "..., by a party entitled to any benefit under it, or with his consent, extinguishes all
-- the executory obligations of the contract in his favor, against parties who do not
-- consent to the act."
-- Reading: "intentional" governs all three acts; "by ... or with his consent" is an or.
def extinguishedCount (c : Case) : Nat :=
  if isQualifyingAct c.act && c.intentional && (c.byBeneficiaryParty || c.withBeneficiaryConsent) then
    (c.obligations.filter (fun o => o.executory && !o.obligorConsented)).length
  else 0

#guard extinguishedCount { act := Act.destruction, intentional := true, byBeneficiaryParty := true, obligations := [{}, {}] } = 2
#guard extinguishedCount { act := Act.cancellation, intentional := true, withBeneficiaryConsent := true, obligations := [{}] } = 1
#guard extinguishedCount { act := Act.materialAlteration, intentional := true, byBeneficiaryParty := true, obligations := [{}] } = 1
#guard extinguishedCount { act := Act.other, intentional := true, byBeneficiaryParty := true, obligations := [{}] } = 0
#guard extinguishedCount { act := Act.destruction, intentional := false, byBeneficiaryParty := true, obligations := [{}] } = 0
#guard extinguishedCount { act := Act.destruction, intentional := true, obligations := [{}] } = 0
#guard extinguishedCount { act := Act.destruction, intentional := true, byBeneficiaryParty := true, obligations := [{ obligorConsented := true }] } = 0
#guard extinguishedCount { act := Act.destruction, intentional := true, byBeneficiaryParty := true, obligations := [{ executory := false }] } = 0
#guard extinguishedCount { act := Act.destruction, intentional := true, byBeneficiaryParty := true, obligations := [{}, { obligorConsented := true }, { executory := false }] } = 1
#guard extinguishedCount { act := Act.destruction, intentional := true, byBeneficiaryParty := true } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- destruction by beneficiary, mixed obligations (P01): only executory against non-consenting
#guard (extinguishedCount {act := Act.destruction, intentional := true, byBeneficiaryParty := true, obligations := [({executory := true, obligorConsented := false} : Obligation), ({executory := true, obligorConsented := true} : Obligation), ({executory := false, obligorConsented := false} : Obligation)]} == 1)

-- unintentional destruction (P01): must be intentional
#guard (extinguishedCount {act := Act.destruction, intentional := false, byBeneficiaryParty := true, obligations := [({executory := true, obligorConsented := false} : Obligation)]} == 0)

-- cancellation with beneficiary consent (P01): with his consent suffices
#guard (extinguishedCount {act := Act.cancellation, intentional := true, withBeneficiaryConsent := true, obligations := [({executory := true, obligorConsented := false} : Obligation), ({executory := true, obligorConsented := false} : Obligation)]} == 2)

-- material alteration by beneficiary (P01): material alteration qualifies
#guard (extinguishedCount {act := Act.materialAlteration, intentional := true, byBeneficiaryParty := true, obligations := [({executory := true, obligorConsented := false} : Obligation)]} == 1)

-- other act (P01): not destruction, cancellation or material alteration
#guard (extinguishedCount {act := Act.other, intentional := true, byBeneficiaryParty := true, obligations := [({executory := true, obligorConsented := false} : Obligation)]} == 0)

-- stranger acts without beneficiary consent (P01): must be by or with consent of beneficiary
#guard (extinguishedCount {act := Act.destruction, intentional := true, byBeneficiaryParty := false, withBeneficiaryConsent := false, obligations := [({executory := true, obligorConsented := false} : Obligation)]} == 0)

-- all obligors consented (P01): only against parties who do not consent
#guard (extinguishedCount {act := Act.cancellation, intentional := true, byBeneficiaryParty := true, obligations := [({executory := true, obligorConsented := true} : Obligation), ({executory := true, obligorConsented := true} : Obligation)]} == 0)

-- all performed (P01): only executory obligations
#guard (extinguishedCount {act := Act.cancellation, intentional := true, byBeneficiaryParty := true, obligations := [({executory := false, obligorConsented := false} : Obligation)]} == 0)

-- no obligations (P01): nothing to count
#guard (extinguishedCount {act := Act.destruction, intentional := true, byBeneficiaryParty := true, obligations := []} == 0)

-- by beneficiary and with consent, three (P01): all qualify
#guard (extinguishedCount {act := Act.materialAlteration, intentional := true, byBeneficiaryParty := true, withBeneficiaryConsent := true, obligations := [({executory := true, obligorConsented := false} : Obligation), ({executory := true, obligorConsented := false} : Obligation), ({executory := true, obligorConsented := false} : Obligation)]} == 3)

-- unintentional material alteration with consent (P01): must be intentional
#guard (extinguishedCount {act := Act.materialAlteration, intentional := false, withBeneficiaryConsent := true, obligations := [({executory := true, obligorConsented := false} : Obligation)]} == 0)

-- default obligation fields (P01): default is executory, non-consenting
#guard (extinguishedCount {act := Act.destruction, intentional := true, withBeneficiaryConsent := true, obligations := [({} : Obligation), ({executory := false} : Obligation)]} == 1)

end CaliforniaLaw.CIV.S1700
