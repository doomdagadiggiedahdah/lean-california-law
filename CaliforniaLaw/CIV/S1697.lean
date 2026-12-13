/-!
# Civil Code § 1697

Status: **passed**

## The law

Stats. 1976, Ch. 109. In force from between 1976-01-01 and 1978-01-01 (exact day not in files).

**P01** A contract not in writing may be modified in any respect by consent of the parties, in writing, without a new consideration, and is extinguished thereby to the extent of the modification.
-/

/-!
## Choices made where the text is open

- "By consent of the parties, in writing": I read "in writing" as attaching to the consent (a signed or written agreement). It could be read as meaning the modification itself must be in writing; the header has only one field, so both give the same result here.
- Whether a partly written contract counts as "not in writing" is left to a court; the header has a single yes/no.
- How far the extinguishment reaches ("to the extent of the modification") is not modelled.
-/

/-!
## Points a checker marked as unclear or missing

- For a written contract the function returns false. The section is silent there, so 'false' means 'not under this section' and does not mean 'invalid'.
-/

namespace CaliforniaLaw.CIV.S1697

/-- Facts about a modification of a contract (P01). -/
structure Case where
  /-- The original contract is in writing (P01). If true, this section does not apply. -/
  contractInWriting : Bool := false
  /-- The parties consent to the modification (P01). -/
  partiesConsent : Bool := false
  /-- The consent of the parties is in writing (P01). -/
  consentInWriting : Bool := false
  /-- A new consideration was given for the modification (P01). Not required. -/
  newConsideration : Bool := false
  deriving DecidableEq, Repr

/-- True if the unwritten contract is validly modified and extinguished to the extent of the modification under this section. Does not cover how far the modification reaches. -/
/- "A contract not in writing may be modified in any respect by consent of the parties, in
writing, without a new consideration, and is extinguished thereby to the extent of the
modification."
Reading: the contract is not in writing, the parties consent, and the consent is in writing.
New consideration is not needed, so that field is ignored. -/
def modificationEffective (c : Case) : Bool :=
  !c.contractInWriting && c.partiesConsent && c.consentInWriting

-- Tests
#guard modificationEffective { partiesConsent := true, consentInWriting := true }
#guard modificationEffective { partiesConsent := true, consentInWriting := true, newConsideration := true }
#guard !modificationEffective { partiesConsent := true, consentInWriting := false }
#guard !modificationEffective { partiesConsent := false, consentInWriting := true }
#guard !modificationEffective { contractInWriting := true, partiesConsent := true, consentInWriting := true }
#guard !modificationEffective {}
#guard !modificationEffective { newConsideration := true }
#guard !modificationEffective { contractInWriting := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- oral contract, written consent (P01): written consent suffices
#guard (modificationEffective {partiesConsent := true, consentInWriting := true} == true)

-- no new consideration needed (P01): without new consideration
#guard (modificationEffective {partiesConsent := true, consentInWriting := true, newConsideration := false} == true)

-- with new consideration (P01): consideration does not hurt
#guard (modificationEffective {partiesConsent := true, consentInWriting := true, newConsideration := true} == true)

-- oral consent only (P01): consent must be in writing
#guard (modificationEffective {partiesConsent := true} == false)

-- oral consent with consideration (P01): this section needs written consent
#guard (modificationEffective {partiesConsent := true, newConsideration := true} == false)

-- no consent (P01): needs consent of parties
#guard (modificationEffective {consentInWriting := true} == false)

-- written contract (P01): section covers only unwritten contracts
#guard (modificationEffective {contractInWriting := true, partiesConsent := true, consentInWriting := true} == false)

-- written contract with consideration (P01): section does not apply
#guard (modificationEffective {contractInWriting := true, partiesConsent := true, consentInWriting := true, newConsideration := true} == false)

-- nothing (P01): no consent
#guard (modificationEffective {} == false)

-- consideration only (P01): no consent
#guard (modificationEffective {newConsideration := true} == false)

-- written contract, oral consent (P01): not applicable
#guard (modificationEffective {contractInWriting := true, partiesConsent := true} == false)

-- written but no consent, consideration (P01): parties did not consent
#guard (modificationEffective {consentInWriting := true, newConsideration := true} == false)

end CaliforniaLaw.CIV.S1697
