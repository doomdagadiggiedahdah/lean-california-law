/-!
# Civil Code § 1677

Status: **passed**

## The law

Stats. 1977, Ch. 198. In force from between 1977-01-01 and 1979-01-01 (exact day not in files).

**P01** A provision in a contract to purchase and sell real property liquidating the damages to the seller if the buyer fails to complete the purchase of the property is invalid unless:

**P02** (a) The provision is separately signed or initialed by each party to the contract; and

**P03** (b) If the provision is included in a printed contract, it is set out either in at least 10-point bold type or in contrasting red print in at least eight-point bold type.
-/

/-!
## Choices made where the text is open

- Does "at least eight-point bold type" in the red-print limb require the red print to be bold too? I assumed yes.
- If a provision is outside this section's scope (isCoveredProvision false), I return true, meaning this section does not invalidate it. Please confirm.
- "Separately signed or initialed by each party" is modelled as a single yes/no flag.
- `isCoveredProvision := false`: the section does not reach the provision, and it is not clear whether `meetsRequirements` should then be true or false; left out.
-/

/-!
## Points a checker marked as unclear or missing

- the code requires bold in the red-print limb ('contrasting red print in at least eight-point bold type'); this matches the plain text.
-/

namespace CaliforniaLaw.CIV.S1677

/-- Facts about a liquidated damages provision in a real property sale contract (CIV 1677). -/
structure Case where
  /-- The contract is one to purchase and sell real property, and the provision liquidates damages to the seller if the buyer fails to complete the purchase (P01). -/
  isCoveredProvision : Bool := true
  /-- The provision is separately signed or initialed by each party to the contract (P02). -/
  separatelySignedByEachParty : Bool := false
  /-- The provision is included in a printed contract (P03). -/
  inPrintedContract : Bool := true
  /-- Type size in points of the provision (P03). -/
  pointSize : Nat := 0
  /-- The provision is in bold type (P03). -/
  isBold : Bool := false
  /-- The provision is in contrasting red print (P03). -/
  isContrastingRed : Bool := false
  deriving DecidableEq, Repr

/-- Type test for printed contracts: bold at least 10-point, or contrasting red bold at least 8-point. -/
-- "(b) If the provision is included in a printed contract, it is set out either in at least
-- 10-point bold type or in contrasting red print in at least eight-point bold type."
-- Reading: "bold type" in the red limb is also required (plainest, matches header).
def typeOk (c : Case) : Bool :=
  (c.isBold && decide (10 ≤ c.pointSize))
    || (c.isContrastingRed && c.isBold && decide (8 ≤ c.pointSize))

/-- True if the provision meets both requirements of this section (P02 and P03: bold at least 10-point, or contrasting red bold at least 8-point; the type rule applies only to printed contracts).
False means the provision is invalid under this section. True does NOT make it valid under Section 1671(b) or 1676. -/
-- "A provision in a contract to purchase and sell real property liquidating the damages to the
-- seller if the buyer fails to complete the purchase of the property is invalid unless:
-- (a) The provision is separately signed or initialed by each party to the contract; and
-- (b) If the provision is included in a printed contract, ..."
-- Both (a) AND (b) are needed. A provision outside the section's scope is not made invalid by it.
def meetsRequirements (c : Case) : Bool :=
  if c.isCoveredProvision then
    c.separatelySignedByEachParty && (!c.inPrintedContract || typeOk c)
  else true

def good : Case := { separatelySignedByEachParty := true, pointSize := 10, isBold := true }

#guard meetsRequirements good == true
#guard meetsRequirements { good with pointSize := 9 } == false
#guard meetsRequirements { good with pointSize := 11 } == true
#guard meetsRequirements { good with isBold := false } == false
#guard meetsRequirements { good with separatelySignedByEachParty := false } == false
#guard meetsRequirements { good with pointSize := 8, isContrastingRed := true } == true
#guard meetsRequirements { good with pointSize := 7, isContrastingRed := true } == false
#guard meetsRequirements { good with pointSize := 8, isContrastingRed := true, isBold := false } == false
#guard meetsRequirements { good with inPrintedContract := false, pointSize := 0, isBold := false } == true
#guard meetsRequirements { good with inPrintedContract := false, separatelySignedByEachParty := false } == false
#guard meetsRequirements { isCoveredProvision := false } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- signed, printed, bold 10-point (P02 P03): exactly at 10-point bold
#guard (meetsRequirements {separatelySignedByEachParty := true, inPrintedContract := true, pointSize := 10, isBold := true} == true)

-- signed, printed, bold 9-point, not red (P03): one under 10-point and not red
#guard (meetsRequirements {separatelySignedByEachParty := true, inPrintedContract := true, pointSize := 9, isBold := true} == false)

-- signed, printed, bold 11-point (P03): over 10-point bold
#guard (meetsRequirements {separatelySignedByEachParty := true, inPrintedContract := true, pointSize := 11, isBold := true} == true)

-- red bold 8-point (P03): exactly at 8-point red bold
#guard (meetsRequirements {separatelySignedByEachParty := true, inPrintedContract := true, pointSize := 8, isBold := true, isContrastingRed := true} == true)

-- red bold 7-point (P03): one under 8-point
#guard (meetsRequirements {separatelySignedByEachParty := true, inPrintedContract := true, pointSize := 7, isBold := true, isContrastingRed := true} == false)

-- red bold 9-point (P03): over 8-point red bold, though under 10
#guard (meetsRequirements {separatelySignedByEachParty := true, inPrintedContract := true, pointSize := 9, isBold := true, isContrastingRed := true} == true)

-- red not bold 12-point (P03): both options require bold type
#guard (meetsRequirements {separatelySignedByEachParty := true, inPrintedContract := true, pointSize := 12, isBold := false, isContrastingRed := true} == false)

-- not bold 14-point black (P03): 10-point option requires bold
#guard (meetsRequirements {separatelySignedByEachParty := true, inPrintedContract := true, pointSize := 14, isBold := false, isContrastingRed := false} == false)

-- printed bold 10 but not signed (P02): must be separately signed or initialed
#guard (meetsRequirements {separatelySignedByEachParty := false, inPrintedContract := true, pointSize := 10, isBold := true} == false)

-- not printed, signed, no type facts (P02 P03): type rule only applies to printed contracts
#guard (meetsRequirements {separatelySignedByEachParty := true, inPrintedContract := false, pointSize := 0} == true)

-- not printed, not signed (P02): signature rule applies to every contract
#guard (meetsRequirements {separatelySignedByEachParty := false, inPrintedContract := false, pointSize := 12, isBold := true} == false)

-- not printed, signed, red bold 7-point (P03): type size irrelevant if not printed
#guard (meetsRequirements {separatelySignedByEachParty := true, inPrintedContract := false, pointSize := 7, isBold := true, isContrastingRed := true} == true)

-- red bold 10-point (P03): meets both options
#guard (meetsRequirements {separatelySignedByEachParty := true, inPrintedContract := true, pointSize := 10, isBold := true, isContrastingRed := true} == true)

-- printed default (0 point, not bold), signed (P03): printed by default; no qualifying type
#guard (meetsRequirements {separatelySignedByEachParty := true} == false)

-- red bold 8 but unsigned (P02 P03): both requirements needed
#guard (meetsRequirements {separatelySignedByEachParty := false, inPrintedContract := true, pointSize := 8, isBold := true, isContrastingRed := true} == false)

end CaliforniaLaw.CIV.S1677
