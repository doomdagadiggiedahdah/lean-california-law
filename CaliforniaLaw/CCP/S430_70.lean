/-!
# Code of Civil Procedure § 430.70

Status: **passed**

## The law

Stats. 1971, Ch. 244. In force from between 1971-01-01 and 1973-01-01 (exact day not in files).

**P01** When the ground of demurrer is based on a matter of which the court may take judicial notice pursuant to Section 452 or 453 of the Evidence Code, such matter shall be specified in the demurrer, or in the supporting points and authorities for the purpose of invoking such notice, except as the court may otherwise permit.
-/

/-!
## Choices made where the text is open

- "except as the court may otherwise permit": I treat courtPermittedOtherwise as a fact given to me; whether a court should permit is left to the court.
- Header gap: the court's permission is not tied to a time (before or after the demurrer is heard). I treat it as satisfied whenever true.
-/

/-!
## Points a checker marked as unclear or missing

- the code treats 'specified in the points and authorities' as satisfying the rule without separately checking that it was done 'for the purpose of invoking such notice'. The field's docstring folds that purpose into the fact.
-/

namespace CaliforniaLaw.CCP.S430_70

/-- Facts about a demurrer. -/
structure Case where
  /-- The ground of demurrer is based on a matter the court may judicially notice under Evidence Code 452 or 453 (P01). -/
  groundIsJudicialNoticeMatter : Bool := false
  /-- The matter is specified in the demurrer itself (P01). -/
  specifiedInDemurrer : Bool := false
  /-- The matter is specified in the supporting points and authorities, for the purpose of invoking notice (P01). -/
  specifiedInPointsAndAuthorities : Bool := false
  /-- The court otherwise permitted (excused the specification) (P01). -/
  courtPermittedOtherwise : Bool := false
  deriving DecidableEq, Repr

/-- True if the demurrer satisfies this section's requirement to specify the judicially noticeable matter (or the requirement does not apply or was excused). Does NOT decide whether judicial notice is proper or the demurrer succeeds. -/
-- "When the ground of demurrer is based on a matter of which the court may take judicial
-- notice ..., such matter shall be specified in the demurrer, or in the supporting points
-- and authorities ..., except as the court may otherwise permit."
def specificationRequirementMet (c : Case) : Bool :=
  !c.groundIsJudicialNoticeMatter || c.specifiedInDemurrer ||
  c.specifiedInPointsAndAuthorities || c.courtPermittedOtherwise

#guard specificationRequirementMet {}
#guard !(specificationRequirementMet { groundIsJudicialNoticeMatter := true })
#guard specificationRequirementMet { groundIsJudicialNoticeMatter := true, specifiedInDemurrer := true }
#guard specificationRequirementMet { groundIsJudicialNoticeMatter := true, specifiedInPointsAndAuthorities := true }
#guard specificationRequirementMet { groundIsJudicialNoticeMatter := true, courtPermittedOtherwise := true }
#guard specificationRequirementMet { groundIsJudicialNoticeMatter := true, specifiedInDemurrer := true, specifiedInPointsAndAuthorities := true }
#guard specificationRequirementMet { specifiedInDemurrer := true }
#guard specificationRequirementMet { courtPermittedOtherwise := true }
#guard !(specificationRequirementMet { groundIsJudicialNoticeMatter := true, specifiedInDemurrer := false, specifiedInPointsAndAuthorities := false, courtPermittedOtherwise := false })

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- ground not judicial-notice matter (P01): requirement applies only when ground is a judicially noticeable matter
#guard (specificationRequirementMet {} == true)

-- JN ground, nothing specified (P01): matter must be specified
#guard (specificationRequirementMet {groundIsJudicialNoticeMatter := true} == false)

-- JN ground, in demurrer (P01): specified in the demurrer
#guard (specificationRequirementMet {groundIsJudicialNoticeMatter := true, specifiedInDemurrer := true} == true)

-- JN ground, in points and authorities (P01): or in supporting points and authorities
#guard (specificationRequirementMet {groundIsJudicialNoticeMatter := true, specifiedInPointsAndAuthorities := true} == true)

-- JN ground, court permitted otherwise (P01): except as the court may otherwise permit
#guard (specificationRequirementMet {groundIsJudicialNoticeMatter := true, courtPermittedOtherwise := true} == true)

-- JN ground, both places (P01): specified
#guard (specificationRequirementMet {groundIsJudicialNoticeMatter := true, specifiedInDemurrer := true, specifiedInPointsAndAuthorities := true} == true)

-- JN ground, demurrer and court permission (P01): specified
#guard (specificationRequirementMet {groundIsJudicialNoticeMatter := true, specifiedInDemurrer := true, courtPermittedOtherwise := true} == true)

-- JN ground, P&A and court permission (P01): specified
#guard (specificationRequirementMet {groundIsJudicialNoticeMatter := true, specifiedInPointsAndAuthorities := true, courtPermittedOtherwise := true} == true)

-- all true (P01): specified
#guard (specificationRequirementMet {groundIsJudicialNoticeMatter := true, specifiedInDemurrer := true, specifiedInPointsAndAuthorities := true, courtPermittedOtherwise := true} == true)

-- not JN ground, specified in demurrer (P01): requirement not triggered
#guard (specificationRequirementMet {specifiedInDemurrer := true} == true)

-- not JN ground, court permitted (P01): requirement not triggered
#guard (specificationRequirementMet {courtPermittedOtherwise := true} == true)

-- not JN ground, in P&A (P01): requirement not triggered
#guard (specificationRequirementMet {specifiedInPointsAndAuthorities := true} == true)

-- JN ground explicit falses (P01): not specified and not excused
#guard (specificationRequirementMet {groundIsJudicialNoticeMatter := true, specifiedInDemurrer := false, specifiedInPointsAndAuthorities := false, courtPermittedOtherwise := false} == false)

end CaliforniaLaw.CCP.S430_70
