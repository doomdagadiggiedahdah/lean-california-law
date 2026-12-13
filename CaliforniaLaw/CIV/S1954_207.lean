/-!
# Civil Code § 1954.207

Status: **passed**

## The law

Stats. 2016, Ch. 623, Sec. 2 (SB 7, 2015-16 session). In force from 2018-01-01.

**P01** (a) At the beginning of a tenancy, a submeter shall be read after the tenant takes possession.

**P02** If the regular reading occurs less than five days prior to the tenant taking possession, that reading may be substituted to establish usage.

**P03** If the submeter is manually read, the first bill may be estimated based on the rate established in subdivision (b) of Section 1954.212.

**P04** (b) For a water-service
bill at the end of a tenancy, the submeter shall be read within five days, if possible.

**P05** If the submeter cannot be read within five days at the end of a tenancy, the bill amount for the final month shall be based on the bill amount for the previous month.

**P06** (c) The landlord may, at his or her discretion, deduct an unpaid water service bill from the security deposit during or upon termination of a tenancy, if the last water service bill showing the amount due is attached to the documentation required by Section 1950.5.
-/

/-!
## Choices made where the text is open

- P01 (a submeter "shall be read after the tenant takes possession") has no matching fact in the header, so it is not modelled. A fact for whether and when the first reading was taken may be missing.
- P02: "less than five days prior" is read as strictly under five days, so exactly five does not qualify.
- P04: when a reading within five days is not possible, the header gives only a yes/no flag. "If possible" is taken as that flag.
- P05: "based on the bill amount for the previous month" is read as equal to it (no adjustment).
- P03 and P06 say "may": they are permissions. The deduction cap is the unpaid amount only if the last bill is attached. Whether a missing attachment bars the deduction entirely, or only delays it, is not stated.
- A regular reading taken the same day as possession (0 days before): unclear whether it "occurs ... prior to the tenant taking possession" at all.
-/

/-!
## Points a checker marked as unclear or missing

- readWithinFiveDaysAtEnd merges 'was read' with 'could be read'. A possible-but-skipped read is not separately represented.
-/

namespace CaliforniaLaw.CIV.S1954_207

/-- A tenancy's submeter reading and bill situation (CIV 1954.207). -/
structure Case where
  /-- P02: days between the regular submeter reading and the tenant taking possession, if the regular reading came before possession; none if no regular reading preceded possession. -/
  regularReadingDaysBeforePossession : Option Nat := none
  /-- P03: the submeter is manually read. -/
  submeterManuallyRead : Bool := false
  /-- P04: the submeter was read within five days at the end of the tenancy (it could be). -/
  readWithinFiveDaysAtEnd : Bool := true
  /-- P04/P05: final month bill in cents computed from the actual end reading (if there is one). -/
  finalBillFromReadingCents : Nat := 0
  /-- P05: the previous month's bill amount, in cents. -/
  previousMonthBillCents : Nat := 0
  /-- P06: unpaid water service bill, in cents. -/
  unpaidWaterBillCents : Nat := 0
  /-- P06: the last water service bill showing the amount due is attached to the documentation required by Section 1950.5. -/
  lastBillAttachedToDocumentation : Bool := false
  deriving DecidableEq, Repr

/-- Whether the regular reading may be substituted for a reading after possession to establish usage (P02): true only if it occurred less than five days before possession. -/
/- "If the regular reading occurs less than five days prior to the tenant taking possession, that reading may be substituted to establish usage."
   Strictly less than five days: 4 yes, 5 no. -/
def regularReadingMaySubstitute (c : Case) : Bool :=
  match c.regularReadingDaysBeforePossession with
  | some d => decide (d < 5)
  | none => false

/-- Whether the first bill may be estimated using the rate in Section 1954.212(b) (P03): true if the submeter is manually read. -/
/- "If the submeter is manually read, the first bill may be estimated based on the rate established in subdivision (b) of Section 1954.212." -/
def firstBillMayBeEstimated (c : Case) : Bool :=
  c.submeterManuallyRead

/-- The final month's water bill in cents (P04, P05): the reading-based bill if read within five days, otherwise the previous month's bill amount. -/
/- "the submeter shall be read within five days, if possible. If the submeter cannot be read within five days at the end of a tenancy, the bill amount for the final month shall be based on the bill amount for the previous month." -/
def finalBillCents (c : Case) : Nat :=
  if c.readWithinFiveDaysAtEnd then c.finalBillFromReadingCents else c.previousMonthBillCents

/-- The most the landlord may deduct from the security deposit for the unpaid water bill, in cents (P06): the unpaid amount if the last bill is attached, else 0. Does not cover other deposit deductions. -/
/- "The landlord may, at his or her discretion, deduct an unpaid water service bill from the security deposit ... if the last water service bill showing the amount due is attached to the documentation required by Section 1950.5." -/
def maxDepositDeductionCents (c : Case) : Nat :=
  if c.lastBillAttachedToDocumentation then c.unpaidWaterBillCents else 0

#guard regularReadingMaySubstitute { regularReadingDaysBeforePossession := some 4 } = true
#guard regularReadingMaySubstitute { regularReadingDaysBeforePossession := some 5 } = false
#guard regularReadingMaySubstitute { regularReadingDaysBeforePossession := some 6 } = false
#guard regularReadingMaySubstitute { regularReadingDaysBeforePossession := some 0 } = true
#guard regularReadingMaySubstitute {} = false
#guard firstBillMayBeEstimated { submeterManuallyRead := true } = true
#guard firstBillMayBeEstimated {} = false
#guard finalBillCents { finalBillFromReadingCents := 500, previousMonthBillCents := 700 } = 500
#guard finalBillCents { readWithinFiveDaysAtEnd := false, finalBillFromReadingCents := 500, previousMonthBillCents := 700 } = 700
#guard maxDepositDeductionCents { unpaidWaterBillCents := 1200, lastBillAttachedToDocumentation := true } = 1200
#guard maxDepositDeductionCents { unpaidWaterBillCents := 1200 } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- regular reading 4 days before (P02): less than five days
#guard (regularReadingMaySubstitute {regularReadingDaysBeforePossession := some 4} == true)

-- regular reading 5 days before (P02): five is not less than five
#guard (regularReadingMaySubstitute {regularReadingDaysBeforePossession := some 5} == false)

-- regular reading 6 days before (P02): more than five
#guard (regularReadingMaySubstitute {regularReadingDaysBeforePossession := some 6} == false)

-- regular reading 1 day before (P02): less than five
#guard (regularReadingMaySubstitute {regularReadingDaysBeforePossession := some 1} == true)

-- no prior regular reading (P01 P02): must read after possession
#guard (regularReadingMaySubstitute {regularReadingDaysBeforePossession := none} == false)

-- 4 days before, not manual (P02 P03): substitution does not depend on manual reading
#guard (regularReadingMaySubstitute {regularReadingDaysBeforePossession := some 4, submeterManuallyRead := false} == true)

-- manual read: estimate (P03): manually read submeter
#guard (firstBillMayBeEstimated {submeterManuallyRead := true} == true)

-- not manual: no estimate (P03): estimate only allowed for manual read
#guard (firstBillMayBeEstimated {submeterManuallyRead := false} == false)

-- read within five days (P04): actual reading used
#guard (finalBillCents {readWithinFiveDaysAtEnd := true, finalBillFromReadingCents := 5000, previousMonthBillCents := 4000} == 5000)

-- not read within five days (P05): previous month's amount
#guard (finalBillCents {readWithinFiveDaysAtEnd := false, finalBillFromReadingCents := 5000, previousMonthBillCents := 4000} == 4000)

-- not read, reading 0, previous 3210 (P05): previous month's amount
#guard (finalBillCents {readWithinFiveDaysAtEnd := false, finalBillFromReadingCents := 0, previousMonthBillCents := 3210} == 3210)

-- read, lower than previous (P04): reading-based bill
#guard (finalBillCents {readWithinFiveDaysAtEnd := true, finalBillFromReadingCents := 1500, previousMonthBillCents := 9000} == 1500)

-- bill attached: deduct unpaid (P06): bill attached
#guard (maxDepositDeductionCents {unpaidWaterBillCents := 1234, lastBillAttachedToDocumentation := true} == 1234)

-- bill not attached (P06): condition not met
#guard (maxDepositDeductionCents {unpaidWaterBillCents := 1234, lastBillAttachedToDocumentation := false} == 0)

-- attached but nothing unpaid (P06): nothing unpaid
#guard (maxDepositDeductionCents {unpaidWaterBillCents := 0, lastBillAttachedToDocumentation := true} == 0)

end CaliforniaLaw.CIV.S1954_207
