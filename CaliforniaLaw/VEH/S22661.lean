/-!
# Vehicle Code § 22661

Status: **passed**

## The law

Stats. 1993, Ch. 589, Sec. 187 (AB 2211, 1993-94 session). In force from 1994-01-01.

**P01** Any ordinance establishing procedures for the removal of abandoned vehicles shall contain all of the following provisions:

**P02** (a) The requirement that notice be given to the Department of Motor Vehicles within five days after the date of removal, identifying the vehicle or part thereof and any evidence of registration available, including, but not limited to, the registration card, certificates of ownership, or license plates.

**P03** (b) Making
the ordinance inapplicable to (1) a vehicle or part thereof that is completely enclosed within a building in a lawful manner where it is not visible from the street or other public or private property or (2) a vehicle or part thereof that is stored or parked in a lawful manner on private property in connection with the business of a licensed dismantler, licensed vehicle dealer, or a junkyard.

**P04** This exception shall not, however, authorize the maintenance of a public or private nuisance as defined under provisions of law other than this chapter.

**P05** (c) The requirement that not less than a 10-day notice of intention to abate and remove the vehicle or part thereof as a public nuisance be issued, unless the property owner and the owner of the vehicle have signed releases authorizing removal and waiving further interest in the vehicle or part thereof.

**P06** However, the notice of intention is not required for removal of a vehicle or part thereof that is
inoperable due to the absence of a motor, transmission, or wheels and incapable of being towed, is valued at less than two hundred dollars ($200) by a person specified in Section 22855, and is determined by the local agency to be a public nuisance presenting an immediate threat to public health or safety, provided that the property owner has signed a release authorizing removal and waiving further interest in the vehicle or part thereof.

**P07** Prior to final disposition under Section 22662 of such a low-valued vehicle or part for which evidence of registration was recovered pursuant to subdivision (a), the local agency shall provide notice to the registered and legal owners of intent to dispose of the vehicle or part, and if the vehicle or part is not claimed and removed within 12 days after the notice is mailed, from a location specified in Section 22662, final disposition may proceed.

**P08** No local agency or contractor thereof shall be liable for damage caused to a vehicle or part thereof by removal pursuant to this
section.

**P09** This subdivision applies only to inoperable vehicles located upon a parcel that is (1) zoned for agricultural use or (2) not improved with a residential structure containing one or more dwelling units.

**P10** (d) The 10-day notice of intention to abate and remove a vehicle or part thereof, when required by this section, shall contain a statement of the hearing rights of the owner of the property on which the vehicle is located and of the owner of the vehicle.

**P11** The statement shall include notice to the property owner that he or she may appear in person at a hearing or may submit a sworn written statement denying responsibility for the presence of the vehicle on the land, with his or her reasons for such denial, in lieu of appearing.

**P12** The notice of intention to abate shall be mailed, by registered or certified mail, to the owner of the land as shown on the last equalized assessment roll and to the last
registered and legal owners of record unless the vehicle is in such condition that identification numbers are not available to determine ownership.

**P13** (e) The requirement that a public hearing be held before the governing body of the city, county, or city and county, or any other board, commissioner, or official of the city, county, or city and county as designated by the governing body, upon request for such a hearing by the owner of the vehicle or the owner of the land on which the vehicle is located.

**P14** This request shall be made to the appropriate public body, agency, or officer within 10 days after the mailing of notice of intention to abate and remove the vehicle or at the time of signing a release pursuant to subdivision (c).

**P15** If the owner of the land on which the vehicle is located submits a sworn written statement denying responsibility for the presence of the vehicle on his or her land within that time period, this statement shall be
construed as a request for hearing that does not require the presence of the owner submitting the request.

**P16** If the request is not received within that period, the appropriate public body, agency, or officer shall have the authority to remove the vehicle.

**P17** (f) The requirement that after a vehicle has been removed, it shall not be reconstructed or made operable, unless it is a vehicle that qualifies for either horseless carriage license plates or historical vehicle license plates, pursuant to Section 5004, in which case the vehicle may be reconstructed or made operable.

**P18** (g) A provision authorizing the owner of the land on which the vehicle is located to appear in person at the hearing or present a sworn written statement denying responsibility for the presence of the vehicle on the land, with his or her reasons for the denial.

**P19** If it is determined at the hearing that the vehicle was
placed on the land without the consent of the landowner and that he or she has not subsequently acquiesced to its presence, then the local authority shall not assess costs of administration or removal of the vehicle against the property upon which the vehicle is located or otherwise attempt to collect those costs from the owner.
-/

/-!
## Choices made where the text is open

- P09 "This subdivision applies only to inoperable vehicles located upon a parcel that is agricultural or not improved with a residential structure": does "this subdivision" mean all of (c) (so the 10-day notice rule itself is limited to those parcels) or only the low-value exception? I read it as the low-value exception only; on other parcels the 10-day notice stays required.
- The low-value exception needs the property owner's signed release, but P06 does not say whether the vehicle owner must also sign. I required only the property owner's release.
- P06 refers to value "by a person specified in Section 22855"; I take the valueCents fact as already assessed by such a person.
- Header gap: no fields for DMV notice, the 12-day disposal notice, hearing requests, or notice content, so P02, P07, P10-P16 and P18 are not modelled.
- P09 says "This subdivision applies only to inoperable vehicles located upon a parcel..." — "this subdivision" could mean all of (c) (including the 10-day notice requirement) or only the low-value exception. So the notice days for a vehicle on a residential, non-agricultural parcel (parcelAgriculturalOrNoResidence = false) are not forced, with or without the low-value facts.
- Whether the ordinance should be treated as applying, for notice purposes, when both exclusions in (b) and a release exist is moot (0 either way), but whether an excluded vehicle that is still a nuisance under other law (P04) is covered is not decided here.
-/

/-!
## Points a checker marked as unclear or missing

- P09 says 'This subdivision applies only to inoperable vehicles located upon a parcel...'. It could limit all of subdivision (c), or only the P06 low-value exception. The code limits only the exception, which is a fair reading.
- there is no fact for P04 (a nuisance under other law). P04 does not change this chapter's applicability, so no answer is affected. The P07 12-day disposal notice and the P02 5-day DMV notice are not modelled.
-/

namespace CaliforniaLaw.VEH.S22661

/-- Facts about one vehicle (or part) under a local abandoned-vehicle removal ordinance (Vehicle Code 22661). -/
structure Case where
  /-- Vehicle or part is completely enclosed within a building in a lawful manner and not visible from street or other public or private property (P03). -/
  enclosedInBuildingLawfully : Bool := false
  /-- Vehicle or part is stored or parked lawfully on private property in connection with a licensed dismantler, licensed vehicle dealer or junkyard business (P03). -/
  storedForLicensedBusiness : Bool := false
  /-- Both the property owner and the vehicle owner signed releases authorizing removal and waiving further interest (P05). -/
  bothOwnersSignedReleases : Bool := false
  /-- The property owner signed a release authorizing removal and waiving interest (P06). -/
  propertyOwnerSignedRelease : Bool := false
  /-- Vehicle is inoperable due to absence of a motor, transmission or wheels and is incapable of being towed (P06). -/
  missingPartsAndNotTowable : Bool := false
  /-- Value of the vehicle in cents, as assessed by a person specified in Section 22855 (P06). -/
  valueCents : Nat := 0
  /-- The local agency determined the vehicle is a public nuisance presenting an immediate threat to public health or safety (P06). -/
  immediateThreatDetermined : Bool := false
  /-- The parcel is zoned for agricultural use or is not improved with a residential structure containing dwelling units (P09). -/
  parcelAgriculturalOrNoResidence : Bool := false
  /-- The vehicle qualifies for horseless carriage or historical vehicle license plates under Section 5004 (P17). -/
  qualifiesForHistoricalPlates : Bool := false
  /-- A hearing was held and it was determined that the vehicle was placed on the land without the landowner's consent (P19). -/
  determinedPlacedWithoutConsent : Bool := false
  /-- The landowner has subsequently acquiesced to the vehicle's presence (P19). -/
  landownerAcquiesced : Bool := false
  deriving DecidableEq, Repr

/-- Whether the ordinance must apply to this vehicle (not excluded by (b)). 1 = applies, 0 = must be inapplicable. Does not cover other nuisance law (P04). -/
-- "(b) Making the ordinance inapplicable to (1) a vehicle or part thereof that is completely
-- enclosed within a building in a lawful manner where it is not visible from the street or other
-- public or private property or (2) a vehicle or part thereof that is stored or parked in a lawful
-- manner on private property in connection with the business of a licensed dismantler, licensed
-- vehicle dealer, or a junkyard."
def ordinanceApplies (c : Case) : Nat :=
  if c.enclosedInBuildingLawfully || c.storedForLicensedBusiness then 0 else 1

-- Low-value exception from the notice requirement.
-- "the notice of intention is not required for removal of a vehicle or part thereof that is
-- inoperable due to the absence of a motor, transmission, or wheels and incapable of being towed,
-- is valued at less than two hundred dollars ($200) ..., and is determined by the local agency to
-- be a public nuisance presenting an immediate threat to public health or safety, provided that the
-- property owner has signed a release ..."
-- "This subdivision applies only to inoperable vehicles located upon a parcel that is (1) zoned for
-- agricultural use or (2) not improved with a residential structure ..."
-- Reading chosen (unclear, see the open points above): the parcel limit applies to this exception only.
def lowValueException (c : Case) : Bool :=
  c.missingPartsAndNotTowable && decide (c.valueCents < 20000) && c.immediateThreatDetermined
    && c.propertyOwnerSignedRelease && c.parcelAgriculturalOrNoResidence

/-- Minimum days of notice of intention to abate and remove that must be issued before removal; 0 if no notice is required (releases or the low-value exception in P05-P06, P09), or if the ordinance does not apply. -/
-- "(c) ... not less than a 10-day notice of intention to abate and remove the vehicle or part
-- thereof as a public nuisance be issued, unless the property owner and the owner of the vehicle
-- have signed releases authorizing removal and waiving further interest in the vehicle or part thereof."
def minNoticeDays (c : Case) : Nat :=
  if ordinanceApplies c == 0 then 0
  else if c.bothOwnersSignedReleases then 0
  else if lowValueException c then 0
  else 10

/-- Whether the local authority may assess costs of administration or removal against the property or collect them from the landowner (P19). 1 = may, 0 = may not. -/
-- "If it is determined at the hearing that the vehicle was placed on the land without the consent of
-- the landowner and that he or she has not subsequently acquiesced to its presence, then the local
-- authority shall not assess costs ..."
def mayAssessCostsAgainstLand (c : Case) : Nat :=
  if c.determinedPlacedWithoutConsent && !c.landownerAcquiesced then 0 else 1

/-- Whether a removed vehicle may be reconstructed or made operable (P17). 1 = may, 0 = may not. -/
-- "after a vehicle has been removed, it shall not be reconstructed or made operable, unless it is a
-- vehicle that qualifies for either horseless carriage license plates or historical vehicle license
-- plates, pursuant to Section 5004, in which case the vehicle may be reconstructed or made operable."
def mayReconstructAfterRemoval (c : Case) : Nat :=
  if c.qualifiesForHistoricalPlates then 1 else 0

#guard ordinanceApplies {} == 1
#guard ordinanceApplies { enclosedInBuildingLawfully := true } == 0
#guard ordinanceApplies { storedForLicensedBusiness := true } == 0
#guard minNoticeDays {} == 10
#guard minNoticeDays { enclosedInBuildingLawfully := true } == 0
#guard minNoticeDays { bothOwnersSignedReleases := true } == 0
#guard minNoticeDays { propertyOwnerSignedRelease := true } == 10
#guard minNoticeDays { missingPartsAndNotTowable := true, valueCents := 19999, immediateThreatDetermined := true, propertyOwnerSignedRelease := true, parcelAgriculturalOrNoResidence := true } == 0
#guard minNoticeDays { missingPartsAndNotTowable := true, valueCents := 20000, immediateThreatDetermined := true, propertyOwnerSignedRelease := true, parcelAgriculturalOrNoResidence := true } == 10
#guard minNoticeDays { missingPartsAndNotTowable := true, valueCents := 100, immediateThreatDetermined := true, propertyOwnerSignedRelease := true, parcelAgriculturalOrNoResidence := false } == 10
#guard mayAssessCostsAgainstLand {} == 1
#guard mayAssessCostsAgainstLand { determinedPlacedWithoutConsent := true } == 0
#guard mayAssessCostsAgainstLand { determinedPlacedWithoutConsent := true, landownerAcquiesced := true } == 1
#guard mayReconstructAfterRemoval {} == 0
#guard mayReconstructAfterRemoval { qualifiesForHistoricalPlates := true } == 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- ordinary vehicle, ordinance applies (P03): no (b) exclusion
#guard (ordinanceApplies {} == 1)

-- enclosed in building (P03): (b)(1) exclusion
#guard (ordinanceApplies {enclosedInBuildingLawfully := true} == 0)

-- stored for licensed business (P03): (b)(2) exclusion
#guard (ordinanceApplies {storedForLicensedBusiness := true} == 0)

-- ordinary vehicle, 10-day notice (P05): not less than 10-day notice
#guard (minNoticeDays {parcelAgriculturalOrNoResidence := true} == 10)

-- excluded vehicle, no notice (P03): ordinance does not apply
#guard (minNoticeDays {enclosedInBuildingLawfully := true, parcelAgriculturalOrNoResidence := true} == 0)

-- both owners signed releases (P05): unless both owners signed releases
#guard (minNoticeDays {bothOwnersSignedReleases := true, parcelAgriculturalOrNoResidence := true} == 0)

-- low value $199.99 all conditions (P06 P09): under $200 with all P06 conditions on qualifying parcel
#guard (minNoticeDays {propertyOwnerSignedRelease := true, missingPartsAndNotTowable := true, valueCents := 19999, immediateThreatDetermined := true, parcelAgriculturalOrNoResidence := true} == 0)

-- value exactly $200 (P06): must be less than $200
#guard (minNoticeDays {propertyOwnerSignedRelease := true, missingPartsAndNotTowable := true, valueCents := 20000, immediateThreatDetermined := true, parcelAgriculturalOrNoResidence := true} == 10)

-- value $200.01 (P06): over $200
#guard (minNoticeDays {propertyOwnerSignedRelease := true, missingPartsAndNotTowable := true, valueCents := 20001, immediateThreatDetermined := true, parcelAgriculturalOrNoResidence := true} == 10)

-- low value, no property owner release (P06): exception requires property owner's release
#guard (minNoticeDays {propertyOwnerSignedRelease := false, missingPartsAndNotTowable := true, valueCents := 15000, immediateThreatDetermined := true, parcelAgriculturalOrNoResidence := true} == 10)

-- low value, no immediate threat (P06): exception requires immediate threat determination
#guard (minNoticeDays {propertyOwnerSignedRelease := true, missingPartsAndNotTowable := true, valueCents := 15000, immediateThreatDetermined := false, parcelAgriculturalOrNoResidence := true} == 10)

-- low value, towable (P06): exception requires missing parts and not towable
#guard (minNoticeDays {propertyOwnerSignedRelease := true, missingPartsAndNotTowable := false, valueCents := 15000, immediateThreatDetermined := true, parcelAgriculturalOrNoResidence := true} == 10)

-- placed without consent, no acquiescence (P19): shall not assess costs
#guard (mayAssessCostsAgainstLand {determinedPlacedWithoutConsent := true, landownerAcquiesced := false} == 0)

-- placed without consent but acquiesced (P19): bar requires no subsequent acquiescence
#guard (mayAssessCostsAgainstLand {determinedPlacedWithoutConsent := true, landownerAcquiesced := true} == 1)

-- no determination (P19): bar requires a hearing determination
#guard (mayAssessCostsAgainstLand {} == 1)

-- historical plates (P17): horseless carriage or historical plates exception
#guard (mayReconstructAfterRemoval {qualifiesForHistoricalPlates := true} == 1)

-- ordinary removed vehicle (P17): shall not be reconstructed or made operable
#guard (mayReconstructAfterRemoval {} == 0)

end CaliforniaLaw.VEH.S22661
