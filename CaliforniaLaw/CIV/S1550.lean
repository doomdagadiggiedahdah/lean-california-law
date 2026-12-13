/-!
# Civil Code § 1550

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** It is essential to the existence of a contract that there should be:
1.

**P02** Parties capable of contracting;
2.

**P03** Their consent;
3. A lawful object; and,
4.

**P04** A sufficient cause or consideration.
-/

/-!
## Points a checker marked as unclear or missing

- The section lists conditions that are necessary only. The code's name (essentialsPresent) does not claim that a contract exists when all four are present, so it does not overstate the section.
-/

namespace CaliforniaLaw.CIV.S1550

/-- An alleged contract (CIV 1550). -/
structure Case where
  /-- P02, item 1: every party is capable of contracting. -/
  partiesCapable : Bool := false
  /-- P03, item 2: all parties gave their consent. -/
  consentGiven : Bool := false
  /-- P03, item 3: the object of the contract is lawful. -/
  lawfulObject : Bool := false
  /-- P04, item 4: there is sufficient cause or consideration. -/
  sufficientConsideration : Bool := false
  deriving DecidableEq, Repr

/-- Whether all four elements essential to the existence of a contract are present (P01-P04). Does NOT cover other requirements, defenses, or whether the contract is enforceable. -/
/- "It is essential to the existence of a contract that there should be: 1. Parties capable of contracting; 2. Their
   consent; 3. A lawful object; and, 4. A sufficient cause or consideration." All four are needed. -/
def essentialsPresent (c : Case) : Bool :=
  c.partiesCapable && c.consentGiven && c.lawfulObject && c.sufficientConsideration

/- Tests -/
#guard essentialsPresent { partiesCapable := true, consentGiven := true, lawfulObject := true, sufficientConsideration := true }
#guard !essentialsPresent { partiesCapable := false, consentGiven := true, lawfulObject := true, sufficientConsideration := true }
#guard !essentialsPresent { partiesCapable := true, consentGiven := false, lawfulObject := true, sufficientConsideration := true }
#guard !essentialsPresent { partiesCapable := true, consentGiven := true, lawfulObject := false, sufficientConsideration := true }
#guard !essentialsPresent { partiesCapable := true, consentGiven := true, lawfulObject := true, sufficientConsideration := false }
#guard !essentialsPresent {}
#guard !essentialsPresent { partiesCapable := true, consentGiven := true }
#guard !essentialsPresent { lawfulObject := true, sufficientConsideration := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all four present (P01 P02 P03 P04): all essentials
#guard (essentialsPresent {partiesCapable := true, consentGiven := true, lawfulObject := true, sufficientConsideration := true} == true)

-- parties incapable (P02): item 1 missing
#guard (essentialsPresent {partiesCapable := false, consentGiven := true, lawfulObject := true, sufficientConsideration := true} == false)

-- no consent (P03): item 2 missing
#guard (essentialsPresent {partiesCapable := true, consentGiven := false, lawfulObject := true, sufficientConsideration := true} == false)

-- unlawful object (P03): item 3 missing
#guard (essentialsPresent {partiesCapable := true, consentGiven := true, lawfulObject := false, sufficientConsideration := true} == false)

-- no consideration (P04): item 4 missing
#guard (essentialsPresent {partiesCapable := true, consentGiven := true, lawfulObject := true, sufficientConsideration := false} == false)

-- none present (P01): nothing present
#guard (essentialsPresent {} == false)

-- capacity and consideration missing (P02 P04): items 1 and 4 missing
#guard (essentialsPresent {partiesCapable := false, consentGiven := true, lawfulObject := true, sufficientConsideration := false} == false)

-- consent and object missing (P03): items 2 and 3 missing
#guard (essentialsPresent {partiesCapable := true, consentGiven := false, lawfulObject := false, sufficientConsideration := true} == false)

-- only capacity (P02): items 2, 3, 4 missing
#guard (essentialsPresent {partiesCapable := true} == false)

-- only consideration (P04): items 1, 2, 3 missing
#guard (essentialsPresent {sufficientConsideration := true} == false)

-- only object and consideration (P03 P04): items 1 and 2 missing
#guard (essentialsPresent {lawfulObject := true, sufficientConsideration := true} == false)

-- only capacity and consent (P02 P03): items 3 and 4 missing
#guard (essentialsPresent {partiesCapable := true, consentGiven := true} == false)

end CaliforniaLaw.CIV.S1550
