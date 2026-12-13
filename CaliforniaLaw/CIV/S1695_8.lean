/-!
# Civil Code § 1695.8

Status: **passed**

## The law

Stats. 2011, Ch. 15, Sec. 32 (AB 109, 2011-12 session). In force from 2011-10-01.

**P01** Any equity purchaser who violates any subdivision of Section 1695.6 or who engages in any practice which would operate as a fraud or deceit upon an equity seller shall, upon conviction, be punished by a fine of not more than twenty-five thousand dollars ($25,000), by imprisonment in the county jail for not more than one year, or pursuant to subdivision (h) of Section 1170 of the Penal Code, or
by both that fine and imprisonment for each violation.
-/

/-!
## Choices made where the text is open

- The cap is applied per convicted act and summed over acts. "For each violation" could also be read as applying only to the "both" option; I took it to apply to all options.
- One act that both violates 1695.6 and is fraud/deceit counts once (one act, one violation). Is that right?
- The alternative "or pursuant to subdivision (h) of Section 1170 of the Penal Code" (realignment sentencing in place of county jail) is not modelled; it has no field in the header.
- One year is taken as 365 days.
-/

/-!
## Points a checker marked as unclear or missing

- 'one year' is converted to 365 days per violation. A leap year is 366 days.
- The Penal Code 1170(h) imprisonment alternative is not modelled, and the doc says so.
-/

namespace CaliforniaLaw.CIV.S1695_8

/-- One act by an equity purchaser (P01). -/
structure Violation where
  /-- The act violates a subdivision of Section 1695.6 (P01). -/
  violatesSection1695_6 : Bool := false
  /-- The act is a practice that would operate as a fraud or deceit upon an equity seller (P01). -/
  fraudOrDeceit : Bool := false
  /-- The purchaser was convicted for this act (P01). -/
  convicted : Bool := false
  deriving DecidableEq, Repr

/-- The equity purchaser's acts (P01). -/
structure Case where
  /-- The person is an equity purchaser (P01). -/
  isEquityPurchaser : Bool := false
  /-- Each separate act; punishment is "for each violation" (P01). -/
  violations : List Violation := []
  deriving DecidableEq, Repr

/-- Helper: the act is punishable under this section: violates 1695.6 or is fraud/deceit,
and there was a conviction. -/
def punishable (v : Violation) : Bool :=
  (v.violatesSection1695_6 || v.fraudOrDeceit) && v.convicted

/-- Helper: number of punishable violations (zero unless an equity purchaser). -/
def punishableCount (c : Case) : Nat :=
  if c.isEquityPurchaser then (c.violations.filter punishable).length else 0

/-- Maximum total fine, in cents, that may be imposed across all convicted violations ($25,000 = 2,500,000 cents each). Counts only violations that are by an equity purchaser, are of Section 1695.6 or are fraud/deceit, and resulted in conviction. Does not cover other penalties. -/
/- "Any equity purchaser who violates any subdivision of Section 1695.6 or who engages in
any practice which would operate as a fraud or deceit upon an equity seller shall, upon
conviction, be punished by a fine of not more than twenty-five thousand dollars ($25,000)
... or by both that fine and imprisonment for each violation."
Reading: the cap is $25,000 per convicted violation, summed. -/
def maxFineCents (c : Case) : Nat :=
  punishableCount c * 2500000

/-- Maximum total county jail time, in days, across all convicted violations (one year = 365 days each). Does not cover Penal Code 1170(h) sentences. -/
/- "...by imprisonment in the county jail for not more than one year ... for each violation."
Reading: one year = 365 days per convicted violation, summed. -/
def maxCountyJailDays (c : Case) : Nat :=
  punishableCount c * 365

-- Tests
#guard maxFineCents {} = 0
#guard maxCountyJailDays {} = 0
#guard maxFineCents { isEquityPurchaser := true, violations := [{ violatesSection1695_6 := true, convicted := true }] } = 2500000
#guard maxCountyJailDays { isEquityPurchaser := true, violations := [{ violatesSection1695_6 := true, convicted := true }] } = 365
#guard maxFineCents { isEquityPurchaser := true, violations := [{ fraudOrDeceit := true, convicted := true }, { violatesSection1695_6 := true, convicted := true }] } = 5000000
#guard maxCountyJailDays { isEquityPurchaser := true, violations := [{ fraudOrDeceit := true, convicted := true }, { violatesSection1695_6 := true, convicted := true }] } = 730
#guard maxFineCents { isEquityPurchaser := true, violations := [{ violatesSection1695_6 := true }] } = 0
#guard maxFineCents { isEquityPurchaser := true, violations := [{ convicted := true }] } = 0
#guard maxFineCents { isEquityPurchaser := false, violations := [{ violatesSection1695_6 := true, convicted := true }] } = 0
#guard maxCountyJailDays { isEquityPurchaser := true, violations := [{ violatesSection1695_6 := true, fraudOrDeceit := true, convicted := true }] } = 365

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- one convicted 1695.6 violation fine (P01): $25,000
#guard (maxFineCents {isEquityPurchaser := true, violations := [{violatesSection1695_6 := true, convicted := true}]} == 2500000)

-- one convicted 1695.6 violation jail (P01): one year
#guard (maxCountyJailDays {isEquityPurchaser := true, violations := [{violatesSection1695_6 := true, convicted := true}]} == 365)

-- fraud conviction fine (P01): fraud or deceit
#guard (maxFineCents {isEquityPurchaser := true, violations := [{fraudOrDeceit := true, convicted := true}]} == 2500000)

-- fraud conviction jail (P01): one year
#guard (maxCountyJailDays {isEquityPurchaser := true, violations := [{fraudOrDeceit := true, convicted := true}]} == 365)

-- not convicted (P01): upon conviction
#guard (maxFineCents {isEquityPurchaser := true, violations := [{violatesSection1695_6 := true}]} == 0)

-- not convicted jail (P01): upon conviction
#guard (maxCountyJailDays {isEquityPurchaser := true, violations := [{fraudOrDeceit := true}]} == 0)

-- not equity purchaser (P01): applies to equity purchasers
#guard (maxFineCents {violations := [{violatesSection1695_6 := true, convicted := true}]} == 0)

-- not equity purchaser jail (P01): applies to equity purchasers
#guard (maxCountyJailDays {violations := [{fraudOrDeceit := true, convicted := true}]} == 0)

-- convicted of nothing listed (P01): no 1695.6 violation or fraud
#guard (maxFineCents {isEquityPurchaser := true, violations := [{convicted := true}]} == 0)

-- three violations, two counted fine (P01): 2 x 2,500,000
#guard (maxFineCents {isEquityPurchaser := true, violations := [{violatesSection1695_6 := true, convicted := true}, {fraudOrDeceit := true, convicted := true}, {violatesSection1695_6 := true}]} == 5000000)

-- three violations, two counted jail (P01): 2 x 365
#guard (maxCountyJailDays {isEquityPurchaser := true, violations := [{violatesSection1695_6 := true, convicted := true}, {fraudOrDeceit := true, convicted := true}, {violatesSection1695_6 := true}]} == 730)

-- act both 1695.6 and fraud counts once (P01): one act, one violation
#guard (maxFineCents {isEquityPurchaser := true, violations := [{violatesSection1695_6 := true, fraudOrDeceit := true, convicted := true}]} == 2500000)

-- no violations (P01): none
#guard (maxCountyJailDays {isEquityPurchaser := true} == 0)

-- three convicted fine (P01): 3 x 2,500,000
#guard (maxFineCents {isEquityPurchaser := true, violations := [{violatesSection1695_6 := true, convicted := true}, {violatesSection1695_6 := true, convicted := true}, {fraudOrDeceit := true, convicted := true}]} == 7500000)

-- three convicted jail (P01): 3 x 365
#guard (maxCountyJailDays {isEquityPurchaser := true, violations := [{violatesSection1695_6 := true, convicted := true}, {violatesSection1695_6 := true, convicted := true}, {fraudOrDeceit := true, convicted := true}]} == 1095)

end CaliforniaLaw.CIV.S1695_8
