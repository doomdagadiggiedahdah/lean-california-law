/-!
# Civil Code § 1954.216

Status: **passed**

## The law

Stats. 2016, Ch. 623, Sec. 2 (SB 7, 2015-16 session). In force from 2018-01-01.

**P01** (a) This chapter applies to the following:

**P02** (1) All dwelling units offered for rent or rented in a building where submeters were required to be installed pursuant to a building standard adopted in accordance with Section 17922.14 of the Health and Safety Code.

**P03** (2) All dwelling units where submeters are used to charge a tenant
separately for water service.

**P04** (b) Nothing in this chapter shall be construed to apply to any dwelling units other than those described in subdivision (a).

**P05** (c) Nothing in this chapter shall be construed to apply or create a public policy or requirement that favors or disfavors the use of a ratio utility billing system.
-/

namespace CaliforniaLaw.CIV.S1954_216

/-- Facts about one dwelling unit (CIV 1954.216). -/
structure Case where
  /-- Whether the unit is offered for rent or rented in a building where submeters were required to be installed under a building standard adopted under Health and Safety Code 17922.14 (P02). -/
  inBuildingWithRequiredSubmeters : Bool := false
  /-- Whether submeters are used to charge the tenant separately for water service (P03). -/
  submetersUsedToChargeSeparately : Bool := false
  /-- Whether the building uses a ratio utility billing system; this has no effect on applicability (P05). -/
  usesRatioUtilityBilling : Bool := false
  deriving DecidableEq, Repr

/-- Whether this chapter applies to the dwelling unit (P01, P04). -/
/- "(a) This chapter applies to the following: (1) All dwelling units offered for rent or rented in a building where submeters were required to be installed pursuant to a building standard ... (2) All dwelling units where submeters are used to charge a tenant separately for water service.
   (b) Nothing in this chapter shall be construed to apply to any dwelling units other than those described in subdivision (a).
   (c) Nothing in this chapter shall be construed to apply or create a public policy or requirement that favors or disfavors the use of a ratio utility billing system."
   Either (1) or (2) suffices; nothing else; ratio billing is ignored. -/
def chapterApplies (c : Case) : Bool :=
  c.inBuildingWithRequiredSubmeters || c.submetersUsedToChargeSeparately

#guard chapterApplies {} = false
#guard chapterApplies { inBuildingWithRequiredSubmeters := true } = true
#guard chapterApplies { submetersUsedToChargeSeparately := true } = true
#guard chapterApplies { inBuildingWithRequiredSubmeters := true, submetersUsedToChargeSeparately := true } = true
#guard chapterApplies { usesRatioUtilityBilling := true } = false
#guard chapterApplies { usesRatioUtilityBilling := true, submetersUsedToChargeSeparately := true } = true
#guard chapterApplies { usesRatioUtilityBilling := true, inBuildingWithRequiredSubmeters := true } = true
#guard chapterApplies { usesRatioUtilityBilling := false } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no facts (P01 P04): neither (a)(1) nor (a)(2); (b) excludes other units
#guard (chapterApplies {} == false)

-- required-submeter building only (P01 P02): (a)(1)
#guard (chapterApplies {inBuildingWithRequiredSubmeters := true} == true)

-- submeters charge separately only (P01 P03): (a)(2)
#guard (chapterApplies {submetersUsedToChargeSeparately := true} == true)

-- both (a)(1) and (a)(2) (P02 P03): both categories
#guard (chapterApplies {inBuildingWithRequiredSubmeters := true, submetersUsedToChargeSeparately := true} == true)

-- ratio billing only (P04 P05): RUBS is not a category in (a); (b) excludes others
#guard (chapterApplies {usesRatioUtilityBilling := true} == false)

-- ratio billing plus required-submeter building (P02 P05): (c) neither favors nor disfavors RUBS; (a)(1) still applies
#guard (chapterApplies {inBuildingWithRequiredSubmeters := true, usesRatioUtilityBilling := true} == true)

-- ratio billing plus separate submeter charge (P03 P05): (a)(2) applies regardless of RUBS
#guard (chapterApplies {submetersUsedToChargeSeparately := true, usesRatioUtilityBilling := true} == true)

-- all three true (P02 P03 P05): covered
#guard (chapterApplies {inBuildingWithRequiredSubmeters := true, submetersUsedToChargeSeparately := true, usesRatioUtilityBilling := true} == true)

-- explicit all false (P04): not in (a)
#guard (chapterApplies {inBuildingWithRequiredSubmeters := false, submetersUsedToChargeSeparately := false, usesRatioUtilityBilling := false} == false)

-- building true, charge explicitly false (P02): (a)(1) alone suffices
#guard (chapterApplies {inBuildingWithRequiredSubmeters := true, submetersUsedToChargeSeparately := false} == true)

-- charge true, building explicitly false (P03): (a)(2) alone suffices
#guard (chapterApplies {inBuildingWithRequiredSubmeters := false, submetersUsedToChargeSeparately := true} == true)

-- ratio true, others false, decide form (P04 P05): RUBS alone does not bring unit within chapter
#guard (decide (chapterApplies {usesRatioUtilityBilling := true, inBuildingWithRequiredSubmeters := false} = false))

end CaliforniaLaw.CIV.S1954_216
