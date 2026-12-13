/-!
# Vehicle Code § 23109.2

Status: **passed**

## The law

Stats. 2024, Ch. 502, Sec. 1 (AB 2186, 2023-24 session). In force from 2025-01-01.

**P01** (a) (1) Whenever a peace officer determines that a person was engaged in an activity set forth in paragraph (2), the peace officer may immediately arrest and take into custody that person and may cause the removal and seizure of the motor vehicle used in that offense pursuant to Chapter 10 (commencing with Section 22650).

**P02** A motor vehicle that is seized may be impounded for not more than 30 days.

**P03** (2) (A) A motor vehicle speed contest, as described in subdivision (a) of Section 23109.

**P04** (B) Reckless driving on a highway, as described in subdivision (a)
of Section 23103.

**P05** (C) Reckless driving in an offstreet parking facility, as described in subdivision (b) of Section 23103.

**P06** (D) (i) Exhibition of speed on a highway or in an offstreet parking facility, as described in subdivision (c) of Section 23109.

**P07** (ii) This subparagraph does not apply to aiding or abetting an exhibition of speed on any highway or in an offstreet parking facility.

**P08** (b) The registered and legal owner of a vehicle removed and seized under subdivision (a) or their agents shall be provided the opportunity for a storage hearing to determine the validity of the storage in accordance with Section 22852.

**P09** (c) (1) Notwithstanding Chapter 10 (commencing with Section 22650) or any other law, an impounding agency shall release a motor vehicle to the registered owner or their agent prior to the conclusion of the impoundment period described in subdivision (a) under any of the following circumstances:

**P10** (A) If the vehicle is a stolen vehicle.

**P11** (B) If the person alleged to have been engaged in the motor vehicle speed contest, as described in subdivision (a), was not authorized by the registered owner of the motor vehicle to operate the motor vehicle at the time of the commission of the offense.

**P12** (C) If the registered owner of the vehicle was neither the driver
nor a passenger of the vehicle at the time of the alleged violation pursuant to subdivision (a), or was unaware that the driver was using the vehicle to engage in an activity described in subdivision (a).

**P13** (D) If the legal owner or registered owner of the vehicle is a rental car agency.

**P14** (E) If, prior to the conclusion of the impoundment period, a citation or notice is dismissed under Section 40500, criminal charges are not filed by the district attorney because of a lack of evidence, or the charges are otherwise dismissed by the court.

**P15** (2) A vehicle shall be released pursuant to this subdivision only if the registered owner or their agent presents a currently valid driver’s license to operate the vehicle and
proof of current vehicle registration, or if ordered by a court.

**P16** (3) If, pursuant to subparagraph (E) of paragraph (1), a motor vehicle is released prior to the conclusion of the impoundment period, neither the person charged with a violation of subdivision (a) of Section 23109 nor the registered owner of the motor vehicle is responsible for towing and storage charges nor shall the motor vehicle be sold to satisfy those charges.

**P17** (d) A vehicle seized and removed under subdivision (a) shall be released to the legal owner of the vehicle, or the legal owner’s agent, on or before the 30th day of impoundment if all of the following conditions are met:

**P18** (1) The legal owner is a motor vehicle dealer, bank, credit union, acceptance
corporation, or other licensed financial institution legally operating in this state, or is another person, not the registered owner, holding a security interest in the vehicle.

**P19** (2) The legal owner or the legal owner’s agent pays all towing and storage fees related to the impoundment of the vehicle.

**P20** Lien sale processing fees shall not be charged to a legal owner who redeems the vehicle on or before the 15th day of impoundment.

**P21** (3) The legal owner or the legal owner’s agent presents foreclosure documents or an affidavit of repossession for the vehicle.

**P22** (e) (1) The registered owner or
the registered owner’s agent is responsible for all towing and storage charges related to the impoundment, and any administrative charges authorized under Section 22850.5.

**P23** (2) Notwithstanding paragraph (1), if the person convicted of engaging in the activities set forth in paragraph (2) of subdivision (a) was not authorized by the registered owner of the motor vehicle to operate the motor vehicle at the time of the commission of the offense, the court shall order the convicted person to reimburse the registered owner for any towing and storage charges related to the impoundment, and any administrative charges authorized under Section 22850.5 incurred by the registered owner to obtain possession of the vehicle, unless the court finds that the person convicted does not have the ability to pay all or part of
those charges.

**P24** (3) If the vehicle is a rental vehicle, the rental car agency may require the person to whom the vehicle was rented to pay all towing and storage charges related to the impoundment and any administrative charges authorized under Section 22850.5 incurred by the rental car agency in connection with obtaining possession of the vehicle.

**P25** (4) The owner is not liable for any towing and storage charges related to the impoundment if acquittal or dismissal occurs.

**P26** (5) The vehicle may not be sold prior to the defendant’s conviction.

**P27** (6) The impounding agency is responsible for the actual costs incurred by the towing agency as a result of the
impoundment should the registered owner be absolved of liability for those charges pursuant to paragraph (3) of subdivision (c).

**P28** Notwithstanding this provision, an impounding agency is not prohibited from making prior payment arrangements to satisfy this requirement.

**P29** (f) A period when a vehicle is subjected to storage under this section shall be included as part of the period of impoundment ordered by the court under subdivision (h) of Section 23109.
-/

/-!
## Choices made where the text is open

- (c)(1)(C): "neither the driver nor a passenger ..., or was unaware" is read as two alternatives (either one suffices). Another reading would tie "unaware" to the owner being absent.
- (c)(1)(B) mentions only "the motor vehicle speed contest, as described in subdivision (a)"; applied here to every covered activity. Confirm.
- (c)(2): a court order is read as replacing the license-and-registration documents only; one of circumstances (A)-(E) is still needed. Also unclear whether the license must be the owner's or the agent's.
- (d): the legal-owner release is only required when impoundDay is 30 or earlier; later days return false because the impoundment cap is 30 days.
- Release and liability rules are limited to the covered activities (aiding an exhibition is excluded, P07).
- Liability: a dismissal flag (P14) is treated like acquittal/dismissal (P25) to end owner liability; P16 mentions only released vehicles.
- P20 (no lien sale processing fees if redeemed by day 15), P23-P24, P26-P29 are not modelled: the header has no outputs for them (header seems to lack fees, reimbursement, sale and agency-cost outputs).
- Release to the registered owner may require more than the stated facts (storage fees paid etc.); the section is silent.
- Ground (B) (unauthorized driver) when the activity was reckless driving or exhibition rather than a speed contest: P11 speaks only of "the motor vehicle speed contest".
- Release to the legal owner sought on day 31 or later: impoundment cannot exceed 30 days, so whether the function should answer true or false is unclear.
- Release or liability questions when the activity is not covered (`other` or `aidingExhibition`), so there was no seizure under subdivision (a).
- Charges dismissed (P14) but vehicle not actually released under (E) (no license/registration or court order): whether P16 or P25 still removes liability.
- Liability of the registered owner of a stolen vehicle.
-/

/-!
## Points a checker marked as unclear or missing

- ownerLiableForTowStorage clears the owner whenever chargesOrCitationDismissed is true, even if the vehicle was not actually released early under (c)(1)(E) (P16). For dismissals this matches P25 anyway. For a DA declining to file charges for lack of evidence, treating that as 'dismissal' under P25 is a fair reading.
- P11 speaks of the person alleged to have engaged in 'the motor vehicle speed contest'; the model applies (B) to every covered activity, which is a fair reading given the cross-reference to subdivision (a).
- P20 (no lien sale processing fees for a legal owner who redeems on or before day 15), P23 reimbursement order and its ability-to-pay exception, P24 rental agency charges, P26 no sale before conviction, P27-P28 agency responsibility for towing costs, and P29 crediting storage under 23109(h) are not modeled.
- An officer's discretion to arrest/seize (P01, 'may') is not modeled; maxImpoundDays gives only the 30-day cap.
-/

namespace CaliforniaLaw.VEH.S23109_2

/-- The activity a peace officer determined the person engaged in (P01, P03-P07). -/
inductive Activity where
  /-- Motor vehicle speed contest, Veh. Code 23109(a) (P03). -/
  | speedContest
  /-- Reckless driving on a highway, 23103(a) (P04). -/
  | recklessHighway
  /-- Reckless driving in an offstreet parking facility, 23103(b) (P05). -/
  | recklessParking
  /-- Exhibition of speed on a highway or offstreet parking facility, 23109(c) (P06). -/
  | exhibitionOfSpeed
  /-- Aiding or abetting an exhibition of speed; excluded (P07). -/
  | aidingExhibition
  /-- Any other activity. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about one vehicle seizure under this section. -/
structure Case where
  /-- Activity the officer determined the person engaged in (P01). -/
  activity : Activity := Activity.other
  /-- Vehicle is a stolen vehicle (P10). -/
  vehicleStolen : Bool := false
  /-- The person alleged to have engaged in the speed contest was not authorized by the registered owner to operate the vehicle (P11). -/
  driverNotAuthorizedByOwner : Bool := false
  /-- Registered owner was the driver or a passenger at the time of the alleged violation (P12). -/
  ownerWasDriverOrPassenger : Bool := false
  /-- Registered owner was unaware the driver was using the vehicle for the activity (P12). -/
  ownerUnaware : Bool := false
  /-- Legal owner or registered owner is a rental car agency (P13). -/
  ownerIsRentalAgency : Bool := false
  /-- Before the end of impoundment, citation/notice dismissed under Section 40500, DA declined charges for lack of evidence, or charges otherwise dismissed by court (P14). -/
  chargesOrCitationDismissed : Bool := false
  /-- Registered owner or agent presents a currently valid driver's license to operate the vehicle (P15). -/
  presentsValidLicense : Bool := false
  /-- Registered owner or agent presents proof of current vehicle registration (P15). -/
  presentsProofOfRegistration : Bool := false
  /-- A court ordered the vehicle released (P15). -/
  courtOrderedRelease : Bool := false
  /-- Legal owner is a dealer, bank, credit union, acceptance corporation, licensed financial institution operating in California, or a non-registered-owner holding a security interest (P18). -/
  legalOwnerQualifies : Bool := false
  /-- Legal owner or agent pays all towing and storage fees (P19). -/
  legalOwnerPaysFees : Bool := false
  /-- Legal owner or agent presents foreclosure documents or affidavit of repossession (P21). -/
  legalOwnerPresentsDocs : Bool := false
  /-- Day of impoundment on which release is sought (1 = first day) (P17). -/
  impoundDay : Nat := 1
  /-- The accused was acquitted, or the case was dismissed (P25). -/
  acquittedOrDismissed : Bool := false
  deriving DecidableEq, Repr

/- (a)(2) "(A) A motor vehicle speed contest ... (B) Reckless driving on a highway ... (C)
Reckless driving in an offstreet parking facility ... (D)(i) Exhibition of speed ... (ii) This
subparagraph does not apply to aiding or abetting an exhibition of speed" -/
def coveredActivity (a : Activity) : Bool :=
  match a with
  | Activity.speedContest => true
  | Activity.recklessHighway => true
  | Activity.recklessParking => true
  | Activity.exhibitionOfSpeed => true
  | Activity.aidingExhibition => false
  | Activity.other => false

/- (c)(1) "(A) If the vehicle is a stolen vehicle. (B) If the person alleged ... was not
authorized by the registered owner ... (C) If the registered owner of the vehicle was neither
the driver nor a passenger of the vehicle at the time of the alleged violation ..., or was
unaware that the driver was using the vehicle to engage in an activity ... (D) If the legal
owner or registered owner of the vehicle is a rental car agency. (E) If, prior to the
conclusion of the impoundment period, a citation or notice is dismissed ..., criminal charges
are not filed ... because of a lack of evidence, or the charges are otherwise dismissed"
Any one of (A)-(E) suffices ("any of the following"). In (C) the "or" makes two alternatives:
not driver/passenger, or unaware. -/
def releaseCircumstance (c : Case) : Bool :=
  c.vehicleStolen || c.driverNotAuthorizedByOwner
    || (!c.ownerWasDriverOrPassenger || c.ownerUnaware)
    || c.ownerIsRentalAgency || c.chargesOrCitationDismissed

/- (c)(2) "A vehicle shall be released pursuant to this subdivision only if the registered owner
or their agent presents a currently valid driver's license to operate the vehicle and proof of
current vehicle registration, or if ordered by a court." -/
def releaseDocsOk (c : Case) : Bool :=
  (c.presentsValidLicense && c.presentsProofOfRegistration) || c.courtOrderedRelease

/-- Maximum days the seized vehicle may be impounded under this section (P02). 0 if the activity is not one covered by subdivision (a)(2); does not cover court-ordered periods under 23109(h). -/
/- "A motor vehicle that is seized may be impounded for not more than 30 days." -/
def maxImpoundDays (c : Case) : Nat :=
  if coveredActivity c.activity then 30 else 0

/-- Whether the impounding agency must release the vehicle to the registered owner or agent before the impoundment period ends (P09-P16). Does not cover release to the legal owner. -/
/- (c)(1) "an impounding agency shall release a motor vehicle to the registered owner or their
agent prior to the conclusion of the impoundment period ... under any of the following
circumstances" together with (c)(2) the document condition. -/
def mustReleaseToRegisteredOwner (c : Case) : Bool :=
  coveredActivity c.activity && releaseCircumstance c && releaseDocsOk c

/-- Whether the vehicle must be released to the legal owner or agent on or before the 30th day of impoundment (P17-P21). Does not cover release to the registered owner. -/
/- (d) "shall be released to the legal owner ... on or before the 30th day of impoundment if
all of the following conditions are met: (1) The legal owner is a motor vehicle dealer, bank,
... (2) ... pays all towing and storage fees ... (3) ... presents foreclosure documents or an
affidavit of repossession" -/
def mustReleaseToLegalOwner (c : Case) : Bool :=
  coveredActivity c.activity && c.legalOwnerQualifies && c.legalOwnerPaysFees
    && c.legalOwnerPresentsDocs && Nat.ble c.impoundDay 30

/-- Whether the registered owner is responsible for towing and storage charges (P22, P25, P16). Does not cover administrative charges, reimbursement by a convicted person, or rental-agency charges. -/
/- (e)(1) "The registered owner or the registered owner's agent is responsible for all towing
and storage charges related to the impoundment" (4) "The owner is not liable for any towing and
storage charges related to the impoundment if acquittal or dismissal occurs." (c)(3) no
responsibility when released under (c)(1)(E). -/
def ownerLiableForTowStorage (c : Case) : Bool :=
  coveredActivity c.activity && !c.acquittedOrDismissed && !c.chargesOrCitationDismissed

#guard maxImpoundDays { activity := Activity.speedContest } == 30
#guard maxImpoundDays { activity := Activity.exhibitionOfSpeed } == 30
#guard maxImpoundDays { activity := Activity.aidingExhibition } == 0
#guard maxImpoundDays { activity := Activity.other } == 0
#guard mustReleaseToRegisteredOwner { activity := Activity.recklessHighway, vehicleStolen := true, presentsValidLicense := true, presentsProofOfRegistration := true } == true
#guard mustReleaseToRegisteredOwner { activity := Activity.recklessHighway, vehicleStolen := true, presentsValidLicense := true } == false
#guard mustReleaseToRegisteredOwner { activity := Activity.recklessHighway, vehicleStolen := true, courtOrderedRelease := true } == true
#guard mustReleaseToRegisteredOwner { activity := Activity.recklessHighway, ownerWasDriverOrPassenger := true, courtOrderedRelease := true } == false
#guard mustReleaseToRegisteredOwner { activity := Activity.recklessHighway, ownerWasDriverOrPassenger := true, ownerUnaware := true, courtOrderedRelease := true } == true
#guard mustReleaseToRegisteredOwner { activity := Activity.aidingExhibition, vehicleStolen := true, courtOrderedRelease := true } == false
#guard mustReleaseToLegalOwner { activity := Activity.speedContest, legalOwnerQualifies := true, legalOwnerPaysFees := true, legalOwnerPresentsDocs := true, impoundDay := 30 } == true
#guard mustReleaseToLegalOwner { activity := Activity.speedContest, legalOwnerQualifies := true, legalOwnerPaysFees := true, legalOwnerPresentsDocs := true, impoundDay := 31 } == false
#guard mustReleaseToLegalOwner { activity := Activity.speedContest, legalOwnerQualifies := true, legalOwnerPaysFees := false, legalOwnerPresentsDocs := true } == false
#guard ownerLiableForTowStorage { activity := Activity.speedContest } == true
#guard ownerLiableForTowStorage { activity := Activity.speedContest, acquittedOrDismissed := true } == false
#guard ownerLiableForTowStorage { activity := Activity.speedContest, chargesOrCitationDismissed := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- speed contest impound max (P02 P03): not more than 30 days
#guard (maxImpoundDays {activity := Activity.speedContest} == 30)

-- reckless highway impound max (P02 P04): covered activity
#guard (maxImpoundDays {activity := Activity.recklessHighway} == 30)

-- reckless parking impound max (P02 P05): covered activity
#guard (maxImpoundDays {activity := Activity.recklessParking} == 30)

-- exhibition impound max (P02 P06): covered activity
#guard (maxImpoundDays {activity := Activity.exhibitionOfSpeed} == 30)

-- aiding exhibition excluded (P07): subparagraph does not apply to aiding or abetting
#guard (maxImpoundDays {activity := Activity.aidingExhibition} == 0)

-- other activity (P01): not in paragraph (2)
#guard (maxImpoundDays {activity := Activity.other} == 0)

-- stolen, license and registration (P09 P10 P15): stolen vehicle and documents presented
#guard (mustReleaseToRegisteredOwner {activity := Activity.speedContest, ownerWasDriverOrPassenger := true, vehicleStolen := true, presentsValidLicense := true, presentsProofOfRegistration := true} == true)

-- stolen, no registration proof (P10 P15): both license and registration needed
#guard (mustReleaseToRegisteredOwner {activity := Activity.speedContest, ownerWasDriverOrPassenger := true, vehicleStolen := true, presentsValidLicense := true} == false)

-- stolen, court order only (P10 P15): or if ordered by a court
#guard (mustReleaseToRegisteredOwner {activity := Activity.speedContest, ownerWasDriverOrPassenger := true, vehicleStolen := true, courtOrderedRelease := true} == true)

-- no ground for early release (P09 P12 P15): none of (A)-(E) applies
#guard (mustReleaseToRegisteredOwner {activity := Activity.speedContest, ownerWasDriverOrPassenger := true, presentsValidLicense := true, presentsProofOfRegistration := true} == false)

-- owner not in vehicle (P12 P15): owner neither driver nor passenger
#guard (mustReleaseToRegisteredOwner {activity := Activity.recklessHighway, ownerWasDriverOrPassenger := false, presentsValidLicense := true, presentsProofOfRegistration := true} == true)

-- owner in vehicle but unaware (P12 P15): or was unaware
#guard (mustReleaseToRegisteredOwner {activity := Activity.recklessHighway, ownerWasDriverOrPassenger := true, ownerUnaware := true, presentsValidLicense := true, presentsProofOfRegistration := true} == true)

-- rental agency (P13 P15): rental car agency owner
#guard (mustReleaseToRegisteredOwner {activity := Activity.exhibitionOfSpeed, ownerWasDriverOrPassenger := true, ownerIsRentalAgency := true, presentsValidLicense := true, presentsProofOfRegistration := true} == true)

-- charges dismissed, license only (P14 P15): registration proof also required
#guard (mustReleaseToRegisteredOwner {activity := Activity.speedContest, ownerWasDriverOrPassenger := true, chargesOrCitationDismissed := true, presentsValidLicense := true} == false)

-- unauthorized driver of speed contest (P11 P15): driver not authorized by registered owner
#guard (mustReleaseToRegisteredOwner {activity := Activity.speedContest, ownerWasDriverOrPassenger := true, driverNotAuthorizedByOwner := true, presentsValidLicense := true, presentsProofOfRegistration := true} == true)

-- legal owner day 30 (P17 P18 P19 P21): on or before 30th day, all conditions met
#guard (mustReleaseToLegalOwner {activity := Activity.speedContest, legalOwnerQualifies := true, legalOwnerPaysFees := true, legalOwnerPresentsDocs := true, impoundDay := 30} == true)

-- legal owner day 1 (P17 P18 P19 P21): all conditions met
#guard (mustReleaseToLegalOwner {activity := Activity.speedContest, legalOwnerQualifies := true, legalOwnerPaysFees := true, legalOwnerPresentsDocs := true, impoundDay := 1} == true)

-- legal owner without documents (P17 P21): foreclosure documents or affidavit required
#guard (mustReleaseToLegalOwner {activity := Activity.speedContest, legalOwnerQualifies := true, legalOwnerPaysFees := true, impoundDay := 10} == false)

-- legal owner not paying (P17 P19): must pay towing and storage
#guard (mustReleaseToLegalOwner {activity := Activity.speedContest, legalOwnerQualifies := true, legalOwnerPresentsDocs := true, impoundDay := 10} == false)

-- legal owner not qualifying (P17 P18): must be a listed lender or security-interest holder
#guard (mustReleaseToLegalOwner {activity := Activity.speedContest, legalOwnerPaysFees := true, legalOwnerPresentsDocs := true, impoundDay := 10} == false)

-- owner liable by default (P22): registered owner responsible
#guard (ownerLiableForTowStorage {activity := Activity.speedContest} == true)

-- acquittal (P25): not liable on acquittal or dismissal
#guard (ownerLiableForTowStorage {activity := Activity.speedContest, acquittedOrDismissed := true} == false)

-- released after charges dismissed (P14 P15 P16): released under (E): owner not responsible
#guard (ownerLiableForTowStorage {activity := Activity.speedContest, ownerWasDriverOrPassenger := true, chargesOrCitationDismissed := true, presentsValidLicense := true, presentsProofOfRegistration := true} == false)

-- unauthorized driver, owner still liable (P22 P23): owner responsible; reimbursement is separate
#guard (ownerLiableForTowStorage {activity := Activity.speedContest, driverNotAuthorizedByOwner := true} == true)

end CaliforniaLaw.VEH.S23109_2
