/-!
# Vehicle Code § 22651.3

Status: **passed**

## The law

Stats. 1996, Ch. 1142, Sec. 10 (SB 1797, 1995-96 session). In force from 1996-09-30.

**P01** (a) Any peace officer, as that term is defined in Chapter 4.5 (commencing with Section 830) of Title 3 of Part 2 of the Penal Code, or any regularly employed and salaried employee, who is engaged in directing traffic or enforcing parking laws and regulations, of a city, county, or jurisdiction of a state agency in which any vehicle, other than a rented vehicle, is located may remove the vehicle from an offstreet public parking facility located within the territorial limits in which the officer or employee may act when the vehicle is known
to have been issued five or more notices of parking violation over a period of five or more days, to which the owner or person in control of the vehicle has not responded or when any vehicle is illegally parked so as to prevent the movement of a legally parked vehicle.

**P02** A notice of parking violation issued to a vehicle which is registered in a foreign jurisdiction or is without current California registration and is known to have been issued five or more notices of parking violation over a period of five or more days shall be accompanied by a warning that repeated violations may result in the impounding of the vehicle.

**P03** (b) The vehicle may be impounded until the owner or person in control of the vehicle furnishes to the impounding law enforcement agency evidence of his or her identity and an address within this state at which he or she can be located and furnishes satisfactory evidence that bail has been
deposited for all notices of parking violation issued for the vehicle.

**P04** In lieu of requiring satisfactory evidence that the bail has been deposited, the impounding law enforcement agency may, in its discretion, issue a notice to appear for the offenses charged, as provided in Article 2 (commencing with Section 40500) of Chapter 2 of Division 17.

**P05** In lieu of either furnishing satisfactory evidence that the bail has been deposited or accepting the notice to appear, the owner or person in control of the vehicle may demand to be taken without unnecessary delay before a magistrate within the county in which the offenses charged are alleged to have been committed and who has jurisdiction of the offenses and is nearest or most accessible with reference to the place where the vehicle is impounded.

**P06** (c) Evidence of current registration shall be produced after a vehicle has been impounded.

**P07** At the discretion of the impounding law enforcement agency, a notice
to appear for violation of subdivision (a) of Section 4000 may be issued to the owner or person in control of the vehicle, if the two days immediately following the day of impoundment are weekend days or holidays.
-/

/-!
## Choices made where the text is open

- Does "other than a rented vehicle" also exclude rented vehicles from the blocking ground ("when any vehicle is illegally parked ...")? The text says "any vehicle" there. I applied the rented exclusion to both grounds, as the header does.
- Does "to which the owner ... has not responded" attach only to the notices ground, or also to the blocking ground? I applied it only to the notices ground.
- How is a "period of five or more days" counted (inclusive of the first and last day)? I use the supplied day-span number, requiring at least 5.
- "Five or more notices over five or more days" in the warning rule (P02): I do not require that the owner has not responded, since the text does not say so.
- Whether the actor must be both qualified (peace officer or salaried employee) and located within their jurisdiction is folded into the header facts.
- P06 (registration evidence after impoundment) and P07 (discretionary weekend notice to appear) are not modelled; no function in the header covers them.
- Whether the magistrate demand and the notice to appear also excuse the identity and address requirement is unclear; I require identity and address in all cases.
- P02: whether the warning is still required when the owner has responded to the earlier notices; P02 does not mention response, but one might read in P01's "not responded" condition.
- P04/P05: P05 speaks of "accepting" the notice to appear; whether a notice issued but not accepted by the owner ends the impound is not settled by the words (the header treats issuance as enough).
- P01: whether a peace officer must also be "engaged in directing traffic or enforcing parking laws" is grammatically ambiguous.
-/

/-!
## Points a checker marked as unclear or missing

- the 'other than a rented vehicle' exclusion sits in the main clause. The second ground restarts with 'when any vehicle is illegally parked so as to prevent the movement of a legally parked vehicle', which could be read to reach rented vehicles. The code applies the exclusion to both grounds, which is a fair reading.
- P05 (a demand to see a magistrate) is treated as replacing only the bail element, with identity and an in-state address still required. That matches the 'in lieu of' wording.
- P06 requires evidence of current registration after impoundment, and P07 allows a §4000(a) notice to appear when the two days after impound are weekend days or holidays. Neither is modeled, and mayKeepImpounded ignores whether registration evidence was produced.
-/

namespace CaliforniaLaw.VEH.S22651_3

/-- Facts about a vehicle in an offstreet public parking facility (P01-P05). -/
structure Case where
  /-- The actor is a peace officer as defined in Penal Code Ch. 4.5 (Sec. 830 ff.) (P01). -/
  actorIsPeaceOfficer : Bool := false
  /-- The actor is a regularly employed, salaried employee of a city, county or state agency jurisdiction who is engaged in directing traffic or enforcing parking laws (P01). -/
  actorIsSalariedTrafficOrParkingEmployee : Bool := false
  /-- The vehicle is located in an offstreet public parking facility within the territorial limits where the actor may act (P01). -/
  inOffstreetPublicFacilityWithinLimits : Bool := false
  /-- The vehicle is a rented vehicle (P01 excludes these). -/
  vehicleIsRented : Bool := false
  /-- Number of notices of parking violation known to have been issued to the vehicle (P01, P02). -/
  noticesIssued : Nat := 0
  /-- Number of days over which those notices were issued (P01, P02). -/
  daysSpanOfNotices : Nat := 0
  /-- The owner or person in control has responded to those notices (P01). -/
  ownerResponded : Bool := false
  /-- The vehicle is illegally parked so as to prevent the movement of a legally parked vehicle (P01). -/
  blockingLegallyParkedVehicle : Bool := false
  /-- The vehicle is registered in a foreign jurisdiction (P02). -/
  registeredForeign : Bool := false
  /-- The vehicle lacks current California registration (P02). -/
  noCurrentCaRegistration : Bool := false
  /-- The latest notice of violation was accompanied by a warning that repeated violations may result in impounding (P02). -/
  warningGiven : Bool := false
  /-- The owner/person in control has furnished evidence of identity (P03). -/
  identityFurnished : Bool := false
  /-- The owner/person in control has furnished an address within California where they can be located (P03). -/
  californiaAddressFurnished : Bool := false
  /-- Satisfactory evidence has been furnished that bail was deposited for all notices issued for the vehicle (P03). -/
  bailEvidenceFurnished : Bool := false
  /-- The agency, in its discretion, issued a notice to appear for the offenses charged (P04). -/
  noticeToAppearIssued : Bool := false
  /-- The owner/person in control demanded to be taken without unnecessary delay before the nearest or most accessible qualifying magistrate in the county (P05). -/
  demandedMagistrate : Bool := false
  deriving DecidableEq, Repr

/-- True if the actor may remove the vehicle from the facility (P01): actor qualifies, location qualifies, not rented, and either 5+ notices over 5+ days unanswered or blocking a legally parked vehicle.
Does NOT cover release conditions or the registration evidence rule (P06, P07). -/
/- "Any peace officer ... or any regularly employed and salaried employee, who is engaged in
   directing traffic or enforcing parking laws ... in which any vehicle, other than a rented
   vehicle, is located may remove the vehicle from an offstreet public parking facility located
   within the territorial limits ... when the vehicle is known to have been issued five or more
   notices of parking violation over a period of five or more days, to which the owner or person
   in control of the vehicle has not responded or when any vehicle is illegally parked so as to
   prevent the movement of a legally parked vehicle."
   Reading: the "other than a rented vehicle" exclusion covers both grounds (the header says so);
   "has not responded" attaches to the notices ground only. -/
def mayRemove (c : Case) : Bool :=
  (c.actorIsPeaceOfficer || c.actorIsSalariedTrafficOrParkingEmployee) &&
    c.inOffstreetPublicFacilityWithinLimits && !c.vehicleIsRented &&
    ((decide (c.noticesIssued ≥ 5) && decide (c.daysSpanOfNotices ≥ 5) && !c.ownerResponded) ||
      c.blockingLegallyParkedVehicle)

/-- True if a notice of parking violation must be accompanied by a warning of possible impounding (P02): vehicle foreign-registered or without current California registration, and known to have 5+ notices over 5+ days.
Does NOT cover consequences of failing to warn. -/
/- "A notice of parking violation issued to a vehicle which is registered in a foreign
   jurisdiction or is without current California registration and is known to have been issued
   five or more notices of parking violation over a period of five or more days shall be
   accompanied by a warning that repeated violations may result in the impounding of the
   vehicle." Read: (foreign or no CA registration) and (5+ notices over 5+ days). -/
def warningRequired (c : Case) : Bool :=
  (c.registeredForeign || c.noCurrentCaRegistration) &&
    decide (c.noticesIssued ≥ 5) && decide (c.daysSpanOfNotices ≥ 5)

/-- True if the vehicle may still be held in impound under P03-P05: identity and California address not both furnished, or none of the three alternatives (bail evidence, notice to appear, magistrate demand) satisfied.
Does NOT cover the current-registration evidence rule (P06) or the weekend notice (P07). -/
/- "The vehicle may be impounded until the owner or person in control of the vehicle furnishes
   ... evidence of his or her identity and an address within this state ... and furnishes
   satisfactory evidence that bail has been deposited ... In lieu of requiring satisfactory
   evidence that the bail has been deposited, the impounding law enforcement agency may ... issue
   a notice to appear ... In lieu of either ... the owner ... may demand to be taken ... before a
   magistrate". Release needs identity and address, and one of the three alternatives. -/
def mayKeepImpounded (c : Case) : Bool :=
  !(c.identityFurnished && c.californiaAddressFurnished) ||
    !(c.bailEvidenceFurnished || c.noticeToAppearIssued || c.demandedMagistrate)

#guard mayRemove ({ actorIsPeaceOfficer := true, inOffstreetPublicFacilityWithinLimits := true, noticesIssued := 5, daysSpanOfNotices := 5 } : Case) == true
#guard mayRemove ({ actorIsPeaceOfficer := true, inOffstreetPublicFacilityWithinLimits := true, noticesIssued := 4, daysSpanOfNotices := 5 } : Case) == false
#guard mayRemove ({ actorIsPeaceOfficer := true, inOffstreetPublicFacilityWithinLimits := true, noticesIssued := 5, daysSpanOfNotices := 4 } : Case) == false
#guard mayRemove ({ actorIsPeaceOfficer := true, inOffstreetPublicFacilityWithinLimits := true, noticesIssued := 6, daysSpanOfNotices := 6, ownerResponded := true } : Case) == false
#guard mayRemove ({ actorIsSalariedTrafficOrParkingEmployee := true, inOffstreetPublicFacilityWithinLimits := true, blockingLegallyParkedVehicle := true } : Case) == true
#guard mayRemove ({ actorIsSalariedTrafficOrParkingEmployee := true, inOffstreetPublicFacilityWithinLimits := true, blockingLegallyParkedVehicle := true, vehicleIsRented := true } : Case) == false
#guard mayRemove ({ inOffstreetPublicFacilityWithinLimits := true, blockingLegallyParkedVehicle := true } : Case) == false
#guard mayRemove ({ actorIsPeaceOfficer := true, blockingLegallyParkedVehicle := true } : Case) == false
#guard mayRemove ({ actorIsPeaceOfficer := true, inOffstreetPublicFacilityWithinLimits := true, noticesIssued := 6, daysSpanOfNotices := 6, ownerResponded := true, blockingLegallyParkedVehicle := true } : Case) == true
#guard warningRequired ({ registeredForeign := true, noticesIssued := 5, daysSpanOfNotices := 5 } : Case) == true
#guard warningRequired ({ noCurrentCaRegistration := true, noticesIssued := 5, daysSpanOfNotices := 5 } : Case) == true
#guard warningRequired ({ registeredForeign := true, noticesIssued := 4, daysSpanOfNotices := 5 } : Case) == false
#guard warningRequired ({ registeredForeign := true, noticesIssued := 5, daysSpanOfNotices := 4 } : Case) == false
#guard warningRequired ({ noticesIssued := 9, daysSpanOfNotices := 9 } : Case) == false
#guard mayKeepImpounded ({} : Case) == true
#guard mayKeepImpounded ({ identityFurnished := true, californiaAddressFurnished := true, bailEvidenceFurnished := true } : Case) == false
#guard mayKeepImpounded ({ identityFurnished := true, californiaAddressFurnished := true, noticeToAppearIssued := true } : Case) == false
#guard mayKeepImpounded ({ identityFurnished := true, californiaAddressFurnished := true, demandedMagistrate := true } : Case) == false
#guard mayKeepImpounded ({ identityFurnished := true, californiaAddressFurnished := true } : Case) == true
#guard mayKeepImpounded ({ identityFurnished := true, bailEvidenceFurnished := true } : Case) == true
#guard mayKeepImpounded ({ californiaAddressFurnished := true, bailEvidenceFurnished := true } : Case) == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- salaried employee, 5 notices over 5 days unanswered (P01): five or more notices over five or more days, no response
#guard (mayRemove {actorIsSalariedTrafficOrParkingEmployee := true, inOffstreetPublicFacilityWithinLimits := true, noticesIssued := 5, daysSpanOfNotices := 5} == true)

-- 4 notices over 5 days (P01): fewer than five notices
#guard (mayRemove {actorIsPeaceOfficer := true, inOffstreetPublicFacilityWithinLimits := true, noticesIssued := 4, daysSpanOfNotices := 5} == false)

-- 6 notices over 6 days, salaried employee (P01): over both limits; qualifying employee
#guard (mayRemove {actorIsSalariedTrafficOrParkingEmployee := true, inOffstreetPublicFacilityWithinLimits := true, noticesIssued := 6, daysSpanOfNotices := 6} == true)

-- 5 notices over 4 days (P01): period under five days
#guard (mayRemove {actorIsPeaceOfficer := true, inOffstreetPublicFacilityWithinLimits := true, noticesIssued := 5, daysSpanOfNotices := 4} == false)

-- owner responded (P01): notices must be unanswered; not blocking
#guard (mayRemove {actorIsPeaceOfficer := true, inOffstreetPublicFacilityWithinLimits := true, noticesIssued := 10, daysSpanOfNotices := 10, ownerResponded := true} == false)

-- rented vehicle (P01): rented vehicles excluded
#guard (mayRemove {actorIsPeaceOfficer := true, inOffstreetPublicFacilityWithinLimits := true, vehicleIsRented := true, noticesIssued := 5, daysSpanOfNotices := 5, blockingLegallyParkedVehicle := true} == false)

-- unqualified actor (P01): neither peace officer nor qualifying employee
#guard (mayRemove {inOffstreetPublicFacilityWithinLimits := true, noticesIssued := 5, daysSpanOfNotices := 5} == false)

-- not in offstreet facility within limits (P01): must be in offstreet public facility within actor's limits
#guard (mayRemove {actorIsPeaceOfficer := true, noticesIssued := 5, daysSpanOfNotices := 5, blockingLegallyParkedVehicle := true} == false)

-- blocking, no notices (P01): illegally parked preventing movement of legally parked vehicle
#guard (mayRemove {actorIsSalariedTrafficOrParkingEmployee := true, inOffstreetPublicFacilityWithinLimits := true, blockingLegallyParkedVehicle := true} == true)

-- blocking though owner responded (P01): blocking ground is independent
#guard (mayRemove {actorIsSalariedTrafficOrParkingEmployee := true, inOffstreetPublicFacilityWithinLimits := true, noticesIssued := 5, daysSpanOfNotices := 5, ownerResponded := true, blockingLegallyParkedVehicle := true} == true)

-- warning: foreign, 5 over 5 (P02): foreign registration and threshold met
#guard (warningRequired {registeredForeign := true, noticesIssued := 5, daysSpanOfNotices := 5} == true)

-- warning: no CA registration, 4 notices (P02): fewer than five notices
#guard (warningRequired {noCurrentCaRegistration := true, noticesIssued := 4, daysSpanOfNotices := 6} == false)

-- warning: no CA registration, 5 notices over 4 days (P02): under five days
#guard (warningRequired {noCurrentCaRegistration := true, noticesIssued := 5, daysSpanOfNotices := 4} == false)

-- warning: no CA registration, 6 over 6 (P02): without current California registration, over threshold
#guard (warningRequired {noCurrentCaRegistration := true, noticesIssued := 6, daysSpanOfNotices := 6} == true)

-- warning: CA registered, many notices (P02): neither foreign nor lacking CA registration
#guard (warningRequired {noticesIssued := 9, daysSpanOfNotices := 9} == false)

-- impound: nothing furnished (P03): no identity, address or bail evidence
#guard (mayKeepImpounded {} == true)

-- impound: identity, address, bail (P03): all P03 conditions furnished
#guard (mayKeepImpounded {identityFurnished := true, californiaAddressFurnished := true, bailEvidenceFurnished := true} == false)

-- impound: bail but no address (P03): California address also required
#guard (mayKeepImpounded {identityFurnished := true, bailEvidenceFurnished := true} == true)

-- impound: address and bail, no identity (P03): identity evidence also required
#guard (mayKeepImpounded {californiaAddressFurnished := true, bailEvidenceFurnished := true} == true)

-- impound: identity and address only (P03 P04 P05): no bail, notice to appear, or magistrate demand
#guard (mayKeepImpounded {identityFurnished := true, californiaAddressFurnished := true} == true)

-- impound: identity, address, notice to appear (P03 P04): notice to appear in lieu of bail evidence
#guard (mayKeepImpounded {identityFurnished := true, californiaAddressFurnished := true, noticeToAppearIssued := true} == false)

-- impound: identity, address, magistrate demand (P03 P05): magistrate demand in lieu of bail or notice to appear
#guard (mayKeepImpounded {identityFurnished := true, californiaAddressFurnished := true, demandedMagistrate := true} == false)

-- impound: magistrate demand without identity/address (P03 P05): alternatives replace only bail evidence, not identity and address
#guard (mayKeepImpounded {demandedMagistrate := true, noticeToAppearIssued := true, bailEvidenceFurnished := true} == true)

end CaliforniaLaw.VEH.S22651_3
