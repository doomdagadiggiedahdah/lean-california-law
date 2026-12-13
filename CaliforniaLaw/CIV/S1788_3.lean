/-!
# Civil Code § 1788.3

Status: **passed**

## The law

Stats. 1977, Ch. 907. In force from between 1977-01-01 and 1979-01-01 (exact day not in files).

**P01** Nothing contained in this title shall be construed to prohibit a credit union chartered under Division 5 (commencing with Section 14000) of the Financial Code or under the Federal Credit Union Act (Chapter 14 (commencing with Section 1751) of Title 12 of the United States Code) from providing information to an employer when the employer is ordinarily and necessarily entitled to receive such information because he is an employee, officer, committee member, or agent of such credit union.
-/

/-!
## Choices made where the text is open

- "Because he is an employee, officer, committee member, or agent of such credit union": the header models the employer as the insider. The text could be read as the employer's own status or as the status of the person receiving the information for the employer. Modelled as the header states.
- The in-force date is only known to lie between 1977-01-01 and 1979-01-01. The rule does not depend on it.
-/

namespace CaliforniaLaw.CIV.S1788_3

/-- Facts about a credit union giving information to an employer (CIV 1788.3). -/
structure Case where
  /-- The information-giver is a credit union chartered under Financial Code Division 5 (P01). -/
  stateChartered : Bool := false
  /-- The information-giver is a credit union chartered under the Federal Credit Union Act (P01). -/
  federalChartered : Bool := false
  /-- The employer is an employee, officer, committee member, or agent of the credit union (P01). -/
  employerIsCreditUnionInsider : Bool := false
  /-- The employer is ordinarily and necessarily entitled to receive the information because of that status (P01). -/
  ordinarilyAndNecessarilyEntitled : Bool := false
  deriving DecidableEq, Repr

/-- Whether this title is NOT to be construed to prohibit the credit union from providing the information (true = the title's prohibitions do not bar it) (P01). Does NOT cover whether other law permits it, or whether the title would otherwise prohibit it. -/
-- "Nothing contained in this title shall be construed to prohibit a credit union chartered under
-- Division 5 ... of the Financial Code or under the Federal Credit Union Act ... from providing
-- information to an employer when the employer is ordinarily and necessarily entitled to receive
-- such information because he is an employee, officer, committee member, or agent of such credit union."
-- Charter: state OR federal. Then the employer must be an insider AND entitled.
-- When the safe harbour does not apply this returns false (meaning: not protected by this section).
def notProhibited (c : Case) : Bool :=
  (c.stateChartered || c.federalChartered) && c.employerIsCreditUnionInsider
    && c.ordinarilyAndNecessarilyEntitled

#guard notProhibited { stateChartered := true, employerIsCreditUnionInsider := true, ordinarilyAndNecessarilyEntitled := true } = true
#guard notProhibited { federalChartered := true, employerIsCreditUnionInsider := true, ordinarilyAndNecessarilyEntitled := true } = true
#guard notProhibited { employerIsCreditUnionInsider := true, ordinarilyAndNecessarilyEntitled := true } = false
#guard notProhibited { stateChartered := true, federalChartered := true, employerIsCreditUnionInsider := true, ordinarilyAndNecessarilyEntitled := true } = true
#guard notProhibited { stateChartered := true, ordinarilyAndNecessarilyEntitled := true } = false
#guard notProhibited { stateChartered := true, employerIsCreditUnionInsider := true } = false
#guard notProhibited { } = false
#guard notProhibited { federalChartered := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- state credit union, insider, entitled (P01): all conditions met
#guard (notProhibited {stateChartered := true, employerIsCreditUnionInsider := true, ordinarilyAndNecessarilyEntitled := true} == true)

-- federal credit union, insider, entitled (P01): Federal Credit Union Act charter qualifies
#guard (notProhibited {federalChartered := true, employerIsCreditUnionInsider := true, ordinarilyAndNecessarilyEntitled := true} == true)

-- both charters (P01): chartered credit union
#guard (notProhibited {stateChartered := true, federalChartered := true, employerIsCreditUnionInsider := true, ordinarilyAndNecessarilyEntitled := true} == true)

-- not a chartered credit union (P01): only covers credit unions so chartered
#guard (notProhibited {employerIsCreditUnionInsider := true, ordinarilyAndNecessarilyEntitled := true} == false)

-- employer not insider (P01): must be employee, officer, committee member or agent
#guard (notProhibited {stateChartered := true, ordinarilyAndNecessarilyEntitled := true} == false)

-- insider not entitled (P01): must be ordinarily and necessarily entitled
#guard (notProhibited {federalChartered := true, employerIsCreditUnionInsider := true} == false)

-- nothing (P01): no condition met
#guard (notProhibited {} == false)

-- charter only (P01): employer conditions missing
#guard (notProhibited {stateChartered := true, federalChartered := true} == false)

-- federal, entitled but not insider (P01): entitlement must be because of insider status
#guard (notProhibited {federalChartered := true, ordinarilyAndNecessarilyEntitled := true} == false)

-- state, insider not entitled (P01): must be ordinarily and necessarily entitled
#guard (notProhibited {stateChartered := true, employerIsCreditUnionInsider := true} == false)

-- both charters, insider only (P01): must be entitled
#guard (notProhibited {stateChartered := true, federalChartered := true, employerIsCreditUnionInsider := true} == false)

-- no charter, entitled only (P01): not a chartered credit union, not insider
#guard (notProhibited {ordinarilyAndNecessarilyEntitled := true} == false)

end CaliforniaLaw.CIV.S1788_3
