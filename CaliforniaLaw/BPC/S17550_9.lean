/-!
# Business and Professions Code § 17550.9

Status: **passed**

## The law

Stats. 1998, Ch. 924, Sec. 3 (SB 2175, 1997-98 session). In force from 1999-01-01.

**P01** “Travel services” includes, but is not limited to, lodging, surface transportation, transfers, tours, meals, guides, baggage transfer, sightseeing, recreational activities, vehicle rental, or other travel-related services, however denominated, including, but not limited to, travel certificates, registration fees, and processing fees. “Travel services” does not include travel services rendered by providers of lodging such as a hotel, motel, or similar lodging establishment where the provider of lodging supplies only that service.
-/

/-!
## Choices made where the text is open

- "Includes, but is not limited to": whether an item not in the list counts as "travel-related" is left to the caller (isTravelRelatedService) and ultimately a court.
- Does a lodging provider that also sells a bundle (e.g. meals plus room) fall outside the exclusion? Modelled yes, via providerSuppliesOnlyLodging.
-/

/-!
## Points a checker marked as unclear or missing

- 'where the provider of lodging supplies only that service' could mean the provider supplies only lodging, or only the one service in question. The code takes the first reading, which is fair.
- whether a service is 'travel-related' is one Bool. The listed categories are not checked individually.
-/

namespace CaliforniaLaw.BPC.S17550_9

/-- Facts about one service sold in connection with travel. -/
structure Case where
  /-- P01: the service is lodging, surface transportation, transfers, tours, meals, guides, baggage transfer, sightseeing, recreational activities, vehicle rental, or another travel-related service, however denominated (including travel certificates, registration fees, processing fees). -/
  isTravelRelatedService : Bool := false
  /-- P01: the service is rendered by a provider of lodging (hotel, motel, or similar lodging establishment). -/
  providedByLodgingProvider : Bool := false
  /-- P01: the lodging provider supplies only the lodging service. -/
  providerSuppliesOnlyLodging : Bool := false
  deriving DecidableEq, Repr

/-- True when the service is "travel services" under this definition (P01). -/
-- "'Travel services' includes, but is not limited to, lodging, ... or other travel-related
-- services ... 'Travel services' does not include travel services rendered by providers of
-- lodging such as a hotel, motel, or similar lodging establishment where the provider of
-- lodging supplies only that service."
-- The exclusion needs both: a lodging provider AND it supplies only lodging.
def isTravelServices (c : Case) : Bool :=
  c.isTravelRelatedService && !(c.providedByLodgingProvider && c.providerSuppliesOnlyLodging)

#guard isTravelServices { isTravelRelatedService := true } = true
#guard isTravelServices {} = false
#guard isTravelServices { isTravelRelatedService := true, providedByLodgingProvider := true, providerSuppliesOnlyLodging := true } = false
#guard isTravelServices { isTravelRelatedService := true, providedByLodgingProvider := true } = true
#guard isTravelServices { isTravelRelatedService := true, providerSuppliesOnlyLodging := true } = true
#guard isTravelServices { providedByLodgingProvider := true } = false
#guard isTravelServices { providedByLodgingProvider := true, providerSuppliesOnlyLodging := true } = false
#guard isTravelServices { isTravelRelatedService := true, providedByLodgingProvider := false, providerSuppliesOnlyLodging := false } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- travel-related service, not lodging provider (P01): included
#guard (isTravelServices { isTravelRelatedService := true } == true)

-- not travel-related (P01): not in definition
#guard (isTravelServices { isTravelRelatedService := false } == false)

-- lodging provider supplying only lodging (P01): excluded
#guard (isTravelServices { isTravelRelatedService := true, providedByLodgingProvider := true, providerSuppliesOnlyLodging := true } == false)

-- lodging provider supplying more than lodging (P01): exclusion needs only-lodging
#guard (isTravelServices { isTravelRelatedService := true, providedByLodgingProvider := true, providerSuppliesOnlyLodging := false } == true)

-- only-lodging flag but not a lodging provider (P01): exclusion needs a lodging provider
#guard (isTravelServices { isTravelRelatedService := true, providedByLodgingProvider := false, providerSuppliesOnlyLodging := true } == true)

-- not travel-related, lodging provider not only lodging (P01): not in definition
#guard (isTravelServices { isTravelRelatedService := false, providedByLodgingProvider := true, providerSuppliesOnlyLodging := false } == false)

-- not travel-related, lodging-only provider (P01): not in definition and excluded
#guard (isTravelServices { isTravelRelatedService := false, providedByLodgingProvider := true, providerSuppliesOnlyLodging := true } == false)

-- not travel-related, only flag (P01): not in definition
#guard (isTravelServices { isTravelRelatedService := false, providedByLodgingProvider := false, providerSuppliesOnlyLodging := true } == false)

-- lodging-only vs multi-service provider differ (P01): only the lodging-only provider is excluded
#guard (isTravelServices { isTravelRelatedService := true, providedByLodgingProvider := true, providerSuppliesOnlyLodging := true } != isTravelServices { isTravelRelatedService := true, providedByLodgingProvider := true, providerSuppliesOnlyLodging := false })

-- non-lodging provider same as multi-service hotel (P01): both are included
#guard (isTravelServices { isTravelRelatedService := true } == isTravelServices { isTravelRelatedService := true, providedByLodgingProvider := true })

-- hotel selling tours too (P01): provider does not supply only lodging
#guard (decide (isTravelServices { isTravelRelatedService := true, providedByLodgingProvider := true } = true))

-- lodging-only exclusion vs ordinary travel (P01): exclusion only for lodging-only providers
#guard (isTravelServices { isTravelRelatedService := true, providedByLodgingProvider := true, providerSuppliesOnlyLodging := true } != isTravelServices { isTravelRelatedService := true })

end CaliforniaLaw.BPC.S17550_9
