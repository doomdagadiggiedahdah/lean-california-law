/-!
# Vehicle Code § 22659

Status: **passed**

## The law

Stats. 1996, Ch. 305, Sec. 70 (AB 3103, 1995-96 session). In force from 1997-01-01.

**P01** Any peace officer of the Department of the California Highway Patrol or any person duly authorized by the state agency in possession of property owned by the state, or rented or leased from others by the state and any peace officer of the Department of the California Highway Patrol providing policing services to property of a district agricultural association may, subsequent to giving notice to the city police or county sheriff, whichever is appropriate, cause the removal of a vehicle from the property to the nearest public garage, under any of the following
circumstances:

**P02** (a) When the vehicle is illegally parked in locations where signs are posted giving notice of violation and removal.

**P03** (b) When an officer arrests any person driving or in control of a vehicle for an alleged offense and the officer is by this code or other law required to take the person arrested before a magistrate without unnecessary delay.

**P04** (c) When any vehicle is found upon the property and report has previously been made that the vehicle has been stolen or complaint has been filed and a warrant thereon issued charging that the vehicle has been embezzled.

**P05** (d) When the person or persons in charge of a vehicle upon the property are by reason of physical injuries or illness incapacitated to that extent as to be unable to provide for its
custody or removal.

**P06** The person causing removal of the vehicle shall comply with the requirements of Sections 22852 and 22853 relating to notice.
-/

/-!
## Choices made where the text is open

- P01: the sentence lists "any CHP peace officer or any person duly authorized by the state agency in possession of property owned by the state ..." and then "any CHP peace officer providing policing services to property of a district agricultural association". I read it so a CHP officer may act on state agency property or district agricultural association property, and an authorized person only on state agency property. It could instead mean a CHP officer may act on any property. Please confirm.
- P01: "subsequent to giving notice" is read as notice must come before removal, and is required in every case.
- P01: "any of the following circumstances" is read as one circumstance being enough.
- P03: "required to take the person arrested before a magistrate" is taken as a given fact.
-/

/-!
## Points a checker marked as unclear or missing

- P01 can be read so that a CHP officer may remove from any property, with 'in possession of property owned by the state' modifying only 'person duly authorized'. The code requires state-agency or district-agricultural-association property for a CHP officer too. 'Removal of a vehicle from the property' supports the code's reading.
-/

namespace CaliforniaLaw.VEH.S22659

/-- Who is causing the removal. -/
inductive Actor where
  /-- (P01) A peace officer of the Department of the California Highway Patrol. -/
  | chpOfficer
  /-- (P01) A person duly authorized by the state agency in possession of the property (not a CHP officer). -/
  | authorizedByStateAgency
  /-- Anyone else. -/
  | other
  deriving DecidableEq, Repr

/-- Kind of property the vehicle is on. -/
inductive Property where
  /-- (P01) Property owned by the state, or rented or leased from others by the state, and in the possession of a state agency. -/
  | stateAgencyProperty
  /-- (P01) Property of a district agricultural association (CHP officer providing policing services). -/
  | districtAgriculturalAssociation
  /-- Any other property. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about a vehicle on property (Vehicle Code 22659). -/
structure Case where
  /-- (P01) Who would cause the removal. -/
  actor : Actor := .other
  /-- (P01) The kind of property. -/
  property : Property := .other
  /-- (P01) Notice was given to the city police or county sheriff, whichever is appropriate, before removal. -/
  notifiedLocalPolice : Bool := false
  /-- (a, P02) The vehicle is illegally parked where signs are posted giving notice of violation and removal. -/
  illegallyParkedWithSigns : Bool := false
  /-- (b, P03) An officer arrested the person driving or in control of the vehicle for an alleged offense and must take that person before a magistrate without unnecessary delay. -/
  driverArrestedMustSeeMagistrate : Bool := false
  /-- (c, P04) A stolen-vehicle report was previously made, or a complaint was filed and a warrant issued charging the vehicle was embezzled. -/
  reportedStolenOrEmbezzled : Bool := false
  /-- (d, P05) The person(s) in charge are incapacitated by physical injuries or illness and unable to provide for custody or removal. -/
  personInChargeIncapacitated : Bool := false
  deriving DecidableEq, Repr

-- Helper for P01: who may act on which property. Plainest reading: a CHP officer on state
-- agency property or on district agricultural association property; a person authorized by the
-- state agency only on state agency property. Removal is "from the property", so some
-- qualifying property is required even for a CHP officer.
def actorOnProperty (c : Case) : Bool :=
  match c.actor, c.property with
  | Actor.chpOfficer, Property.stateAgencyProperty => true
  | Actor.chpOfficer, Property.districtAgriculturalAssociation => true
  | Actor.authorizedByStateAgency, Property.stateAgencyProperty => true
  | _, _ => false

/-- Whether the actor may cause removal of the vehicle to the nearest public garage under this section. Does NOT cover the notice duties of Sections 22852 and 22853. -/
-- P01: "may, subsequent to giving notice to the city police or county sheriff, whichever is
-- appropriate, cause the removal of a vehicle from the property to the nearest public garage,
-- under any of the following circumstances:" (a) illegally parked where signs are posted;
-- (b) arrest of driver who must go before a magistrate; (c) reported stolen or embezzled;
-- (d) person in charge incapacitated. "Any of" means one circumstance is enough.
def mayRemove (c : Case) : Bool :=
  actorOnProperty c && c.notifiedLocalPolice
    && (c.illegallyParkedWithSigns || c.driverArrestedMustSeeMagistrate
        || c.reportedStolenOrEmbezzled || c.personInChargeIncapacitated)

def base : Case :=
  { actor := .chpOfficer, property := .stateAgencyProperty, notifiedLocalPolice := true,
    illegallyParkedWithSigns := true }

#guard mayRemove base = true
#guard mayRemove { base with notifiedLocalPolice := false } = false
#guard mayRemove { base with illegallyParkedWithSigns := false } = false
#guard mayRemove { base with illegallyParkedWithSigns := false, driverArrestedMustSeeMagistrate := true } = true
#guard mayRemove { base with illegallyParkedWithSigns := false, reportedStolenOrEmbezzled := true } = true
#guard mayRemove { base with illegallyParkedWithSigns := false, personInChargeIncapacitated := true } = true
#guard mayRemove { base with actor := .authorizedByStateAgency } = true
#guard mayRemove { base with actor := .authorizedByStateAgency, property := .districtAgriculturalAssociation } = false
#guard mayRemove { base with property := .districtAgriculturalAssociation } = true
#guard mayRemove { base with actor := .other } = false
#guard mayRemove { base with property := .other } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- CHP on state property, signs, notified (P01 P02): CHP officer, state property, notice given, circumstance (a)
#guard (mayRemove {actor := Actor.chpOfficer, property := Property.stateAgencyProperty, notifiedLocalPolice := true, illegallyParkedWithSigns := true} == true)

-- CHP on state property, no notice (P01 P02): removal only subsequent to notice to police or sheriff
#guard (mayRemove {actor := Actor.chpOfficer, property := Property.stateAgencyProperty, notifiedLocalPolice := false, illegallyParkedWithSigns := true} == false)

-- authorized person, state property, arrest (P01 P03): authorized person on state property, circumstance (b)
#guard (mayRemove {actor := Actor.authorizedByStateAgency, property := Property.stateAgencyProperty, notifiedLocalPolice := true, driverArrestedMustSeeMagistrate := true} == true)

-- authorized person, state property, incapacitated (P01 P05): circumstance (d)
#guard (mayRemove {actor := Actor.authorizedByStateAgency, property := Property.stateAgencyProperty, notifiedLocalPolice := true, personInChargeIncapacitated := true} == true)

-- authorized person on district ag property (P01 P02): only CHP officers are given power over district agricultural association property
#guard (mayRemove {actor := Actor.authorizedByStateAgency, property := Property.districtAgriculturalAssociation, notifiedLocalPolice := true, illegallyParkedWithSigns := true} == false)

-- CHP on district ag property, stolen (P01 P04): CHP policing district property, circumstance (c)
#guard (mayRemove {actor := Actor.chpOfficer, property := Property.districtAgriculturalAssociation, notifiedLocalPolice := true, reportedStolenOrEmbezzled := true} == true)

-- CHP on district ag property, incapacitated (P01 P05): circumstance (d)
#guard (mayRemove {actor := Actor.chpOfficer, property := Property.districtAgriculturalAssociation, notifiedLocalPolice := true, personInChargeIncapacitated := true} == true)

-- CHP on district property, no notice (P01 P03): notice required first
#guard (mayRemove {actor := Actor.chpOfficer, property := Property.districtAgriculturalAssociation, notifiedLocalPolice := false, driverArrestedMustSeeMagistrate := true} == false)

-- CHP on other property (P01 P02): section only covers state or district agricultural association property
#guard (mayRemove {actor := Actor.chpOfficer, property := Property.other, notifiedLocalPolice := true, illegallyParkedWithSigns := true} == false)

-- other actor on state property (P01 P02): actor not CHP or authorized by the state agency
#guard (mayRemove {actor := Actor.other, property := Property.stateAgencyProperty, notifiedLocalPolice := true, illegallyParkedWithSigns := true} == false)

-- other actor on district property (P01 P04): actor not covered
#guard (mayRemove {actor := Actor.other, property := Property.districtAgriculturalAssociation, notifiedLocalPolice := true, reportedStolenOrEmbezzled := true} == false)

-- authorized person on other property (P01 P04): property not covered
#guard (mayRemove {actor := Actor.authorizedByStateAgency, property := Property.other, notifiedLocalPolice := true, reportedStolenOrEmbezzled := true} == false)

-- no circumstance applies (P01): removal only under one of (a)-(d)
#guard (mayRemove {actor := Actor.chpOfficer, property := Property.stateAgencyProperty, notifiedLocalPolice := true} == false)

-- all circumstances (P01 P02 P03 P04 P05): any of the circumstances suffices
#guard (mayRemove {actor := Actor.chpOfficer, property := Property.stateAgencyProperty, notifiedLocalPolice := true, illegallyParkedWithSigns := true, driverArrestedMustSeeMagistrate := true, reportedStolenOrEmbezzled := true, personInChargeIncapacitated := true} == true)

-- default nothing (P01): no actor, property, notice, or circumstance
#guard (mayRemove {} == false)

end CaliforniaLaw.VEH.S22659
