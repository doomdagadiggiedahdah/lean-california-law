/-!
# Vehicle Code § 22429

Status: **passed**

## The law

Stats. 2023, Ch. 808, Sec. 4 (AB 645, 2023-24 session). In force from 2024-01-01.

**P01** (a) A designated jurisdiction shall offer a diversion program for indigent speed safety system violation recipients, to perform community service in lieu of paying the penalty for a speed system violation.

**P02** (b) A designated jurisdiction shall offer the ability for indigent speed safety system violation recipients to pay applicable fines and penalties over a period of time under a payment plan with monthly installments of no more than twenty-five dollars ($25) and shall limit the
processing fee to participate in a payment plan to five dollars ($5) or less.

**P03** (c) Notwithstanding subdivisions (a) and (b), a designated jurisdiction shall reduce the applicable fines and penalties by 80 percent for indigent persons, and by 50 percent for individuals up to 250 percent above the federal poverty level.

**P04** (d) The person may demonstrate that they are indigent or make up to 250 percent above the poverty level or less by providing either of the following information, as applicable:

**P05** (1) Proof of income from a pay stub or another form of proof of earnings, such as a bank statement, that shows that the person meets the income criteria set forth in subdivision (b) of Section 68632 of the Government Code, subject to
review and approval by the processing agency or its designee.

**P06** The processing agency or its designee shall not unreasonably withhold its approval.

**P07** (2) Proof of receipt of benefits under the programs described in subdivision (a) of Section 68632 of the Government Code, including, but not limited to, an electronic benefits transfer card or another card, subject to review and approval by the processing agency.

**P08** The processing agency or its designee shall not unreasonably withhold its approval.
-/

/-!
## Choices made where the text is open

- P03: "up to 250 percent above the federal poverty level" could mean income up to 250% of the poverty level or up to 350% (250% above). The header fact does not settle it; I just use the Bool.
- P03: "Notwithstanding subdivisions (a) and (b)" – unclear whether the reduction replaces the payment plan and community service options or applies on top of them. I kept the plan caps (P02) independent of the reduction.
- P03: "reduce by 80 percent" with rounding: I round the amount owed down (penalty*20/100), as the header says.
- P04: the text mentions "indigent or ... 250 percent" and cites Gov. Code 68632(b) criteria, which are not in this section; the facts are taken from the header.
- P01: diversion/community service is not modelled (no header function).
- P05-P08: whether approval was "unreasonably withheld" is left to a court; folded into the header facts.
- Header: the 50 percent tier is not limited to payment plans; no fact says whether the person is the "recipient" of a violation, assumed true.
- Rounding when the reduction is not a whole number of cents (e.g. indigent penalty of 1 cent): "rounded down" could apply to the amount owed (0) or to the reduction (leaving 1).
- A case with both isIndigent and incomeUpTo250AbovePoverty true: the header says not to set both, so the result is not stated.
-/

/-!
## Points a checker marked as unclear or missing

- amounts owed are rounded down to the cent, which favors the person. The section says nothing about rounding.
- 'up to 250 percent above the federal poverty level' could mean income up to 250% of the poverty level or up to 350% of it. The code takes this as an input Bool, so it does not decide the question.
- the start date (2024-01-01) is not modeled. Proof and approval (P04-P08) are folded into the input Bools, so the rule that approval may not be unreasonably withheld cannot be tested.
-/

namespace CaliforniaLaw.VEH.S22429

/-- One person who received a speed safety system violation (P01-P08). -/
structure Case where
  /-- The jurisdiction is a designated jurisdiction under the speed safety system program (P01). -/
  designatedJurisdiction : Bool := true
  /-- Applicable fines and penalties before any reduction, in cents (P03). -/
  penaltyCents : Nat := 0
  /-- The person is indigent, shown by qualifying proof (pay stub/earnings proof meeting Gov. Code 68632(b) income criteria, or proof of benefits under Gov. Code 68632(a)) that was approved (P01, P03, P04-P08). -/
  isIndigent : Bool := false
  /-- The person is not indigent but has income up to 250 percent above the federal poverty level, shown by approved proof (P03, P04-P08). Set false if isIndigent is true. -/
  incomeUpTo250AbovePoverty : Bool := false
  deriving DecidableEq, Repr

/-- Amount owed, in cents, after the mandatory reduction in (c): 80 percent off for indigent persons, 50 percent off for others up to 250 percent above poverty, no reduction otherwise (rounded down). Returns the full penalty if the jurisdiction is not designated. Does not cover payment plans or community service. -/
-- P03: "a designated jurisdiction shall reduce the applicable fines and penalties by 80 percent
-- for indigent persons, and by 50 percent for individuals up to 250 percent above the federal poverty level."
-- Amount owed is rounded down. Indigent takes precedence over the 50 percent tier.
def amountDueCents (c : Case) : Nat :=
  if c.designatedJurisdiction then
    if c.isIndigent then c.penaltyCents * 20 / 100
    else if c.incomeUpTo250AbovePoverty then c.penaltyCents * 50 / 100
    else c.penaltyCents
  else c.penaltyCents

/-- Maximum monthly installment, in cents, a payment plan may require for an indigent recipient (P02). `none` if the person is not indigent or the jurisdiction is not designated (no such cap stated). -/
-- P02: "payment plan with monthly installments of no more than twenty-five dollars ($25)"
def maxMonthlyInstallmentCents (c : Case) : Option Nat :=
  if c.designatedJurisdiction && c.isIndigent then some 2500 else none

/-- Maximum processing fee, in cents, to join a payment plan for an indigent recipient (P02). `none` if the person is not indigent or the jurisdiction is not designated. -/
-- P02: "shall limit the processing fee to participate in a payment plan to five dollars ($5) or less."
def maxPlanFeeCents (c : Case) : Option Nat :=
  if c.designatedJurisdiction && c.isIndigent then some 500 else none

#guard amountDueCents { penaltyCents := 10000, isIndigent := true } == 2000
#guard amountDueCents { penaltyCents := 10000, incomeUpTo250AbovePoverty := true } == 5000
#guard amountDueCents { penaltyCents := 10000 } == 10000
#guard amountDueCents { penaltyCents := 10000, isIndigent := true, designatedJurisdiction := false } == 10000
#guard amountDueCents { penaltyCents := 0, isIndigent := true } == 0
#guard amountDueCents { penaltyCents := 1, isIndigent := true } == 0
#guard amountDueCents { penaltyCents := 5, incomeUpTo250AbovePoverty := true } == 2
#guard maxMonthlyInstallmentCents { isIndigent := true } == some 2500
#guard maxMonthlyInstallmentCents { isIndigent := false } == none
#guard maxMonthlyInstallmentCents { isIndigent := true, designatedJurisdiction := false } == none
#guard maxPlanFeeCents { isIndigent := true } == some 500
#guard maxPlanFeeCents { incomeUpTo250AbovePoverty := true } == none

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- not low income, full penalty (P03): no reduction for others
#guard (amountDueCents {penaltyCents := 10000} == 10000)

-- indigent 80 percent off (P03): 10000 - 8000 = 2000
#guard (amountDueCents {penaltyCents := 10000, isIndigent := true} == 2000)

-- 250 percent band 50 percent off (P03 P04): 10000 - 5000 = 5000
#guard (amountDueCents {penaltyCents := 10000, incomeUpTo250AbovePoverty := true} == 5000)

-- indigent small amount (P03): 5 - 4 = 1, exact
#guard (amountDueCents {penaltyCents := 5, isIndigent := true} == 1)

-- indigent zero penalty (P03): nothing to reduce
#guard (amountDueCents {penaltyCents := 0, isIndigent := true} == 0)

-- band 22000 cents (P03): half of 22000
#guard (amountDueCents {penaltyCents := 22000, incomeUpTo250AbovePoverty := true} == 11000)

-- indigent 22000 cents (P03): 22000*0.2 = 4400
#guard (amountDueCents {penaltyCents := 22000, isIndigent := true} == 4400)

-- not designated indigent (P01 P03): duty is on designated jurisdictions only
#guard (amountDueCents {designatedJurisdiction := false, penaltyCents := 10000, isIndigent := true} == 10000)

-- not designated band (P03): duty is on designated jurisdictions only
#guard (amountDueCents {designatedJurisdiction := false, penaltyCents := 10000, incomeUpTo250AbovePoverty := true} == 10000)

-- installment cap indigent (P02): no more than $25
#guard (maxMonthlyInstallmentCents {penaltyCents := 10000, isIndigent := true} == some 2500)

-- installment cap applies notwithstanding reduction (P02 P03): cap is fixed $25
#guard (maxMonthlyInstallmentCents {penaltyCents := 50000, isIndigent := true} == some 2500)

-- installment cap not indigent (P02): plan offered to indigent recipients
#guard (maxMonthlyInstallmentCents {penaltyCents := 10000} == (none : Option Nat))

-- installment cap band (P02): not indigent per header
#guard (maxMonthlyInstallmentCents {penaltyCents := 10000, incomeUpTo250AbovePoverty := true} == (none : Option Nat))

-- installment cap not designated (P02): only designated jurisdictions
#guard (maxMonthlyInstallmentCents {designatedJurisdiction := false, isIndigent := true} == (none : Option Nat))

-- fee cap indigent (P02): $5 or less
#guard (maxPlanFeeCents {penaltyCents := 10000, isIndigent := true} == some 500)

-- fee cap not indigent (P02): not indigent
#guard (maxPlanFeeCents {penaltyCents := 10000} == (none : Option Nat))

-- fee cap band (P02): not indigent per header
#guard (maxPlanFeeCents {incomeUpTo250AbovePoverty := true} == (none : Option Nat))

-- fee cap not designated (P02): only designated jurisdictions
#guard (maxPlanFeeCents {designatedJurisdiction := false, isIndigent := true} == (none : Option Nat))

end CaliforniaLaw.VEH.S22429
