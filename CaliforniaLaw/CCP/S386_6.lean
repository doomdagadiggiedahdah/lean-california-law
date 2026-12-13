/-!
# Code of Civil Procedure § 386.6

Status: **passed**

## The law

Stats. 1974, Ch. 273. In force from between 1974-01-01 and 1976-01-01 (exact day not in files).

**P01** (a) A party to an action who follows the procedure set forth in Section 386 or 386.5 may insert in his motion, petition, complaint, or cross complaint a request for allowance of his costs and reasonable attorney fees incurred in such action.

**P02** In ordering the discharge of such party, the court may, in its discretion, award such party his costs and reasonable attorney fees from the amount in dispute which has been deposited with the court.

**P03** At the time of final judgment in the action the court may make such further provision for assumption of such costs and attorney fees by one or more of the adverse claimants as may appear proper.

**P04** (b) A party shall not be denied the attorney fees authorized by subdivision (a) for the reason that he is himself an attorney, appeared in pro se, and performed his own legal services.
-/

/-!
## Choices made where the text is open

- P01 says "costs and reasonable attorney fees"; it is unclear whether "reasonable" qualifies only fees or also costs. I treated only fees as qualified (the header gives reasonable fees separately).
- Whether the award at discharge is capped at the deposit is read from "from the amount in dispute which has been deposited"; a court might read it differently.
- P03 (further provision at final judgment, "as may appear proper") is left to the court and not modelled.
- The header has no fact for whether the court actually chose to award; mayAward only says it may.
- Whether an award is possible when no request was inserted in the pleading: P01 says the party "may insert" a request; P02 does not expressly make the request a condition.
-/

/-!
## Points a checker marked as unclear or missing

- mayAward requires that the request was included in the pleading. P02 refers to 'such party', meaning the one who follows 386 or 386.5. The request in P01 is the natural way to ask, so requiring it is a fair reading.
- The code does not model P03, the further provision at final judgment for adverse claimants to bear costs and fees, and says so.
-/

namespace CaliforniaLaw.CCP.S386_6

/-- Facts about a stakeholder's request for costs and attorney fees (P01-P04). -/
structure Case where
  /-- The party followed the procedure of Section 386 (P01). -/
  followedSection386 : Bool := false
  /-- The party followed the procedure of Section 386.5 (P01). -/
  followedSection386_5 : Bool := false
  /-- The party included a request for costs and fees in the motion, petition, complaint or cross complaint (P01). -/
  requestIncluded : Bool := false
  /-- The court is ordering the party's discharge (P02). -/
  dischargeOrdered : Bool := false
  /-- The party is himself or herself an attorney who appeared in pro se and did their own legal work (P04). Not a ground for denial. -/
  attorneyProSe : Bool := false
  /-- Costs incurred in the action, in cents (P01). -/
  costsCents : Nat := 0
  /-- Reasonable attorney fees incurred in the action, in cents (P01). -/
  reasonableFeesCents : Nat := 0
  /-- Amount in dispute actually deposited with the court, in cents; 0 if none was deposited (P02). -/
  depositedCents : Nat := 0
  deriving DecidableEq, Repr

/-- True if the court may, in its discretion, award the party costs and fees from the deposit when ordering discharge (P01, P02): procedure followed, request made, discharge ordered, and a deposit exists. Pro se attorney status does not matter (P04). Does NOT say the court will award. -/
-- "A party to an action who follows the procedure set forth in Section 386 or 386.5 may insert ... a
-- request for allowance of his costs and reasonable attorney fees" and "In ordering the discharge of
-- such party, the court may, in its discretion, award such party his costs and reasonable attorney
-- fees from the amount in dispute which has been deposited with the court."
-- "A party shall not be denied the attorney fees ... for the reason that he is himself an attorney"
-- so attorneyProSe is deliberately ignored.
def mayAward (c : Case) : Bool :=
  (c.followedSection386 || c.followedSection386_5) && c.requestIncluded
    && c.dischargeOrdered && decide (0 < c.depositedCents)

/-- The most, in cents, that may be awarded from the deposited amount at discharge (P02): costs plus reasonable fees, capped at the deposit; 0 if no award is allowed. Does NOT cover further provision at final judgment (P03). -/
-- Cap: award is "from the amount in dispute which has been deposited", so at most the deposit.
def maxAwardFromDepositCents (c : Case) : Nat :=
  if mayAward c then Nat.min (c.costsCents + c.reasonableFeesCents) c.depositedCents else 0

#guard mayAward { followedSection386 := true, requestIncluded := true, dischargeOrdered := true, depositedCents := 100 } = true
#guard mayAward { followedSection386_5 := true, requestIncluded := true, dischargeOrdered := true, depositedCents := 1 } = true
#guard mayAward { followedSection386 := true, requestIncluded := true, dischargeOrdered := true, depositedCents := 0 } = false
#guard mayAward { followedSection386 := true, requestIncluded := false, dischargeOrdered := true, depositedCents := 100 } = false
#guard mayAward { requestIncluded := true, dischargeOrdered := true, depositedCents := 100 } = false
#guard mayAward { followedSection386 := true, requestIncluded := true, dischargeOrdered := true, depositedCents := 100, attorneyProSe := true } = true
#guard maxAwardFromDepositCents { followedSection386 := true, requestIncluded := true, dischargeOrdered := true, depositedCents := 100, costsCents := 30, reasonableFeesCents := 70 } = 100
#guard maxAwardFromDepositCents { followedSection386 := true, requestIncluded := true, dischargeOrdered := true, depositedCents := 100, costsCents := 30, reasonableFeesCents := 71 } = 100
#guard maxAwardFromDepositCents { followedSection386 := true, requestIncluded := true, dischargeOrdered := true, depositedCents := 100, costsCents := 30, reasonableFeesCents := 69 } = 99
#guard maxAwardFromDepositCents { requestIncluded := true, dischargeOrdered := true, depositedCents := 100, costsCents := 30 } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 386 procedure, discharge, deposit (P01 P02): all conditions
#guard (mayAward {followedSection386 := true, requestIncluded := true, dischargeOrdered := true, depositedCents := 100000} == true)

-- 386.5 procedure (P01 P02): either procedure qualifies
#guard (mayAward {followedSection386_5 := true, requestIncluded := true, dischargeOrdered := true, depositedCents := 100000} == true)

-- both procedures (P01 P02): procedure followed
#guard (mayAward {followedSection386 := true, followedSection386_5 := true, requestIncluded := true, dischargeOrdered := true, depositedCents := 100000} == true)

-- no procedure followed (P01): must follow 386 or 386.5
#guard (mayAward {requestIncluded := true, dischargeOrdered := true, depositedCents := 100000} == false)

-- no discharge (P02): award made in ordering discharge
#guard (mayAward {followedSection386 := true, requestIncluded := true, dischargeOrdered := false, depositedCents := 100000} == false)

-- nothing deposited (P02): award comes from deposited amount
#guard (mayAward {followedSection386 := true, requestIncluded := true, dischargeOrdered := true, depositedCents := 0} == false)

-- attorney pro se (P04): not denied for being own attorney
#guard (mayAward {followedSection386 := true, requestIncluded := true, dischargeOrdered := true, depositedCents := 100000, attorneyProSe := true} == true)

-- max under deposit (P02): 10000 + 50000
#guard (maxAwardFromDepositCents {followedSection386 := true, requestIncluded := true, dischargeOrdered := true, depositedCents := 100000, costsCents := 10000, reasonableFeesCents := 50000} == 60000)

-- capped at deposit (P02): paid from deposit only
#guard (maxAwardFromDepositCents {followedSection386 := true, requestIncluded := true, dischargeOrdered := true, depositedCents := 40000, costsCents := 10000, reasonableFeesCents := 50000} == 40000)

-- deposit exactly equal (P02): 60000 = deposit
#guard (maxAwardFromDepositCents {followedSection386 := true, requestIncluded := true, dischargeOrdered := true, depositedCents := 60000, costsCents := 10000, reasonableFeesCents := 50000} == 60000)

-- deposit one under (P02): capped at 59999
#guard (maxAwardFromDepositCents {followedSection386 := true, requestIncluded := true, dischargeOrdered := true, depositedCents := 59999, costsCents := 10000, reasonableFeesCents := 50000} == 59999)

-- deposit one over (P02): costs plus fees 60000
#guard (maxAwardFromDepositCents {followedSection386 := true, requestIncluded := true, dischargeOrdered := true, depositedCents := 60001, costsCents := 10000, reasonableFeesCents := 50000} == 60000)

-- no procedure, zero (P01): no award allowed
#guard (maxAwardFromDepositCents {requestIncluded := true, dischargeOrdered := true, depositedCents := 100000, costsCents := 10000, reasonableFeesCents := 50000} == 0)

-- no discharge, zero (P02): no award allowed
#guard (maxAwardFromDepositCents {followedSection386_5 := true, requestIncluded := true, dischargeOrdered := false, depositedCents := 100000, costsCents := 10000, reasonableFeesCents := 50000} == 0)

-- pro se attorney amount (P02 P04): fees not denied: 5000 + 30000
#guard (maxAwardFromDepositCents {followedSection386 := true, requestIncluded := true, dischargeOrdered := true, depositedCents := 100000, attorneyProSe := true, costsCents := 5000, reasonableFeesCents := 30000} == 35000)

end CaliforniaLaw.CCP.S386_6
