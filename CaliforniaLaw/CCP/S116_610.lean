/-!
# Code of Civil Procedure § 116.610

Status: **passed**

## The law

Stats. 2006, Ch. 167, Sec. 7 (AB 2618, 2005-06 session). In force from 2007-01-01.

**P01** (a) The small claims court shall give judgment for damages, or equitable relief, or both damages and equitable relief, within the jurisdictional limits stated in Sections 116.220, 116.221, and 116.231, and may make any orders as to time of payment or otherwise as the court deems just and equitable for the resolution of the dispute.

**P02** (b) The court may, at its discretion or on request of any party, continue the matter to a later date in order to permit and encourage the
parties to attempt resolution by informal or alternative means.

**P03** (c) The judgment shall include a determination whether the judgment resulted from a motor vehicle accident on a California highway caused by the defendant’s operation of a motor vehicle, or by the operation by some other individual, of a motor vehicle registered in the defendant’s name.

**P04** (d) If the defendant has filed a claim against the plaintiff, or if the judgment is against two or more defendants, the judgment, and the statement of decision if one is rendered, shall specify the basis for and the character and amount of the liability of each of the parties, including, in the case of multiple judgment debtors, whether the liability of each is joint or several.

**P05** (e) If specific property is referred to in the judgment, whether it be personal or real,
tangible or intangible, the property shall be identified with sufficient detail to permit efficient implementation or enforcement of the judgment.

**P06** (f) In an action against several defendants, the court may, in its discretion, render judgment against one or more of them, leaving the action to proceed against the others, whenever a several judgment is proper.

**P07** (g) (1) The prevailing party is entitled to the costs of the action, including the costs of serving the order for the appearance of the defendant.

**P08** (2) Notwithstanding paragraph (1) of this subdivision and subdivision (b) of Section 1032, the amount of the small claims court fee paid by a party pursuant to subdivision (c) of Section 116.230 that exceeds the amount that would have been paid if the party had paid the fee pursuant to subdivision

**P09** (b) of Section 116.230 shall not be recoverable as costs.

**P10** (h) When the court renders judgment, the clerk shall promptly deliver or mail notice of entry of the judgment to the parties, and shall execute a certificate of personal delivery or mailing and place it in the file.

**P11** (i) The notice of entry of judgment shall be on a form approved or adopted by the Judicial Council.
-/

/-!
## Choices made where the text is open

- P08 says "notwithstanding ... subdivision (b) of Section 1032", which is not in this source. I take otherCostsCents as already the amount recoverable under general law.
- If the fee paid is below the (b) fee, I count only the fee actually paid (the minimum of the two). Confirm.
-/

/-!
## Points a checker marked as unclear or missing

- subdivisions (a)-(f), (h), (i) (kinds of relief, continuance, motor-vehicle determination, liability specification, property identification, several judgments, notice of entry) are not modeled; only costs are computed.
-/

namespace CaliforniaLaw.CCP.S116_610

/-- Facts about costs in a small claims judgment (CCP 116.610). -/
structure Case where
  /-- P07 (g)(1): the claimant of costs is the prevailing party. -/
  isPrevailingParty : Bool := false
  /-- P07: costs of serving the order for the appearance of the defendant, in cents. -/
  serviceCostsCents : Nat := 0
  /-- P07: other costs of the action recoverable under general law, in cents. -/
  otherCostsCents : Nat := 0
  /-- P08: small claims court fee actually paid by the party under 116.230(c), in cents. -/
  feePaidCents : Nat := 0
  /-- P08, P09: the fee the party would have paid under 116.230(b), in cents. -/
  feeUnderSubdivisionBCents : Nat := 0
  deriving DecidableEq, Repr

/-- Total costs in cents the prevailing party may recover (P07-P09): service costs, other costs, and the fee up to the amount that would have been paid under 116.230(b); any excess of the fee paid over that amount is not recoverable. Zero if not the prevailing party. Does NOT cover judgment amount or other relief. -/
/- Law (P07): "The prevailing party is entitled to the costs of the action, including the costs of serving
   the order for the appearance of the defendant."
   (P08-P09): "Notwithstanding paragraph (1) ... the amount of the small claims court fee paid by a party
   pursuant to subdivision (c) of Section 116.230 that exceeds the amount that would have been paid if the
   party had paid the fee pursuant to subdivision (b) of Section 116.230 shall not be recoverable as costs."
   So the fee counts only up to the smaller of fee paid and the (b) fee. -/
def recoverableCostsCents (c : Case) : Nat :=
  if c.isPrevailingParty then
    c.serviceCostsCents + c.otherCostsCents + Nat.min c.feePaidCents c.feeUnderSubdivisionBCents
  else 0

-- Tests
#guard recoverableCostsCents {} == 0
#guard recoverableCostsCents { serviceCostsCents := 1000, otherCostsCents := 500, feePaidCents := 5000, feeUnderSubdivisionBCents := 3000 } == 0
#guard recoverableCostsCents { isPrevailingParty := true, serviceCostsCents := 1000, otherCostsCents := 500, feePaidCents := 5000, feeUnderSubdivisionBCents := 3000 } == 4500
#guard recoverableCostsCents { isPrevailingParty := true, feePaidCents := 3000, feeUnderSubdivisionBCents := 3000 } == 3000
#guard recoverableCostsCents { isPrevailingParty := true, feePaidCents := 3001, feeUnderSubdivisionBCents := 3000 } == 3000
#guard recoverableCostsCents { isPrevailingParty := true, feePaidCents := 2999, feeUnderSubdivisionBCents := 3000 } == 2999
#guard recoverableCostsCents { isPrevailingParty := true, feePaidCents := 0, feeUnderSubdivisionBCents := 3000 } == 0
#guard recoverableCostsCents { isPrevailingParty := true, serviceCostsCents := 1 } == 1
#guard recoverableCostsCents { isPrevailingParty := true, otherCostsCents := 700 } == 700

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- not prevailing (P07): only prevailing party gets costs
#guard (recoverableCostsCents {isPrevailingParty := false, serviceCostsCents := 2500, otherCostsCents := 1000, feePaidCents := 3000, feeUnderSubdivisionBCents := 3000} == 0)

-- fee paid exceeds subdivision b (P07 P08 P09): 2500+1000+3000; excess 4500 not recoverable
#guard (recoverableCostsCents {isPrevailingParty := true, serviceCostsCents := 2500, otherCostsCents := 1000, feePaidCents := 7500, feeUnderSubdivisionBCents := 3000} == 6500)

-- fee equal (P07 P08): no excess
#guard (recoverableCostsCents {isPrevailingParty := true, serviceCostsCents := 2500, otherCostsCents := 1000, feePaidCents := 3000, feeUnderSubdivisionBCents := 3000} == 6500)

-- fee one cent over (P08 P09): 1 cent excess not recoverable
#guard (recoverableCostsCents {isPrevailingParty := true, serviceCostsCents := 2500, otherCostsCents := 1000, feePaidCents := 3001, feeUnderSubdivisionBCents := 3000} == 6500)

-- fee one cent under (P07 P08): no excess; full fee recoverable
#guard (recoverableCostsCents {isPrevailingParty := true, serviceCostsCents := 2500, otherCostsCents := 1000, feePaidCents := 2999, feeUnderSubdivisionBCents := 3000} == 6499)

-- fee well under (P07 P08): no excess
#guard (recoverableCostsCents {isPrevailingParty := true, serviceCostsCents := 2500, otherCostsCents := 1000, feePaidCents := 2000, feeUnderSubdivisionBCents := 3000} == 5500)

-- service costs only (P07): service costs included
#guard (recoverableCostsCents {isPrevailingParty := true, serviceCostsCents := 2500} == 2500)

-- all zero prevailing (P07): nothing to recover
#guard (recoverableCostsCents {isPrevailingParty := true} == 0)

-- fee only, excess (P08 P09): capped at subdivision (b) amount
#guard (recoverableCostsCents {isPrevailingParty := true, feePaidCents := 10000, feeUnderSubdivisionBCents := 5000} == 5000)

-- not prevailing, fee only (P07): not prevailing
#guard (recoverableCostsCents {isPrevailingParty := false, feePaidCents := 5000, feeUnderSubdivisionBCents := 5000} == 0)

-- other costs only (P07): costs of the action
#guard (recoverableCostsCents {isPrevailingParty := true, otherCostsCents := 4321} == 4321)

-- fee b zero, fee paid (P08 P09): entire fee is excess
#guard (recoverableCostsCents {isPrevailingParty := true, serviceCostsCents := 100, feePaidCents := 5000, feeUnderSubdivisionBCents := 0} == 100)

end CaliforniaLaw.CCP.S116_610
