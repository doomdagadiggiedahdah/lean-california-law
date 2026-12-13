/-!
# Civil Code § 3336

Status: **passed**

## The law

Stats. 1931, Ch. 633. In force from between 1931-01-01 and 1933-01-01 (exact day not in files).

**P01** The detriment caused by the wrongful conversion of personal property is presumed to be:

**P02** First—The value of the property at the time of the conversion, with the interest from that time, or, an amount sufficient to indemnify the party injured for the loss which is the natural, reasonable and proximate result of the wrongful act complained of and which a proper degree of prudence on his part would not have averted; and
Second—A fair compensation for the time and money properly expended in pursuit of the property.
-/

/-!
## Choices made where the text is open

- P02: "First ... or ... Second": I read the Second item (pursuit compensation) as ADDED to whichever First alternative applies, not as another alternative. Please confirm.
- P02: The choice between value plus interest and the indemnity amount is taken from the header fact useIndemnityAlternative; the text does not say who chooses or whether the larger must be taken.
- P01: The detriment is only "presumed"; whether it can be rebutted is not modelled.
- P02: Whether "fair compensation" and the indemnity amount are determined by a court is left to the input numbers.
-/

/-!
## Points a checker marked as unclear or missing

- P02 First joins value+interest and the indemnity amount with a plain 'or'. It says nothing about who picks or about a 'greater of'. The code lets the injured party choose with a flag, which is a fair reading.
- The conditions that the conversion is wrongful and the property is personal are not facts in the model. They are assumed by the structure's doc comment.
- Interest and the indemnity amount (including excluding losses that prudence would have averted) are entered as already-computed inputs. The model does not check the prudence limit.
-/

namespace CaliforniaLaw.CIV.S3336

/-- Facts about a wrongful conversion of personal property. All money in cents. -/
structure Case where
  /-- P02 First: value of the property at the time of conversion, in cents. -/
  valueAtConversionCents : Nat := 0
  /-- P02 First: interest on that value from the time of conversion, in cents (already computed). -/
  interestCents : Nat := 0
  /-- P02 First: the injured party claims the alternative, an amount sufficient to indemnify for loss instead of value plus interest. -/
  useIndemnityAlternative : Bool := false
  /-- P02 First: the indemnity amount in cents: loss that is the natural, reasonable and proximate result of the wrong and that proper prudence would not have averted. -/
  indemnityLossCents : Nat := 0
  /-- P02 Second: fair compensation in cents for time and money properly expended in pursuit of the property. -/
  pursuitCompensationCents : Nat := 0
  deriving DecidableEq, Repr

/-- Presumed detriment in cents: First (value plus interest, or the indemnity amount if chosen) plus Second (pursuit compensation). Does not cover punitive damages. -/
/- P01: "The detriment caused by the wrongful conversion of personal property is presumed to be:"
   P02: "First—The value of the property at the time of the conversion, with the interest from that time,
   or, an amount sufficient to indemnify the party injured for the loss which is the natural, reasonable
   and proximate result of the wrongful act complained of and which a proper degree of prudence on his
   part would not have averted; and Second—A fair compensation for the time and money properly expended
   in pursuit of the property." First is one of two alternatives; Second is added. -/
def presumedDetrimentCents (c : Case) : Nat :=
  (if c.useIndemnityAlternative then c.indemnityLossCents
   else c.valueAtConversionCents + c.interestCents) + c.pursuitCompensationCents

#guard presumedDetrimentCents {} == 0
#guard presumedDetrimentCents { valueAtConversionCents := 10000, interestCents := 500 } == 10500
#guard presumedDetrimentCents { valueAtConversionCents := 10000, interestCents := 500, pursuitCompensationCents := 300 } == 10800
#guard presumedDetrimentCents { valueAtConversionCents := 10000, interestCents := 500, useIndemnityAlternative := true, indemnityLossCents := 7000 } == 7000
#guard presumedDetrimentCents { valueAtConversionCents := 10000, interestCents := 500, useIndemnityAlternative := true, indemnityLossCents := 7000, pursuitCompensationCents := 300 } == 7300
#guard presumedDetrimentCents { valueAtConversionCents := 10000, indemnityLossCents := 7000 } == 10000
#guard presumedDetrimentCents { useIndemnityAlternative := true, indemnityLossCents := 0, valueAtConversionCents := 5 } == 0
#guard presumedDetrimentCents { pursuitCompensationCents := 1 } == 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- value plus interest plus pursuit (P01 P02): 10000 + 500 + 200
#guard (presumedDetrimentCents { valueAtConversionCents := 10000, interestCents := 500, pursuitCompensationCents := 200 } == 10700)

-- indemnity alternative chosen (P02): indemnity 20000 replaces value plus interest, plus 200
#guard (presumedDetrimentCents { valueAtConversionCents := 10000, interestCents := 500, useIndemnityAlternative := true, indemnityLossCents := 20000, pursuitCompensationCents := 200 } == 20200)

-- indemnity amount given but not chosen (P02): value plus interest used
#guard (presumedDetrimentCents { valueAtConversionCents := 10000, interestCents := 500, indemnityLossCents := 20000, pursuitCompensationCents := 200 } == 10700)

-- indemnity chosen and lower than value (P02): alternative replaces value plus interest; no pursuit
#guard (presumedDetrimentCents { valueAtConversionCents := 10000, interestCents := 500, useIndemnityAlternative := true, indemnityLossCents := 5000 } == 5000)

-- indemnity chosen and zero (P02): only pursuit remains
#guard (presumedDetrimentCents { valueAtConversionCents := 10000, useIndemnityAlternative := true, indemnityLossCents := 0, pursuitCompensationCents := 300 } == 300)

-- all zero (P01 P02): nothing to add
#guard (presumedDetrimentCents {} == 0)

-- value only (P02): value at conversion
#guard (presumedDetrimentCents { valueAtConversionCents := 12345 } == 12345)

-- interest only (P02): interest from time of conversion
#guard (presumedDetrimentCents { interestCents := 50 } == 50)

-- pursuit only (P02): Second item alone
#guard (presumedDetrimentCents { pursuitCompensationCents := 999 } == 999)

-- large value case (P02): 100000 + 7000 + 3000
#guard (presumedDetrimentCents { valueAtConversionCents := 100000, interestCents := 7000, pursuitCompensationCents := 3000 } == 110000)

-- indemnity plus pursuit (P02): 150000 + 2500
#guard (presumedDetrimentCents { useIndemnityAlternative := true, indemnityLossCents := 150000, pursuitCompensationCents := 2500 } == 152500)

-- ones (P02): 1 + 1 + 1
#guard (presumedDetrimentCents { valueAtConversionCents := 1, interestCents := 1, pursuitCompensationCents := 1 } == 3)

-- indemnity chosen ignores interest (P02): interest is part of the first alternative only
#guard (presumedDetrimentCents { interestCents := 4000, useIndemnityAlternative := true, indemnityLossCents := 1000 } == 1000)

end CaliforniaLaw.CIV.S3336
