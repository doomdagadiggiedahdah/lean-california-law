/-!
# Civil Code § 1739.4

Status: **passed**

## The law

Stats. 1977, Ch. 69. In force from between 1977-01-01 and 1979-01-01 (exact day not in files).

**P01** (a) A person who offers or sells any political item in violation of this title shall be liable to the person purchasing such political item from him, who may sue to recover the consideration paid for the political item, with interest at the legal rate thereon, upon the tender of the political item.

**P02** (b) In any case in which a person knowingly offers or sells a political item in violation of this title, the person purchasing such political item may recover from the person who offers or sells such political item an amount equal to three times the amount required under subdivision (a).

**P03** (c) No action shall be maintained to enforce any liability under this section unless brought within one year after discovery of the violation upon which it is based and in no event more than three years after the political item was sold.
-/

/-!
## Choices made where the text is open

- (b) "an amount equal to three times the amount required under subdivision (a)": it is unclear whether the treble amount is in addition to or instead of the (a) amount. Not decided here, as the header says.
- (b) treble amount depends on the (a) amount, so I made it zero when there is no violation or no tender, even if the sale was knowing.
- (c) "within one year after discovery" is taken as at most 365 days and "not more than three years" as at most 1095 days, per the header; leap years are not handled.
- Header gap: the legal rate of interest is supplied as an already computed figure.
- Treble recovery for a knowing violation where the item was not tendered: (b) multiplies "the amount required under subdivision (a)", but does not say whether tender is a condition of (b).
-/

/-!
## Points a checker marked as unclear or missing

- P03 counts in years, but the code uses fixed day counts (365 and 1095). A three-year span that includes a leap day is 1096 days, and the code would wrongly bar a suit on day 1096 that is still within three years. The same goes for a one-year span with a leap day (366 days). The facts are in days, so a calendar date is not available. This is a modeling approximation, not a clear misreading.
- The code requires tender for the treble amount, because (b) is 'three times the amount required under subdivision (a)' and (a) is conditioned on tender. That is a fair reading. Whether (b) replaces or adds to (a) is left open.
-/

namespace CaliforniaLaw.CIV.S1739_4

/-- Facts about a purchase of a political item sold in violation of the title. -/
structure Case where
  /-- The seller offered or sold the political item in violation of the title (P01). -/
  soldInViolation : Bool := false
  /-- The seller did so knowingly (P02). -/
  knowing : Bool := false
  /-- The purchaser tenders the political item back (P01). -/
  itemTendered : Bool := false
  /-- Consideration paid for the item, in cents (P01). -/
  considerationCents : Nat := 0
  /-- Interest on the consideration at the legal rate, in cents, already computed (P01). -/
  interestCents : Nat := 0
  /-- Days from discovery of the violation to the date the action is brought (P03). -/
  daysFromDiscoveryToSuit : Nat := 0
  /-- Days from the sale of the item to the date the action is brought (P03); one year = 365 days, three years = 1095 days. -/
  daysFromSaleToSuit : Nat := 0
  deriving DecidableEq, Repr

/-- Cents recoverable under (a): consideration plus interest, 0 if no violation or no tender. Ignores the time limit and treble amount. -/
/- P01: "shall be liable to the person purchasing such political item from him, who may sue to recover the consideration paid for the political item,
   with interest at the legal rate thereon, upon the tender of the political item." -/
def basicRecoveryCents (c : Case) : Nat :=
  if c.soldInViolation && c.itemTendered then c.considerationCents + c.interestCents else 0

/-- Cents recoverable under (b): three times the (a) amount, only if the violation was knowing (0 otherwise). Whether it is in addition to or instead of (a) is not decided here. -/
/- P02: "In any case in which a person knowingly offers or sells a political item in violation of this title, the purchaser may recover ...
   an amount equal to three times the amount required under subdivision (a)." -/
def trebleRecoveryCents (c : Case) : Nat :=
  if c.knowing then 3 * basicRecoveryCents c else 0

/-- True when an action brought now is timely under (c): within one year after discovery and not more than three years after the sale. -/
/- P03: "No action shall be maintained ... unless brought within one year after discovery of the violation ... and in no event more than three years after the political item was sold." -/
def actionTimely (c : Case) : Bool :=
  decide (c.daysFromDiscoveryToSuit ≤ 365) && decide (c.daysFromSaleToSuit ≤ 1095)

def violation : Case :=
  { soldInViolation := true, itemTendered := true, considerationCents := 10000, interestCents := 500 }

#guard basicRecoveryCents violation = 10500
#guard basicRecoveryCents { violation with itemTendered := false } = 0
#guard basicRecoveryCents { violation with soldInViolation := false } = 0
#guard trebleRecoveryCents { violation with knowing := true } = 31500
#guard trebleRecoveryCents violation = 0
#guard trebleRecoveryCents { violation with knowing := true, itemTendered := false } = 0
#guard actionTimely {} = true
#guard actionTimely { daysFromDiscoveryToSuit := 365, daysFromSaleToSuit := 1095 } = true
#guard actionTimely { daysFromDiscoveryToSuit := 366, daysFromSaleToSuit := 400 } = false
#guard actionTimely { daysFromDiscoveryToSuit := 100, daysFromSaleToSuit := 1096 } = false
#guard actionTimely { daysFromDiscoveryToSuit := 364, daysFromSaleToSuit := 1094 } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- basic recovery (P01): consideration plus interest
#guard (basicRecoveryCents {soldInViolation := true, itemTendered := true, considerationCents := 10000, interestCents := 500} == 10500)

-- basic, no interest (P01): consideration only
#guard (basicRecoveryCents {soldInViolation := true, itemTendered := true, considerationCents := 2000, interestCents := 0} == 2000)

-- basic, no tender (P01): upon tender of the item
#guard (basicRecoveryCents {soldInViolation := true, itemTendered := false, considerationCents := 10000, interestCents := 500} == 0)

-- basic, no violation (P01): requires violation
#guard (basicRecoveryCents {soldInViolation := false, itemTendered := true, considerationCents := 10000, interestCents := 500} == 0)

-- treble, knowing (P02): 3 x 10500
#guard (trebleRecoveryCents {soldInViolation := true, knowing := true, itemTendered := true, considerationCents := 10000, interestCents := 500} == 31500)

-- treble, knowing, small (P02): 3 x 2001
#guard (trebleRecoveryCents {soldInViolation := true, knowing := true, itemTendered := true, considerationCents := 2000, interestCents := 1} == 6003)

-- treble, not knowing (P02): only knowing violations
#guard (trebleRecoveryCents {soldInViolation := true, knowing := false, itemTendered := true, considerationCents := 10000, interestCents := 500} == 0)

-- 365 days after discovery (P03): within one year
#guard (actionTimely {daysFromDiscoveryToSuit := 365, daysFromSaleToSuit := 365} == true)

-- 366 days after discovery (P03): beyond one year after discovery
#guard (actionTimely {daysFromDiscoveryToSuit := 366, daysFromSaleToSuit := 400} == false)

-- 364 days after discovery (P03): within one year
#guard (actionTimely {daysFromDiscoveryToSuit := 364, daysFromSaleToSuit := 364} == true)

-- 1095 days after sale (P03): not more than three years
#guard (actionTimely {daysFromDiscoveryToSuit := 10, daysFromSaleToSuit := 1095} == true)

-- 1096 days after sale (P03): more than three years after sale
#guard (actionTimely {daysFromDiscoveryToSuit := 10, daysFromSaleToSuit := 1096} == false)

-- 1094 days after sale (P03): within three years
#guard (actionTimely {daysFromDiscoveryToSuit := 10, daysFromSaleToSuit := 1094} == true)

-- same day (P03): immediately
#guard (actionTimely {daysFromDiscoveryToSuit := 0, daysFromSaleToSuit := 0} == true)

-- both limits exceeded (P03): both too late
#guard (actionTimely {daysFromDiscoveryToSuit := 400, daysFromSaleToSuit := 1200} == false)

-- discovery ok, sale at 1096 (P03): three-year outer limit governs
#guard (actionTimely {daysFromDiscoveryToSuit := 365, daysFromSaleToSuit := 1096} == false)

end CaliforniaLaw.CIV.S1739_4
