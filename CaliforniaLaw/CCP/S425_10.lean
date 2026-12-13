/-!
# Code of Civil Procedure § 425.10

Status: **passed**

## The law

Stats. 2005, Ch. 75, Sec. 32 (AB 145, 2005-06 session). In force from 2006-01-01.

**P01** (a) A complaint or cross-complaint shall contain both of the following:

**P02** (1) A statement of the facts constituting the cause of action, in ordinary and concise language.

**P03** (2) A demand for judgment for the relief to which the pleader claims to be entitled.

**P04** If the recovery of money or damages is demanded, the amount demanded shall be stated.

**P05** (b) Notwithstanding subdivision (a), where an action is brought to recover actual or punitive damages for personal injury or wrongful death, the amount demanded shall not be stated, but the complaint shall comply with Section 422.30 and, in a limited civil case, with subdivision (b) of Section 70613 of the Government Code.
-/

/-!
## Choices made where the text is open

- Subdivision (b) applies to an action "brought to recover" damages for personal injury or wrongful death. I read the personalInjuryOrWrongfulDeath flag as already meaning damages are sought, so mustNotState applies even if demandsMoneyOrDamages is false. Please confirm.
- Subdivision (b) also requires compliance with CCP 422.30 and, in a limited civil case, Gov. Code 70613(b). These are not modelled and the header has no facts for them.
- personalInjuryOrWrongfulDeath true but demandsMoneyOrDamages false: an action "to recover actual or punitive damages" demands damages by definition, so it is unclear whether the answer is mustNotState or notRequired.
-/

namespace CaliforniaLaw.CCP.S425_10

/-- Whether the pleading must state the dollar amount demanded. -/
inductive AmountRule where
  /-- The amount demanded must be stated (P04). -/
  | mustState
  /-- The amount demanded must not be stated (P05). -/
  | mustNotState
  /-- The section requires nothing about the amount (no money or damages demanded). -/
  | notRequired
  deriving DecidableEq, Repr

/-- A complaint or cross-complaint. -/
structure Case where
  /-- The pleading demands recovery of money or damages (P04). -/
  demandsMoneyOrDamages : Bool := false
  /-- The action is brought to recover actual or punitive damages for personal injury or wrongful
  death (P05). -/
  personalInjuryOrWrongfulDeath : Bool := false
  deriving DecidableEq, Repr

/-- Whether the amount demanded must be stated, must not be stated, or is not addressed
(P04, P05). Does not cover the other required contents or the cross-referenced sections. -/
-- P05: "Notwithstanding subdivision (a), where an action is brought to recover actual or punitive
-- damages for personal injury or wrongful death, the amount demanded shall not be stated"
-- P04: "If the recovery of money or damages is demanded, the amount demanded shall be stated."
-- Reading: the personal-injury flag already means the action seeks damages, so it overrides (a)
-- whether or not demandsMoneyOrDamages is set. (Listed in the open points above.)
def amountRule (c : Case) : AmountRule :=
  if c.personalInjuryOrWrongfulDeath then AmountRule.mustNotState
  else if c.demandsMoneyOrDamages then AmountRule.mustState
  else AmountRule.notRequired

#guard amountRule ({} : Case) = AmountRule.notRequired
#guard amountRule ({ demandsMoneyOrDamages := true } : Case) = AmountRule.mustState
#guard amountRule ({ personalInjuryOrWrongfulDeath := true } : Case) = AmountRule.mustNotState
#guard amountRule ({ demandsMoneyOrDamages := true, personalInjuryOrWrongfulDeath := true } : Case)
  = AmountRule.mustNotState
#guard amountRule ({ demandsMoneyOrDamages := false, personalInjuryOrWrongfulDeath := false } : Case)
  ≠ AmountRule.mustState
#guard amountRule ({ demandsMoneyOrDamages := true, personalInjuryOrWrongfulDeath := false } : Case)
  ≠ AmountRule.mustNotState
#guard amountRule ({ demandsMoneyOrDamages := false, personalInjuryOrWrongfulDeath := true } : Case)
  = AmountRule.mustNotState
#guard amountRule ({ demandsMoneyOrDamages := true } : Case) ≠ AmountRule.notRequired

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- money demanded, not PI (P04): amount demanded shall be stated
#guard (amountRule {demandsMoneyOrDamages := true} == AmountRule.mustState)

-- money demanded, not PI (decide) (P04): amount demanded shall be stated
#guard (decide (amountRule {demandsMoneyOrDamages := true, personalInjuryOrWrongfulDeath := false} = AmountRule.mustState))

-- money, not PI, not mustNotState (P04 P05): (b) only for PI or wrongful death
#guard (amountRule {demandsMoneyOrDamages := true} != AmountRule.mustNotState)

-- money, not PI, not notRequired (P04): money demanded triggers P04
#guard (amountRule {demandsMoneyOrDamages := true} != AmountRule.notRequired)

-- PI damages (P05): PI or wrongful death: amount shall not be stated
#guard (amountRule {demandsMoneyOrDamages := true, personalInjuryOrWrongfulDeath := true} == AmountRule.mustNotState)

-- PI damages (decide) (P05): notwithstanding (a)
#guard (decide (amountRule {demandsMoneyOrDamages := true, personalInjuryOrWrongfulDeath := true} = AmountRule.mustNotState))

-- PI, not mustState (P04 P05): (b) overrides (a)
#guard (amountRule {demandsMoneyOrDamages := true, personalInjuryOrWrongfulDeath := true} != AmountRule.mustState)

-- PI, not notRequired (P05): (b) forbids stating
#guard (amountRule {demandsMoneyOrDamages := true, personalInjuryOrWrongfulDeath := true} != AmountRule.notRequired)

-- no money demanded (P04): no money or damages demanded
#guard (amountRule {} == AmountRule.notRequired)

-- no money demanded (decide) (P04): no amount rule
#guard (decide (amountRule {demandsMoneyOrDamages := false, personalInjuryOrWrongfulDeath := false} = AmountRule.notRequired))

-- no money, not mustState (P04): P04 applies only if money demanded
#guard (amountRule {demandsMoneyOrDamages := false} != AmountRule.mustState)

-- no money, not mustNotState (P05): not a PI damages action
#guard (amountRule {demandsMoneyOrDamages := false} != AmountRule.mustNotState)

end CaliforniaLaw.CCP.S425_10
