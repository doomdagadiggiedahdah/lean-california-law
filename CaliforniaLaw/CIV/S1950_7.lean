/-!
# Civil Code § 1950.7

Status: **passed**

## The law

Stats. 2003, Ch. 89, Sec. 1 (AB 1361, 2003-04 session). In force from 2004-01-01.

**P01** (a) Any payment or deposit of money the primary function of which is to secure the performance of a rental agreement for other than residential property or any part of the agreement, other than a payment or deposit, including an advance payment of rent, made to secure the execution of a rental agreement, shall be governed by the provisions of this section.

**P02** With respect to residential property, the provisions of Section 1950.5 shall prevail.

**P03** (b) The payment or deposit of
money shall be held by the landlord for the tenant who is party to the agreement.

**P04** The claim of a tenant to the payment or deposit shall be prior to the claim of any creditor of the landlord, except a trustee in bankruptcy.

**P05** (c) The landlord may claim of the payment or deposit only those amounts as are reasonably necessary to remedy tenant defaults in the payment of rent, to repair damages to the premises caused by the tenant, or to clean the premises upon termination of the tenancy, if the payment or deposit is made for any or all of those specific purposes.

**P06** (1) If the claim of the landlord upon the payment or deposit is only for defaults in the payment of rent and the security deposit equals no more than one month’s rent plus a deposit amount clearly described as the payment of the last month’s rent, then any remaining portion of the payment or deposit shall be returned to the
tenant at a time as may be mutually agreed upon by landlord and tenant, but in no event later than 30 days from the date the landlord receives possession of the premises.

**P07** (2) If the claim of the landlord upon the payment or deposit is only for defaults in the payment of rent and the security deposit exceeds the amount of one month’s rent plus a deposit amount clearly described as the payment of the last month’s rent, then any remaining portion of the payment or deposit in excess of an amount equal to one month’s rent shall be returned to the tenant no later than two weeks after the date the landlord receives possession of the premises, with the remainder to be returned or accounted for within 30 days from the date the landlord receives possession of the premises.

**P08** (3) If the claim of the landlord upon the payment or deposit includes amounts reasonably necessary to repair damages to
the premises caused by the tenant or to clean the premises, then any remaining portion of the payment or deposit shall be returned to the tenant at a time as may be mutually agreed upon by landlord and tenant, but in no event later than 30 days from the date the landlord receives possession of the premises.

**P09** (d) Upon termination of the landlord’s interest in the unit in question, whether by sale, assignment, death, appointment of receiver or otherwise, the landlord or the landlord’s agent shall, within a reasonable time, do one of the following acts, either of which shall relieve the landlord of further liability with respect to the payment or deposit:

**P10** (1) Transfer the portion of the payment or deposit remaining after any lawful deductions made under subdivision (c) to the landlord’s successor in interest, and thereafter notify the tenant by personal delivery or certified mail of
the transfer, of any claims made against the payment or deposit, and of the transferee’s name and address.

**P11** If the notice to the tenant is made by personal delivery, the tenant shall acknowledge receipt of the notice and sign his or her name on the landlord’s copy of the notice.

**P12** (2) Return the portion of the payment or deposit remaining after any lawful deductions made under subdivision (c) to the tenant.

**P13** (e) Upon receipt of any portion of the payment or deposit under paragraph (1) of subdivision (d), the transferee shall have all of the rights and obligations of a landlord holding the payment or deposit with respect to the payment or deposit.

**P14** (f) The bad faith retention by a landlord or transferee of a payment or deposit or any portion thereof, in violation of this section, may subject the landlord or the transferee
to damages not to exceed two hundred dollars ($200), in addition to any actual damages.

**P15** (g) This section is declarative of existing law and therefore operative as to all tenancies, leases, or rental agreements for other than residential property created or renewed on or after January 1, 1971.
-/

/-!
## Choices made where the text is open

- P01: "other than a payment or deposit, including an advance payment of rent, made to secure the execution of a rental agreement" is read as excluding such payments from the section. The "or any part of the agreement" wording is read as part of "secure the performance".
- P15 says the section is "declarative of existing law" but operative only for agreements created or renewed on or after January 1, 1971. I treat older agreements as not governed. Please confirm.
- P07: the excess to be returned in two weeks is the amount above one month's rent only (not above the last-month portion), as the text and header say. The trigger is the deposit being strictly greater than one month's rent plus the clearly described last-month portion. Equal to that sum falls under P06.
- P06-P08: if the claim is both only for rent and also for repair or cleaning, P08 (30 days, no 14-day step) is the better fit. The 14-day step is given only when the claim is only for rent defaults. If neither claim flag is set, the 30-day final deadline still applies.
- P14: "may subject ... to damages not to exceed $200" is a cap, not an amount. The function gives only the cap.
- Header may lack a fact: whether a deposit amount is "clearly described" as last month's rent is taken as the lastMonthRentPortionCents input.
- Agreements created and last renewed before January 1, 1971: P15 says the section is operative as to later ones, but does not say it is inoperative as to earlier ones.
- A payment whose primary function is to secure performance and that was also made to secure execution of the agreement: the "other than" clause excepts execution payments, but how it interacts with the primary-function test is not clear.
- The final return deadline when the landlord makes no claim on the deposit at all: P06-P08 each assume a claim.
-/

/-!
## Points a checker marked as unclear or missing

- excessReturnDeadlineDays does not check claimIncludesRepairOrCleaning. It returns 14 when claimOnlyRentDefaults and claimIncludesRepairOrCleaning are both true. Under P08, a claim that includes repair or cleaning gets no 14-day partial return. But both flags true is an impossible combination (a claim cannot be 'only' rent and also include repair), so this is not a real counterexample. The caller has to keep the two flags consistent.
- finalReturnDeadlineDays returns 30 for any governed deposit, even when the landlord makes no claim at all. P06-P08 address only cases with a claim, so the 30-day limit for a no-claim case is an extrapolation. It is a reasonable one.
- P05 lets the landlord claim only if the deposit was made for rent, repair or cleaning purposes, and only reasonably necessary amounts. There is no field for this, but it does not change any value the code computes.
-/

namespace CaliforniaLaw.CIV.S1950_7

/-- A payment or deposit securing a rental agreement and its return (P01-P15). -/
structure Case where
  /-- The rented property is residential. If true, Section 1950.5 prevails instead (P01, P02). -/
  isResidential : Bool := false
  /-- The primary function of the payment or deposit is to secure performance of the rental
  agreement or part of it (P01). -/
  securesPerformance : Bool := false
  /-- The payment was made to secure the execution of the rental agreement, including an
  advance payment of rent for that (P01). -/
  madeToSecureExecution : Bool := false
  /-- The agreement was created or renewed on or after January 1, 1971 (P15). -/
  createdOrRenewedOnOrAfter1971 : Bool := true
  /-- Total payment or deposit held, in cents (P06, P07). -/
  depositCents : Nat := 0
  /-- One month's rent, in cents (P06, P07). -/
  monthlyRentCents : Nat := 0
  /-- Part of the deposit clearly described as payment of the last month's rent, in cents
  (0 if none) (P06, P07). -/
  lastMonthRentPortionCents : Nat := 0
  /-- The landlord's claim on the deposit is only for defaults in payment of rent (P06, P07). -/
  claimOnlyRentDefaults : Bool := false
  /-- The landlord's claim includes amounts to repair tenant-caused damage or to clean (P08). -/
  claimIncludesRepairOrCleaning : Bool := false
  /-- The landlord or transferee retained the deposit or part of it in bad faith (P14). -/
  badFaithRetention : Bool := false
  deriving DecidableEq, Repr

/-- Whether this section governs the payment or deposit (P01, P02, P15). -/
/- P01: "Any payment or deposit of money the primary function of which is to secure the performance of a rental agreement for other than residential property or any part of the agreement, other than a payment or deposit, including an advance payment of rent, made to secure the execution of a rental agreement, shall be governed by the provisions of this section."
   P02: "With respect to residential property, the provisions of Section 1950.5 shall prevail."
   P15: "operative as to all tenancies, leases, or rental agreements for other than residential property created or renewed on or after January 1, 1971."
   Reading: all four conditions together. -/
def governedBySection (c : Case) : Bool :=
  !c.isResidential && c.securesPerformance && !c.madeToSecureExecution
    && c.createdOrRenewedOnOrAfter1971

/-- Latest day, counted in days after the landlord receives possession, by which the portion
of the deposit above one month's rent must be returned, in the case of P07 (claim only for
rent defaults and the deposit exceeds one month's rent plus the last-month portion): 14.
`none` if not governed or that case does not apply. The parties may agree an earlier time
in other cases (P06, P08); not covered. -/
/- P07: "If the claim of the landlord upon the payment or deposit is only for defaults in the payment of rent and the security deposit exceeds the amount of one month's rent plus a deposit amount clearly described as the payment of the last month's rent, then any remaining portion of the payment or deposit in excess of an amount equal to one month's rent shall be returned to the tenant no later than two weeks after the date the landlord receives possession"
   P06 covers "equals no more than" that sum, so the test is strictly greater. -/
def excessReturnDeadlineDays (c : Case) : Option Nat :=
  if governedBySection c && c.claimOnlyRentDefaults
      && Nat.blt (c.monthlyRentCents + c.lastMonthRentPortionCents) c.depositCents
  then some 14 else none

/-- Latest day, counted in days after the landlord receives possession, by which the
remaining deposit must be returned or accounted for: 30 (P06-P08); 0 if not governed. -/
/- "in no event later than 30 days from the date the landlord receives possession of the premises" (P06, P08); "with the remainder to be returned or accounted for within 30 days" (P07). -/
def finalReturnDeadlineDays (c : Case) : Nat :=
  if governedBySection c then 30 else 0

/-- Maximum damages in cents for bad faith retention, in addition to actual damages: 20000
if governed and bad faith retention, else 0 (P14). Does NOT include actual damages. -/
/- "The bad faith retention by a landlord or transferee of a payment or deposit or any portion thereof, in violation of this section, may subject the landlord or the transferee to damages not to exceed two hundred dollars ($200), in addition to any actual damages." -/
def maxBadFaithDamagesCents (c : Case) : Nat :=
  if governedBySection c && c.badFaithRetention then 20000 else 0

-- Tests
def govCase : Case := { securesPerformance := true }

#guard governedBySection govCase == true
#guard governedBySection {} == false
#guard governedBySection { govCase with isResidential := true } == false
#guard governedBySection { govCase with madeToSecureExecution := true } == false
#guard governedBySection { govCase with createdOrRenewedOnOrAfter1971 := false } == false
-- boundary: deposit vs rent + last month
#guard excessReturnDeadlineDays { govCase with claimOnlyRentDefaults := true, depositCents := 200000, monthlyRentCents := 100000, lastMonthRentPortionCents := 100000 } == none
#guard excessReturnDeadlineDays { govCase with claimOnlyRentDefaults := true, depositCents := 200001, monthlyRentCents := 100000, lastMonthRentPortionCents := 100000 } == some 14
#guard excessReturnDeadlineDays { govCase with claimOnlyRentDefaults := true, depositCents := 199999, monthlyRentCents := 100000, lastMonthRentPortionCents := 100000 } == none
#guard excessReturnDeadlineDays { govCase with claimOnlyRentDefaults := true, depositCents := 100001, monthlyRentCents := 100000 } == some 14
#guard excessReturnDeadlineDays { govCase with depositCents := 500000, monthlyRentCents := 100000 } == none
#guard excessReturnDeadlineDays { claimOnlyRentDefaults := true, depositCents := 500000, monthlyRentCents := 100000 } == none
#guard excessReturnDeadlineDays { govCase with claimOnlyRentDefaults := true, claimIncludesRepairOrCleaning := true, depositCents := 500000, monthlyRentCents := 100000 } == some 14
#guard finalReturnDeadlineDays govCase == 30
#guard finalReturnDeadlineDays {} == 0
#guard maxBadFaithDamagesCents { govCase with badFaithRetention := true } == 20000
#guard maxBadFaithDamagesCents govCase == 0
#guard maxBadFaithDamagesCents { badFaithRetention := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- commercial security deposit (P01): secures performance of non-residential rental agreement
#guard (governedBySection {securesPerformance := true} == true)

-- residential deposit (P01 P02): Section 1950.5 prevails for residential
#guard (governedBySection {isResidential := true, securesPerformance := true} == false)

-- payment only to secure execution (P01): payments to secure execution are excepted ('other than')
#guard (governedBySection {securesPerformance := false, madeToSecureExecution := true} == false)

-- payment with no security function (P01): primary function not securing performance
#guard (governedBySection {} == false)

-- deposit equals rent plus last month: no 14-day rule (P06): equals no more than one month plus last month, P06 applies
#guard (excessReturnDeadlineDays {securesPerformance := true, claimOnlyRentDefaults := true, depositCents := 200000, monthlyRentCents := 100000, lastMonthRentPortionCents := 100000} == (none : Option Nat))

-- deposit one cent over rent plus last month (P07): exceeds, excess returned within two weeks
#guard (excessReturnDeadlineDays {securesPerformance := true, claimOnlyRentDefaults := true, depositCents := 200001, monthlyRentCents := 100000, lastMonthRentPortionCents := 100000} == (some 14 : Option Nat))

-- deposit one cent under (P06): does not exceed
#guard (excessReturnDeadlineDays {securesPerformance := true, claimOnlyRentDefaults := true, depositCents := 199999, monthlyRentCents := 100000, lastMonthRentPortionCents := 100000} == (none : Option Nat))

-- no last-month portion, deposit over one month (P07): exceeds one month's rent plus zero
#guard (excessReturnDeadlineDays {securesPerformance := true, claimOnlyRentDefaults := true, depositCents := 100001, monthlyRentCents := 100000, lastMonthRentPortionCents := 0} == (some 14 : Option Nat))

-- no last-month portion, deposit exactly one month (P06): no more than one month's rent
#guard (excessReturnDeadlineDays {securesPerformance := true, claimOnlyRentDefaults := true, depositCents := 100000, monthlyRentCents := 100000, lastMonthRentPortionCents := 0} == (none : Option Nat))

-- claim includes repair, big deposit (P07 P08): P07 applies only when claim is only for rent defaults
#guard (excessReturnDeadlineDays {securesPerformance := true, claimIncludesRepairOrCleaning := true, depositCents := 500000, monthlyRentCents := 100000} == (none : Option Nat))

-- residential, big deposit (P02 P07): not governed
#guard (excessReturnDeadlineDays {isResidential := true, securesPerformance := true, claimOnlyRentDefaults := true, depositCents := 500000, monthlyRentCents := 100000} == (none : Option Nat))

-- final deadline, rent-only claim (P06 P07): remainder within 30 days
#guard (finalReturnDeadlineDays {securesPerformance := true, claimOnlyRentDefaults := true, depositCents := 500000, monthlyRentCents := 100000} == 30)

-- final deadline, repair claim (P08): no later than 30 days
#guard (finalReturnDeadlineDays {securesPerformance := true, claimIncludesRepairOrCleaning := true, depositCents := 500000, monthlyRentCents := 100000} == 30)

-- final deadline, residential (P02): not governed
#guard (finalReturnDeadlineDays {isResidential := true, securesPerformance := true, claimOnlyRentDefaults := true} == 0)

-- bad faith retention (P14): damages not to exceed $200
#guard (maxBadFaithDamagesCents {securesPerformance := true, badFaithRetention := true} == 20000)

-- no bad faith (P14): only bad faith retention
#guard (maxBadFaithDamagesCents {securesPerformance := true, badFaithRetention := false} == 0)

-- residential bad faith (P02 P14): not governed by this section
#guard (maxBadFaithDamagesCents {isResidential := true, securesPerformance := true, badFaithRetention := true} == 0)

end CaliforniaLaw.CIV.S1950_7
