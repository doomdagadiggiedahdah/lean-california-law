/-!
# Civil Code § 1913

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** A borrower of money, unless there is an express contract to the contrary, must pay the amount due in such money as is current at the time when the loan becomes due, whether such money is worth more or less than the actual money lent.
-/

/-!
## Choices made where the text is open

- "Express contract to the contrary" is read as any express contract providing differently, as the header's flag says. Whether a contract that only partly differs (e.g. a gold-coin clause for part of the debt) displaces the whole rule is left to a person or court. I return `none` in every such case.
- When the express contract applies, the section sets no amount, so `none` is returned. The contract's own amount is not modelled.
- Header: no fact says whether the money current is legal tender. "Such money as is current" is taken as already reflected in `amountDueCents`.
- Amount due of zero: P01 assumes something is owed; whether the result should be `some 0` or `none` is not settled by the words.
- Both `currentMoneyWorthMore` and `currentMoneyWorthLess` true at once is not a possible fact pattern; left out.
- A contract that is "to the contrary" only in part (e.g. it fixes the currency but not the amount) — the section does not say whether P01 still sets the amount.
-/

/-!
## Points a checker marked as unclear or missing

- P01 does not say what applies when an express contrary contract exists. Returning none ('P01 does not set it; the contract governs') is a fair reading.
- amountDueCents is taken as an input (principal plus agreed interest). P01 does not define 'the amount due', so leaving it as a given fact is a fair reading.
- The core of P01 is which money must be paid: the money current when the loan becomes due, not the money lent and not the money current when payment is made. The Case has no field for currency or for the reference time. The model builds this into the units of amountDueCents (the nominal units of the money current at the due date), so it cannot tell paying in current money apart from paying in the original kind of money, or due-date money apart from payment-date money. This produces no wrong Bool output. The rule's main point just sits in a definition instead of being computed.
- Nothing can express a case where no money is current at the due date. P01 does not say what happens then. The model would still return some amountDueCents.
-/

namespace CaliforniaLaw.CIV.S1913

/-- A loan of money and its repayment, as relevant to Civil Code section 1913 (P01). -/
structure Case where
  /-- The loan is a loan of money (not of goods or other things). P01 speaks only of "a borrower of money". -/
  loanOfMoney : Bool := true
  /-- Amount of money actually lent, in cents (P01: "the actual money lent"). Informational: P01 says the
      worth of the money lent versus the money paid does not change the amount owed. -/
  amountLentCents : Nat := 0
  /-- The amount due on the loan when it becomes due, in cents, counted in the nominal units of the money
      that is current at the time the loan becomes due (P01: "the amount due"). It is the face amount owed under
      the loan terms (principal plus any agreed interest), not an adjusted market value. -/
  amountDueCents : Nat := 0
  /-- There is an express contract (written or spoken, stated in so many words) providing differently from the
      rule that repayment is in money current when the loan becomes due (P01: "unless there is an express
      contract to the contrary"). False if the contract is silent or only implied. -/
  expressContractToContrary : Bool := false
  /-- The money current at the time the loan becomes due is worth more than the money actually lent
      (P01: "whether such money is worth more or less"). Does not change the answer; recorded as a fact only. -/
  currentMoneyWorthMore : Bool := false
  /-- The money current at the time the loan becomes due is worth less than the money actually lent
      (P01: "whether such money is worth more or less"). Does not change the answer; recorded as a fact only. -/
  currentMoneyWorthLess : Bool := false
  deriving DecidableEq, Repr

/-- The amount, in cents, of money current at the time the loan becomes due that the borrower must pay to
    discharge the amount due under P01. `none` means P01 does not set the amount because there is an express
    contract to the contrary (the contract governs), or the loan is not a loan of money (P01 does not apply).
    It does NOT cover interest accruing after the due date, other remedies, or what the contract would require. -/
-- P01: "A borrower of money, unless there is an express contract to the contrary, must pay the amount due
-- in such money as is current at the time when the loan becomes due, whether such money is worth more or
-- less than the actual money lent."
-- The "unless" attaches to the whole duty. Worth more/less and amount lent do not matter.
def amountPayable (c : Case) : Option Nat :=
  if c.loanOfMoney && !c.expressContractToContrary then some c.amountDueCents else none

#guard amountPayable {} = some 0
#guard amountPayable { amountDueCents := 10000 } = some 10000
#guard amountPayable { amountDueCents := 1 } = some 1
#guard amountPayable { amountDueCents := 10000, expressContractToContrary := true } = none
#guard amountPayable { amountDueCents := 10000, loanOfMoney := false } = none
#guard amountPayable { amountDueCents := 10000, amountLentCents := 5000, currentMoneyWorthLess := true } = some 10000
#guard amountPayable { amountDueCents := 10000, amountLentCents := 20000, currentMoneyWorthMore := true } = some 10000
#guard amountPayable { amountDueCents := 10000, amountLentCents := 10000 } = some 10000
#guard amountPayable { amountDueCents := 9999, amountLentCents := 10000 } = some 9999
#guard amountPayable { amountDueCents := 10001, amountLentCents := 10000 } = some 10001
#guard amountPayable { amountDueCents := 5, loanOfMoney := false, expressContractToContrary := true } = none

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- plain money loan, no contract (P01): borrower must pay the amount due in current money
#guard (amountPayable {amountLentCents := 100000, amountDueCents := 110000} == some 110000)

-- current money worth more (P01): whether such money is worth more ... the amount due is still paid
#guard (amountPayable {amountLentCents := 100000, amountDueCents := 100000, currentMoneyWorthMore := true} == some 100000)

-- current money worth less (P01): whether such money is worth ... less ... the amount due is still paid
#guard (amountPayable {amountLentCents := 100000, amountDueCents := 100000, currentMoneyWorthLess := true} == some 100000)

-- worth more, amount due above amount lent (P01): worth does not change the amount due
#guard (amountPayable {amountLentCents := 50000, amountDueCents := 55000, currentMoneyWorthMore := true} == some 55000)

-- worth less, amount due above amount lent (P01): worth does not change the amount due; not raised to make up for lost value
#guard (amountPayable {amountLentCents := 50000, amountDueCents := 55000, currentMoneyWorthLess := true} == some 55000)

-- express contract to the contrary (P01): unless there is an express contract to the contrary
#guard (amountPayable {amountLentCents := 100000, amountDueCents := 110000, expressContractToContrary := true} == (none : Option Nat))

-- express contract and current money worth less (P01): express contract governs; P01 does not set the amount
#guard (amountPayable {amountLentCents := 100000, amountDueCents := 100000, expressContractToContrary := true, currentMoneyWorthLess := true} == (none : Option Nat))

-- express contract and current money worth more (P01): express contract governs
#guard (amountPayable {amountLentCents := 100000, amountDueCents := 100000, expressContractToContrary := true, currentMoneyWorthMore := true} == (none : Option Nat))

-- not a loan of money (P01): P01 speaks only of a borrower of money
#guard (amountPayable {loanOfMoney := false, amountLentCents := 100000, amountDueCents := 100000} == (none : Option Nat))

-- not money, no contract, worth less (P01): P01 does not apply to loans of other things
#guard (amountPayable {loanOfMoney := false, amountDueCents := 100000, currentMoneyWorthLess := true} == (none : Option Nat))

-- not money and express contract (P01): both conditions take the case outside P01
#guard (amountPayable {loanOfMoney := false, amountDueCents := 100000, expressContractToContrary := true} == (none : Option Nat))

-- amount due one cent (P01): smallest positive amount due is paid as is
#guard (amountPayable {amountLentCents := 1, amountDueCents := 1} == some 1)

-- amount due below amount lent (P01): pay the amount due, not the actual money lent
#guard (amountPayable {amountLentCents := 100000, amountDueCents := 99999} == some 99999)

-- amount due equals amount lent (P01): pay the amount due
#guard (amountPayable {amountLentCents := 100000, amountDueCents := 100000} == some 100000)

-- amount due one cent above lent (P01): pay the amount due, not the actual money lent
#guard (amountPayable {amountLentCents := 100000, amountDueCents := 100001} == some 100001)

-- large amount due (P01): no cap; amount due paid regardless of worth
#guard (amountPayable {amountLentCents := 1000000000, amountDueCents := 1250000000, currentMoneyWorthMore := true} == some 1250000000)

end CaliforniaLaw.CIV.S1913
