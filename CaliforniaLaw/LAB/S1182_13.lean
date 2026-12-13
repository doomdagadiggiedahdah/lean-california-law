/-!
# Labor Code § 1182.13

Status: **passed**

## The law

Stats. 2006, Ch. 230, Sec. 2 (AB 1835, 2005-06 session). In force from 2007-01-01.

**P01** (a) The Department of Industrial Relations shall adjust upwards the permissible meals and lodging credits by the same percentage as the increase in the minimum wage made pursuant to Section 1182.12.

**P02** (b) The Department of Industrial Relations shall amend and republish the Industrial Welfare Commission’s wage orders to be consistent with this section and Section 1182.12.

**P03** The department shall make no other changes to the wage orders of the Industrial Welfare Commission that are in existence on the effective date of this section.

**P04** The department shall meet the requirements set forth in Section 1183.

**P05** (c) Every employer that is subject to an amended republished order under this section shall post a copy of the order and keep it posted in a conspicuous location frequented by employees during the hours of the workday as required by Section 1183.

**P06** (d) Wage orders that are amended and republished as required under this section shall be final and conclusive for all purposes and dispositive of all pending petitions before the Industrial Welfare Commission as of the effective date of the act adding this section.

**P07** Any amendment and republication pursuant to this section shall be exempt from the rulemaking provisions of the Administrative Procedure Act (Chapter 3.5 (commencing with Section 11340) of Part 1 of Division 3 of Title 2 of the Government Code), and from the procedures set forth in Sections 1177, 1178.5, 1181, 1182, and 1182.1.
-/

/-!
## Choices made where the text is open

- The section does not say how to round the adjusted credit; the model rounds down to whole cents. A person should confirm the rounding rule.
- "The same percentage as the increase" is read as credit * new / old (proportional scaling). A person should confirm this is the intended calculation.
- If the minimum wage did not increase, the section does not say what happens; the model leaves the credit unchanged.
- Whether the credit has a separate cap or table in the wage orders is not in this section and not modelled.
- Rounding when credit * new / old is not a whole number of cents: the section gives no rounding rule.
- Old minimum wage of 0: a percentage increase from zero is undefined in the section.
-/

/-!
## Points a checker marked as unclear or missing

- P01 gives no rounding rule. The code rounds down to whole cents, so 1004 * 900 / 800 = 1129.5 becomes 1129, where rounding to nearest would give 1130. That is a fair choice where the text is silent.
- P01 says nothing about an old minimum wage of 0, where no percentage can be computed. Leaving the credit unchanged is reasonable. A drop or no change in the minimum wage leaves the credit unchanged, which matches 'adjust upwards'.
- P02-P07 (republication, no other changes, Section 1183, employer posting, finality, APA exemption) are not modeled. The code says so.
-/

namespace CaliforniaLaw.LAB.S1182_13

/-- Facts for adjusting a meal or lodging credit (Labor Code 1182.13). Money in cents. -/
structure Case where
  /-- The existing permissible meal or lodging credit, in cents (P01). -/
  currentCreditCents : Nat := 0
  /-- Minimum wage per hour in cents before the increase under Section 1182.12 (P01). -/
  oldMinimumWageCents : Nat := 0
  /-- Minimum wage per hour in cents after the increase under Section 1182.12 (P01). -/
  newMinimumWageCents : Nat := 0
  deriving DecidableEq, Repr

/-- The adjusted credit in cents: current credit raised by the same percentage as the minimum wage increase, i.e. credit * new / old, rounded down to whole cents (the section gives no rounding rule). If the old minimum wage is 0, or the new is not higher, the credit is unchanged. Does NOT cover posting duties or republication. -/
-- "shall adjust upwards the permissible meals and lodging credits by the same percentage as
-- the increase in the minimum wage"
-- Rounding down is our choice (the section is silent).
def adjustedCreditCents (c : Case) : Nat :=
  if c.oldMinimumWageCents = 0 ∨ c.newMinimumWageCents ≤ c.oldMinimumWageCents then
    c.currentCreditCents
  else
    c.currentCreditCents * c.newMinimumWageCents / c.oldMinimumWageCents

#guard adjustedCreditCents ({ currentCreditCents := 1000, oldMinimumWageCents := 800, newMinimumWageCents := 900 } : Case) = 1125
#guard adjustedCreditCents ({ currentCreditCents := 1001, oldMinimumWageCents := 800, newMinimumWageCents := 900 } : Case) = 1126
#guard adjustedCreditCents ({ currentCreditCents := 1000, oldMinimumWageCents := 800, newMinimumWageCents := 800 } : Case) = 1000
#guard adjustedCreditCents ({ currentCreditCents := 1000, oldMinimumWageCents := 800, newMinimumWageCents := 801 } : Case) = 1001
#guard adjustedCreditCents ({ currentCreditCents := 1000, oldMinimumWageCents := 800, newMinimumWageCents := 700 } : Case) = 1000
#guard adjustedCreditCents ({ currentCreditCents := 1000, oldMinimumWageCents := 0, newMinimumWageCents := 900 } : Case) = 1000
#guard adjustedCreditCents ({ currentCreditCents := 0, oldMinimumWageCents := 800, newMinimumWageCents := 900 } : Case) = 0
#guard adjustedCreditCents ({ currentCreditCents := 500, oldMinimumWageCents := 1000, newMinimumWageCents := 2000 } : Case) = 1000
#guard adjustedCreditCents ({} : Case) = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 10 percent increase (P01): 1000 * 1100 / 1000 = 1100
#guard (adjustedCreditCents {currentCreditCents := 1000, oldMinimumWageCents := 1000, newMinimumWageCents := 1100} == 1100)

-- no increase in wage (P01): 0 percent increase leaves credit unchanged
#guard (adjustedCreditCents {currentCreditCents := 1000, oldMinimumWageCents := 1000, newMinimumWageCents := 1000} == 1000)

-- wage goes down (P01): adjustment is only upwards and only by an increase
#guard (adjustedCreditCents {currentCreditCents := 1000, oldMinimumWageCents := 1000, newMinimumWageCents := 900} == 1000)

-- one cent increase (P01): 0.1 percent increase: 1000 * 1001 / 1000 = 1001
#guard (adjustedCreditCents {currentCreditCents := 1000, oldMinimumWageCents := 1000, newMinimumWageCents := 1001} == 1001)

-- 25 percent from 800 to 1000 (P01): 2000 * 1000 / 800 = 2500
#guard (adjustedCreditCents {currentCreditCents := 2000, oldMinimumWageCents := 800, newMinimumWageCents := 1000} == 2500)

-- 25 percent from 1200 to 1500 (P01): 1500 * 1500 / 1200 = 1875
#guard (adjustedCreditCents {currentCreditCents := 1500, oldMinimumWageCents := 1200, newMinimumWageCents := 1500} == 1875)

-- doubling (P01): 100 percent increase
#guard (adjustedCreditCents {currentCreditCents := 5000, oldMinimumWageCents := 1000, newMinimumWageCents := 2000} == 10000)

-- zero credit (P01): a percentage of zero is zero
#guard (adjustedCreditCents {currentCreditCents := 0, oldMinimumWageCents := 1000, newMinimumWageCents := 1200} == 0)

-- 1500 to 1600 (P01): 3000 * 1600 / 1500 = 3200
#guard (adjustedCreditCents {currentCreditCents := 3000, oldMinimumWageCents := 1500, newMinimumWageCents := 1600} == 3200)

-- 1600 to 1650 (P01): 4000 * 1650 / 1600 = 4125
#guard (adjustedCreditCents {currentCreditCents := 4000, oldMinimumWageCents := 1600, newMinimumWageCents := 1650} == 4125)

-- 1200 to 1600 (P01): 900 * 1600 / 1200 = 1200
#guard (adjustedCreditCents {currentCreditCents := 900, oldMinimumWageCents := 1200, newMinimumWageCents := 1600} == 1200)

-- credit decrease with small wage (P01): one cent under no change: no upward adjustment
#guard (adjustedCreditCents {currentCreditCents := 700, oldMinimumWageCents := 1000, newMinimumWageCents := 999} == 700)

end CaliforniaLaw.LAB.S1182_13
