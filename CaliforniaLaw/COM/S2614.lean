/-!
# Commercial Code § 2614

Status: **passed**

## The law

Stats. 1963, Ch. 819. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** (1) Where without fault of either party the agreed berthing, loading, or unloading facilities fail or an agreed type of carrier becomes unavailable or the agreed manner of delivery otherwise becomes commercially impracticable but a commercially reasonable substitute is available, such substitute performance must be tendered and accepted.

**P02** (2) If the agreed means or manner of payment fails because of domestic or foreign governmental regulation, the seller may withhold or stop delivery unless the buyer provides a means or manner of payment which is commercially a substantial equivalent.

**P03** If delivery has already been taken, payment by
the means or in the manner provided by the regulation discharges the buyer’s obligation unless the regulation is discriminatory, oppressive or predatory.
-/

/-!
## Choices made where the text is open

- Can the seller still "withhold or stop delivery" after the buyer has taken delivery? I ignored the delivery-taken fact in P02.
- Does the discharge in P03 need the payment to have failed because of the regulation (P02)? I did not require it, because the header field "paid per regulation" already implies a regulation.
- Whether a substitute is "commercially reasonable", whether a regulation is "discriminatory, oppressive or predatory", and whether a payment is a "substantial equivalent" are taken as given facts. A court would decide them.
- buyerDischarged when delivery taken and paid per regulation but paymentFailedByRegulation is false: unclear whether P03 depends on the P02 payment failure.
- sellerMayWithholdDelivery when delivery has already been taken: unclear whether withholding/stopping is still available.
-/

/-!
## Points a checker marked as unclear or missing

- sellerMayWithholdDelivery ignores deliveryTaken. Once the buyer has taken delivery, withholding or stopping delivery is moot, but the words of P02 don't expressly add that limit.
- P02 is excluded once delivery has been taken, on the basis that there is nothing left to withhold or stop. This is fair, since P03 then governs.
-/

namespace CaliforniaLaw.COM.S2614

/-- Facts about a sale contract where performance is disrupted (COM 2614). -/
structure Case where
  /-- Agreed berthing/loading/unloading facilities failed, an agreed type of carrier became unavailable, or the agreed manner of delivery otherwise became commercially impracticable (P01). -/
  deliveryMannerFailed : Bool := false
  /-- That failure happened without fault of either party (P01). -/
  withoutFault : Bool := false
  /-- A commercially reasonable substitute manner of delivery is available (P01). -/
  substituteAvailable : Bool := false
  /-- The agreed means or manner of payment failed because of domestic or foreign governmental regulation (P02). -/
  paymentFailedByRegulation : Bool := false
  /-- The buyer provides a means or manner of payment that is commercially a substantial equivalent (P02). -/
  buyerProvidesEquivalentPayment : Bool := false
  /-- The buyer has already taken delivery (P03). -/
  deliveryTaken : Bool := false
  /-- The buyer paid by the means or in the manner provided by the regulation (P03). -/
  paidPerRegulation : Bool := false
  /-- The regulation is discriminatory, oppressive or predatory (P03); one yes/no field. -/
  regulationDiscriminatory : Bool := false
  deriving DecidableEq, Repr

/-- Whether substitute delivery performance must be tendered and accepted (P01): 1 yes, 0 no. -/
/- P01: "Where without fault of either party the agreed berthing, loading, or unloading facilities fail or an agreed type of carrier becomes unavailable or the agreed manner of delivery otherwise becomes commercially impracticable but a commercially reasonable substitute is available, such substitute performance must be tendered and accepted." -/
def substituteMustBeTendered (c : Case) : Nat :=
  if c.deliveryMannerFailed && c.withoutFault && c.substituteAvailable then 1 else 0

/-- Whether the seller may withhold or stop delivery because payment failed under regulation (P02): 1 yes, 0 no. Does NOT cover discharge after delivery. -/
/- P02: "If the agreed means or manner of payment fails because of domestic or foreign governmental regulation, the seller may withhold or stop delivery unless the buyer provides a means or manner of payment which is commercially a substantial equivalent."
   The "unless" attaches to the seller's right to withhold. Once delivery has been taken there is nothing left to withhold or stop (P03 governs then), so the right is 0. -/
def sellerMayWithholdDelivery (c : Case) : Nat :=
  if c.paymentFailedByRegulation && !c.buyerProvidesEquivalentPayment && !c.deliveryTaken then 1 else 0

/-- Whether the buyer's obligation is discharged by payment per the regulation after delivery was taken (P03): 1 yes, 0 no. -/
/- P03: "If delivery has already been taken, payment by the means or in the manner provided by the regulation discharges the buyer's obligation unless the regulation is discriminatory, oppressive or predatory."
   "The regulation" points back to the regulation of P02 that made the agreed payment fail, so P03 applies only if payment failed by regulation. -/
def buyerDischarged (c : Case) : Nat :=
  if c.paymentFailedByRegulation && c.deliveryTaken && c.paidPerRegulation && !c.regulationDiscriminatory then 1 else 0

#guard substituteMustBeTendered { deliveryMannerFailed := true, withoutFault := true, substituteAvailable := true } == 1
#guard substituteMustBeTendered { deliveryMannerFailed := true, withoutFault := false, substituteAvailable := true } == 0
#guard substituteMustBeTendered { deliveryMannerFailed := true, withoutFault := true, substituteAvailable := false } == 0
#guard substituteMustBeTendered { deliveryMannerFailed := false, withoutFault := true, substituteAvailable := true } == 0
#guard sellerMayWithholdDelivery { paymentFailedByRegulation := true } == 1
#guard sellerMayWithholdDelivery { paymentFailedByRegulation := true, buyerProvidesEquivalentPayment := true } == 0
#guard sellerMayWithholdDelivery { buyerProvidesEquivalentPayment := false } == 0
#guard sellerMayWithholdDelivery { paymentFailedByRegulation := true, deliveryTaken := true } == 0
#guard buyerDischarged { paymentFailedByRegulation := true, deliveryTaken := true, paidPerRegulation := true } == 1
#guard buyerDischarged { paymentFailedByRegulation := true, deliveryTaken := true, paidPerRegulation := true, regulationDiscriminatory := true } == 0
#guard buyerDischarged { paymentFailedByRegulation := true, deliveryTaken := false, paidPerRegulation := true } == 0
#guard buyerDischarged { paymentFailedByRegulation := true, deliveryTaken := true, paidPerRegulation := false } == 0
#guard buyerDischarged { deliveryTaken := true, paidPerRegulation := true, paymentFailedByRegulation := false } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- substitute required (P01): failure without fault and substitute available
#guard (substituteMustBeTendered {deliveryMannerFailed := true, withoutFault := true, substituteAvailable := true} == 1)

-- fault of a party (P01): rule applies only without fault of either party
#guard (substituteMustBeTendered {deliveryMannerFailed := true, withoutFault := false, substituteAvailable := true} == 0)

-- no substitute available (P01): requires commercially reasonable substitute
#guard (substituteMustBeTendered {deliveryMannerFailed := true, withoutFault := true, substituteAvailable := false} == 0)

-- delivery manner did not fail (P01): no failure
#guard (substituteMustBeTendered {deliveryMannerFailed := false, withoutFault := true, substituteAvailable := true} == 0)

-- substitute with payment facts too (P01): payment facts irrelevant to P01
#guard (substituteMustBeTendered {deliveryMannerFailed := true, withoutFault := true, substituteAvailable := true, paymentFailedByRegulation := true} == 1)

-- payment failed, no equivalent (P02): seller may withhold unless buyer provides equivalent
#guard (sellerMayWithholdDelivery {paymentFailedByRegulation := true, buyerProvidesEquivalentPayment := false} == 1)

-- payment failed, buyer provides equivalent (P02): unless clause
#guard (sellerMayWithholdDelivery {paymentFailedByRegulation := true, buyerProvidesEquivalentPayment := true} == 0)

-- payment did not fail (P02): no regulatory failure
#guard (sellerMayWithholdDelivery {paymentFailedByRegulation := false} == 0)

-- defaults withhold (P02): nothing failed
#guard (sellerMayWithholdDelivery {} == 0)

-- discharged (P02 P03): delivery taken and paid per regulation
#guard (buyerDischarged {paymentFailedByRegulation := true, deliveryTaken := true, paidPerRegulation := true, regulationDiscriminatory := false} == 1)

-- discriminatory regulation (P03): unless regulation discriminatory, oppressive or predatory
#guard (buyerDischarged {paymentFailedByRegulation := true, deliveryTaken := true, paidPerRegulation := true, regulationDiscriminatory := true} == 0)

-- not paid per regulation (P03): discharge requires payment per regulation
#guard (buyerDischarged {paymentFailedByRegulation := true, deliveryTaken := true, paidPerRegulation := false} == 0)

-- delivery not taken (P03): P03 applies only if delivery already taken
#guard (buyerDischarged {paymentFailedByRegulation := true, deliveryTaken := false, paidPerRegulation := true} == 0)

-- defaults discharge (P03): nothing happened
#guard (buyerDischarged {} == 0)

-- audit 1 case 0 (whole section): The other side would say P03 stands alone: delivery taken plus payment per regulation discharges. But P03 sits inside subsection (2), and 'the regulation' points back to the regulation that made the agreed payment fail. Without that failure, P03 does not apply, so paying some other way than agreed does not discharge the buyer, and the result is 0.
#guard (buyerDischarged { deliveryTaken := true, paidPerRegulation := true, paymentFailedByRegulation := false } == 0)

-- audit 2 case 0 (whole section): The right to withhold or stop delivery exists only before delivery. Once the buyer has taken delivery there is nothing left to withhold or stop, and P03 governs that situation instead. So the seller has no withholding right here.
#guard (sellerMayWithholdDelivery { paymentFailedByRegulation := true, deliveryTaken := true } == 0)

end CaliforniaLaw.COM.S2614
