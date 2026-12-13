/-!
# Civil Code § 1940.7

Status: **passed**

## The law

Stats. 1989, Ch. 294, Sec. 2 (SB 650, 1989-90 session). In force from 1990-01-01.

**P01** (a) The Legislature finds and declares that the December 10, 1983, tragedy in Tierra Santa, in which lives were lost as a result of a live munition exploding in a residential area that was formerly a military ordnance location, has demonstrated (1) the unique and heretofore unknown risk that there are other live munitions in former ordnance locations in California, (2) that these former ordnance locations need to be identified by the federal, state, or local authorities, and (3) that the people living in the neighborhood of these former ordnance locations should be notified of their
existence.

**P02** Therefore, it is the intent of the Legislature that the disclosure required by this section is solely warranted and limited by (1) the fact that these former ordnance locations cannot be readily observed or discovered by landlords and tenants, and (2) the ability of a landlord who has actual knowledge of a former ordnance location within the neighborhood of his or her rental property to disclose this information for the safety of the tenant.

**P03** (b) The landlord of a residential dwelling unit who has actual knowledge of any former federal or state ordnance locations in the neighborhood area shall give written notice to a prospective tenant of that knowledcge prior to the execution of a rental agreement.

**P04** In cases of tenancies in existence on January 1, 1990, this written notice shall be given to tenants as soon as practicable thereafter.

**P05** (c) For purposes of this section:

**P06** (1) “Former federal or state ordnance location” means an area identified by an agency or instrumentality of the federal or state government as an area once used for military training purposes and which may contain potentially explosive munitions.

**P07** (2) “Neighborhood area” means within one mile of the residential dwelling.
-/

/-!
## Choices made where the text is open

- P04 does not say whether a landlord of an existing tenancy must also have actual knowledge and the location be within a mile; the rule applies the same conditions as P03.
- P03 says "prospective tenant"; a tenancy that began after January 1, 1990 but is already running is treated by the header as prospective. Whether such tenants must also be told is unclear.
- "Actual knowledge" is taken from the header flag; whether the landlord must know the location is government-identified (P06) is not decided.
- Whether the distance is measured in a straight line or by road is not stated; the header gives one distance in feet.
- Whether an existing (Jan 1, 1990) tenancy in a non-residential unit is covered: P04 does not repeat the residential limit, so that case is left out.
-/

/-!
## Points a checker marked as unclear or missing

- P06 has two parts (once used for military training AND may contain munitions), plus identification by a federal or state body. The code folds all of these into one flag, so the parts cannot be tested separately.
- Distance is in whole feet, so fractions of a foot just over one mile cannot be expressed. This hardly matters.
-/

namespace CaliforniaLaw.CIV.S1940_7

/-- Whether the tenancy is prospective or already existing. -/
inductive TenancyKind where
  /-- No rental agreement has been executed yet, or the tenancy began after January 1, 1990 (P03). -/
  | prospective
  /-- The tenancy was in existence on January 1, 1990 (P04). -/
  | existingOnJan1990
  deriving DecidableEq, Repr

/-- When the landlord must give written notice. -/
inductive NoticeDuty where
  /-- No notice is required by this section. -/
  | none
  /-- Written notice before the rental agreement is executed (P03). -/
  | beforeRentalAgreement
  /-- Written notice as soon as practicable after January 1, 1990 (P04). -/
  | asSoonAsPracticable
  deriving DecidableEq, Repr

/-- One residential dwelling unit and one possible former ordnance location. Distance in feet. -/
structure Case where
  /-- The unit is a residential dwelling unit (P03). -/
  residentialUnit : Bool := true
  /-- The tenancy kind (P03, P04). -/
  tenancy : TenancyKind := .prospective
  /-- The landlord has actual knowledge of the location (P03). -/
  landlordActualKnowledge : Bool := false
  /-- An agency or instrumentality of the federal or state government has identified the area as once used for military training and possibly containing potentially explosive munitions (P06). -/
  identifiedByGovernmentAsFormerOrdnanceArea : Bool := false
  /-- Distance in whole feet from the dwelling to the area (one mile is 5280 feet; "within" means at most 5280) (P07). -/
  distanceFeet : Nat := 0
  deriving DecidableEq, Repr

/-- When notice of the former ordnance location must be given to the tenant. Does NOT cover the content or form of the notice, nor whether "as soon as practicable" has passed. -/
-- P03: "The landlord of a residential dwelling unit who has actual knowledge of any former federal or state ordnance locations in the neighborhood area shall give written notice to a prospective tenant of that knowledge prior to the execution of a rental agreement."
-- P04: "In cases of tenancies in existence on January 1, 1990, this written notice shall be given to tenants as soon as practicable thereafter."
-- P06: "an area identified by an agency or instrumentality of the federal or state government as an area once used for military training purposes and which may contain potentially explosive munitions."
-- P07: "'Neighborhood area' means within one mile of the residential dwelling."
-- Reading: the same conditions (knowledge, identified area, within a mile) apply to P04 existing tenancies.
def noticeDuty (c : Case) : NoticeDuty :=
  if c.residentialUnit && c.landlordActualKnowledge &&
     c.identifiedByGovernmentAsFormerOrdnanceArea && decide (c.distanceFeet ≤ 5280) then
    match c.tenancy with
    | .prospective => NoticeDuty.beforeRentalAgreement
    | .existingOnJan1990 => NoticeDuty.asSoonAsPracticable
  else
    NoticeDuty.none

#guard noticeDuty { landlordActualKnowledge := true, identifiedByGovernmentAsFormerOrdnanceArea := true, distanceFeet := 5280 } == NoticeDuty.beforeRentalAgreement
#guard noticeDuty { landlordActualKnowledge := true, identifiedByGovernmentAsFormerOrdnanceArea := true, distanceFeet := 5281 } == NoticeDuty.none
#guard noticeDuty { landlordActualKnowledge := true, identifiedByGovernmentAsFormerOrdnanceArea := true, distanceFeet := 5279 } == NoticeDuty.beforeRentalAgreement
#guard noticeDuty { landlordActualKnowledge := true, identifiedByGovernmentAsFormerOrdnanceArea := true, distanceFeet := 0 } == NoticeDuty.beforeRentalAgreement
#guard noticeDuty { tenancy := .existingOnJan1990, landlordActualKnowledge := true, identifiedByGovernmentAsFormerOrdnanceArea := true, distanceFeet := 100 } == NoticeDuty.asSoonAsPracticable
#guard noticeDuty { tenancy := .existingOnJan1990, landlordActualKnowledge := true, identifiedByGovernmentAsFormerOrdnanceArea := true, distanceFeet := 6000 } == NoticeDuty.none
#guard noticeDuty { landlordActualKnowledge := false, identifiedByGovernmentAsFormerOrdnanceArea := true, distanceFeet := 100 } == NoticeDuty.none
#guard noticeDuty { landlordActualKnowledge := true, identifiedByGovernmentAsFormerOrdnanceArea := false, distanceFeet := 100 } == NoticeDuty.none
#guard noticeDuty { residentialUnit := false, landlordActualKnowledge := true, identifiedByGovernmentAsFormerOrdnanceArea := true, distanceFeet := 100 } == NoticeDuty.none

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- prospective at exactly one mile (P03 P06 P07): within one mile
#guard (decide (noticeDuty {landlordActualKnowledge := true, identifiedByGovernmentAsFormerOrdnanceArea := true, distanceFeet := 5280} = NoticeDuty.beforeRentalAgreement))

-- prospective one foot under a mile (P03 P07): within one mile
#guard (decide (noticeDuty {landlordActualKnowledge := true, identifiedByGovernmentAsFormerOrdnanceArea := true, distanceFeet := 5279} = NoticeDuty.beforeRentalAgreement))

-- prospective one foot over a mile (P03 P07): outside neighborhood area
#guard (decide (noticeDuty {landlordActualKnowledge := true, identifiedByGovernmentAsFormerOrdnanceArea := true, distanceFeet := 5281} = NoticeDuty.none))

-- prospective adjacent (P03): in neighborhood
#guard (decide (noticeDuty {landlordActualKnowledge := true, identifiedByGovernmentAsFormerOrdnanceArea := true, distanceFeet := 0} = NoticeDuty.beforeRentalAgreement))

-- no actual knowledge (P03): duty only with actual knowledge
#guard (decide (noticeDuty {landlordActualKnowledge := false, identifiedByGovernmentAsFormerOrdnanceArea := true, distanceFeet := 100} = NoticeDuty.none))

-- not government identified (P03 P06): not a former ordnance location by definition
#guard (decide (noticeDuty {landlordActualKnowledge := true, identifiedByGovernmentAsFormerOrdnanceArea := false, distanceFeet := 100} = NoticeDuty.none))

-- not residential (P03): applies to residential dwelling units
#guard (decide (noticeDuty {residentialUnit := false, landlordActualKnowledge := true, identifiedByGovernmentAsFormerOrdnanceArea := true, distanceFeet := 100} = NoticeDuty.none))

-- existing tenancy within mile (P04): tenancy existing on Jan 1 1990
#guard (decide (noticeDuty {tenancy := TenancyKind.existingOnJan1990, landlordActualKnowledge := true, identifiedByGovernmentAsFormerOrdnanceArea := true, distanceFeet := 100} = NoticeDuty.asSoonAsPracticable))

-- existing tenancy exactly one mile (P04 P07): within one mile
#guard (decide (noticeDuty {tenancy := TenancyKind.existingOnJan1990, landlordActualKnowledge := true, identifiedByGovernmentAsFormerOrdnanceArea := true, distanceFeet := 5280} = NoticeDuty.asSoonAsPracticable))

-- existing tenancy over a mile (P04 P07): outside neighborhood area
#guard (decide (noticeDuty {tenancy := TenancyKind.existingOnJan1990, landlordActualKnowledge := true, identifiedByGovernmentAsFormerOrdnanceArea := true, distanceFeet := 5281} = NoticeDuty.none))

-- existing tenancy no knowledge (P03 P04): requires actual knowledge
#guard (decide (noticeDuty {tenancy := TenancyKind.existingOnJan1990, landlordActualKnowledge := false, identifiedByGovernmentAsFormerOrdnanceArea := true, distanceFeet := 100} = NoticeDuty.none))

-- existing tenancy not identified (P04 P06): not a former ordnance location
#guard (decide (noticeDuty {tenancy := TenancyKind.existingOnJan1990, landlordActualKnowledge := true, identifiedByGovernmentAsFormerOrdnanceArea := false, distanceFeet := 100} = NoticeDuty.none))

-- all defaults (P03): no knowledge, not identified
#guard (decide (noticeDuty {} = NoticeDuty.none))

end CaliforniaLaw.CIV.S1940_7
