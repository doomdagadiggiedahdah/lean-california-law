/-!
# Vehicle Code § 21351

Status: **passed**

## The law

Stats. 1959, Ch. 3. In force from between 1959-01-01 and 1961-01-01 (exact day not in files).

**P01** Local authorities in their respective jurisdictions shall place and maintain or cause to be placed and maintained such traffic signs, signals and other traffic control devices upon streets and highways as required hereunder, and may place and maintain or cause to be placed and maintained, such appropriate signs, signals or other traffic control devices as may be authorized hereunder or as may be necessary properly to indicate and to carry out the provisions of this code or local traffic ordinances or to warn or guide traffic.
-/

/-!
## Choices made where the text is open

- "as required hereunder" is read as: this code requires the device; which devices the code requires is outside this section.
- "may ... or as may be necessary" is read as one flag (authorizedOrNecessary); whether the "or" in the text gives two independent grounds is not distinguished by the header.
-/

/-!
## Points a checker marked as unclear or missing

- requiredByCode says 'this code requires', while P01 says 'as required hereunder'. These match closely enough.
-/

namespace CaliforniaLaw.VEH.S21351

/-- A proposed traffic control device placement by a local authority (P01). -/
structure Case where
  /-- The street or highway is within the local authority's jurisdiction (P01). -/
  withinJurisdiction : Bool := true
  /-- This code requires the device (P01). -/
  requiredByCode : Bool := false
  /-- The device is appropriate and authorized by this code, or necessary to indicate and carry out this code or local traffic ordinances, or to warn or guide traffic (P01). -/
  authorizedOrNecessary : Bool := false
  deriving DecidableEq, Repr

/-- True if the local authority is obliged ("shall") to place and maintain the device (P01). -/
-- "Local authorities in their respective jurisdictions shall place and maintain ... such
-- traffic signs, signals and other traffic control devices upon streets and highways as
-- required hereunder"
def mustPlace (c : Case) : Bool := c.withinJurisdiction && c.requiredByCode

/-- True if the local authority is permitted ("may") to place and maintain the device (P01); true whenever it is obliged to. -/
-- "and may place and maintain ... such appropriate signs, signals or other traffic control
-- devices as may be authorized hereunder or as may be necessary properly to indicate and to
-- carry out the provisions of this code or local traffic ordinances or to warn or guide traffic."
def mayPlace (c : Case) : Bool :=
  c.withinJurisdiction && (c.requiredByCode || c.authorizedOrNecessary)

#guard mustPlace {} == false
#guard mustPlace { requiredByCode := true } == true
#guard mustPlace { requiredByCode := true, withinJurisdiction := false } == false
#guard mustPlace { authorizedOrNecessary := true } == false
#guard mayPlace {} == false
#guard mayPlace { authorizedOrNecessary := true } == true
#guard mayPlace { requiredByCode := true } == true
#guard mayPlace { authorizedOrNecessary := true, withinJurisdiction := false } == false
#guard mayPlace { requiredByCode := true, withinJurisdiction := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- required device must be placed (P01): shall place as required
#guard (mustPlace {requiredByCode := true} == true)

-- required device may be placed (P01): may whenever must
#guard (mayPlace {requiredByCode := true} == true)

-- authorized device not obligatory (P01): only may
#guard (mustPlace {authorizedOrNecessary := true} == false)

-- authorized device may be placed (P01): may place
#guard (mayPlace {authorizedOrNecessary := true} == true)

-- neither required nor authorized: no must (P01): nothing
#guard (mustPlace {} == false)

-- neither required nor authorized: no may (P01): nothing
#guard (mayPlace {} == false)

-- both required and authorized: must (P01): required
#guard (mustPlace {requiredByCode := true, authorizedOrNecessary := true} == true)

-- both: may (P01): may
#guard (mayPlace {requiredByCode := true, authorizedOrNecessary := true} == true)

-- outside jurisdiction, required: no must (P01): in their respective jurisdictions
#guard (mustPlace {withinJurisdiction := false, requiredByCode := true} == false)

-- outside jurisdiction, required: no may (P01): in their respective jurisdictions
#guard (mayPlace {withinJurisdiction := false, requiredByCode := true} == false)

-- outside jurisdiction, authorized: no may (P01): in their respective jurisdictions
#guard (mayPlace {withinJurisdiction := false, authorizedOrNecessary := true} == false)

-- outside jurisdiction, authorized: no must (P01): not required, not in jurisdiction
#guard (mustPlace {withinJurisdiction := false, authorizedOrNecessary := true} == false)

end CaliforniaLaw.VEH.S21351
