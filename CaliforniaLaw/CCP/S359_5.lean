/-!
# Code of Civil Procedure § 359.5

Status: **passed**

## The law

Stats. 1982, Ch. 106, Sec. 1. In force from between 1982-01-01 and 1984-01-01 (exact day not in files).

**P01** If the obligations under a surety bond are conditioned upon performance of the principal, the expiration of the statute of limitations with respect to the obligations of the principal, other than the obligations of the principal under the bond, shall also bar an action against the principal or surety under the bond, unless the terms of the bond provide otherwise.
-/

/-!
## Choices made where the text is open

- "unless the terms of the bond provide otherwise": I read it as defeating the whole bar. It is unclear how specific the bond term must be.
- "shall also bar an action": I read "also" as meaning the bar applies in addition to the bond's own limits, not instead of them.
-/

namespace CaliforniaLaw.CCP.S359_5

/-- Facts about a surety bond and an action on it (P01). -/
structure Case where
  /-- The obligations under the surety bond are conditioned upon performance of the principal (P01). -/
  bondConditionedOnPrincipalPerformance : Bool := false
  /-- The statute of limitations has expired on the principal's obligations other than the principal's obligations under the bond (P01). -/
  principalOtherObligationsLimitationExpired : Bool := false
  /-- The terms of the bond provide otherwise (P01). -/
  bondTermsProvideOtherwise : Bool := false
  deriving DecidableEq, Repr

/-- Whether an action against the principal or the surety under the bond is barred by this section (P01). Does NOT cover whether the bond's own limitation period has expired or any other defense. -/
-- "If the obligations under a surety bond are conditioned upon performance of the principal, the
-- expiration of the statute of limitations with respect to the obligations of the principal, other
-- than the obligations of the principal under the bond, shall also bar an action against the
-- principal or surety under the bond, unless the terms of the bond provide otherwise."
-- "unless" attaches to the whole bar.
def actionUnderBondBarred (c : Case) : Bool :=
  c.bondConditionedOnPrincipalPerformance &&
    c.principalOtherObligationsLimitationExpired &&
    !c.bondTermsProvideOtherwise

#guard actionUnderBondBarred { bondConditionedOnPrincipalPerformance := true, principalOtherObligationsLimitationExpired := true } = true
#guard actionUnderBondBarred { bondConditionedOnPrincipalPerformance := true, principalOtherObligationsLimitationExpired := true, bondTermsProvideOtherwise := true } = false
#guard actionUnderBondBarred { bondConditionedOnPrincipalPerformance := true } = false
#guard actionUnderBondBarred { principalOtherObligationsLimitationExpired := true } = false
#guard actionUnderBondBarred {} = false
#guard actionUnderBondBarred { bondTermsProvideOtherwise := true } = false
#guard actionUnderBondBarred { bondConditionedOnPrincipalPerformance := true, bondTermsProvideOtherwise := true } = false
#guard actionUnderBondBarred { principalOtherObligationsLimitationExpired := true, bondTermsProvideOtherwise := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- conditioned, expired, no contrary term (P01): all conditions met, bond does not provide otherwise
#guard (actionUnderBondBarred {bondConditionedOnPrincipalPerformance := true, principalOtherObligationsLimitationExpired := true} == true)

-- conditioned, expired, bond provides otherwise (P01): unless the terms of the bond provide otherwise
#guard (actionUnderBondBarred {bondConditionedOnPrincipalPerformance := true, principalOtherObligationsLimitationExpired := true, bondTermsProvideOtherwise := true} == false)

-- not conditioned on performance (P01): section only covers bonds conditioned on principal's performance
#guard (actionUnderBondBarred {bondConditionedOnPrincipalPerformance := false, principalOtherObligationsLimitationExpired := true} == false)

-- limitation not expired (P01): bar depends on expiration of the principal's other obligations' limitation
#guard (actionUnderBondBarred {bondConditionedOnPrincipalPerformance := true, principalOtherObligationsLimitationExpired := false} == false)

-- all defaults (P01): nothing triggers the bar
#guard (actionUnderBondBarred {} == false)

-- not conditioned, not expired, otherwise (P01): no trigger
#guard (actionUnderBondBarred {bondTermsProvideOtherwise := true} == false)

-- not conditioned, expired, otherwise (P01): not conditioned and bond provides otherwise
#guard (actionUnderBondBarred {principalOtherObligationsLimitationExpired := true, bondTermsProvideOtherwise := true} == false)

-- conditioned, not expired, otherwise (P01): not expired
#guard (actionUnderBondBarred {bondConditionedOnPrincipalPerformance := true, bondTermsProvideOtherwise := true} == false)

-- explicit all fields, barred (P01): conditioned, expired, no contrary term
#guard (decide (actionUnderBondBarred {bondConditionedOnPrincipalPerformance := true, principalOtherObligationsLimitationExpired := true, bondTermsProvideOtherwise := false} = true))

-- negated form, bond otherwise (P01): contrary bond term defeats bar
#guard (!(actionUnderBondBarred {bondConditionedOnPrincipalPerformance := true, principalOtherObligationsLimitationExpired := true, bondTermsProvideOtherwise := true}))

-- explicit all false (P01): no trigger
#guard (decide (actionUnderBondBarred {bondConditionedOnPrincipalPerformance := false, principalOtherObligationsLimitationExpired := false, bondTermsProvideOtherwise := false} = false))

-- bond term flips the result (P01): the unless-clause changes the outcome
#guard (actionUnderBondBarred {bondConditionedOnPrincipalPerformance := true, principalOtherObligationsLimitationExpired := true} != actionUnderBondBarred {bondConditionedOnPrincipalPerformance := true, principalOtherObligationsLimitationExpired := true, bondTermsProvideOtherwise := true})

end CaliforniaLaw.CCP.S359_5
