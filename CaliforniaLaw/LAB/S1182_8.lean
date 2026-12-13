/-!
# Labor Code § 1182.8

Status: **passed**

## The law

Stats. 1982, Ch. 913, Sec. 1. In force from between 1982-01-01 and 1984-01-01 (exact day not in files).

**P01** No employer shall be in violation of any provision of any applicable order of the Industrial Welfare Commission relating to credit or charges for lodging for charging, pursuant to a voluntary written agreement, a resident apartment manager up to two-thirds of the fair market rental value of the apartment supplied to the manager, if no credit for the apartment is used to meet the employer’s minimum wage obligation to the manager.
-/

/-!
## Choices made where the text is open

- Does "up to two-thirds" include a charge of exactly two-thirds? I assumed yes.
- The text says "for charging ... up to two-thirds" and the rule is about charges only. I assumed no other IWC lodging rules are affected.
-/

namespace CaliforniaLaw.LAB.S1182_8

/-- An employer charging a resident apartment manager for the apartment. -/
structure Case where
  /-- The worker is a resident apartment manager (P01). -/
  isResidentApartmentManager : Bool := true
  /-- The charge is made under a voluntary written agreement (P01). -/
  voluntaryWrittenAgreement : Bool := true
  /-- Fair market rental value of the apartment supplied, in cents per the charging period (P01). -/
  fairMarketRentCents : Nat := 0
  /-- Amount charged the manager for the apartment, in cents for the same period (P01). -/
  chargeCents : Nat := 0
  /-- Credit for the apartment is used to meet the employer's minimum wage obligation (P01). -/
  creditUsedForMinimumWage : Bool := false
  deriving DecidableEq, Repr

/-- True if the charge is protected: the employer is not in violation of an applicable Industrial Welfare Commission order on lodging credit or charges because of it. That needs a resident apartment manager, a voluntary written agreement, a charge of at most two-thirds of fair market rental value, and no credit used toward minimum wage. False means this protection does not apply, NOT that a violation exists. -/
-- "No employer shall be in violation of any provision of any applicable order of the Industrial Welfare Commission
-- relating to credit or charges for lodging for charging, pursuant to a voluntary written agreement, a resident
-- apartment manager up to two-thirds of the fair market rental value of the apartment supplied to the manager, if no
-- credit for the apartment is used to meet the employer's minimum wage obligation to the manager."
-- Reading: "up to" means the charge may equal two-thirds (inclusive). Compared as 3*charge <= 2*rent.
def protectedFromIwcViolation (c : Case) : Bool :=
  c.isResidentApartmentManager && c.voluntaryWrittenAgreement &&
  decide (3 * c.chargeCents ≤ 2 * c.fairMarketRentCents) && !c.creditUsedForMinimumWage

#guard protectedFromIwcViolation { fairMarketRentCents := 90000, chargeCents := 60000 } = true
#guard protectedFromIwcViolation { fairMarketRentCents := 90000, chargeCents := 60001 } = false
#guard protectedFromIwcViolation { fairMarketRentCents := 90000, chargeCents := 59999 } = true
#guard protectedFromIwcViolation { fairMarketRentCents := 90000, chargeCents := 0 } = true
#guard protectedFromIwcViolation { fairMarketRentCents := 90000, chargeCents := 60000, creditUsedForMinimumWage := true } = false
#guard protectedFromIwcViolation { fairMarketRentCents := 90000, chargeCents := 60000, voluntaryWrittenAgreement := false } = false
#guard protectedFromIwcViolation { fairMarketRentCents := 90000, chargeCents := 60000, isResidentApartmentManager := false } = false
#guard protectedFromIwcViolation { fairMarketRentCents := 100, chargeCents := 67 } = false
#guard protectedFromIwcViolation { fairMarketRentCents := 100, chargeCents := 66 } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- exactly two-thirds (P01): 60000 is 2/3 of 90000; up to two-thirds
#guard (protectedFromIwcViolation {fairMarketRentCents := 90000, chargeCents := 60000} == true)

-- one cent over two-thirds (P01): above two-thirds
#guard (protectedFromIwcViolation {fairMarketRentCents := 90000, chargeCents := 60001} == false)

-- one cent under two-thirds (P01): below two-thirds
#guard (protectedFromIwcViolation {fairMarketRentCents := 90000, chargeCents := 59999} == true)

-- non-integer limit, below (P01): 2/3 of 100000 is 66666.67; 66666 is under
#guard (protectedFromIwcViolation {fairMarketRentCents := 100000, chargeCents := 66666} == true)

-- non-integer limit, above (P01): 66667 exceeds 66666.67
#guard (protectedFromIwcViolation {fairMarketRentCents := 100000, chargeCents := 66667} == false)

-- zero charge (P01): nothing charged is within two-thirds
#guard (protectedFromIwcViolation {fairMarketRentCents := 100000, chargeCents := 0} == true)

-- full rent charged (P01): more than two-thirds
#guard (protectedFromIwcViolation {fairMarketRentCents := 100000, chargeCents := 100000} == false)

-- not resident apartment manager (P01): protection only for resident apartment managers
#guard (protectedFromIwcViolation {isResidentApartmentManager := false, fairMarketRentCents := 90000, chargeCents := 30000} == false)

-- no voluntary written agreement (P01): must be under a voluntary written agreement
#guard (protectedFromIwcViolation {voluntaryWrittenAgreement := false, fairMarketRentCents := 90000, chargeCents := 30000} == false)

-- credit used for minimum wage (P01): protection only if no credit used toward minimum wage
#guard (protectedFromIwcViolation {creditUsedForMinimumWage := true, fairMarketRentCents := 90000, chargeCents := 30000} == false)

-- credit used and over limit (P01): both conditions fail
#guard (protectedFromIwcViolation {creditUsedForMinimumWage := true, fairMarketRentCents := 90000, chargeCents := 60001} == false)

-- credit used at exact limit (P01): credit use defeats protection even at the limit
#guard (protectedFromIwcViolation {creditUsedForMinimumWage := true, fairMarketRentCents := 90000, chargeCents := 60000} == false)

-- zero rent, one cent charged (P01): two-thirds of zero is zero
#guard (protectedFromIwcViolation {fairMarketRentCents := 0, chargeCents := 1} == false)

-- small rent exact (P01): 2 is exactly 2/3 of 3
#guard (protectedFromIwcViolation {fairMarketRentCents := 3, chargeCents := 2} == true)

end CaliforniaLaw.LAB.S1182_8
