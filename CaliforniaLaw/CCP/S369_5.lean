/-!
# Code of Civil Procedure § 369.5

Status: **passed**

## The law

Stats. 1992, Ch. 178, Sec. 13 (SB 1496, 1991-92 session). In force from 1993-01-01.

**P01** (a) A partnership or other unincorporated association, whether organized for profit or not, may sue and be sued in the name it has assumed or by which it is known.

**P02** (b) A member of the partnership or other unincorporated association may be joined as a party in an action against the unincorporated association.

**P03** If service of process is made on the member as an individual, whether or not the member is also served as a person upon whom service is made on behalf of the
unincorporated association, a judgment against the member based on the member’s personal liability may be obtained in the action, whether the liability is joint, joint and several, or several.
-/

/-!
## Choices made where the text is open

- P03 says a judgment may be obtained against a member served as an individual; there is no "joined" fact in the header, so I treat "may be joined" (P02) as joined. Please confirm.
- Whether the member is actually personally liable (joint, several, etc.) comes from other law and is a given fact.
- Whether the entity "may be sued in its assumed name" when the name used is not its assumed or known name (P01 grants permission for that name but does not forbid others).
- Member joinder or personal judgment when the entity is not a partnership or unincorporated association.
-/

namespace CaliforniaLaw.CCP.S369_5

/-- Facts about a lawsuit involving a partnership or unincorporated association (Code of Civil Procedure 369.5). -/
structure Case where
  /-- The entity is a partnership or other unincorporated association, for profit or not (P01). -/
  isPartnershipOrUnincorporatedAssociation : Bool := true
  /-- The name used in the suit is the name the entity assumed or is known by (P01). -/
  usesAssumedOrKnownName : Bool := true
  /-- The person is a member of the partnership or association (P02). -/
  isMember : Bool := false
  /-- The action is against the unincorporated association (P02). -/
  actionAgainstAssociation : Bool := true
  /-- The member was served process as an individual, whether or not also served on behalf of the association (P03). -/
  memberServedAsIndividual : Bool := false
  /-- The member is personally liable, whether jointly, jointly and severally, or severally (P03). -/
  memberPersonallyLiable : Bool := false
  deriving DecidableEq, Repr

/-- True if the entity may sue or be sued in its assumed or known name (P01). -/
/- "A partnership or other unincorporated association, whether organized for profit or not, may sue and be
   sued in the name it has assumed or by which it is known." -/
def mayBeSuedInAssumedName (c : Case) : Bool :=
  c.isPartnershipOrUnincorporatedAssociation && c.usesAssumedOrKnownName

/-- True if the member may be joined as a party in the action against the association (P02). Does NOT cover whether a judgment against the member is available. -/
/- "A member of the partnership or other unincorporated association may be joined as a party in an action
   against the unincorporated association." -/
def memberMayBeJoined (c : Case) : Bool :=
  c.isPartnershipOrUnincorporatedAssociation && c.isMember && c.actionAgainstAssociation

/-- True if a judgment against the member based on personal liability may be obtained in the action (P03): the member is joined, served as an individual, and personally liable. -/
/- "If service of process is made on the member as an individual, whether or not the member is also served
   as a person upon whom service is made on behalf of the unincorporated association, a judgment against
   the member based on the member's personal liability may be obtained in the action, whether the
   liability is joint, joint and several, or several." -/
def personalJudgmentAgainstMemberAvailable (c : Case) : Bool :=
  memberMayBeJoined c && c.memberServedAsIndividual && c.memberPersonallyLiable

#guard mayBeSuedInAssumedName {} == true
#guard mayBeSuedInAssumedName { usesAssumedOrKnownName := false } == false
#guard mayBeSuedInAssumedName { isPartnershipOrUnincorporatedAssociation := false } == false
#guard memberMayBeJoined { isMember := true } == true
#guard memberMayBeJoined {} == false
#guard memberMayBeJoined { isMember := true, actionAgainstAssociation := false } == false
#guard personalJudgmentAgainstMemberAvailable { isMember := true, memberServedAsIndividual := true, memberPersonallyLiable := true } == true
#guard personalJudgmentAgainstMemberAvailable { isMember := true, memberServedAsIndividual := false, memberPersonallyLiable := true } == false
#guard personalJudgmentAgainstMemberAvailable { isMember := true, memberServedAsIndividual := true, memberPersonallyLiable := false } == false
#guard personalJudgmentAgainstMemberAvailable { isMember := false, memberServedAsIndividual := true, memberPersonallyLiable := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- association in its name (P01): (a)
#guard (mayBeSuedInAssumedName {} == true)

-- not an association (P01): only partnerships and unincorporated associations
#guard (mayBeSuedInAssumedName {isPartnershipOrUnincorporatedAssociation := false} == false)

-- member may be joined (P02): (b)
#guard (memberMayBeJoined {isMember := true} == true)

-- non-member (P02): only members
#guard (memberMayBeJoined {isMember := false} == false)

-- member, action not against association (P02): joinder in action against the association
#guard (memberMayBeJoined {isMember := true, actionAgainstAssociation := false} == false)

-- member joined without service, still joinable (P02): joinder not conditioned on service or liability
#guard (memberMayBeJoined {isMember := true, memberServedAsIndividual := false, memberPersonallyLiable := false} == true)

-- personal judgment available (P02 P03): served individually and personally liable
#guard (personalJudgmentAgainstMemberAvailable {isMember := true, memberServedAsIndividual := true, memberPersonallyLiable := true} == true)

-- not served individually (P03): individual service required
#guard (personalJudgmentAgainstMemberAvailable {isMember := true, memberServedAsIndividual := false, memberPersonallyLiable := true} == false)

-- not personally liable (P03): judgment based on personal liability
#guard (personalJudgmentAgainstMemberAvailable {isMember := true, memberServedAsIndividual := true, memberPersonallyLiable := false} == false)

-- non-member served (P02 P03): only members joined
#guard (personalJudgmentAgainstMemberAvailable {isMember := false, memberServedAsIndividual := true, memberPersonallyLiable := true} == false)

-- action not against association (P02 P03): the action is the one against the association
#guard (personalJudgmentAgainstMemberAvailable {isMember := true, actionAgainstAssociation := false, memberServedAsIndividual := true, memberPersonallyLiable := true} == false)

-- defaults (P03): not a member
#guard (personalJudgmentAgainstMemberAvailable {} == false)

end CaliforniaLaw.CCP.S369_5
