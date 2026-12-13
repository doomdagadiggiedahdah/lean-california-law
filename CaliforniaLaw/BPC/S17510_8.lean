/-!
# Business and Professions Code § 17510.8

Status: **passed**

## The law

Stats. 1992, Ch. 1170, Sec. 1 (AB 3797, 1991-92 session). In force from 1993-01-01.

**P01** Notwithstanding any other provision of this article, there exists a fiduciary relationship between a charity or any person soliciting on behalf of a charity, and the person from whom a charitable contribution is being solicited.

**P02** The acceptance of charitable contributions by a charity or any person soliciting on behalf of a charity establishes a charitable trust and a duty on the part of the charity and the person soliciting on behalf of the charity to use those charitable contributions for the declared charitable purposes for which they are sought.

**P03** This section
is declarative of existing trust law principles.
-/

/-!
## Choices made where the text is open

- The trust rule requires the acceptor to be a charity or solicitor for a charity (plain reading); the header field for acceptance does not itself say so.
- Whether the fiduciary relationship requires an actual solicitation in progress versus past solicitation is not stated; the rule uses the header's single flag.
- charitableTrustEstablished when a charity accepted contributions that were not solicited: P02 speaks of acceptance alone but refers to "the declared charitable purposes for which they are sought", which may imply solicitation.
-/

namespace CaliforniaLaw.BPC.S17510_8

/-- Facts about a charitable solicitation (BPC 17510.8). -/
structure Case where
  /-- The party is a charity or a person soliciting on behalf of a charity (P01). -/
  isCharityOrSolicitor : Bool := false
  /-- A charitable contribution is being solicited from the other person (P01). -/
  contributionSolicited : Bool := false
  /-- The charity or solicitor accepted charitable contributions (P02). -/
  contributionsAccepted : Bool := false
  deriving DecidableEq, Repr

/-- True if a fiduciary relationship exists between the charity/solicitor and the person solicited (P01). -/
-- "Notwithstanding any other provision of this article, there exists a fiduciary relationship between
-- a charity or any person soliciting on behalf of a charity, and the person from whom a charitable
-- contribution is being solicited."
def fiduciaryRelationshipExists (c : Case) : Bool :=
  c.isCharityOrSolicitor && c.contributionSolicited

/-- True if acceptance of contributions establishes a charitable trust and a duty to use them for the declared purposes (P02). Does NOT cover breach or remedies. -/
-- "The acceptance of charitable contributions by a charity or any person soliciting on behalf of a
-- charity establishes a charitable trust and a duty ..."
def charitableTrustEstablished (c : Case) : Bool :=
  c.isCharityOrSolicitor && c.contributionsAccepted

#guard fiduciaryRelationshipExists {} = false
#guard fiduciaryRelationshipExists { isCharityOrSolicitor := true, contributionSolicited := true } = true
#guard fiduciaryRelationshipExists { isCharityOrSolicitor := true } = false
#guard fiduciaryRelationshipExists { contributionSolicited := true } = false
#guard charitableTrustEstablished {} = false
#guard charitableTrustEstablished { isCharityOrSolicitor := true, contributionsAccepted := true } = true
#guard charitableTrustEstablished { isCharityOrSolicitor := true } = false
#guard charitableTrustEstablished { contributionsAccepted := true } = false
#guard charitableTrustEstablished { isCharityOrSolicitor := true, contributionSolicited := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- charity soliciting (P01): fiduciary relationship with person solicited
#guard (fiduciaryRelationshipExists {isCharityOrSolicitor := true, contributionSolicited := true} == true)

-- charity soliciting and accepted (P01): acceptance does not remove the relationship
#guard (fiduciaryRelationshipExists {isCharityOrSolicitor := true, contributionSolicited := true, contributionsAccepted := true} == true)

-- charity not soliciting (P01): needs person from whom contribution is being solicited
#guard (fiduciaryRelationshipExists {isCharityOrSolicitor := true, contributionSolicited := false} == false)

-- not charity, soliciting (P01): party must be charity or its solicitor
#guard (fiduciaryRelationshipExists {isCharityOrSolicitor := false, contributionSolicited := true} == false)

-- nothing (P01): no facts
#guard (fiduciaryRelationshipExists {} == false)

-- not charity, solicited and accepted (P01): party must be charity or its solicitor
#guard (fiduciaryRelationshipExists {isCharityOrSolicitor := false, contributionSolicited := true, contributionsAccepted := true} == false)

-- trust established (P02): acceptance by charity establishes charitable trust
#guard (charitableTrustEstablished {isCharityOrSolicitor := true, contributionSolicited := true, contributionsAccepted := true} == true)

-- no acceptance (P02): trust arises from acceptance
#guard (charitableTrustEstablished {isCharityOrSolicitor := true, contributionSolicited := true, contributionsAccepted := false} == false)

-- not charity accepted (P02): acceptance must be by charity or its solicitor
#guard (charitableTrustEstablished {isCharityOrSolicitor := false, contributionSolicited := true, contributionsAccepted := true} == false)

-- not charity accepted, not solicited (P02): acceptance must be by charity or its solicitor
#guard (charitableTrustEstablished {isCharityOrSolicitor := false, contributionsAccepted := true} == false)

-- trust nothing (P02): no facts
#guard (charitableTrustEstablished {} == false)

-- charity only (P02): nothing accepted
#guard (charitableTrustEstablished {isCharityOrSolicitor := true} == false)

end CaliforniaLaw.BPC.S17510_8
