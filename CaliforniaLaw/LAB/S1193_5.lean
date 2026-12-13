/-!
# Labor Code § 1193.5

Status: **passed**

## The law

Stats. 1980, Ch. 1083. In force from between 1980-01-01 and 1982-01-01 (exact day not in files).

**P01** The provisions of this chapter shall be administered and enforced by the division.

**P02** Any authorized representative of the division shall have authority to:

**P03** (a) Investigate and ascertain the wages of all employees, and the hours and working conditions of all employees employed in any occupation in the state;

**P04** (b) Supervise the payment of unpaid minimum wages or unpaid overtime compensation owing to any employee under the provisions of this chapter or the orders of the commission.

**P05** Acceptance of payment of sums found to be due on demand of the division shall constitute a waiver on the part of the employee of his or her cause of action under Section 1194.

**P06** Unpaid minimum wages or unpaid overtime wages recovered by the division under the provisions of this section which for any reason cannot be delivered within six months from date of collection to the employee for whom such wages were collected shall be deposited into the Industrial Relations Unpaid Wage Fund in the State Treasury.
-/

/-!
## Choices made where the text is open

- "Within six months from date of collection": the rule treats the six-month window as ending on the same day number six months later (inclusive), so deposit is due only after that day. Confirm whether the end day counts.
- When the collection day does not exist six months later (e.g. 31 August), the unclamped day number is compared, so the deadline effectively falls on the last day of that month. Confirm.
- "For any reason cannot be delivered": the rule uses "not delivered by the as-of date once six months have passed"; whether non-delivery is a fact about inability or just about delivery is a court or agency question.
- P05: "sums found to be due on demand of the division" is taken as the header's single yes/no; a waiver is the only effect modelled (1 or 0).
- If wages are delivered late (after six months but before deposit), the rule returns 0 once delivered; the text is silent.
- The deposit rule does not require the as-of date to follow the collection date; an earlier as-of date gives 0.
- As-of date exactly six months after collection (e.g. collected 2024-01-15, as of 2024-07-15): whether "within six months" has run out on that day is not clear.
- Collection near month end (e.g. August 31) where the date six months later does not exist: how to count six months is not stated.
-/

/-!
## Points a checker marked as unclear or missing

- whether delivery on the exact six-month date counts as 'within'. The code counts it as within, which is a fair reading.
- if the wages were delivered late (after six months), deliveredToEmployee=true gives 0. A deposit duty may already have arisen, but 'cannot be delivered' supports the code's reading.
- P01-P04 (the division's authority and the investigation and supervision powers) have no facts or outputs.
-/

namespace CaliforniaLaw.LAB.S1193_5

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month, 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about wages recovered by the Division (LAB 1193.5). -/
structure Case where
  /-- Wages were recovered by the division under this section (P06). -/
  recoveredByDivision : Bool := false
  /-- The wages are unpaid minimum wages or unpaid overtime wages (P06). -/
  minimumOrOvertimeWages : Bool := false
  /-- Amount recovered, in cents (P06). -/
  amountCents : Nat := 0
  /-- Date the wages were collected (P06). -/
  collectionDate : Date := {}
  /-- Date as of which the question is asked. -/
  asOfDate : Date := {}
  /-- The wages have been delivered to the employee (P06). If false, they could not be delivered. -/
  deliveredToEmployee : Bool := false
  /-- The employee accepted payment of sums found due on demand of the division (P05). -/
  employeeAcceptedPaymentOnDemand : Bool := false
  deriving DecidableEq, Repr

/-- Helper: strictly earlier date. -/
def dateLt (a b : Date) : Bool :=
  decide (a.year < b.year ∨ (a.year = b.year ∧ (a.month < b.month ∨ (a.month = b.month ∧ a.day < b.day))))

/-- Helper: the same day number six months later (not clamped to month length). -/
def plusSixMonths (d : Date) : Date :=
  if 6 < d.month then
    { year := d.year + 1, month := d.month - 6, day := d.day }
  else
    { year := d.year, month := d.month + 6, day := d.day }

/-- Cents that must be deposited into the Industrial Relations Unpaid Wage Fund: the amount recovered if it was not delivered to the employee within six months from the collection date, as of the as-of date; else 0 (P06). Does NOT cover other uses. -/
-- "Unpaid minimum wages or unpaid overtime wages recovered by the division under the provisions
-- of this section which for any reason cannot be delivered within six months from date of
-- collection to the employee for whom such wages were collected shall be deposited into the
-- Industrial Relations Unpaid Wage Fund in the State Treasury."
-- Reading: deposit once the as-of date is later than collection date + six months and the
-- wages are still undelivered. Delivery on the last day still counts as within six months.
def unpaidWageFundDepositCents (c : Case) : Nat :=
  if c.recoveredByDivision && c.minimumOrOvertimeWages && !c.deliveredToEmployee
      && dateLt (plusSixMonths c.collectionDate) c.asOfDate then
    c.amountCents
  else
    0

/-- 1 if the employee's cause of action under Section 1194 is waived by accepting payment on the division's demand (P05), else 0. -/
-- "Acceptance of payment of sums found to be due on demand of the division shall constitute a
-- waiver on the part of the employee of his or her cause of action under Section 1194."
def waivesSection1194Action (c : Case) : Nat :=
  if c.employeeAcceptedPaymentOnDemand then 1 else 0

#guard unpaidWageFundDepositCents { recoveredByDivision := true, minimumOrOvertimeWages := true, amountCents := 1000, collectionDate := { year := 2020, month := 1, day := 15 }, asOfDate := { year := 2020, month := 7, day := 16 } } = 1000
#guard unpaidWageFundDepositCents { recoveredByDivision := true, minimumOrOvertimeWages := true, amountCents := 1000, collectionDate := { year := 2020, month := 1, day := 15 }, asOfDate := { year := 2020, month := 7, day := 15 } } = 0
#guard unpaidWageFundDepositCents { recoveredByDivision := true, minimumOrOvertimeWages := true, amountCents := 1000, collectionDate := { year := 2020, month := 1, day := 15 }, asOfDate := { year := 2020, month := 7, day := 14 } } = 0
#guard unpaidWageFundDepositCents { recoveredByDivision := true, minimumOrOvertimeWages := true, amountCents := 1000, collectionDate := { year := 2020, month := 8, day := 10 }, asOfDate := { year := 2021, month := 2, day := 11 } } = 1000
#guard unpaidWageFundDepositCents { recoveredByDivision := true, minimumOrOvertimeWages := true, amountCents := 1000, collectionDate := { year := 2020, month := 8, day := 10 }, asOfDate := { year := 2021, month := 2, day := 10 } } = 0
#guard unpaidWageFundDepositCents { recoveredByDivision := true, minimumOrOvertimeWages := true, amountCents := 1000, deliveredToEmployee := true, collectionDate := { year := 2020, month := 1, day := 15 }, asOfDate := { year := 2022, month := 1, day := 1 } } = 0
#guard unpaidWageFundDepositCents { recoveredByDivision := false, minimumOrOvertimeWages := true, amountCents := 1000, collectionDate := { year := 2020, month := 1, day := 15 }, asOfDate := { year := 2022, month := 1, day := 1 } } = 0
#guard unpaidWageFundDepositCents { recoveredByDivision := true, minimumOrOvertimeWages := false, amountCents := 1000, collectionDate := { year := 2020, month := 1, day := 15 }, asOfDate := { year := 2022, month := 1, day := 1 } } = 0
#guard waivesSection1194Action { employeeAcceptedPaymentOnDemand := true } = 1
#guard waivesSection1194Action {} = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- undelivered, well over six months (P06): not delivered within six months
#guard (unpaidWageFundDepositCents {recoveredByDivision := true, minimumOrOvertimeWages := true, amountCents := 50000, collectionDate := {year := 2024, month := 1, day := 15}, asOfDate := {year := 2025, month := 1, day := 15}} == 50000)

-- undelivered, one day after six months (P06): six months passed
#guard (unpaidWageFundDepositCents {recoveredByDivision := true, minimumOrOvertimeWages := true, amountCents := 50000, collectionDate := {year := 2024, month := 1, day := 15}, asOfDate := {year := 2024, month := 7, day := 16}} == 50000)

-- undelivered, one day before six months (P06): six months not yet passed
#guard (unpaidWageFundDepositCents {recoveredByDivision := true, minimumOrOvertimeWages := true, amountCents := 50000, collectionDate := {year := 2024, month := 1, day := 15}, asOfDate := {year := 2024, month := 7, day := 14}} == 0)

-- undelivered, three months (P06): still within six months
#guard (unpaidWageFundDepositCents {recoveredByDivision := true, minimumOrOvertimeWages := true, amountCents := 50000, collectionDate := {year := 2024, month := 1, day := 15}, asOfDate := {year := 2024, month := 4, day := 15}} == 0)

-- year crossing, one day before (P06): six months not passed
#guard (unpaidWageFundDepositCents {recoveredByDivision := true, minimumOrOvertimeWages := true, amountCents := 12345, collectionDate := {year := 2024, month := 9, day := 10}, asOfDate := {year := 2025, month := 3, day := 9}} == 0)

-- year crossing, one day after (P06): six months passed
#guard (unpaidWageFundDepositCents {recoveredByDivision := true, minimumOrOvertimeWages := true, amountCents := 12345, collectionDate := {year := 2024, month := 9, day := 10}, asOfDate := {year := 2025, month := 3, day := 11}} == 12345)

-- delivered (P06): delivered to employee
#guard (unpaidWageFundDepositCents {recoveredByDivision := true, minimumOrOvertimeWages := true, amountCents := 50000, collectionDate := {year := 2024, month := 1, day := 15}, asOfDate := {year := 2025, month := 1, day := 15}, deliveredToEmployee := true} == 0)

-- not minimum or overtime wages (P06): P06 covers only minimum or overtime wages
#guard (unpaidWageFundDepositCents {recoveredByDivision := true, minimumOrOvertimeWages := false, amountCents := 50000, collectionDate := {year := 2024, month := 1, day := 15}, asOfDate := {year := 2025, month := 1, day := 15}} == 0)

-- not recovered by division (P06): P06 covers only wages recovered by the division
#guard (unpaidWageFundDepositCents {recoveredByDivision := false, minimumOrOvertimeWages := true, amountCents := 50000, collectionDate := {year := 2024, month := 1, day := 15}, asOfDate := {year := 2025, month := 1, day := 15}} == 0)

-- accepted payment waives (P05): acceptance constitutes waiver
#guard (waivesSection1194Action {employeeAcceptedPaymentOnDemand := true} == 1)

-- no acceptance no waiver (P05): no acceptance
#guard (waivesSection1194Action {} == 0)

-- acceptance with fund deposit facts (P05): acceptance alone determines waiver
#guard (waivesSection1194Action {employeeAcceptedPaymentOnDemand := true, recoveredByDivision := true, minimumOrOvertimeWages := true, amountCents := 100} == 1)

-- no acceptance, delivered (P05): no acceptance
#guard (waivesSection1194Action {deliveredToEmployee := true, employeeAcceptedPaymentOnDemand := false} == 0)

end CaliforniaLaw.LAB.S1193_5
