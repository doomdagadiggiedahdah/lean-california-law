/-!
# Civil Code § 1784.42

Status: **passed**

## The law

Stats. 2025, Ch. 354, Sec. 1 (SB 766, 2025-26 session). In force from 2026-10-01.

**P01** It is a violation of this title for any dealer, in connection with the sale or financing of vehicles, to charge for any of the following.

**P02** (a) A dealer may not charge for an add-on product or service if the vehicle purchaser or lessee would not benefit from the add-on product or service, including, as applicable, any of the following:

**P03** (1) Nitrogen-filled tire-related products or services that contain less than 95-percent nitrogen purity.

**P04** (2) Products or services that do not provide coverage for the vehicle, the consumer, or the transaction.

**P05** (3) A GAP agreement that is not in compliance with Section 2982, 2982.2, or 2982.12.

**P06** (4) A service contract if the service contract is void due to preexisting conditions, including prior damage from a crash or flood or preexisting mechanical conditions.

**P07** (5) Oil changes for electric vehicles.

**P08** (6) Catalytic converter markings for a vehicle that does not have a catalytic converter.

**P09** (7) Surface protection product that renders the manufacturer’s warranty for the paint job void.

**P10** (b) A dealer shall pay the person or entity who is supposed to provide
the benefit of the add-on within 10 days of the date when the car buyer or lessee signs the purchase or lease, unless the dealer has an agreement with the person or entity that provides for payment at a later date and the buyer’s or lessee’s coverage is not impacted by the later payment.

**P11** (c) This section does not prohibit a dealer from charging for an add-on product or service, such as a service contract, if the add-on product or service is selected by, and would benefit, the vehicle purchaser or lessee, even if the vehicle purchaser or lessee ultimately does not choose to use the add-on product or service, and even if the vehicle purchaser or lessee does not use the add-on product or service because a coverage event does not occur.
-/

/-!
## Choices made where the text is open

- "Within 10 days" is read as calendar days, counted from the signing date; paid on day 10 is in time, day 11 is late.
- The intro (P01) says it is a violation "to charge for any of the following", but (a) is phrased as "would not benefit ... including, as applicable". I read the seven listed items as examples of "no benefit", plus a catch-all (otherwiseNoBenefit).
- The "no coverage" item (a)(2) is applied only to the genericCoverage kind, as the header describes it; other kinds use their own tests.
- A charge selected by, and beneficial to, the buyer is protected by (c) even if a listed defect is flagged; I let (c) win.
- "Less than 95-percent nitrogen purity" is read as purity below 95, so exactly 95 is allowed.
- Payment (b): the exemption needs both a later-payment agreement and no coverage impact. The header does not say whether the payment due date for an unpaid item can be later than 10 days under the agreement.
- The section's start date is 2026-10-01, taken from the header and the signing date.
- An add-on that hits a listed no-benefit condition but is also marked selected-by-buyer-and-beneficial (contradictory facts): which flag controls.
- A listed field set on a non-matching kind (e.g. providesCoverage false on a GAP agreement, which P04 could cover since it reads "products or services"): whether it makes the charge improper.
- Whether (b) applies to payments for add-ons that are themselves improper under (a).
-/

/-!
## Points a checker marked as unclear or missing

- selectedByBuyerAndBenefits := true together with a listed no-benefit condition is a contradictory input. The code lets P11 win. Under the words, P11 cannot protect an add-on that does not benefit the buyer.
- P10's 'within 10 days' is read as payment by day 10 inclusive. That is a fair reading.
- selectedByBuyerAndBenefits can be set true for a listed no-benefit item (e.g. a void service contract), and then (c) excuses the charge. By the text, a listed item 'would not benefit', so (c) cannot apply. This happens only with self-contradictory inputs, so it is noted here, not listed as a counterexample.
- nitrogenPurityPercent is a whole number, so a purity like 94.5% (below 95%, so prohibited) cannot be expressed exactly.
- applicability is keyed to the signing date on or after 2026-10-01; the section text gives no rule for transactions straddling the in-force date.
-/

namespace CaliforniaLaw.CIV.S1784_42

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day 1-31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Kind of add-on (P03-P09). -/
inductive AddOnKind where
  /-- Nitrogen-filled tire product/service (P03). -/
  | nitrogenTire
  /-- Product/service of any other kind covering vehicle, consumer or transaction (P04). -/
  | genericCoverage
  /-- GAP agreement (P05). -/
  | gap
  /-- Service contract (P06). -/
  | serviceContract
  /-- Oil change (P07). -/
  | oilChange
  /-- Catalytic converter marking (P08). -/
  | catalyticMarking
  /-- Surface protection product (P09). -/
  | surfaceProtection
  /-- Any other add-on. -/
  | other
  deriving DecidableEq, Repr

/-- One charge for an add-on product or service. -/
structure AddOnCharge where
  /-- Kind of add-on. -/
  kind : AddOnKind := AddOnKind.other
  /-- P03: nitrogen purity in whole percent (0-100). -/
  nitrogenPurityPercent : Nat := 100
  /-- P04: the product/service provides coverage for the vehicle, the consumer, or the transaction. -/
  providesCoverage : Bool := true
  /-- P05: the GAP agreement complies with Section 2982, 2982.2 or 2982.12 (a question left to those sections). -/
  gapCompliesWithStatute : Bool := true
  /-- P06: the service contract is void due to preexisting conditions (prior crash/flood damage or preexisting mechanical condition). -/
  voidDueToPreexistingCondition : Bool := false
  /-- P07: the vehicle is electric. -/
  vehicleIsElectric : Bool := false
  /-- P08: the vehicle has a catalytic converter. -/
  vehicleHasCatalyticConverter : Bool := true
  /-- P09: the surface protection product voids the manufacturer's paint warranty. -/
  voidsManufacturerPaintWarranty : Bool := false
  /-- P02: the purchaser or lessee would otherwise not benefit from the add-on, for a reason not listed in the other fields. -/
  otherwiseNoBenefit : Bool := false
  /-- P11: the purchaser/lessee selected the add-on and it would benefit them (not using it, or no coverage event, does not matter). -/
  selectedByBuyerAndBenefits : Bool := false
  deriving DecidableEq, Repr

/-- One payment the dealer owes to the person/entity providing the add-on benefit (P10). -/
structure ProviderPayment where
  /-- Days from the buyer/lessee signing until the dealer paid; none if not yet paid. -/
  paidAfterDays : Option Nat := none
  /-- The dealer has an agreement with the provider allowing payment at a later date. -/
  laterPaymentAgreement : Bool := false
  /-- The buyer's or lessee's coverage is impacted by the later payment. -/
  coverageImpactedByLaterPayment : Bool := false
  deriving DecidableEq, Repr

/-- One sale, financing or lease by a dealer. -/
structure Case where
  /-- Date the buyer/lessee signed the purchase or lease. The section applies only from 2026-10-01. -/
  signDate : Date := {}
  /-- P01: the charges are by a dealer in connection with sale or financing of vehicles. -/
  dealerInSaleOrFinancing : Bool := true
  /-- P02-P11: add-on charges made. -/
  charges : List AddOnCharge := []
  /-- P10: payments owed to add-on providers. -/
  payments : List ProviderPayment := []
  /-- P10: whole days elapsed from signing to the date of assessment, for unpaid payments. -/
  daysSinceSigning : Nat := 0
  deriving DecidableEq, Repr

/-- Helper: a is on or before b. -/
def dateLe (a b : Date) : Bool :=
  decide (a.year < b.year)
    || (a.year == b.year
        && (decide (a.month < b.month) || (a.month == b.month && decide (a.day ≤ b.day))))

/-- Helper: the section applies (dealer in sale or financing; signed on or after 2026-10-01, the in-force date). -/
def sectionApplies (c : Case) : Bool :=
  c.dealerInSaleOrFinancing && dateLe { year := 2026, month := 10, day := 1 } c.signDate

/- "(a) A dealer may not charge for an add-on product or service if the vehicle purchaser or lessee would not benefit from the add-on product or service, including, as applicable, any of the following: (1) Nitrogen-filled tire-related products or services that contain less than 95-percent nitrogen purity. (2) Products or services that do not provide coverage for the vehicle, the consumer, or the transaction. (3) A GAP agreement that is not in compliance with Section 2982, 2982.2, or 2982.12. (4) A service contract if the service contract is void due to preexisting conditions ... (5) Oil changes for electric vehicles. (6) Catalytic converter markings for a vehicle that does not have a catalytic converter. (7) Surface protection product that renders the manufacturer's warranty for the paint job void."
Each listed item is a no-benefit case for its own kind. Item (2) names any "products or services" that provide no coverage, so it applies to every kind. The other no-benefit reason is a catch-all field. -/
def noBenefit (a : AddOnCharge) : Bool :=
  (match a.kind with
    | AddOnKind.nitrogenTire => decide (a.nitrogenPurityPercent < 95)
    | AddOnKind.gap => !a.gapCompliesWithStatute
    | AddOnKind.serviceContract => a.voidDueToPreexistingCondition
    | AddOnKind.oilChange => a.vehicleIsElectric
    | AddOnKind.catalyticMarking => !a.vehicleHasCatalyticConverter
    | AddOnKind.surfaceProtection => a.voidsManufacturerPaintWarranty
    | _ => false)
  || !a.providesCoverage || a.otherwiseNoBenefit

/- "(c) This section does not prohibit a dealer from charging for an add-on product or service ... if the add-on product or service is selected by, and would benefit, the vehicle purchaser or lessee, even if [it is not used or no coverage event occurs]."
A charge is improper only if there is no benefit and it was not selected-and-beneficial. -/
/-- Number of add-on charges prohibited by (a) (the add-on gives no benefit for a listed or other reason, and (c) does not protect it). 0 if the section does not apply (signing before 2026-10-01 or not a dealer). Does NOT cover payment timing. -/
def improperChargeCount (c : Case) : Nat :=
  if sectionApplies c then
    (c.charges.filter (fun a => noBenefit a && !a.selectedByBuyerAndBenefits)).length
  else 0

/-- Helper: the payment is late under (b). -/
def paymentLate (c : Case) (p : ProviderPayment) : Bool :=
  decide (p.paidAfterDays.getD c.daysSinceSigning > 10)
    && !(p.laterPaymentAgreement && !p.coverageImpactedByLaterPayment)

/- "(b) A dealer shall pay the person or entity who is supposed to provide the benefit of the add-on within 10 days of the date when the car buyer or lessee signs the purchase or lease, unless the dealer has an agreement with the person or entity that provides for payment at a later date and the buyer's or lessee's coverage is not impacted by the later payment."
Late = more than 10 days. The exception needs BOTH the agreement AND no coverage impact. An unpaid payment is measured by days since signing. -/
/-- Number of provider payments violating (b): not paid within 10 days of signing (still unpaid after 10 days counts), unless a later-payment agreement exists and coverage is not impacted. 0 if the section does not apply. -/
def latePaymentCount (c : Case) : Nat :=
  if sectionApplies c then (c.payments.filter (paymentLate c)).length else 0

def after : Date := { year := 2026, month := 10, day := 1 }

#guard improperChargeCount { signDate := after, charges := [{ kind := AddOnKind.nitrogenTire, nitrogenPurityPercent := 94 }] } = 1
#guard improperChargeCount { signDate := after, charges := [{ kind := AddOnKind.nitrogenTire, nitrogenPurityPercent := 95 }] } = 0
#guard improperChargeCount { signDate := { year := 2026, month := 9, day := 30 }, charges := [{ kind := AddOnKind.nitrogenTire, nitrogenPurityPercent := 50 }] } = 0
#guard improperChargeCount { signDate := after, dealerInSaleOrFinancing := false, charges := [{ kind := AddOnKind.oilChange, vehicleIsElectric := true }] } = 0
#guard improperChargeCount { signDate := after, charges := [{ kind := AddOnKind.oilChange, vehicleIsElectric := true }] } = 1
#guard improperChargeCount { signDate := after, charges := [{ kind := AddOnKind.oilChange }] } = 0
#guard improperChargeCount { signDate := after, charges := [{ kind := AddOnKind.gap, gapCompliesWithStatute := false }] } = 1
#guard improperChargeCount { signDate := after, charges := [{ kind := AddOnKind.serviceContract, voidDueToPreexistingCondition := true }] } = 1
#guard improperChargeCount { signDate := after, charges := [{ kind := AddOnKind.serviceContract, voidDueToPreexistingCondition := true, selectedByBuyerAndBenefits := true }] } = 0
#guard improperChargeCount { signDate := after, charges := [{ kind := AddOnKind.catalyticMarking, vehicleHasCatalyticConverter := false }] } = 1
#guard improperChargeCount { signDate := after, charges := [{ kind := AddOnKind.surfaceProtection, voidsManufacturerPaintWarranty := true }] } = 1
#guard improperChargeCount { signDate := after, charges := [{ kind := AddOnKind.other, providesCoverage := false }] } = 1
#guard improperChargeCount { signDate := after, charges := [{ kind := AddOnKind.serviceContract, providesCoverage := false }] } = 1
#guard improperChargeCount { signDate := after, charges := [{ kind := AddOnKind.other, otherwiseNoBenefit := true }, { kind := AddOnKind.other }] } = 1
#guard latePaymentCount { signDate := after, payments := [{ paidAfterDays := some 10 }] } = 0
#guard latePaymentCount { signDate := after, payments := [{ paidAfterDays := some 11 }] } = 1
#guard latePaymentCount { signDate := after, payments := [{ paidAfterDays := some 11, laterPaymentAgreement := true }] } = 0
#guard latePaymentCount { signDate := after, payments := [{ paidAfterDays := some 11, laterPaymentAgreement := true, coverageImpactedByLaterPayment := true }] } = 1
#guard latePaymentCount { signDate := after, daysSinceSigning := 10, payments := [{}] } = 0
#guard latePaymentCount { signDate := after, daysSinceSigning := 11, payments := [{}] } = 1
#guard latePaymentCount { signDate := { year := 2026, month := 9, day := 30 }, daysSinceSigning := 20, payments := [{}] } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nitrogen 94 percent (P02 P03): less than 95 percent
#guard (improperChargeCount {signDate := {year := 2026, month := 11, day := 1}, charges := [{kind := AddOnKind.nitrogenTire, nitrogenPurityPercent := 94}]} == 1)

-- nitrogen 95 percent (P02 P03): not less than 95
#guard (improperChargeCount {signDate := {year := 2026, month := 11, day := 1}, charges := [{kind := AddOnKind.nitrogenTire, nitrogenPurityPercent := 95}]} == 0)

-- nitrogen 96 percent (P02 P03): above threshold
#guard (improperChargeCount {signDate := {year := 2026, month := 11, day := 1}, charges := [{kind := AddOnKind.nitrogenTire, nitrogenPurityPercent := 96}]} == 0)

-- product without coverage (P04): no coverage for vehicle, consumer or transaction
#guard (improperChargeCount {signDate := {year := 2026, month := 11, day := 1}, charges := [{kind := AddOnKind.genericCoverage, providesCoverage := false}]} == 1)

-- noncompliant GAP (P05): GAP not in compliance
#guard (improperChargeCount {signDate := {year := 2026, month := 11, day := 1}, charges := [{kind := AddOnKind.gap, gapCompliesWithStatute := false}]} == 1)

-- void service contract (P06): void due to preexisting condition
#guard (improperChargeCount {signDate := {year := 2026, month := 11, day := 1}, charges := [{kind := AddOnKind.serviceContract, voidDueToPreexistingCondition := true}]} == 1)

-- oil change for EV (P07): oil change for electric vehicle
#guard (improperChargeCount {signDate := {year := 2026, month := 11, day := 1}, charges := [{kind := AddOnKind.oilChange, vehicleIsElectric := true}]} == 1)

-- oil change for gas vehicle (P07): not listed, no other no-benefit reason
#guard (improperChargeCount {signDate := {year := 2026, month := 11, day := 1}, charges := [{kind := AddOnKind.oilChange, vehicleIsElectric := false}]} == 0)

-- catalytic marking without converter (P08): no converter to mark
#guard (improperChargeCount {signDate := {year := 2026, month := 11, day := 1}, charges := [{kind := AddOnKind.catalyticMarking, vehicleHasCatalyticConverter := false}]} == 1)

-- surface protection voiding warranty (P09): voids paint warranty
#guard (improperChargeCount {signDate := {year := 2026, month := 11, day := 1}, charges := [{kind := AddOnKind.surfaceProtection, voidsManufacturerPaintWarranty := true}]} == 1)

-- other add-on with no benefit (P02): list is 'including'; general no-benefit rule
#guard (improperChargeCount {signDate := {year := 2026, month := 11, day := 1}, charges := [{kind := AddOnKind.other, otherwiseNoBenefit := true}]} == 1)

-- selected beneficial service contract (P11): (c) permits selected beneficial add-on
#guard (improperChargeCount {signDate := {year := 2026, month := 11, day := 1}, charges := [{kind := AddOnKind.serviceContract, selectedByBuyerAndBenefits := true}]} == 0)

-- mixed list counts improper ones (P02 P03 P07 P09): nitrogen 90 and EV oil change are improper
#guard (improperChargeCount {signDate := {year := 2026, month := 11, day := 1}, charges := [{kind := AddOnKind.nitrogenTire, nitrogenPurityPercent := 90}, {kind := AddOnKind.oilChange, vehicleIsElectric := false}, {kind := AddOnKind.oilChange, vehicleIsElectric := true}, {kind := AddOnKind.surfaceProtection}]} == 2)

-- signed day before effective (P01): section applies from 2026-10-01
#guard (improperChargeCount {signDate := {year := 2026, month := 9, day := 30}, charges := [{kind := AddOnKind.oilChange, vehicleIsElectric := true}]} == 0)

-- signed on effective date (P01 P07): in force that day
#guard (improperChargeCount {signDate := {year := 2026, month := 10, day := 1}, charges := [{kind := AddOnKind.oilChange, vehicleIsElectric := true}]} == 1)

-- not a dealer (P01): applies to dealers
#guard (improperChargeCount {signDate := {year := 2026, month := 11, day := 1}, dealerInSaleOrFinancing := false, charges := [{kind := AddOnKind.oilChange, vehicleIsElectric := true}]} == 0)

-- paid on day 10 (P10): within 10 days
#guard (latePaymentCount {signDate := {year := 2026, month := 11, day := 1}, payments := [{paidAfterDays := some 10}]} == 0)

-- paid on day 11 (P10): after 10 days
#guard (latePaymentCount {signDate := {year := 2026, month := 11, day := 1}, payments := [{paidAfterDays := some 11}]} == 1)

-- paid on day 9 (P10): within 10 days
#guard (latePaymentCount {signDate := {year := 2026, month := 11, day := 1}, payments := [{paidAfterDays := some 9}]} == 0)

-- unpaid at day 10 (P10): 10-day window not yet over
#guard (latePaymentCount {signDate := {year := 2026, month := 11, day := 1}, daysSinceSigning := 10, payments := [{paidAfterDays := none}]} == 0)

-- unpaid at day 11 (P10): not paid within 10 days
#guard (latePaymentCount {signDate := {year := 2026, month := 11, day := 1}, daysSinceSigning := 11, payments := [{paidAfterDays := none}]} == 1)

-- later-payment agreement, coverage not impacted (P10): exception applies
#guard (latePaymentCount {signDate := {year := 2026, month := 11, day := 1}, payments := [{paidAfterDays := some 30, laterPaymentAgreement := true, coverageImpactedByLaterPayment := false}]} == 0)

-- later-payment agreement, coverage impacted (P10): exception needs coverage unaffected
#guard (latePaymentCount {signDate := {year := 2026, month := 11, day := 1}, payments := [{paidAfterDays := some 30, laterPaymentAgreement := true, coverageImpactedByLaterPayment := true}]} == 1)

-- late payment before effective date (P10): section not yet in force
#guard (latePaymentCount {signDate := {year := 2026, month := 9, day := 30}, payments := [{paidAfterDays := some 30}]} == 0)

-- audit 1 case 0 (whole section): Item (2) names any 'products or services' that do not provide coverage for the vehicle, consumer, or transaction. It is not limited to a particular kind of add-on, so an unlisted add-on that provides no such coverage counts as a no-benefit charge. The buyer did not select it as a beneficial add-on, so (c) does not save it.
#guard (improperChargeCount { signDate := { year := 2026, month := 10, day := 1 }, charges := [{ kind := AddOnKind.other, providesCoverage := false }] } == 1)

-- audit 1 case 1 (whole section): A service contract is a coverage product. One that gives no coverage for the vehicle, consumer, or transaction falls squarely within item (2), and nothing shows the buyer selected it as a beneficial add-on under (c). So the charge is prohibited and the count is 1.
#guard (improperChargeCount { signDate := { year := 2026, month := 10, day := 1 }, charges := [{ kind := AddOnKind.serviceContract, providesCoverage := false }] } == 1)

end CaliforniaLaw.CIV.S1784_42
