/-!
# Civil Code § 1749.8

Status: **passed**

## The law

Stats. 2024, Ch. 172, Sec. 3 (SB 1144, 2023-24 session). In force from 2025-07-01.

**P01** For purposes of this title:

**P02** (a) “Consumer product” means tangible personal property that is distributed in commerce and normally used for personal, family, or household purposes, including property intended to be attached to or installed in real property regardless of whether it is actually attached or installed.

**P03** (b) “High-volume third-party seller” means a third-party seller on an online marketplace who, in any continuous 12-month period during the previous 24 months, has entered into 200 or more discrete transactions utilizing the online marketplace for the sale of new or unused consumer products to buyers located in California resulting in the accumulation of an aggregate total of five thousand
dollars ($5,000) or more in gross revenues.

**P04** (c) “Online marketplace” means a consumer-directed, electronically accessed platform that includes features that allow for, facilitate, or enable a third-party seller to engage in the sale, purchase, payment, storage, shipment, or delivery of a consumer product in this state.

**P05** (d) “Third-party seller” means a person or entity, independent of an online marketplace, who sells, offers to sell, or contracts with an online marketplace to sell a consumer product in the state by utilizing an online marketplace.

**P06** (e) “Verify” means to confirm that information provided to an online marketplace pursuant to this title is accurate.

**P07** Methods of confirmation include the use of one or more methods that enable the online marketplace to reliably determine that the information and documents are
valid, correspond to the seller or an individual acting on the seller’s behalf, are not misappropriated, and are not falsified.

**P08** (f) This section shall become operative on July 1, 2025.
-/

/-!
## Choices made where the text is open

- "Continuous 12-month period during the previous 24 months": I treated the window as lying within the 24 months before `today` (both ends inclusive), and each 12-month window as running from the same day 12 months earlier (exclusive) up to a sale date (inclusive). Confirm the boundary days.
- I required the 200 transactions and the $5,000 to fall within the same 12-month window ("resulting in" the accumulation). Confirm.
- Sales made before the 2025-07-01 operative date still count; the operative date only gates the question date `today`. Confirm.
- Month arithmetic keeps the day of month (e.g. 31st); month-end cases are not specially handled.
- "Gross revenues" is taken as the sum of grossRevenueCents of the qualifying transactions only.
- P06 and P07 (verify) are not modelled because no duty uses them in this section.
- Whether the function must return false when `today` is before the operative date of 2025-07-01 (P08), or whether the definition still describes the seller's status; also whether sales before 2025-07-01 count toward the 24-month look-back.
- Exact boundaries of "the previous 24 months" and of a "continuous 12-month period" (whether a sale exactly 24 months or 12 months back, to the day, is inside).
- Whether the $5,000 gross revenue is counted only from the qualifying (California, new, consumer product) transactions or from all transactions in the period.
-/

/-!
## Points a checker marked as unclear or missing

- The edges of 'the previous 24 months' are unclear. The code includes both the day exactly 24 months back and today itself. A reading that leaves out one endpoint is also fair.
- The code applies the P08 operative date to the definition itself. Before 2025-07-01 it returns false. This is a fair reading.
- The definitions of consumer product, verify and methods of confirmation (P02, P06, P07) are not computed. They are folded into Bool fields or left out.
-/

namespace CaliforniaLaw.CIV.S1749_8

/-- A calendar date. -/
structure CalDate where
  /-- Year, e.g. 2025. -/
  year : Nat := 2025
  /-- Month, 1 to 12. -/
  month : Nat := 1
  /-- Day of month, 1 to 31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- One sale by the seller through the online marketplace. -/
structure Sale where
  /-- Date of the transaction (P03). -/
  date : CalDate := {}
  /-- Gross revenue from this transaction, in cents (P03). -/
  grossRevenueCents : Nat := 0
  /-- The item is tangible personal property distributed in commerce and normally used for personal, family, or household purposes, including property meant to be attached to or installed in real property (P02). -/
  isConsumerProduct : Bool := false
  /-- The item sold was new or unused (P03). -/
  isNewOrUnused : Bool := false
  /-- The buyer was located in California (P03). -/
  buyerInCalifornia : Bool := false
  /-- The transaction used the online marketplace (P03). -/
  usedMarketplace : Bool := false
  deriving DecidableEq, Repr

/-- Facts about one seller and one marketplace (CIV 1749.8). -/
structure Case where
  /-- The date on which the question is asked; "the previous 24 months" ends on this date (P03, P08). The section is operative only from 2025-07-01. -/
  today : CalDate := {}
  /-- The platform is consumer-directed and electronically accessed (P04). -/
  platformConsumerDirectedElectronic : Bool := false
  /-- The platform has features that allow for, facilitate, or enable a third-party seller to sell, purchase, pay for, store, ship, or deliver a consumer product in California (P04). -/
  platformEnablesSalesInState : Bool := false
  /-- The seller is a person or entity independent of the online marketplace (P05). -/
  sellerIndependentOfMarketplace : Bool := false
  /-- The seller sells, offers to sell, or contracts with the marketplace to sell a consumer product in California by using the marketplace (P05). -/
  sellerSellsInStateViaMarketplace : Bool := false
  /-- All the seller's transactions on the marketplace during the previous 24 months and earlier (P03). -/
  sales : List Sale := []
  deriving DecidableEq, Repr

/- Helper: a sortable key for a date (year, month, day compare lexicographically). -/
def dateKey (d : CalDate) : Nat := d.year * 10000 + d.month * 100 + d.day

/- Helper: the key of the same day-of-month, n months earlier. -/
def monthsBackKey (d : CalDate) (n : Nat) : Nat :=
  let t := d.year * 12 + (d.month - 1) - n
  (t / 12) * 10000 + (t % 12 + 1) * 100 + d.day

/- (a) "'Consumer product' means tangible personal property that is distributed in commerce and
   normally used for personal, family, or household purposes, including property intended to be
   attached to or installed in real property regardless of whether it is actually attached or
   installed." (b) "... sale of new or unused consumer products to buyers located in California"
   "... entered into ... discrete transactions utilizing the online marketplace".
   A qualifying sale: consumer product, new or unused, California buyer, via the marketplace. -/
def isQualifyingSale (s : Sale) : Bool :=
  s.isConsumerProduct && s.isNewOrUnused && s.buyerInCalifornia && s.usedMarketplace

/- (c) "'Online marketplace' means a consumer-directed, electronically accessed platform that
   includes features that allow for, facilitate, or enable a third-party seller to engage in the
   sale, purchase, payment, storage, shipment, or delivery of a consumer product in this state."
   (d) "'Third-party seller' means a person or entity, independent of an online marketplace, who
   sells, offers to sell, or contracts with an online marketplace to sell a consumer product in
   the state by utilizing an online marketplace." -/
def isThirdPartySellerOnMarketplace (c : Case) : Bool :=
  c.platformConsumerDirectedElectronic && c.platformEnablesSalesInState
    && c.sellerIndependentOfMarketplace && c.sellerSellsInStateViaMarketplace

/- (f) "This section shall become operative on July 1, 2025." -/
def sectionOperative (c : Case) : Bool := decide (dateKey c.today ≥ 20250701)

/- (b) "in any continuous 12-month period during the previous 24 months". Qualifying sales dated
   from exactly 24 months before today up to today (inclusive both ends). -/
def salesInLookback (c : Case) : List Sale :=
  c.sales.filter (fun s =>
    isQualifyingSale s
    && decide (dateKey s.date ≥ monthsBackKey c.today 24)
    && decide (dateKey s.date ≤ dateKey c.today))

/- A 12-month window ending on the date of sale `e` (after the day 12 months before, up to and
   including that day): 200 or more transactions and 5,000 dollars (500000 cents) or more in
   gross revenue within the same window. Some best window ends on a sale date. -/
def windowMeetsThresholds (ws : List Sale) (e : Sale) : Bool :=
  let inWin := ws.filter (fun s =>
    decide (dateKey s.date > monthsBackKey e.date 12) && decide (dateKey s.date ≤ dateKey e.date))
  decide (inWin.length ≥ 200)
    && decide ((inWin.foldl (fun a s => a + s.grossRevenueCents) 0) ≥ 500000)

/-- True if the seller is a "high-volume third-party seller" as of `today` (P03): a third-party seller (P05) on an online marketplace (P04) who in some continuous 12-month period within the previous 24 months made 200 or more qualifying transactions (consumer product, new or unused, buyer in California, via the marketplace) totalling gross revenue of 500000 cents or more. Does NOT cover what duties the title then imposes. -/
/- (b) "'High-volume third-party seller' means a third-party seller on an online marketplace who,
   in any continuous 12-month period during the previous 24 months, has entered into 200 or more
   discrete transactions ... resulting in the accumulation of an aggregate total of five thousand
   dollars ($5,000) or more in gross revenues." -/
def isHighVolumeThirdPartySeller (c : Case) : Bool :=
  sectionOperative c && isThirdPartySellerOnMarketplace c
    && (salesInLookback c).any (fun e => windowMeetsThresholds (salesInLookback c) e)

def mkSale (y m d rev : Nat) : Sale :=
  { date := { year := y, month := m, day := d }, grossRevenueCents := rev,
    isConsumerProduct := true, isNewOrUnused := true, buyerInCalifornia := true,
    usedMarketplace := true }

def mkCase (y m d : Nat) (ss : List Sale) : Case :=
  { today := { year := y, month := m, day := d },
    platformConsumerDirectedElectronic := true, platformEnablesSalesInState := true,
    sellerIndependentOfMarketplace := true, sellerSellsInStateViaMarketplace := true,
    sales := ss }

-- exactly 200 sales and exactly 500000 cents
#guard isHighVolumeThirdPartySeller (mkCase 2026 1 1 (List.replicate 200 (mkSale 2025 12 1 2500))) == true
-- 199 sales (revenue enough)
#guard isHighVolumeThirdPartySeller (mkCase 2026 1 1 (List.replicate 199 (mkSale 2025 12 1 2600))) == false
-- 200 sales, revenue 499800 (one cent per sale short of 2500)
#guard isHighVolumeThirdPartySeller (mkCase 2026 1 1 (List.replicate 200 (mkSale 2025 12 1 2499))) == false
-- before the operative date
#guard isHighVolumeThirdPartySeller (mkCase 2025 6 30 (List.replicate 200 (mkSale 2025 5 1 2500))) == false
-- on the operative date
#guard isHighVolumeThirdPartySeller (mkCase 2025 7 1 (List.replicate 200 (mkSale 2025 5 1 2500))) == true
-- sale exactly 24 months before today is in the lookback; one day earlier is not
#guard isHighVolumeThirdPartySeller (mkCase 2027 1 15 (List.replicate 200 (mkSale 2025 1 15 2500))) == true
#guard isHighVolumeThirdPartySeller (mkCase 2027 1 15 (List.replicate 200 (mkSale 2025 1 14 2500))) == false
-- two halves more than 12 months apart do not combine; just under 12 months apart they do
#guard isHighVolumeThirdPartySeller (mkCase 2026 12 1
  (List.replicate 100 (mkSale 2025 8 1 5000) ++ List.replicate 100 (mkSale 2026 8 1 5000))) == false
#guard isHighVolumeThirdPartySeller (mkCase 2026 12 1
  (List.replicate 100 (mkSale 2025 8 1 5000) ++ List.replicate 100 (mkSale 2026 7 31 5000))) == true
-- a buyer outside California does not count
#guard isHighVolumeThirdPartySeller (mkCase 2026 1 1
  (List.replicate 200 { mkSale 2025 12 1 2500 with buyerInCalifornia := false })) == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 200 sales totalling exactly $5,000 (P03 P04 P05): 200 x 2500 = 500000 cents: 200 or more transactions and $5,000 or more
#guard (isHighVolumeThirdPartySeller { today := ⟨2026, 12, 13⟩, platformConsumerDirectedElectronic := true, platformEnablesSalesInState := true, sellerIndependentOfMarketplace := true, sellerSellsInStateViaMarketplace := true, sales := List.replicate 200 ({ date := ⟨2026, 6, 1⟩, grossRevenueCents := 2500, isConsumerProduct := true, isNewOrUnused := true, buyerInCalifornia := true, usedMarketplace := true } : Sale) } == true)

-- 199 sales over $5,000 (P03): 199 transactions is under 200 even though 199 x 2600 = 517400 cents
#guard (isHighVolumeThirdPartySeller { today := ⟨2026, 12, 13⟩, platformConsumerDirectedElectronic := true, platformEnablesSalesInState := true, sellerIndependentOfMarketplace := true, sellerSellsInStateViaMarketplace := true, sales := List.replicate 199 ({ date := ⟨2026, 6, 1⟩, grossRevenueCents := 2600, isConsumerProduct := true, isNewOrUnused := true, buyerInCalifornia := true, usedMarketplace := true } : Sale) } == false)

-- 201 sales over $5,000 (P03): 201 transactions, 502500 cents
#guard (isHighVolumeThirdPartySeller { today := ⟨2026, 12, 13⟩, platformConsumerDirectedElectronic := true, platformEnablesSalesInState := true, sellerIndependentOfMarketplace := true, sellerSellsInStateViaMarketplace := true, sales := List.replicate 201 ({ date := ⟨2026, 6, 1⟩, grossRevenueCents := 2500, isConsumerProduct := true, isNewOrUnused := true, buyerInCalifornia := true, usedMarketplace := true } : Sale) } == true)

-- 200 sales totalling $4,998 (P03): 200 x 2499 = 499800 cents, under 500000
#guard (isHighVolumeThirdPartySeller { today := ⟨2026, 12, 13⟩, platformConsumerDirectedElectronic := true, platformEnablesSalesInState := true, sellerIndependentOfMarketplace := true, sellerSellsInStateViaMarketplace := true, sales := List.replicate 200 ({ date := ⟨2026, 6, 1⟩, grossRevenueCents := 2499, isConsumerProduct := true, isNewOrUnused := true, buyerInCalifornia := true, usedMarketplace := true } : Sale) } == false)

-- 201 sales totalling $5,022.99 (P03): 201 x 2499 = 502299 cents, over 500000
#guard (isHighVolumeThirdPartySeller { today := ⟨2026, 12, 13⟩, platformConsumerDirectedElectronic := true, platformEnablesSalesInState := true, sellerIndependentOfMarketplace := true, sellerSellsInStateViaMarketplace := true, sales := List.replicate 201 ({ date := ⟨2026, 6, 1⟩, grossRevenueCents := 2499, isConsumerProduct := true, isNewOrUnused := true, buyerInCalifornia := true, usedMarketplace := true } : Sale) } == true)

-- two batches five months apart (P03): both batches fit in one 12-month period within the previous 24 months: 200 transactions, 500000 cents
#guard (isHighVolumeThirdPartySeller { today := ⟨2026, 12, 13⟩, platformConsumerDirectedElectronic := true, platformEnablesSalesInState := true, sellerIndependentOfMarketplace := true, sellerSellsInStateViaMarketplace := true, sales := List.replicate 100 ({ date := ⟨2026, 1, 10⟩, grossRevenueCents := 2500, isConsumerProduct := true, isNewOrUnused := true, buyerInCalifornia := true, usedMarketplace := true } : Sale) ++ List.replicate 100 ({ date := ⟨2026, 6, 10⟩, grossRevenueCents := 2500, isConsumerProduct := true, isNewOrUnused := true, buyerInCalifornia := true, usedMarketplace := true } : Sale) } == true)

-- two batches seventeen months apart (P03): no continuous 12-month period contains both batches; each period has at most 100 transactions
#guard (isHighVolumeThirdPartySeller { today := ⟨2026, 12, 13⟩, platformConsumerDirectedElectronic := true, platformEnablesSalesInState := true, sellerIndependentOfMarketplace := true, sellerSellsInStateViaMarketplace := true, sales := List.replicate 100 ({ date := ⟨2025, 1, 10⟩, grossRevenueCents := 2500, isConsumerProduct := true, isNewOrUnused := true, buyerInCalifornia := true, usedMarketplace := true } : Sale) ++ List.replicate 100 ({ date := ⟨2026, 6, 10⟩, grossRevenueCents := 2500, isConsumerProduct := true, isNewOrUnused := true, buyerInCalifornia := true, usedMarketplace := true } : Sale) } == false)

-- all sales older than 24 months (P03): sales 30 months ago are outside the previous 24 months
#guard (isHighVolumeThirdPartySeller { today := ⟨2026, 12, 13⟩, platformConsumerDirectedElectronic := true, platformEnablesSalesInState := true, sellerIndependentOfMarketplace := true, sellerSellsInStateViaMarketplace := true, sales := List.replicate 300 ({ date := ⟨2024, 6, 1⟩, grossRevenueCents := 2500, isConsumerProduct := true, isNewOrUnused := true, buyerInCalifornia := true, usedMarketplace := true } : Sale) } == false)

-- buyers outside California (P03): only sales to buyers located in California count
#guard (isHighVolumeThirdPartySeller { today := ⟨2026, 12, 13⟩, platformConsumerDirectedElectronic := true, platformEnablesSalesInState := true, sellerIndependentOfMarketplace := true, sellerSellsInStateViaMarketplace := true, sales := List.replicate 200 ({ date := ⟨2026, 6, 1⟩, grossRevenueCents := 2500, isConsumerProduct := true, isNewOrUnused := true, buyerInCalifornia := false, usedMarketplace := true } : Sale) } == false)

-- used goods (P03): only sales of new or unused products count
#guard (isHighVolumeThirdPartySeller { today := ⟨2026, 12, 13⟩, platformConsumerDirectedElectronic := true, platformEnablesSalesInState := true, sellerIndependentOfMarketplace := true, sellerSellsInStateViaMarketplace := true, sales := List.replicate 200 ({ date := ⟨2026, 6, 1⟩, grossRevenueCents := 2500, isConsumerProduct := true, isNewOrUnused := false, buyerInCalifornia := true, usedMarketplace := true } : Sale) } == false)

-- not consumer products (P02 P03): only sales of consumer products count
#guard (isHighVolumeThirdPartySeller { today := ⟨2026, 12, 13⟩, platformConsumerDirectedElectronic := true, platformEnablesSalesInState := true, sellerIndependentOfMarketplace := true, sellerSellsInStateViaMarketplace := true, sales := List.replicate 200 ({ date := ⟨2026, 6, 1⟩, grossRevenueCents := 2500, isConsumerProduct := false, isNewOrUnused := true, buyerInCalifornia := true, usedMarketplace := true } : Sale) } == false)

-- transactions not through the marketplace (P03): transactions must utilize the online marketplace
#guard (isHighVolumeThirdPartySeller { today := ⟨2026, 12, 13⟩, platformConsumerDirectedElectronic := true, platformEnablesSalesInState := true, sellerIndependentOfMarketplace := true, sellerSellsInStateViaMarketplace := true, sales := List.replicate 200 ({ date := ⟨2026, 6, 1⟩, grossRevenueCents := 2500, isConsumerProduct := true, isNewOrUnused := true, buyerInCalifornia := true, usedMarketplace := false } : Sale) } == false)

-- 199 qualifying plus one non-California sale (P03): only 199 qualifying transactions
#guard (isHighVolumeThirdPartySeller { today := ⟨2026, 12, 13⟩, platformConsumerDirectedElectronic := true, platformEnablesSalesInState := true, sellerIndependentOfMarketplace := true, sellerSellsInStateViaMarketplace := true, sales := List.replicate 199 ({ date := ⟨2026, 6, 1⟩, grossRevenueCents := 3000, isConsumerProduct := true, isNewOrUnused := true, buyerInCalifornia := true, usedMarketplace := true } : Sale) ++ [({ date := ⟨2026, 6, 1⟩, grossRevenueCents := 3000, isConsumerProduct := true, isNewOrUnused := true, buyerInCalifornia := false, usedMarketplace := true } : Sale)] } == false)

-- seller not independent of marketplace (P05): not a third-party seller
#guard (isHighVolumeThirdPartySeller { today := ⟨2026, 12, 13⟩, platformConsumerDirectedElectronic := true, platformEnablesSalesInState := true, sellerIndependentOfMarketplace := false, sellerSellsInStateViaMarketplace := true, sales := List.replicate 200 ({ date := ⟨2026, 6, 1⟩, grossRevenueCents := 2500, isConsumerProduct := true, isNewOrUnused := true, buyerInCalifornia := true, usedMarketplace := true } : Sale) } == false)

-- seller does not sell in state via marketplace (P05): not a third-party seller
#guard (isHighVolumeThirdPartySeller { today := ⟨2026, 12, 13⟩, platformConsumerDirectedElectronic := true, platformEnablesSalesInState := true, sellerIndependentOfMarketplace := true, sellerSellsInStateViaMarketplace := false, sales := List.replicate 200 ({ date := ⟨2026, 6, 1⟩, grossRevenueCents := 2500, isConsumerProduct := true, isNewOrUnused := true, buyerInCalifornia := true, usedMarketplace := true } : Sale) } == false)

-- platform not consumer-directed electronic (P04): not an online marketplace
#guard (isHighVolumeThirdPartySeller { today := ⟨2026, 12, 13⟩, platformConsumerDirectedElectronic := false, platformEnablesSalesInState := true, sellerIndependentOfMarketplace := true, sellerSellsInStateViaMarketplace := true, sales := List.replicate 200 ({ date := ⟨2026, 6, 1⟩, grossRevenueCents := 2500, isConsumerProduct := true, isNewOrUnused := true, buyerInCalifornia := true, usedMarketplace := true } : Sale) } == false)

-- platform lacks seller features (P04): not an online marketplace
#guard (isHighVolumeThirdPartySeller { today := ⟨2026, 12, 13⟩, platformConsumerDirectedElectronic := true, platformEnablesSalesInState := false, sellerIndependentOfMarketplace := true, sellerSellsInStateViaMarketplace := true, sales := List.replicate 200 ({ date := ⟨2026, 6, 1⟩, grossRevenueCents := 2500, isConsumerProduct := true, isNewOrUnused := true, buyerInCalifornia := true, usedMarketplace := true } : Sale) } == false)

-- no sales (P03): zero transactions
#guard (isHighVolumeThirdPartySeller { today := ⟨2026, 12, 13⟩, platformConsumerDirectedElectronic := true, platformEnablesSalesInState := true, sellerIndependentOfMarketplace := true, sellerSellsInStateViaMarketplace := true } == false)

end CaliforniaLaw.CIV.S1749_8
