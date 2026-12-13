/-!
# Civil Code § 1954.209

Status: **passed**

## The law

Stats. 2016, Ch. 623, Sec. 2 (SB 7, 2015-16 session). In force from 2018-01-01.

**P01** The landlord shall maintain and make available in writing, at the tenant’s written or electronic request, within seven days after the request, the following:

**P02** (a) The date the submeter was last inspected, tested, and verified, and the date by which it shall be reinspected, tested, and verified under law, if available.

**P03** If this information is not available, the landlord shall disclose that the information is not
available.

**P04** (b) The data used to calculate the tenant’s bill, as follows:

**P05** (1) The most recent water bill for the property’s master water meter showing the recurring fixed charge for water service billed to the property by the water purveyor, and the usage charges for the property, including any tiered amounts.

**P06** (2) Any other bills for water service, as defined in subdivision (h) of Section 1954.202, for the property.

**P07** (3) The number of dwelling units in the property used in the last billing period to calculate the tenant’s water service charges.

**P08** (4) If not shown on the bill for the property, the per unit charges for volumetric water usage, including any tiered amounts.

**P09** (5) The formula used to calculate the charge for the tenant’s volumetric water usage.

**P10** (c) The location of the submeter.
-/

/-!
## Choices made where the text is open

- "Within seven days after the request": I treated day 7 as on time and day 8 as late. Confirm.
- The duty to "maintain" the records is not modelled, only the seven-day making-available duty.
- Whether the disclosure of unavailability must itself be in writing is not stated; the header treats a disclosure as a provision of the item.
- "Any other bills for water service" refers to Section 1954.202(h), which is not in this section's text; I used the header's otherWaterBillsExist flag.
- Whether the duty is met when an item is given orally or other than in writing within seven days (the model records only "provided").
- Whether the last-test date and the reinspection date are separate items, or one item, when only one of them is unavailable.
-/

/-!
## Points a checker marked as unclear or missing

- 'within seven days after the request' is read so that day 7 is still on time; this is the plain reading.
- the lastTestDateAvailable and reinspectionDateAvailable fields are never used. Each Disposition already stands for either the date or the P03 disclosure that it is not available, so the result is unchanged. The model also cannot tell whether the landlord disclosed 'not available' while the date was in fact available.
- the duty in P01 to 'maintain' the information apart from any request is not modelled.
-/

namespace CaliforniaLaw.CIV.S1954_209

/-- What the landlord has done about one required item. -/
inductive Disposition where
  /-- Not provided (or disclosed) at all as of the question date. -/
  | notProvided
  /-- Provided in writing (or, for an unavailable item, the unavailability disclosed) this many days after the tenant's request. -/
  | providedAfterDays (days : Nat)
  deriving DecidableEq, Repr

/-- A tenant's request for submeter and billing information (CIV 1954.209). -/
structure Case where
  /-- P01: the tenant made the request in writing or electronically. -/
  requestMadeInWritingOrElectronically : Bool := true
  /-- P01: days elapsed from the request to the question date, in days. -/
  daysSinceRequest : Nat := 0
  /-- P02: the date the submeter was last inspected, tested and verified is available to the landlord. -/
  lastTestDateAvailable : Bool := true
  /-- P02, P03: the last inspected/tested/verified date given, or, if it is not available, a disclosure that it is not available. -/
  lastTestDateOrDisclosure : Disposition := .notProvided
  /-- P02: the date by which the submeter must be reinspected, tested and verified is available to the landlord. -/
  reinspectionDateAvailable : Bool := true
  /-- P02, P03: the reinspection date given, or, if it is not available, a disclosure that it is not available. -/
  reinspectionDateOrDisclosure : Disposition := .notProvided
  /-- P05: the most recent master meter water bill (fixed charge and usage charges, including tiers). -/
  masterMeterBill : Disposition := .notProvided
  /-- P06: whether the property has any other bills for water service (as defined in 1954.202(h)). If false, that item is not required. -/
  otherWaterBillsExist : Bool := false
  /-- P06: those other bills; ignored if otherWaterBillsExist is false. -/
  otherWaterBills : Disposition := .notProvided
  /-- P07: the number of dwelling units used in the last billing period to calculate the tenant's charges. -/
  unitCount : Disposition := .notProvided
  /-- P08: the per unit volumetric charges, including tiers, are shown on the property's bill. If true, that item is not separately required. -/
  perUnitChargesShownOnPropertyBill : Bool := false
  /-- P08: the per unit volumetric charges given separately; ignored if they are shown on the property bill. -/
  perUnitCharges : Disposition := .notProvided
  /-- P09: the formula used to calculate the tenant's volumetric water usage charge. -/
  formula : Disposition := .notProvided
  /-- P10: the location of the submeter. -/
  submeterLocation : Disposition := .notProvided
  deriving DecidableEq, Repr

-- Helper: an item is late if provided more than 7 days after the request, or
-- not provided at all once more than 7 days have elapsed ("within seven days":
-- day 7 is still on time; plainest reading).
def itemLate (c : Case) : Disposition → Bool
  | Disposition.notProvided => decide (c.daysSinceRequest > 7)
  | Disposition.providedAfterDays d => decide (d > 7)

def lateNat (b : Bool) : Nat := if b then 1 else 0

/-- Number of required items (P02-P10) that were not provided within seven days after the request, 0 to 9: last test date, reinspection date, master bill, other bills (only if they exist), unit count, per unit charges (only if not on the property bill), formula, submeter location. An item provided after more than 7 days counts as late. An item not provided counts only once daysSinceRequest is more than 7; before that it is not yet late. Returns 0 if there was no written or electronic request. Does NOT say anything about penalties. -/
-- P01: "shall maintain and make available in writing, at the tenant's written or
--   electronic request, within seven days after the request, the following:"
-- P02/P03: "(a) The date the submeter was last inspected, tested, and verified, and
--   the date by which it shall be reinspected... If this information is not
--   available, the landlord shall disclose that the information is not available."
-- P05-P10: master bill; other bills; unit count; per unit charges "If not shown on
--   the bill for the property"; formula; "(c) The location of the submeter."
def lateOrMissingItems (c : Case) : Nat :=
  if c.requestMadeInWritingOrElectronically then
    lateNat (itemLate c c.lastTestDateOrDisclosure)
    + lateNat (itemLate c c.reinspectionDateOrDisclosure)
    + lateNat (itemLate c c.masterMeterBill)
    + (if c.otherWaterBillsExist then lateNat (itemLate c c.otherWaterBills) else 0)
    + lateNat (itemLate c c.unitCount)
    + (if c.perUnitChargesShownOnPropertyBill then 0 else lateNat (itemLate c c.perUnitCharges))
    + lateNat (itemLate c c.formula)
    + lateNat (itemLate c c.submeterLocation)
  else 0

/-- Whether the landlord has failed the seven-day duty of P01: a written or electronic request exists and at least one required item was not provided within seven days after it (provided late, or still not provided with more than seven days elapsed). -/
-- P01: "within seven days after the request" - any late or missing item is a failure.
def landlordInViolation (c : Case) : Bool :=
  c.requestMadeInWritingOrElectronically && decide (lateOrMissingItems c > 0)

-- Tests
def allAt (d since : Nat) : Case :=
  let p := Disposition.providedAfterDays d
  { daysSinceRequest := since, lastTestDateOrDisclosure := p, reinspectionDateOrDisclosure := p,
    masterMeterBill := p, unitCount := p, perUnitCharges := p, formula := p, submeterLocation := p }

#guard lateOrMissingItems (allAt 7 7) == 0
#guard lateOrMissingItems (allAt 8 8) == 7
#guard lateOrMissingItems (allAt 6 6) == 0
#guard lateOrMissingItems ({} : Case) == 0
#guard lateOrMissingItems ({ daysSinceRequest := 7 } : Case) == 0
#guard lateOrMissingItems ({ daysSinceRequest := 8 } : Case) == 7
#guard lateOrMissingItems ({ requestMadeInWritingOrElectronically := false, daysSinceRequest := 30 } : Case) == 0
#guard lateOrMissingItems ({ allAt 7 8 with otherWaterBillsExist := true } : Case) == 1
#guard lateOrMissingItems ({ allAt 8 8 with perUnitChargesShownOnPropertyBill := true } : Case) == 6
#guard landlordInViolation (allAt 7 7) == false
#guard landlordInViolation (allAt 8 8) == true
#guard landlordInViolation ({ requestMadeInWritingOrElectronically := false, daysSinceRequest := 30 } : Case) == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all items given on day 1 (P01 P02 P04 P05 P07 P08 P09 P10): everything given within seven days
#guard (lateOrMissingItems {daysSinceRequest := 10, lastTestDateOrDisclosure := Disposition.providedAfterDays 1, reinspectionDateOrDisclosure := Disposition.providedAfterDays 1, masterMeterBill := Disposition.providedAfterDays 1, unitCount := Disposition.providedAfterDays 1, perUnitCharges := Disposition.providedAfterDays 1, formula := Disposition.providedAfterDays 1, submeterLocation := Disposition.providedAfterDays 1} == 0)

-- all items given on day 1, no violation (P01): duty met
#guard (landlordInViolation {daysSinceRequest := 10, lastTestDateOrDisclosure := Disposition.providedAfterDays 1, reinspectionDateOrDisclosure := Disposition.providedAfterDays 1, masterMeterBill := Disposition.providedAfterDays 1, unitCount := Disposition.providedAfterDays 1, perUnitCharges := Disposition.providedAfterDays 1, formula := Disposition.providedAfterDays 1, submeterLocation := Disposition.providedAfterDays 1} == false)

-- all items given exactly on day 7 (P01): day 7 is within seven days
#guard (lateOrMissingItems {daysSinceRequest := 10, lastTestDateOrDisclosure := Disposition.providedAfterDays 7, reinspectionDateOrDisclosure := Disposition.providedAfterDays 7, masterMeterBill := Disposition.providedAfterDays 7, unitCount := Disposition.providedAfterDays 7, perUnitCharges := Disposition.providedAfterDays 7, formula := Disposition.providedAfterDays 7, submeterLocation := Disposition.providedAfterDays 7} == 0)

-- formula given on day 8 (P01 P09): one item one day late
#guard (lateOrMissingItems {daysSinceRequest := 10, lastTestDateOrDisclosure := Disposition.providedAfterDays 1, reinspectionDateOrDisclosure := Disposition.providedAfterDays 1, masterMeterBill := Disposition.providedAfterDays 1, unitCount := Disposition.providedAfterDays 1, perUnitCharges := Disposition.providedAfterDays 1, formula := Disposition.providedAfterDays 8, submeterLocation := Disposition.providedAfterDays 1} == 1)

-- formula given on day 8 is a violation (P01 P09): not within seven days
#guard (landlordInViolation {daysSinceRequest := 10, lastTestDateOrDisclosure := Disposition.providedAfterDays 1, reinspectionDateOrDisclosure := Disposition.providedAfterDays 1, masterMeterBill := Disposition.providedAfterDays 1, unitCount := Disposition.providedAfterDays 1, perUnitCharges := Disposition.providedAfterDays 1, formula := Disposition.providedAfterDays 8, submeterLocation := Disposition.providedAfterDays 1} == true)

-- nothing given, 7 days elapsed (P01): seven days have not yet run out
#guard (lateOrMissingItems {daysSinceRequest := 7} == 0)

-- nothing given, 7 days elapsed, no violation yet (P01): still within seven days
#guard (landlordInViolation {daysSinceRequest := 7} == false)

-- nothing given, 8 days elapsed (P01 P02 P05 P07 P08 P09 P10): last test date, reinspection date, master bill, unit count, per unit charges, formula, location; no other bills exist
#guard (lateOrMissingItems {daysSinceRequest := 8} == 7)

-- nothing given, 8 days, violation (P01): past seven days with items missing
#guard (landlordInViolation {daysSinceRequest := 8} == true)

-- nothing given, 8 days, other bills exist (P01 P06): other water bills also required
#guard (lateOrMissingItems {daysSinceRequest := 8, otherWaterBillsExist := true} == 8)

-- nothing given, 8 days, per unit charges on property bill (P01 P08): per unit charges only required if not shown on bill
#guard (lateOrMissingItems {daysSinceRequest := 8, perUnitChargesShownOnPropertyBill := true} == 6)

-- no written or electronic request (P01): duty arises only on written or electronic request
#guard (lateOrMissingItems {daysSinceRequest := 30, requestMadeInWritingOrElectronically := false} == 0)

-- no written or electronic request, no violation (P01): duty arises only on written or electronic request
#guard (landlordInViolation {daysSinceRequest := 30, requestMadeInWritingOrElectronically := false} == false)

-- other bills exist and are missing after 10 days (P01 P06): other bills required and not given
#guard (lateOrMissingItems {daysSinceRequest := 10, otherWaterBillsExist := true, otherWaterBills := Disposition.notProvided, lastTestDateOrDisclosure := Disposition.providedAfterDays 1, reinspectionDateOrDisclosure := Disposition.providedAfterDays 1, masterMeterBill := Disposition.providedAfterDays 1, unitCount := Disposition.providedAfterDays 1, perUnitCharges := Disposition.providedAfterDays 1, formula := Disposition.providedAfterDays 1, submeterLocation := Disposition.providedAfterDays 1} == 1)

-- other bills exist and are missing after 7 days (P01 P06): not late yet
#guard (lateOrMissingItems {daysSinceRequest := 7, otherWaterBillsExist := true, otherWaterBills := Disposition.notProvided, lastTestDateOrDisclosure := Disposition.providedAfterDays 1, reinspectionDateOrDisclosure := Disposition.providedAfterDays 1, masterMeterBill := Disposition.providedAfterDays 1, unitCount := Disposition.providedAfterDays 1, perUnitCharges := Disposition.providedAfterDays 1, formula := Disposition.providedAfterDays 1, submeterLocation := Disposition.providedAfterDays 1} == 0)

-- no other bills, other-bills field late is ignored (P06): no other bills exist
#guard (lateOrMissingItems {daysSinceRequest := 40, otherWaterBillsExist := false, otherWaterBills := Disposition.providedAfterDays 30, lastTestDateOrDisclosure := Disposition.providedAfterDays 1, reinspectionDateOrDisclosure := Disposition.providedAfterDays 1, masterMeterBill := Disposition.providedAfterDays 1, unitCount := Disposition.providedAfterDays 1, perUnitCharges := Disposition.providedAfterDays 1, formula := Disposition.providedAfterDays 1, submeterLocation := Disposition.providedAfterDays 1} == 0)

-- per unit charges on bill, separate item never given (P08): only required if not shown on the bill
#guard (lateOrMissingItems {daysSinceRequest := 20, perUnitChargesShownOnPropertyBill := true, perUnitCharges := Disposition.notProvided, lastTestDateOrDisclosure := Disposition.providedAfterDays 1, reinspectionDateOrDisclosure := Disposition.providedAfterDays 1, masterMeterBill := Disposition.providedAfterDays 1, unitCount := Disposition.providedAfterDays 1, formula := Disposition.providedAfterDays 1, submeterLocation := Disposition.providedAfterDays 1} == 0)

-- test date unavailable, disclosed on day 5 (P02 P03): disclosing unavailability within seven days satisfies the duty
#guard (lateOrMissingItems {daysSinceRequest := 10, lastTestDateAvailable := false, lastTestDateOrDisclosure := Disposition.providedAfterDays 5, reinspectionDateOrDisclosure := Disposition.providedAfterDays 1, masterMeterBill := Disposition.providedAfterDays 1, unitCount := Disposition.providedAfterDays 1, perUnitCharges := Disposition.providedAfterDays 1, formula := Disposition.providedAfterDays 1, submeterLocation := Disposition.providedAfterDays 1} == 0)

-- master bill day 8 and location missing at day 8 (P01 P05 P10): one late, one missing after seven days
#guard (lateOrMissingItems {daysSinceRequest := 8, masterMeterBill := Disposition.providedAfterDays 8, submeterLocation := Disposition.notProvided, lastTestDateOrDisclosure := Disposition.providedAfterDays 1, reinspectionDateOrDisclosure := Disposition.providedAfterDays 1, unitCount := Disposition.providedAfterDays 1, perUnitCharges := Disposition.providedAfterDays 1, formula := Disposition.providedAfterDays 1} == 2)

-- item given day 9 with 9 days elapsed (P01): unit count given late
#guard (landlordInViolation {daysSinceRequest := 9, lastTestDateOrDisclosure := Disposition.providedAfterDays 1, reinspectionDateOrDisclosure := Disposition.providedAfterDays 1, masterMeterBill := Disposition.providedAfterDays 1, unitCount := Disposition.providedAfterDays 9, perUnitCharges := Disposition.providedAfterDays 1, formula := Disposition.providedAfterDays 1, submeterLocation := Disposition.providedAfterDays 1} == true)

end CaliforniaLaw.CIV.S1954_209
