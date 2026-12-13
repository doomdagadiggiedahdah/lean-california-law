/-!
# Business and Professions Code § 17577.6

Status: **passed**

## The law

Stats. 1988, Ch. 1053, Sec. 10. In force from between 1988-01-01 and 1990-01-01 (exact day not in files).

**P01** (a) A buyer, lessee, or renter of a water treatment device may bring an action against any person who violates this article for the recovery of actual damages, exemplary damages, reasonable attorney’s fees and costs, and appropriate equitable relief.

**P02** (b) The rights and remedies provided in this article are in addition to, and not a limitation of, any other rights and remedies provided by law.

**P03** (c) Any action brought pursuant to this section shall be commenced within three years of the discovery by the
party of the alleged violation.

**P04** (d) Any waiver of this article shall be void and unenforceable as contrary to public policy.
-/

/-!
## Choices made where the text is open

- Discovery on 29 February: the third anniversary does not exist in a non-leap year. I compare against (year+3, 2, 29), so 28 Feb is in time and 1 Mar is late. Should 1 Mar count as the anniversary instead?
- "Within three years of the discovery": I treat the third anniversary itself as in time.
- Header gap: the section gives no date for when the "discovery" is judged (actual or constructive); the header supplies one discovery date as a fact.
- Whether the plaintiff may recover exemplary damages, fees and equitable relief on top of actual damages is not modelled (mayBringAction does not cover amounts).
- Discovery on February 29 and the anniversary in a non-leap year.
- Commencement dated before discovery.
-/

/-!
## Points a checker marked as unclear or missing

- For a 29 February discovery date, the code treats 28 February three years later as the last timely day, and 1 March as late. 'Within three years' does not settle the leap-day anniversary.
-/

namespace CaliforniaLaw.BPC.S17577_6

/-- A calendar date. -/
structure Date where
  /-- Year (P03). -/
  year : Nat := 0
  /-- Month, 1-12 (P03). -/
  month : Nat := 1
  /-- Day of month, 1-31 (P03). -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about one possible action under BPC 17577.6. -/
structure Case where
  /-- The plaintiff is a buyer, lessee or renter of a water treatment device (P01). -/
  plaintiffIsBuyerLesseeRenter : Bool := false
  /-- The defendant violated the article (P01). Whether a violation occurred is taken as a given fact. -/
  defendantViolatedArticle : Bool := false
  /-- The date the plaintiff discovered the alleged violation (P03). -/
  discoveryDate : Date := {}
  /-- The date the action was (or would be) commenced (P03). -/
  commencementDate : Date := {}
  /-- The plaintiff purportedly waived the article's protections (P04). -/
  waiverSigned : Bool := false
  deriving DecidableEq, Repr

-- Helper: a <= b in calendar order.
def dateLE (a b : Date) : Bool :=
  decide (a.year < b.year) ||
  (decide (a.year = b.year) &&
    (decide (a.month < b.month) || (decide (a.month = b.month) && decide (a.day ≤ b.day))))

/-- True if the action is commenced within three years of discovery of the violation (P03): commencement date is on or before the third anniversary of the discovery date. -/
-- "(c) Any action brought pursuant to this section shall be commenced within three years of the
-- discovery by the party of the alleged violation."
-- Reading: third anniversary = same month and day, three years later. For a 29 February
-- discovery date the anniversary is compared as (year+3, 2, 29), so 28 Feb is in time and
-- 1 Mar is not (listed in the open points above).
def actionIsTimely (c : Case) : Bool :=
  dateLE c.commencementDate
    { year := c.discoveryDate.year + 3, month := c.discoveryDate.month, day := c.discoveryDate.day }

/-- True if the plaintiff may bring and maintain the action for damages, fees and equitable relief (P01, P03, P04: any waiver is void). Does NOT cover the amount of recovery. -/
-- "(a) A buyer, lessee, or renter of a water treatment device may bring an action against any
-- person who violates this article ..." "(d) Any waiver of this article shall be void and
-- unenforceable as contrary to public policy." So waiverSigned has no effect.
def mayBringAction (c : Case) : Bool :=
  c.plaintiffIsBuyerLesseeRenter && c.defendantViolatedArticle && actionIsTimely c

-- Tests
def timelyCase : Case :=
  { plaintiffIsBuyerLesseeRenter := true, defendantViolatedArticle := true,
    discoveryDate := { year := 2020, month := 5, day := 10 },
    commencementDate := { year := 2023, month := 5, day := 10 } }

#guard actionIsTimely timelyCase
#guard actionIsTimely { timelyCase with commencementDate := { year := 2023, month := 5, day := 9 } }
#guard !actionIsTimely { timelyCase with commencementDate := { year := 2023, month := 5, day := 11 } }
#guard !actionIsTimely { timelyCase with commencementDate := { year := 2023, month := 6, day := 1 } }
#guard actionIsTimely { timelyCase with commencementDate := { year := 2020, month := 5, day := 10 } }
#guard mayBringAction timelyCase
#guard mayBringAction { timelyCase with waiverSigned := true }
#guard !mayBringAction { timelyCase with plaintiffIsBuyerLesseeRenter := false }
#guard !mayBringAction { timelyCase with defendantViolatedArticle := false }
#guard !mayBringAction { timelyCase with commencementDate := { year := 2023, month := 5, day := 11 } }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- exactly three years (P03): on the third anniversary
#guard (actionIsTimely {discoveryDate := {year := 2020, month := 3, day := 15}, commencementDate := {year := 2023, month := 3, day := 15}} == true)

-- one day before three years (P03): within three years
#guard (actionIsTimely {discoveryDate := {year := 2020, month := 3, day := 15}, commencementDate := {year := 2023, month := 3, day := 14}} == true)

-- one day after three years (P03): past three years
#guard (actionIsTimely {discoveryDate := {year := 2020, month := 3, day := 15}, commencementDate := {year := 2023, month := 3, day := 16}} == false)

-- next month after anniversary (P03): past three years
#guard (actionIsTimely {discoveryDate := {year := 2020, month := 3, day := 15}, commencementDate := {year := 2023, month := 4, day := 1}} == false)

-- four years later (P03): past three years
#guard (actionIsTimely {discoveryDate := {year := 2020, month := 3, day := 15}, commencementDate := {year := 2024, month := 1, day := 1}} == false)

-- one year later (P03): within three years
#guard (actionIsTimely {discoveryDate := {year := 2020, month := 3, day := 15}, commencementDate := {year := 2021, month := 6, day := 1}} == true)

-- buyer, violation, timely (P01 P03): all conditions met
#guard (mayBringAction {plaintiffIsBuyerLesseeRenter := true, defendantViolatedArticle := true, discoveryDate := {year := 2020, month := 3, day := 15}, commencementDate := {year := 2022, month := 1, day := 1}} == true)

-- waiver signed is void (P04): waiver void
#guard (mayBringAction {plaintiffIsBuyerLesseeRenter := true, defendantViolatedArticle := true, discoveryDate := {year := 2020, month := 3, day := 15}, commencementDate := {year := 2022, month := 1, day := 1}, waiverSigned := true} == true)

-- late action (P03): untimely
#guard (mayBringAction {plaintiffIsBuyerLesseeRenter := true, defendantViolatedArticle := true, discoveryDate := {year := 2020, month := 3, day := 15}, commencementDate := {year := 2023, month := 3, day := 16}} == false)

-- not a buyer (P01): only buyer, lessee or renter
#guard (mayBringAction {defendantViolatedArticle := true, discoveryDate := {year := 2020, month := 3, day := 15}, commencementDate := {year := 2022, month := 1, day := 1}} == false)

-- no violation (P01): action against violator only
#guard (mayBringAction {plaintiffIsBuyerLesseeRenter := true, discoveryDate := {year := 2020, month := 3, day := 15}, commencementDate := {year := 2022, month := 1, day := 1}} == false)

-- exactly three years, waiver signed (P03 P04): timely and waiver void
#guard (mayBringAction {plaintiffIsBuyerLesseeRenter := true, defendantViolatedArticle := true, discoveryDate := {year := 2020, month := 3, day := 15}, commencementDate := {year := 2023, month := 3, day := 15}, waiverSigned := true} == true)

end CaliforniaLaw.BPC.S17577_6
