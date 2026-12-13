/-!
# Commercial Code § 2710

Status: **passed**

## The law

Stats. 1963, Ch. 819. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** Incidental damages to an aggrieved seller include any commercially reasonable charges, expenses or commissions incurred in stopping delivery, in the transportation, care and custody of goods after the buyers’ breach, in connection with return or resale of the goods or otherwise resulting from the breach.
-/

/-!
## Choices made where the text is open

- "After the buyers' breach" could attach only to transportation, care and custody, or to every item in the list. I applied it to transportation, care and custody only.
- "Include" means the list is not exhaustive. I model the listed kinds plus anything else resulting from the breach, as the header describes.
- "Commercially reasonable" is taken from the input flag, not decided here.
- Whether "after the buyer's breach" also limits stopping-delivery or return/resale charges (e.g. stopping delivery incurred before breach).
- Whether transportation or care/custody charges must also result from the breach (resultsFromBreach false but after breach).
-/

/-!
## Points a checker marked as unclear or missing

- 'otherwise resulting from the breach' could mean every listed category must also result from the breach. The code requires resultsFromBreach only for the catch-all 'other' kind. The seller must still be aggrieved, so this is a fair reading.
- 'after the buyers' breach' is attached to transportation and to care and custody only. The grammar of P01 supports this.
-/

namespace CaliforniaLaw.COM.S2710

/-- Kind of charge incurred by the seller (COM 2710). -/
inductive ChargeKind where
  /-- Stopping delivery. -/
  | stoppingDelivery
  /-- Transportation of the goods. -/
  | transportation
  /-- Care and custody of the goods. -/
  | careAndCustody
  /-- Return or resale of the goods. -/
  | returnOrResale
  /-- Any other charge, expense or commission. -/
  | other
  deriving DecidableEq, Repr

/-- One charge, expense or commission incurred by the seller. -/
structure Charge where
  /-- P01: kind of charge. -/
  kind : ChargeKind := ChargeKind.other
  /-- P01: amount, in cents. -/
  amountCents : Nat := 0
  /-- P01: the charge is commercially reasonable. -/
  commerciallyReasonable : Bool := false
  /-- P01: incurred after the buyer's breach (needed for transportation, care and custody). -/
  incurredAfterBreach : Bool := true
  /-- P01: the charge results from the buyer's breach (needed for the "otherwise resulting" kind). -/
  resultsFromBreach : Bool := true
  deriving DecidableEq, Repr

/-- Facts about a seller's claim for incidental damages (COM 2710). -/
structure Case where
  /-- P01: the seller is aggrieved by the buyer's breach. -/
  sellerAggrieved : Bool := true
  /-- P01: all charges the seller incurred. -/
  charges : List Charge := []
  deriving DecidableEq, Repr

-- A single charge qualifies if commercially reasonable and fits one of the listed kinds.
def chargeQualifies (ch : Charge) : Bool :=
  ch.commerciallyReasonable &&
    (match ch.kind with
     | ChargeKind.stoppingDelivery => true
     | ChargeKind.returnOrResale => true
     | ChargeKind.transportation => ch.incurredAfterBreach
     | ChargeKind.careAndCustody => ch.incurredAfterBreach
     | ChargeKind.other => ch.resultsFromBreach)

/-- Total incidental damages, in cents, to the aggrieved seller: sum of qualifying commercially reasonable charges (P01). Stopping delivery and return/resale charges count; transportation and care/custody count only if incurred after breach; "other" counts only if it results from the breach. Does NOT cover consequential damages or the seller's other remedies. -/
-- "Incidental damages to an aggrieved seller include any commercially reasonable charges,
-- expenses or commissions incurred in stopping delivery, in the transportation, care and
-- custody of goods after the buyers' breach, in connection with return or resale of the goods
-- or otherwise resulting from the breach."
-- Reading: "after the buyers' breach" attaches to transportation, care and custody only.
def incidentalDamagesCents (c : Case) : Nat :=
  if c.sellerAggrieved then
    ((c.charges.filter chargeQualifies).map (fun ch => ch.amountCents)).foldl (· + ·) 0
  else 0

#guard incidentalDamagesCents {} == 0
#guard incidentalDamagesCents { charges := [{ kind := ChargeKind.stoppingDelivery, amountCents := 100, commerciallyReasonable := true }] } == 100
#guard incidentalDamagesCents { charges := [{ kind := ChargeKind.stoppingDelivery, amountCents := 100, commerciallyReasonable := false }] } == 0
#guard incidentalDamagesCents { charges := [{ kind := ChargeKind.stoppingDelivery, amountCents := 100, commerciallyReasonable := true, incurredAfterBreach := false }] } == 100
#guard incidentalDamagesCents { charges := [{ kind := ChargeKind.transportation, amountCents := 50, commerciallyReasonable := true, incurredAfterBreach := false }] } == 0
#guard incidentalDamagesCents { charges := [{ kind := ChargeKind.careAndCustody, amountCents := 50, commerciallyReasonable := true }] } == 50
#guard incidentalDamagesCents { charges := [{ kind := ChargeKind.returnOrResale, amountCents := 70, commerciallyReasonable := true, incurredAfterBreach := false }] } == 70
#guard incidentalDamagesCents { charges := [{ kind := ChargeKind.other, amountCents := 30, commerciallyReasonable := true, resultsFromBreach := false }] } == 0
#guard incidentalDamagesCents { charges := [{ kind := ChargeKind.other, amountCents := 30, commerciallyReasonable := true }] } == 30
#guard incidentalDamagesCents { sellerAggrieved := false, charges := [{ kind := ChargeKind.other, amountCents := 30, commerciallyReasonable := true }] } == 0
#guard incidentalDamagesCents { charges := [{ kind := ChargeKind.other, amountCents := 30, commerciallyReasonable := true }, { kind := ChargeKind.careAndCustody, amountCents := 20, commerciallyReasonable := true }, { kind := ChargeKind.transportation, amountCents := 10, commerciallyReasonable := false }] } == 50

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no charges (P01): nothing incurred
#guard (incidentalDamagesCents {charges := []} == 0)

-- stopping delivery reasonable (P01): charges incurred in stopping delivery included
#guard (incidentalDamagesCents {charges := [({kind := ChargeKind.stoppingDelivery, amountCents := 5000, commerciallyReasonable := true} : Charge)]} == 5000)

-- stopping delivery not reasonable (P01): only commercially reasonable charges
#guard (incidentalDamagesCents {charges := [({kind := ChargeKind.stoppingDelivery, amountCents := 5000, commerciallyReasonable := false} : Charge)]} == 0)

-- transportation after breach (P01): transportation after buyer's breach
#guard (incidentalDamagesCents {charges := [({kind := ChargeKind.transportation, amountCents := 3000, commerciallyReasonable := true, incurredAfterBreach := true} : Charge)]} == 3000)

-- transportation before breach (P01): transportation counts only after breach
#guard (incidentalDamagesCents {charges := [({kind := ChargeKind.transportation, amountCents := 3000, commerciallyReasonable := true, incurredAfterBreach := false} : Charge)]} == 0)

-- care and custody after breach (P01): care and custody after breach
#guard (incidentalDamagesCents {charges := [({kind := ChargeKind.careAndCustody, amountCents := 2500, commerciallyReasonable := true, incurredAfterBreach := true} : Charge)]} == 2500)

-- care and custody before breach (P01): only after breach
#guard (incidentalDamagesCents {charges := [({kind := ChargeKind.careAndCustody, amountCents := 2500, commerciallyReasonable := true, incurredAfterBreach := false} : Charge)]} == 0)

-- transportation after breach not reasonable (P01): must be commercially reasonable
#guard (incidentalDamagesCents {charges := [({kind := ChargeKind.transportation, amountCents := 3000, commerciallyReasonable := false, incurredAfterBreach := true} : Charge)]} == 0)

-- return or resale (P01): in connection with return or resale
#guard (incidentalDamagesCents {charges := [({kind := ChargeKind.returnOrResale, amountCents := 7000, commerciallyReasonable := true} : Charge)]} == 7000)

-- other resulting from breach (P01): otherwise resulting from the breach
#guard (incidentalDamagesCents {charges := [({kind := ChargeKind.other, amountCents := 1500, commerciallyReasonable := true, resultsFromBreach := true} : Charge)]} == 1500)

-- other not resulting from breach (P01): other charges must result from breach
#guard (incidentalDamagesCents {charges := [({kind := ChargeKind.other, amountCents := 1500, commerciallyReasonable := true, resultsFromBreach := false} : Charge)]} == 0)

-- mixed list (P01): 1000 + 2000 count; 500 not from breach; 700 unreasonable
#guard (incidentalDamagesCents {charges := [({kind := ChargeKind.stoppingDelivery, amountCents := 1000, commerciallyReasonable := true} : Charge), ({kind := ChargeKind.transportation, amountCents := 2000, commerciallyReasonable := true, incurredAfterBreach := true} : Charge), ({kind := ChargeKind.other, amountCents := 500, commerciallyReasonable := true, resultsFromBreach := false} : Charge), ({kind := ChargeKind.careAndCustody, amountCents := 700, commerciallyReasonable := false, incurredAfterBreach := true} : Charge)]} == 3000)

-- two qualifying charges summed (P01): 1234 + 4321 = 5555
#guard (incidentalDamagesCents {charges := [({kind := ChargeKind.returnOrResale, amountCents := 1234, commerciallyReasonable := true} : Charge), ({kind := ChargeKind.careAndCustody, amountCents := 4321, commerciallyReasonable := true, incurredAfterBreach := true} : Charge)]} == 5555)

-- seller not aggrieved (P01): incidental damages are to an aggrieved seller
#guard (incidentalDamagesCents {sellerAggrieved := false, charges := [({kind := ChargeKind.stoppingDelivery, amountCents := 5000, commerciallyReasonable := true} : Charge)]} == 0)

end CaliforniaLaw.COM.S2710
