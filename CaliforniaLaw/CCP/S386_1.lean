/-!
# Code of Civil Procedure § 386.1

Status: **passed**

## The law

Stats. 1979, Ch. 173. In force from between 1979-01-01 and 1981-01-01 (exact day not in files).

**P01** Where a deposit has been made pursuant to Section 386, the court shall, upon the application of any party to the action, order such deposit to be invested in an insured interest-bearing account.

**P02** Interest on such amount shall be allocated to the parties in the same proportion as the original funds are allocated.
-/

/-!
## Choices made where the text is open

- Rounding of interest shares is not stated in the text; the header's round-down is used, so a cent may be left unallocated.
- Whether interest allocation applies when the court has not ordered investment is not stated; P02 is modelled independently of P01.
-/

/-!
## Points a checker marked as unclear or missing

- P02 says nothing about rounding. The code rounds each party's interest share down to whole cents, so leftover cents go to no one.
- when partyOriginalCents > totalOriginalCents the input makes no sense, and the code returns more than the total interest. Such input is impossible on the facts.
-/

namespace CaliforniaLaw.CCP.S386_1

/-- Facts about a deposit in interpleader (Code of Civil Procedure 386.1). -/
structure Case where
  /-- True if a deposit has been made pursuant to Section 386 (P01). -/
  depositMadeUnder386 : Bool := false
  /-- True if any party to the action has applied for investment of the deposit (P01). -/
  partyApplied : Bool := false
  /-- Total interest earned on the invested deposit, in cents (P02). -/
  totalInterestCents : Nat := 0
  /-- Amount in cents of the original funds allocated to the party in question (P02). -/
  partyOriginalCents : Nat := 0
  /-- Total in cents of the original funds allocated among all parties (P02). -/
  totalOriginalCents : Nat := 0
  deriving DecidableEq, Repr

/-- Whether the court must order the deposit invested in an insured interest-bearing account (1 = yes, 0 = no) (P01). Does not cover which account. -/
-- "Where a deposit has been made pursuant to Section 386, the court shall, upon the application of
-- any party to the action, order such deposit to be invested in an insured interest-bearing account."
def mustOrderInvestment (c : Case) : Nat :=
  if c.depositMadeUnder386 && c.partyApplied then 1 else 0

/-- Interest in cents allocated to the party: total interest times the party's share of original funds, rounded down; 0 if total original funds are 0 (P02). -/
-- "Interest on such amount shall be allocated to the parties in the same proportion as the original
-- funds are allocated."  Rounding down is taken from the header.
def partyInterestCents (c : Case) : Nat :=
  if c.totalOriginalCents == 0 then 0
  else c.totalInterestCents * c.partyOriginalCents / c.totalOriginalCents

#guard mustOrderInvestment { depositMadeUnder386 := true, partyApplied := true } == 1
#guard mustOrderInvestment { depositMadeUnder386 := true, partyApplied := false } == 0
#guard mustOrderInvestment { depositMadeUnder386 := false, partyApplied := true } == 0
#guard mustOrderInvestment {} == 0
#guard partyInterestCents { totalInterestCents := 1000, partyOriginalCents := 250, totalOriginalCents := 1000 } == 250
#guard partyInterestCents { totalInterestCents := 10, partyOriginalCents := 1, totalOriginalCents := 3 } == 3
#guard partyInterestCents { totalInterestCents := 10, partyOriginalCents := 1, totalOriginalCents := 0 } == 0
#guard partyInterestCents { totalInterestCents := 10, partyOriginalCents := 3, totalOriginalCents := 3 } == 10
#guard partyInterestCents { totalInterestCents := 0, partyOriginalCents := 3, totalOriginalCents := 3 } == 0
#guard partyInterestCents { totalInterestCents := 1, partyOriginalCents := 1, totalOriginalCents := 2 } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- deposit and application (P01): court shall order on application
#guard (mustOrderInvestment {depositMadeUnder386 := true, partyApplied := true} == 1)

-- deposit, no application (P01): requires application of a party
#guard (mustOrderInvestment {depositMadeUnder386 := true} == 0)

-- application, no deposit (P01): requires deposit under 386
#guard (mustOrderInvestment {partyApplied := true} == 0)

-- nothing (P01): no deposit, no application
#guard (mustOrderInvestment {} == 0)

-- 30 percent share (P02): 1000*300/1000 = 300
#guard (partyInterestCents {totalInterestCents := 1000, partyOriginalCents := 300, totalOriginalCents := 1000} == 300)

-- one third rounds down (P02): 100/3 = 33.33 -> 33
#guard (partyInterestCents {totalInterestCents := 100, partyOriginalCents := 1, totalOriginalCents := 3} == 33)

-- two thirds rounds down (P02): 200/3 = 66.67 -> 66
#guard (partyInterestCents {totalInterestCents := 100, partyOriginalCents := 2, totalOriginalCents := 3} == 66)

-- half of odd amount (P02): 3.5 -> 3
#guard (partyInterestCents {totalInterestCents := 7, partyOriginalCents := 1, totalOriginalCents := 2} == 3)

-- whole fund (P02): same proportion: all of it
#guard (partyInterestCents {totalInterestCents := 12345, partyOriginalCents := 5000, totalOriginalCents := 5000} == 12345)

-- zero share (P02): no original funds, no interest
#guard (partyInterestCents {totalInterestCents := 12345, partyOriginalCents := 0, totalOriginalCents := 5000} == 0)

-- zero total original (P02): defined as 0
#guard (partyInterestCents {totalInterestCents := 500, partyOriginalCents := 0, totalOriginalCents := 0} == 0)

-- zero interest (P02): no interest to allocate
#guard (partyInterestCents {totalInterestCents := 0, partyOriginalCents := 40, totalOriginalCents := 100} == 0)

-- quarter share (P02): 2001*250/1000 = 500.25 -> 500
#guard (partyInterestCents {totalInterestCents := 2001, partyOriginalCents := 250, totalOriginalCents := 1000} == 500)

end CaliforniaLaw.CCP.S386_1
