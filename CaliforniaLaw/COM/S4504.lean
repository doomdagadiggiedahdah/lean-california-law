/-!
# Commercial Code § 4504

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 50 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** (a) A presenting bank that, following the dishonor of a documentary draft, has seasonably requested instructions but does not receive them within a reasonable time may store, sell, or otherwise deal with the goods in any reasonable manner.

**P02** (b) For its reasonable expenses incurred by action under subdivision (a), the presenting bank has a lien upon the goods or their proceeds, which may be foreclosed in the same manner as an unpaid seller’s lien.
-/

/-!
## Choices made where the text is open

- P01 "seasonably" and "reasonable time": the header gives yes/no facts, so a court's view of what is seasonable or reasonable is not modelled.
- P01 "in any reasonable manner": whether what the bank did was reasonable is not in the header; I treat any action by a bank that may act as within P01 (actedOnGoods).
- P02: expenses must be "reasonable" and "incurred by action under (a)"; I trust reasonableExpensesCents to already be only those amounts.
-/

/-!
## Points a checker marked as unclear or missing

- Whether the bank's particular way of dealing with the goods was 'reasonable' (P01) is not a field. The code assumes any action taken counts as action under (a) for the lien, with reasonableness already built into reasonableExpensesCents.
-/

namespace CaliforniaLaw.COM.S4504

/-- Facts about a presenting bank after dishonor of a documentary draft (COM 4504). -/
structure Case where
  /-- The documentary draft was dishonored and the bank is a presenting bank (P01). -/
  draftDishonored : Bool := false
  /-- The bank seasonably requested instructions (P01). -/
  requestedInstructionsSeasonably : Bool := false
  /-- The bank received instructions within a reasonable time (P01). Whether the time was reasonable is a yes/no field. -/
  instructionsReceivedInReasonableTime : Bool := false
  /-- The bank's reasonable expenses incurred by acting under subdivision (a), in cents (P02). -/
  reasonableExpensesCents : Nat := 0
  /-- The bank actually stored, sold, or dealt with the goods under (a) (P02). -/
  actedOnGoods : Bool := false
  deriving DecidableEq, Repr

/-- Whether the bank may store, sell, or otherwise deal with the goods in any reasonable manner (P01). -/
-- Law (a): "A presenting bank that, following the dishonor of a documentary draft, has seasonably requested instructions but does not receive them within a reasonable time may store, sell, or otherwise deal with the goods in any reasonable manner."
def mayDealWithGoods (c : Case) : Bool :=
  c.draftDishonored && c.requestedInstructionsSeasonably && !c.instructionsReceivedInReasonableTime

/-- Amount in cents secured by the bank's lien on the goods or proceeds (P02): its reasonable expenses from action under (a) if it was permitted to act and did, else 0. Does NOT cover how the lien is foreclosed. -/
-- Law (b): "For its reasonable expenses incurred by action under subdivision (a), the presenting bank has a lien upon the goods or their proceeds".
def lienAmountCents (c : Case) : Nat :=
  if mayDealWithGoods c && c.actedOnGoods then c.reasonableExpensesCents else 0

def testBase : Case :=
  { draftDishonored := true, requestedInstructionsSeasonably := true }

#guard mayDealWithGoods testBase
#guard !(mayDealWithGoods { testBase with draftDishonored := false })
#guard !(mayDealWithGoods { testBase with requestedInstructionsSeasonably := false })
#guard !(mayDealWithGoods { testBase with instructionsReceivedInReasonableTime := true })
#guard !(mayDealWithGoods {})
#guard lienAmountCents { testBase with actedOnGoods := true, reasonableExpensesCents := 5000 } = 5000
#guard lienAmountCents { testBase with actedOnGoods := false, reasonableExpensesCents := 5000 } = 0
#guard lienAmountCents { testBase with actedOnGoods := true, reasonableExpensesCents := 0 } = 0
#guard lienAmountCents { testBase with actedOnGoods := true, instructionsReceivedInReasonableTime := true, reasonableExpensesCents := 5000 } = 0
#guard lienAmountCents { actedOnGoods := true, reasonableExpensesCents := 1 } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions met (P01): dishonor, seasonable request, no instructions in reasonable time
#guard (mayDealWithGoods {draftDishonored := true, requestedInstructionsSeasonably := true} == true)

-- no dishonor (P01): requires dishonor
#guard (mayDealWithGoods {requestedInstructionsSeasonably := true} == false)

-- did not request instructions (P01): requires seasonable request
#guard (mayDealWithGoods {draftDishonored := true} == false)

-- instructions received in time (P01): only if it does not receive them
#guard (mayDealWithGoods {draftDishonored := true, requestedInstructionsSeasonably := true, instructionsReceivedInReasonableTime := true} == false)

-- nothing (P01): no conditions met
#guard (mayDealWithGoods {} == false)

-- lien for expenses (P02): lien for reasonable expenses of action under (a)
#guard (lienAmountCents {draftDishonored := true, requestedInstructionsSeasonably := true, actedOnGoods := true, reasonableExpensesCents := 12345} == 12345)

-- lien of one cent (P02): full expenses
#guard (lienAmountCents {draftDishonored := true, requestedInstructionsSeasonably := true, actedOnGoods := true, reasonableExpensesCents := 1} == 1)

-- lien zero expenses (P02): no expenses
#guard (lienAmountCents {draftDishonored := true, requestedInstructionsSeasonably := true, actedOnGoods := true, reasonableExpensesCents := 0} == 0)

-- permitted but did not act (P02): expenses must be incurred by action under (a)
#guard (lienAmountCents {draftDishonored := true, requestedInstructionsSeasonably := true, reasonableExpensesCents := 12345} == 0)

-- acted though instructions received (P01 P02): action not under (a)
#guard (lienAmountCents {draftDishonored := true, requestedInstructionsSeasonably := true, instructionsReceivedInReasonableTime := true, actedOnGoods := true, reasonableExpensesCents := 5000} == 0)

-- acted without dishonor (P01 P02): action not under (a)
#guard (lienAmountCents {requestedInstructionsSeasonably := true, actedOnGoods := true, reasonableExpensesCents := 5000} == 0)

-- acted without requesting instructions (P01 P02): action not under (a)
#guard (lienAmountCents {draftDishonored := true, actedOnGoods := true, reasonableExpensesCents := 5000} == 0)

end CaliforniaLaw.COM.S4504
