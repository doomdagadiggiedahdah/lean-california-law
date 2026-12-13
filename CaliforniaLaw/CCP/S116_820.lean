/-!
# Code of Civil Procedure § 116.820

Status: **passed**

## The law

Stats. 2011, Ch. 308, Sec. 2 (SB 647, 2011-12 session). In force from 2012-01-01.

**P01** (a) The judgment of a small claims court, or the judgment of the superior court after a hearing on appeal, may be enforced by the small claims court as provided in Title 9 (commencing with Section 680.010) of Part 2 and in Sections 674 and 1174 on the enforcement of judgments of other courts.

**P02** (b) The clerk of the court shall charge and
collect all fees associated with the enforcement of judgments under Title 9 (commencing with Section 680.010) of Part 2.

**P03** The clerk shall immediately deposit all the fees collected under this section into a bank account established for this purpose by the Administrative Office of the Courts.

**P04** The money shall be remitted to the State Treasury under rules adopted by, or trial court financial policies and procedures authorized by, the Judicial Council under subdivision (a) of Section 77206 of the Government Code.

**P05** The Controller shall distribute the fees to the Trial Court Trust Fund as provided in Section 68085.1 of the Government Code.

**P06** (c) The prevailing party in any action subject to this chapter is entitled to the costs of enforcing the judgment and accrued interest.
-/

/-!
## Choices made where the text is open

- "Any action subject to this chapter" is read as small claims and superior-on-appeal judgments only; a person should confirm.
- Fees are all passed to the Trial Court Trust Fund regardless of judgment kind, as the header says; the section text for P02 refers to Title 9 enforcement fees only.
- A prevailing party whose judgment is of kind "other": P06 turns on whether the action is "subject to this chapter", not on the judgment kind, so whether the amount is 0 is not settled by the words.
-/

/-!
## Points a checker marked as unclear or missing

- P06 grants costs and interest to the prevailing party in 'any action subject to this chapter'. It is not tied to the kinds of judgment in P01. The code gives 0 for JudgmentKind.other, which treats 'other' as outside the chapter. That is a fair reading because the chapter's judgments are the small claims and appeal judgments.
- The code does not model deposit timing ('immediately', P03) or remittance to the Treasury (P04).
-/

namespace CaliforniaLaw.CCP.S116_820

/-- Which judgment is being enforced (P01). -/
inductive JudgmentKind where
  /-- Judgment of a small claims court (P01). -/
  | smallClaims
  /-- Judgment of the superior court after a hearing on appeal (P01). -/
  | superiorOnAppeal
  /-- Any other judgment. -/
  | other
  deriving DecidableEq, Repr

/-- Enforcement of one judgment. Money in cents. -/
structure Case where
  /-- Kind of judgment (P01). -/
  kind : JudgmentKind := .smallClaims
  /-- The person is the prevailing party in the action subject to this chapter (P06). -/
  prevailingParty : Bool := false
  /-- Costs of enforcing the judgment, in cents (P06). -/
  enforcementCosts : Nat := 0
  /-- Accrued interest on the judgment, in cents (P06). -/
  accruedInterest : Nat := 0
  /-- Fees, in cents, the clerk collected associated with enforcement under Title 9 (P02). -/
  feesCollected : Nat := 0
  deriving DecidableEq, Repr

/-- Amount in cents the person is entitled to recover for enforcement costs plus accrued interest: both added if prevailingParty and kind is not other, else 0 (P06). Does NOT cover the judgment amount. -/
-- P01: small claims or superior-on-appeal judgments may be enforced by the small claims court.
-- P06: "The prevailing party ... is entitled to the costs of enforcing the judgment and accrued interest."
def costsAndInterestOwed (c : Case) : Nat :=
  match c.kind with
  | JudgmentKind.other => 0
  | _ => if c.prevailingParty then c.enforcementCosts + c.accruedInterest else 0

/-- Amount in cents of the clerk's collected enforcement fees that goes to the Trial Court Trust Fund: all of feesCollected (P02-P05). -/
-- P02: "The clerk ... shall charge and collect all fees"; P03-P05: deposited, remitted, and the
-- "Controller shall distribute the fees to the Trial Court Trust Fund".
def feesToTrustFund (c : Case) : Nat := c.feesCollected

#guard costsAndInterestOwed { prevailingParty := true, enforcementCosts := 500, accruedInterest := 250 } == 750
#guard costsAndInterestOwed { prevailingParty := false, enforcementCosts := 500, accruedInterest := 250 } == 0
#guard costsAndInterestOwed { kind := .other, prevailingParty := true, enforcementCosts := 500, accruedInterest := 250 } == 0
#guard costsAndInterestOwed { kind := .superiorOnAppeal, prevailingParty := true, enforcementCosts := 500, accruedInterest := 0 } == 500
#guard costsAndInterestOwed { prevailingParty := true } == 0
#guard costsAndInterestOwed { prevailingParty := true, enforcementCosts := 0, accruedInterest := 1 } == 1
#guard feesToTrustFund { feesCollected := 1234 } == 1234
#guard feesToTrustFund {} == 0
#guard feesToTrustFund { kind := .other, feesCollected := 1 } == 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- small claims prevailing party (P06): 5000 + 1234 = 6234
#guard (costsAndInterestOwed {kind := JudgmentKind.smallClaims, prevailingParty := true, enforcementCosts := 5000, accruedInterest := 1234} == 6234)

-- superior court on appeal prevailing (P01 P06): 2500 + 750 = 3250
#guard (costsAndInterestOwed {kind := JudgmentKind.superiorOnAppeal, prevailingParty := true, enforcementCosts := 2500, accruedInterest := 750} == 3250)

-- costs only (P06): no interest
#guard (costsAndInterestOwed {kind := JudgmentKind.smallClaims, prevailingParty := true, enforcementCosts := 100, accruedInterest := 0} == 100)

-- interest only (P06): no costs
#guard (costsAndInterestOwed {kind := JudgmentKind.smallClaims, prevailingParty := true, enforcementCosts := 0, accruedInterest := 999} == 999)

-- not prevailing party (P06): only prevailing party entitled
#guard (costsAndInterestOwed {kind := JudgmentKind.smallClaims, prevailingParty := false, enforcementCosts := 5000, accruedInterest := 1234} == 0)

-- not prevailing on appeal (P06): only prevailing party entitled
#guard (costsAndInterestOwed {kind := JudgmentKind.superiorOnAppeal, prevailingParty := false, enforcementCosts := 5000, accruedInterest := 1234} == 0)

-- fees ignored in costs (P02 P06): 4000 + 500 = 4500; clerk fees are separate
#guard (costsAndInterestOwed {kind := JudgmentKind.smallClaims, prevailingParty := true, enforcementCosts := 4000, accruedInterest := 500, feesCollected := 3000} == 4500)

-- fees to trust fund (P02 P03 P04 P05): all collected fees distributed to Trial Court Trust Fund
#guard (feesToTrustFund {feesCollected := 12345} == 12345)

-- no fees (P05): nothing collected
#guard (feesToTrustFund {feesCollected := 0} == 0)

-- fees regardless of party (P02 P05): all fees
#guard (feesToTrustFund {kind := JudgmentKind.superiorOnAppeal, prevailingParty := true, enforcementCosts := 5000, accruedInterest := 100, feesCollected := 4050} == 4050)

-- one cent fee (P05): all fees
#guard (feesToTrustFund {feesCollected := 1} == 1)

-- zero prevailing amounts (P06): 0 + 0
#guard (costsAndInterestOwed {kind := JudgmentKind.smallClaims, prevailingParty := true} == 0)

end CaliforniaLaw.CCP.S116_820
