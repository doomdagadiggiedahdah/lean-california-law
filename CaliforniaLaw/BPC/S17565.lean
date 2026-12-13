/-!
# Business and Professions Code § 17565

Status: **passed**

## The law

Stats. 1961, Ch. 1733. In force from between 1961-01-01 and 1963-01-01 (exact day not in files).

**P01** It shall be unlawful for any owner or operator of any establishment within the scope of this article to post or maintain posted on outdoor or outside advertising signs rates for accommodations in any such establishment unless there shall be posted prominently and conspicuously in the area where guests are normally registered, a list of all rooms or other rental units offered for rental by such establishment, and the rates charged for each room when occupied by one person or two persons, and the rate charged for each additional occupant.
-/

/-!
## Choices made where the text is open

- "rates charged for each room when occupied by one person or two persons": read as requiring both the one-person and the two-person rate, not either one. Confirm.
- The scope of "this article" is taken as a single yes/no from the facts.
- List gives the one-person rate but not the two-person rate, or the reverse: "rates charged for each room when occupied by one person or two persons" could be read as requiring both rates or as allowing either.
-/

/-!
## Points a checker marked as unclear or missing

- 'when occupied by one person or two persons' is read as requiring both the one-person and the two-person rate. That's a fair reading of 'the rates charged for each room'.
- 'prominently and conspicuously' and 'in the area where guests are normally registered' are merged into listPostedAtRegistration.
- Case has no field for whether the actor is an owner or operator of the establishment. P01 reaches only owners and operators, so a non-owner/operator who posted the sign would wrongly come out unlawful.
-/

namespace CaliforniaLaw.BPC.S17565

/-- Facts about one establishment's posting of rates (BPC 17565). -/
structure Case where
  /-- P01: the establishment is within the scope of the article (one yes/no, decided by other sections). -/
  withinScope : Bool := false
  /-- P01: rates for accommodations are posted or maintained on outdoor or outside advertising signs. -/
  ratesOnOutdoorSigns : Bool := false
  /-- P01: a list is posted prominently and conspicuously in the area where guests are normally registered. -/
  listPostedAtRegistration : Bool := false
  /-- P01: the list includes all rooms or other rental units offered for rental. -/
  listIncludesAllUnits : Bool := false
  /-- P01: the list gives the rate for each room when occupied by one person. -/
  listsOnePersonRate : Bool := false
  /-- P01: the list gives the rate for each room when occupied by two persons. -/
  listsTwoPersonRate : Bool := false
  /-- P01: the list gives the rate for each additional occupant. -/
  listsAdditionalOccupantRate : Bool := false
  deriving DecidableEq, Repr

/-- 1 if the owner or operator's conduct is unlawful under this section, 0 otherwise. Does not cover penalties. -/
-- "It shall be unlawful for any owner or operator of any establishment within the scope of this article
-- to post or maintain posted on outdoor or outside advertising signs rates for accommodations ... unless
-- there shall be posted prominently and conspicuously in the area where guests are normally registered,
-- a list of all rooms or other rental units ..., and the rates charged for each room when occupied by one
-- person or two persons, and the rate charged for each additional occupant."
-- Unlawful if in scope, rates are on outdoor signs, and the list is missing any required element.
-- "one person or two persons" is read as both rates being required (the rate for each occupancy).
def isUnlawful (c : Case) : Nat :=
  if c.withinScope && c.ratesOnOutdoorSigns
      && !(c.listPostedAtRegistration && c.listIncludesAllUnits && c.listsOnePersonRate
            && c.listsTwoPersonRate && c.listsAdditionalOccupantRate) then 1 else 0

#guard isUnlawful { withinScope := true, ratesOnOutdoorSigns := true } = 1
#guard isUnlawful { withinScope := true, ratesOnOutdoorSigns := true, listPostedAtRegistration := true, listIncludesAllUnits := true, listsOnePersonRate := true, listsTwoPersonRate := true, listsAdditionalOccupantRate := true } = 0
#guard isUnlawful { withinScope := true, ratesOnOutdoorSigns := true, listPostedAtRegistration := true, listIncludesAllUnits := true, listsOnePersonRate := true, listsTwoPersonRate := true } = 1
#guard isUnlawful { withinScope := true, ratesOnOutdoorSigns := true, listPostedAtRegistration := true, listIncludesAllUnits := true, listsOnePersonRate := true, listsAdditionalOccupantRate := true } = 1
#guard isUnlawful { withinScope := true, ratesOnOutdoorSigns := true, listPostedAtRegistration := true, listsOnePersonRate := true, listsTwoPersonRate := true, listsAdditionalOccupantRate := true } = 1
#guard isUnlawful { withinScope := true, ratesOnOutdoorSigns := true, listIncludesAllUnits := true, listsOnePersonRate := true, listsTwoPersonRate := true, listsAdditionalOccupantRate := true } = 1
#guard isUnlawful { withinScope := false, ratesOnOutdoorSigns := true } = 0
#guard isUnlawful { withinScope := true, ratesOnOutdoorSigns := false } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- fully compliant list (P01): outdoor rates allowed when the full list is posted
#guard (isUnlawful {withinScope := true, ratesOnOutdoorSigns := true, listPostedAtRegistration := true, listIncludesAllUnits := true, listsOnePersonRate := true, listsTwoPersonRate := true, listsAdditionalOccupantRate := true} == 0)

-- outdoor rates, no list (P01): posting outdoor rates without the list is unlawful
#guard (isUnlawful {withinScope := true, ratesOnOutdoorSigns := true} == 1)

-- outside scope (P01): applies only to establishments within the article
#guard (isUnlawful {withinScope := false, ratesOnOutdoorSigns := true} == 0)

-- no outdoor rates, no list (P01): list needed only when rates posted outdoors
#guard (isUnlawful {withinScope := true, ratesOnOutdoorSigns := false} == 0)

-- complete list not at registration area (P01): must be posted prominently where guests register
#guard (isUnlawful {withinScope := true, ratesOnOutdoorSigns := true, listPostedAtRegistration := false, listIncludesAllUnits := true, listsOnePersonRate := true, listsTwoPersonRate := true, listsAdditionalOccupantRate := true} == 1)

-- list missing some units (P01): list must cover all rooms or rental units
#guard (isUnlawful {withinScope := true, ratesOnOutdoorSigns := true, listPostedAtRegistration := true, listIncludesAllUnits := false, listsOnePersonRate := true, listsTwoPersonRate := true, listsAdditionalOccupantRate := true} == 1)

-- missing additional occupant rate (P01): must give rate for each additional occupant
#guard (isUnlawful {withinScope := true, ratesOnOutdoorSigns := true, listPostedAtRegistration := true, listIncludesAllUnits := true, listsOnePersonRate := true, listsTwoPersonRate := true, listsAdditionalOccupantRate := false} == 1)

-- missing one- and two-person rates (P01): no occupancy rates per room
#guard (isUnlawful {withinScope := true, ratesOnOutdoorSigns := true, listPostedAtRegistration := true, listIncludesAllUnits := true, listsOnePersonRate := false, listsTwoPersonRate := false, listsAdditionalOccupantRate := true} == 1)

-- out of scope, nothing (P01): nothing posted, out of scope
#guard (isUnlawful {} == 0)

-- out of scope with full list (P01): outside scope
#guard (isUnlawful {withinScope := false, ratesOnOutdoorSigns := true, listPostedAtRegistration := true, listIncludesAllUnits := true, listsOnePersonRate := true, listsTwoPersonRate := true, listsAdditionalOccupantRate := true} == 0)

-- list posted with units but no rates (P01): rates missing from list
#guard (isUnlawful {withinScope := true, ratesOnOutdoorSigns := true, listPostedAtRegistration := true, listIncludesAllUnits := true} == 1)

-- no outdoor rates, full list (P01): no outdoor rates posted
#guard (isUnlawful {withinScope := true, ratesOnOutdoorSigns := false, listPostedAtRegistration := true, listIncludesAllUnits := true, listsOnePersonRate := true, listsTwoPersonRate := true, listsAdditionalOccupantRate := true} == 0)

-- no outdoor rates, partial list (P01): duty arises only when rates posted outdoors
#guard (isUnlawful {withinScope := true, ratesOnOutdoorSigns := false, listPostedAtRegistration := true, listsOnePersonRate := true} == 0)

end CaliforniaLaw.BPC.S17565
