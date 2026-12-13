/-!
# Business and Professions Code § 16752

Status: **passed**

## The law

Stats. 1959, Ch. 2079. In force from between 1959-01-01 and 1961-01-01 (exact day not in files).

**P01** Upon a violation of this chapter by any corporation or association the Attorney General or the district attorney of the proper county may institute proper proceedings in a court of competent jurisdiction for the forfeiture of charter rights, franchises or privileges and powers exercised by such corporation or association, and for the dissolution of the corporation or association.
-/

/-!
## Choices made where the text is open

- Does the text require forfeiture AND dissolution together, or may either be sought alone ("and for the dissolution")? I read the header flag as covering both together.
- Who counts as the "proper county" is a fact given by the header; the section does not define it.
- The in-force date is only known to be between 1959 and 1961; not modelled.
-/

/-!
## Points a checker marked as unclear or missing

- 'for the forfeiture ... and for the dissolution'. The code requires a proceeding that seeks both as one combined bool. A proceeding seeking only forfeiture or only dissolution might also be allowed. Combining them is a fair reading of the 'and'.
-/

namespace CaliforniaLaw.BPC.S16752

/-- Who is the party that would bring the proceeding (BPC 16752, P01). -/
inductive Actor where
  /-- The Attorney General. -/
  | attorneyGeneral
  /-- The district attorney of the proper county. -/
  | districtAttorneyProperCounty
  /-- A district attorney of a county that is not the proper county. -/
  | districtAttorneyOtherCounty
  /-- Anyone else. -/
  | other
  deriving DecidableEq, Repr

/-- Kind of entity that is alleged to have violated the chapter. -/
inductive EntityKind where
  /-- A corporation. -/
  | corporation
  /-- An association. -/
  | association
  /-- Any other kind of person or entity. -/
  | other
  deriving DecidableEq, Repr

/-- One proposed proceeding (BPC 16752). -/
structure Case where
  /-- Who would institute the proceeding (P01). -/
  actor : Actor := Actor.other
  /-- Kind of entity that allegedly violated the chapter (P01). -/
  entity : EntityKind := EntityKind.other
  /-- The entity has violated this chapter (P01). -/
  violatedChapter : Bool := false
  /-- The proceeding is in a court of competent jurisdiction (P01). -/
  inCourtOfCompetentJurisdiction : Bool := false
  /-- The proceeding seeks forfeiture of charter rights, franchises, privileges and powers, and dissolution (P01). -/
  seeksForfeitureAndDissolution : Bool := false
  deriving DecidableEq, Repr

/-- "Upon a violation of this chapter by any corporation or association the Attorney General or
the district attorney of the proper county may institute proper proceedings in a court of
competent jurisdiction for the forfeiture of charter rights, franchises or privileges and powers
..., and for the dissolution of the corporation or association."
Reading: all conditions required; "and for the dissolution" treated as one combined proceeding. -/
def mayInstituteProceeding (c : Case) : Bool :=
  (c.actor == Actor.attorneyGeneral || c.actor == Actor.districtAttorneyProperCounty)
  && (c.entity == EntityKind.corporation || c.entity == EntityKind.association)
  && c.violatedChapter && c.inCourtOfCompetentJurisdiction && c.seeksForfeitureAndDissolution

#guard mayInstituteProceeding { actor := .attorneyGeneral, entity := .corporation, violatedChapter := true, inCourtOfCompetentJurisdiction := true, seeksForfeitureAndDissolution := true } == true
#guard mayInstituteProceeding { actor := .districtAttorneyProperCounty, entity := .association, violatedChapter := true, inCourtOfCompetentJurisdiction := true, seeksForfeitureAndDissolution := true } == true
#guard mayInstituteProceeding { actor := .districtAttorneyOtherCounty, entity := .corporation, violatedChapter := true, inCourtOfCompetentJurisdiction := true, seeksForfeitureAndDissolution := true } == false
#guard mayInstituteProceeding { actor := .other, entity := .corporation, violatedChapter := true, inCourtOfCompetentJurisdiction := true, seeksForfeitureAndDissolution := true } == false
#guard mayInstituteProceeding { actor := .attorneyGeneral, entity := .other, violatedChapter := true, inCourtOfCompetentJurisdiction := true, seeksForfeitureAndDissolution := true } == false
#guard mayInstituteProceeding { actor := .attorneyGeneral, entity := .corporation, violatedChapter := false, inCourtOfCompetentJurisdiction := true, seeksForfeitureAndDissolution := true } == false
#guard mayInstituteProceeding { actor := .attorneyGeneral, entity := .corporation, violatedChapter := true, inCourtOfCompetentJurisdiction := false, seeksForfeitureAndDissolution := true } == false
#guard mayInstituteProceeding { actor := .attorneyGeneral, entity := .corporation, violatedChapter := true, inCourtOfCompetentJurisdiction := true, seeksForfeitureAndDissolution := false } == false
#guard mayInstituteProceeding {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- AG against corporation (P01): all elements
#guard (mayInstituteProceeding {actor := Actor.attorneyGeneral, entity := EntityKind.corporation, violatedChapter := true, inCourtOfCompetentJurisdiction := true, seeksForfeitureAndDissolution := true} == true)

-- AG against association (P01): association covered
#guard (mayInstituteProceeding {actor := Actor.attorneyGeneral, entity := EntityKind.association, violatedChapter := true, inCourtOfCompetentJurisdiction := true, seeksForfeitureAndDissolution := true} == true)

-- proper-county DA against corporation (P01): DA of proper county
#guard (mayInstituteProceeding {actor := Actor.districtAttorneyProperCounty, entity := EntityKind.corporation, violatedChapter := true, inCourtOfCompetentJurisdiction := true, seeksForfeitureAndDissolution := true} == true)

-- proper-county DA against association (P01): DA of proper county
#guard (mayInstituteProceeding {actor := Actor.districtAttorneyProperCounty, entity := EntityKind.association, violatedChapter := true, inCourtOfCompetentJurisdiction := true, seeksForfeitureAndDissolution := true} == true)

-- other-county DA (P01): only the proper county
#guard (mayInstituteProceeding {actor := Actor.districtAttorneyOtherCounty, entity := EntityKind.corporation, violatedChapter := true, inCourtOfCompetentJurisdiction := true, seeksForfeitureAndDissolution := true} == false)

-- private party (P01): only AG or DA
#guard (mayInstituteProceeding {actor := Actor.other, entity := EntityKind.corporation, violatedChapter := true, inCourtOfCompetentJurisdiction := true, seeksForfeitureAndDissolution := true} == false)

-- other entity (P01): corporation or association only
#guard (mayInstituteProceeding {actor := Actor.attorneyGeneral, entity := EntityKind.other, violatedChapter := true, inCourtOfCompetentJurisdiction := true, seeksForfeitureAndDissolution := true} == false)

-- no violation (P01): upon a violation
#guard (mayInstituteProceeding {actor := Actor.attorneyGeneral, entity := EntityKind.corporation, violatedChapter := false, inCourtOfCompetentJurisdiction := true, seeksForfeitureAndDissolution := true} == false)

-- not competent court (P01): court of competent jurisdiction
#guard (mayInstituteProceeding {actor := Actor.attorneyGeneral, entity := EntityKind.corporation, violatedChapter := true, inCourtOfCompetentJurisdiction := false, seeksForfeitureAndDissolution := true} == false)

-- not seeking forfeiture (P01): section authorizes forfeiture/dissolution proceedings only
#guard (mayInstituteProceeding {actor := Actor.districtAttorneyProperCounty, entity := EntityKind.corporation, violatedChapter := true, inCourtOfCompetentJurisdiction := true, seeksForfeitureAndDissolution := false} == false)

-- defaults (P01): no facts
#guard (mayInstituteProceeding ({} : Case) == false)

-- other-county DA, association (P01): only the proper county
#guard (mayInstituteProceeding {actor := Actor.districtAttorneyOtherCounty, entity := EntityKind.association, violatedChapter := true, inCourtOfCompetentJurisdiction := true, seeksForfeitureAndDissolution := true} == false)

end CaliforniaLaw.BPC.S16752
