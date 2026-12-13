/-!
# Vehicle Code § 23303

Status: **passed**

## The law

Stats. 1974, Ch. 545. In force from between 1974-01-01 and 1976-01-01 (exact day not in files).

**P01** The Department of Transportation shall have a lien and may enforce such lien, as provided in Chapter 6.5 (commencing with Section 3067) of Title 14 of Part 4 of Division 3 of the Civil Code, for all tolls and charges provided by this chapter.
-/

namespace CaliforniaLaw.VEH.S23303

/-- A toll or charge (VEH 23303). -/
structure Case where
  /-- P01: the toll or charge is one provided by this chapter of the Vehicle Code. -/
  providedByThisChapter : Bool := true
  deriving DecidableEq, Repr

/-- True if the Department of Transportation has a lien for the toll or charge (P01). Does NOT cover how the lien is enforced (Civil Code procedure). -/
/- "The Department of Transportation shall have a lien ... for all tolls and charges provided by
   this chapter." -/
def departmentHasLien (c : Case) : Bool := c.providedByThisChapter

#guard departmentHasLien {}
#guard departmentHasLien { providedByThisChapter := true }
#guard !departmentHasLien { providedByThisChapter := false }
#guard (departmentHasLien { providedByThisChapter := false }) == false
#guard (departmentHasLien { providedByThisChapter := true }) == true
#guard !(departmentHasLien { providedByThisChapter := false } || false)
#guard departmentHasLien { providedByThisChapter := true } && true
#guard departmentHasLien {} == departmentHasLien { providedByThisChapter := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- default chapter toll (P01): lien for all tolls and charges provided by this chapter
#guard (departmentHasLien {} == true)

-- explicit chapter toll (P01): chapter toll carries lien
#guard (departmentHasLien {providedByThisChapter := true} == true)

-- charge not from this chapter (P01): lien only for tolls and charges provided by this chapter
#guard (departmentHasLien {providedByThisChapter := false} == false)

-- non-chapter charge via decide (P01): outside the chapter
#guard (decide (departmentHasLien {providedByThisChapter := false} = false))

-- chapter toll via decide (P01): within the chapter
#guard (decide (departmentHasLien {} = true))

-- non-chapter negated (P01): outside the chapter
#guard (!(departmentHasLien {providedByThisChapter := false}))

-- anonymous constructor chapter toll (P01): within the chapter
#guard (departmentHasLien ⟨true⟩)

-- anonymous constructor non-chapter (P01): outside the chapter
#guard (!(departmentHasLien ⟨false⟩))

-- the two differ (P01): only chapter tolls carry the lien
#guard (departmentHasLien ⟨true⟩ != departmentHasLien ⟨false⟩)

-- both together (P01): chapter toll yes, other no
#guard ((departmentHasLien ⟨true⟩ && !(departmentHasLien ⟨false⟩)))

-- chapter charge typed (P01): charges provided by chapter carry lien
#guard (departmentHasLien ({providedByThisChapter := true} : Case) == true)

-- non-chapter typed (P01): not provided by chapter
#guard (departmentHasLien ({providedByThisChapter := false} : Case) == false)

end CaliforniaLaw.VEH.S23303
