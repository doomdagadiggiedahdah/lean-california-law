/-!
# Vehicle Code § 22651.8

Status: **passed**

## The law

Stats. 1991, Ch. 587, Sec. 2 (AB 1126, 1991-92 session). In force from 1992-07-01.

**P01** For purposes of paragraph (1) of subdivision (i) of Section 22651 and Section 22651.7, “satisfactory evidence” includes, but is not limited to, a copy of a receipt issued by the department pursuant to subdivision (a) of Section 4760 for the payment of notices of parking violations appearing on the department’s records at the time of payment.

**P02** The processing agency shall, within 72 hours of receiving that satisfactory evidence, update its records to reflect the payments made to the department.

**P03** If the processing agency does not receive the amount of the parking penalties and administrative fees from the department within four months of the date of issuance of
that satisfactory evidence, the processing agency may revise its records to reflect that no payments were received for the notices of parking violation.
-/

/-!
## Choices made where the text is open

- "Within four months of the date of issuance": I take the four months as ending on the same day of month four months later (that day counts as reached). When that day does not exist (e.g. 31 October plus four months) I treat it as reached on the 1st of the next month. Is that right, or should it clamp to the month's last day?
- "Within 72 hours": I treat the deadline as passed only when strictly more than 72 hours have elapsed (exactly 72 is still on time).
- P02 does not say what happens if the agency misses the deadline; I model only whether it has passed.
- "Satisfactory evidence includes, but is not limited to" a receipt: other evidence may also count, but the header only supports the receipt, so non-receipt evidence gives false.
- Issuance on a day of month that does not exist four months later (e.g. October 31 to February): when four months are reached.
- Whether the four-month period runs from issuance even if the processing agency had not yet received the evidence.
-/

/-!
## Points a checker marked as unclear or missing

- The four-month boundary. The model allows revision on the same day-of-month four months later (Jan 15 → May 15). 'Within four months' could include that day, which would allow revision only from May 16.
- A partial receipt of the penalties and fees is not expressible. agencyReceivedAmount is one Bool.
- P01 says 'satisfactory evidence' INCLUDES, BUT IS NOT LIMITED TO, a department receipt. The model has only isDepartmentReceipt and gates P02 and P03 on it. Other satisfactory evidence, which should also trigger the 72-hour duty and the four-month permission, cannot be expressed and always yields false.
-/

namespace CaliforniaLaw.VEH.S22651_8

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month, 1 to 12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about a department receipt used as evidence of paid parking notices (VEH 22651.8). -/
structure Case where
  /-- The evidence is a copy of a department receipt issued under Vehicle Code 4760(a) for payment of notices of parking violation on the department's records at the time of payment (P01). -/
  isDepartmentReceipt : Bool := false
  /-- Date the satisfactory evidence was issued (P03). -/
  issuanceDate : Date := {}
  /-- Date on which the question is asked (P03). -/
  today : Date := {}
  /-- The processing agency has received the parking penalties and administrative fees from the department (P03). -/
  agencyReceivedAmount : Bool := false
  /-- Hours since the processing agency received the evidence (P02). -/
  hoursSinceReceived : Nat := 0
  deriving DecidableEq, Repr

/-- Helper: `a` is on or before `b` (year, then month, then day). -/
def dateLe (a b : Date) : Bool :=
  decide (a.year < b.year)
  || (decide (a.year = b.year)
      && (decide (a.month < b.month)
          || (decide (a.month = b.month) && decide (a.day ≤ b.day))))

/-- Helper: the date four months after `d`, same day of month (no clamping). -/
def plusFourMonths (d : Date) : Date :=
  let tm := d.year * 12 + (d.month - 1) + 4
  { year := tm / 12, month := tm % 12 + 1, day := d.day }

/-- Whether the processing agency may revise its records to show no payments were received (P03): the evidence is a department receipt, the amount has not been received, and at least four months have passed since issuance (same day-of-month four months later counts as reached). Does NOT cover whether the agency must do so. -/
/- "If the processing agency does not receive the amount of the parking penalties and
administrative fees from the department within four months of the date of issuance of that
satisfactory evidence, the processing agency may revise its records to reflect that no
payments were received for the notices of parking violation."
Reading: when the four-month date would not exist (e.g. day 31), the date is reached only
once today is past that nonexistent day, i.e. on the 1st of the next month. -/
def mayRevisePaymentRecords (c : Case) : Bool :=
  c.isDepartmentReceipt && !c.agencyReceivedAmount
    && dateLe (plusFourMonths c.issuanceDate) c.today

/-- Whether the agency is already past its 72-hour deadline to update its records to show payment (P02): true if it is a department receipt and more than 72 hours have passed since receipt. -/
/- "The processing agency shall, within 72 hours of receiving that satisfactory evidence,
update its records to reflect the payments made to the department."
Reading: past the deadline means strictly more than 72 hours. -/
def updateDeadlinePassed (c : Case) : Bool :=
  c.isDepartmentReceipt && decide (c.hoursSinceReceived > 72)

-- Tests
#guard mayRevisePaymentRecords { isDepartmentReceipt := true, issuanceDate := { year := 2020, month := 1, day := 15 }, today := { year := 2020, month := 5, day := 15 } }
#guard !mayRevisePaymentRecords { isDepartmentReceipt := true, issuanceDate := { year := 2020, month := 1, day := 15 }, today := { year := 2020, month := 5, day := 14 } }
#guard mayRevisePaymentRecords { isDepartmentReceipt := true, issuanceDate := { year := 2020, month := 1, day := 15 }, today := { year := 2020, month := 5, day := 16 } }
#guard mayRevisePaymentRecords { isDepartmentReceipt := true, issuanceDate := { year := 2020, month := 9, day := 10 }, today := { year := 2021, month := 1, day := 10 } }
#guard !mayRevisePaymentRecords { isDepartmentReceipt := true, issuanceDate := { year := 2020, month := 9, day := 10 }, today := { year := 2021, month := 1, day := 9 } }
#guard !mayRevisePaymentRecords { isDepartmentReceipt := true, issuanceDate := { year := 2020, month := 10, day := 31 }, today := { year := 2021, month := 2, day := 28 } }
#guard mayRevisePaymentRecords { isDepartmentReceipt := true, issuanceDate := { year := 2020, month := 10, day := 31 }, today := { year := 2021, month := 3, day := 1 } }
#guard !mayRevisePaymentRecords { isDepartmentReceipt := true, agencyReceivedAmount := true, issuanceDate := { year := 2020, month := 1, day := 15 }, today := { year := 2021, month := 1, day := 15 } }
#guard !mayRevisePaymentRecords { isDepartmentReceipt := false, issuanceDate := { year := 2020, month := 1, day := 15 }, today := { year := 2021, month := 1, day := 15 } }
#guard !updateDeadlinePassed { isDepartmentReceipt := true, hoursSinceReceived := 72 }
#guard updateDeadlinePassed { isDepartmentReceipt := true, hoursSinceReceived := 73 }
#guard !updateDeadlinePassed { isDepartmentReceipt := true, hoursSinceReceived := 71 }
#guard !updateDeadlinePassed { isDepartmentReceipt := false, hoursSinceReceived := 100 }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- exactly four months (P03): four months reached
#guard (mayRevisePaymentRecords {isDepartmentReceipt := true, issuanceDate := {year := 2024, month := 1, day := 15}, today := {year := 2024, month := 5, day := 15}} == true)

-- one day short (P03): not yet four months
#guard (mayRevisePaymentRecords {isDepartmentReceipt := true, issuanceDate := {year := 2024, month := 1, day := 15}, today := {year := 2024, month := 5, day := 14}} == false)

-- one day over (P03): past four months
#guard (mayRevisePaymentRecords {isDepartmentReceipt := true, issuanceDate := {year := 2024, month := 1, day := 15}, today := {year := 2024, month := 5, day := 16}} == true)

-- three months (P03): under four months
#guard (mayRevisePaymentRecords {isDepartmentReceipt := true, issuanceDate := {year := 2024, month := 1, day := 15}, today := {year := 2024, month := 4, day := 30}} == false)

-- year wrap exact (P03): Oct 10 + 4 months = Feb 10
#guard (mayRevisePaymentRecords {isDepartmentReceipt := true, issuanceDate := {year := 2023, month := 10, day := 10}, today := {year := 2024, month := 2, day := 10}} == true)

-- year wrap one short (P03): one day short
#guard (mayRevisePaymentRecords {isDepartmentReceipt := true, issuanceDate := {year := 2023, month := 10, day := 10}, today := {year := 2024, month := 2, day := 9}} == false)

-- a year later (P03): well past
#guard (mayRevisePaymentRecords {isDepartmentReceipt := true, issuanceDate := {year := 2023, month := 10, day := 10}, today := {year := 2024, month := 10, day := 1}} == true)

-- amount received (P03): agency received the amount
#guard (mayRevisePaymentRecords {isDepartmentReceipt := true, issuanceDate := {year := 2024, month := 1, day := 15}, today := {year := 2024, month := 9, day := 15}, agencyReceivedAmount := true} == false)

-- not department receipt (P01 P03): must be department receipt
#guard (mayRevisePaymentRecords {issuanceDate := {year := 2024, month := 1, day := 15}, today := {year := 2024, month := 9, day := 15}} == false)

-- 72 hours (P02): within 72 hours
#guard (updateDeadlinePassed {isDepartmentReceipt := true, hoursSinceReceived := 72} == false)

-- 73 hours (P02): past 72
#guard (updateDeadlinePassed {isDepartmentReceipt := true, hoursSinceReceived := 73} == true)

-- 71 hours (P02): within
#guard (updateDeadlinePassed {isDepartmentReceipt := true, hoursSinceReceived := 71} == false)

-- not receipt, 100 hours (P02): not department receipt
#guard (updateDeadlinePassed {hoursSinceReceived := 100} == false)

end CaliforniaLaw.VEH.S22651_8
