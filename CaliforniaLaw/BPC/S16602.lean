/-!
# Business and Professions Code § 16602

Status: **passed**

## The law

Stats. 2002, Ch. 179, Sec. 2 (AB 601, 2001-02 session). In force from 2003-01-01.

**P01** (a) Any partner may, upon or in anticipation of any of the circumstances described in subdivision (b), agree that he or she will not carry on a similar business within a specified geographic area where the partnership business has been transacted, so long as any other member of the partnership, or any person deriving title to the business or its goodwill from any such other member of the partnership, carries on a like business therein.

**P02** (b) Subdivision (a) applies to either of the following circumstances:

**P03** (1) A dissolution of the partnership.

**P04** (2) Dissociation of the partner from the partnership.
-/

/-!
## Choices made where the text is open

- "Similar business" and "like business" are not defined; a court decides. I used the header flags.
- Duration: the section lets the restriction last "so long as" another member or successor carries on a like business. The function takes a single flag for that, as the stated duration (restrictionDays) cannot be checked against a future fact. A person should say whether a fixed-length restriction is permitted at signing.
- "Specified geographic area where the partnership business has been transacted": I treated the single header flag as covering both "specified" and "where business was transacted".
- The agreement is permitted only on or in anticipation of dissolution or dissociation. I did not model the timing, only the circumstance.
- Whether a stated fixed duration (restrictionDays > 0) affects permission: the section limits the restraint to "so long as" another member or successor carries on a like business, but does not say whether an agreement with a fixed term is permitted, void, or permitted only in part.
- Whether the other member or successor must already carry on the like business when the agreement is made (it may be made "in anticipation of" dissolution/dissociation).
-/

/-!
## Points a checker marked as unclear or missing

- 'so long as' another member or successor carries on a like business (P01) limits how long the restraint lasts. The code treats it as a present yes/no condition on whether the agreement is permitted. restrictionDays is ignored. That is a fair snapshot reading.
- The code requires the restraint to be limited to a 'similar business' (P01) and to a specified area where the partnership did business. Both are fair readings of the permitted scope.
-/

namespace CaliforniaLaw.BPC.S16602

/-- The circumstance in anticipation of or upon which the agreement is made (P02-P04). -/
inductive Circumstance where
  /-- Dissolution of the partnership. -/
  | dissolution
  /-- Dissociation of the partner from the partnership. -/
  | dissociation
  /-- Neither. -/
  | neither
  deriving DecidableEq, Repr

/-- Facts about a partner's agreement not to compete (BPC 16602). -/
structure Case where
  /-- True if the person agreeing is a partner (P01). -/
  isPartner : Bool := false
  /-- The circumstance upon or in anticipation of which the agreement is made (P01, P02). -/
  circumstance : Circumstance := Circumstance.neither
  /-- True if the agreement is limited to a specified geographic area where the partnership business has been transacted (P01). -/
  limitedToAreaOfPartnershipBusiness : Bool := false
  /-- True if another member of the partnership, or a person deriving title to the business or goodwill from such a member, carries on a like business in that area (P01). -/
  otherMemberOrSuccessorCarriesOnLikeBusiness : Bool := false
  /-- True if the agreement restrains only carrying on a business similar to the partnership's (P01). False if it also bars other, dissimilar work or businesses. -/
  limitedToSimilarBusiness : Bool := false
  /-- How long the restriction is stated to last, in days; 0 if unspecified. -/
  restrictionDays : Nat := 0
  deriving DecidableEq, Repr

/-- True if this section permits the agreement. For the duration, the restriction is permitted only while the other member or successor carries on a like business there. It does NOT cover other legal validity. -/
-- P01: "Any partner may, upon or in anticipation of any of the circumstances described in
-- subdivision (b), agree that he or she will not carry on a similar business within a specified
-- geographic area where the partnership business has been transacted, so long as any other member
-- of the partnership, or any person deriving title to the business or its goodwill from any such
-- other member of the partnership, carries on a like business therein."
-- P02-P04: "(b) ... (1) A dissolution of the partnership. (2) Dissociation of the partner"
-- The "so long as" limit is modelled by the other-member flag; restrictionDays is not used.
def agreementPermitted (c : Case) : Bool :=
  c.isPartner &&
  (match c.circumstance with
   | Circumstance.dissolution => true
   | Circumstance.dissociation => true
   | Circumstance.neither => false) &&
  c.limitedToAreaOfPartnershipBusiness &&
  c.limitedToSimilarBusiness &&
  c.otherMemberOrSuccessorCarriesOnLikeBusiness

def ok : Case :=
  { isPartner := true, circumstance := Circumstance.dissolution,
    limitedToAreaOfPartnershipBusiness := true,
    otherMemberOrSuccessorCarriesOnLikeBusiness := true,
    limitedToSimilarBusiness := true }

#guard agreementPermitted ok == true
#guard agreementPermitted { ok with circumstance := Circumstance.dissociation } == true
#guard agreementPermitted { ok with circumstance := Circumstance.neither } == false
#guard agreementPermitted { ok with isPartner := false } == false
#guard agreementPermitted { ok with limitedToAreaOfPartnershipBusiness := false } == false
#guard agreementPermitted { ok with limitedToSimilarBusiness := false } == false
#guard agreementPermitted { ok with otherMemberOrSuccessorCarriesOnLikeBusiness := false } == false
#guard agreementPermitted { ok with restrictionDays := 365 } == true
#guard agreementPermitted {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- dissolution all met (P01 P02 P03): all P01 conditions, dissolution
#guard (agreementPermitted {isPartner := true, circumstance := Circumstance.dissolution, limitedToAreaOfPartnershipBusiness := true, otherMemberOrSuccessorCarriesOnLikeBusiness := true, limitedToSimilarBusiness := true} == true)

-- dissociation all met (P01 P02 P04): dissociation is a listed circumstance
#guard (agreementPermitted {isPartner := true, circumstance := Circumstance.dissociation, limitedToAreaOfPartnershipBusiness := true, otherMemberOrSuccessorCarriesOnLikeBusiness := true, limitedToSimilarBusiness := true} == true)

-- neither circumstance (P02): must be upon or in anticipation of dissolution or dissociation
#guard (agreementPermitted {isPartner := true, circumstance := Circumstance.neither, limitedToAreaOfPartnershipBusiness := true, otherMemberOrSuccessorCarriesOnLikeBusiness := true, limitedToSimilarBusiness := true} == false)

-- not a partner (P01): only a partner
#guard (agreementPermitted {isPartner := false, circumstance := Circumstance.dissolution, limitedToAreaOfPartnershipBusiness := true, otherMemberOrSuccessorCarriesOnLikeBusiness := true, limitedToSimilarBusiness := true} == false)

-- area not limited (P01): must be specified area where business transacted
#guard (agreementPermitted {isPartner := true, circumstance := Circumstance.dissolution, limitedToAreaOfPartnershipBusiness := false, otherMemberOrSuccessorCarriesOnLikeBusiness := true, limitedToSimilarBusiness := true} == false)

-- no one carries on (P01): only so long as another member or successor carries on like business
#guard (agreementPermitted {isPartner := true, circumstance := Circumstance.dissolution, limitedToAreaOfPartnershipBusiness := true, otherMemberOrSuccessorCarriesOnLikeBusiness := false, limitedToSimilarBusiness := true} == false)

-- dissimilar business barred (P01): only a similar business may be restrained
#guard (agreementPermitted {isPartner := true, circumstance := Circumstance.dissolution, limitedToAreaOfPartnershipBusiness := true, otherMemberOrSuccessorCarriesOnLikeBusiness := true, limitedToSimilarBusiness := false} == false)

-- defaults (P01): nothing met
#guard (agreementPermitted {} == false)

-- dissociation area not limited (P01 P04): area requirement
#guard (agreementPermitted {isPartner := true, circumstance := Circumstance.dissociation, limitedToAreaOfPartnershipBusiness := false, otherMemberOrSuccessorCarriesOnLikeBusiness := true, limitedToSimilarBusiness := true} == false)

-- dissociation no successor (P01 P04): so-long-as condition
#guard (agreementPermitted {isPartner := true, circumstance := Circumstance.dissociation, limitedToAreaOfPartnershipBusiness := true, otherMemberOrSuccessorCarriesOnLikeBusiness := false, limitedToSimilarBusiness := true} == false)

-- dissociation non-partner (P01 P04): only a partner
#guard (agreementPermitted {isPartner := false, circumstance := Circumstance.dissociation, limitedToAreaOfPartnershipBusiness := true, otherMemberOrSuccessorCarriesOnLikeBusiness := true, limitedToSimilarBusiness := true} == false)

-- dissociation dissimilar (P01 P04): similar business only
#guard (agreementPermitted {isPartner := true, circumstance := Circumstance.dissociation, limitedToAreaOfPartnershipBusiness := true, otherMemberOrSuccessorCarriesOnLikeBusiness := true, limitedToSimilarBusiness := false} == false)

end CaliforniaLaw.BPC.S16602
