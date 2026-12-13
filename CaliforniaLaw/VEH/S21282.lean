/-!
# Vehicle Code § 21282

Status: **passed**

## The law

Stats. 2002, Ch. 979, Sec. 6 (SB 1918, 2001-02 session). In force from 2003-03-01.

**P01** Notwithstanding Section 21966, for the purpose of assuring the safety of pedestrians, including seniors, persons with disabilities, and others using sidewalks, bike paths, pathways, trails, bike lanes, streets, roads, and highways, a city, county, or city and county may, by ordinance, regulate the time, place, and manner of the operation of electric personal assistive mobility devices as defined in Section 313, and their use as a pedestrian pursuant to paragraph (2) of subdivision (a) of Section 467, including limiting, prohibiting entirely in the local jurisdiction, or prohibiting use in specified areas as determined to be appropriate by local entities.

**P02** State agencies may limit or prohibit the time, place, and manner of use on state property.
-/

/-!
## Choices made where the text is open

- May a state agency under P02 prohibit EPAMD use entirely on state property, or only limit it and prohibit in specified areas? I allowed only the latter two.
- P02 says "limit or prohibit the time, place, and manner of use" without naming EPAMDs; I assumed it covers only EPAMDs (coversEpamd must be true).
- Local bodies may act on state property too? The text does not say; I did not treat state property as a bar for cities or counties.
- Whether a state agency may prohibit use entirely on state property (P02 says "limit or prohibit the time, place, and manner", not "prohibit entirely").
- Whether a city or county ordinance applying on state property is authorized by P01.
- Whether a state agency restriction not limited to EPAMDs is authorized by P02, which does not name the device.
-/

/-!
## Points a checker marked as unclear or missing

- Measure.prohibitEntirely is described as covering the whole local jurisdiction, which does not fit a state agency well. The counterexample takes it to mean a total prohibition of use on the state property involved.
- whether a state agency's power to 'limit or prohibit' on state property includes a total ban. The code allows every measure on state property. That is a fair reading of 'prohibit'.
- the code ignores onStateProperty for local regulators. P01 does not exclude state property from the local power, so treating it as irrelevant is a fair reading.
- there is no field for the purpose (pedestrian safety) in P01. It is treated as a recital, not a condition.
-/

namespace CaliforniaLaw.VEH.S21282

/-- Who is regulating (P01, P02). -/
inductive Regulator where
  /-- A city (P01). -/
  | city
  /-- A county (P01). -/
  | county
  /-- A city and county (P01). -/
  | cityAndCounty
  /-- A state agency (P02). -/
  | stateAgency
  /-- Any other body. -/
  | other
  deriving DecidableEq, Repr

/-- Kind of restriction proposed. -/
inductive Measure where
  /-- Regulating or limiting time, place or manner of operation (P01, P02). -/
  | limitTimePlaceManner
  /-- Prohibiting use in specified areas (P01, P02). -/
  | prohibitInSpecifiedAreas
  /-- Prohibiting use entirely in the whole local jurisdiction (P01). -/
  | prohibitEntirely
  deriving DecidableEq, Repr

/-- Facts about a proposed restriction on electric personal assistive mobility devices (VEH 21282). -/
structure Case where
  /-- Who is imposing the restriction (P01, P02). -/
  regulator : Regulator := Regulator.city
  /-- The restriction is adopted by ordinance (P01). -/
  byOrdinance : Bool := true
  /-- The restriction applies to electric personal assistive mobility devices as defined in Section 313, or their use as a pedestrian under Section 467(a)(2) (P01). -/
  coversEpamd : Bool := true
  /-- The restriction applies on state property (P02). -/
  onStateProperty : Bool := false
  /-- The kind of restriction (P01, P02). -/
  measure : Measure := Measure.limitTimePlaceManner
  deriving DecidableEq, Repr

/-- A city, county, or city and county (P01). -/
def isLocalRegulator (r : Regulator) : Bool :=
  match r with
  | Regulator.city => true
  | Regulator.county => true
  | Regulator.cityAndCounty => true
  | Regulator.stateAgency => false
  | Regulator.other => false

/-- Whether the regulator is authorized by this section to impose the restriction (P01, P02). Does NOT cover other law or whether the ordinance is otherwise valid. -/
/- P01: "a city, county, or city and county may, by ordinance, regulate the time, place, and manner of the
operation of electric personal assistive mobility devices ..., including limiting, prohibiting entirely in the
local jurisdiction, or prohibiting use in specified areas".  Local body + ordinance + covers EPAMDs; any of
the three measures is allowed. Whether this also reaches state property is not stated; I ignore that fact.
P02: "State agencies may limit or prohibit the time, place, and manner of use on state property."
State agency: only on state property, covering EPAMDs; no ordinance needed; any measure, since
"prohibit" on state property includes prohibiting use there at all times and places. -/
def restrictionAuthorized (c : Case) : Bool :=
  if isLocalRegulator c.regulator then
    c.byOrdinance && c.coversEpamd
  else
    match c.regulator with
    | Regulator.stateAgency => c.onStateProperty && c.coversEpamd
    | _ => false

#guard restrictionAuthorized {} = true
#guard restrictionAuthorized { measure := Measure.prohibitEntirely } = true
#guard restrictionAuthorized { measure := Measure.prohibitInSpecifiedAreas, regulator := Regulator.county } = true
#guard restrictionAuthorized { regulator := Regulator.cityAndCounty } = true
#guard restrictionAuthorized { byOrdinance := false } = false
#guard restrictionAuthorized { coversEpamd := false } = false
#guard restrictionAuthorized { regulator := Regulator.other } = false
#guard restrictionAuthorized { regulator := Regulator.stateAgency, onStateProperty := true, byOrdinance := false } = true
#guard restrictionAuthorized { regulator := Regulator.stateAgency, onStateProperty := false } = false
#guard restrictionAuthorized { regulator := Regulator.stateAgency, onStateProperty := true, measure := Measure.prohibitEntirely } = true
#guard restrictionAuthorized { regulator := Regulator.stateAgency, onStateProperty := true, measure := Measure.prohibitInSpecifiedAreas } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- city ordinance limiting time place manner (P01): city may regulate by ordinance
#guard (restrictionAuthorized {} == true)

-- county prohibits entirely (P01): including prohibiting entirely in the local jurisdiction
#guard (restrictionAuthorized { regulator := Regulator.county, measure := Measure.prohibitEntirely } == true)

-- city and county prohibits in areas (P01): prohibiting use in specified areas
#guard (restrictionAuthorized { regulator := Regulator.cityAndCounty, measure := Measure.prohibitInSpecifiedAreas } == true)

-- city prohibits entirely (P01): local entity may prohibit entirely
#guard (restrictionAuthorized { regulator := Regulator.city, measure := Measure.prohibitEntirely } == true)

-- county limit (P01): county by ordinance
#guard (restrictionAuthorized { regulator := Regulator.county } == true)

-- city not by ordinance (P01): must be by ordinance
#guard (restrictionAuthorized { byOrdinance := false } == false)

-- county not by ordinance prohibit entirely (P01): must be by ordinance
#guard (restrictionAuthorized { regulator := Regulator.county, byOrdinance := false, measure := Measure.prohibitEntirely } == false)

-- city ordinance not about EPAMDs (P01): authority is for EPAMDs
#guard (restrictionAuthorized { coversEpamd := false } == false)

-- other body (P01 P02): only cities, counties, state agencies
#guard (restrictionAuthorized { regulator := Regulator.other } == false)

-- other body on state property (P01 P02): not a state agency
#guard (restrictionAuthorized { regulator := Regulator.other, onStateProperty := true } == false)

-- state agency limit on state property (P02): state agencies may limit on state property
#guard (restrictionAuthorized { regulator := Regulator.stateAgency, byOrdinance := false, onStateProperty := true } == true)

-- state agency prohibit place on state property (P02): may prohibit place of use on state property
#guard (restrictionAuthorized { regulator := Regulator.stateAgency, byOrdinance := false, onStateProperty := true, measure := Measure.prohibitInSpecifiedAreas } == true)

-- state agency not on state property (P02): state agency authority limited to state property
#guard (restrictionAuthorized { regulator := Regulator.stateAgency, byOrdinance := false, onStateProperty := false } == false)

-- state agency off state property areas (P02): only on state property
#guard (restrictionAuthorized { regulator := Regulator.stateAgency, onStateProperty := false, measure := Measure.prohibitInSpecifiedAreas } == false)

-- audit 1 case 0 (whole section): P02 lets state agencies 'prohibit' use on state property, and it sets no ordinance requirement. Prohibiting use at every time and place on state property is a prohibition of use there. P01's ordinance requirement and its 'local jurisdiction' wording apply only to cities and counties.
#guard (restrictionAuthorized { regulator := Regulator.stateAgency, byOrdinance := false, onStateProperty := true, measure := Measure.prohibitEntirely } == true)

end CaliforniaLaw.VEH.S21282
