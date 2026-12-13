/-!
# Business and Professions Code § 17537.5

Status: **passed**

## The law

Stats. 1998, Ch. 599, Sec. 14 (SB 597, 1997-98 session). In force from 1999-01-01.

**P01** (a) It is unlawful for any person soliciting a sale or order for energy conservation products or services, including over the Internet, to do any of the following:

**P02** (1) Make false claims of affiliation or association with an electrical or gas corporation or municipally owned and operated electrical or gas utility or its energy conservation programs.

**P03** (2) Falsely represent that the purchase of an energy conservation
service or the purchase or installation of an energy conservation product is required by law.

**P04** (3) Misrepresent the nature of the purchaser’s obligation for the purchase price of the energy conservation products or services.

**P05** (4) Misrepresent the tax consequences of purchasing energy conservation products or services.

**P06** (b) Any person, firm, corporation, partnership or association, and any employee or agent thereof who violates this section (1) in the course of solicitation of a sale or order at a residence; (2) by telephone; or (3) by any other method or at any other location, including over the Internet, shall be liable for the damages provided by subdivision (c) of Section 17500.3, in addition to all other penalties provided by law.
-/

/-!
## Choices made where the text is open

- P06: the damages amount under Section 17500.3(c) and other penalties are not modelled; the rule only says whether liability arises. The three settings (residence, phone, other) all lead to the same liability, so location is not tested.
- P01: the header has no separate field for "employee or agent"; the same Case is used for any such person.
-/

/-!
## Points a checker marked as unclear or missing

- the Case has no field for whether the actor is a person, firm, corporation, partnership, association, or an employee or agent of one. Under P06 all of them are liable, so no answer changes.
-/

namespace CaliforniaLaw.BPC.S17537_5

/-- One person's solicitation of a sale or order of energy conservation products or services (P01-P05). -/
structure Case where
  /-- The person is soliciting a sale or order for energy conservation products or services, in person, by phone, or over the Internet (P01). -/
  isSolicitingEnergyConservationSale : Bool := false
  /-- The person made a false claim of affiliation or association with an electrical or gas corporation, a municipally owned and operated electrical or gas utility, or its energy conservation programs (P02). -/
  falseAffiliationClaim : Bool := false
  /-- The person falsely represented that buying an energy conservation service, or buying or installing an energy conservation product, is required by law (P03). -/
  falseRequiredByLawClaim : Bool := false
  /-- The person misrepresented the nature of the purchaser's obligation for the purchase price (P04). -/
  misrepresentedPriceObligation : Bool := false
  /-- The person misrepresented the tax consequences of purchasing the products or services (P05). -/
  misrepresentedTaxConsequences : Bool := false
  deriving DecidableEq, Repr

/-- True when the person's conduct is unlawful under subdivision (a), so that the person (and any employee or agent who violates it) is liable for damages under Section 17500.3(c) under (b), whether at a residence, by phone, or elsewhere. Does NOT cover the amount of damages or other penalties. -/
/- "It is unlawful for any person soliciting a sale or order for energy conservation products or services
... to do any of the following" (1)-(4); (b) liability applies by any method or location, so location is irrelevant. -/
def violatesSection (c : Case) : Bool :=
  c.isSolicitingEnergyConservationSale &&
    (c.falseAffiliationClaim || c.falseRequiredByLawClaim ||
     c.misrepresentedPriceObligation || c.misrepresentedTaxConsequences)

#guard !violatesSection {}
#guard !violatesSection { falseAffiliationClaim := true }
#guard !violatesSection { isSolicitingEnergyConservationSale := true }
#guard violatesSection { isSolicitingEnergyConservationSale := true, falseAffiliationClaim := true }
#guard violatesSection { isSolicitingEnergyConservationSale := true, falseRequiredByLawClaim := true }
#guard violatesSection { isSolicitingEnergyConservationSale := true, misrepresentedPriceObligation := true }
#guard violatesSection { isSolicitingEnergyConservationSale := true, misrepresentedTaxConsequences := true }
#guard violatesSection { isSolicitingEnergyConservationSale := true, falseAffiliationClaim := true, misrepresentedTaxConsequences := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- soliciting, no misstatement (P01): no prohibited act
#guard (violatesSection {isSolicitingEnergyConservationSale := true} == false)

-- false affiliation (P01 P02 P06): (a)(1)
#guard (violatesSection {isSolicitingEnergyConservationSale := true, falseAffiliationClaim := true} == true)

-- required by law (P01 P03 P06): (a)(2)
#guard (violatesSection {isSolicitingEnergyConservationSale := true, falseRequiredByLawClaim := true} == true)

-- price obligation (P01 P04 P06): (a)(3)
#guard (violatesSection {isSolicitingEnergyConservationSale := true, misrepresentedPriceObligation := true} == true)

-- tax consequences (P01 P05 P06): (a)(4)
#guard (violatesSection {isSolicitingEnergyConservationSale := true, misrepresentedTaxConsequences := true} == true)

-- all four (P01 P02 P03 P04 P05): any one suffices
#guard (violatesSection {isSolicitingEnergyConservationSale := true, falseAffiliationClaim := true, falseRequiredByLawClaim := true, misrepresentedPriceObligation := true, misrepresentedTaxConsequences := true} == true)

-- two acts (P01 P03 P05): any of the following
#guard (violatesSection {isSolicitingEnergyConservationSale := true, falseRequiredByLawClaim := true, misrepresentedTaxConsequences := true} == true)

-- not soliciting, false affiliation (P01): applies only to a person soliciting a sale or order
#guard (violatesSection {falseAffiliationClaim := true} == false)

-- not soliciting, tax (P01): not soliciting
#guard (violatesSection {misrepresentedTaxConsequences := true} == false)

-- not soliciting, all acts (P01): not soliciting
#guard (violatesSection {falseAffiliationClaim := true, falseRequiredByLawClaim := true, misrepresentedPriceObligation := true, misrepresentedTaxConsequences := true} == false)

-- nothing (P01): no facts
#guard (violatesSection {} == false)

-- price and affiliation (P01 P02 P04): unlawful acts while soliciting
#guard (violatesSection {isSolicitingEnergyConservationSale := true, falseAffiliationClaim := true, misrepresentedPriceObligation := true} == true)

end CaliforniaLaw.BPC.S17537_5
