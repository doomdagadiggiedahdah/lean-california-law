/-!
# Vehicle Code § 22506

Status: **passed**

## The law

Stats. 1987, Ch. 455, Sec. 3. In force from between 1987-01-01 and 1989-01-01 (exact day not in files).

**P01** Local authorities may by ordinance or resolution prohibit or restrict the stopping, standing, or parking of vehicles on a state highway, in their respective jurisdictions, if the ordinance or resolution is first submitted to and approved in writing by the Department of Transportation, except that where maintenance of any state highway is delegated by the Department of Transportation to a city, the department may also delegate to the city the powers conferred on the department.
-/

/-!
## Choices made where the text is open

- P01: "the powers conferred on the department" is read as including the power to approve; a city holding delegated maintenance and delegated powers needs no separate Department approval. Is that right, or is approval still needed?
- P01: if the powers were delegated only partly (e.g. not the approval power), the header has no field for it.
- City with maintenance and the department's powers delegated, but no Caltrans written approval: the section does not say whether delegated power means the city can approve its own ordinance, so it may or may not restrict.
- Powers delegated to the city without maintenance being delegated, or to an authority that is not a city: the section gives no clear result.
-/

/-!
## Points a checker marked as unclear or missing

- the 'except that' clause only says the department 'may also delegate' its powers to the city. The code reads this as letting the city approve its own ordinance in place of Caltrans approval. That is a fair reading.
- 'in their respective jurisdictions' is folded into isStateHighway's description and is not a separate fact. A state highway outside the authority's jurisdiction cannot be expressed apart from setting isStateHighway false.
- approval must come 'first', before adoption. The timing is folded into approvedInWritingByCaltrans.
-/

namespace CaliforniaLaw.VEH.S22506

/-- Facts about a local restriction on stopping, standing or parking on a highway (VEH 22506). -/
structure Case where
  /-- P01: the highway is a state highway within the local authority's jurisdiction. -/
  isStateHighway : Bool := true
  /-- P01: the ordinance or resolution was first submitted to and approved in writing by the Department of Transportation. -/
  approvedInWritingByCaltrans : Bool := false
  /-- P01: the local authority is a city. -/
  authorityIsCity : Bool := false
  /-- P01: the Department delegated maintenance of the state highway to the city. -/
  maintenanceDelegatedToCity : Bool := false
  /-- P01: the Department also delegated its powers to the city for that highway. -/
  powersDelegatedToCity : Bool := false
  deriving DecidableEq, Repr

/-- Whether the local authority may prohibit or restrict stopping, standing or parking on this highway by ordinance or resolution under this section (P01).
It does NOT cover restrictions on other roads or the content of the restriction. -/
/- P01: "Local authorities may by ordinance or resolution prohibit or restrict the stopping, standing, or parking of vehicles on a state highway ... if the ordinance or resolution is first submitted to and approved in writing by the Department of Transportation, except that where maintenance of any state highway is delegated by the Department of Transportation to a city, the department may also delegate to the city the powers conferred on the department."
   Choice: the "except" lets a city that has been delegated both maintenance and the Department's powers act without the Department's approval. -/
def localMayRestrict (c : Case) : Bool :=
  c.isStateHighway
    && (c.approvedInWritingByCaltrans
        || (c.authorityIsCity && c.maintenanceDelegatedToCity && c.powersDelegatedToCity))

#guard localMayRestrict { approvedInWritingByCaltrans := true } == true
#guard localMayRestrict {} == false
#guard localMayRestrict { isStateHighway := false, approvedInWritingByCaltrans := true } == false
#guard localMayRestrict { authorityIsCity := true, maintenanceDelegatedToCity := true, powersDelegatedToCity := true } == true
#guard localMayRestrict { authorityIsCity := true, maintenanceDelegatedToCity := true } == false
#guard localMayRestrict { authorityIsCity := true, powersDelegatedToCity := true } == false
#guard localMayRestrict { maintenanceDelegatedToCity := true, powersDelegatedToCity := true } == false
#guard localMayRestrict { isStateHighway := false, authorityIsCity := true, maintenanceDelegatedToCity := true, powersDelegatedToCity := true } == false
#guard localMayRestrict { authorityIsCity := true, approvedInWritingByCaltrans := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- state highway, Caltrans approved (P01): submitted and approved in writing
#guard (localMayRestrict {isStateHighway := true, approvedInWritingByCaltrans := true} == true)

-- state highway, not approved (P01): approval required
#guard (localMayRestrict {isStateHighway := true, approvedInWritingByCaltrans := false} == false)

-- city, approved (P01): approved
#guard (localMayRestrict {isStateHighway := true, approvedInWritingByCaltrans := true, authorityIsCity := true} == true)

-- city, maintenance delegated, approved (P01): approved
#guard (localMayRestrict {isStateHighway := true, approvedInWritingByCaltrans := true, authorityIsCity := true, maintenanceDelegatedToCity := true} == true)

-- city, all delegated, approved (P01): approved
#guard (localMayRestrict {isStateHighway := true, approvedInWritingByCaltrans := true, authorityIsCity := true, maintenanceDelegatedToCity := true, powersDelegatedToCity := true} == true)

-- city, not approved, no delegation (P01): no approval, no delegation
#guard (localMayRestrict {isStateHighway := true, authorityIsCity := true} == false)

-- city, maintenance delegated only, not approved (P01): maintenance delegation alone does not transfer approval power
#guard (localMayRestrict {isStateHighway := true, authorityIsCity := true, maintenanceDelegatedToCity := true} == false)

-- non-city authority, not approved (P01): approval required
#guard (localMayRestrict {isStateHighway := true, authorityIsCity := false} == false)

-- non-city authority, approved (P01): any local authority with approval
#guard (localMayRestrict {isStateHighway := true, approvedInWritingByCaltrans := true, authorityIsCity := false} == true)

-- not state highway, approved (P01): section covers state highways only
#guard (localMayRestrict {isStateHighway := false, approvedInWritingByCaltrans := true} == false)

-- not state highway, not approved (P01): section covers state highways only
#guard (localMayRestrict {isStateHighway := false} == false)

-- non-city, maintenance delegated only, not approved (P01): no approval and no power delegation
#guard (localMayRestrict {isStateHighway := true, authorityIsCity := false, maintenanceDelegatedToCity := true} == false)

end CaliforniaLaw.VEH.S22506
