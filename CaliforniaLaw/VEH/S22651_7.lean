/-!
# Vehicle Code § 22651.7

Status: **passed**

## The law

Stats. 2006, Ch. 609, Sec. 2 (AB 2210, 2005-06 session). In force from 2007-01-01.

**P01** (a) In addition to, or as an alternative to, removal, a peace officer, as defined in Chapter 4.5 (commencing with Section 830) of Title 3 of Part 2 of the Penal Code, or a regularly employed and salaried employee who is engaged in directing traffic or enforcing parking laws and regulations, of a jurisdiction in which a vehicle is located may immobilize the vehicle with a device designed and manufactured for the immobilization of vehicles, on a highway or any public lands located within the territorial limits in which the officer or employee
may act if the vehicle is found upon a highway or public lands and it is known to have been issued five or more notices of parking violations that are delinquent because the owner or person in control of the vehicle has not responded to the agency responsible for processing notices of parking violation within 21 calendar days of notice of citation issuance or citation issuance or 14 calendar days of the mailing of a notice of delinquent parking violation, or the registered owner of the vehicle is known to have been issued five or more notices for failure to pay or failure to appear in court for traffic violations for which no certificate has been issued by the magistrate or clerk of the court hearing the case showing that the case has been adjudicated or concerning which the registered owner’s record has not been cleared pursuant to Chapter 6 (commencing with Section 41500) of Division 17.

**P02** The vehicle may be immobilized until that person furnishes to the immobilizing law enforcement agency all of the
following:

**P03** (1) Evidence of his or her identity.

**P04** (2) An address within this state at which he or she can be located.

**P05** (3) Satisfactory evidence that the full amount of parking penalties has been deposited for all notices of parking violation issued for the vehicle and any other vehicle registered to the registered owner of the immobilized vehicle and that bail has been deposited for all traffic violations of the registered owner that have not been cleared.

**P06** The requirements in this paragraph shall be fully enforced by the immobilizing law enforcement agency on and after the time that the Department of Motor Vehicles is able to provide access to the necessary records.

**P07** A notice of parking violation issued to the vehicle shall be accompanied by a warning that repeated violations may result in the impounding or
immobilization of the vehicle.

**P08** In lieu of furnishing satisfactory evidence that the full amount of parking penalties or bail, or both, have been deposited that person may demand to be taken without unnecessary delay before a magistrate, for traffic offenses, or a hearing examiner, for parking offenses, within the county in which the offenses charged are alleged to have been committed and who has jurisdiction of the offenses and is nearest or most accessible with reference to the place where the vehicle is immobilized.

**P09** Evidence of current registration shall be produced after a vehicle has been immobilized or, at the discretion of the immobilizing law enforcement agency, a notice to appear for violation of subdivision (a) of Section 4000 shall be issued to that person.

**P10** (b) A person, other than a person authorized under subdivision (a), shall not immobilize a vehicle.
-/

/-!
## Choices made where the text is open

- P01: "five or more notices" is read as five in one category; delinquent parking notices and uncleared traffic notices are not added together. Please confirm.
- P06: the deposit requirement is to be enforced only once the DMV can provide record access. The header has no fact for whether DMV access exists, so mustRelease always requires the evidence (or a hearing demand). A fact for this may be missing from the header.
- P08: a demand to be taken before a magistrate or hearing examiner is modelled as replacing only the deposits evidence, not identity or address.
- P01: the text says "may be immobilized until" the items are furnished; mustRelease models that release is then required. The text does not say so in terms.
- P07 and P09 (warning on notices; registration evidence or notice to appear) are not modelled.
-/

/-!
## Points a checker marked as unclear or missing

- the 21-day and 14-day delinquency tests, and whether each notice is 'known', are folded into precomputed counts. The device type ('designed and manufactured for immobilization') is not modeled.
- the timing of DMV records access (P06), the warning on notices (P07) and the registration/notice-to-appear rule (P09) are not modeled.
-/

namespace CaliforniaLaw.VEH.S22651_7

/-- Who is acting. P01, P10. -/
inductive Actor where
  /-- A peace officer as defined in Penal Code Chapter 4.5 (Section 830 ff.) of a jurisdiction where the vehicle is located. -/
  | peaceOfficer
  /-- A regularly employed and salaried employee engaged in directing traffic or enforcing parking laws, of that jurisdiction. -/
  | salariedTrafficOrParkingEmployee
  /-- Anyone else. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about a possible vehicle immobilization. -/
structure Case where
  /-- Who wants to immobilize the vehicle. P01, P10. -/
  actor : Actor := .other
  /-- The actor is acting within the territorial limits where they may act, and the vehicle is found on a highway or on public lands within those limits. P01. -/
  onHighwayOrPublicLandsInJurisdiction : Bool := false
  /-- Number of parking violation notices issued to the vehicle that are delinquent because the owner or person in control did not respond to the processing agency within 21 calendar days of citation issuance, or within 14 calendar days of mailing of a notice of delinquent parking violation. Unit: notices. P01. -/
  delinquentParkingNotices : Nat := 0
  /-- Number of notices issued to the registered owner for failure to pay or failure to appear for traffic violations, for which there is no magistrate/clerk certificate of adjudication and whose record has not been cleared under Chapter 6 (Section 41500 ff.) of Division 17. Unit: notices. P01. -/
  unclearedTrafficNotices : Nat := 0
  /-- The person has furnished the agency evidence of identity. P03. -/
  identityFurnished : Bool := false
  /-- The person has furnished an address within this state at which they can be located. P04. -/
  inStateAddressFurnished : Bool := false
  /-- Satisfactory evidence that full parking penalties are deposited for all notices on this vehicle and on any other vehicle of the registered owner, and bail deposited for all uncleared traffic violations of the registered owner. P05. -/
  depositsEvidenceFurnished : Bool := false
  /-- The person instead demands to be taken without unnecessary delay before a magistrate (traffic) or hearing examiner (parking) as described in P08. -/
  demandsHearing : Bool := false
  deriving DecidableEq, Repr

/-- Whether the actor may lawfully immobilize the vehicle with an immobilization device: true only if the actor is a peace officer or salaried traffic/parking employee, the vehicle is on a highway or public lands in the jurisdiction, and the vehicle has five or more delinquent parking notices or the registered owner has five or more uncleared traffic notices. Does NOT cover removal, release, or the DMV-access timing of P06. -/
-- P01: "a peace officer ... or a regularly employed and salaried employee who is engaged in directing
-- traffic or enforcing parking laws ... may immobilize the vehicle ... if the vehicle is found upon a
-- highway or public lands and it is known to have been issued five or more notices of parking violations
-- that are delinquent ..., or the registered owner of the vehicle is known to have been issued five or
-- more notices for failure to pay or failure to appear ..."
-- P10: "A person, other than a person authorized under subdivision (a), shall not immobilize a vehicle."
-- Reading: the two counts are alternatives and are not added together.
def mayImmobilize (c : Case) : Bool :=
  (match c.actor with
    | Actor.peaceOfficer => true
    | Actor.salariedTrafficOrParkingEmployee => true
    | Actor.other => false)
  && c.onHighwayOrPublicLandsInJurisdiction
  && (decide (c.delinquentParkingNotices ≥ 5) || decide (c.unclearedTrafficNotices ≥ 5))

/-- Whether the immobilization must end: true if identity and in-state address are furnished and either the deposits evidence is furnished or the person demands to be taken before a magistrate/hearing examiner. Does NOT cover the registration-evidence or notice-to-appear requirement of P09. -/
-- P02: "The vehicle may be immobilized until that person furnishes ... all of the following:"
-- (1) identity, (2) an in-state address, (3) satisfactory evidence of deposits.
-- P08: "In lieu of furnishing satisfactory evidence ... that person may demand to be taken without
-- unnecessary delay before a magistrate ... or a hearing examiner". The demand replaces only item (3).
def mustRelease (c : Case) : Bool :=
  c.identityFurnished && c.inStateAddressFurnished
  && (c.depositsEvidenceFurnished || c.demandsHearing)

#guard mayImmobilize ({ actor := Actor.peaceOfficer, onHighwayOrPublicLandsInJurisdiction := true, delinquentParkingNotices := 5 } : Case) = true
#guard mayImmobilize ({ actor := Actor.peaceOfficer, onHighwayOrPublicLandsInJurisdiction := true, delinquentParkingNotices := 4 } : Case) = false
#guard mayImmobilize ({ actor := Actor.peaceOfficer, onHighwayOrPublicLandsInJurisdiction := true, delinquentParkingNotices := 6 } : Case) = true
#guard mayImmobilize ({ actor := Actor.salariedTrafficOrParkingEmployee, onHighwayOrPublicLandsInJurisdiction := true, unclearedTrafficNotices := 5 } : Case) = true
#guard mayImmobilize ({ actor := Actor.salariedTrafficOrParkingEmployee, onHighwayOrPublicLandsInJurisdiction := true, unclearedTrafficNotices := 4 } : Case) = false
#guard mayImmobilize ({ actor := Actor.peaceOfficer, onHighwayOrPublicLandsInJurisdiction := true, delinquentParkingNotices := 3, unclearedTrafficNotices := 3 } : Case) = false
#guard mayImmobilize ({ actor := Actor.other, onHighwayOrPublicLandsInJurisdiction := true, delinquentParkingNotices := 9 } : Case) = false
#guard mayImmobilize ({ actor := Actor.peaceOfficer, onHighwayOrPublicLandsInJurisdiction := false, delinquentParkingNotices := 9 } : Case) = false
#guard mustRelease ({ identityFurnished := true, inStateAddressFurnished := true, depositsEvidenceFurnished := true } : Case) = true
#guard mustRelease ({ identityFurnished := true, inStateAddressFurnished := true, demandsHearing := true } : Case) = true
#guard mustRelease ({ identityFurnished := true, inStateAddressFurnished := true } : Case) = false
#guard mustRelease ({ identityFurnished := false, inStateAddressFurnished := true, depositsEvidenceFurnished := true } : Case) = false
#guard mustRelease ({ identityFurnished := true, inStateAddressFurnished := false, depositsEvidenceFurnished := true } : Case) = false
#guard mustRelease ({ demandsHearing := true, depositsEvidenceFurnished := true } : Case) = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- five delinquent parking notices (P01): five or more
#guard (mayImmobilize {actor := Actor.peaceOfficer, onHighwayOrPublicLandsInJurisdiction := true, delinquentParkingNotices := 5} == true)

-- four delinquent parking notices (P01): below five
#guard (mayImmobilize {actor := Actor.peaceOfficer, onHighwayOrPublicLandsInJurisdiction := true, delinquentParkingNotices := 4} == false)

-- six delinquent parking notices (P01): more than five
#guard (mayImmobilize {actor := Actor.peaceOfficer, onHighwayOrPublicLandsInJurisdiction := true, delinquentParkingNotices := 6} == true)

-- five uncleared traffic notices (P01): alternative trigger: five or more traffic notices
#guard (mayImmobilize {actor := Actor.peaceOfficer, onHighwayOrPublicLandsInJurisdiction := true, unclearedTrafficNotices := 5} == true)

-- four uncleared traffic notices (P01): below five
#guard (mayImmobilize {actor := Actor.peaceOfficer, onHighwayOrPublicLandsInJurisdiction := true, unclearedTrafficNotices := 4} == false)

-- four plus four not combined (P01): each category needs five on its own
#guard (mayImmobilize {actor := Actor.peaceOfficer, onHighwayOrPublicLandsInJurisdiction := true, delinquentParkingNotices := 4, unclearedTrafficNotices := 4} == false)

-- salaried employee (P01): listed employee may immobilize
#guard (mayImmobilize {actor := Actor.salariedTrafficOrParkingEmployee, onHighwayOrPublicLandsInJurisdiction := true, delinquentParkingNotices := 5} == true)

-- other person (P01 P10): no other person may immobilize
#guard (mayImmobilize {actor := Actor.other, onHighwayOrPublicLandsInJurisdiction := true, delinquentParkingNotices := 10, unclearedTrafficNotices := 10} == false)

-- not on highway in jurisdiction (P01): vehicle must be on highway or public lands within limits
#guard (mayImmobilize {actor := Actor.peaceOfficer, onHighwayOrPublicLandsInJurisdiction := false, delinquentParkingNotices := 5} == false)

-- no notices (P01): no trigger
#guard (mayImmobilize {actor := Actor.peaceOfficer, onHighwayOrPublicLandsInJurisdiction := true} == false)

-- release with deposits (P02 P03 P04 P05): all three items furnished
#guard (mustRelease {identityFurnished := true, inStateAddressFurnished := true, depositsEvidenceFurnished := true} == true)

-- release with hearing demand (P02 P03 P04 P08): hearing demand in lieu of deposit evidence
#guard (mustRelease {identityFurnished := true, inStateAddressFurnished := true, demandsHearing := true} == true)

-- identity and address only (P02 P05 P08): needs deposits or hearing demand
#guard (mustRelease {identityFurnished := true, inStateAddressFurnished := true} == false)

-- missing identity (P03): identity evidence always required
#guard (mustRelease {identityFurnished := false, inStateAddressFurnished := true, depositsEvidenceFurnished := true, demandsHearing := true} == false)

-- missing address (P04): in-state address always required
#guard (mustRelease {identityFurnished := true, inStateAddressFurnished := false, depositsEvidenceFurnished := true} == false)

-- everything furnished (P02 P08): all conditions satisfied
#guard (mustRelease {identityFurnished := true, inStateAddressFurnished := true, depositsEvidenceFurnished := true, demandsHearing := true} == true)

-- deposits and hearing only (P03 P04): identity and address missing
#guard (mustRelease {depositsEvidenceFurnished := true, demandsHearing := true} == false)

end CaliforniaLaw.VEH.S22651_7
