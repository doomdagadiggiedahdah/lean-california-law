/-!
# Vehicle Code § 23578

Status: **passed**

## The law

Stats. 2018, Ch. 177, Sec. 2 (AB 2717, 2017-18 session). In force from 2019-01-01.

**P01** In addition to any other provision of this code, if a person is convicted of a violation of Section 23152 or 23153, the court shall consider a concentration of alcohol in the person’s blood of 0.15 percent or more, by weight, or the refusal of the person to take a breath or urine test, as a special factor that may justify enhancing the penalties in sentencing, in determining whether to grant probation, and, if probation is granted, in determining additional or enhanced terms and conditions of probation.
-/

/-!
## Choices made where the text is open

- header: BAC is given in thousandths of a percent, so a reading of 0.1495 cannot be expressed. I treat 150 as the threshold (150 or more triggers).
-/

/-!
## Points a checker marked as unclear or missing

- BAC is a Nat in thousandths of a percent, so a value such as 0.1495 cannot be entered exactly. Truncating gives 149 (correctly below 0.15); rounding up to 150 would wrongly trigger the factor. The result depends on how the caller converts the value.
-/

namespace CaliforniaLaw.VEH.S23578

/-- Facts about a sentencing after a conviction. -/
structure Case where
  /-- The person is convicted of a violation of Section 23152 or 23153 (P01). -/
  convicted : Bool := true
  /-- Blood alcohol concentration by weight, in thousandths of a percent (0.15 percent = 150) (P01). -/
  bacThousandthsPercent : Nat := 0
  /-- The person refused to take a breath or urine test (P01). -/
  refusedBreathOrUrine : Bool := false
  deriving DecidableEq, Repr

/-- Whether the court must consider the BAC or refusal as a special factor that may justify enhanced penalties, in deciding probation, and in setting probation terms (P01). Does NOT say whether penalties are actually enhanced. -/
-- "if a person is convicted of a violation of Section 23152 or 23153, the court shall consider a
--  concentration of alcohol in the person's blood of 0.15 percent or more, by weight, or the refusal
--  of the person to take a breath or urine test, as a special factor ..."
-- Conviction is required; then either 0.15 percent or more (150 or more here) OR refusal.
def mustConsiderSpecialFactor (c : Case) : Bool :=
  c.convicted && (decide (c.bacThousandthsPercent ≥ 150) || c.refusedBreathOrUrine)

#guard mustConsiderSpecialFactor {} == false
#guard mustConsiderSpecialFactor { bacThousandthsPercent := 150 } == true
#guard mustConsiderSpecialFactor { bacThousandthsPercent := 149 } == false
#guard mustConsiderSpecialFactor { bacThousandthsPercent := 151 } == true
#guard mustConsiderSpecialFactor { refusedBreathOrUrine := true } == true
#guard mustConsiderSpecialFactor { bacThousandthsPercent := 200, refusedBreathOrUrine := true } == true
#guard mustConsiderSpecialFactor { convicted := false, bacThousandthsPercent := 200 } == false
#guard mustConsiderSpecialFactor { convicted := false, refusedBreathOrUrine := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- BAC exactly 0.15 (P01): 0.15 percent or more
#guard (mustConsiderSpecialFactor {bacThousandthsPercent := 150} == true)

-- BAC 0.149 (P01): under 0.15, no refusal
#guard (mustConsiderSpecialFactor {bacThousandthsPercent := 149} == false)

-- BAC 0.151 (P01): over 0.15
#guard (mustConsiderSpecialFactor {bacThousandthsPercent := 151} == true)

-- BAC 0, no refusal (P01): no special factor
#guard (mustConsiderSpecialFactor {} == false)

-- refused test (P01): refusal is a special factor
#guard (mustConsiderSpecialFactor {refusedBreathOrUrine := true} == true)

-- refused and low BAC (P01): refusal alone suffices
#guard (mustConsiderSpecialFactor {bacThousandthsPercent := 80, refusedBreathOrUrine := true} == true)

-- refused and high BAC (P01): both factors
#guard (mustConsiderSpecialFactor {bacThousandthsPercent := 200, refusedBreathOrUrine := true} == true)

-- not convicted, high BAC (P01): applies only on conviction
#guard (mustConsiderSpecialFactor {convicted := false, bacThousandthsPercent := 200} == false)

-- not convicted, refused (P01): applies only on conviction
#guard (mustConsiderSpecialFactor {convicted := false, refusedBreathOrUrine := true} == false)

-- BAC 0.30 (P01): well over 0.15
#guard (mustConsiderSpecialFactor {bacThousandthsPercent := 300} == true)

-- BAC 0.08 no refusal (P01): under 0.15
#guard (mustConsiderSpecialFactor {bacThousandthsPercent := 80} == false)

-- not convicted, exactly 0.15 (P01): applies only on conviction
#guard (mustConsiderSpecialFactor {convicted := false, bacThousandthsPercent := 150} == false)

end CaliforniaLaw.VEH.S23578
