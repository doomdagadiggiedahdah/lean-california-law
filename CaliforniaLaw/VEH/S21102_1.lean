/-!
# Vehicle Code § 21102.1

Status: **passed**

## The law

Stats. 1995, Ch. 215, Sec. 1 (AB 356, 1995-96 session). In force from 1996-01-01.

**P01** Notwithstanding any other provision of law, local authorities may, by ordinance or resolution, adopt rules and regulations restricting vehicular or pedestrian traffic through any alley by means of gates, barriers, or other control devices, when, in the opinion of the local authority having jurisdiction over the alley, the restriction is necessary for the protection or preservation of the public peace, safety, health, or welfare, subject to the following conditions:

**P02** (a) No ordinance or resolution adopted pursuant to this section shall be enforceable until appropriate signs giving notice of the restriction are posted at every entrance to the alley.

**P03** (b) In the coastal zone, as defined in subdivision (a) of Section 30103 of the Public Resources Code, where the alley provides direct access to any public beach or state waters, the local authority shall comply with Division 20 (commencing with Section 30000) of the Public Resources Code.

**P04** (c) In the area administered by the San Francisco Bay Conservation and Development Commission, where the alley provides direct access to any public beach, state waters, or wetlands, the local authority shall first obtain the concurrence by, or on behalf of, the San Francisco Bay Conservation and Development Commission.

**P05** The concurrence or objection shall be based on the permits issued by the San Francisco Bay Conservation and Development Commission and in conformance with the policies contained in Title 7.2 (commencing with Section 66600) of the Government Code and Division 19 (commencing with Section 29000) of the Public Resources Code.

**P06** (d) The local authority shall provide access to utility vehicular or pedestrian traffic in order that the utility may maintain, operate, replace, remove, or renew existing and functioning utility facilities.

**P07** (e) No ordinance or resolution adopted pursuant to this section shall prohibit the delivery of freight by commercial vehicles.

**P08** (f) No ordinance or resolution adopted pursuant to this section shall be implemented in a manner that adversely affects the operation of emergency vehicles or the performance of municipal services.

**P09** (g) No ordinance or resolution adopted pursuant to this section shall restrict the access of certain members of the public to the alley, while permitting others unrestricted access to the alley.
-/

/-!
## Choices made where the text is open

- "Necessary for the protection or preservation of the public peace, safety, health, or welfare" turns on the authority's opinion; modelled as the authorityOpinionNecessary fact with no review of whether the opinion is reasonable.
- Whether a restriction that fails a condition is void or only unenforceable is not stated; the section says "subject to the following conditions", so failing one makes it unauthorized. Only condition (a) is treated as an enforceability matter, as the text says "enforceable".
- (d) says the authority "shall provide access" for utilities; a restriction without that access is read as not authorized.
- (f) "implemented in a manner that adversely affects" is about how the rule is carried out, not the rule itself; it is still treated as a bar to authorization.
- (g) "certain members of the public ... others unrestricted access": whether utilities, delivery vehicles or residents count as "others" is for a person to decide.
- (b) and (c) refer to other codes (Division 20, Title 7.2); whether the local authority complied with them is taken as a given fact.
- P05: whether the concurrence was properly based on BCDC permits and policies is not modelled.
-/

/-!
## Points a checker marked as unclear or missing

- P05 says the BCDC concurrence must be based on BCDC permits and policies, and the code does not model this; bcdcConcurrenceObtained is taken as given.
-/

namespace CaliforniaLaw.VEH.S21102_1

/-- One alley restriction adopted by a local authority (VEH 21102.1). -/
structure Case where
  /-- The restriction is adopted by ordinance or resolution of local authorities and restricts vehicular or pedestrian traffic through an alley by gates, barriers or other control devices (P01). -/
  isAlleyRestrictionByOrdinanceOrResolution : Bool := false
  /-- The local authority having jurisdiction over the alley is of the opinion that the restriction is necessary for protection or preservation of public peace, safety, health or welfare (P01). -/
  authorityOpinionNecessary : Bool := false
  /-- Signs giving notice of the restriction are posted at every entrance to the alley (P02). -/
  signsPostedAtEveryEntrance : Bool := false
  /-- The alley is in the coastal zone (Pub. Res. Code 30103(a)) and provides direct access to a public beach or state waters (P03). -/
  inCoastalZoneWithDirectAccess : Bool := false
  /-- The local authority complied with Division 20 of the Public Resources Code (P03). -/
  compliedWithDivision20 : Bool := false
  /-- The alley is in the area administered by the San Francisco Bay Conservation and Development Commission and provides direct access to a public beach, state waters or wetlands (P04). -/
  inBcdcAreaWithDirectAccess : Bool := false
  /-- The local authority first obtained the commission's concurrence, by or on behalf of the commission (P04, P05). -/
  bcdcConcurrenceObtained : Bool := false
  /-- The local authority provides access to utility vehicular or pedestrian traffic to maintain, operate, replace, remove or renew existing and functioning utility facilities (P06). -/
  providesUtilityAccess : Bool := false
  /-- The ordinance or resolution prohibits delivery of freight by commercial vehicles (P07). -/
  prohibitsFreightDelivery : Bool := false
  /-- The ordinance or resolution is implemented in a way that adversely affects emergency vehicle operation or municipal services (P08). -/
  adverselyAffectsEmergencyOrMunicipal : Bool := false
  /-- The restriction bars some members of the public from the alley while others keep unrestricted access (P09). -/
  restrictsSomeButNotOthers : Bool := false
  deriving DecidableEq, Repr

/-- True if the restriction is authorized under this section: all conditions (a)-(g) and the opinion requirement are met (P01-P09).
Does NOT cover whether it is enforceable (signs) and does not cover other laws. -/
-- P01: "local authorities may, by ordinance or resolution, adopt rules and regulations restricting
-- vehicular or pedestrian traffic through any alley by means of gates, barriers, or other control
-- devices, when, in the opinion of the local authority ..., the restriction is necessary ..., subject
-- to the following conditions:"
-- P03 (b): "In the coastal zone ... the local authority shall comply with Division 20 ..."
-- P04 (c): "... the local authority shall first obtain the concurrence ..."
-- P06 (d): "The local authority shall provide access to utility vehicular or pedestrian traffic ..."
-- P07 (e): "No ordinance or resolution ... shall prohibit the delivery of freight by commercial vehicles."
-- P08 (f): "... shall [not] be implemented in a manner that adversely affects the operation of
--   emergency vehicles or the performance of municipal services."
-- P09 (g): "... shall [not] restrict the access of certain members of the public to the alley, while
--   permitting others unrestricted access to the alley."
-- Conditions (b) and (c) apply only when the alley is in the coastal zone / BCDC area, so they are
-- implications. Condition (a) (signs) is about enforceability, not authority.
def restrictionAuthorized (c : Case) : Bool :=
  c.isAlleyRestrictionByOrdinanceOrResolution
  && c.authorityOpinionNecessary
  && (!c.inCoastalZoneWithDirectAccess || c.compliedWithDivision20)
  && (!c.inBcdcAreaWithDirectAccess || c.bcdcConcurrenceObtained)
  && c.providesUtilityAccess
  && !c.prohibitsFreightDelivery
  && !c.adverselyAffectsEmergencyOrMunicipal
  && !c.restrictsSomeButNotOthers

/-- True if the restriction may be enforced: it is authorized (see restrictionAuthorized) and signs are posted at every entrance (P02).
Does NOT cover penalties. -/
-- P02: "No ordinance or resolution adopted pursuant to this section shall be enforceable until
-- appropriate signs giving notice of the restriction are posted at every entrance to the alley."
def restrictionEnforceable (c : Case) : Bool :=
  restrictionAuthorized c && c.signsPostedAtEveryEntrance

#guard restrictionAuthorized { isAlleyRestrictionByOrdinanceOrResolution := true, authorityOpinionNecessary := true, providesUtilityAccess := true } == true
#guard restrictionAuthorized { authorityOpinionNecessary := true, providesUtilityAccess := true } == false
#guard restrictionAuthorized { isAlleyRestrictionByOrdinanceOrResolution := true, providesUtilityAccess := true } == false
#guard restrictionAuthorized { isAlleyRestrictionByOrdinanceOrResolution := true, authorityOpinionNecessary := true } == false
#guard restrictionAuthorized { isAlleyRestrictionByOrdinanceOrResolution := true, authorityOpinionNecessary := true, providesUtilityAccess := true, inCoastalZoneWithDirectAccess := true } == false
#guard restrictionAuthorized { isAlleyRestrictionByOrdinanceOrResolution := true, authorityOpinionNecessary := true, providesUtilityAccess := true, inCoastalZoneWithDirectAccess := true, compliedWithDivision20 := true } == true
#guard restrictionAuthorized { isAlleyRestrictionByOrdinanceOrResolution := true, authorityOpinionNecessary := true, providesUtilityAccess := true, inBcdcAreaWithDirectAccess := true } == false
#guard restrictionAuthorized { isAlleyRestrictionByOrdinanceOrResolution := true, authorityOpinionNecessary := true, providesUtilityAccess := true, inBcdcAreaWithDirectAccess := true, bcdcConcurrenceObtained := true } == true
#guard restrictionAuthorized { isAlleyRestrictionByOrdinanceOrResolution := true, authorityOpinionNecessary := true, providesUtilityAccess := true, prohibitsFreightDelivery := true } == false
#guard restrictionAuthorized { isAlleyRestrictionByOrdinanceOrResolution := true, authorityOpinionNecessary := true, providesUtilityAccess := true, adverselyAffectsEmergencyOrMunicipal := true } == false
#guard restrictionAuthorized { isAlleyRestrictionByOrdinanceOrResolution := true, authorityOpinionNecessary := true, providesUtilityAccess := true, restrictsSomeButNotOthers := true } == false
#guard restrictionEnforceable { isAlleyRestrictionByOrdinanceOrResolution := true, authorityOpinionNecessary := true, providesUtilityAccess := true } == false
#guard restrictionEnforceable { isAlleyRestrictionByOrdinanceOrResolution := true, authorityOpinionNecessary := true, providesUtilityAccess := true, signsPostedAtEveryEntrance := true } == true
#guard restrictionEnforceable { signsPostedAtEveryEntrance := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions met with signs (P01 P02 P06): all conditions satisfied
#guard (restrictionAuthorized {isAlleyRestrictionByOrdinanceOrResolution := true, authorityOpinionNecessary := true, providesUtilityAccess := true, signsPostedAtEveryEntrance := true} == true)

-- enforceable with signs (P01 P02 P06): authorized and signs posted
#guard (restrictionEnforceable {isAlleyRestrictionByOrdinanceOrResolution := true, authorityOpinionNecessary := true, providesUtilityAccess := true, signsPostedAtEveryEntrance := true} == true)

-- no signs: authorized (P01 P02): signs only affect enforceability
#guard (restrictionAuthorized {isAlleyRestrictionByOrdinanceOrResolution := true, authorityOpinionNecessary := true, providesUtilityAccess := true} == true)

-- no signs: not enforceable (P02): not enforceable until signs posted
#guard (restrictionEnforceable {isAlleyRestrictionByOrdinanceOrResolution := true, authorityOpinionNecessary := true, providesUtilityAccess := true} == false)

-- no opinion of necessity (P01): opinion required
#guard (restrictionAuthorized {isAlleyRestrictionByOrdinanceOrResolution := true, authorityOpinionNecessary := false, providesUtilityAccess := true, signsPostedAtEveryEntrance := true} == false)

-- not an alley restriction by ordinance (P01): section only covers alley restrictions by ordinance or resolution
#guard (restrictionAuthorized {isAlleyRestrictionByOrdinanceOrResolution := false, authorityOpinionNecessary := true, providesUtilityAccess := true, signsPostedAtEveryEntrance := true} == false)

-- coastal without Division 20 compliance (P03): must comply with Division 20
#guard (restrictionAuthorized {isAlleyRestrictionByOrdinanceOrResolution := true, authorityOpinionNecessary := true, providesUtilityAccess := true, signsPostedAtEveryEntrance := true, inCoastalZoneWithDirectAccess := true} == false)

-- coastal with Division 20 compliance (P03): condition (b) met
#guard (restrictionEnforceable {isAlleyRestrictionByOrdinanceOrResolution := true, authorityOpinionNecessary := true, providesUtilityAccess := true, signsPostedAtEveryEntrance := true, inCoastalZoneWithDirectAccess := true, compliedWithDivision20 := true} == true)

-- BCDC area without concurrence (P04): must first obtain concurrence
#guard (restrictionAuthorized {isAlleyRestrictionByOrdinanceOrResolution := true, authorityOpinionNecessary := true, providesUtilityAccess := true, signsPostedAtEveryEntrance := true, inBcdcAreaWithDirectAccess := true} == false)

-- BCDC area with concurrence (P04 P05): condition (c) met
#guard (restrictionAuthorized {isAlleyRestrictionByOrdinanceOrResolution := true, authorityOpinionNecessary := true, providesUtilityAccess := true, inBcdcAreaWithDirectAccess := true, bcdcConcurrenceObtained := true} == true)

-- coastal and BCDC, only concurrence (P03 P04): Division 20 compliance also required
#guard (restrictionAuthorized {isAlleyRestrictionByOrdinanceOrResolution := true, authorityOpinionNecessary := true, providesUtilityAccess := true, inCoastalZoneWithDirectAccess := true, inBcdcAreaWithDirectAccess := true, bcdcConcurrenceObtained := true} == false)

-- coastal and BCDC, both met (P03 P04): both conditions met
#guard (restrictionAuthorized {isAlleyRestrictionByOrdinanceOrResolution := true, authorityOpinionNecessary := true, providesUtilityAccess := true, inCoastalZoneWithDirectAccess := true, compliedWithDivision20 := true, inBcdcAreaWithDirectAccess := true, bcdcConcurrenceObtained := true} == true)

-- no utility access (P06): condition (d)
#guard (restrictionAuthorized {isAlleyRestrictionByOrdinanceOrResolution := true, authorityOpinionNecessary := true, providesUtilityAccess := false, signsPostedAtEveryEntrance := true} == false)

-- prohibits freight delivery (P07): condition (e)
#guard (restrictionAuthorized {isAlleyRestrictionByOrdinanceOrResolution := true, authorityOpinionNecessary := true, providesUtilityAccess := true, signsPostedAtEveryEntrance := true, prohibitsFreightDelivery := true} == false)

-- adversely affects emergency vehicles (P08): condition (f)
#guard (restrictionAuthorized {isAlleyRestrictionByOrdinanceOrResolution := true, authorityOpinionNecessary := true, providesUtilityAccess := true, signsPostedAtEveryEntrance := true, adverselyAffectsEmergencyOrMunicipal := true} == false)

-- selective access (P09): condition (g)
#guard (restrictionAuthorized {isAlleyRestrictionByOrdinanceOrResolution := true, authorityOpinionNecessary := true, providesUtilityAccess := true, signsPostedAtEveryEntrance := true, restrictsSomeButNotOthers := true} == false)

-- selective access not enforceable even with signs (P02 P09): not authorized
#guard (restrictionEnforceable {isAlleyRestrictionByOrdinanceOrResolution := true, authorityOpinionNecessary := true, providesUtilityAccess := true, signsPostedAtEveryEntrance := true, restrictsSomeButNotOthers := true} == false)

-- freight prohibition not enforceable (P07): not authorized
#guard (restrictionEnforceable {isAlleyRestrictionByOrdinanceOrResolution := true, authorityOpinionNecessary := true, providesUtilityAccess := true, signsPostedAtEveryEntrance := true, prohibitsFreightDelivery := true} == false)

end CaliforniaLaw.VEH.S21102_1
