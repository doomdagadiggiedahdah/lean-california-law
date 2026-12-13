/-!
# Business and Professions Code § 17510.6

Status: **passed**

## The law

Stats. 1980, Ch. 1267, Sec. 8. In force from between 1980-01-01 and 1982-01-01 (exact day not in files).

**P01** The provisions of this article shall not apply to solicitations, sales, offers, or attempts to sell within the membership of a charitable organization or upon its regular occupied premises, nor shall it apply to funds raised as authorized by Section 326.5 of the Penal Code.
-/

/-!
## Choices made where the text is open

- Does "within the membership of a charitable organization or upon its regular occupied premises" mean either one is enough? I read it as either (or).
- Does the Penal Code 326.5 exemption need the soliciting organization to be charitable? I read it as independent of that.
-/

/-!
## Points a checker marked as unclear or missing

- the code treats 'within the membership of a charitable organization' and 'upon its regular occupied premises' as requiring the soliciting organization itself to be the charitable organization. That is a fair reading of 'its'.
- the code does not check that the activity is a solicitation, sale, offer or attempt to sell. The Case is assumed to be one.
-/

namespace CaliforniaLaw.BPC.S17510_6

/-- A solicitation, sale, offer or attempt to sell. -/
structure Case where
  /-- The soliciting organization is a charitable organization (P01). -/
  isCharitableOrganization : Bool := false
  /-- The solicitation is within the membership of the charitable organization (P01). -/
  withinMembership : Bool := false
  /-- The solicitation is upon the organization's regular occupied premises (P01). -/
  onRegularOccupiedPremises : Bool := false
  /-- The funds are raised as authorized by Penal Code 326.5 (P01). -/
  fundsAuthorizedUnderPC326_5 : Bool := false
  deriving DecidableEq, Repr

/-- 1 if the provisions of this article apply to the solicitation; 0 if exempt. Does NOT cover what the article requires. -/
-- "The provisions of this article shall not apply to solicitations, sales, offers, or attempts
-- to sell within the membership of a charitable organization or upon its regular occupied
-- premises, nor shall it apply to funds raised as authorized by Section 326.5 of the Penal Code."
-- Plainest reading: the membership/premises exemption needs a charitable organization; the
-- Penal Code 326.5 exemption stands alone.
def articleApplies (c : Case) : Nat :=
  if (c.isCharitableOrganization && (c.withinMembership || c.onRegularOccupiedPremises)) ||
     c.fundsAuthorizedUnderPC326_5 then 0 else 1

#guard articleApplies {} == 1
#guard articleApplies { isCharitableOrganization := true, withinMembership := true } == 0
#guard articleApplies { isCharitableOrganization := true, onRegularOccupiedPremises := true } == 0
#guard articleApplies { isCharitableOrganization := true } == 1
#guard articleApplies { isCharitableOrganization := false, withinMembership := true } == 1
#guard articleApplies { isCharitableOrganization := false, onRegularOccupiedPremises := true } == 1
#guard articleApplies { fundsAuthorizedUnderPC326_5 := true } == 0
#guard articleApplies { isCharitableOrganization := true, withinMembership := true, onRegularOccupiedPremises := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- ordinary solicitation (P01): no exemption
#guard (articleApplies {} == 1)

-- charity within membership (P01): within membership of a charitable organization
#guard (articleApplies {isCharitableOrganization := true, withinMembership := true} == 0)

-- charity on premises (P01): upon its regular occupied premises
#guard (articleApplies {isCharitableOrganization := true, onRegularOccupiedPremises := true} == 0)

-- charity both (P01): exempt
#guard (articleApplies {isCharitableOrganization := true, withinMembership := true, onRegularOccupiedPremises := true} == 0)

-- charity, outside membership and off premises (P01): being a charity alone does not exempt
#guard (articleApplies {isCharitableOrganization := true} == 1)

-- PC 326.5 funds, not charity (P01): funds raised as authorized by PC 326.5
#guard (articleApplies {fundsAuthorizedUnderPC326_5 := true} == 0)

-- PC 326.5 funds, charity (P01): funds raised as authorized by PC 326.5
#guard (articleApplies {isCharitableOrganization := true, fundsAuthorizedUnderPC326_5 := true} == 0)

-- non-charity within membership (P01): membership exemption is for a charitable organization
#guard (articleApplies {isCharitableOrganization := false, withinMembership := true} == 1)

-- non-charity on premises (P01): premises exemption is for a charitable organization
#guard (articleApplies {isCharitableOrganization := false, onRegularOccupiedPremises := true} == 1)

-- non-charity membership and premises (P01): not a charitable organization
#guard (articleApplies {withinMembership := true, onRegularOccupiedPremises := true} == 1)

-- all exemptions (P01): exempt
#guard (articleApplies {isCharitableOrganization := true, withinMembership := true, onRegularOccupiedPremises := true, fundsAuthorizedUnderPC326_5 := true} == 0)

-- non-charity membership plus 326.5 (P01): 326.5 exemption alone suffices
#guard (articleApplies {withinMembership := true, fundsAuthorizedUnderPC326_5 := true} == 0)

end CaliforniaLaw.BPC.S17510_6
