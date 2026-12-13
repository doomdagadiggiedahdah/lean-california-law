/-!
# Business and Professions Code § 16754

Status: **passed**

## The law

Stats. 1977, Ch. 540. In force from between 1977-01-01 and 1979-01-01 (exact day not in files).

**P01** The Attorney General, or the district attorney of any county, subject to the notice requirements of subdivision (g) of Section 16750, shall initiate civil actions or criminal proceedings for violation of this chapter.

**P02** Civil actions and criminal proceedings for violation of this chapter initiated by the Attorney General or district attorney may be brought in the superior court in and for any county where the offense or any part thereof is committed or where any of the offenders reside or where any corporate defendant does business.

**P03** In any civil action or criminal proceeding brought by a district attorney pursuant to this section, the Attorney General shall have all of the powers set forth in Section 12550 of the Government Code.
-/

/-!
## Choices made where the text is open

- P01 "shall initiate" is a duty on the AG/DA and is subject to Section 16750(g) notice; not modelled. Is that acceptable? I treated P01 only as naming who may bring the action.
- P02 says "may be brought ... in any county where..."; I read it as a limit on venue (no venue if no link holds). It could also be read as merely permitting these venues without excluding others.
-/

/-!
## Points a checker marked as unclear or missing

- Whether an AG/DA must be the plaintiff for venue under P02 — the code requires it, matching P02's 'initiated by the Attorney General or district attorney'.
- The notice requirements of 16750(g) (P01) and the Attorney General's Gov. Code 12550 powers when a DA brings the action (P03) are not modeled; venueAllowed only covers P02 venue, as its doc says.
-/

namespace CaliforniaLaw.BPC.S16754

/-- Who brings the action (P01). -/
inductive Plaintiff where
  | attorneyGeneral
  | districtAttorney
  | other
  deriving DecidableEq, Repr

/-- Facts about one civil action or criminal proceeding for violation of this chapter, and one county whose superior court is asked to hear it. -/
structure Case where
  /-- Who initiated the action or proceeding (P02). -/
  plaintiff : Plaintiff := Plaintiff.attorneyGeneral
  /-- The proceeding is brought in the superior court of the county in question (P02). -/
  inSuperiorCourt : Bool := true
  /-- The offense, or any part of it, was committed in the county in question (P02). -/
  offenseOrPartInCounty : Bool := false
  /-- Any one of the offenders resides in the county in question (P02). -/
  anyOffenderResidesInCounty : Bool := false
  /-- A corporate defendant does business in the county in question (P02). -/
  corporateDefendantDoesBusinessInCounty : Bool := false
  deriving DecidableEq, Repr

/-- Whether venue in the county in question is allowed by this section: true when the plaintiff is the Attorney General or a district attorney, the court is the superior court, and at least one of the three county links holds. Does NOT cover the notice requirements of Section 16750(g), or the Attorney General's powers under P03. -/
-- P01: "The Attorney General, or the district attorney of any county ... shall initiate civil actions or criminal proceedings"
-- P02: "may be brought in the superior court in and for any county where the offense or any part thereof is committed or where any of the offenders reside or where any corporate defendant does business."
-- The three links are alternatives (the "or"s); the plaintiff and court conditions are conjunctive.
def venueAllowed (c : Case) : Bool :=
  let plaintiffOk :=
    match c.plaintiff with
    | Plaintiff.attorneyGeneral => true
    | Plaintiff.districtAttorney => true
    | Plaintiff.other => false
  plaintiffOk && c.inSuperiorCourt &&
    (c.offenseOrPartInCounty || c.anyOffenderResidesInCounty || c.corporateDefendantDoesBusinessInCounty)

#guard venueAllowed {} == false
#guard venueAllowed { offenseOrPartInCounty := true } == true
#guard venueAllowed { anyOffenderResidesInCounty := true } == true
#guard venueAllowed { corporateDefendantDoesBusinessInCounty := true } == true
#guard venueAllowed { plaintiff := Plaintiff.districtAttorney, offenseOrPartInCounty := true } == true
#guard venueAllowed { plaintiff := Plaintiff.other, offenseOrPartInCounty := true } == false
#guard venueAllowed { inSuperiorCourt := false, offenseOrPartInCounty := true } == false
#guard venueAllowed { offenseOrPartInCounty := true, anyOffenderResidesInCounty := true, corporateDefendantDoesBusinessInCounty := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- AG, offense in county (P01 P02): AG may bring in superior court of county where offense committed
#guard (venueAllowed {plaintiff := Plaintiff.attorneyGeneral, offenseOrPartInCounty := true} == true)

-- AG, offender resides in county (P02): county where any offender resides
#guard (venueAllowed {plaintiff := Plaintiff.attorneyGeneral, anyOffenderResidesInCounty := true} == true)

-- AG, corporate defendant does business (P02): county where corporate defendant does business
#guard (venueAllowed {plaintiff := Plaintiff.attorneyGeneral, corporateDefendantDoesBusinessInCounty := true} == true)

-- DA, offense in county (P01 P02): district attorney also covered
#guard (venueAllowed {plaintiff := Plaintiff.districtAttorney, offenseOrPartInCounty := true} == true)

-- DA, offender resides (P02): residence link suffices
#guard (venueAllowed {plaintiff := Plaintiff.districtAttorney, anyOffenderResidesInCounty := true} == true)

-- DA, corporate business (P02): business link suffices
#guard (venueAllowed {plaintiff := Plaintiff.districtAttorney, corporateDefendantDoesBusinessInCounty := true} == true)

-- AG, no county link (P02): none of the three county links holds
#guard (venueAllowed {plaintiff := Plaintiff.attorneyGeneral} == false)

-- DA, no county link (P02): none of the three county links holds
#guard (venueAllowed {plaintiff := Plaintiff.districtAttorney} == false)

-- Other plaintiff, offense in county (P02): P02 covers only actions initiated by AG or DA
#guard (venueAllowed {plaintiff := Plaintiff.other, offenseOrPartInCounty := true} == false)

-- Other plaintiff, all links (P02): plaintiff not AG or DA
#guard (venueAllowed {plaintiff := Plaintiff.other, offenseOrPartInCounty := true, anyOffenderResidesInCounty := true, corporateDefendantDoesBusinessInCounty := true} == false)

-- AG, not superior court (P02): must be brought in the superior court
#guard (venueAllowed {plaintiff := Plaintiff.attorneyGeneral, inSuperiorCourt := false, offenseOrPartInCounty := true} == false)

-- DA, not superior court, all links (P02): must be superior court
#guard (venueAllowed {plaintiff := Plaintiff.districtAttorney, inSuperiorCourt := false, offenseOrPartInCounty := true, anyOffenderResidesInCounty := true, corporateDefendantDoesBusinessInCounty := true} == false)

-- AG, all three links (P02): any link suffices
#guard (venueAllowed {plaintiff := Plaintiff.attorneyGeneral, offenseOrPartInCounty := true, anyOffenderResidesInCounty := true, corporateDefendantDoesBusinessInCounty := true} == true)

-- DA, residence and business (P02): at least one link holds
#guard (venueAllowed {plaintiff := Plaintiff.districtAttorney, anyOffenderResidesInCounty := true, corporateDefendantDoesBusinessInCounty := true} == true)

end CaliforniaLaw.BPC.S16754
