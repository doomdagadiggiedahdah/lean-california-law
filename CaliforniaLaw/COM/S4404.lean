/-!
# Commercial Code § 4404

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 43 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** A bank is under no obligation to a customer having a checking account to pay a check, other than a certified check, which is presented more than six months after its date, but it may charge its customer’s account for a payment made thereafter in good faith.
-/

/-!
## Choices made where the text is open

- "More than six months after its date": I count calendar months (same day of month, six months later) and treat presentment on that date as not stale. Is that right, or should it be 180 days?
- If the check's day does not exist six months later (for example 31 August), I use the last day of that month. The text does not say.
- If the customer has no checking account, or the check is certified, this section gives no relief to the bank; the functions return true (obligation not removed by this section / charge not limited by this section). Other law is outside the section.
- A stale check paid not in good faith: I return false for bankMayCharge; the text only says the bank may charge for a payment in good faith, not that it may never charge otherwise.
- Six months from a month-end date with no matching day (e.g. Aug 31 to Feb 28/29 or Mar 1): where the six-month line falls.
- Non-stale check paid not in good faith: the section only conditions the charge on good faith for stale checks.
- Certified check paid stale not in good faith: whether bankMayCharge is affected.
- Customer without a checking account: the section only addresses checking-account customers.
- Presentment date earlier than the check date.
-/

/-!
## Points a checker marked as unclear or missing

- 'six months' is read as calendar months, with the date clamped to the end of a shorter month. A check presented on the six-month date is not 'more than' six months old. This is a fair reading.
-/

namespace CaliforniaLaw.COM.S4404

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month, 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about a check presented to a bank (Com. Code 4404). -/
structure Case where
  /-- The customer has a checking account at the bank (P01). -/
  customerHasCheckingAccount : Bool := true
  /-- The check is a certified check (P01). -/
  isCertified : Bool := false
  /-- Date on the check (P01). -/
  checkDate : Date := {}
  /-- Date the check was presented (P01). -/
  presentedDate : Date := {}
  /-- The bank paid the check in good faith (P01). -/
  paidInGoodFaith : Bool := false
  deriving DecidableEq, Repr

/-- Helper: leap year test. -/
def isLeap (y : Nat) : Bool := (y % 4 == 0 && y % 100 != 0) || y % 400 == 0

/-- Helper: days in a month. -/
def daysInMonth (y m : Nat) : Nat :=
  if m == 2 then (if isLeap y then 29 else 28)
  else if m == 4 || m == 6 || m == 9 || m == 11 then 30
  else 31

/-- Helper: the same day of the month six calendar months later, or the last day of that month if it has no such day. -/
def sixMonthsLater (d : Date) : Date :=
  let m := d.month + 6
  let y := if m > 12 then d.year + 1 else d.year
  let m' := if m > 12 then m - 12 else m
  { year := y, month := m', day := min d.day (daysInMonth y m') }

/-- Helper: date a is strictly after date b. -/
def dateAfter (a b : Date) : Bool :=
  decide (b.year < a.year) ||
  (a.year == b.year && (decide (b.month < a.month) || (a.month == b.month && decide (b.day < a.day))))

/-- Helper: an uncertified check of a customer with a checking account, presented more than six months after its date. -/
def isStale (c : Case) : Bool :=
  c.customerHasCheckingAccount && !c.isCertified && dateAfter c.presentedDate (sixMonthsLater c.checkDate)

/-- Whether the bank has an obligation to the customer to pay the check: false when it is an uncertified check presented more than six months after its date (P01). Does not cover obligations under other law. -/
-- "A bank is under no obligation to a customer having a checking account to pay a check, other than
-- a certified check, which is presented more than six months after its date"
-- Reading: "six months" is calendar months; presented on the six-month date itself is not "more than".
-- When the section does not relieve the bank, this returns true (no relief from this section).
def bankMustPay (c : Case) : Bool := !isStale c

/-- Whether the bank may charge the customer's account for payment of the check (P01): for a stale check, only if paid in good faith. -/
-- "but it may charge its customer's account for a payment made thereafter in good faith."
-- Reading: only a stale check is addressed; otherwise this section places no limit (true).
def bankMayCharge (c : Case) : Bool :=
  if isStale c then c.paidInGoodFaith else true

#guard !bankMustPay { checkDate := { year := 2024, month := 1, day := 15 }, presentedDate := { year := 2024, month := 7, day := 16 } }
#guard bankMustPay { checkDate := { year := 2024, month := 1, day := 15 }, presentedDate := { year := 2024, month := 7, day := 15 } }
#guard bankMustPay { checkDate := { year := 2024, month := 1, day := 15 }, presentedDate := { year := 2024, month := 7, day := 14 } }
#guard bankMustPay { checkDate := { year := 2023, month := 8, day := 31 }, presentedDate := { year := 2024, month := 2, day := 29 } }
#guard !bankMustPay { checkDate := { year := 2023, month := 8, day := 31 }, presentedDate := { year := 2024, month := 3, day := 1 } }
#guard bankMustPay { checkDate := { year := 2024, month := 8, day := 31 }, presentedDate := { year := 2025, month := 2, day := 28 } }
#guard !bankMustPay { checkDate := { year := 2023, month := 12, day := 15 }, presentedDate := { year := 2024, month := 6, day := 16 } }
#guard bankMustPay { isCertified := true, checkDate := { year := 2020, month := 1, day := 1 }, presentedDate := { year := 2024, month := 1, day := 1 } }
#guard bankMustPay { customerHasCheckingAccount := false, checkDate := { year := 2020, month := 1, day := 1 }, presentedDate := { year := 2024, month := 1, day := 1 } }
#guard bankMayCharge { paidInGoodFaith := true, checkDate := { year := 2020, month := 1, day := 1 }, presentedDate := { year := 2024, month := 1, day := 1 } }
#guard !bankMayCharge { paidInGoodFaith := false, checkDate := { year := 2020, month := 1, day := 1 }, presentedDate := { year := 2024, month := 1, day := 1 } }
#guard bankMayCharge { paidInGoodFaith := false, checkDate := { year := 2024, month := 1, day := 1 }, presentedDate := { year := 2024, month := 2, day := 1 } }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- presented exactly 6 months (P01): not more than six months
#guard (bankMustPay {checkDate := {year := 2025, month := 1, day := 15}, presentedDate := {year := 2025, month := 7, day := 15}} == true)

-- 6 months and 1 day (P01): more than six months; no obligation
#guard (bankMustPay {checkDate := {year := 2025, month := 1, day := 15}, presentedDate := {year := 2025, month := 7, day := 16}} == false)

-- 6 months less 1 day (P01): within six months
#guard (bankMustPay {checkDate := {year := 2025, month := 1, day := 15}, presentedDate := {year := 2025, month := 7, day := 14}} == true)

-- 7 months (P01): stale
#guard (bankMustPay {checkDate := {year := 2025, month := 1, day := 15}, presentedDate := {year := 2025, month := 8, day := 15}} == false)

-- exactly 6 months across year (P01): Sept 10 to Mar 10 is six months
#guard (bankMustPay {checkDate := {year := 2024, month := 9, day := 10}, presentedDate := {year := 2025, month := 3, day := 10}} == true)

-- 6 months 1 day across year (P01): more than six months
#guard (bankMustPay {checkDate := {year := 2024, month := 9, day := 10}, presentedDate := {year := 2025, month := 3, day := 11}} == false)

-- presented over a year later (P01): stale
#guard (bankMustPay {checkDate := {year := 2024, month := 3, day := 1}, presentedDate := {year := 2026, month := 3, day := 1}} == false)

-- certified, stale (P01): certified checks are excepted
#guard (bankMustPay {isCertified := true, checkDate := {year := 2025, month := 1, day := 15}, presentedDate := {year := 2025, month := 9, day := 15}} == true)

-- presented same day (P01): not stale
#guard (bankMustPay {checkDate := {year := 2025, month := 4, day := 2}, presentedDate := {year := 2025, month := 4, day := 2}} == true)

-- stale, paid in good faith (P01): may charge for good-faith payment
#guard (bankMayCharge {checkDate := {year := 2025, month := 1, day := 15}, presentedDate := {year := 2025, month := 9, day := 15}, paidInGoodFaith := true} == true)

-- stale, not in good faith (P01): charge permitted only for good-faith payment
#guard (bankMayCharge {checkDate := {year := 2025, month := 1, day := 15}, presentedDate := {year := 2025, month := 9, day := 15}, paidInGoodFaith := false} == false)

-- stale by 1 day, good faith (P01): good-faith payment of stale check
#guard (bankMayCharge {checkDate := {year := 2025, month := 1, day := 15}, presentedDate := {year := 2025, month := 7, day := 16}, paidInGoodFaith := true} == true)

-- stale by 1 day, not good faith (P01): not in good faith
#guard (bankMayCharge {checkDate := {year := 2025, month := 1, day := 15}, presentedDate := {year := 2025, month := 7, day := 16}, paidInGoodFaith := false} == false)

-- fresh, good faith (P01): ordinary payment
#guard (bankMayCharge {checkDate := {year := 2025, month := 1, day := 15}, presentedDate := {year := 2025, month := 2, day := 1}, paidInGoodFaith := true} == true)

end CaliforniaLaw.COM.S4404
