/-!
# Business and Professions Code § 17537.7

Status: **passed**

## The law

Stats. 1995, Ch. 585, Sec. 1 (AB 192, 1995-96 session). In force from 1996-01-01.

**P01** Except as to communications described in paragraph (2) of subdivision (n) of Section 11713.1 of the Vehicle Code, it is unlawful for any person to use the terms “invoice,” “dealer invoice,” “wholesale price,” or similar terms that refer to a dealer’s cost for a motor vehicle in an advertisement for the sale or lease of a vehicle, or advertise that the selling price of a vehicle is above, below, or at either of the following:

**P02** (a) The manufacturer’s or distributor’s invoice or selling price to a
dealer.

**P03** (b) A dealer’s cost.
-/

/-!
## Choices made where the text is open

- Does "in an advertisement for the sale or lease of a vehicle" limit only the cost terms, or also the "or advertise that the selling price ... is above, below, or at" clause? I limited only the cost terms; a price comparison counts even if adForVehicleSaleOrLease is false (it is about a vehicle's selling price anyway).
- "or similar terms that refer to a dealer's cost": whether a term is similar is left to a court; it is an input fact (usesCostTerms).
- The Vehicle Code 11713.1(n)(2) exemption is applied to the whole sentence, including the price comparisons.
- Advertising a selling price above/below/at invoice or dealer cost in an ad that is not for the sale or lease of a vehicle: whether the "advertise" prong needs a sale/lease ad.
-/

/-!
## Points a checker marked as unclear or missing

- the section says 'motor vehicle' in one prong and 'vehicle' in the other. The code does not distinguish them, which is fair.
-/

namespace CaliforniaLaw.BPC.S17537_7

/-- Facts about one advertisement (Bus. & Prof. Code 17537.7). -/
structure Case where
  /-- The advertisement is for the sale or lease of a vehicle (P01). -/
  adForVehicleSaleOrLease : Bool := false
  /-- The ad uses the terms "invoice", "dealer invoice", "wholesale price", or similar terms referring to a dealer's cost (P01). -/
  usesCostTerms : Bool := false
  /-- The ad says the selling price is above, below, or at the manufacturer's or distributor's invoice or selling price to a dealer (P02). -/
  comparesToInvoice : Bool := false
  /-- The ad says the selling price is above, below, or at a dealer's cost (P03). -/
  comparesToDealerCost : Bool := false
  /-- The communication is one described in Vehicle Code 11713.1(n)(2) (P01). -/
  exemptVehicleCodeCommunication : Bool := false
  deriving DecidableEq, Repr

/-- Whether the advertisement is unlawful under this section (P01). -/
-- "Except as to communications described in paragraph (2) of subdivision (n) of Section 11713.1 of
-- the Vehicle Code, it is unlawful for any person to use the terms "invoice," "dealer invoice,"
-- "wholesale price," or similar terms that refer to a dealer's cost for a motor vehicle in an
-- advertisement for the sale or lease of a vehicle, or advertise that the selling price of a
-- vehicle is above, below, or at either of the following: (a) The manufacturer's or distributor's
-- invoice or selling price to a dealer. (b) A dealer's cost."
-- Reading: the exemption covers the whole sentence; the cost terms must be in a vehicle sale or
-- lease ad; the price comparisons (a) and (b) are unlawful on their own, since they are by nature
-- about the selling price of a vehicle.
def adIsUnlawful (c : Case) : Bool :=
  !c.exemptVehicleCodeCommunication &&
  ((c.adForVehicleSaleOrLease && c.usesCostTerms) || c.comparesToInvoice || c.comparesToDealerCost)

#guard adIsUnlawful { adForVehicleSaleOrLease := true, usesCostTerms := true }
#guard !adIsUnlawful { adForVehicleSaleOrLease := true }
#guard !adIsUnlawful { usesCostTerms := true }
#guard adIsUnlawful { adForVehicleSaleOrLease := true, comparesToInvoice := true }
#guard adIsUnlawful { adForVehicleSaleOrLease := true, comparesToDealerCost := true }
#guard !adIsUnlawful { adForVehicleSaleOrLease := true, usesCostTerms := true, exemptVehicleCodeCommunication := true }
#guard !adIsUnlawful { adForVehicleSaleOrLease := true, comparesToInvoice := true, comparesToDealerCost := true, exemptVehicleCodeCommunication := true }
#guard !adIsUnlawful {}
#guard adIsUnlawful { comparesToDealerCost := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- vehicle ad using invoice terms (P01): cost terms in vehicle ad
#guard (adIsUnlawful {adForVehicleSaleOrLease := true, usesCostTerms := true} == true)

-- cost terms, exempt communication (P01): Vehicle Code exception
#guard (adIsUnlawful {adForVehicleSaleOrLease := true, usesCostTerms := true, exemptVehicleCodeCommunication := true} == false)

-- cost terms, not a sale/lease ad (P01): term ban limited to sale or lease ads
#guard (adIsUnlawful {adForVehicleSaleOrLease := false, usesCostTerms := true} == false)

-- price vs invoice (P01 P02): advertises price relative to invoice
#guard (adIsUnlawful {adForVehicleSaleOrLease := true, comparesToInvoice := true} == true)

-- price vs dealer cost (P01 P03): advertises price relative to dealer cost
#guard (adIsUnlawful {adForVehicleSaleOrLease := true, comparesToDealerCost := true} == true)

-- price vs invoice, exempt (P01 P02): exception covers whole sentence
#guard (adIsUnlawful {adForVehicleSaleOrLease := true, comparesToInvoice := true, exemptVehicleCodeCommunication := true} == false)

-- price vs dealer cost, exempt (P01 P03): exception
#guard (adIsUnlawful {adForVehicleSaleOrLease := true, comparesToDealerCost := true, exemptVehicleCodeCommunication := true} == false)

-- plain vehicle ad (P01): nothing prohibited
#guard (adIsUnlawful {adForVehicleSaleOrLease := true} == false)

-- nothing (P01): nothing prohibited
#guard (adIsUnlawful {} == false)

-- all violations (P01 P02 P03): prohibited
#guard (adIsUnlawful {adForVehicleSaleOrLease := true, usesCostTerms := true, comparesToInvoice := true, comparesToDealerCost := true} == true)

-- all violations, exempt (P01): exception
#guard (adIsUnlawful {adForVehicleSaleOrLease := true, usesCostTerms := true, comparesToInvoice := true, comparesToDealerCost := true, exemptVehicleCodeCommunication := true} == false)

-- exempt only (P01): nothing prohibited
#guard (adIsUnlawful {exemptVehicleCodeCommunication := true} == false)

end CaliforniaLaw.BPC.S17537_7
