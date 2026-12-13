/-!
# Vehicle Code § 23306

Status: **passed**

## The law

Stats. 2022, Ch. 969, Sec. 6 (AB 2594, 2021-22 session). In force from 2024-07-01.

**P01** (a) (1) An issuing agency that operates an electronic toll collection system that permits payment by a transponder or other electronic toll payment device shall, directly or through a third-party vendor, make the transponder or other electronic toll payment device available for acquisition online, by mail, and in person at a retail outlet, the office of an issuing agency or processing agency, as defined in Section 40253, or customer service center.

**P02** (2) At least one retail outlet, kiosk, or customer service center that offers the transponder or other electronic toll payment device associated with the issuing agency shall be located within the jurisdiction of the issuing agency.

**P03** (3) The issuing agency shall post on an internet website related to its electronic toll collection system locations where tolls may be paid with cash, and locations at which a transponder or other electronic toll payment device may be acquired.

**P04** (b) The price of the transponder or other electronic toll payment device shall not exceed the reasonable cost to the issuing agency based on the estimated cost to procure and distribute the device.

**P05** (c) As used in this article, “retail outlet” includes a store managed by the issuing agency, a cash payment location, or other locations not managed by the issuing agency.

**P06** (d) This section shall become operative on July 1, 2024.
-/

/-!
## Choices made where the text is open

- "Online, by mail, and in person" is read as requiring all three channels together. Please confirm.
- The cash-location posting is required even if the agency has no cash payment locations. Please confirm.
- "Reasonable cost ... based on the estimated cost" is modelled as a cap equal to the estimated cost. Whether a price at or below that figure is reasonable is left to a court.
- The default onDate in the header is 2024-01-01, before the operative date, so a default Case is compliant. Please confirm that is intended.
- The header has no fact for the "issuing agency or processing agency" definition (Section 40253), so it is not modelled.
- P02 allows "retail outlet, kiosk, or customer service center" within the jurisdiction. A kiosk is not in the P01 in-person list, so it is counted only through locationWithinJurisdiction.
-/

/-!
## Points a checker marked as unclear or missing

- P04 caps the price at the 'reasonable cost ... based on the estimated cost to procure and distribute'. The code uses the estimated cost itself as the cap. That is a fair simplification, since reasonableness is not otherwise quantified.
- P05's definition of retail outlet and P01's list of in-person locations are folded into the single fact availableInPerson. Whether the device is offered directly or through a vendor is not distinguished, which does not matter under P01.
-/

namespace CaliforniaLaw.VEH.S23306

/-- A calendar date. -/
structure Date where
  /-- Year, e.g. 2024. -/
  year : Nat := 2024
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month 1-31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about an issuing agency's transponder availability, under VEH 23306. -/
structure Case where
  /-- Date of the question; the section is operative on July 1, 2024 (P06). -/
  onDate : Date := {}
  /-- The agency operates an electronic toll collection system that permits payment by transponder or other electronic device (P01). -/
  operatesEtcWithTransponder : Bool := true
  /-- Device is available online (directly or through a third-party vendor) (P01). -/
  availableOnline : Bool := false
  /-- Device is available by mail (P01). -/
  availableByMail : Bool := false
  /-- Device is available in person at a retail outlet, the office of an issuing or processing agency, or a customer service center (P01, P05). -/
  availableInPerson : Bool := false
  /-- At least one retail outlet, kiosk, or customer service center offering the device is located within the agency's jurisdiction (P02). -/
  locationWithinJurisdiction : Bool := false
  /-- The agency posts on a website related to its system the locations where tolls may be paid with cash (P03). -/
  postsCashLocations : Bool := false
  /-- The agency posts on that website the locations where a device may be acquired (P03). -/
  postsAcquisitionLocations : Bool := false
  /-- Estimated cost to the agency to procure and distribute the device, in cents (P04). -/
  estimatedCostCents : Nat := 0
  /-- Price charged for the device, in cents (P04). -/
  priceChargedCents : Nat := 0
  deriving DecidableEq, Repr

-- Helper. "This section shall become operative on July 1, 2024." Operative on and after that date.
def isOperative (c : Case) : Bool :=
  decide (2024 < c.onDate.year) ||
    (decide (c.onDate.year = 2024) &&
      (decide (7 < c.onDate.month) || (decide (c.onDate.month = 7) && decide (1 ≤ c.onDate.day))))

/-- True if the agency satisfies every duty of P01 to P04: all three channels, a location in its jurisdiction, both postings, and a price not above the reasonable cost. True also if the section is not yet operative or the agency has no such system (nothing required). -/
-- "shall ... make the transponder ... available for acquisition online, by mail, and in
-- person at a retail outlet, the office ..., or customer service center." "At least one
-- retail outlet, kiosk, or customer service center ... shall be located within the
-- jurisdiction". "shall post ... locations where tolls may be paid with cash, and locations
-- at which a transponder ... may be acquired." "The price ... shall not exceed the
-- reasonable cost ... based on the estimated cost to procure and distribute the device."
def agencyCompliant (c : Case) : Bool :=
  !isOperative c || !c.operatesEtcWithTransponder ||
    (c.availableOnline && c.availableByMail && c.availableInPerson
      && c.locationWithinJurisdiction && c.postsCashLocations && c.postsAcquisitionLocations
      && decide (c.priceChargedCents ≤ c.estimatedCostCents))

/-- Maximum price in cents the agency may charge for the device: its estimated cost to procure and distribute it (P04). Does NOT say whether the price is otherwise reasonable. -/
-- "The price ... shall not exceed the reasonable cost to the issuing agency based on the
-- estimated cost to procure and distribute the device."
def maxPriceCents (c : Case) : Nat :=
  c.estimatedCostCents

#guard agencyCompliant { onDate := { year := 2024, month := 7, day := 1 }, availableOnline := true, availableByMail := true, availableInPerson := true, locationWithinJurisdiction := true, postsCashLocations := true, postsAcquisitionLocations := true, estimatedCostCents := 1000, priceChargedCents := 1000 } == true
#guard agencyCompliant { onDate := { year := 2024, month := 7, day := 1 }, availableOnline := true, availableByMail := true, availableInPerson := true, locationWithinJurisdiction := true, postsCashLocations := true, postsAcquisitionLocations := true, estimatedCostCents := 1000, priceChargedCents := 1001 } == false
#guard agencyCompliant { onDate := { year := 2024, month := 7, day := 1 }, availableOnline := true, availableByMail := true, availableInPerson := true, locationWithinJurisdiction := true, postsCashLocations := true, postsAcquisitionLocations := true, estimatedCostCents := 1000, priceChargedCents := 999 } == true
#guard agencyCompliant { onDate := { year := 2024, month := 7, day := 1 }, availableOnline := false, availableByMail := true, availableInPerson := true, locationWithinJurisdiction := true, postsCashLocations := true, postsAcquisitionLocations := true } == false
#guard agencyCompliant { onDate := { year := 2024, month := 7, day := 1 }, availableOnline := true, availableByMail := false, availableInPerson := true, locationWithinJurisdiction := true, postsCashLocations := true, postsAcquisitionLocations := true } == false
#guard agencyCompliant { onDate := { year := 2024, month := 7, day := 1 }, availableOnline := true, availableByMail := true, availableInPerson := false, locationWithinJurisdiction := true, postsCashLocations := true, postsAcquisitionLocations := true } == false
#guard agencyCompliant { onDate := { year := 2024, month := 7, day := 1 }, availableOnline := true, availableByMail := true, availableInPerson := true, locationWithinJurisdiction := false, postsCashLocations := true, postsAcquisitionLocations := true } == false
#guard agencyCompliant { onDate := { year := 2024, month := 7, day := 1 }, availableOnline := true, availableByMail := true, availableInPerson := true, locationWithinJurisdiction := true, postsCashLocations := false, postsAcquisitionLocations := true } == false
#guard agencyCompliant { onDate := { year := 2024, month := 7, day := 1 }, availableOnline := true, availableByMail := true, availableInPerson := true, locationWithinJurisdiction := true, postsCashLocations := true, postsAcquisitionLocations := false } == false
#guard agencyCompliant { onDate := { year := 2024, month := 6, day := 30 } } == true
#guard agencyCompliant { onDate := { year := 2024, month := 7, day := 1 } } == false
#guard agencyCompliant { onDate := { year := 2025, month := 1, day := 1 } } == false
#guard agencyCompliant { operatesEtcWithTransponder := false } == true
#guard maxPriceCents { estimatedCostCents := 2500 } == 2500

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- fully compliant on operative date, price at cost (P01 P02 P03 P04 P06): all duties met, price not above cost
#guard (agencyCompliant {onDate := {year := 2024, month := 7, day := 1}, availableOnline := true, availableByMail := true, availableInPerson := true, locationWithinJurisdiction := true, postsCashLocations := true, postsAcquisitionLocations := true, estimatedCostCents := 1000, priceChargedCents := 1000} == true)

-- price one cent over cost (P04): price exceeds cost
#guard (agencyCompliant {onDate := {year := 2024, month := 7, day := 1}, availableOnline := true, availableByMail := true, availableInPerson := true, locationWithinJurisdiction := true, postsCashLocations := true, postsAcquisitionLocations := true, estimatedCostCents := 1000, priceChargedCents := 1001} == false)

-- price one cent under cost (P04): within cost
#guard (agencyCompliant {onDate := {year := 2025, month := 3, day := 15}, availableOnline := true, availableByMail := true, availableInPerson := true, locationWithinJurisdiction := true, postsCashLocations := true, postsAcquisitionLocations := true, estimatedCostCents := 1000, priceChargedCents := 999} == true)

-- day before operative, nothing done (P06): not yet operative
#guard (agencyCompliant {onDate := {year := 2024, month := 6, day := 30}} == true)

-- operative date, nothing done (P01 P06): operative and duties not met
#guard (agencyCompliant {onDate := {year := 2024, month := 7, day := 1}} == false)

-- earlier year, nothing done (P06): not yet operative
#guard (agencyCompliant {onDate := {year := 2023, month := 12, day := 31}} == true)

-- later year, nothing done (P01 P06): operative and duties not met
#guard (agencyCompliant {onDate := {year := 2025, month := 1, day := 1}} == false)

-- no transponder system (P01): duties apply only to such agencies
#guard (agencyCompliant {onDate := {year := 2025, month := 1, day := 1}, operatesEtcWithTransponder := false} == true)

-- missing mail channel (P01): must be available by mail
#guard (agencyCompliant {onDate := {year := 2025, month := 1, day := 1}, availableOnline := true, availableByMail := false, availableInPerson := true, locationWithinJurisdiction := true, postsCashLocations := true, postsAcquisitionLocations := true, estimatedCostCents := 1000, priceChargedCents := 500} == false)

-- missing online channel (P01): must be available online
#guard (agencyCompliant {onDate := {year := 2025, month := 1, day := 1}, availableOnline := false, availableByMail := true, availableInPerson := true, locationWithinJurisdiction := true, postsCashLocations := true, postsAcquisitionLocations := true, estimatedCostCents := 1000, priceChargedCents := 500} == false)

-- missing in-person channel (P01): must be available in person
#guard (agencyCompliant {onDate := {year := 2025, month := 1, day := 1}, availableOnline := true, availableByMail := true, availableInPerson := false, locationWithinJurisdiction := true, postsCashLocations := true, postsAcquisitionLocations := true, estimatedCostCents := 1000, priceChargedCents := 500} == false)

-- no location in jurisdiction (P02): needs one location within jurisdiction
#guard (agencyCompliant {onDate := {year := 2025, month := 1, day := 1}, availableOnline := true, availableByMail := true, availableInPerson := true, locationWithinJurisdiction := false, postsCashLocations := true, postsAcquisitionLocations := true, estimatedCostCents := 1000, priceChargedCents := 500} == false)

-- no cash location posting (P03): must post cash locations
#guard (agencyCompliant {onDate := {year := 2025, month := 1, day := 1}, availableOnline := true, availableByMail := true, availableInPerson := true, locationWithinJurisdiction := true, postsCashLocations := false, postsAcquisitionLocations := true, estimatedCostCents := 1000, priceChargedCents := 500} == false)

-- no acquisition location posting (P03): must post acquisition locations
#guard (agencyCompliant {onDate := {year := 2025, month := 1, day := 1}, availableOnline := true, availableByMail := true, availableInPerson := true, locationWithinJurisdiction := true, postsCashLocations := true, postsAcquisitionLocations := false, estimatedCostCents := 1000, priceChargedCents := 500} == false)

-- overpriced before operative date (P04 P06): not yet operative
#guard (agencyCompliant {onDate := {year := 2024, month := 6, day := 30}, estimatedCostCents := 1000, priceChargedCents := 5000} == true)

-- max price equals estimated cost (P04): not exceed cost
#guard (maxPriceCents {estimatedCostCents := 1234} == 1234)

-- max price zero cost (P04): not exceed cost
#guard (maxPriceCents {estimatedCostCents := 0} == 0)

end CaliforniaLaw.VEH.S23306
