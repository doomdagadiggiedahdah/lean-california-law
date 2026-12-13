/-!
# Labor Code § 1159

Status: **passed**

## The law

Stats. 1975, 3 Ex. Sess., Ch. 1. In force from between 1975-01-01 and 1977-01-01 (exact day not in files).

**P01** In order to assure the full freedom of association, self-organization, and designation of representatives of the employees own choosing, only labor organizations certified pursuant to this part shall be parties to a legally valid collective-bargaining agreement.
-/

/-!
## Choices made where the text is open

- "only labor organizations certified pursuant to this part": I read it as also excluding non-labor-organizations; and certification is taken as necessary, not sufficient, for validity.
- An entity that is not a labor organization (e.g. an employer): read literally "only labor organizations certified ... shall be parties" would exclude it, but an agreement necessarily has an employer party; the section can be read as restricting only the labor-side party.
-/

/-!
## Points a checker marked as unclear or missing

- read literally, 'only labor organizations certified pursuant to this part shall be parties' would bar employers too, and the code returns false for any non-labor-organization. Most likely the provision limits only the labor side of the agreement. The code's answer for employers follows the literal text, so it is a defensible reading rather than a counterexample.
-/

namespace CaliforniaLaw.LAB.S1159

/-- Facts about a collective-bargaining agreement party (LAB 1159, P01). -/
structure Case where
  /-- The prospective party is a labor organization (P01). -/
  isLaborOrganization : Bool := true
  /-- The labor organization is certified pursuant to this part (P01). -/
  certifiedPursuantToThisPart : Bool := false
  deriving DecidableEq, Repr

/-- Whether this entity may be a party to a legally valid collective-bargaining agreement under this
section. Does NOT cover other validity requirements of the agreement. -/
-- "only labor organizations certified pursuant to this part shall be parties to a legally valid
-- collective-bargaining agreement."
def canBePartyToValidCBA (c : Case) : Bool :=
  c.isLaborOrganization && c.certifiedPursuantToThisPart

#guard canBePartyToValidCBA { certifiedPursuantToThisPart := true } = true
#guard canBePartyToValidCBA { certifiedPursuantToThisPart := false } = false
#guard canBePartyToValidCBA { isLaborOrganization := false, certifiedPursuantToThisPart := true } = false
#guard canBePartyToValidCBA { isLaborOrganization := false } = false
#guard canBePartyToValidCBA {} = false
#guard canBePartyToValidCBA { isLaborOrganization := true, certifiedPursuantToThisPart := true } = true
#guard canBePartyToValidCBA { isLaborOrganization := true } = false
#guard canBePartyToValidCBA { isLaborOrganization := false, certifiedPursuantToThisPart := false } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- certified labor organization (P01): certified pursuant to this part
#guard (canBePartyToValidCBA {isLaborOrganization := true, certifiedPursuantToThisPart := true} == true)

-- certified, defaults (P01): default is labor organization; certified
#guard (canBePartyToValidCBA {certifiedPursuantToThisPart := true} == true)

-- uncertified labor organization (P01): only certified labor organizations
#guard (canBePartyToValidCBA {isLaborOrganization := true, certifiedPursuantToThisPart := false} == false)

-- uncertified, defaults (P01): default not certified
#guard (canBePartyToValidCBA {} == false)

-- certified via decide (P01): certified labor organization may be a party
#guard (decide (canBePartyToValidCBA {certifiedPursuantToThisPart := true} = true))

-- uncertified via decide (P01): uncertified labor organization may not
#guard (decide (canBePartyToValidCBA {isLaborOrganization := true} = false))

-- uncertified negated (P01): uncertified labor organization may not
#guard (!canBePartyToValidCBA {certifiedPursuantToThisPart := false})

-- certified direct (P01): certified labor organization
#guard (canBePartyToValidCBA {isLaborOrganization := true, certifiedPursuantToThisPart := true})

-- certified differs from uncertified (P01): certification decides the result for a labor organization
#guard (canBePartyToValidCBA {certifiedPursuantToThisPart := true} != canBePartyToValidCBA {certifiedPursuantToThisPart := false})

-- uncertified explicit labor org false (P01): only certified labor organizations
#guard ((canBePartyToValidCBA {isLaborOrganization := true, certifiedPursuantToThisPart := false} == true) == false)

-- certified explicit labor org decide (P01): certified pursuant to this part
#guard (decide (canBePartyToValidCBA {isLaborOrganization := true, certifiedPursuantToThisPart := true} = true))

-- default and uncertified agree (P01): both are uncertified labor organizations
#guard (canBePartyToValidCBA {} == canBePartyToValidCBA {isLaborOrganization := true, certifiedPursuantToThisPart := false})

end CaliforniaLaw.LAB.S1159
