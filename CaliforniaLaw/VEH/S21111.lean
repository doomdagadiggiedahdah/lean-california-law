/-!
# Vehicle Code § 21111

Status: **passed**

## The law

Stats. 1959, Ch. 3. In force from between 1959-01-01 and 1961-01-01 (exact day not in files).

**P01** Local authorities may adopt rules and regulations by ordinance or resolution regulating vehicular traffic on privately owned and maintained roads or ways within the boundaries of any housing project or within the site of any housing owned or operated by a housing authority created under and by virtue of the Housing Authorities Law, commencing at Section 34200 of the Health and Safety Code, on privately owned and maintained roads or ways within areas which would be a residence district if the road or way were a public highway, or, with the consent of the owner, on publicly owned and maintained roads and ways within areas which are not owned by such local authorities.

**P02** The rules or regulations shall not be effective until appropriate signs giving notice thereof are posted along the roads or ways affected.
-/

/-!
## Choices made where the text is open

- P01 lists three kinds of road. I read "privately owned and maintained" as applying to both of the first two kinds, and the owner's consent as needed only for publicly owned roads. Is that right?
- I read "within areas which are not owned by such local authorities" as qualifying only the publicly owned roads in the third kind.
- ruleEffective also requires adoption by ordinance or resolution, in addition to the road qualifying and signs being posted. Is that the intended reading?
- "Appropriate signs" (P02) is taken as one yes/no fact; what counts as appropriate is left to a person.
- An otherwise eligible road where the rule was not adopted by ordinance or resolution: whether `mayRegulate` (described as about the road) should turn false is not fixed by the words.
-/

/-!
## Points a checker marked as unclear or missing

- The code requires 'privately owned and maintained' for roads in a housing-authority site as well as in a housing project, because both share one Bool field. The sentence structure lets the modifier govern both, so this is a fair reading.
-/

namespace CaliforniaLaw.VEH.S21111

/-- A road or way and a local authority's proposed traffic rule (P01, P02). -/
structure Case where
  /-- The road or way is privately owned and maintained (P01). -/
  privatelyOwnedAndMaintained : Bool := false
  /-- The road is within the boundaries of a housing project, or within the site of housing owned or operated by a
  housing authority under the Housing Authorities Law (P01). -/
  withinHousingProjectOrAuthoritySite : Bool := false
  /-- The road is in an area that would be a residence district if the road were a public highway (P01). -/
  inAreaThatWouldBeResidenceDistrict : Bool := false
  /-- The road is publicly owned and maintained (P01 third clause). -/
  publiclyOwnedAndMaintained : Bool := false
  /-- The road is in an area not owned by the local authority (P01 third clause). -/
  inAreaNotOwnedByLocalAuthority : Bool := false
  /-- The owner has consented to the regulation (P01 third clause). -/
  ownerConsent : Bool := false
  /-- The rule is adopted by ordinance or resolution (P01). -/
  adoptedByOrdinanceOrResolution : Bool := false
  /-- Appropriate signs giving notice of the rule are posted along the roads or ways affected (P02). -/
  signsPosted : Bool := false
  deriving DecidableEq, Repr

/-- True when the local authority may regulate vehicular traffic on this road by rule (P01).
Does NOT cover whether the rule is yet effective. -/
/- P01: "Local authorities may adopt rules and regulations ... regulating vehicular traffic on privately owned
   and maintained roads or ways within the boundaries of any housing project or within the site of any housing
   owned or operated by a housing authority ..., on privately owned and maintained roads or ways within areas
   which would be a residence district if the road or way were a public highway, or, with the consent of the
   owner, on publicly owned and maintained roads and ways within areas which are not owned by such local
   authorities." Three alternatives; consent is needed only for the third. -/
def mayRegulate (c : Case) : Bool :=
  (c.privatelyOwnedAndMaintained && c.withinHousingProjectOrAuthoritySite)
    || (c.privatelyOwnedAndMaintained && c.inAreaThatWouldBeResidenceDistrict)
    || (c.publiclyOwnedAndMaintained && c.inAreaNotOwnedByLocalAuthority && c.ownerConsent)

/-- True when a rule on this road, adopted validly under P01, is effective (requires posted signs, P02).
Does NOT cover the rule's content. -/
/- P02: "The rules or regulations shall not be effective until appropriate signs giving notice thereof are
   posted along the roads or ways affected." -/
def ruleEffective (c : Case) : Bool :=
  mayRegulate c && c.adoptedByOrdinanceOrResolution && c.signsPosted

#guard mayRegulate { privatelyOwnedAndMaintained := true, withinHousingProjectOrAuthoritySite := true } == true
#guard mayRegulate { privatelyOwnedAndMaintained := true, inAreaThatWouldBeResidenceDistrict := true } == true
#guard mayRegulate { privatelyOwnedAndMaintained := true } == false
#guard mayRegulate { withinHousingProjectOrAuthoritySite := true } == false
#guard mayRegulate { publiclyOwnedAndMaintained := true, inAreaNotOwnedByLocalAuthority := true, ownerConsent := true } == true
#guard mayRegulate { publiclyOwnedAndMaintained := true, inAreaNotOwnedByLocalAuthority := true } == false
#guard mayRegulate { publiclyOwnedAndMaintained := true, ownerConsent := true } == false
#guard mayRegulate { publiclyOwnedAndMaintained := true, withinHousingProjectOrAuthoritySite := true, inAreaThatWouldBeResidenceDistrict := true } == false
#guard ruleEffective { privatelyOwnedAndMaintained := true, inAreaThatWouldBeResidenceDistrict := true, adoptedByOrdinanceOrResolution := true, signsPosted := true } == true
#guard ruleEffective { privatelyOwnedAndMaintained := true, inAreaThatWouldBeResidenceDistrict := true, adoptedByOrdinanceOrResolution := true } == false
#guard ruleEffective { privatelyOwnedAndMaintained := true, inAreaThatWouldBeResidenceDistrict := true, signsPosted := true } == false
#guard ruleEffective { adoptedByOrdinanceOrResolution := true, signsPosted := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- private road in housing project (P01): first clause
#guard (mayRegulate {privatelyOwnedAndMaintained := true, withinHousingProjectOrAuthoritySite := true, adoptedByOrdinanceOrResolution := true} == true)

-- private road in would-be residence district (P01): second clause
#guard (mayRegulate {privatelyOwnedAndMaintained := true, inAreaThatWouldBeResidenceDistrict := true, adoptedByOrdinanceOrResolution := true} == true)

-- public road not owned by authority, owner consents (P01): third clause with owner consent
#guard (mayRegulate {publiclyOwnedAndMaintained := true, inAreaNotOwnedByLocalAuthority := true, ownerConsent := true, adoptedByOrdinanceOrResolution := true} == true)

-- public road not owned by authority, no consent (P01): third clause needs owner consent
#guard (mayRegulate {publiclyOwnedAndMaintained := true, inAreaNotOwnedByLocalAuthority := true, adoptedByOrdinanceOrResolution := true} == false)

-- public road in area owned by the authority (P01): third clause covers only areas not owned by the local authority
#guard (mayRegulate {publiclyOwnedAndMaintained := true, ownerConsent := true, adoptedByOrdinanceOrResolution := true} == false)

-- private road outside housing and residence areas (P01): no clause fits
#guard (mayRegulate {privatelyOwnedAndMaintained := true, adoptedByOrdinanceOrResolution := true} == false)

-- housing project road not private (P01): first clause requires privately owned and maintained road
#guard (mayRegulate {withinHousingProjectOrAuthoritySite := true, adoptedByOrdinanceOrResolution := true} == false)

-- residence area road neither private nor public (P01): second clause requires private road; third requires public road with consent
#guard (mayRegulate {inAreaThatWouldBeResidenceDistrict := true, adoptedByOrdinanceOrResolution := true} == false)

-- public road in residence area with consent (P01): third clause applies
#guard (mayRegulate {publiclyOwnedAndMaintained := true, inAreaThatWouldBeResidenceDistrict := true, inAreaNotOwnedByLocalAuthority := true, ownerConsent := true, adoptedByOrdinanceOrResolution := true} == true)

-- eligible road, signs not posted, mayRegulate (P01 P02): signs go to effectiveness, not power to adopt
#guard (mayRegulate {privatelyOwnedAndMaintained := true, withinHousingProjectOrAuthoritySite := true, adoptedByOrdinanceOrResolution := true, signsPosted := false} == true)

-- eligible road, signs posted (P01 P02): valid rule with signs posted
#guard (ruleEffective {privatelyOwnedAndMaintained := true, withinHousingProjectOrAuthoritySite := true, adoptedByOrdinanceOrResolution := true, signsPosted := true} == true)

-- eligible road, no signs (P02): not effective until signs posted
#guard (ruleEffective {privatelyOwnedAndMaintained := true, withinHousingProjectOrAuthoritySite := true, adoptedByOrdinanceOrResolution := true} == false)

-- ineligible road, signs posted (P01 P02): rule not validly adopted under P01
#guard (ruleEffective {privatelyOwnedAndMaintained := true, adoptedByOrdinanceOrResolution := true, signsPosted := true} == false)

-- consent road, signs posted (P01 P02): valid and signs posted
#guard (ruleEffective {publiclyOwnedAndMaintained := true, inAreaNotOwnedByLocalAuthority := true, ownerConsent := true, adoptedByOrdinanceOrResolution := true, signsPosted := true} == true)

-- no consent road, signs posted (P01 P02): no owner consent
#guard (ruleEffective {publiclyOwnedAndMaintained := true, inAreaNotOwnedByLocalAuthority := true, adoptedByOrdinanceOrResolution := true, signsPosted := true} == false)

end CaliforniaLaw.VEH.S21111
