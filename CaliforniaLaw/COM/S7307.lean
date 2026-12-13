/-!
# Commercial Code § 7307

Status: **passed**

## The law

Stats. 2006, Ch. 254, Sec. 49 (SB 1481, 2005-06 session). In force from 2007-01-01.

**P01** (a) A carrier has a lien on the goods covered by a bill of lading or on the proceeds thereof in its possession for charges after the date of the carrier’s receipt of the goods for storage or transportation, including demurrage and terminal charges, and for expenses necessary for preservation of the goods incident to their transportation or reasonably incurred in their sale pursuant to law.

**P02** However, against a purchaser for value of a negotiable bill of lading, a carrier’s lien is limited to charges stated in the bill or the applicable tariffs or, if no charges are stated, a reasonable charge.

**P03** (b) A lien for charges and expenses under subdivision (a) on goods that the carrier was required by law to receive for transportation is effective against the consignor or any person entitled to the goods unless
the carrier had notice that the consignor lacked authority to subject the goods to those charges and expenses.

**P04** Any other lien under subdivision (a) is effective against the consignor and any person that permitted the bailor to have control or possession of the goods unless the carrier had notice that the bailor lacked authority.

**P05** (c) A carrier loses its lien on any goods that it voluntarily delivers or unjustifiably refuses to deliver.
-/

/-!
## Choices made where the text is open

- P03/P04: a person entitled to the goods is treated as covered only when the carrier was required to receive the goods; a permitter of the bailor only when it was not. Is a permitter also a "person entitled" in the required case, or a person entitled covered in the other case? Modelled as no.
- P03/P04: is "notice that the consignor lacked authority" (P03) the same as "notice that the bailor lacked authority" (P04)? Modelled as one fact.
- P02: against a negotiable-bill purchaser, are preservation/sale expenses excluded? Modelled as excluded, following the header.
- P02: negotiable purchaser is treated as bound by the lien (limited in amount) regardless of notice; the text gives no notice exception for them.
- Whether the lien is "effective" against a purchaser for value of a negotiable bill (P02 only limits its amount; P03-P04 do not list that party).
- Required-to-receive carrier asserting the lien against a person who permitted the bailor control (not "consignor or any person entitled" unless also entitled).
- Negotiable purchaser where stated charges exceed actual charges, or stated as zero: whether the limit is the stated amount or the lesser of stated and actual.
-/

/-!
## Points a checker marked as unclear or missing

- in P01, 'in its possession' may modify only 'proceeds' or both goods and proceeds. The code requires possession for any lien. Given P05 (the lien is lost by voluntary delivery), that is a fair reading.
- under P04 (carrier not required to receive), a negotiable purchaser who did not permit the bailor to have control or possession is outside P04's list. The code still says the lien is effective against them. The Party type cannot say whether the purchaser was also a permitter, so this is not listed as a counterexample.
- If the carrier was not required by law to receive the goods (P04), the lien is listed as effective only against the consignor and persons who permitted the bailor control. The code still treats it as effective against a purchaser for value of a negotiable bill (unless there was notice), while a generic personEntitled gets false. P02 presupposes a lien that can run against such a purchaser, so the code's choice is defensible.
- The Party enum treats permitterOfBailor and personEntitled as disjoint. When the carrier was required to receive the goods (P03), a permitter who is also a person entitled to the goods would be covered. The code returns false for permitterOfBailor in that case.
- Against a negotiable-bill purchaser, the code caps the lien at min(charges, stated or reasonable charge) and drops expenses. 'Limited to charges stated' supports excluding unstated expenses, but a reading of min(charges+expenses, stated) is also possible.
- One flag, carrierHadNoticeOfNoAuthority, stands for notice about the consignor (P03) and notice about the bailor (P04). Where consignor and bailor differ, those can diverge.
- Whether the charges arose after receipt (P01) is not a separate fact. chargesCents is assumed to include only post-receipt charges.
-/

namespace CaliforniaLaw.COM.S7307

/-- Against whom the lien is asserted (P02-P04). -/
inductive Party where
  /-- The consignor. -/
  | consignor
  /-- A person entitled to the goods (other than a negotiable-bill purchaser). -/
  | personEntitled
  /-- A person that permitted the bailor to have control or possession of the goods. -/
  | permitterOfBailor
  /-- A purchaser for value of a negotiable bill of lading. -/
  | negotiablePurchaser
  deriving DecidableEq, Repr

/-- Facts about a carrier's lien. -/
structure Case where
  /-- P01: the goods are covered by a bill of lading. -/
  coveredByBillOfLading : Bool := true
  /-- P01: the carrier has possession of the goods or their proceeds. -/
  carrierInPossession : Bool := true
  /-- P01: charges after the carrier received the goods for storage or transportation, including demurrage and terminal charges, in cents. -/
  chargesCents : Nat := 0
  /-- P01: expenses necessary to preserve the goods or reasonably incurred in a lawful sale, in cents. -/
  expensesCents : Nat := 0
  /-- P02: charges stated in the bill or applicable tariffs, in cents; none if no charges are stated. -/
  statedChargesCents : Option Nat := none
  /-- P02: a reasonable charge, in cents (used if no charges are stated). -/
  reasonableChargeCents : Nat := 0
  /-- P03: the carrier was required by law to receive the goods for transportation. -/
  requiredToReceive : Bool := false
  /-- P03-P04: the carrier had notice that the consignor (or bailor) lacked authority to subject the goods to the charges. -/
  carrierHadNoticeOfNoAuthority : Bool := false
  /-- P05: the carrier voluntarily delivered the goods. -/
  voluntarilyDelivered : Bool := false
  /-- P05: the carrier unjustifiably refused to deliver the goods. -/
  unjustifiablyRefused : Bool := false
  /-- P02-P04: the party against whom the lien is asserted. -/
  against : Party := .consignor
  deriving DecidableEq, Repr

/-- Whether the carrier has (still has) a lien: it has the goods or proceeds and has not lost it by voluntary delivery or unjustified refusal (P01, P05). -/
/- "A carrier has a lien on the goods covered by a bill of lading or on the proceeds thereof in its possession ..."
   "A carrier loses its lien on any goods that it voluntarily delivers or unjustifiably refuses to deliver." -/
def hasLien (c : Case) : Bool :=
  c.coveredByBillOfLading && c.carrierInPossession && !c.voluntarilyDelivered && !c.unjustifiablyRefused

/-- Whether an existing lien is effective against the party in `against` (P03-P04); a purchaser of a negotiable bill is covered by P02's limit. Not about amount. -/
/- "(b) A lien ... on goods that the carrier was required by law to receive for transportation is effective against the consignor or any person entitled to the goods unless the carrier had notice that the consignor lacked authority ... Any other lien under subdivision (a) is effective against the consignor and any person that permitted the bailor to have control or possession of the goods unless the carrier had notice that the bailor lacked authority."
   Plainest reading: each class lists its parties; a party not listed for that class is not covered (personEntitled when not required; permitterOfBailor when required).
   A negotiable-bill purchaser is a person entitled to the goods: P02 only limits the amount (see lienAmountCents) and does not
   remove the notice exception. When the carrier was required to receive the goods, P03 applies as for a person entitled.
   Otherwise (P04 does not list the purchaser, but P02 presupposes a lien against it) I apply the notice exception only. -/
def lienEffectiveAgainstParty (c : Case) : Bool :=
  match c.against with
  | Party.negotiablePurchaser => !c.carrierHadNoticeOfNoAuthority
  | Party.consignor => !c.carrierHadNoticeOfNoAuthority
  | Party.personEntitled => c.requiredToReceive && !c.carrierHadNoticeOfNoAuthority
  | Party.permitterOfBailor => !c.requiredToReceive && !c.carrierHadNoticeOfNoAuthority

/-- The most the lien can secure against that party, in cents: charges plus expenses, except against a negotiable-bill purchaser,
where it is stated charges, or a reasonable charge if none are stated (P02). Ignores whether the lien exists. -/
/- "However, against a purchaser for value of a negotiable bill of lading, a carrier's lien is limited to charges stated in the bill or the applicable tariffs or, if no charges are stated, a reasonable charge."
   "Limited to" is a ceiling: the lien secures the charges actually incurred (P01), but never more than the stated
   charges (or the reasonable charge if none are stated). Expenses are not "charges", so they are not added. -/
def lienAmountCents (c : Case) : Nat :=
  match c.against with
  | Party.negotiablePurchaser => Nat.min c.chargesCents (c.statedChargesCents.getD c.reasonableChargeCents)
  | _ => c.chargesCents + c.expensesCents

#guard hasLien { } == true
#guard hasLien { voluntarilyDelivered := true } == false
#guard hasLien { unjustifiablyRefused := true } == false
#guard hasLien { carrierInPossession := false } == false
#guard hasLien { coveredByBillOfLading := false } == false
#guard lienEffectiveAgainstParty { requiredToReceive := true } == true
#guard lienEffectiveAgainstParty { requiredToReceive := true, carrierHadNoticeOfNoAuthority := true } == false
#guard lienEffectiveAgainstParty { } == true
#guard lienEffectiveAgainstParty { carrierHadNoticeOfNoAuthority := true } == false
#guard lienEffectiveAgainstParty { against := Party.personEntitled } == false
#guard lienEffectiveAgainstParty { against := Party.personEntitled, requiredToReceive := true } == true
#guard lienEffectiveAgainstParty { against := Party.permitterOfBailor } == true
#guard lienEffectiveAgainstParty { against := Party.permitterOfBailor, requiredToReceive := true } == false
#guard lienEffectiveAgainstParty { against := Party.negotiablePurchaser, requiredToReceive := true, carrierHadNoticeOfNoAuthority := true } == false
#guard lienEffectiveAgainstParty { against := Party.negotiablePurchaser, requiredToReceive := true } == true
#guard lienEffectiveAgainstParty { against := Party.negotiablePurchaser } == true
#guard lienAmountCents { chargesCents := 100, expensesCents := 50 } == 150
#guard lienAmountCents { chargesCents := 100, expensesCents := 50, against := Party.negotiablePurchaser, statedChargesCents := some 80, reasonableChargeCents := 70 } == 80
#guard lienAmountCents { chargesCents := 100, expensesCents := 50, against := Party.negotiablePurchaser, reasonableChargeCents := 70 } == 70
#guard lienAmountCents { chargesCents := 100, against := Party.negotiablePurchaser, statedChargesCents := some 0, reasonableChargeCents := 70 } == 0
#guard lienAmountCents { against := Party.negotiablePurchaser, chargesCents := 50, expensesCents := 0, statedChargesCents := some 80 } == 50
#guard lienAmountCents { against := Party.negotiablePurchaser, chargesCents := 80, statedChargesCents := some 80 } == 80
#guard lienAmountCents { against := Party.negotiablePurchaser, chargesCents := 90, statedChargesCents := some 80 } == 80

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- lien in possession (P01): carrier has goods covered by bill
#guard (hasLien {} == true)

-- no possession (P01): lien on goods or proceeds in its possession
#guard (hasLien {carrierInPossession := false} == false)

-- voluntarily delivered (P05): lost by voluntary delivery
#guard (hasLien {voluntarilyDelivered := true} == false)

-- unjustifiably refused (P05): lost by unjustified refusal
#guard (hasLien {unjustifiablyRefused := true} == false)

-- not covered by bill of lading (P01): lien is on goods covered by a bill of lading
#guard (hasLien {coveredByBillOfLading := false} == false)

-- required carrier vs consignor (P03): effective against consignor
#guard (lienEffectiveAgainstParty {requiredToReceive := true, against := Party.consignor} == true)

-- required carrier vs person entitled (P03): effective against any person entitled
#guard (lienEffectiveAgainstParty {requiredToReceive := true, against := Party.personEntitled} == true)

-- required carrier with notice (P03): notice consignor lacked authority
#guard (lienEffectiveAgainstParty {requiredToReceive := true, carrierHadNoticeOfNoAuthority := true, against := Party.personEntitled} == false)

-- other lien vs consignor (P04): effective against consignor
#guard (lienEffectiveAgainstParty {against := Party.consignor} == true)

-- other lien vs permitter (P04): effective against person that permitted bailor control
#guard (lienEffectiveAgainstParty {against := Party.permitterOfBailor} == true)

-- other lien vs person entitled (P04): not listed in P04
#guard (lienEffectiveAgainstParty {against := Party.personEntitled} == false)

-- other lien with notice (P04): notice bailor lacked authority
#guard (lienEffectiveAgainstParty {carrierHadNoticeOfNoAuthority := true, against := Party.permitterOfBailor} == false)

-- amount vs consignor (P01): 1000 + 200
#guard (lienAmountCents {chargesCents := 1000, expensesCents := 200} == 1200)

-- amount vs person entitled (P01): 1000 + 250
#guard (lienAmountCents {chargesCents := 1000, expensesCents := 250, against := Party.personEntitled} == 1250)

-- negotiable purchaser, stated charges (P02): limited to stated charges
#guard (lienAmountCents {chargesCents := 1000, expensesCents := 200, statedChargesCents := some 800, reasonableChargeCents := 900, against := Party.negotiablePurchaser} == 800)

-- negotiable purchaser, none stated (P02): reasonable charge if none stated
#guard (lienAmountCents {chargesCents := 1000, expensesCents := 200, statedChargesCents := none, reasonableChargeCents := 900, against := Party.negotiablePurchaser} == 900)

-- audit 1 case 0 (whole section): "Limited to" sets a ceiling on a lien that under (a) secures only the charges actually incurred. So the stated 80 caps the lien but cannot raise it above the 50 of actual charges, and the lien secures 50.
#guard (lienAmountCents { against := .negotiablePurchaser, chargesCents := 50, expensesCents := 0, statedChargesCents := some 80 } == 50)

-- audit 1 case 1 (whole section): A purchaser for value of a negotiable bill is a person entitled to the goods. P02 only limits the amount of the lien and does not remove P03's notice exception. Because the carrier had notice here, the lien is not effective.
#guard (lienEffectiveAgainstParty { against := .negotiablePurchaser, requiredToReceive := true, carrierHadNoticeOfNoAuthority := true } == false)

end CaliforniaLaw.COM.S7307
