/-!
# Civil Code § 1675

Status: **passed**

## The law

Stats. 2008, Ch. 665, Sec. 2 (AB 2020, 2007-08 session). In force from 2014-07-01.

**P01** (a) As used in this section, “residential property” means real property primarily consisting of a dwelling that meets both of the following requirements:

**P02** (1) The dwelling contains not more than four residential units.

**P03** (2) At the time the contract to purchase and sell the property is made, the buyer intends to occupy the dwelling or one of its units as his or her residence.

**P04** (b) A provision in a contract to purchase and sell residential property that provides that all or any part of a payment made by the buyer shall constitute liquidated damages to the seller upon the buyer’s failure to complete the purchase of the property is valid to the extent that payment in the form of cash or check, including a postdated check, is actually made if the provision satisfies the requirements of Sections 1677 and 1678 and either subdivision (c) or (d) of this section.

**P05** (c) If the amount actually paid pursuant to the liquidated damages provision does not exceed 3 percent of the purchase price, the provision is valid to the extent that payment is actually made unless the buyer establishes that the amount is unreasonable as liquidated damages.

**P06** (d) If the amount actually paid pursuant to the liquidated damages
provision exceeds 3 percent of the purchase price, the provision is invalid unless the party seeking to uphold the provision establishes that the amount actually paid is reasonable as liquidated damages.

**P07** (e) For the purposes of subdivisions (c) and (d), the reasonableness of an amount actually paid as liquidated damages shall be determined by taking into account both of the following:

**P08** (1) The circumstances existing at the time the contract was made.

**P09** (2) The price and other terms and circumstances of any subsequent sale or contract to sell and purchase the same property if the sale or contract is made within six months of the buyer’s default.

**P10** (f) (1) Notwithstanding either subdivision (c) or (d), for the initial sale of newly
constructed attached condominium units, as defined pursuant to Section 783, that involves the sale of an attached residential condominium unit located within a structure of 10 or more residential condominium units and the amount actually paid to the seller pursuant to the liquidated damages provision exceeds 3 percent of the purchase price of the residential unit in the transaction both of the following shall occur in the event of a buyer’s default:

**P11** (A) The seller shall perform an accounting of its costs and revenues related to and fairly allocable to the construction and sale of the residential unit within 60 calendar days after the final close of escrow of the sale of the unit within the structure.

**P12** (B) The accounting shall include any and all costs and revenues related to the construction and sale of the residential property and any delay caused by the buyer’s default.

**P13** The
seller shall make reasonable efforts to mitigate any damages arising from the default.

**P14** The seller shall refund to the buyer any amounts previously retained as liquidated damages in excess of the greater of either 3 percent of the originally agreed-upon purchase price of the residential property or the amount of the seller’s losses resulting from the buyer’s default, as calculated by the accounting.

**P15** (2) The refund shall be sent to the buyer’s last known address within 90 days after the final close of escrow of the sale or lease of all the residential condominium units within the structure.

**P16** (3) If the amount retained by the seller after the accounting does not exceed 3 percent of the purchase price, the amount is valid unless the buyer establishes that the amount is unreasonable as liquidated damages pursuant to subdivision (e).

**P17** (4) Subdivision (d) shall not apply to any dispute regarding the reasonableness of any amount retained as liquidated damages pursuant to this subdivision.

**P18** (5) Notwithstanding the time periods regarding the performance of the accounting set forth in paragraph (1), if a new qualified buyer has entered into a contract to purchase the residential property in question, the seller shall perform the accounting within 60 calendar days after a new qualified buyer has entered into a contract to purchase.

**P19** (6) As used in this subdivision, “structure” means either of the following:

**P20** (A) Improvements constructed on a common foundation.

**P21** (B) Improvements constructed by the same owner that must be constructed concurrently due to the design characteristics of
the improvements or physical characteristics of the property on which the improvements are located.

**P22** (7) As used in this subdivision, “new qualified buyer” means a buyer who either:

**P23** (A) Has been issued a loan commitment, which satisfies the purchase agreement loan contingency requirement, by an institutional lender to obtain a loan for an amount equal to the purchase price less any downpayment possessed by the buyer.

**P24** (B) Has contracted to pay a purchase price that is greater than or equal to the purchase price to be paid by the original buyer.

**P25** (g) This section shall become operative on July 1, 2014.
-/

/-!
## Choices made where the text is open

- The section gives no consequence for a late accounting or for failing to mitigate (P11, P13, P18). I did not let either change the amounts. accountingTimely is informational only.
- In the condo case, if the amount kept after the accounting is above 3 percent because losses are higher, I treat it as valid without any reasonableness test, since (f)(4) switches off (d). Please confirm.
- In the condo case, if the kept amount is 3 percent or less and the buyer establishes unreasonableness, I return 0 as the valid amount. refundDue follows the header's formula and does not change. Please confirm what refund applies then.
- 3 percent of the price in cents is rounded down to a whole cent when used as a cap. The 3 percent comparison itself is exact.
- "Greater of 3 percent or the seller's losses" is capped at the amount actually paid for the kept figure. I assumed the seller cannot keep more than was paid.
- Whether the subdivision (f) condo rule applies when the buyer has not defaulted is not clear. I require default, because P10 says "in the event of a buyer's default".
- If the 3 percent amount is paid in full, the (f) condo rule does not apply, because P10 says the amount "exceeds 3 percent". Please confirm.
- The condo rule applies only if the base requirements are met (residential property, provision present, Sections 1677 and 1678 satisfied). Please confirm.
- The "newQualifiedBuyerContracted" accounting period replaces the 60 days after close of escrow. I read (5) as an alternative that applies instead of (1).
- Cases where the buyer intends to occupy one unit of a multi-unit building, and the "primarily consisting of a dwelling" test, are taken from the header flags as given.
- Condo case where the amount kept after the accounting is 3 percent or less and the buyer established it is unreasonable (P16): it is not stated what amount, if any, the seller may then keep; left out.
- Condo case where the amount kept after the accounting exceeds 3 percent (losses larger): P16 covers only 3 percent or less, and P17 excludes (d); whether any reasonableness test applies is not stated. Tests assume no challenge was made.
- Effect on the kept amount or refund of the seller failing to mitigate (P13) or performing the accounting late (P11, P18); left out.
- Condo case where `buyerDefaulted` is false; left out.
- Whether (f) needs the property to be "residential property" under (a) and satisfy 1677/1678; tests always meet those.
- Fractional cents when 3 percent of the price is not a whole number; tests use prices where it is.
-/

/-!
## Points a checker marked as unclear or missing

- threePercentOfPrice rounds 3% of the price down to a whole cent for the keep cap, while the over/under-3% test is exact. For prices not divisible so that 3% is a whole cent, the seller keeps up to a fraction of a cent less than the words allow (e.g. price 101 cents, paid 4: words retain 3.03, code retains 3, refund 1 vs 0.97). Sub-cent amounts cannot be represented, so this is a rounding choice, not a counterexample.
- in the condo case where losses push the retained amount above 3%, the code keeps it with no reasonableness test; (f)(4) removes (d) and (f)(3) only addresses <=3%, so this is a fair reading.
- P11 measures the accounting from 'final close of escrow of the sale of the unit within the structure'; accountingTimely is informational and has no effect on amounts.
- no date field, so P25 (operative July 1, 2014) is not modelled; the reasonableness factors in (e) (P07-P09, including the six-month window) are folded into the input Bools.
-/

namespace CaliforniaLaw.CIV.S1675

/-- Facts about a residential property purchase contract with a liquidated damages provision (CIV 1675). Money in cents, time in days. -/
structure Case where
  /-- Real property primarily consists of a dwelling (P01). -/
  primarilyDwelling : Bool := true
  /-- Number of residential units in the dwelling (P02). -/
  residentialUnits : Nat := 1
  /-- At the time the contract was made, the buyer intended to occupy the dwelling or a unit as residence (P03). -/
  buyerIntendsToOccupy : Bool := false
  /-- The contract provides that a payment by the buyer is liquidated damages to the seller if the buyer fails to complete the purchase (P04). -/
  hasLiquidatedDamagesProvision : Bool := true
  /-- The provision satisfies Sections 1677 and 1678 (P04). -/
  satisfies1677And1678 : Bool := false
  /-- Purchase price in cents (P05). -/
  purchasePrice : Nat := 0
  /-- Amount actually paid in cash or by check (including a postdated check actually made) and claimed as liquidated damages, in cents (P04). -/
  amountActuallyPaid : Nat := 0
  /-- Amount is 3 percent or less: the buyer established the amount is unreasonable as liquidated damages, considering circumstances at contract time and any sale within six months of default (P05, P07-P09). -/
  buyerEstablishedUnreasonable : Bool := false
  /-- Amount over 3 percent: the party upholding the provision established the amount is reasonable, considering the same factors (P06-P09). -/
  sellerEstablishedReasonable : Bool := false
  /-- Initial sale of newly constructed attached condominium unit (P10). -/
  isInitialSaleNewAttachedCondo : Bool := false
  /-- Number of residential condominium units in the structure (P10). -/
  unitsInStructure : Nat := 0
  /-- The buyer defaulted (P10). -/
  buyerDefaulted : Bool := false
  /-- Seller's losses resulting from the buyer's default as calculated by the required accounting, in cents (P14). -/
  accountingLosses : Nat := 0
  /-- Seller made reasonable efforts to mitigate damages (P13). -/
  sellerMitigated : Bool := false
  /-- Condo case: after the accounting, the buyer established the retained amount is unreasonable under subdivision (e) (P16). -/
  buyerEstablishedUnreasonableAfterAccounting : Bool := false
  /-- Condo case: days after final close of escrow of the unit until the seller performs the accounting (P11). -/
  daysToAccounting : Nat := 0
  /-- A new qualified buyer entered a contract; if so, accounting is due 60 days after that contract (P18). -/
  newQualifiedBuyerContracted : Bool := false
  /-- Days from the new qualified buyer's contract to the accounting (P18). -/
  daysFromNewBuyerToAccounting : Nat := 0
  deriving DecidableEq, Repr

-- "'residential property' means real property primarily consisting of a dwelling that meets both
-- of the following requirements: (1) not more than four residential units; (2) at the time the
-- contract ... is made, the buyer intends to occupy the dwelling or one of its units as his or
-- her residence."
def residentialProperty (c : Case) : Bool :=
  c.primarilyDwelling && decide (c.residentialUnits ≤ 4) && c.buyerIntendsToOccupy

-- "(b) A provision in a contract to purchase and sell residential property that provides that
-- all or any part of a payment made by the buyer shall constitute liquidated damages ... is
-- valid to the extent that payment ... is actually made if the provision satisfies the
-- requirements of Sections 1677 and 1678 and either subdivision (c) or (d)."
def baseOk (c : Case) : Bool :=
  residentialProperty c && c.hasLiquidatedDamagesProvision && c.satisfies1677And1678

-- "(c) If the amount actually paid ... does not exceed 3 percent of the purchase price"
-- Exact test without rounding: paid * 100 <= 3 * price.
def withinThreePercent (c : Case) : Bool :=
  decide (c.amountActuallyPaid * 100 ≤ 3 * c.purchasePrice)

-- "(f)(1) Notwithstanding either subdivision (c) or (d), for the initial sale of newly
-- constructed attached condominium units ... within a structure of 10 or more residential
-- condominium units and the amount actually paid ... exceeds 3 percent of the purchase price ...
-- in the event of a buyer's default".
def condoSubdivisionF (c : Case) : Bool :=
  c.isInitialSaleNewAttachedCondo && decide (10 ≤ c.unitsInStructure)
    && c.buyerDefaulted && !withinThreePercent c

-- 3 percent of the price in cents, rounded down to a whole cent.
def threePercentOfPrice (c : Case) : Nat := 3 * c.purchasePrice / 100

-- "...in excess of the greater of either 3 percent of the originally agreed-upon purchase price
-- ... or the amount of the seller's losses resulting from the buyer's default, as calculated by
-- the accounting."
def keepCap (c : Case) : Nat := max (threePercentOfPrice c) c.accountingLosses

-- "(A) ... accounting ... within 60 calendar days after the final close of escrow" and
-- "(5) ... if a new qualified buyer has entered into a contract to purchase ..., the seller
-- shall perform the accounting within 60 calendar days after a new qualified buyer has entered
-- into a contract". Reading: (5) replaces the (1) period when it applies.
-- Informational only: the section states no consequence for a late accounting.
def accountingTimely (c : Case) : Bool :=
  if c.newQualifiedBuyerContracted then decide (c.daysFromNewBuyerToAccounting ≤ 60)
  else decide (c.daysToAccounting ≤ 60)

/-- Cents of the amount actually paid that the provision is valid for and the seller may keep as liquidated damages. 0 if the property is not residential property as defined, or the provision is invalid. Condo case (over 3 percent, 10 or more units): kept amount is capped at the greater of 3 percent of price or accounting losses. Does NOT include any refund timing. -/
-- (c) "... the provision is valid to the extent that payment is actually made unless the buyer
-- establishes that the amount is unreasonable as liquidated damages."
-- (d) "If the amount actually paid ... exceeds 3 percent of the purchase price, the provision is
-- invalid unless the party seeking to uphold the provision establishes that the amount actually
-- paid is reasonable".
-- (f)(3) "If the amount retained by the seller after the accounting does not exceed 3 percent
-- of the purchase price, the amount is valid unless the buyer establishes that the amount is
-- unreasonable"; (f)(4) "Subdivision (d) shall not apply" to the condo case, so a retained
-- amount above 3 percent (because of accounting losses) is kept without the (d) test.
def validLiquidatedAmount (c : Case) : Nat :=
  if !baseOk c then 0
  else if condoSubdivisionF c then
    let kept := min c.amountActuallyPaid (keepCap c)
    if decide (kept * 100 ≤ 3 * c.purchasePrice) && c.buyerEstablishedUnreasonableAfterAccounting
    then 0 else kept
  else if withinThreePercent c then
    (if c.buyerEstablishedUnreasonable then 0 else c.amountActuallyPaid)
  else
    (if c.sellerEstablishedReasonable then c.amountActuallyPaid else 0)

/-- Cents the seller must refund to the buyer in the condo case (subdivision (f)): amount paid over the greater of 3 percent of the price or accounting losses; 0 if subdivision (f) does not apply. -/
-- "The seller shall refund to the buyer any amounts previously retained as liquidated damages in
-- excess of the greater of either 3 percent of the originally agreed-upon purchase price ... or
-- the amount of the seller's losses ..., as calculated by the accounting."
-- Natural-number subtraction cannot go below 0.
def refundDue (c : Case) : Nat :=
  if baseOk c && condoSubdivisionF c then c.amountActuallyPaid - keepCap c else 0

def base : Case :=
  { buyerIntendsToOccupy := true, satisfies1677And1678 := true,
    purchasePrice := 10000000, amountActuallyPaid := 300000 }

def condo : Case :=
  { buyerIntendsToOccupy := true, satisfies1677And1678 := true,
    purchasePrice := 10000000, amountActuallyPaid := 500000,
    isInitialSaleNewAttachedCondo := true, unitsInStructure := 10,
    buyerDefaulted := true }

-- exactly 3 percent, one over, one under
#guard validLiquidatedAmount base == 300000
#guard validLiquidatedAmount { base with amountActuallyPaid := 300001 } == 0
#guard validLiquidatedAmount { base with amountActuallyPaid := 299999 } == 299999
#guard validLiquidatedAmount { base with amountActuallyPaid := 300001, sellerEstablishedReasonable := true } == 300001
#guard validLiquidatedAmount { base with buyerEstablishedUnreasonable := true } == 0
-- units: 4 ok, 5 not residential property
#guard validLiquidatedAmount { base with residentialUnits := 4 } == 300000
#guard validLiquidatedAmount { base with residentialUnits := 5 } == 0
#guard validLiquidatedAmount { base with buyerIntendsToOccupy := false } == 0
#guard validLiquidatedAmount { base with satisfies1677And1678 := false } == 0
-- condo case: losses above and below the 3 percent figure
#guard validLiquidatedAmount { condo with accountingLosses := 400000 } == 400000
#guard refundDue { condo with accountingLosses := 400000 } == 100000
#guard validLiquidatedAmount { condo with accountingLosses := 100000 } == 300000
#guard refundDue { condo with accountingLosses := 100000 } == 200000
#guard validLiquidatedAmount { condo with accountingLosses := 100000, buyerEstablishedUnreasonableAfterAccounting := true } == 0
-- 9 units: not the condo rule, so (d) applies
#guard validLiquidatedAmount { condo with unitsInStructure := 9 } == 0
#guard refundDue { condo with unitsInStructure := 9 } == 0
#guard refundDue base == 0
-- accounting days: 60 on time, 61 late
#guard accountingTimely { daysToAccounting := 60 } == true
#guard accountingTimely { daysToAccounting := 61 } == false
#guard accountingTimely { newQualifiedBuyerContracted := true, daysToAccounting := 90, daysFromNewBuyerToAccounting := 60 } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- paid exactly 3 percent, not challenged (P01 P02 P03 P04 P05): 3% of 10,000,000 = 300,000; does not exceed 3%, so (c) valid
#guard (validLiquidatedAmount {primarilyDwelling := true, residentialUnits := 1, buyerIntendsToOccupy := true, satisfies1677And1678 := true, purchasePrice := 10000000, amountActuallyPaid := 300000} == 300000)

-- paid exactly 3 percent, buyer proved unreasonable (P05): (c) valid unless buyer establishes unreasonable
#guard (validLiquidatedAmount {primarilyDwelling := true, residentialUnits := 1, buyerIntendsToOccupy := true, satisfies1677And1678 := true, purchasePrice := 10000000, amountActuallyPaid := 300000, buyerEstablishedUnreasonable := true} == 0)

-- paid one cent under 3 percent (P05): under 3%, (c)
#guard (validLiquidatedAmount {primarilyDwelling := true, residentialUnits := 1, buyerIntendsToOccupy := true, satisfies1677And1678 := true, purchasePrice := 10000000, amountActuallyPaid := 299999} == 299999)

-- paid one cent over 3 percent, seller did not prove reasonable (P06): exceeds 3%, invalid unless upholder establishes reasonable
#guard (validLiquidatedAmount {primarilyDwelling := true, residentialUnits := 1, buyerIntendsToOccupy := true, satisfies1677And1678 := true, purchasePrice := 10000000, amountActuallyPaid := 300001} == 0)

-- paid one cent over 3 percent, seller proved reasonable (P06): (d) satisfied
#guard (validLiquidatedAmount {primarilyDwelling := true, residentialUnits := 1, buyerIntendsToOccupy := true, satisfies1677And1678 := true, purchasePrice := 10000000, amountActuallyPaid := 300001, sellerEstablishedReasonable := true} == 300001)

-- four units (P02): not more than four units is residential property
#guard (validLiquidatedAmount {primarilyDwelling := true, residentialUnits := 4, buyerIntendsToOccupy := true, satisfies1677And1678 := true, purchasePrice := 10000000, amountActuallyPaid := 200000} == 200000)

-- five units (P02): more than four units: not residential property
#guard (validLiquidatedAmount {primarilyDwelling := true, residentialUnits := 5, buyerIntendsToOccupy := true, satisfies1677And1678 := true, purchasePrice := 10000000, amountActuallyPaid := 200000} == 0)

-- buyer did not intend to occupy (P03): not residential property
#guard (validLiquidatedAmount {primarilyDwelling := true, residentialUnits := 1, buyerIntendsToOccupy := false, satisfies1677And1678 := true, purchasePrice := 10000000, amountActuallyPaid := 200000} == 0)

-- not primarily a dwelling (P01): not residential property
#guard (validLiquidatedAmount {primarilyDwelling := false, residentialUnits := 1, buyerIntendsToOccupy := true, satisfies1677And1678 := true, purchasePrice := 10000000, amountActuallyPaid := 200000} == 0)

-- fails 1677 and 1678 (P04): (b) requires Sections 1677 and 1678
#guard (validLiquidatedAmount {primarilyDwelling := true, residentialUnits := 1, buyerIntendsToOccupy := true, satisfies1677And1678 := false, purchasePrice := 10000000, amountActuallyPaid := 200000} == 0)

-- condo 10 units, over 3 percent, losses above 3 percent (P10 P14 P17): greater of 300,000 and 400,000 is 400,000; (d) does not apply
#guard (validLiquidatedAmount {primarilyDwelling := true, residentialUnits := 1, buyerIntendsToOccupy := true, satisfies1677And1678 := true, purchasePrice := 10000000, amountActuallyPaid := 500000, isInitialSaleNewAttachedCondo := true, unitsInStructure := 10, buyerDefaulted := true, sellerMitigated := true, accountingLosses := 400000} == 400000)

-- condo 10 units, refund when losses above 3 percent (P10 P14): 500,000 - 400,000
#guard (refundDue {primarilyDwelling := true, residentialUnits := 1, buyerIntendsToOccupy := true, satisfies1677And1678 := true, purchasePrice := 10000000, amountActuallyPaid := 500000, isInitialSaleNewAttachedCondo := true, unitsInStructure := 10, buyerDefaulted := true, sellerMitigated := true, accountingLosses := 400000} == 100000)

-- condo 10 units, losses below 3 percent (P10 P14 P16): greater of 300,000 and 100,000 is 300,000; buyer did not prove unreasonable
#guard (validLiquidatedAmount {primarilyDwelling := true, residentialUnits := 1, buyerIntendsToOccupy := true, satisfies1677And1678 := true, purchasePrice := 10000000, amountActuallyPaid := 500000, isInitialSaleNewAttachedCondo := true, unitsInStructure := 10, buyerDefaulted := true, sellerMitigated := true, accountingLosses := 100000} == 300000)

-- condo 10 units, refund when losses below 3 percent (P14): 500,000 - 300,000
#guard (refundDue {primarilyDwelling := true, residentialUnits := 1, buyerIntendsToOccupy := true, satisfies1677And1678 := true, purchasePrice := 10000000, amountActuallyPaid := 500000, isInitialSaleNewAttachedCondo := true, unitsInStructure := 10, buyerDefaulted := true, sellerMitigated := true, accountingLosses := 100000} == 200000)

-- condo, losses exceed amount paid (P14): only the amount actually paid can be kept
#guard (validLiquidatedAmount {primarilyDwelling := true, residentialUnits := 1, buyerIntendsToOccupy := true, satisfies1677And1678 := true, purchasePrice := 10000000, amountActuallyPaid := 500000, isInitialSaleNewAttachedCondo := true, unitsInStructure := 10, buyerDefaulted := true, sellerMitigated := true, accountingLosses := 600000} == 500000)

-- condo, losses exceed amount paid, no refund (P14): nothing in excess of the greater amount
#guard (refundDue {primarilyDwelling := true, residentialUnits := 1, buyerIntendsToOccupy := true, satisfies1677And1678 := true, purchasePrice := 10000000, amountActuallyPaid := 500000, isInitialSaleNewAttachedCondo := true, unitsInStructure := 10, buyerDefaulted := true, sellerMitigated := true, accountingLosses := 600000} == 0)

-- condo 11 units, one cent over 3 percent, no losses: refund (P10 P14): 300,001 - 300,000
#guard (refundDue {primarilyDwelling := true, residentialUnits := 1, buyerIntendsToOccupy := true, satisfies1677And1678 := true, purchasePrice := 10000000, amountActuallyPaid := 300001, isInitialSaleNewAttachedCondo := true, unitsInStructure := 11, buyerDefaulted := true, sellerMitigated := true, accountingLosses := 0} == 1)

-- condo 9 units, over 3 percent, seller did not prove reasonable (P06 P10): under 10 units, (f) not applicable; (d) invalid
#guard (validLiquidatedAmount {primarilyDwelling := true, residentialUnits := 1, buyerIntendsToOccupy := true, satisfies1677And1678 := true, purchasePrice := 10000000, amountActuallyPaid := 500000, isInitialSaleNewAttachedCondo := true, unitsInStructure := 9, buyerDefaulted := true, sellerMitigated := true, accountingLosses := 400000} == 0)

-- condo 9 units, no refund under (f) (P10): structure of fewer than 10 units
#guard (refundDue {primarilyDwelling := true, residentialUnits := 1, buyerIntendsToOccupy := true, satisfies1677And1678 := true, purchasePrice := 10000000, amountActuallyPaid := 500000, isInitialSaleNewAttachedCondo := true, unitsInStructure := 9, buyerDefaulted := true, sellerMitigated := true, accountingLosses := 400000} == 0)

-- condo 9 units, seller proved reasonable (P06 P10): (d) satisfied
#guard (validLiquidatedAmount {primarilyDwelling := true, residentialUnits := 1, buyerIntendsToOccupy := true, satisfies1677And1678 := true, purchasePrice := 10000000, amountActuallyPaid := 500000, sellerEstablishedReasonable := true, isInitialSaleNewAttachedCondo := true, unitsInStructure := 9, buyerDefaulted := true, sellerMitigated := true, accountingLosses := 400000} == 500000)

-- condo 10 units, paid exactly 3 percent (P05 P10): does not exceed 3%: (c) applies
#guard (validLiquidatedAmount {primarilyDwelling := true, residentialUnits := 1, buyerIntendsToOccupy := true, satisfies1677And1678 := true, purchasePrice := 10000000, amountActuallyPaid := 300000, isInitialSaleNewAttachedCondo := true, unitsInStructure := 10, buyerDefaulted := true, sellerMitigated := true, accountingLosses := 0} == 300000)

-- condo 10 units, paid exactly 3 percent: no refund (P10): (f) needs more than 3%
#guard (refundDue {primarilyDwelling := true, residentialUnits := 1, buyerIntendsToOccupy := true, satisfies1677And1678 := true, purchasePrice := 10000000, amountActuallyPaid := 300000, isInitialSaleNewAttachedCondo := true, unitsInStructure := 10, buyerDefaulted := true, sellerMitigated := true, accountingLosses := 0} == 0)

-- ordinary sale, no refund (P10): not an initial sale of a new attached condo
#guard (refundDue {primarilyDwelling := true, residentialUnits := 1, buyerIntendsToOccupy := true, satisfies1677And1678 := true, purchasePrice := 10000000, amountActuallyPaid := 500000, sellerEstablishedReasonable := true, buyerDefaulted := true} == 0)

end CaliforniaLaw.CIV.S1675
