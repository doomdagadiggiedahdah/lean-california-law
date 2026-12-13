/-!
# Business and Professions Code § 17550.48

Status: **passed**

## The law

Stats. 1994, Ch. 1123, Sec. 3 (AB 918, 1993-94 session). In force from 1995-01-01.

**P01** Any person aggrieved who recovers from the fund shall assign to the Travel Consumer Restitution Corporation all rights of recovery, to a maximum of the amount received from the Travel Consumer Restitution Fund, against any person or organization from which the person aggrieved received any payment as compensation for any loss for which restitution was paid from the Travel Consumer Restitution Fund.

**P02** The person aggrieved shall execute and deliver to the corporation instruments and papers and perform any other acts necessary to carry out this section.

**P03** The
corporation shall have the authority and discretion to determine whether or not to seek recovery.
-/

/-!
## Choices made where the text is open

- "all rights of recovery, to a maximum of the amount received from the fund" is read as the smaller of the fund amount and the person's other recovery rights. Please confirm.
- The header has no fact for whether the other payer's payment was for the same loss restituted by the fund. It is folded into otherRecoveryRightsCents.
-/

/-!
## Points a checker marked as unclear or missing

- 'all rights of recovery, to a maximum of' is read as min(rights, fund amount). It could also be read as assigning all rights while capping only what the corporation may keep. The min reading is fair.
- P02 (the duty to execute papers) and P03 (the corporation's discretion) are not modeled. Whether the other payment compensated the same loss the fund restituted is folded into otherRecoveryRightsCents.
-/

namespace CaliforniaLaw.BPC.S17550_48

/-- Facts about assignment of recovery rights to the Travel Consumer Restitution Corporation (BPC 17550.48). Money in cents. -/
structure Case where
  /-- P01: the person aggrieved recovered from the Travel Consumer Restitution Fund. -/
  recoveredFromFund : Bool := true
  /-- P01: amount received from the fund, in cents. -/
  amountFromFundCents : Nat := 0
  /-- P01: total of rights of recovery the person has against persons or organizations that paid them compensation for the same loss, in cents. -/
  otherRecoveryRightsCents : Nat := 0
  deriving DecidableEq, Repr

/-- P01: the maximum amount in cents of recovery rights the person aggrieved must assign to the corporation: the smaller of the fund amount received and the other recovery rights; 0 if not recovered from the fund. Does NOT cover whether the corporation chooses to seek recovery (P03, its discretion). -/
-- "Any person aggrieved who recovers from the fund shall assign to the ... Corporation all
-- rights of recovery, to a maximum of the amount received from the ... Fund"
def assignedRightsCents (c : Case) : Nat :=
  if c.recoveredFromFund then
    (if c.amountFromFundCents ≤ c.otherRecoveryRightsCents then c.amountFromFundCents else c.otherRecoveryRightsCents)
  else 0

#guard assignedRightsCents { amountFromFundCents := 1000, otherRecoveryRightsCents := 1000 } == 1000
#guard assignedRightsCents { amountFromFundCents := 1000, otherRecoveryRightsCents := 1001 } == 1000
#guard assignedRightsCents { amountFromFundCents := 1000, otherRecoveryRightsCents := 999 } == 999
#guard assignedRightsCents { amountFromFundCents := 1000, otherRecoveryRightsCents := 0 } == 0
#guard assignedRightsCents { amountFromFundCents := 0, otherRecoveryRightsCents := 500 } == 0
#guard assignedRightsCents { recoveredFromFund := false, amountFromFundCents := 1000, otherRecoveryRightsCents := 500 } == 0
#guard assignedRightsCents { amountFromFundCents := 300, otherRecoveryRightsCents := 5000 } == 300
#guard assignedRightsCents {} == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- other rights exceed fund amount (P01): capped at amount received from fund
#guard (assignedRightsCents {recoveredFromFund := true, amountFromFundCents := 1000, otherRecoveryRightsCents := 1001} == 1000)

-- other rights one under fund amount (P01): all rights assigned, below cap
#guard (assignedRightsCents {recoveredFromFund := true, amountFromFundCents := 1000, otherRecoveryRightsCents := 999} == 999)

-- equal amounts (P01): at the cap
#guard (assignedRightsCents {recoveredFromFund := true, amountFromFundCents := 700, otherRecoveryRightsCents := 700} == 700)

-- fund 1000 other 500 (P01): only 500 of rights exist
#guard (assignedRightsCents {recoveredFromFund := true, amountFromFundCents := 1000, otherRecoveryRightsCents := 500} == 500)

-- fund 500 other 1000 (P01): maximum of fund amount
#guard (assignedRightsCents {recoveredFromFund := true, amountFromFundCents := 500, otherRecoveryRightsCents := 1000} == 500)

-- no other rights (P01): nothing to assign
#guard (assignedRightsCents {recoveredFromFund := true, amountFromFundCents := 1000, otherRecoveryRightsCents := 0} == 0)

-- fund amount zero (P01): cap is zero
#guard (assignedRightsCents {recoveredFromFund := true, amountFromFundCents := 0, otherRecoveryRightsCents := 500} == 0)

-- did not recover from fund (P01): duty only for those who recover from the fund
#guard (assignedRightsCents {recoveredFromFund := false, amountFromFundCents := 1000, otherRecoveryRightsCents := 1000} == 0)

-- did not recover, defaults (P01): no duty
#guard (assignedRightsCents {recoveredFromFund := false} == 0)

-- large amounts (P01): smaller of the two
#guard (assignedRightsCents {recoveredFromFund := true, amountFromFundCents := 250000, otherRecoveryRightsCents := 100000} == 100000)

-- one cent each (P01): at the cap
#guard (assignedRightsCents {recoveredFromFund := true, amountFromFundCents := 1, otherRecoveryRightsCents := 1} == 1)

-- default case (P01): both amounts zero
#guard (assignedRightsCents {} == 0)

end CaliforniaLaw.BPC.S17550_48
