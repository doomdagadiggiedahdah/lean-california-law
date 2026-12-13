/-!
# Business and Professions Code § 17510.2

Status: **passed**

## The law

Stats. 1998, Ch. 445, Sec. 1 (AB 1810, 1997-98 session). In force from 1999-01-01.

**P01** (a) As used in this article, “solicitation for charitable purposes,” means any request, plea, entreaty, demand, or invitation, or attempt thereof, to give money or property, in connection with which any of the following applies:

**P02** (1) Any appeal is made for charitable purposes.

**P03** (2) The name of any charity, philanthropic or charitable organization is used or referred to in any such appeal as an inducement for
making any such gift.

**P04** (3) Any statement is made to the effect that the gift or any part thereof will go to or be used for any charitable purpose or organization.

**P05** (4) The name of any organization of law enforcement personnel, firefighters, or other persons who protect the public safety is used or referred to as an inducement for transferring any money or property, unless the only expressed or implied purpose of the solicitation is for the sole benefit of the actual active membership of the organization.

**P06** (b) As used in this article, “sales solicitation for charitable purposes” means the sale of, offer to sell, or attempt to sell any advertisement, advertising space, book, card, chance, coupon device, magazine subscription, membership, merchandise, ticket of admission or any other thing or service in connection with
which any of the following applies:

**P07** (1) Any appeal is made for charitable purposes.

**P08** (2) The name of any charity, philanthropic or charitable organization is used or referred to in any such appeal as an inducement for making any such sale.

**P09** (3) Any statement is made to the effect that the whole or any part of the proceeds from the sale will go to or be used for any charitable purpose or organization.

**P10** (4) The name of any organization of law enforcement personnel, firefighters, or other persons who protect the public safety is used or referred to as an inducement for transferring any money or property, unless the only expressed or implied purpose of the sales solicitation is for the sole benefit of the actual active membership of the organization.

**P11** (c) A solicitation for charitable purposes, or a sale, offer or attempt to sell for charitable purposes, shall include the making or disseminating or causing to be made or disseminated before the public in this state, in any newspaper or other publication, or any advertising device, or by public outcry or proclamation, or in any other manner or means whatsoever any such solicitation.

**P12** (d) For purposes of this article, “charity” shall include any person who, or any nonprofit community organization, fraternal, benevolent, educational, philanthropic, or service organization, or governmental employee organization which, solicits or obtains contributions solicited from the public for charitable purposes or holds any assets for charitable purposes.
-/

/-!
## Choices made where the text is open

- P11 "shall include the making or disseminating ... before the public": read as widening the definition, not as an extra requirement. The field disseminatedToPublicInState is therefore unused. A person must decide whether dissemination is a required element.
- P12 "any person who ... solicits or obtains contributions": read so that any person or listed organization that solicits or holds charitable assets is a charity; whether "nonprofit" qualifies every listed organization type (or only "community organization") is unclear.
- P05/P10 "unless": read as attaching only to item (4), not to items (1)-(3).
- P01 (a)(2)-(3) use "any such appeal" and "the gift": read as independent triggers, each enough alone.
- (d) says "charity" "shall include" the listed parties, so it is not clearly exhaustive: whether a qualifying party that neither solicits nor holds assets for charitable purposes, or a non-listed party that does, is excluded from "charity" is not forced by the words.
-/

/-!
## Points a checker marked as unclear or missing

- The disseminatedToPublicInState field is not used. P11 'shall include' extends the definition to publicly disseminated solicitations, and the thing disseminated is itself a request or a sale. Treating it as non-restrictive is a fair reading.
- P12 'shall include' is an inclusive definition. isCharity returns false for entities outside the listed set, but the section does not say they are excluded.
-/

namespace CaliforniaLaw.BPC.S17510_2

/-- Facts about one request or sale, and the party making it. -/
structure Case where
  /-- It is a request, plea, entreaty, demand, invitation, or attempt to give money or property (P01). -/
  isRequestToGive : Bool := false
  /-- It is a sale, offer to sell, or attempt to sell any advertisement, space, book, card, chance, coupon device, subscription, membership, merchandise, ticket, or other thing or service (P06). -/
  isSaleOrOfferToSell : Bool := false
  /-- An appeal is made for charitable purposes (P02, P07). -/
  appealForCharitablePurposes : Bool := false
  /-- The name of a charity, philanthropic or charitable organization is used or referred to in the appeal as an inducement for the gift or sale (P03, P08). -/
  charityNameUsedAsInducement : Bool := false
  /-- A statement is made that the gift or sale proceeds (or any part) will go to or be used for a charitable purpose or organization (P04, P09). -/
  statementProceedsToCharity : Bool := false
  /-- The name of an organization of law enforcement personnel, firefighters, or other public-safety protectors is used or referred to as an inducement for transferring money or property (P05, P10). -/
  publicSafetyOrgNameUsed : Bool := false
  /-- The only expressed or implied purpose is the sole benefit of the actual active membership of that public-safety organization (P05, P10). -/
  solelyForActiveMembers : Bool := false
  /-- The request or sale is made or disseminated before the public in this state by any means (P11). -/
  disseminatedToPublicInState : Bool := false
  /-- The party is a person, or a nonprofit community, fraternal, benevolent, educational, philanthropic, or service organization, or governmental employee organization (P12). -/
  partyIsPersonOrQualifyingOrg : Bool := false
  /-- The party solicits or obtains contributions solicited from the public for charitable purposes (P12). -/
  solicitsContributionsForCharity : Bool := false
  /-- The party holds any assets for charitable purposes (P12). -/
  holdsAssetsForCharity : Bool := false
  deriving DecidableEq, Repr

-- Helper: any one of the four "applies" conditions, (1)-(4). The "unless" in (4) attaches only to (4).
def anyCharitableTrigger (c : Case) : Bool :=
  c.appealForCharitablePurposes
    || c.charityNameUsedAsInducement
    || c.statementProceedsToCharity
    || (c.publicSafetyOrgNameUsed && !c.solelyForActiveMembers)

/-- Whether the act is a "solicitation for charitable purposes" under (a) (P01-P05). Does NOT decide the dissemination rule in (c) beyond the field given. -/
-- "any request, plea, entreaty, demand, or invitation, or attempt thereof, to give money or property, in connection with which any of the following applies: (1) Any appeal is made for charitable purposes. (2) The name of any charity ... is used ... (3) Any statement is made ... (4) The name of any organization of law enforcement personnel, firefighters ... unless the only expressed or implied purpose of the solicitation is for the sole benefit of the actual active membership of the organization."
-- Reading: (c) "shall include" only extends the definition; dissemination is not required here.
def isSolicitationForCharitablePurposes (c : Case) : Bool :=
  c.isRequestToGive && anyCharitableTrigger c

/-- Whether the act is a "sales solicitation for charitable purposes" under (b) (P06-P10). -/
-- "the sale of, offer to sell, or attempt to sell any advertisement, ... or any other thing or service in connection with which any of the following applies: (1)...(4)"
def isSalesSolicitationForCharitablePurposes (c : Case) : Bool :=
  c.isSaleOrOfferToSell && anyCharitableTrigger c

/-- Whether the party is a "charity" under (d) (P12). -/
-- "'charity' shall include any person who, or any nonprofit community organization, ... which, solicits or obtains contributions solicited from the public for charitable purposes or holds any assets for charitable purposes."
def isCharity (c : Case) : Bool :=
  c.partyIsPersonOrQualifyingOrg && (c.solicitsContributionsForCharity || c.holdsAssetsForCharity)

#guard isSolicitationForCharitablePurposes { isRequestToGive := true, appealForCharitablePurposes := true } = true
#guard isSolicitationForCharitablePurposes { isRequestToGive := false, appealForCharitablePurposes := true } = false
#guard isSolicitationForCharitablePurposes { isRequestToGive := true } = false
#guard isSolicitationForCharitablePurposes { isRequestToGive := true, charityNameUsedAsInducement := true } = true
#guard isSolicitationForCharitablePurposes { isRequestToGive := true, statementProceedsToCharity := true } = true
#guard isSolicitationForCharitablePurposes { isRequestToGive := true, publicSafetyOrgNameUsed := true } = true
#guard isSolicitationForCharitablePurposes { isRequestToGive := true, publicSafetyOrgNameUsed := true, solelyForActiveMembers := true } = false
#guard isSolicitationForCharitablePurposes { isRequestToGive := true, publicSafetyOrgNameUsed := true, solelyForActiveMembers := true, appealForCharitablePurposes := true } = true
#guard isSalesSolicitationForCharitablePurposes { isSaleOrOfferToSell := true, statementProceedsToCharity := true } = true
#guard isSalesSolicitationForCharitablePurposes { isRequestToGive := true, statementProceedsToCharity := true } = false
#guard isSalesSolicitationForCharitablePurposes { isSaleOrOfferToSell := true, publicSafetyOrgNameUsed := true, solelyForActiveMembers := true } = false
#guard isCharity { partyIsPersonOrQualifyingOrg := true, holdsAssetsForCharity := true } = true
#guard isCharity { partyIsPersonOrQualifyingOrg := true, solicitsContributionsForCharity := true } = true
#guard isCharity { partyIsPersonOrQualifyingOrg := true } = false
#guard isCharity { holdsAssetsForCharity := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- request with appeal (P01 P02): (a)(1)
#guard (isSolicitationForCharitablePurposes {isRequestToGive := true, appealForCharitablePurposes := true} == true)

-- request with appeal not disseminated (P01 P02 P11): (c) only adds to the definition, not a requirement
#guard (isSolicitationForCharitablePurposes {isRequestToGive := true, appealForCharitablePurposes := true, disseminatedToPublicInState := false} == true)

-- request no condition (P01): none of (1)-(4) applies
#guard (isSolicitationForCharitablePurposes {isRequestToGive := true, disseminatedToPublicInState := true} == false)

-- appeal but no request (P01): must be a request to give
#guard (isSolicitationForCharitablePurposes {appealForCharitablePurposes := true, charityNameUsedAsInducement := true} == false)

-- request charity name (P01 P03): (a)(2)
#guard (isSolicitationForCharitablePurposes {isRequestToGive := true, charityNameUsedAsInducement := true} == true)

-- request statement (P01 P04): (a)(3)
#guard (isSolicitationForCharitablePurposes {isRequestToGive := true, statementProceedsToCharity := true} == true)

-- request public safety name (P01 P05): (a)(4)
#guard (isSolicitationForCharitablePurposes {isRequestToGive := true, publicSafetyOrgNameUsed := true} == true)

-- request public safety solely members (P01 P05): (a)(4) exception
#guard (isSolicitationForCharitablePurposes {isRequestToGive := true, publicSafetyOrgNameUsed := true, solelyForActiveMembers := true} == false)

-- request public safety solely members plus appeal (P01 P02 P05): (a)(1) still applies
#guard (isSolicitationForCharitablePurposes {isRequestToGive := true, publicSafetyOrgNameUsed := true, solelyForActiveMembers := true, appealForCharitablePurposes := true} == true)

-- sale with appeal (P06 P07): (b)(1)
#guard (isSalesSolicitationForCharitablePurposes {isSaleOrOfferToSell := true, appealForCharitablePurposes := true} == true)

-- sale no condition (P06): none of (1)-(4)
#guard (isSalesSolicitationForCharitablePurposes {isSaleOrOfferToSell := true} == false)

-- appeal but not sale (P06): must be a sale or offer
#guard (isSalesSolicitationForCharitablePurposes {isRequestToGive := true, appealForCharitablePurposes := true} == false)

-- sale charity name (P06 P08): (b)(2)
#guard (isSalesSolicitationForCharitablePurposes {isSaleOrOfferToSell := true, charityNameUsedAsInducement := true} == true)

-- sale proceeds statement (P06 P09): (b)(3)
#guard (isSalesSolicitationForCharitablePurposes {isSaleOrOfferToSell := true, statementProceedsToCharity := true} == true)

-- sale public safety name (P06 P10): (b)(4)
#guard (isSalesSolicitationForCharitablePurposes {isSaleOrOfferToSell := true, publicSafetyOrgNameUsed := true} == true)

-- sale public safety solely members (P06 P10): (b)(4) exception
#guard (isSalesSolicitationForCharitablePurposes {isSaleOrOfferToSell := true, publicSafetyOrgNameUsed := true, solelyForActiveMembers := true} == false)

-- sale public safety solely members plus statement (P06 P09 P10): (b)(3) still applies
#guard (isSalesSolicitationForCharitablePurposes {isSaleOrOfferToSell := true, publicSafetyOrgNameUsed := true, solelyForActiveMembers := true, statementProceedsToCharity := true} == true)

-- charity solicits (P12): (d)
#guard (isCharity {partyIsPersonOrQualifyingOrg := true, solicitsContributionsForCharity := true} == true)

-- charity holds assets (P12): (d)
#guard (isCharity {partyIsPersonOrQualifyingOrg := true, holdsAssetsForCharity := true} == true)

-- charity both (P12): (d)
#guard (isCharity {partyIsPersonOrQualifyingOrg := true, holdsAssetsForCharity := true, solicitsContributionsForCharity := true} == true)

end CaliforniaLaw.BPC.S17510_2
