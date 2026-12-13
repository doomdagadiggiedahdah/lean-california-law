/-!
# Civil Code § 1946.3

Status: **passed**

## The law

Stats. 2025, Ch. 337, Sec. 1 (AB 246, 2025-26 session). In force from 2026-01-01.

**P01** (a) This section is known, and may be cited, as the Social Security Tenant Protection Act of 2025.

**P02** (b) For purposes of this section:

**P03** (1) “Residential real property” means any dwelling or unit that is intended for human habitation, including any dwelling or unit in a mobilehome park.

**P04** (2) “Restored” means a reinstated Social Security benefit that has been received by the Social Security beneficiary.

**P05** (3) “Social Security hardship” means a loss of income due to an interruption in the payment of Social Security benefits due to the action or inaction of the
federal government.

**P06** (c) Notwithstanding any other law, a tenant of residential real property may assert Social Security hardship as an affirmative defense in any unlawful detainer proceeding based on the nonpayment of rent.

**P07** A tenant that asserts Social Security hardship as a defense shall provide evidence of all of the following to the satisfaction of the court:

**P08** (1) That Social Security benefits typically received by the tenant’s household have been terminated, delayed, or reduced due to no fault of the tenant.

**P09** (2) That the Social Security hardship prevented the tenant from paying the unpaid rent alleged in the unlawful detainer action.

**P10** (d) If the tenant successfully provides all evidence required by subdivision (c) the court shall stay the unlawful
detainer action until the earlier of either of the following:

**P11** (1) Fourteen days after the tenant’s Social Security benefits are restored.

**P12** (2) Six months after the stay is issued.

**P13** (e) (1) This section does not relieve the tenant of their obligation to pay past due rent.

**P14** (2) Within 14 days of their Social Security benefits being restored by the Social Security Administration, a tenant shall do one of the following:

**P15** (A) Pay all past due rent.

**P16** (B) Enter into a mutually agreed upon payment plan with the owner of the residential real property.

**P17** (f) If the tenant has complied with paragraph (2) of subdivision (e), the court shall restore the tenant to their former estate or tenancy and either dismiss the unlawful detainer action with prejudice or set aside the judgment against all named and unnamed defendants in the action.

**P18** (g) By January 1, 2027, the Judicial Council shall adopt or modify forms, as needed, to implement this section.

**P19** (h) The affirmative defense created by this section does not apply to any unlawful detainer action other than an action based on the nonpayment of rent.

**P20** (i) This section does not prohibit or preempt the Governor from using existing emergency powers to declare a moratorium on evictions for individuals experiencing Social Security hardship or from taking any other emergency actions.

**P21** (j) This section shall remain in effect until January 20, 2029, and as of that date is repealed.
-/

/-!
## Choices made where the text is open

- Repeal date: "remain in effect until January 20, 2029, and as of that date is repealed". I treat January 20, 2029 itself as repealed (exclusive). Is that right?
- Do stays or defenses already granted before repeal continue after 2029-01-20? Not modelled; the rule only checks the proceedingDate.
- I also treat dates before 2026-01-01 as outside the section (in force from that date).
- "To the satisfaction of the court" in (c) is taken as already decided by the two showing booleans; the model cannot check the court's judgment.
- In (d) "the earlier of" 14 days after restoration or six months after the stay: if benefits were restored before the stay was issued, the header cannot express it (days are Nat). Not handled.
- In (f) the court may dismiss with prejudice or set aside the judgment; which one is for the court. The model only returns 1 for "must restore".
- (e)(2) "within 14 days" of restoration is a given boolean; the 14-day deadline is not computed.
- (c) "unpaid rent alleged" vs. (e) "past due rent": assumed the same amount.
- Benefits restored only after the six-month stay has ended, then tenant pays within 14 days: whether P17 still requires restoration of the tenancy.
- Proceeding dated before 2026-01-01 (before the section took effect).
-/

/-!
## Points a checker marked as unclear or missing

- P17 restoration of tenancy is tied by the code to a stay having been granted (and to the section being in effect at proceedingDate); P17 refers to compliance with (e)(2) in the context of the defense, so this is a fair reading.
- 'Six months after the stay is issued' (P12) is supplied as a day count input (default 182); the code relies on the user entering the correct calendar figure.
- P18 (Judicial Council forms) and P20 (Governor's emergency powers) are not modeled; they do not change the stay or restoration outcomes.
-/

namespace CaliforniaLaw.CIV.S1946_3

/-- A calendar date. -/
structure Date where
  /-- Year, e.g. 2027. -/
  year : Nat := 2026
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month 1-31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about a tenant's Social Security hardship defense (CIV 1946.3). -/
structure Case where
  /-- The date on which the defense is asserted or the stay decided; the section is repealed as of January 20, 2029 (P21). -/
  proceedingDate : Date := {}
  /-- The tenancy is of residential real property: a dwelling or unit intended for human habitation, including in a mobilehome park (P03). -/
  isResidential : Bool := false
  /-- The proceeding is an unlawful detainer action (P06). -/
  isUnlawfulDetainer : Bool := false
  /-- The unlawful detainer is based on nonpayment of rent (P06, P19). -/
  basedOnNonpaymentOfRent : Bool := false
  /-- The tenant asserts Social Security hardship as an affirmative defense (P06). -/
  tenantAssertsHardship : Bool := false
  /-- The loss of income was from an interruption in Social Security payments due to the action or inaction of the federal government (P05). -/
  interruptionDueToFederalGovernment : Bool := false
  /-- The tenant showed, to the court's satisfaction, that benefits typically received by the household were terminated, delayed, or reduced through no fault of the tenant (P08). -/
  showedBenefitsInterruptedNoFault : Bool := false
  /-- The tenant showed, to the court's satisfaction, that the hardship prevented payment of the unpaid rent alleged (P09). -/
  showedHardshipPreventedPayment : Bool := false
  /-- Calendar days from the date the stay is issued to the date six months after it is issued (P12). -/
  daysFromStayToSixMonths : Nat := 182
  /-- Calendar days from the date the stay is issued until the tenant's Social Security benefits are restored (received by the beneficiary); none if not yet restored (P04, P11). -/
  daysFromStayToRestoration : Option Nat := none
  /-- Within 14 days of restoration, the tenant paid all past due rent (P15). -/
  paidPastDueRentWithin14Days : Bool := false
  /-- Within 14 days of restoration, the tenant entered a mutually agreed payment plan with the owner (P16). -/
  enteredPaymentPlanWithin14Days : Bool := false
  deriving DecidableEq, Repr

/-- Date as a comparable number (year, month, day). -/
def dateNum (d : Date) : Nat := d.year * 10000 + d.month * 100 + d.day

-- (j) "This section shall remain in effect until January 20, 2029, and as of that date is repealed."
-- In force from 2026-01-01. Reading: in effect on dates from 2026-01-01 up to but not including 2029-01-20.
def sectionInEffect (c : Case) : Bool :=
  decide (dateNum c.proceedingDate ≥ 20260101) && decide (dateNum c.proceedingDate < 20290120)

/-- 1 if the court must stay the unlawful detainer action (section in effect, residential, nonpayment unlawful detainer, defense asserted, hardship defined, and both showings made), else 0 (P03-P09, P19, P21). -/
-- (b)(1) "Residential real property" means any dwelling or unit intended for human habitation ...
-- (b)(3) "Social Security hardship" means a loss of income due to an interruption in the payment of Social
--   Security benefits due to the action or inaction of the federal government.
-- (c) "a tenant of residential real property may assert Social Security hardship as an affirmative defense in any
--   unlawful detainer proceeding based on the nonpayment of rent ... shall provide evidence of all of the following"
-- (c)(1) benefits ... terminated, delayed, or reduced due to no fault of the tenant. (c)(2) hardship prevented payment.
-- (d) "If the tenant successfully provides all evidence required by subdivision (c) the court shall stay ..."
-- (h) "does not apply to any unlawful detainer action other than an action based on the nonpayment of rent."
def stay_granted (c : Case) : Nat :=
  if sectionInEffect c && c.isResidential && c.isUnlawfulDetainer && c.basedOnNonpaymentOfRent
      && c.tenantAssertsHardship && c.interruptionDueToFederalGovernment
      && c.showedBenefitsInterruptedNoFault && c.showedHardshipPreventedPayment then 1 else 0

/-- Number of calendar days from issuance of the stay until it ends: the earlier of 14 days after benefits are restored or six months after issuance; 0 if no stay is granted (P10-P12). -/
-- (d) "stay the unlawful detainer action until the earlier of either of the following:
--   (1) Fourteen days after the tenant's Social Security benefits are restored. (2) Six months after the stay is issued."
def stay_length_days (c : Case) : Nat :=
  if stay_granted c = 1 then
    match c.daysFromStayToRestoration with
    | none => c.daysFromStayToSixMonths
    | some r => Nat.min (r + 14) c.daysFromStayToSixMonths
  else 0

/-- 1 if the court must restore the tenant to the former tenancy and dismiss with prejudice or set aside the judgment (stay granted, benefits restored, and tenant paid all past due rent or entered a payment plan within 14 days of restoration), else 0 (P13-P17).
Does NOT cover whether past due rent is still owed (it is). -/
-- (e)(2) "Within 14 days of their Social Security benefits being restored ..., a tenant shall do one of the
--   following: (A) Pay all past due rent. (B) Enter into a mutually agreed upon payment plan with the owner"
-- (f) "If the tenant has complied with paragraph (2) of subdivision (e), the court shall restore the tenant to
--   their former estate or tenancy and either dismiss the unlawful detainer action with prejudice or set aside the judgment"
def tenancy_restored (c : Case) : Nat :=
  match c.daysFromStayToRestoration with
  | none => 0
  | some _ =>
    if stay_granted c = 1 && (c.paidPastDueRentWithin14Days || c.enteredPaymentPlanWithin14Days) then 1 else 0

-- Tests
def okCase : Case :=
  { isResidential := true, isUnlawfulDetainer := true, basedOnNonpaymentOfRent := true,
    tenantAssertsHardship := true, interruptionDueToFederalGovernment := true,
    showedBenefitsInterruptedNoFault := true, showedHardshipPreventedPayment := true }

#guard stay_granted okCase = 1
#guard stay_granted { okCase with isResidential := false } = 0
#guard stay_granted { okCase with basedOnNonpaymentOfRent := false } = 0
#guard stay_granted { okCase with showedHardshipPreventedPayment := false } = 0
#guard stay_granted { okCase with proceedingDate := { year := 2029, month := 1, day := 19 } } = 1
#guard stay_granted { okCase with proceedingDate := { year := 2029, month := 1, day := 20 } } = 0
#guard stay_granted { okCase with proceedingDate := { year := 2025, month := 12, day := 31 } } = 0
#guard stay_length_days okCase = 182
#guard stay_length_days { okCase with daysFromStayToRestoration := some 10 } = 24
#guard stay_length_days { okCase with daysFromStayToRestoration := some 167 } = 181
#guard stay_length_days { okCase with daysFromStayToRestoration := some 168 } = 182
#guard stay_length_days { okCase with daysFromStayToRestoration := some 200 } = 182
#guard stay_length_days { okCase with isResidential := false } = 0
#guard tenancy_restored { okCase with daysFromStayToRestoration := some 10, paidPastDueRentWithin14Days := true } = 1
#guard tenancy_restored { okCase with daysFromStayToRestoration := some 10, enteredPaymentPlanWithin14Days := true } = 1
#guard tenancy_restored { okCase with daysFromStayToRestoration := some 10 } = 0
#guard tenancy_restored { okCase with paidPastDueRentWithin14Days := true } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all met 2027 (P06 P07 P08 P09 P10): all conditions
#guard (stay_granted {proceedingDate := {year := 2027, month := 6, day := 1}, isResidential := true, isUnlawfulDetainer := true, basedOnNonpaymentOfRent := true, tenantAssertsHardship := true, interruptionDueToFederalGovernment := true, showedBenefitsInterruptedNoFault := true, showedHardshipPreventedPayment := true} == 1)

-- day before repeal (P21): still in effect
#guard (stay_granted {proceedingDate := {year := 2029, month := 1, day := 19}, isResidential := true, isUnlawfulDetainer := true, basedOnNonpaymentOfRent := true, tenantAssertsHardship := true, interruptionDueToFederalGovernment := true, showedBenefitsInterruptedNoFault := true, showedHardshipPreventedPayment := true} == 1)

-- repeal date (P21): repealed as of that date
#guard (stay_granted {proceedingDate := {year := 2029, month := 1, day := 20}, isResidential := true, isUnlawfulDetainer := true, basedOnNonpaymentOfRent := true, tenantAssertsHardship := true, interruptionDueToFederalGovernment := true, showedBenefitsInterruptedNoFault := true, showedHardshipPreventedPayment := true} == 0)

-- after repeal (P21): repealed
#guard (stay_granted {proceedingDate := {year := 2029, month := 2, day := 1}, isResidential := true, isUnlawfulDetainer := true, basedOnNonpaymentOfRent := true, tenantAssertsHardship := true, interruptionDueToFederalGovernment := true, showedBenefitsInterruptedNoFault := true, showedHardshipPreventedPayment := true} == 0)

-- not residential (P06): tenant of residential property only
#guard (stay_granted {proceedingDate := {year := 2027, month := 6, day := 1}, isResidential := false, isUnlawfulDetainer := true, basedOnNonpaymentOfRent := true, tenantAssertsHardship := true, interruptionDueToFederalGovernment := true, showedBenefitsInterruptedNoFault := true, showedHardshipPreventedPayment := true} == 0)

-- not nonpayment (P19): defense only for nonpayment
#guard (stay_granted {proceedingDate := {year := 2027, month := 6, day := 1}, isResidential := true, isUnlawfulDetainer := true, basedOnNonpaymentOfRent := false, tenantAssertsHardship := true, interruptionDueToFederalGovernment := true, showedBenefitsInterruptedNoFault := true, showedHardshipPreventedPayment := true} == 0)

-- not asserted (P06): must assert
#guard (stay_granted {proceedingDate := {year := 2027, month := 6, day := 1}, isResidential := true, isUnlawfulDetainer := true, basedOnNonpaymentOfRent := true, tenantAssertsHardship := false, interruptionDueToFederalGovernment := true, showedBenefitsInterruptedNoFault := true, showedHardshipPreventedPayment := true} == 0)

-- not federal cause (P05): not Social Security hardship
#guard (stay_granted {proceedingDate := {year := 2027, month := 6, day := 1}, isResidential := true, isUnlawfulDetainer := true, basedOnNonpaymentOfRent := true, tenantAssertsHardship := true, interruptionDueToFederalGovernment := false, showedBenefitsInterruptedNoFault := true, showedHardshipPreventedPayment := true} == 0)

-- no showing of interruption (P08): evidence required
#guard (stay_granted {proceedingDate := {year := 2027, month := 6, day := 1}, isResidential := true, isUnlawfulDetainer := true, basedOnNonpaymentOfRent := true, tenantAssertsHardship := true, interruptionDueToFederalGovernment := true, showedBenefitsInterruptedNoFault := false, showedHardshipPreventedPayment := true} == 0)

-- no showing hardship prevented payment (P09): evidence required
#guard (stay_granted {proceedingDate := {year := 2027, month := 6, day := 1}, isResidential := true, isUnlawfulDetainer := true, basedOnNonpaymentOfRent := true, tenantAssertsHardship := true, interruptionDueToFederalGovernment := true, showedBenefitsInterruptedNoFault := true, showedHardshipPreventedPayment := false} == 0)

-- not restored, six months (P10 P12): six months
#guard (stay_length_days {proceedingDate := {year := 2027, month := 6, day := 1}, isResidential := true, isUnlawfulDetainer := true, basedOnNonpaymentOfRent := true, tenantAssertsHardship := true, interruptionDueToFederalGovernment := true, showedBenefitsInterruptedNoFault := true, showedHardshipPreventedPayment := true, daysFromStayToSixMonths := 182} == 182)

-- restored day 100 (P10 P11): 100+14 earlier than 182
#guard (stay_length_days {proceedingDate := {year := 2027, month := 6, day := 1}, isResidential := true, isUnlawfulDetainer := true, basedOnNonpaymentOfRent := true, tenantAssertsHardship := true, interruptionDueToFederalGovernment := true, showedBenefitsInterruptedNoFault := true, showedHardshipPreventedPayment := true, daysFromStayToSixMonths := 182, daysFromStayToRestoration := some 100} == 114)

-- restored day 168 (P10 P11 P12): 168+14 equals 182
#guard (stay_length_days {proceedingDate := {year := 2027, month := 6, day := 1}, isResidential := true, isUnlawfulDetainer := true, basedOnNonpaymentOfRent := true, tenantAssertsHardship := true, interruptionDueToFederalGovernment := true, showedBenefitsInterruptedNoFault := true, showedHardshipPreventedPayment := true, daysFromStayToSixMonths := 182, daysFromStayToRestoration := some 168} == 182)

-- restored day 167 (P10 P11): 167+14=181
#guard (stay_length_days {proceedingDate := {year := 2027, month := 6, day := 1}, isResidential := true, isUnlawfulDetainer := true, basedOnNonpaymentOfRent := true, tenantAssertsHardship := true, interruptionDueToFederalGovernment := true, showedBenefitsInterruptedNoFault := true, showedHardshipPreventedPayment := true, daysFromStayToSixMonths := 182, daysFromStayToRestoration := some 167} == 181)

-- restored day 169 (P10 P12): 183 later than 182
#guard (stay_length_days {proceedingDate := {year := 2027, month := 6, day := 1}, isResidential := true, isUnlawfulDetainer := true, basedOnNonpaymentOfRent := true, tenantAssertsHardship := true, interruptionDueToFederalGovernment := true, showedBenefitsInterruptedNoFault := true, showedHardshipPreventedPayment := true, daysFromStayToSixMonths := 182, daysFromStayToRestoration := some 169} == 182)

-- restored day 0 (P11): 0+14
#guard (stay_length_days {proceedingDate := {year := 2027, month := 6, day := 1}, isResidential := true, isUnlawfulDetainer := true, basedOnNonpaymentOfRent := true, tenantAssertsHardship := true, interruptionDueToFederalGovernment := true, showedBenefitsInterruptedNoFault := true, showedHardshipPreventedPayment := true, daysFromStayToSixMonths := 184, daysFromStayToRestoration := some 0} == 14)

-- no stay, length 0 (P10): no stay
#guard (stay_length_days {proceedingDate := {year := 2027, month := 6, day := 1}, isResidential := true, isUnlawfulDetainer := true, basedOnNonpaymentOfRent := false, tenantAssertsHardship := true, interruptionDueToFederalGovernment := true, showedBenefitsInterruptedNoFault := true, showedHardshipPreventedPayment := true, daysFromStayToRestoration := some 10} == 0)

-- restored, paid (P14 P15 P17): complied with (e)(2)
#guard (tenancy_restored {proceedingDate := {year := 2027, month := 6, day := 1}, isResidential := true, isUnlawfulDetainer := true, basedOnNonpaymentOfRent := true, tenantAssertsHardship := true, interruptionDueToFederalGovernment := true, showedBenefitsInterruptedNoFault := true, showedHardshipPreventedPayment := true, daysFromStayToRestoration := some 30, paidPastDueRentWithin14Days := true} == 1)

-- restored, payment plan (P16 P17): payment plan option
#guard (tenancy_restored {proceedingDate := {year := 2027, month := 6, day := 1}, isResidential := true, isUnlawfulDetainer := true, basedOnNonpaymentOfRent := true, tenantAssertsHardship := true, interruptionDueToFederalGovernment := true, showedBenefitsInterruptedNoFault := true, showedHardshipPreventedPayment := true, daysFromStayToRestoration := some 30, enteredPaymentPlanWithin14Days := true} == 1)

-- restored, neither (P14 P17): did not comply
#guard (tenancy_restored {proceedingDate := {year := 2027, month := 6, day := 1}, isResidential := true, isUnlawfulDetainer := true, basedOnNonpaymentOfRent := true, tenantAssertsHardship := true, interruptionDueToFederalGovernment := true, showedBenefitsInterruptedNoFault := true, showedHardshipPreventedPayment := true, daysFromStayToRestoration := some 30} == 0)

-- not restored (P17): benefits not restored
#guard (tenancy_restored {proceedingDate := {year := 2027, month := 6, day := 1}, isResidential := true, isUnlawfulDetainer := true, basedOnNonpaymentOfRent := true, tenantAssertsHardship := true, interruptionDueToFederalGovernment := true, showedBenefitsInterruptedNoFault := true, showedHardshipPreventedPayment := true, paidPastDueRentWithin14Days := true} == 0)

-- no stay granted (P17): no stay
#guard (tenancy_restored {proceedingDate := {year := 2027, month := 6, day := 1}, isResidential := true, isUnlawfulDetainer := true, basedOnNonpaymentOfRent := true, tenantAssertsHardship := true, interruptionDueToFederalGovernment := true, showedBenefitsInterruptedNoFault := true, showedHardshipPreventedPayment := false, daysFromStayToRestoration := some 30, paidPastDueRentWithin14Days := true} == 0)

end CaliforniaLaw.CIV.S1946_3
