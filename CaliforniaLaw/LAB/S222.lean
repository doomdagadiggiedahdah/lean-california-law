/-!
# Labor Code § 222

Status: **passed**

## The law

Stats. 1939, Ch. 1062. In force from between 1939-01-01 and 1941-01-01 (exact day not in files).

**P01** It shall be unlawful, in case of any wage agreement arrived at through collective bargaining, either wilfully or unlawfully or with intent to defraud an employee, a competitor, or any other person, to withhold from said employee any part of the wage agreed upon.
-/

/-!
## Choices made where the text is open

- "either wilfully or unlawfully or with intent to defraud": I read the three as alternatives. Another reading is "wilfully" modifying both of the others. Confirm.
- "unlawfully" is not defined in the text; the header takes it as an independent fact (unlawful apart from this section).
- The text sets no penalty or remedy; none is modelled.
-/

namespace CaliforniaLaw.LAB.S222

/-- Facts about one withholding of wages (LAB 222). -/
structure Case where
  /-- P01: the wage agreement was arrived at through collective bargaining. -/
  collectiveBargainingAgreement : Bool := false
  /-- P01: amount of the agreed wage withheld from the employee, in cents. -/
  withheldCents : Nat := 0
  /-- P01: the withholding was wilful. -/
  wilful : Bool := false
  /-- P01: the withholding was unlawful (independently of this section). -/
  unlawfulWithholding : Bool := false
  /-- P01: done with intent to defraud an employee, a competitor, or any other person. -/
  intentToDefraud : Bool := false
  deriving DecidableEq, Repr

/-- Cents of agreed wage whose withholding is made unlawful by this section: `withheldCents` if the wage came from collective bargaining and the withholding was wilful, unlawful, or with intent to defraud; else 0. Does NOT cover penalties or remedies. -/
-- "It shall be unlawful, in case of any wage agreement arrived at through collective
-- bargaining, either wilfully or unlawfully or with intent to defraud an employee, a
-- competitor, or any other person, to withhold from said employee any part of the wage agreed upon."
-- Reading: the three states of mind are alternatives; the collective bargaining condition is required.
def unlawfullyWithheldCents (c : Case) : Nat :=
  if c.collectiveBargainingAgreement && (c.wilful || c.unlawfulWithholding || c.intentToDefraud) then
    c.withheldCents
  else
    0

#guard unlawfullyWithheldCents {} == 0
#guard unlawfullyWithheldCents { collectiveBargainingAgreement := true, withheldCents := 5000, wilful := true } == 5000
#guard unlawfullyWithheldCents { collectiveBargainingAgreement := true, withheldCents := 5000, unlawfulWithholding := true } == 5000
#guard unlawfullyWithheldCents { collectiveBargainingAgreement := true, withheldCents := 5000, intentToDefraud := true } == 5000
#guard unlawfullyWithheldCents { collectiveBargainingAgreement := true, withheldCents := 5000 } == 0
#guard unlawfullyWithheldCents { withheldCents := 5000, wilful := true, intentToDefraud := true } == 0
#guard unlawfullyWithheldCents { collectiveBargainingAgreement := true, withheldCents := 0, wilful := true } == 0
#guard unlawfullyWithheldCents { collectiveBargainingAgreement := true, withheldCents := 1, wilful := true, unlawfulWithholding := true, intentToDefraud := true } == 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- CBA wage, wilful withholding (P01): wilful withholding of agreed wage
#guard (unlawfullyWithheldCents {collectiveBargainingAgreement := true, withheldCents := 5000, wilful := true} == 5000)

-- CBA wage, unlawful withholding (P01): unlawfully suffices
#guard (unlawfullyWithheldCents {collectiveBargainingAgreement := true, withheldCents := 5000, unlawfulWithholding := true} == 5000)

-- CBA wage, intent to defraud (P01): intent to defraud suffices
#guard (unlawfullyWithheldCents {collectiveBargainingAgreement := true, withheldCents := 12345, intentToDefraud := true} == 12345)

-- CBA wage, all three (P01): counted once
#guard (unlawfullyWithheldCents {collectiveBargainingAgreement := true, withheldCents := 777, wilful := true, unlawfulWithholding := true, intentToDefraud := true} == 777)

-- CBA wage, innocent withholding (P01): none of the mental states
#guard (unlawfullyWithheldCents {collectiveBargainingAgreement := true, withheldCents := 5000} == 0)

-- no CBA, wilful (P01): section only covers collectively bargained wages
#guard (unlawfullyWithheldCents {collectiveBargainingAgreement := false, withheldCents := 5000, wilful := true} == 0)

-- no CBA, intent to defraud (P01): not a CBA wage
#guard (unlawfullyWithheldCents {collectiveBargainingAgreement := false, withheldCents := 5000, intentToDefraud := true} == 0)

-- no CBA, unlawful (P01): not a CBA wage
#guard (unlawfullyWithheldCents {collectiveBargainingAgreement := false, withheldCents := 5000, unlawfulWithholding := true} == 0)

-- CBA wilful but nothing withheld (P01): nothing withheld
#guard (unlawfullyWithheldCents {collectiveBargainingAgreement := true, withheldCents := 0, wilful := true} == 0)

-- CBA wilful one cent (P01): any part of the wage
#guard (unlawfullyWithheldCents {collectiveBargainingAgreement := true, withheldCents := 1, wilful := true} == 1)

-- nothing at all (P01): defaults
#guard (unlawfullyWithheldCents {} == 0)

-- CBA, wilful and defraud (P01): full withheld amount
#guard (unlawfullyWithheldCents {collectiveBargainingAgreement := true, withheldCents := 250000, wilful := true, intentToDefraud := true} == 250000)

end CaliforniaLaw.LAB.S222
