/-!
# Labor Code § 1194.2

Status: **passed**

## The law

Stats. 2014, Ch. 211, Sec. 1 (AB 2074, 2013-14 session). In force from 2015-01-01.

**P01** (a) In any action under Section 98, 1193.6, 1194, or 1197.1 to recover wages because of the payment of a wage less than the minimum wage fixed by an order of the commission or by statute, an employee shall be entitled to recover liquidated damages in an amount equal to the wages unlawfully unpaid and interest thereon.

**P02** Nothing in this subdivision shall be construed to authorize the recovery of liquidated damages for failure to pay overtime compensation.

**P03** A suit may be filed for liquidated damages at any time before the expiration of the statute of limitations on an action for wages from which the liquidated damages arise.

**P04** (b) Notwithstanding subdivision (a), if
the employer demonstrates to the satisfaction of the court or the Labor Commissioner that the act or omission giving rise to the action was in good faith and that the employer had reasonable grounds for believing that the act or omission was not a violation of any provision of the Labor Code relating to minimum wage, or an order of the commission, the court or the Labor Commissioner may, as a matter of discretion, refuse to award liquidated damages or award any amount of liquidated damages not exceeding the amount specified in subdivision (a).

**P05** (c) This section applies only to civil actions commenced on or after January 1, 1992.
-/

/-!
## Choices made where the text is open

- "Liquidated damages in an amount equal to the wages unlawfully unpaid and interest thereon": I read this as wages plus interest (not just wages). Please confirm.
- P02 bars liquidated damages "for failure to pay overtime"; I apply it only when the claim is overtime-only (the header's flag). A mixed claim keeps liquidated damages on the minimum-wage part.
- P04 discretion is a court decision: the model only gives the floor (0 if both good faith and reasonable grounds shown) and the ceiling; the actual award in between is for the court or Labor Commissioner.
- Whether the employer's showing is "to the satisfaction of the court" is a court finding; the header booleans stand in for it.
- The "within the limitation period" rule in P03 is modelled only through the header flag filedAfterWageLimitationExpired; the limitation period itself is not in this section.
- Whether P05's "civil actions" limit reaches a Section 98 proceeding before the Labor Commissioner (not tested separately).
- Whether interest counts in "the amount specified in subdivision (a)" when the court reduces under P04 (only min=0 tested).
-/

/-!
## Points a checker marked as unclear or missing

- P04 makes the reduction discretionary; the code represents this as a min/max range rather than a single amount, which matches the words.
-/

namespace CaliforniaLaw.LAB.S1194_2

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about a minimum wage recovery action (LAB 1194.2). -/
structure Case where
  /-- P01: the action is under Labor Code 98, 1193.6, 1194 or 1197.1. -/
  actionUnderListedSections : Bool := false
  /-- P01: the action is to recover wages because a wage less than the minimum wage fixed by commission order or statute was paid. -/
  minimumWageUnderpayment : Bool := false
  /-- P01: the wages unlawfully unpaid below minimum wage, in cents. -/
  unpaidMinimumWageCents : Nat := 0
  /-- P01: interest on those unpaid wages, in cents. -/
  interestOnUnpaidWagesCents : Nat := 0
  /-- P02: the claim is for failure to pay overtime compensation (no liquidated damages for it). Overtime amounts are not counted in unpaidMinimumWageCents. -/
  claimIsForOvertimeOnly : Bool := false
  /-- P05: the date the civil action was commenced. -/
  actionCommenced : Date := {}
  /-- P03: true if the suit for liquidated damages was filed AFTER the statute of limitations on the underlying action for the wages had expired; false if filed before it expired. -/
  filedAfterWageLimitationExpired : Bool := false
  /-- P04: the employer demonstrated to the court or Labor Commissioner that the act or omission was in good faith. -/
  employerShowedGoodFaith : Bool := false
  /-- P04: the employer demonstrated reasonable grounds for believing it was not a violation of minimum wage law or commission order. -/
  employerShowedReasonableGrounds : Bool := false
  deriving DecidableEq, Repr

/-- Helper: date as a comparable number yyyymmdd. -/
def dateNum (d : Date) : Nat := d.year * 10000 + d.month * 100 + d.day

/- (c) "applies only to civil actions commenced on or after January 1, 1992."
   (a) liquidated damages right in listed actions for minimum wage underpayment;
   P02 "Nothing ... authorize[s] ... liquidated damages for failure to pay overtime compensation";
   P03 "A suit may be filed ... at any time before the expiration of the statute of limitations". -/
/-- Helper: whether the employee has any right to liquidated damages. -/
def hasLiquidatedRight (c : Case) : Bool :=
  c.actionUnderListedSections && c.minimumWageUnderpayment && !c.claimIsForOvertimeOnly
    && !c.filedAfterWageLimitationExpired && decide (19920101 ≤ dateNum c.actionCommenced)

/- "an employee shall be entitled to recover liquidated damages in an amount equal to the wages
   unlawfully unpaid and interest thereon." Reading: amount = wages + interest. -/
/-- The maximum liquidated damages, in cents, the employee may recover: unpaid minimum wages plus interest (P01), or 0 if there is no right (not a minimum wage claim under the listed sections, overtime-only (P02), suit filed after the wage limitation period expired (P03), or commenced before 1992-01-01 (P05)). Does NOT cover the wages themselves, or overtime. -/
def maxLiquidatedDamagesCents (c : Case) : Nat :=
  if hasLiquidatedRight c then c.unpaidMinimumWageCents + c.interestOnUnpaidWagesCents else 0

/- (b) "if the employer demonstrates ... that the act or omission was in good faith and that the
   employer had reasonable grounds ..., the court ... may ... refuse to award liquidated damages or
   award any amount ... not exceeding the amount specified in subdivision (a)."
   Reading: "and" requires both; otherwise the full amount is mandatory. -/
/-- The minimum liquidated damages, in cents, that must be awarded: 0 if the employer showed both good faith and reasonable grounds (the court may then refuse or reduce, P04) or if there is no right at all (same grounds as maxLiquidatedDamagesCents); otherwise the full amount in maxLiquidatedDamagesCents. -/
def minLiquidatedDamagesCents (c : Case) : Nat :=
  if !hasLiquidatedRight c then 0
  else if c.employerShowedGoodFaith && c.employerShowedReasonableGrounds then 0
  else maxLiquidatedDamagesCents c

def baseCase : Case :=
  { actionUnderListedSections := true, minimumWageUnderpayment := true,
    unpaidMinimumWageCents := 10000, interestOnUnpaidWagesCents := 500,
    actionCommenced := { year := 2020, month := 6, day := 1 } }

#guard maxLiquidatedDamagesCents baseCase == 10500
#guard maxLiquidatedDamagesCents ({} : Case) == 0
#guard maxLiquidatedDamagesCents { baseCase with actionUnderListedSections := false } == 0
#guard maxLiquidatedDamagesCents { baseCase with minimumWageUnderpayment := false } == 0
#guard maxLiquidatedDamagesCents { baseCase with claimIsForOvertimeOnly := true } == 0
#guard maxLiquidatedDamagesCents { baseCase with filedAfterWageLimitationExpired := true } == 0
#guard maxLiquidatedDamagesCents { baseCase with actionCommenced := { year := 1992, month := 1, day := 1 } } == 10500
#guard maxLiquidatedDamagesCents { baseCase with actionCommenced := { year := 1991, month := 12, day := 31 } } == 0
#guard minLiquidatedDamagesCents baseCase == 10500
#guard minLiquidatedDamagesCents { baseCase with employerShowedGoodFaith := true } == 10500
#guard minLiquidatedDamagesCents { baseCase with employerShowedReasonableGrounds := true } == 10500
#guard minLiquidatedDamagesCents { baseCase with employerShowedGoodFaith := true, employerShowedReasonableGrounds := true } == 0
#guard minLiquidatedDamagesCents { baseCase with actionUnderListedSections := false } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- base max (P01): equal to unpaid wages plus interest: 50000+2500
#guard (maxLiquidatedDamagesCents {actionUnderListedSections := true, minimumWageUnderpayment := true, unpaidMinimumWageCents := 50000, interestOnUnpaidWagesCents := 2500, actionCommenced := {year := 2020, month := 6, day := 1}} == 52500)

-- base min (P01 P04): no good faith showing, full amount
#guard (minLiquidatedDamagesCents {actionUnderListedSections := true, minimumWageUnderpayment := true, unpaidMinimumWageCents := 50000, interestOnUnpaidWagesCents := 2500, actionCommenced := {year := 2020, month := 6, day := 1}} == 52500)

-- not listed section (P01): only actions under 98, 1193.6, 1194, 1197.1
#guard (maxLiquidatedDamagesCents {actionUnderListedSections := false, minimumWageUnderpayment := true, unpaidMinimumWageCents := 50000, interestOnUnpaidWagesCents := 2500, actionCommenced := {year := 2020, month := 6, day := 1}} == 0)

-- not minimum wage (P01): must be payment below minimum wage
#guard (maxLiquidatedDamagesCents {actionUnderListedSections := true, minimumWageUnderpayment := false, unpaidMinimumWageCents := 50000, interestOnUnpaidWagesCents := 2500, actionCommenced := {year := 2020, month := 6, day := 1}} == 0)

-- overtime only (P02): no liquidated damages for overtime
#guard (maxLiquidatedDamagesCents {actionUnderListedSections := true, minimumWageUnderpayment := true, claimIsForOvertimeOnly := true, unpaidMinimumWageCents := 50000, interestOnUnpaidWagesCents := 2500, actionCommenced := {year := 2020, month := 6, day := 1}} == 0)

-- filed after limitation (P03): must be filed before limitation expires
#guard (maxLiquidatedDamagesCents {actionUnderListedSections := true, minimumWageUnderpayment := true, filedAfterWageLimitationExpired := true, unpaidMinimumWageCents := 50000, interestOnUnpaidWagesCents := 2500, actionCommenced := {year := 2020, month := 6, day := 1}} == 0)

-- commenced 1992-01-01 (P05): on or after January 1, 1992
#guard (maxLiquidatedDamagesCents {actionUnderListedSections := true, minimumWageUnderpayment := true, unpaidMinimumWageCents := 50000, interestOnUnpaidWagesCents := 2500, actionCommenced := {year := 1992, month := 1, day := 1}} == 52500)

-- commenced 1991-12-31 (P05): one day before applicability
#guard (maxLiquidatedDamagesCents {actionUnderListedSections := true, minimumWageUnderpayment := true, unpaidMinimumWageCents := 50000, interestOnUnpaidWagesCents := 2500, actionCommenced := {year := 1991, month := 12, day := 31}} == 0)

-- commenced 1992-01-02 (P05): after start date
#guard (maxLiquidatedDamagesCents {actionUnderListedSections := true, minimumWageUnderpayment := true, unpaidMinimumWageCents := 50000, interestOnUnpaidWagesCents := 2500, actionCommenced := {year := 1992, month := 1, day := 2}} == 52500)

-- good faith only (P04): needs both good faith and reasonable grounds
#guard (minLiquidatedDamagesCents {actionUnderListedSections := true, minimumWageUnderpayment := true, employerShowedGoodFaith := true, unpaidMinimumWageCents := 50000, interestOnUnpaidWagesCents := 2500, actionCommenced := {year := 2020, month := 6, day := 1}} == 52500)

-- reasonable grounds only (P04): needs both
#guard (minLiquidatedDamagesCents {actionUnderListedSections := true, minimumWageUnderpayment := true, employerShowedReasonableGrounds := true, unpaidMinimumWageCents := 50000, interestOnUnpaidWagesCents := 2500, actionCommenced := {year := 2020, month := 6, day := 1}} == 52500)

-- both shown, min (P04): court may refuse to award
#guard (minLiquidatedDamagesCents {actionUnderListedSections := true, minimumWageUnderpayment := true, employerShowedGoodFaith := true, employerShowedReasonableGrounds := true, unpaidMinimumWageCents := 50000, interestOnUnpaidWagesCents := 2500, actionCommenced := {year := 2020, month := 6, day := 1}} == 0)

-- both shown, max (P04): not exceeding the amount in (a)
#guard (maxLiquidatedDamagesCents {actionUnderListedSections := true, minimumWageUnderpayment := true, employerShowedGoodFaith := true, employerShowedReasonableGrounds := true, unpaidMinimumWageCents := 50000, interestOnUnpaidWagesCents := 2500, actionCommenced := {year := 2020, month := 6, day := 1}} == 52500)

-- both shown and filed late, min (P03 P04): no right at all
#guard (minLiquidatedDamagesCents {actionUnderListedSections := true, minimumWageUnderpayment := true, filedAfterWageLimitationExpired := true, employerShowedGoodFaith := true, employerShowedReasonableGrounds := true, unpaidMinimumWageCents := 50000, interestOnUnpaidWagesCents := 2500, actionCommenced := {year := 2020, month := 6, day := 1}} == 0)

-- pre-1992 min (P05): section does not apply
#guard (minLiquidatedDamagesCents {actionUnderListedSections := true, minimumWageUnderpayment := true, unpaidMinimumWageCents := 50000, interestOnUnpaidWagesCents := 2500, actionCommenced := {year := 1991, month := 12, day := 31}} == 0)

-- overtime only min (P02): no liquidated damages for overtime
#guard (minLiquidatedDamagesCents {actionUnderListedSections := true, minimumWageUnderpayment := true, claimIsForOvertimeOnly := true, unpaidMinimumWageCents := 50000, interestOnUnpaidWagesCents := 2500, actionCommenced := {year := 2020, month := 6, day := 1}} == 0)

-- zero interest (P01): wages plus zero interest
#guard (maxLiquidatedDamagesCents {actionUnderListedSections := true, minimumWageUnderpayment := true, unpaidMinimumWageCents := 50000, interestOnUnpaidWagesCents := 0, actionCommenced := {year := 2020, month := 6, day := 1}} == 50000)

end CaliforniaLaw.LAB.S1194_2
