/-!
# Labor Code § 223

Status: **passed**

## The law

Stats. 1937, Ch. 357. In force from between 1937-01-01 and 1939-01-01 (exact day not in files).

**P01** Where any statute or contract requires an employer to maintain the designated wage scale, it shall be unlawful to secretly pay a lower wage while purporting to pay the wage designated by statute or by contract.
-/

/-!
## Points a checker marked as unclear or missing

- 'Secretly' and 'while purporting to pay the designated wage' are separate Bool fields that must both be true. In practice they overlap heavily, but requiring both matches the words.
-/

namespace CaliforniaLaw.LAB.S223

/-- Facts about an employer's wage payment (LAB 223). -/
structure Case where
  /-- P01: a statute or contract requires the employer to maintain a designated wage scale. -/
  wageScaleRequired : Bool := false
  /-- P01: the wage actually paid is lower than the designated wage. -/
  paidLowerWage : Bool := false
  /-- P01: the employer purports to pay the designated wage while doing so (the lower payment is concealed). -/
  purportsToPayDesignatedWage : Bool := false
  /-- P01: the lower payment is made secretly. -/
  paidSecretly : Bool := false
  deriving DecidableEq, Repr

-- P01: "Where any statute or contract requires an employer to maintain the designated wage scale, it shall be
-- unlawful to secretly pay a lower wage while purporting to pay the wage designated by statute or by contract."
def secretLowerWageUnlawful (c : Case) : Bool :=
  c.wageScaleRequired && c.paidLowerWage && c.paidSecretly && c.purportsToPayDesignatedWage

#guard secretLowerWageUnlawful { wageScaleRequired := true, paidLowerWage := true, paidSecretly := true, purportsToPayDesignatedWage := true } == true
#guard secretLowerWageUnlawful { wageScaleRequired := false, paidLowerWage := true, paidSecretly := true, purportsToPayDesignatedWage := true } == false
#guard secretLowerWageUnlawful { wageScaleRequired := true, paidLowerWage := false, paidSecretly := true, purportsToPayDesignatedWage := true } == false
#guard secretLowerWageUnlawful { wageScaleRequired := true, paidLowerWage := true, paidSecretly := false, purportsToPayDesignatedWage := true } == false
#guard secretLowerWageUnlawful { wageScaleRequired := true, paidLowerWage := true, paidSecretly := true, purportsToPayDesignatedWage := false } == false
#guard secretLowerWageUnlawful {} == false
#guard secretLowerWageUnlawful { paidLowerWage := true, paidSecretly := true, purportsToPayDesignatedWage := true } == false
#guard secretLowerWageUnlawful { wageScaleRequired := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all elements (P01): required scale, lower wage paid secretly while purporting to pay the scale
#guard (secretLowerWageUnlawful ({wageScaleRequired := true, paidLowerWage := true, purportsToPayDesignatedWage := true, paidSecretly := true} : Case) == true)

-- no required scale (P01): only where a statute or contract requires the scale
#guard (secretLowerWageUnlawful ({wageScaleRequired := false, paidLowerWage := true, purportsToPayDesignatedWage := true, paidSecretly := true} : Case) == false)

-- not lower (P01): must pay a lower wage
#guard (secretLowerWageUnlawful ({wageScaleRequired := true, paidLowerWage := false, purportsToPayDesignatedWage := true, paidSecretly := true} : Case) == false)

-- not purporting (P01): must purport to pay the designated wage
#guard (secretLowerWageUnlawful ({wageScaleRequired := true, paidLowerWage := true, purportsToPayDesignatedWage := false, paidSecretly := true} : Case) == false)

-- openly lower (P01): must be secret
#guard (secretLowerWageUnlawful ({wageScaleRequired := true, paidLowerWage := true, purportsToPayDesignatedWage := true, paidSecretly := false} : Case) == false)

-- all false (P01): nothing met
#guard (secretLowerWageUnlawful ({} : Case) == false)

-- open lower without pretence (P01): neither secret nor purporting
#guard (secretLowerWageUnlawful ({wageScaleRequired := true, paidLowerWage := true} : Case) == false)

-- secret and purporting but no lower wage, no scale (P01): no scale required and no lower wage
#guard (secretLowerWageUnlawful ({purportsToPayDesignatedWage := true, paidSecretly := true} : Case) == false)

-- no scale, only lower wage (P01): missing other elements
#guard (secretLowerWageUnlawful ({paidLowerWage := true} : Case) == false)

-- scale required, nothing else (P01): no lower wage paid
#guard (secretLowerWageUnlawful ({wageScaleRequired := true} : Case) == false)

-- scale, secret, purporting, but full wage (P01): no lower wage
#guard (secretLowerWageUnlawful ({wageScaleRequired := true, purportsToPayDesignatedWage := true, paidSecretly := true} : Case) == false)

-- scale, lower, secret, not purporting (P01): must purport to pay designated wage
#guard (secretLowerWageUnlawful ({wageScaleRequired := true, paidLowerWage := true, paidSecretly := true} : Case) == false)

end CaliforniaLaw.LAB.S223
