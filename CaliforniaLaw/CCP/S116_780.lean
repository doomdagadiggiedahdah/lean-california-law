/-!
# Code of Civil Procedure § 116.780

Status: **passed**

## The law

Stats. 2011, Ch. 308, Sec. 1 (SB 647, 2011-12 session). In force from 2012-01-01.

**P01** (a) The judgment of the superior court after a hearing on appeal is final and not appealable.

**P02** (b) Article 6 (commencing with Section 116.610) on judgments of the small claims court applies to judgments of the superior court after a hearing on appeal, except as provided in subdivision (c).

**P03** (c) For good cause and where necessary to achieve substantial justice between the parties, the superior court may award a party to an appeal reimbursement of (1) attorney’s fees actually and reasonably incurred in connection with the appeal, not exceeding one hundred fifty dollars ($150), and (2) actual loss of earnings and expenses of transportation and lodging actually and reasonably incurred in connection with the appeal, not exceeding one hundred fifty dollars ($150).
-/

/-!
## Choices made where the text is open

- The $150 cap on item (2) is read as one cap covering lost earnings plus transport and lodging together, as the header does.
- Whether good cause and necessity for substantial justice are two separate findings or one is not clear; both are required here.
-/

/-!
## Points a checker marked as unclear or missing

- P01 (judgment final and not appealable) and P02 (Article 6 applies except as in (c)) are not modeled. No function answers questions about them.
-/

namespace CaliforniaLaw.CCP.S116_780

/-- Facts about a party's request for reimbursement after a small claims appeal heard in superior court. -/
structure Case where
  /-- The superior court finds good cause (P03). -/
  goodCause : Bool := false
  /-- The award is necessary to achieve substantial justice between the parties (P03). -/
  necessaryForSubstantialJustice : Bool := false
  /-- Attorney's fees actually and reasonably incurred in connection with the appeal, in cents (P03(c)(1)). -/
  attorneyFeesIncurredCents : Nat := 0
  /-- Actual loss of earnings plus transportation and lodging expenses, actually and reasonably incurred
  in connection with the appeal, in cents (P03(c)(2)). -/
  earningsAndTravelIncurredCents : Nat := 0
  deriving DecidableEq, Repr

/-- Largest total reimbursement in cents the superior court may award the party: 0 unless both good cause
and necessity for substantial justice hold; otherwise the attorney's fees capped at 15000 cents plus the
earnings/travel/lodging amount capped at 15000 cents (P03). The court's discretion whether to award is
not decided here; this is a ceiling. Does not cover appealability or costs under Article 6. -/
/- P03: "For good cause and where necessary to achieve substantial justice between the parties, the
superior court may award a party to an appeal reimbursement of (1) attorney's fees actually and
reasonably incurred in connection with the appeal, not exceeding one hundred fifty dollars ($150), and
(2) actual loss of earnings and expenses of transportation and lodging actually and reasonably incurred
in connection with the appeal, not exceeding one hundred fifty dollars ($150)." Each category has its
own cap; "and" makes the two caps separate, not shared. -/
def maxReimbursementCents (c : Case) : Nat :=
  if c.goodCause && c.necessaryForSubstantialJustice then
    Nat.min c.attorneyFeesIncurredCents 15000 + Nat.min c.earningsAndTravelIncurredCents 15000
  else 0

#guard maxReimbursementCents { goodCause := true, necessaryForSubstantialJustice := true, attorneyFeesIncurredCents := 20000, earningsAndTravelIncurredCents := 20000 } == 30000
#guard maxReimbursementCents { goodCause := true, necessaryForSubstantialJustice := true, attorneyFeesIncurredCents := 15000, earningsAndTravelIncurredCents := 15000 } == 30000
#guard maxReimbursementCents { goodCause := true, necessaryForSubstantialJustice := true, attorneyFeesIncurredCents := 15001, earningsAndTravelIncurredCents := 15001 } == 30000
#guard maxReimbursementCents { goodCause := true, necessaryForSubstantialJustice := true, attorneyFeesIncurredCents := 14999, earningsAndTravelIncurredCents := 100 } == 15099
#guard maxReimbursementCents { goodCause := true, necessaryForSubstantialJustice := true, attorneyFeesIncurredCents := 0, earningsAndTravelIncurredCents := 15001 } == 15000
#guard maxReimbursementCents { goodCause := true, necessaryForSubstantialJustice := true, attorneyFeesIncurredCents := 20000, earningsAndTravelIncurredCents := 0 } == 15000
#guard maxReimbursementCents { goodCause := false, necessaryForSubstantialJustice := true, attorneyFeesIncurredCents := 5000, earningsAndTravelIncurredCents := 5000 } == 0
#guard maxReimbursementCents { goodCause := true, necessaryForSubstantialJustice := false, attorneyFeesIncurredCents := 5000, earningsAndTravelIncurredCents := 5000 } == 0
#guard maxReimbursementCents { attorneyFeesIncurredCents := 5000 } == 0
#guard maxReimbursementCents { goodCause := true, necessaryForSubstantialJustice := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- both under caps (P03): 10000 + 10000
#guard (maxReimbursementCents ({goodCause := true, necessaryForSubstantialJustice := true, attorneyFeesIncurredCents := 10000, earningsAndTravelIncurredCents := 10000} : Case) == 20000)

-- both exactly at cap (P03): $150 + $150
#guard (maxReimbursementCents ({goodCause := true, necessaryForSubstantialJustice := true, attorneyFeesIncurredCents := 15000, earningsAndTravelIncurredCents := 15000} : Case) == 30000)

-- fees one cent over (P03): fees capped at $150
#guard (maxReimbursementCents ({goodCause := true, necessaryForSubstantialJustice := true, attorneyFeesIncurredCents := 15001} : Case) == 15000)

-- fees one cent under (P03): under cap
#guard (maxReimbursementCents ({goodCause := true, necessaryForSubstantialJustice := true, attorneyFeesIncurredCents := 14999} : Case) == 14999)

-- earnings one cent over (P03): earnings/travel capped at $150
#guard (maxReimbursementCents ({goodCause := true, necessaryForSubstantialJustice := true, earningsAndTravelIncurredCents := 15001} : Case) == 15000)

-- earnings one cent under (P03): under cap
#guard (maxReimbursementCents ({goodCause := true, necessaryForSubstantialJustice := true, earningsAndTravelIncurredCents := 14999} : Case) == 14999)

-- both far over (P03): 15000 + 15000
#guard (maxReimbursementCents ({goodCause := true, necessaryForSubstantialJustice := true, attorneyFeesIncurredCents := 50000, earningsAndTravelIncurredCents := 40000} : Case) == 30000)

-- fees over, earnings under: no pooling (P03): 15000 (capped) + 5000; caps are separate
#guard (maxReimbursementCents ({goodCause := true, necessaryForSubstantialJustice := true, attorneyFeesIncurredCents := 20000, earningsAndTravelIncurredCents := 5000} : Case) == 20000)

-- earnings over, fees under (P03): 3000 + 15000
#guard (maxReimbursementCents ({goodCause := true, necessaryForSubstantialJustice := true, attorneyFeesIncurredCents := 3000, earningsAndTravelIncurredCents := 25000} : Case) == 18000)

-- no good cause (P03): good cause required
#guard (maxReimbursementCents ({goodCause := false, necessaryForSubstantialJustice := true, attorneyFeesIncurredCents := 10000, earningsAndTravelIncurredCents := 10000} : Case) == 0)

-- not necessary for substantial justice (P03): both conditions required
#guard (maxReimbursementCents ({goodCause := true, necessaryForSubstantialJustice := false, attorneyFeesIncurredCents := 10000, earningsAndTravelIncurredCents := 10000} : Case) == 0)

-- neither condition (P03): no good cause, no necessity
#guard (maxReimbursementCents ({attorneyFeesIncurredCents := 15000, earningsAndTravelIncurredCents := 15000} : Case) == 0)

-- nothing incurred (P03): nothing to reimburse
#guard (maxReimbursementCents ({goodCause := true, necessaryForSubstantialJustice := true} : Case) == 0)

-- fees exactly at cap alone (P03): at cap
#guard (maxReimbursementCents ({goodCause := true, necessaryForSubstantialJustice := true, attorneyFeesIncurredCents := 15000} : Case) == 15000)

end CaliforniaLaw.CCP.S116_780
