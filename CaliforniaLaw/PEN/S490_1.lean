/-!
# Penal Code § 490.1

Status: **passed**

## The law

Stats. 1991, Ch. 638, Sec. 2 (AB 1826, 1991-92 session). In force from 1992-01-01.

**P01** (a) Petty theft, where the value of the money, labor, real or personal property taken is of a value which does not exceed fifty dollars ($50), may be charged as a misdemeanor or an infraction, at the discretion of the prosecutor, provided that the person charged with the offense has no other theft or theft-related conviction.

**P02** (b) Any offense charged as an infraction under this section shall be subject to the provisions of subdivision (d) of Section 17 and Sections 19.6 and 19.7.

**P03** A
violation which is an infraction under this section is punishable by a fine not exceeding two hundred fifty dollars ($250).
-/

/-!
## Choices made where the text is open

- "No other theft or theft-related conviction": I count any such conviction (any number above 0 blocks infraction charging). Confirm that earlier or later convictions are treated alike.
- "Does not exceed fifty dollars": I allow exactly $50 (5000 cents).
- Which offenses are "theft-related" is decided by whoever fills in otherTheftConvictions; the section does not say.
-/

/-!
## Points a checker marked as unclear or missing

- P02 (applying Penal Code 17(d), 19.6 and 19.7 to infractions) is not modelled. It changes no answer the model computes.
-/

namespace CaliforniaLaw.PEN.S490_1

/-- One petty theft charge (PEN 490.1). -/
structure Case where
  /-- The offense is petty theft (P01). -/
  isPettyTheft : Bool := true
  /-- Value of the money, labor, real or personal property taken, in cents (P01). -/
  valueCents : Nat := 0
  /-- Number of other theft or theft-related convictions the person has (P01). -/
  otherTheftConvictions : Nat := 0
  deriving DecidableEq, Repr

/-- 1 if the prosecutor may charge the offense as an infraction (at the prosecutor's discretion, as an
alternative to a misdemeanor), else 0. Does NOT say which the prosecutor chooses. -/
-- P01: "Petty theft, where the value of the money, labor, real or personal property taken is of a value which does not exceed fifty dollars ($50), may be charged as a misdemeanor or an infraction, at the discretion of the prosecutor, provided that the person charged with the offense has no other theft or theft-related conviction."
def mayChargeAsInfraction (c : Case) : Nat :=
  if c.isPettyTheft && decide (c.valueCents ≤ 5000) && decide (c.otherTheftConvictions = 0) then 1 else 0

/-- Maximum fine in cents if charged as an infraction under this section (25000 = $250); 0 if the
offense is not eligible for infraction charging. Does NOT cover misdemeanor punishment. -/
-- P03: "A violation which is an infraction under this section is punishable by a fine not exceeding two hundred fifty dollars ($250)."
def maxInfractionFineCents (c : Case) : Nat :=
  if mayChargeAsInfraction c = 1 then 25000 else 0

#guard mayChargeAsInfraction { valueCents := 5000 } = 1
#guard mayChargeAsInfraction { valueCents := 5001 } = 0
#guard mayChargeAsInfraction { valueCents := 4999 } = 1
#guard mayChargeAsInfraction { valueCents := 0 } = 1
#guard mayChargeAsInfraction { valueCents := 1000, otherTheftConvictions := 1 } = 0
#guard mayChargeAsInfraction { valueCents := 1000, isPettyTheft := false } = 0
#guard maxInfractionFineCents { valueCents := 5000 } = 25000
#guard maxInfractionFineCents { valueCents := 5001 } = 0
#guard maxInfractionFineCents { valueCents := 100, otherTheftConvictions := 2 } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- exactly $50, no priors (P01): does not exceed $50
#guard (mayChargeAsInfraction {isPettyTheft := true, valueCents := 5000, otherTheftConvictions := 0} == 1)

-- $49.99, no priors (P01): under $50
#guard (mayChargeAsInfraction {isPettyTheft := true, valueCents := 4999, otherTheftConvictions := 0} == 1)

-- $50.01, no priors (P01): exceeds $50
#guard (mayChargeAsInfraction {isPettyTheft := true, valueCents := 5001, otherTheftConvictions := 0} == 0)

-- value zero (P01): does not exceed $50
#guard (mayChargeAsInfraction {isPettyTheft := true, valueCents := 0, otherTheftConvictions := 0} == 1)

-- one prior theft conviction (P01): must have no other theft conviction
#guard (mayChargeAsInfraction {isPettyTheft := true, valueCents := 2000, otherTheftConvictions := 1} == 0)

-- $50 with two priors (P01): prior convictions bar infraction
#guard (mayChargeAsInfraction {isPettyTheft := true, valueCents := 5000, otherTheftConvictions := 2} == 0)

-- not petty theft (P01): section covers petty theft only
#guard (mayChargeAsInfraction {isPettyTheft := false, valueCents := 2000, otherTheftConvictions := 0} == 0)

-- fine cap at $50 (P01 P03): infraction fine not exceeding $250
#guard (maxInfractionFineCents {isPettyTheft := true, valueCents := 5000, otherTheftConvictions := 0} == 25000)

-- fine cap at $1 (P03): $250 maximum
#guard (maxInfractionFineCents {isPettyTheft := true, valueCents := 100, otherTheftConvictions := 0} == 25000)

-- fine at $50.01 (P01 P03): not eligible for infraction
#guard (maxInfractionFineCents {isPettyTheft := true, valueCents := 5001, otherTheftConvictions := 0} == 0)

-- fine with prior (P01 P03): not eligible
#guard (maxInfractionFineCents {isPettyTheft := true, valueCents := 1000, otherTheftConvictions := 1} == 0)

-- fine not petty theft (P01 P03): not eligible
#guard (maxInfractionFineCents {isPettyTheft := false, valueCents := 1000, otherTheftConvictions := 0} == 0)

-- fine at $49.99 (P01 P03): eligible, $250 cap
#guard (maxInfractionFineCents {isPettyTheft := true, valueCents := 4999, otherTheftConvictions := 0} == 25000)

end CaliforniaLaw.PEN.S490_1
