/-!
# Civil Code § 1709

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** One who willfully deceives another with intent to induce him to alter his position to his injury or risk, is liable for any damage which he thereby suffers.
-/

/-!
## Choices made where the text is open

- Whether the plaintiff must actually have altered their position and relied on the deceit is not stated in so many words; "thereby suffers" is taken as already covered by the header's damageSufferedCents.
-/

/-!
## Points a checker marked as unclear or missing

- The facts do not model whether the plaintiff actually changed position or whether the damage was caused by the deception. Both are folded into damageSufferedCents being damage 'because of the deception'.
-/

namespace CaliforniaLaw.CIV.S1709

/-- Facts about an alleged deceit (CIV 1709). -/
structure Case where
  /-- The defendant willfully deceived the plaintiff (P01). -/
  willfullyDeceived : Bool := false
  /-- The defendant intended to induce the plaintiff to alter their position to their injury or risk (P01). -/
  intentToInduceAlteration : Bool := false
  /-- Damage in cents the plaintiff suffered because of the deception (P01). -/
  damageSufferedCents : Nat := 0
  deriving DecidableEq, Repr

/-- Amount in cents of damage the deceiver is liable for under this section; 0 if not liable. Does NOT cover punitive damages or other remedies. -/
-- P01: "One who willfully deceives another with intent to induce him to alter his position to his
-- injury or risk, is liable for any damage which he thereby suffers."
-- Reading: liable for all damage suffered when both willful deceit and the intent are present.
def liabilityCents (c : Case) : Nat :=
  if c.willfullyDeceived && c.intentToInduceAlteration then c.damageSufferedCents else 0

#guard liabilityCents { willfullyDeceived := true, intentToInduceAlteration := true, damageSufferedCents := 10000 } = 10000
#guard liabilityCents { willfullyDeceived := true, intentToInduceAlteration := true, damageSufferedCents := 1 } = 1
#guard liabilityCents { willfullyDeceived := true, intentToInduceAlteration := true, damageSufferedCents := 0 } = 0
#guard liabilityCents { willfullyDeceived := true, damageSufferedCents := 10000 } = 0
#guard liabilityCents { intentToInduceAlteration := true, damageSufferedCents := 10000 } = 0
#guard liabilityCents { damageSufferedCents := 10000 } = 0
#guard liabilityCents {} = 0
#guard liabilityCents { willfullyDeceived := true, intentToInduceAlteration := true, damageSufferedCents := 123456789 } = 123456789

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- deceit with damage (P01): liable for any damage suffered
#guard (liabilityCents {willfullyDeceived := true, intentToInduceAlteration := true, damageSufferedCents := 100000} == 100000)

-- one cent damage (P01): any damage
#guard (liabilityCents {willfullyDeceived := true, intentToInduceAlteration := true, damageSufferedCents := 1} == 1)

-- no damage (P01): nothing suffered
#guard (liabilityCents {willfullyDeceived := true, intentToInduceAlteration := true, damageSufferedCents := 0} == 0)

-- no intent (P01): intent to induce required
#guard (liabilityCents {willfullyDeceived := true, intentToInduceAlteration := false, damageSufferedCents := 100000} == 0)

-- not willful (P01): willful deceit required
#guard (liabilityCents {willfullyDeceived := false, intentToInduceAlteration := true, damageSufferedCents := 100000} == 0)

-- neither willful nor intent (P01): no deceit
#guard (liabilityCents {willfullyDeceived := false, intentToInduceAlteration := false, damageSufferedCents := 100000} == 0)

-- large damage (P01): any damage, no cap
#guard (liabilityCents {willfullyDeceived := true, intentToInduceAlteration := true, damageSufferedCents := 123456789} == 123456789)

-- 99 cents (P01): any damage
#guard (liabilityCents {willfullyDeceived := true, intentToInduceAlteration := true, damageSufferedCents := 99} == 99)

-- no intent, one cent (P01): intent required
#guard (liabilityCents {willfullyDeceived := true, intentToInduceAlteration := false, damageSufferedCents := 1} == 0)

-- not willful, one cent (P01): willfulness required
#guard (liabilityCents {willfullyDeceived := false, intentToInduceAlteration := true, damageSufferedCents := 1} == 0)

-- nothing (P01): no facts
#guard (liabilityCents {} == 0)

-- no deceit, no damage (P01): nothing
#guard (liabilityCents {willfullyDeceived := false, intentToInduceAlteration := false, damageSufferedCents := 0} == 0)

end CaliforniaLaw.CIV.S1709
