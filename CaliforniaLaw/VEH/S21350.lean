/-!
# Vehicle Code § 21350

Status: **passed**

## The law

Stats. 1974, Ch. 648. In force from between 1974-01-01 and 1976-01-01 (exact day not in files).

**P01** The Department of Transportation shall place and maintain, or cause to be placed and maintained, with respect to highways under its jurisdiction, appropriate signs, signals, and other traffic control devices as required hereunder, and may place and maintain, or cause to be placed and maintained, such appropriate signs, signals, or other traffic control devices as may be authorized hereunder, or as may be necessary properly to indicate and to carry out the provisions of this code, or to warn or guide traffic upon the highways.

**P02** The Department of Transportation may, with the consent of the local authorities, also place and maintain, or cause to be placed and maintained, in or
along city streets and county roads, appropriate signs, signals, and other traffic control devices, or may perform, or cause to be performed, such other work on city streets and county roads, as may be necessary or desirable to control, or direct traffic, or to facilitate traffic flow, to or from or on state highways.
-/

/-!
## Choices made where the text is open

- "Appropriate" and "necessary or desirable" are judgments left to a court or the Department; they are taken as given facts.
- On city streets and county roads, P02 is read as the only source of authority, so P01's authority is not used there (P01 speaks of highways under the Department's jurisdiction).
- On city streets and county roads, "such other work" is read as needing the same traffic purpose as devices.
- Consent of "the local authorities" is read as a single yes/no fact.
- City street or county road with local consent and an appropriate device, but not for state-highway traffic: unclear whether "as may be necessary or desirable ... state highways" qualifies the signs or only the "other work".
- City street or county road with consent and state-highway purpose but appropriateAndAuthorized false: unclear whether the P01-style appropriateness test applies to P02 (especially for "other work").
- State highway where the device is for state-highway traffic but appropriateAndAuthorized is false: unclear whether that purpose alone gives authority under P01.
-/

/-!
## Points a checker marked as unclear or missing

- in P02 the purpose clause ('as may be necessary or desirable to control, or direct traffic, or to facilitate traffic flow, to or from or on state highways') may qualify only 'such other work' or both the devices and the work. The code applies it to devices too. Both readings are defensible.
- the P01 mandatory duty ('shall' place required devices on its highways) is not modelled. The model covers only authority ('may').
- P01 covers 'highways under its jurisdiction', which may not be the same as the stateHighway variant.
-/

namespace CaliforniaLaw.VEH.S21350

/-- Kind of road where a traffic control device would be placed (P01, P02). -/
inductive RoadKind where
  /-- A highway under the Department of Transportation's jurisdiction (P01). -/
  | stateHighway
  /-- A city street (P02). -/
  | cityStreet
  /-- A county road (P02). -/
  | countyRoad
  /-- Anything else. -/
  | other
  deriving DecidableEq, Repr

/-- A proposed placement or work by the Department of Transportation. -/
structure Case where
  /-- Kind of road (P01, P02). -/
  road : RoadKind := RoadKind.stateHighway
  /-- The local authorities have consented (P02). -/
  localConsent : Bool := false
  /-- The device or work is necessary or desirable to control or direct traffic or facilitate traffic flow to, from or on state highways (P02). -/
  forStateHighwayTraffic : Bool := false
  /-- The device is appropriate, and required or authorized by this code, or necessary to carry out this code or to warn or guide traffic (P01). -/
  appropriateAndAuthorized : Bool := false
  deriving DecidableEq, Repr

/-- True if the Department of Transportation has authority to place and maintain the signs, signals or traffic control devices (or do the work) described. Does NOT say whether it is obliged to ("shall") do so. -/
/- P01: "shall place and maintain ... with respect to highways under its jurisdiction,
   appropriate signs, signals, and other traffic control devices as required hereunder, and may
   place and maintain ... as may be authorized hereunder, or as may be necessary properly to
   indicate and to carry out the provisions of this code, or to warn or guide traffic".
   P02: "may, with the consent of the local authorities, also place and maintain ... in or along
   city streets and county roads ... as may be necessary or desirable to control, or direct
   traffic, or to facilitate traffic flow, to or from or on state highways."
   Consent and the traffic purpose are both needed on city streets and county roads. -/
def deptMayPlace (c : Case) : Bool :=
  match c.road with
  | RoadKind.stateHighway => c.appropriateAndAuthorized
  | RoadKind.cityStreet => c.localConsent && c.forStateHighwayTraffic
  | RoadKind.countyRoad => c.localConsent && c.forStateHighwayTraffic
  | RoadKind.other => false

#guard deptMayPlace { appropriateAndAuthorized := true } = true
#guard deptMayPlace {} = false
#guard deptMayPlace { road := RoadKind.cityStreet, localConsent := true, forStateHighwayTraffic := true } = true
#guard deptMayPlace { road := RoadKind.cityStreet, localConsent := false, forStateHighwayTraffic := true } = false
#guard deptMayPlace { road := RoadKind.cityStreet, localConsent := true, forStateHighwayTraffic := false } = false
#guard deptMayPlace { road := RoadKind.countyRoad, localConsent := true, forStateHighwayTraffic := true } = true
#guard deptMayPlace { road := RoadKind.countyRoad, localConsent := false, forStateHighwayTraffic := true } = false
#guard deptMayPlace { road := RoadKind.countyRoad, localConsent := true, forStateHighwayTraffic := false } = false
#guard deptMayPlace { road := RoadKind.other, localConsent := true, forStateHighwayTraffic := true, appropriateAndAuthorized := true } = false
#guard deptMayPlace { road := RoadKind.cityStreet, appropriateAndAuthorized := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- state highway, appropriate (P01): department places devices on its highways
#guard (deptMayPlace {road := RoadKind.stateHighway, appropriateAndAuthorized := true} == true)

-- state highway, appropriate, consent irrelevant (P01): P01 authority
#guard (deptMayPlace {road := RoadKind.stateHighway, appropriateAndAuthorized := true, localConsent := true, forStateHighwayTraffic := true} == true)

-- state highway, nothing (P01): device not appropriate/authorized
#guard (deptMayPlace {road := RoadKind.stateHighway} == false)

-- state highway, consent only (P01): consent does not substitute for P01 conditions
#guard (deptMayPlace {road := RoadKind.stateHighway, localConsent := true} == false)

-- city street, consent and purpose (P02): with local consent, for state highway traffic
#guard (deptMayPlace {road := RoadKind.cityStreet, localConsent := true, forStateHighwayTraffic := true, appropriateAndAuthorized := true} == true)

-- county road, consent and purpose (P02): with local consent, for state highway traffic
#guard (deptMayPlace {road := RoadKind.countyRoad, localConsent := true, forStateHighwayTraffic := true, appropriateAndAuthorized := true} == true)

-- city street, no consent (P02): needs consent of local authorities
#guard (deptMayPlace {road := RoadKind.cityStreet, localConsent := false, forStateHighwayTraffic := true, appropriateAndAuthorized := true} == false)

-- county road, no consent (P02): needs consent of local authorities
#guard (deptMayPlace {road := RoadKind.countyRoad, localConsent := false, forStateHighwayTraffic := true, appropriateAndAuthorized := true} == false)

-- other road, everything (P01 P02): neither its highways nor city/county roads
#guard (deptMayPlace {road := RoadKind.other, localConsent := true, forStateHighwayTraffic := true, appropriateAndAuthorized := true} == false)

-- other road, nothing (P01 P02): no authority
#guard (deptMayPlace {road := RoadKind.other} == false)

-- city street, nothing (P02): no consent
#guard (deptMayPlace {road := RoadKind.cityStreet} == false)

-- city street, appropriate but no consent (P02): no consent
#guard (deptMayPlace {road := RoadKind.cityStreet, appropriateAndAuthorized := true} == false)

-- county road, appropriate only (P02): no consent
#guard (deptMayPlace {road := RoadKind.countyRoad, appropriateAndAuthorized := true} == false)

end CaliforniaLaw.VEH.S21350
