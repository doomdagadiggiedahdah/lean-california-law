/-!
# Civil Code § 3356

Status: **passed**

## The law

Amended by Code Amendments 1873-74, Ch. 612.. In force from between 0001-01-01 and 1990-01-01 (exact day not in files).

**P01** Section Thirty-three Hundred and Fifty-six.

**P02** For the purpose of estimating damages, the value of an instrument in writing is presumed to be equal to that of the property to which it entitles its owner.
-/

/-!
## Points a checker marked as unclear or missing

- The 'for the purpose of estimating damages' context is folded into the isInstrumentInWriting flag, not given its own field.
- P02 creates a presumption, which can be rebutted. The facts have no way to express rebutting evidence, so the code always returns the presumed value. The code's doc comment says this is out of scope.
-/

namespace CaliforniaLaw.CIV.S3356

/-- Facts for CIV 3356 (P02): value of a written instrument for estimating damages. -/
structure Case where
  /-- The item is an instrument in writing and the value is being estimated for damages (P02). -/
  isInstrumentInWriting : Bool := false
  /-- Value, in cents, of the property to which the instrument entitles its owner (P02). -/
  entitledPropertyValueCents : Nat := 0
  deriving DecidableEq, Repr

/-- Presumed value in cents of the instrument for estimating damages: some of the entitled property's value if it is an instrument in writing (P02), none otherwise.
Does NOT cover rebuttal of the presumption or other damages. -/
/- "For the purpose of estimating damages, the value of an instrument in writing is presumed to be equal to that of the property to which it entitles its owner." -/
def presumedValueCents (c : Case) : Option Nat :=
  if c.isInstrumentInWriting then some c.entitledPropertyValueCents else none

#guard presumedValueCents {} = none
#guard presumedValueCents { entitledPropertyValueCents := 500 } = none
#guard presumedValueCents { isInstrumentInWriting := true } = some 0
#guard presumedValueCents { isInstrumentInWriting := true, entitledPropertyValueCents := 1 } = some 1
#guard presumedValueCents { isInstrumentInWriting := true, entitledPropertyValueCents := 500 } = some 500
#guard presumedValueCents { isInstrumentInWriting := true, entitledPropertyValueCents := 99999999 } = some 99999999
#guard presumedValueCents { isInstrumentInWriting := false, entitledPropertyValueCents := 1 } = none
#guard presumedValueCents { isInstrumentInWriting := true, entitledPropertyValueCents := 100 } ≠ some 101

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- instrument, $1000 property (P02): presumed equal to entitled property value
#guard (presumedValueCents {isInstrumentInWriting := true, entitledPropertyValueCents := 100000} == some 100000)

-- not instrument (P02): presumption only for instruments in writing
#guard (presumedValueCents {isInstrumentInWriting := false, entitledPropertyValueCents := 100000} == (none : Option Nat))

-- instrument, zero property (P02): equal to property value of 0
#guard (presumedValueCents {isInstrumentInWriting := true, entitledPropertyValueCents := 0} == some 0)

-- not instrument, zero (P02): not an instrument
#guard (presumedValueCents {} == (none : Option Nat))

-- instrument, 1 cent (P02): equal
#guard (presumedValueCents {isInstrumentInWriting := true, entitledPropertyValueCents := 1} == some 1)

-- instrument, 99 cents (P02): equal, no rounding
#guard (presumedValueCents {isInstrumentInWriting := true, entitledPropertyValueCents := 99} == some 99)

-- instrument, $12,345.67 (P02): equal
#guard (presumedValueCents {isInstrumentInWriting := true, entitledPropertyValueCents := 1234567} == some 1234567)

-- instrument, large value (P02): no cap
#guard (presumedValueCents {isInstrumentInWriting := true, entitledPropertyValueCents := 9999999999} == some 9999999999)

-- not instrument, 1 cent (P02): not an instrument
#guard (presumedValueCents {isInstrumentInWriting := false, entitledPropertyValueCents := 1} == (none : Option Nat))

-- not instrument, large (P02): not an instrument
#guard (presumedValueCents {isInstrumentInWriting := false, entitledPropertyValueCents := 9999999999} == (none : Option Nat))

-- instrument, $50 (P02): equal, not more
#guard (presumedValueCents {isInstrumentInWriting := true, entitledPropertyValueCents := 5000} == some 5000)

-- instrument, not value plus one (P02): exactly equal, not adjusted
#guard (presumedValueCents {isInstrumentInWriting := true, entitledPropertyValueCents := 5000} != some 5001)

end CaliforniaLaw.CIV.S3356
