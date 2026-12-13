/-!
# Vehicle Code § 22519

Status: **passed**

## The law

Stats. 1959, Ch. 1486. In force from between 1959-01-01 and 1961-01-01 (exact day not in files).

**P01** Local authorities may by ordinance or resolution prohibit, restrict or regulate the parking, stopping or standing of vehicles on any offstreet parking facility which it owns or operates.

**P02** No such ordinance or resolution shall apply until signs giving notice thereof have been erected.
-/

/-!
## Points a checker marked as unclear or missing

- The facility being 'offstreet' and the subject matter being parking, stopping, or standing are not separate fields. They are folded into the existing booleans.
-/

namespace CaliforniaLaw.VEH.S22519

/-- Facts about a local parking ordinance or resolution (VEH 22519). -/
structure Case where
  /-- The local authority owns or operates the offstreet parking facility (P01). -/
  facilityOwnedOrOperatedByAuthority : Bool := false
  /-- The authority adopted an ordinance or resolution prohibiting, restricting or regulating parking, stopping or standing there (P01). -/
  ordinanceOrResolutionAdopted : Bool := false
  /-- Signs giving notice of the ordinance or resolution have been erected (P02). -/
  noticeSignsErected : Bool := false
  deriving DecidableEq, Repr

/-- 1 if the ordinance or resolution is validly authorized by this section and applies now (facility owned or operated, adopted, and signs erected); else 0. -/
/- "Local authorities may by ordinance or resolution prohibit, restrict or regulate the parking, stopping or standing of vehicles on any offstreet parking facility which it owns or operates."
   "No such ordinance or resolution shall apply until signs giving notice thereof have been erected." -/
def ordinanceApplies (c : Case) : Nat :=
  if c.facilityOwnedOrOperatedByAuthority && c.ordinanceOrResolutionAdopted && c.noticeSignsErected then 1 else 0

#guard ordinanceApplies {} = 0
#guard ordinanceApplies { facilityOwnedOrOperatedByAuthority := true, ordinanceOrResolutionAdopted := true, noticeSignsErected := true } = 1
#guard ordinanceApplies { facilityOwnedOrOperatedByAuthority := true, ordinanceOrResolutionAdopted := true, noticeSignsErected := false } = 0
#guard ordinanceApplies { facilityOwnedOrOperatedByAuthority := true, ordinanceOrResolutionAdopted := false, noticeSignsErected := true } = 0
#guard ordinanceApplies { facilityOwnedOrOperatedByAuthority := false, ordinanceOrResolutionAdopted := true, noticeSignsErected := true } = 0
#guard ordinanceApplies { noticeSignsErected := true } = 0
#guard ordinanceApplies { facilityOwnedOrOperatedByAuthority := true } = 0
#guard ordinanceApplies { ordinanceOrResolutionAdopted := true } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all three (P01 P02): owned facility, adopted, signs erected
#guard (ordinanceApplies {facilityOwnedOrOperatedByAuthority := true, ordinanceOrResolutionAdopted := true, noticeSignsErected := true} == 1)

-- no signs (P02): does not apply until signs erected
#guard (ordinanceApplies {facilityOwnedOrOperatedByAuthority := true, ordinanceOrResolutionAdopted := true, noticeSignsErected := false} == 0)

-- not owned or operated (P01): only facilities it owns or operates
#guard (ordinanceApplies {facilityOwnedOrOperatedByAuthority := false, ordinanceOrResolutionAdopted := true, noticeSignsErected := true} == 0)

-- not adopted (P01): no ordinance or resolution
#guard (ordinanceApplies {facilityOwnedOrOperatedByAuthority := true, ordinanceOrResolutionAdopted := false, noticeSignsErected := true} == 0)

-- only owned (P01 P02): no ordinance, no signs
#guard (ordinanceApplies {facilityOwnedOrOperatedByAuthority := true} == 0)

-- only adopted (P01 P02): not its facility, no signs
#guard (ordinanceApplies {ordinanceOrResolutionAdopted := true} == 0)

-- only signs (P01 P02): no ordinance, not its facility
#guard (ordinanceApplies {noticeSignsErected := true} == 0)

-- none (P01 P02): nothing
#guard (ordinanceApplies {} == 0)

-- all three, not zero (P01 P02): applies
#guard (ordinanceApplies {facilityOwnedOrOperatedByAuthority := true, ordinanceOrResolutionAdopted := true, noticeSignsErected := true} != 0)

-- all three, decide form (P01 P02): applies
#guard (decide (ordinanceApplies {facilityOwnedOrOperatedByAuthority := true, ordinanceOrResolutionAdopted := true, noticeSignsErected := true} = 1))

-- no signs, not 1 (P02): signs required before it applies
#guard (ordinanceApplies {facilityOwnedOrOperatedByAuthority := true, ordinanceOrResolutionAdopted := true} != 1)

-- not owned, not 1 (P01): facility not owned or operated by authority
#guard (ordinanceApplies {ordinanceOrResolutionAdopted := true, noticeSignsErected := true} != 1)

end CaliforniaLaw.VEH.S22519
