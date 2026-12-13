/-!
# Code of Civil Procedure § 392

Status: **passed**

## The law

Stats. 2002, Ch. 806, Sec. 7 (AB 3027, 2001-02 session). In force from 2003-01-01.

**P01** (a) Subject to the power of the court to transfer actions and proceedings as provided in this title, the superior court in the county where the real property that is the subject of the action, or some part thereof, is situated, is the proper court for the trial of the following actions:

**P02** (1) For the recovery of real property, or of an estate or interest therein, or for the determination in any form, of that right or interest, and for injuries to real property.

**P03** (2) For the foreclosure of all liens and mortgages on real property.

**P04** (b) In the court designated as the proper court in subdivision (a), the proper court location for trial of a proceeding for an unlawful detainer, as defined in Section 1161, is the location where the court tries that type of proceeding that is nearest or most accessible to where the real property that is the subject of the action, or some part thereof, is situated.

**P05** Otherwise any location of the superior court designated as the proper court in subdivision (a) is a proper court location for the trial.

**P06** The court may specify by local rule the nearest or most accessible court location where the court tries that type of case.
-/

/-!
## Choices made where the text is open

- Subdivision (a) does not list unlawful detainer by name. Subdivision (b) refers to "the court designated as the proper court in subdivision (a)". I treated unlawful detainer on real property as having the property's county as the proper county.
- For an unlawful detainer with no nearest or most accessible location given (empty), I treat no location as proper. The text does not say what happens if the court has no such location.
- Who decides which location is "nearest or most accessible" when no local rule exists is left to the court. The rule only compares against the given fact.
- Unlawful detainer where no nearest or most accessible location exists (empty field): whether any location is then proper.
-/

/-!
## Points a checker marked as unclear or missing

- for an unlawful detainer with no nearest location given, the code says no location is proper. The section does not address this.
- the code treats unlawful detainer as a covered kind for the county rule (P01). P04 presupposes that, which is a fair reading.
- P04 says 'nearest or most accessible'. When the nearest location and the most accessible location differ, both appear proper, but the model holds only one nearestOrMostAccessibleLocation string. One of the two would then be wrongly rejected.
-/

namespace CaliforniaLaw.CCP.S392

/-- Kind of action (P02, P03, P04). -/
inductive ActionKind where
  /-- Recovery of real property or an estate or interest in it, determination of such a right or interest, or injury to real property. (P02) -/
  | recoveryOrInjuryRealProperty
  /-- Foreclosure of a lien or mortgage on real property. (P03) -/
  | foreclosure
  /-- Unlawful detainer as defined in Section 1161. (P04) -/
  | unlawfulDetainer
  /-- Any other action. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about where to try one action (P01-P06). -/
structure Case where
  /-- The kind of action. The real property must be the subject of the action for the first three kinds. (P01) -/
  kind : ActionKind := ActionKind.other
  /-- Counties in which the real property, or some part, is situated. (P01) -/
  propertyCounties : List String := []
  /-- The county whose superior court is being tested as the proper court. (P01) -/
  candidateCounty : String := ""
  /-- The court location (within the candidate county's superior court) being tested. (P04, P05) -/
  candidateLocation : String := ""
  /-- The location of the candidate county's court that tries unlawful detainers and is nearest or most accessible to the property, including as specified by local rule; empty if none. (P04, P06) -/
  nearestOrMostAccessibleLocation : String := ""
  deriving DecidableEq, Repr

/-- True if the superior court of the candidate county is a proper court for trial (subject to the court's power to transfer). False for kinds of action this section does not cover (it then says nothing). -/
-- (a) "the superior court in the county where the real property that is the subject of the action, or some part thereof, is situated, is the proper court for the trial of the following actions: (1) For the recovery of real property ... and for injuries to real property. (2) For the foreclosure of all liens and mortgages on real property."
-- (b) "In the court designated as the proper court in subdivision (a), the proper court location for trial of a proceeding for an unlawful detainer ..." -- unlawful detainer is treated as covered (the header says so).
def countyIsProper (c : Case) : Bool :=
  match c.kind with
  | ActionKind.other => false
  | _ => c.propertyCounties.contains c.candidateCounty

/-- True if the candidate location is a proper court location for trial: for unlawful detainer only the nearest or most accessible location; for the other covered actions any location of the proper county's court. Requires the county to be proper. -/
-- (b) "the proper court location for trial of a proceeding for an unlawful detainer ... is the location where the court tries that type of proceeding that is nearest or most accessible"
-- "Otherwise any location of the superior court designated as the proper court in subdivision (a) is a proper court location for the trial."
-- "The court may specify by local rule the nearest or most accessible court location" (carried in the nearestOrMostAccessibleLocation fact)
-- If no nearest location is given (empty) for an unlawful detainer, no location is proper (my reading; see questions).
def locationIsProper (c : Case) : Bool :=
  countyIsProper c &&
    (match c.kind with
     | ActionKind.unlawfulDetainer =>
         c.nearestOrMostAccessibleLocation != "" && c.candidateLocation == c.nearestOrMostAccessibleLocation
     | _ => true)

#guard countyIsProper { kind := ActionKind.foreclosure, propertyCounties := ["Kern"], candidateCounty := "Kern" }
#guard !countyIsProper { kind := ActionKind.foreclosure, propertyCounties := ["Kern"], candidateCounty := "Fresno" }
#guard countyIsProper { kind := ActionKind.recoveryOrInjuryRealProperty, propertyCounties := ["Kern", "Inyo"], candidateCounty := "Inyo" }
#guard !countyIsProper { kind := ActionKind.other, propertyCounties := ["Kern"], candidateCounty := "Kern" }
#guard !countyIsProper { kind := ActionKind.foreclosure, propertyCounties := [], candidateCounty := "Kern" }
#guard countyIsProper { kind := ActionKind.unlawfulDetainer, propertyCounties := ["Kern"], candidateCounty := "Kern" }
#guard locationIsProper { kind := ActionKind.foreclosure, propertyCounties := ["Kern"], candidateCounty := "Kern", candidateLocation := "Any" }
#guard locationIsProper { kind := ActionKind.unlawfulDetainer, propertyCounties := ["Kern"], candidateCounty := "Kern", candidateLocation := "North", nearestOrMostAccessibleLocation := "North" }
#guard !locationIsProper { kind := ActionKind.unlawfulDetainer, propertyCounties := ["Kern"], candidateCounty := "Kern", candidateLocation := "South", nearestOrMostAccessibleLocation := "North" }
#guard !locationIsProper { kind := ActionKind.unlawfulDetainer, propertyCounties := ["Kern"], candidateCounty := "Kern", candidateLocation := "", nearestOrMostAccessibleLocation := "" }
#guard !locationIsProper { kind := ActionKind.foreclosure, propertyCounties := ["Kern"], candidateCounty := "Fresno", candidateLocation := "Any" }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- recovery action in property county (P01 P02): county where property is situated
#guard (countyIsProper {kind := ActionKind.recoveryOrInjuryRealProperty, propertyCounties := ["Alameda"], candidateCounty := "Alameda"} == true)

-- recovery action elsewhere (P01 P02): property not in Marin
#guard (countyIsProper {kind := ActionKind.recoveryOrInjuryRealProperty, propertyCounties := ["Alameda"], candidateCounty := "Marin"} == false)

-- foreclosure, property in two counties, second county (P01 P03): some part of the property is there
#guard (countyIsProper {kind := ActionKind.foreclosure, propertyCounties := ["Alameda", "Contra Costa"], candidateCounty := "Contra Costa"} == true)

-- foreclosure, first county (P01 P03): some part is there
#guard (countyIsProper {kind := ActionKind.foreclosure, propertyCounties := ["Alameda", "Contra Costa"], candidateCounty := "Alameda"} == true)

-- other action not covered (P01): section does not cover other actions
#guard (countyIsProper {kind := ActionKind.other, propertyCounties := ["Alameda"], candidateCounty := "Alameda"} == false)

-- no property county (P01): property not in candidate county
#guard (countyIsProper {kind := ActionKind.foreclosure, propertyCounties := [], candidateCounty := "Alameda"} == false)

-- unlawful detainer county proper (P01 P04): property county
#guard (countyIsProper {kind := ActionKind.unlawfulDetainer, propertyCounties := ["Los Angeles"], candidateCounty := "Los Angeles", candidateLocation := "Long Beach", nearestOrMostAccessibleLocation := "Long Beach"} == true)

-- unlawful detainer at nearest location (P04 P06): nearest or most accessible location
#guard (locationIsProper {kind := ActionKind.unlawfulDetainer, propertyCounties := ["Los Angeles"], candidateCounty := "Los Angeles", candidateLocation := "Long Beach", nearestOrMostAccessibleLocation := "Long Beach"} == true)

-- unlawful detainer at another location (P04): only nearest location is proper for unlawful detainer
#guard (locationIsProper {kind := ActionKind.unlawfulDetainer, propertyCounties := ["Los Angeles"], candidateCounty := "Los Angeles", candidateLocation := "Downtown", nearestOrMostAccessibleLocation := "Long Beach"} == false)

-- unlawful detainer wrong county (P01 P04): county is not proper
#guard (locationIsProper {kind := ActionKind.unlawfulDetainer, propertyCounties := ["Los Angeles"], candidateCounty := "Orange", candidateLocation := "Long Beach", nearestOrMostAccessibleLocation := "Long Beach"} == false)

-- recovery action any location (P02 P05): otherwise any location
#guard (locationIsProper {kind := ActionKind.recoveryOrInjuryRealProperty, propertyCounties := ["Alameda"], candidateCounty := "Alameda", candidateLocation := "Oakland", nearestOrMostAccessibleLocation := "Hayward"} == true)

-- foreclosure any location (P03 P05): otherwise any location
#guard (locationIsProper {kind := ActionKind.foreclosure, propertyCounties := ["Alameda", "Contra Costa"], candidateCounty := "Contra Costa", candidateLocation := "Walnut Creek", nearestOrMostAccessibleLocation := "Martinez"} == true)

-- recovery action wrong county location (P01 P05): county not proper
#guard (locationIsProper {kind := ActionKind.recoveryOrInjuryRealProperty, propertyCounties := ["Alameda"], candidateCounty := "Marin", candidateLocation := "San Rafael"} == false)

-- other action location (P01 P05): section does not cover
#guard (locationIsProper {kind := ActionKind.other, propertyCounties := ["Alameda"], candidateCounty := "Alameda", candidateLocation := "Oakland"} == false)

end CaliforniaLaw.CCP.S392
