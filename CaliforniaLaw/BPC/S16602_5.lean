/-!
# Business and Professions Code § 16602.5

Status: **passed**

## The law

Stats. 2006, Ch. 495, Sec. 2 (AB 339, 2005-06 session). In force from 2007-01-01.

**P01** Any member may, upon or in anticipation of a dissolution of, or the termination of his or her interest in, a limited liability company (including a series of a limited liability company formed under the laws of a jurisdiction recognizing such a series), agree that he or she or it will not carry on a similar business within a specified geographic area where the limited liability company business has been transacted, so long as any other member of the limited liability company, or any person deriving title to the business or its goodwill from any such other member of the limited liability company, carries on a like business therein.
-/

/-!
## Choices made where the text is open

- "So long as" another member or successor carries on a like business: read as a present condition for the covenant to be permitted (header flag). It could instead mean the covenant lapses once no one carries on the business; the header holds no dates to model that.
- "Upon or in anticipation of a dissolution of, or the termination of his or her interest" is read as dissolution or termination, either one.
- "Specified geographic area where the business has been transacted" is read as the whole restricted area must be one where the business was transacted.
-/

/-!
## Points a checker marked as unclear or missing

- 'so long as' sets how long the restraint lasts, not just whether it is valid when made. The code checks it as a present condition, which is a fair way to evaluate it at a given moment.
- 'specified' area and 'where the business has been transacted' share one field, so a restraint over a broader area that only partly overlaps cannot be expressed (e.g. partial enforceability).
-/

namespace CaliforniaLaw.BPC.S16602_5

/-- Facts about a member's agreement not to compete with an LLC (BPC 16602.5). -/
structure Case where
  /-- The agreement was made upon or in anticipation of dissolution of the LLC (including a series) or termination of the member's interest (P01). -/
  madeUponOrInAnticipationOfDissolutionOrTermination : Bool := false
  /-- The restriction is limited to a specified geographic area where the LLC business has been transacted (P01). -/
  limitedToAreaWhereBusinessTransacted : Bool := false
  /-- Another member of the LLC, or a person deriving title to the business or goodwill from such a member, carries on a like business in that area (P01). -/
  otherMemberOrSuccessorCarriesOnLikeBusiness : Bool := false
  /-- The person bound is a member of the LLC (P01). -/
  isMember : Bool := false
  deriving DecidableEq, Repr

/-- 1 if the covenant not to compete is permitted by this section; 0 otherwise. Covers only this section's permission, not other law. (P01) -/
-- "Any member may, upon or in anticipation of a dissolution of, or the termination of his or her
-- interest in, a limited liability company ..., agree that he or she or it will not carry on a
-- similar business within a specified geographic area where the limited liability company
-- business has been transacted, so long as any other member ..., or any person deriving title
-- to the business or its goodwill from any such other member ..., carries on a like business therein."
-- Plain reading: all four conditions are required.
def covenantPermitted (c : Case) : Nat :=
  if c.isMember && c.madeUponOrInAnticipationOfDissolutionOrTermination &&
     c.limitedToAreaWhereBusinessTransacted && c.otherMemberOrSuccessorCarriesOnLikeBusiness
  then 1 else 0

#guard covenantPermitted ({} : Case) == 0
#guard covenantPermitted ({ isMember := true, madeUponOrInAnticipationOfDissolutionOrTermination := true, limitedToAreaWhereBusinessTransacted := true, otherMemberOrSuccessorCarriesOnLikeBusiness := true } : Case) == 1
#guard covenantPermitted ({ madeUponOrInAnticipationOfDissolutionOrTermination := true, limitedToAreaWhereBusinessTransacted := true, otherMemberOrSuccessorCarriesOnLikeBusiness := true } : Case) == 0
#guard covenantPermitted ({ isMember := true, limitedToAreaWhereBusinessTransacted := true, otherMemberOrSuccessorCarriesOnLikeBusiness := true } : Case) == 0
#guard covenantPermitted ({ isMember := true, madeUponOrInAnticipationOfDissolutionOrTermination := true, otherMemberOrSuccessorCarriesOnLikeBusiness := true } : Case) == 0
#guard covenantPermitted ({ isMember := true, madeUponOrInAnticipationOfDissolutionOrTermination := true, limitedToAreaWhereBusinessTransacted := true } : Case) == 0
#guard covenantPermitted ({ isMember := true } : Case) == 0
#guard covenantPermitted ({ isMember := true, madeUponOrInAnticipationOfDissolutionOrTermination := true, limitedToAreaWhereBusinessTransacted := true, otherMemberOrSuccessorCarriesOnLikeBusiness := false } : Case) == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions (P01): member, timing, area, other member carries on
#guard (covenantPermitted {isMember := true, madeUponOrInAnticipationOfDissolutionOrTermination := true, limitedToAreaWhereBusinessTransacted := true, otherMemberOrSuccessorCarriesOnLikeBusiness := true} == 1)

-- not a member (P01): any member may
#guard (covenantPermitted {madeUponOrInAnticipationOfDissolutionOrTermination := true, limitedToAreaWhereBusinessTransacted := true, otherMemberOrSuccessorCarriesOnLikeBusiness := true} == 0)

-- not upon dissolution or termination (P01): must be upon or in anticipation of dissolution or termination
#guard (covenantPermitted {isMember := true, limitedToAreaWhereBusinessTransacted := true, otherMemberOrSuccessorCarriesOnLikeBusiness := true} == 0)

-- area not limited (P01): specified area where business transacted
#guard (covenantPermitted {isMember := true, madeUponOrInAnticipationOfDissolutionOrTermination := true, otherMemberOrSuccessorCarriesOnLikeBusiness := true} == 0)

-- no other member carries on (P01): so long as another member or successor carries on
#guard (covenantPermitted {isMember := true, madeUponOrInAnticipationOfDissolutionOrTermination := true, limitedToAreaWhereBusinessTransacted := true} == 0)

-- defaults (P01): nothing met
#guard (covenantPermitted {} == 0)

-- member only (P01): other conditions missing
#guard (covenantPermitted {isMember := true} == 0)

-- member and timing only (P01): area and continuing business missing
#guard (covenantPermitted {isMember := true, madeUponOrInAnticipationOfDissolutionOrTermination := true} == 0)

-- missing area and other business (P01): two conditions missing
#guard (covenantPermitted {isMember := true, madeUponOrInAnticipationOfDissolutionOrTermination := true, limitedToAreaWhereBusinessTransacted := false, otherMemberOrSuccessorCarriesOnLikeBusiness := false} == 0)

-- missing member and timing (P01): two conditions missing
#guard (covenantPermitted {limitedToAreaWhereBusinessTransacted := true, otherMemberOrSuccessorCarriesOnLikeBusiness := true} == 0)

-- other business only (P01): other conditions missing
#guard (covenantPermitted {otherMemberOrSuccessorCarriesOnLikeBusiness := true} == 0)

-- area only (P01): other conditions missing
#guard (covenantPermitted {limitedToAreaWhereBusinessTransacted := true} == 0)

end CaliforniaLaw.BPC.S16602_5
