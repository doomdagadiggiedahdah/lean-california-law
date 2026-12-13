/-!
# Commercial Code § 1203

Status: **passed**

## The law

Stats. 2006, Ch. 254, Sec. 20 (SB 1481, 2005-06 session). In force from 2007-01-01.

**P01** (a) Whether a transaction in the form of a lease creates a lease or security interest is determined by the facts of each case.

**P02** (b) A transaction in the form of a lease creates a security interest if the consideration that the lessee is to pay the lessor for the right to possession and use of the goods is an obligation for the term of the lease and is not subject to termination by the lessee, and:

**P03** (1) the original term of the lease is equal to or greater than the remaining economic life of the goods;

**P04** (2) the lessee is bound to renew the lease for the remaining economic life of the goods or is bound to become the owner of the goods;

**P05** (3) the lessee has an option to renew the lease for the remaining economic life of the
goods for no additional consideration or for nominal additional consideration upon compliance with the lease agreement; or

**P06** (4) the lessee has an option to become the owner of the goods for no additional consideration or for nominal additional consideration upon compliance with the lease agreement.

**P07** (c) A transaction in the form of a lease does not create a security interest merely because:

**P08** (1) the present value of the consideration the lessee is obligated to pay the lessor for the right to possession and use of the goods is substantially equal to or is greater than the fair market value of the goods at the time the lease is entered into;

**P09** (2) the lessee assumes risk of loss of the goods;

**P10** (3) the lessee agrees to pay, with respect to the goods, taxes, insurance, filing, recording, or registration fees, or service or maintenance costs;

**P11** (4) the
lessee has an option to renew the lease or to become the owner of the goods;

**P12** (5) the lessee has an option to renew the lease for a fixed rent that is equal to or greater than the reasonably predictable fair market rent for the use of the goods for the term of the renewal at the time the option is to be performed; or

**P13** (6) the lessee has an option to become the owner of the goods for a fixed price that is equal to or greater than the reasonably predictable fair market value of the goods at the time the option is to be performed.

**P14** (7) in the case of a motor vehicle, as defined in Section 415 of the Vehicle Code, or a trailer, as defined in Section 630 of that code, that is not to be used primarily for personal, family, or household purposes, that the amount of rental payments may be increased or decreased by reference to the amount realized by the lessor upon sale or disposition of the vehicle or trailer.

**P15** Nothing in this paragraph
affects the application or administration of the Sales and Use Tax Law (Part 1 (commencing with Section 6001) of Division 2 of the Revenue and Taxation Code).

**P16** (d) Additional consideration is nominal if it is less than the lessee’s reasonably predictable cost of performing under the lease agreement if the option is not exercised.

**P17** Additional consideration is not nominal if:

**P18** (1) when the option to renew the lease is granted to the lessee, the rent is stated to be the fair market rent for the use of the goods for the term of the renewal determined at the time the option is to be performed; or

**P19** (2) when the option to become the owner of the goods is granted to the lessee, the price is stated to be the fair market value of the goods determined at the time the option is to be performed.

**P20** (e) The “remaining economic life of the goods” and “reasonably predictable” fair market rent, fair market value, or cost
of performing under the lease agreement must be determined with reference to the facts and circumstances at the time the transaction is entered into.
-/

/-!
## Choices made where the text is open

- "No additional consideration" (P05, P06) versus "nominal": I let an option with zero additional consideration qualify even if it is also marked as stated at fair market. Is that right?
- P01 says the result is determined by the facts of each case; when (b) is not met the function returns determinedByFactsOfCase and never "true lease". Confirm that is the wanted output.
- P07 to P14 ("merely because") are not inputs. They are ignored, so they cannot change the outcome. Confirm that no input from them is needed.
- P03 uses "equal to or greater than": a term of 0 months with a remaining life of 0 months counts as met.
- Header gap: no field says whether the lessee's obligation is "for the term of the lease" separately from "not terminable"; they are combined in obligationNotTerminable.
- An option for zero additional consideration whose rent or price is also stated to be fair market value at performance (P05/P06 "no additional consideration" vs P18/P19 "not nominal").
- A lease with original term and remaining economic life both zero months.
-/

/-!
## Points a checker marked as unclear or missing

- An option with additionalConsiderationCents = 0 qualifies even if statedAsFairMarket is true. A fair-market-stated price is unknown when the lease is signed, so 0 with that flag is contradictory input; treating 0 as 'no additional consideration' (P05/P06) is a fair reading.
- 'upon compliance with the lease agreement' (P05, P06) and 'for the remaining economic life' of a renewal option/obligation (P04, P05) are not separate fields; they are assumed in the field docs.
- The P07-P14 'merely because' factors are not modeled; they never turn a (b)-test case into a security interest, so the outcome is unaffected.
-/

namespace CaliforniaLaw.COM.S1203

/-- An option granted to the lessee, to renew for the remaining economic life or to become owner (P05, P06, P16 to P19). -/
structure LesseeOption where
  /-- The lessee has this option (P05, P06). -/
  exists_ : Bool := false
  /-- Additional consideration in cents the lessee must pay to exercise, upon compliance with the lease agreement (P05, P06). -/
  additionalConsiderationCents : Nat := 0
  /-- The lessee's reasonably predictable cost in cents of performing under the lease if the option is not exercised, judged at the time the transaction is entered (P16, P20). -/
  costIfNotExercisedCents : Nat := 0
  /-- The rent (renewal) or price (ownership) is stated to be the fair market rent or value determined when the option is to be performed (P18, P19). -/
  statedAsFairMarket : Bool := false
  deriving DecidableEq, Repr

/-- Facts of a transaction in the form of a lease. -/
structure Case where
  /-- The lessee's consideration for possession and use is an obligation for the whole lease term and the lessee cannot terminate it (P02). -/
  obligationNotTerminable : Bool := false
  /-- Original lease term, in months (P03). -/
  originalTermMonths : Nat := 0
  /-- Remaining economic life of the goods in months, judged when the transaction is entered (P03, P20). -/
  remainingEconomicLifeMonths : Nat := 0
  /-- The lessee is bound to renew for the remaining economic life of the goods (P04). -/
  boundToRenew : Bool := false
  /-- The lessee is bound to become owner of the goods (P04). -/
  boundToBecomeOwner : Bool := false
  /-- The lessee's option to renew for the remaining economic life of the goods (P05). -/
  renewalOption : LesseeOption := {}
  /-- The lessee's option to become owner of the goods (P06). -/
  ownershipOption : LesseeOption := {}
  deriving DecidableEq, Repr

/-- Result of the test. -/
inductive Outcome where
  /-- Subdivision (b) is met, so the transaction creates a security interest (P02-P06). -/
  | securityInterest
  /-- Subdivision (b) is not met. The section then leaves lease versus security interest to be determined by the facts of each case (P01); the factors in P07 to P14 alone do not make it a security interest. -/
  | determinedByFactsOfCase
  deriving DecidableEq, Repr

/-- Whether the transaction in the form of a lease is a security interest by the section's test (b) (P02 to P06, P16 to P19), or is left to the facts of each case (P01). It never answers "true lease" outright. Does not cover other law. -/
-- "(b) A transaction in the form of a lease creates a security interest if the consideration ... is an
-- obligation for the term of the lease and is not subject to termination by the lessee, and:
-- (1) the original term of the lease is equal to or greater than the remaining economic life of the goods;
-- (2) the lessee is bound to renew ... or is bound to become the owner of the goods;
-- (3) the lessee has an option to renew ... for no additional consideration or for nominal additional consideration ...;
-- (4) the lessee has an option to become the owner ... for no additional consideration or for nominal additional consideration"
-- "(d) Additional consideration is nominal if it is less than the lessee's reasonably predictable cost of performing
-- under the lease agreement if the option is not exercised. Additional consideration is not nominal if: (1) ... the rent is
-- stated to be the fair market rent ...; or (2) ... the price is stated to be the fair market value ..."
-- Reading: the non-terminable obligation AND any one of (1)-(4). An option qualifies if it exists and either costs
-- nothing extra, or is not stated as fair market and costs less than the cost of not exercising.
def createsSecurityInterest (c : Case) : Outcome :=
  if c.obligationNotTerminable &&
      (decide (c.remainingEconomicLifeMonths ≤ c.originalTermMonths) ||
       c.boundToRenew || c.boundToBecomeOwner ||
       createsSecurityInterest.qualifies c.renewalOption ||
       createsSecurityInterest.qualifies c.ownershipOption) then
    Outcome.securityInterest
  else
    Outcome.determinedByFactsOfCase
where
  qualifies (o : LesseeOption) : Bool :=
    o.exists_ &&
      (o.additionalConsiderationCents == 0 ||
       (!o.statedAsFairMarket && decide (o.additionalConsiderationCents < o.costIfNotExercisedCents)))

def baseLease : Case := { obligationNotTerminable := true, originalTermMonths := 12, remainingEconomicLifeMonths := 12 }

-- term equal to life
#guard createsSecurityInterest baseLease == Outcome.securityInterest
-- term one month short of life
#guard createsSecurityInterest { baseLease with originalTermMonths := 11 } == Outcome.determinedByFactsOfCase
-- term one month over life
#guard createsSecurityInterest { baseLease with originalTermMonths := 13 } == Outcome.securityInterest
-- terminable by lessee
#guard createsSecurityInterest { baseLease with obligationNotTerminable := false } == Outcome.determinedByFactsOfCase
-- bound to renew
#guard createsSecurityInterest { baseLease with originalTermMonths := 1, boundToRenew := true } == Outcome.securityInterest
-- bound to become owner
#guard createsSecurityInterest { baseLease with originalTermMonths := 1, boundToBecomeOwner := true } == Outcome.securityInterest
-- renewal option for nothing
#guard createsSecurityInterest { baseLease with originalTermMonths := 1, renewalOption := { exists_ := true } } == Outcome.securityInterest
-- ownership option for less than cost of not exercising: nominal
#guard createsSecurityInterest { baseLease with originalTermMonths := 1, ownershipOption := { exists_ := true, additionalConsiderationCents := 99, costIfNotExercisedCents := 100 } } == Outcome.securityInterest
-- exactly equal to the cost: not nominal
#guard createsSecurityInterest { baseLease with originalTermMonths := 1, ownershipOption := { exists_ := true, additionalConsiderationCents := 100, costIfNotExercisedCents := 100 } } == Outcome.determinedByFactsOfCase
-- stated as fair market: not nominal
#guard createsSecurityInterest { baseLease with originalTermMonths := 1, renewalOption := { exists_ := true, additionalConsiderationCents := 1, costIfNotExercisedCents := 100, statedAsFairMarket := true } } == Outcome.determinedByFactsOfCase
-- no option present
#guard createsSecurityInterest { baseLease with originalTermMonths := 1, renewalOption := { additionalConsiderationCents := 0 } } == Outcome.determinedByFactsOfCase

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- term equals life but lessee may terminate (P01 P02 P03): (b) requires an obligation not terminable by the lessee
#guard (createsSecurityInterest {obligationNotTerminable := false, originalTermMonths := 60, remainingEconomicLifeMonths := 60} == Outcome.determinedByFactsOfCase)

-- term equals remaining life (P02 P03): term equal to remaining economic life
#guard (createsSecurityInterest {obligationNotTerminable := true, originalTermMonths := 60, remainingEconomicLifeMonths := 60} == Outcome.securityInterest)

-- term one month short of life (P02 P03): term less than remaining life and no other (b) factor
#guard (createsSecurityInterest {obligationNotTerminable := true, originalTermMonths := 59, remainingEconomicLifeMonths := 60} == Outcome.determinedByFactsOfCase)

-- term one month over life (P02 P03): term greater than remaining life
#guard (createsSecurityInterest {obligationNotTerminable := true, originalTermMonths := 61, remainingEconomicLifeMonths := 60} == Outcome.securityInterest)

-- bound to renew for remaining life (P02 P04): (b)(2)
#guard (createsSecurityInterest {obligationNotTerminable := true, originalTermMonths := 12, remainingEconomicLifeMonths := 60, boundToRenew := true} == Outcome.securityInterest)

-- bound to become owner (P02 P04): (b)(2)
#guard (createsSecurityInterest {obligationNotTerminable := true, originalTermMonths := 12, remainingEconomicLifeMonths := 60, boundToBecomeOwner := true} == Outcome.securityInterest)

-- bound to renew but terminable (P02 P04): lead-in condition of (b) fails
#guard (createsSecurityInterest {obligationNotTerminable := false, originalTermMonths := 12, remainingEconomicLifeMonths := 60, boundToRenew := true} == Outcome.determinedByFactsOfCase)

-- purchase option for no additional consideration (P02 P06): (b)(4) no additional consideration
#guard (createsSecurityInterest {obligationNotTerminable := true, originalTermMonths := 12, remainingEconomicLifeMonths := 60, ownershipOption := {exists_ := true, additionalConsiderationCents := 0, costIfNotExercisedCents := 100}} == Outcome.securityInterest)

-- purchase option 99 vs cost 100 (P06 P16): less than cost of performing if not exercised is nominal
#guard (createsSecurityInterest {obligationNotTerminable := true, originalTermMonths := 12, remainingEconomicLifeMonths := 60, ownershipOption := {exists_ := true, additionalConsiderationCents := 99, costIfNotExercisedCents := 100}} == Outcome.securityInterest)

-- purchase option 100 vs cost 100 (P06 P16): equal is not less than, so not nominal
#guard (createsSecurityInterest {obligationNotTerminable := true, originalTermMonths := 12, remainingEconomicLifeMonths := 60, ownershipOption := {exists_ := true, additionalConsiderationCents := 100, costIfNotExercisedCents := 100}} == Outcome.determinedByFactsOfCase)

-- purchase option 101 vs cost 100 (P06 P16): not nominal
#guard (createsSecurityInterest {obligationNotTerminable := true, originalTermMonths := 12, remainingEconomicLifeMonths := 60, ownershipOption := {exists_ := true, additionalConsiderationCents := 101, costIfNotExercisedCents := 100}} == Outcome.determinedByFactsOfCase)

-- purchase price stated as fair market value (P17 P19): price stated as fair market value is not nominal
#guard (createsSecurityInterest {obligationNotTerminable := true, originalTermMonths := 12, remainingEconomicLifeMonths := 60, ownershipOption := {exists_ := true, additionalConsiderationCents := 50, costIfNotExercisedCents := 100, statedAsFairMarket := true}} == Outcome.determinedByFactsOfCase)

-- renewal option for no additional consideration (P02 P05): (b)(3)
#guard (createsSecurityInterest {obligationNotTerminable := true, originalTermMonths := 12, remainingEconomicLifeMonths := 60, renewalOption := {exists_ := true, additionalConsiderationCents := 0, costIfNotExercisedCents := 100}} == Outcome.securityInterest)

-- renewal option nominal 99 vs 100 (P05 P16): nominal renewal rent
#guard (createsSecurityInterest {obligationNotTerminable := true, originalTermMonths := 12, remainingEconomicLifeMonths := 60, renewalOption := {exists_ := true, additionalConsiderationCents := 99, costIfNotExercisedCents := 100}} == Outcome.securityInterest)

-- renewal rent stated as fair market rent (P17 P18): fair market rent is not nominal
#guard (createsSecurityInterest {obligationNotTerminable := true, originalTermMonths := 12, remainingEconomicLifeMonths := 60, renewalOption := {exists_ := true, additionalConsiderationCents := 50, costIfNotExercisedCents := 100, statedAsFairMarket := true}} == Outcome.determinedByFactsOfCase)

-- no renewal option exists (P05): no option, no other (b) factor
#guard (createsSecurityInterest {obligationNotTerminable := true, originalTermMonths := 12, remainingEconomicLifeMonths := 60, renewalOption := {exists_ := false, additionalConsiderationCents := 0, costIfNotExercisedCents := 100}} == Outcome.determinedByFactsOfCase)

-- nominal purchase option but terminable (P02 P06): lead-in condition of (b) fails
#guard (createsSecurityInterest {obligationNotTerminable := false, originalTermMonths := 12, remainingEconomicLifeMonths := 60, ownershipOption := {exists_ := true, additionalConsiderationCents := 0, costIfNotExercisedCents := 100}} == Outcome.determinedByFactsOfCase)

end CaliforniaLaw.COM.S1203
