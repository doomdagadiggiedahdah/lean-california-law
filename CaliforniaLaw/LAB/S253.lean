/-!
# Labor Code § 253

Status: **passed**

## The law

Stats. 1937, Ch. 90. In force from between 1937-01-01 and 1939-01-01 (exact day not in files).

**P01** The Labor Commissioner shall hear and decide all wage disputes arising in connection with seasonal labor and shall allow or reject any deductions made from such wages.

**P02** He shall reject all deductions made for gambling and liquor debts incurred by the employee during such employment.
-/

/-!
## Choices made where the text is open

- P02: "incurred by the employee during such employment" is read as applying to both gambling and liquor debts. A gambling or liquor debt from before the employment is not mandatory to reject.
- P02: "all deductions made for" such debts is read as rejecting the full amount of the deduction.
- P01: the Commissioner may allow or reject other deductions; no rule is given for those, so none is modelled.
-/

/-!
## Points a checker marked as unclear or missing

- 'incurred by the employee during such employment' is read as qualifying both gambling and liquor debts. That is the natural reading.
- Debts incurred by someone other than the employee cannot be expressed. The Deduction has no 'incurred by employee' field, so a gambling/liquor debt incurred by a third party during the employment would be counted as mandatory-rejected.
- P01 (the Commissioner hears all such disputes and may allow or reject other deductions) is discretionary and not modeled beyond excluding 'other' deductions from the mandatory total.
-/

namespace CaliforniaLaw.LAB.S253

/-- Kind of a deduction taken from seasonal labor wages. -/
inductive DeductionKind where
  /-- A gambling debt incurred by the employee during the employment (P02). -/
  | gambling
  /-- A liquor debt incurred by the employee during the employment (P02). -/
  | liquor
  /-- Any other deduction; the Commissioner allows or rejects it (P01). -/
  | other
  deriving DecidableEq, Repr

/-- One deduction made from the wages. -/
structure Deduction where
  /-- What the deduction was for (P02). -/
  kind : DeductionKind := .other
  /-- Amount of the deduction in cents. -/
  amountCents : Nat := 0
  /-- For a gambling or liquor debt: it was incurred by the employee during this employment (P02). -/
  incurredDuringEmployment : Bool := false
  deriving DecidableEq, Repr

/-- Facts about a wage dispute (LAB 253). -/
structure Case where
  /-- The wage dispute arises in connection with seasonal labor as defined in LAB 250 (P01). -/
  isSeasonalLabor : Bool := false
  /-- All deductions made from the wages (P01, P02). -/
  deductions : List Deduction := []
  deriving DecidableEq, Repr

/-- Total of deductions, in cents, that the Labor Commissioner must reject: gambling and liquor debts incurred by the employee during the employment (P02). It is 0 if the labor is not seasonal. It does not cover other deductions, which the Commissioner may allow or reject (P01). -/
/- "He shall reject all deductions made for gambling and liquor debts incurred by the employee during such employment."
   The "during such employment" is read as attaching to both gambling and liquor debts. -/
def mandatoryRejectedCents (c : Case) : Nat :=
  if c.isSeasonalLabor then
    c.deductions.foldl
      (fun (acc : Nat) (d : Deduction) =>
        if (decide (d.kind = DeductionKind.gambling) || decide (d.kind = DeductionKind.liquor))
            && d.incurredDuringEmployment
        then acc + d.amountCents else acc)
      0
  else 0

#guard mandatoryRejectedCents {} = 0
#guard mandatoryRejectedCents { isSeasonalLabor := true, deductions := [{ kind := .gambling, amountCents := 500, incurredDuringEmployment := true }] } = 500
#guard mandatoryRejectedCents { isSeasonalLabor := true, deductions := [{ kind := .liquor, amountCents := 700, incurredDuringEmployment := true }] } = 700
#guard mandatoryRejectedCents { isSeasonalLabor := false, deductions := [{ kind := .gambling, amountCents := 500, incurredDuringEmployment := true }] } = 0
#guard mandatoryRejectedCents { isSeasonalLabor := true, deductions := [{ kind := .gambling, amountCents := 500, incurredDuringEmployment := false }] } = 0
#guard mandatoryRejectedCents { isSeasonalLabor := true, deductions := [{ kind := .other, amountCents := 900, incurredDuringEmployment := true }] } = 0
#guard mandatoryRejectedCents { isSeasonalLabor := true, deductions := [{ kind := .gambling, amountCents := 500, incurredDuringEmployment := true }, { kind := .liquor, amountCents := 300, incurredDuringEmployment := true }, { kind := .other, amountCents := 100 }, { kind := .liquor, amountCents := 50, incurredDuringEmployment := false }] } = 800
#guard mandatoryRejectedCents { isSeasonalLabor := true, deductions := [{ kind := .gambling, amountCents := 0, incurredDuringEmployment := true }] } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- gambling debt during employment (P02): must reject gambling debts
#guard (mandatoryRejectedCents {isSeasonalLabor := true, deductions := [{kind := DeductionKind.gambling, amountCents := 500, incurredDuringEmployment := true}]} == 500)

-- liquor plus other (P01 P02): only liquor is mandatory
#guard (mandatoryRejectedCents {isSeasonalLabor := true, deductions := [{kind := DeductionKind.liquor, amountCents := 300, incurredDuringEmployment := true}, {kind := DeductionKind.other, amountCents := 1000}]} == 300)

-- gambling debt before employment (P02): only debts incurred during such employment
#guard (mandatoryRejectedCents {isSeasonalLabor := true, deductions := [{kind := DeductionKind.gambling, amountCents := 500, incurredDuringEmployment := false}]} == 0)

-- not seasonal labor (P01 P02): section covers seasonal labor only
#guard (mandatoryRejectedCents {isSeasonalLabor := false, deductions := [{kind := DeductionKind.gambling, amountCents := 500, incurredDuringEmployment := true}]} == 0)

-- no deductions (P02): nothing to reject
#guard (mandatoryRejectedCents {isSeasonalLabor := true} == 0)

-- mixed list (P01 P02): 500 + 250
#guard (mandatoryRejectedCents {isSeasonalLabor := true, deductions := [{kind := DeductionKind.gambling, amountCents := 500, incurredDuringEmployment := true}, {kind := DeductionKind.liquor, amountCents := 250, incurredDuringEmployment := true}, {kind := DeductionKind.gambling, amountCents := 100, incurredDuringEmployment := false}, {kind := DeductionKind.other, amountCents := 700}]} == 750)

-- only other deduction (P01): other deductions discretionary
#guard (mandatoryRejectedCents {isSeasonalLabor := true, deductions := [{kind := DeductionKind.other, amountCents := 1000}]} == 0)

-- two liquor debts (P02): 200 + 300
#guard (mandatoryRejectedCents {isSeasonalLabor := true, deductions := [{kind := DeductionKind.liquor, amountCents := 200, incurredDuringEmployment := true}, {kind := DeductionKind.liquor, amountCents := 300, incurredDuringEmployment := true}]} == 500)

-- liquor before, gambling during (P02): only during-employment debt
#guard (mandatoryRejectedCents {isSeasonalLabor := true, deductions := [{kind := DeductionKind.liquor, amountCents := 400, incurredDuringEmployment := false}, {kind := DeductionKind.gambling, amountCents := 100, incurredDuringEmployment := true}]} == 100)

-- not seasonal, liquor (P01 P02): seasonal labor only
#guard (mandatoryRejectedCents {isSeasonalLabor := false, deductions := [{kind := DeductionKind.liquor, amountCents := 300, incurredDuringEmployment := true}]} == 0)

-- other deduction flagged during employment (P01): not gambling or liquor
#guard (mandatoryRejectedCents {isSeasonalLabor := true, deductions := [{kind := DeductionKind.other, amountCents := 800, incurredDuringEmployment := true}]} == 0)

-- zero gambling deduction (P02): amount is zero
#guard (mandatoryRejectedCents {isSeasonalLabor := true, deductions := [{kind := DeductionKind.gambling, amountCents := 0, incurredDuringEmployment := true}]} == 0)

end CaliforniaLaw.LAB.S253
