/-!
# Civil Code § 1947.9

Status: **passed**

## The law

Stats. 2012, Ch. 243, Sec. 1 (AB 1925, 2011-12 session). In force from 2013-01-01.

**P01** (a) (1) Notwithstanding any local law to the contrary, for those units governed by the local rent stabilization ordinance in the City and County of San Francisco, levels of compensation for the temporary displacement of a tenant household for less than 20 days shall be limited to both of the following:

**P02** (A) Temporary housing and living expenses, of two hundred seventy-five
dollars ($275) per day per tenant household.

**P03** This limit may be adjusted annually by the city and county in an amount equal to the Consumer Price Index, beginning on January 1, 2014.

**P04** (B) Actual moving expenses if it is necessary to move the possessions of the tenant household.

**P05** (2) The landlord shall have the option to provide a comparable dwelling unit and pay any actual moving expenses, in lieu of the compensation specified in subparagraph (A) of paragraph (1).

**P06** The rental housing shall be comparable to the tenant household’s existing housing in location, size, number of bedrooms, accessibility, type, and quality of construction, and proximity to services and institutions upon which the displaced tenant household depends.

**P07** (b) This section shall not be construed to do any of the following:

**P08** (1) To terminate, interrupt, or amend, in any way, a tenancy subject to the lease provisions, or the rights and obligations of either party, including, but not limited to, the payment of rent.

**P09** (2) To create or affect any grounds for displacement or requirements of a landlord seeking temporary displacement, except the payment of relocation fees pursuant to subdivision (a) for displacement not exceeding 20 days.

**P10** (3) To affect the authority of a public entity that may regulate or monitor the basis for eviction.

**P11** (c) If a federal or state law regarding relocation compensation is also applicable to the temporary displacement, the tenant may elect to be compensated under those other provisions, and subdivision (a) shall be inapplicable.

**P12** (d) This section shall affect only levels of compensation for a temporary displacement of less than 20 days, and does not affect any other local procedures governing temporary relocation.
-/

/-!
## Choices made where the text is open

- Exactly 20 days: subdivision (a) says "less than 20 days" and (b)(2) says "not exceeding 20 days". The model uses less than 20 (20 days is outside). Which is right?
- The daily limit "may be adjusted" by the city; the model takes the figure in force as a fact and does not decide whether or how the CPI adjustment is made.
- Whether the comparable unit really is "comparable" (P06) is not modelled; only the landlord's election is a fact.
- "Limited to" is read as a cap: the housing result is days times the daily limit as the most the landlord can be required to pay.
- Landlord provides a comparable unit and actual moving expenses exist but moving was not "necessary": P05 says "pay any actual moving expenses" without the necessity condition of P04.
- Tenant marked as electing other law when no other federal or state law applies: an election under P11 requires another applicable law.
- Displacement of 0 days: whether there is a displacement at all.
-/

/-!
## Points a checker marked as unclear or missing

- P09 says 'not exceeding 20 days', but P01 and P12 say 'less than 20 days'. The code uses less than 20, which is a fair choice given that P01 and P12 are the operative provisions.
- Under the landlord's option (P05), the landlord pays 'any actual moving expenses' with no express necessity condition. The code still requires movingNecessary. Carrying P04's condition over is a fair reading.
- The CPI adjustment (P03) is entered by the user as dailyLimitCents, so the code cannot check whether a given adjustment is authorized (annual, CPI-equal, from 2014).
-/

namespace CaliforniaLaw.CIV.S1947_9

/-- Facts about one temporary displacement of a tenant household (CIV 1947.9). -/
structure Case where
  /-- The unit is governed by the local rent stabilization ordinance in the City and County of San Francisco (P01). -/
  sfRentOrdinanceUnit : Bool := false
  /-- Number of days the tenant household is temporarily displaced (P01, P09, P12). The section covers displacement of less than 20 days. -/
  daysDisplaced : Nat := 0
  /-- Per-day, per-household limit in cents on temporary housing and living expenses. Base is 27500 (= $275), which the city and county may adjust annually by CPI from 2014-01-01 (P02, P03). Put the figure in force here. -/
  dailyLimitCents : Nat := 27500
  /-- True if the unit-owner (landlord) elects to provide a comparable dwelling unit (P05, P06) instead of the per-day compensation. -/
  landlordProvidesComparableUnit : Bool := false
  /-- True if it is necessary to move the possessions of the tenant household (P04). -/
  movingNecessary : Bool := false
  /-- Actual moving expenses in cents incurred (P04, P05). -/
  actualMovingExpensesCents : Nat := 0
  /-- A federal or state law on relocation compensation also applies to this displacement (P11). -/
  otherLawApplies : Bool := false
  /-- The tenant has elected to be compensated under that other law (P11). -/
  tenantElectedOtherLaw : Bool := false
  deriving DecidableEq, Repr

/-- Maximum total, in cents, of temporary housing and living expenses the landlord can be required to pay under subdivision (a)(1)(A): days displaced times the daily limit. Result is 0 if the section does not apply (not an SF ordinance unit, 20 or more days, tenant elected other law) or the landlord provides a comparable unit instead. Does NOT cover moving expenses. -/
/- (a)(1) "...for those units governed by the local rent stabilization ordinance in the City and County of San Francisco, levels of compensation for the temporary displacement of a tenant household for less than 20 days shall be limited to both of the following: (A) Temporary housing and living expenses, of two hundred seventy-five dollars ($275) per day per tenant household."
   (a)(2) "The landlord shall have the option to provide a comparable dwelling unit and pay any actual moving expenses, in lieu of the compensation specified in subparagraph (A)".
   (c) "the tenant may elect to be compensated under those other provisions, and subdivision (a) shall be inapplicable."
   Reading: "less than 20 days" is used for the cut-off (exactly 20 days is outside). -/
def housingExpenseLimitCents (c : Case) : Nat :=
  let applies := c.sfRentOrdinanceUnit && decide (c.daysDisplaced < 20)
    && !(c.otherLawApplies && c.tenantElectedOtherLaw)
  if applies && !c.landlordProvidesComparableUnit then c.daysDisplaced * c.dailyLimitCents else 0

/-- Actual moving expenses, in cents, the landlord must pay under this section: the actual moving expenses if moving is necessary, and the section applies (including when a comparable unit is provided in lieu of housing compensation). 0 if the section does not apply or moving is not necessary. Does NOT cover housing and living expenses. -/
/- "(B) Actual moving expenses if it is necessary to move the possessions of the tenant household." Same applicability as above;
   a comparable unit replaces only (A), and the landlord still pays "any actual moving expenses". -/
def movingExpensesOwedCents (c : Case) : Nat :=
  let applies := c.sfRentOrdinanceUnit && decide (c.daysDisplaced < 20)
    && !(c.otherLawApplies && c.tenantElectedOtherLaw)
  if applies && c.movingNecessary then c.actualMovingExpensesCents else 0

#guard housingExpenseLimitCents { sfRentOrdinanceUnit := true, daysDisplaced := 19 } = 19 * 27500
#guard housingExpenseLimitCents { sfRentOrdinanceUnit := true, daysDisplaced := 20 } = 0
#guard housingExpenseLimitCents { sfRentOrdinanceUnit := true, daysDisplaced := 21 } = 0
#guard housingExpenseLimitCents { sfRentOrdinanceUnit := true, daysDisplaced := 1 } = 27500
#guard housingExpenseLimitCents { sfRentOrdinanceUnit := true, daysDisplaced := 0 } = 0
#guard housingExpenseLimitCents { sfRentOrdinanceUnit := false, daysDisplaced := 5 } = 0
#guard housingExpenseLimitCents { sfRentOrdinanceUnit := true, daysDisplaced := 5, dailyLimitCents := 30000 } = 150000
#guard housingExpenseLimitCents { sfRentOrdinanceUnit := true, daysDisplaced := 5, landlordProvidesComparableUnit := true } = 0
#guard housingExpenseLimitCents { sfRentOrdinanceUnit := true, daysDisplaced := 5, otherLawApplies := true, tenantElectedOtherLaw := true } = 0
#guard housingExpenseLimitCents { sfRentOrdinanceUnit := true, daysDisplaced := 5, otherLawApplies := true, tenantElectedOtherLaw := false } = 137500
#guard movingExpensesOwedCents { sfRentOrdinanceUnit := true, daysDisplaced := 5, movingNecessary := true, actualMovingExpensesCents := 40000 } = 40000
#guard movingExpensesOwedCents { sfRentOrdinanceUnit := true, daysDisplaced := 5, movingNecessary := false, actualMovingExpensesCents := 40000 } = 0
#guard movingExpensesOwedCents { sfRentOrdinanceUnit := true, daysDisplaced := 5, landlordProvidesComparableUnit := true, movingNecessary := true, actualMovingExpensesCents := 40000 } = 40000
#guard movingExpensesOwedCents { sfRentOrdinanceUnit := true, daysDisplaced := 20, movingNecessary := true, actualMovingExpensesCents := 40000 } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- SF, 5 days (P01 P02): 5 x 27500 = 137500
#guard (housingExpenseLimitCents {sfRentOrdinanceUnit := true, daysDisplaced := 5} == 137500)

-- SF, 19 days (P01 P02 P12): 19 x 27500 = 522500; less than 20 days
#guard (housingExpenseLimitCents {sfRentOrdinanceUnit := true, daysDisplaced := 19} == 522500)

-- SF, 20 days (P01 P12): section covers only less than 20 days
#guard (housingExpenseLimitCents {sfRentOrdinanceUnit := true, daysDisplaced := 20} == 0)

-- SF, 21 days (P01 P12): over the limit
#guard (housingExpenseLimitCents {sfRentOrdinanceUnit := true, daysDisplaced := 21} == 0)

-- SF, 1 day (P01 P02): one day at $275
#guard (housingExpenseLimitCents {sfRentOrdinanceUnit := true, daysDisplaced := 1} == 27500)

-- not SF unit (P01): only SF rent stabilization units
#guard (housingExpenseLimitCents {sfRentOrdinanceUnit := false, daysDisplaced := 5} == 0)

-- comparable unit instead (P05): comparable unit in lieu of (A) compensation
#guard (housingExpenseLimitCents {sfRentOrdinanceUnit := true, daysDisplaced := 5, landlordProvidesComparableUnit := true} == 0)

-- tenant elected other law (P11): subdivision (a) inapplicable
#guard (housingExpenseLimitCents {sfRentOrdinanceUnit := true, daysDisplaced := 5, otherLawApplies := true, tenantElectedOtherLaw := true} == 0)

-- other law applies, not elected (P01 P02 P11): only the election makes (a) inapplicable
#guard (housingExpenseLimitCents {sfRentOrdinanceUnit := true, daysDisplaced := 5, otherLawApplies := true} == 137500)

-- CPI-adjusted limit (P02 P03): 10 x 28000 = 280000
#guard (housingExpenseLimitCents {sfRentOrdinanceUnit := true, daysDisplaced := 10, dailyLimitCents := 28000} == 280000)

-- moving necessary (P04): actual moving expenses if necessary
#guard (movingExpensesOwedCents {sfRentOrdinanceUnit := true, daysDisplaced := 5, movingNecessary := true, actualMovingExpensesCents := 50000} == 50000)

-- moving not necessary (P04): only if necessary to move possessions
#guard (movingExpensesOwedCents {sfRentOrdinanceUnit := true, daysDisplaced := 5, movingNecessary := false, actualMovingExpensesCents := 50000} == 0)

-- comparable unit plus moving (P05): comparable unit and pay actual moving expenses
#guard (movingExpensesOwedCents {sfRentOrdinanceUnit := true, daysDisplaced := 5, landlordProvidesComparableUnit := true, movingNecessary := true, actualMovingExpensesCents := 50000} == 50000)

-- moving, 19 days (P04 P12): under 20 days
#guard (movingExpensesOwedCents {sfRentOrdinanceUnit := true, daysDisplaced := 19, movingNecessary := true, actualMovingExpensesCents := 12345} == 12345)

-- moving, 20 days (P01 P12): not less than 20 days
#guard (movingExpensesOwedCents {sfRentOrdinanceUnit := true, daysDisplaced := 20, movingNecessary := true, actualMovingExpensesCents := 50000} == 0)

-- moving, not SF (P01): section does not apply
#guard (movingExpensesOwedCents {sfRentOrdinanceUnit := false, daysDisplaced := 5, movingNecessary := true, actualMovingExpensesCents := 50000} == 0)

-- moving, elected other law (P11): subdivision (a) inapplicable
#guard (movingExpensesOwedCents {sfRentOrdinanceUnit := true, daysDisplaced := 5, movingNecessary := true, actualMovingExpensesCents := 50000, otherLawApplies := true, tenantElectedOtherLaw := true} == 0)

end CaliforniaLaw.CIV.S1947_9
