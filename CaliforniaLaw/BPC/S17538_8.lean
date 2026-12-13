/-!
# Business and Professions Code § 17538.8

Status: **passed**

## The law

Stats. 1994, Ch. 1123, Sec. 1.5 (AB 918, 1993-94 session). In force from 1995-01-01.

**P01** Any advertisement that offers free or discounted transportation or certificates to obtain transportation and that requires the consumer to purchase accommodations through or from a particular source, or any advertisement that offers free or discounted accommodations or certificates to obtain accommodations and that requires the consumer to purchase transportation through or from a particular source, shall set forth in close proximity to each reference to free or discounted transportation or accommodations, in a size and prominence no less than the largest print
in the reference, the total price that shall be paid by the consumer for the combination of transportation and accommodations.

**P02** If the advertisement is oral, the total price shall immediately precede or follow each description of the free or discounted transportation or accommodations.
-/

/-!
## Choices made where the text is open

- An ad that must disclose the price but has no references (empty list) passes my adComplies vacuously. Should it fail instead?
- P01: "total price that shall be paid by the consumer" is matched exactly to actualTotalPriceCents; no tolerance for rounding.
- P01: the header gives one price figure per reference; whether a price stated near only some references is enough is covered by "each reference" (all must comply).
- An ad requiring disclosure that has an empty list of references: whether it complies vacuously.
-/

/-!
## Points a checker marked as unclear or missing

- a must-disclose ad with an empty reference list is treated as non-compliant. That is a modelling choice for an impossible case, since an ad offering free travel must refer to it.
-/

namespace CaliforniaLaw.BPC.S17538_8

/-- One reference to free or discounted transportation or accommodations in an ad (BPC 17538.8). -/
structure Reference where
  /-- The total price stated for the combination of transportation and accommodations, in cents; none if not stated near this reference (P01). -/
  statedTotalPriceCents : Option Nat := none
  /-- Written ad: the price is in close proximity to this reference (P01). -/
  closeProximity : Bool := false
  /-- Written ad: the price is in a size and prominence no less than the largest print in the reference (P01). -/
  sizeAtLeastLargestPrint : Bool := false
  /-- Oral ad: the price immediately precedes or follows this description (P02). -/
  immediatelyPrecedesOrFollows : Bool := false
  deriving DecidableEq, Repr

/-- An advertisement (BPC 17538.8). -/
structure Case where
  /-- The ad offers free or discounted transportation or certificates to obtain it (P01). -/
  offersTransportation : Bool := false
  /-- The ad offers free or discounted accommodations or certificates to obtain them (P01). -/
  offersAccommodations : Bool := false
  /-- The ad requires the consumer to purchase accommodations through or from a particular source (P01). -/
  requiresAccommodationsPurchase : Bool := false
  /-- The ad requires the consumer to purchase transportation through or from a particular source (P01). -/
  requiresTransportationPurchase : Bool := false
  /-- The ad is oral (P02). -/
  isOral : Bool := false
  /-- The actual total price in cents the consumer pays for the combination of transportation and accommodations (P01). -/
  actualTotalPriceCents : Nat := 0
  /-- Each reference in the ad to free or discounted transportation or accommodations (P01). -/
  references : List Reference := []
  deriving DecidableEq, Repr

/-- Whether the ad must set forth the total price: it offers free or discounted transportation and requires purchase of accommodations from a particular source, or offers free or discounted accommodations and requires purchase of transportation from a particular source (P01). -/
-- "Any advertisement that offers free or discounted transportation or certificates to obtain
-- transportation and that requires the consumer to purchase accommodations through or from a
-- particular source, or any advertisement that offers free or discounted accommodations or
-- certificates to obtain accommodations and that requires the consumer to purchase transportation
-- through or from a particular source ..."
-- Each "and" pairs an offer with the matching opposite requirement; the two halves are joined by "or".
def mustDisclosePrice (c : Case) : Bool :=
  (c.offersTransportation && c.requiresAccommodationsPurchase) ||
  (c.offersAccommodations && c.requiresTransportationPurchase)

-- Helper. "shall set forth in close proximity to each reference ..., in a size and prominence no
-- less than the largest print in the reference, the total price" and "If the advertisement is
-- oral, the total price shall immediately precede or follow each description".
def referenceOk (c : Case) (r : Reference) : Bool :=
  (r.statedTotalPriceCents == some c.actualTotalPriceCents) &&
  (if c.isOral then r.immediatelyPrecedesOrFollows
   else r.closeProximity && r.sizeAtLeastLargestPrint)

/-- Whether the ad complies: either no disclosure is required, or every reference states the correct total price with the written (proximity and size) or oral (immediately precedes or follows) placement (P01, P02). -/
-- Complies if no disclosure is required, or every reference passes `referenceOk`.
def adComplies (c : Case) : Bool :=
  -- An ad that must disclose necessarily refers to the offer, so with no references that state
  -- the price the main command ("shall set forth ... the total price") is unmet: not compliant.
  !(mustDisclosePrice c) || (!c.references.isEmpty && c.references.all (fun r => referenceOk c r))

#guard mustDisclosePrice { offersTransportation := true, requiresAccommodationsPurchase := true } == true
#guard mustDisclosePrice { offersAccommodations := true, requiresTransportationPurchase := true } == true
#guard mustDisclosePrice { offersTransportation := true } == false
#guard mustDisclosePrice { offersTransportation := true, requiresTransportationPurchase := true } == false
#guard adComplies {} == true
#guard adComplies { offersTransportation := true, requiresAccommodationsPurchase := true, actualTotalPriceCents := 50000, references := [] } == false
#guard adComplies { offersTransportation := true, requiresAccommodationsPurchase := true, actualTotalPriceCents := 5000, references := [{ statedTotalPriceCents := some 5000, closeProximity := true, sizeAtLeastLargestPrint := true }] } == true
#guard adComplies { offersTransportation := true, requiresAccommodationsPurchase := true, actualTotalPriceCents := 5000, references := [{ statedTotalPriceCents := some 4999, closeProximity := true, sizeAtLeastLargestPrint := true }] } == false
#guard adComplies { offersTransportation := true, requiresAccommodationsPurchase := true, actualTotalPriceCents := 5000, references := [{ statedTotalPriceCents := some 5000, closeProximity := true, sizeAtLeastLargestPrint := false }] } == false
#guard adComplies { offersTransportation := true, requiresAccommodationsPurchase := true, actualTotalPriceCents := 5000, references := [{ statedTotalPriceCents := none, closeProximity := true, sizeAtLeastLargestPrint := true }] } == false
#guard adComplies { offersAccommodations := true, requiresTransportationPurchase := true, isOral := true, actualTotalPriceCents := 5000, references := [{ statedTotalPriceCents := some 5000, immediatelyPrecedesOrFollows := true }] } == true
#guard adComplies { offersAccommodations := true, requiresTransportationPurchase := true, isOral := true, actualTotalPriceCents := 5000, references := [{ statedTotalPriceCents := some 5000, closeProximity := true, sizeAtLeastLargestPrint := true }] } == false
#guard adComplies { offersTransportation := true, requiresAccommodationsPurchase := true, actualTotalPriceCents := 5000, references := [{ statedTotalPriceCents := some 5000, closeProximity := true, sizeAtLeastLargestPrint := true }, {}] } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- free transport requiring hotel purchase (P01): first combination
#guard (mustDisclosePrice ({offersTransportation := true, requiresAccommodationsPurchase := true} : Case) == true)

-- free hotel requiring transport purchase (P01): second combination
#guard (mustDisclosePrice ({offersAccommodations := true, requiresTransportationPurchase := true} : Case) == true)

-- free transport requiring transport purchase (P01): not one of the listed combinations
#guard (mustDisclosePrice ({offersTransportation := true, requiresTransportationPurchase := true} : Case) == false)

-- free hotel requiring hotel purchase (P01): not one of the listed combinations
#guard (mustDisclosePrice ({offersAccommodations := true, requiresAccommodationsPurchase := true} : Case) == false)

-- free transport, no purchase requirement (P01): requirement to purchase needed
#guard (mustDisclosePrice ({offersTransportation := true} : Case) == false)

-- not required: complies (P01): no disclosure required
#guard (adComplies ({offersTransportation := true, actualTotalPriceCents := 50000} : Case) == true)

-- written, correct, near, large (P01): total price in close proximity and adequate size
#guard (adComplies ({offersTransportation := true, requiresAccommodationsPurchase := true, actualTotalPriceCents := 50000, references := [({statedTotalPriceCents := some 50000, closeProximity := true, sizeAtLeastLargestPrint := true} : Reference)]} : Case) == true)

-- written, wrong price (P01): must state the total price that shall be paid
#guard (adComplies ({offersTransportation := true, requiresAccommodationsPurchase := true, actualTotalPriceCents := 50000, references := [({statedTotalPriceCents := some 49999, closeProximity := true, sizeAtLeastLargestPrint := true} : Reference)]} : Case) == false)

-- written, too small (P01): size and prominence no less than largest print
#guard (adComplies ({offersTransportation := true, requiresAccommodationsPurchase := true, actualTotalPriceCents := 50000, references := [({statedTotalPriceCents := some 50000, closeProximity := true, sizeAtLeastLargestPrint := false} : Reference)]} : Case) == false)

-- written, not near (P01): written ad needs close proximity
#guard (adComplies ({offersTransportation := true, requiresAccommodationsPurchase := true, actualTotalPriceCents := 50000, references := [({statedTotalPriceCents := some 50000, closeProximity := false, sizeAtLeastLargestPrint := true, immediatelyPrecedesOrFollows := true} : Reference)]} : Case) == false)

-- written, no price stated (P01): price must be set forth
#guard (adComplies ({offersAccommodations := true, requiresTransportationPurchase := true, actualTotalPriceCents := 50000, references := [({statedTotalPriceCents := none, closeProximity := true, sizeAtLeastLargestPrint := true} : Reference)]} : Case) == false)

-- written, one of two references missing price (P01): required near each reference
#guard (adComplies ({offersTransportation := true, requiresAccommodationsPurchase := true, actualTotalPriceCents := 50000, references := [({statedTotalPriceCents := some 50000, closeProximity := true, sizeAtLeastLargestPrint := true} : Reference), ({statedTotalPriceCents := none} : Reference)]} : Case) == false)

-- written, two good references (P01): each reference compliant
#guard (adComplies ({offersTransportation := true, requiresAccommodationsPurchase := true, actualTotalPriceCents := 50000, references := [({statedTotalPriceCents := some 50000, closeProximity := true, sizeAtLeastLargestPrint := true} : Reference), ({statedTotalPriceCents := some 50000, closeProximity := true, sizeAtLeastLargestPrint := true} : Reference)]} : Case) == true)

-- oral, immediately follows (P02): oral price immediately precedes or follows
#guard (adComplies ({offersTransportation := true, requiresAccommodationsPurchase := true, isOral := true, actualTotalPriceCents := 50000, references := [({statedTotalPriceCents := some 50000, immediatelyPrecedesOrFollows := true} : Reference)]} : Case) == true)

-- oral, not immediate (P02): oral ad must place price immediately before or after
#guard (adComplies ({offersTransportation := true, requiresAccommodationsPurchase := true, isOral := true, actualTotalPriceCents := 50000, references := [({statedTotalPriceCents := some 50000, closeProximity := true, sizeAtLeastLargestPrint := true, immediatelyPrecedesOrFollows := false} : Reference)]} : Case) == false)

-- oral, wrong price (P01 P02): total price must be the price paid
#guard (adComplies ({offersAccommodations := true, requiresTransportationPurchase := true, isOral := true, actualTotalPriceCents := 50000, references := [({statedTotalPriceCents := some 40000, immediatelyPrecedesOrFollows := true} : Reference)]} : Case) == false)

-- audit 1 case 0 (whole section): The ad offers free transportation and requires buying accommodations from a particular source, so it must set forth the total price. Nothing in the ad states any price. The best argument for the other side is that the duty is tied to "each reference", and with no references nothing is owed. But an ad that offers free transportation necessarily refers to it, and the main command, to set forth the total price, is not met. So the ad does not comply.
#guard (adComplies { offersTransportation := true, requiresAccommodationsPurchase := true, actualTotalPriceCents := 50000, references := [] } == false)

end CaliforniaLaw.BPC.S17538_8
