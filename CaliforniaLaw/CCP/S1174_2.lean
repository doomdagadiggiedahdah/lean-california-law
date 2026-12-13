/-!
# Code of Civil Procedure § 1174.2

Status: **passed**

## The law

Stats. 1993, Ch. 589, Sec. 28 (AB 2211, 1993-94 session). In force from 1994-01-01.

**P01** (a) In an unlawful detainer proceeding involving residential premises after default in payment of rent and in which the tenant has raised as an affirmative defense a breach of the landlord’s obligations under Section 1941 of the Civil Code or of any warranty of habitability, the court shall determine whether a substantial breach of these obligations has occurred.

**P02** If the court finds that a substantial breach has occurred, the court (1) shall determine the reasonable rental value of the premises in its untenantable state to the date of
trial, (2) shall deny possession to the landlord and adjudge the tenant to be the prevailing party, conditioned upon the payment by the tenant of the rent that has accrued to the date of the trial as adjusted pursuant to this subdivision within a reasonable period of time not exceeding five days, from the date of the court’s judgment or, if service of the court’s judgment is made by mail, the payment shall be made within the time set forth in Section 1013, (3) may order the landlord to make repairs and correct the conditions which constitute a breach of the landlord’s obligations, (4) shall order that the monthly rent be limited to the reasonable rental value of the premises as determined pursuant to this subdivision until repairs are completed, and (5) except as otherwise provided in subdivision (b), shall award the tenant costs and attorneys’ fees if provided by, and pursuant to, any statute or the contract of the parties.

**P03** If the court orders repairs or corrections, or both, pursuant to paragraph (3), the
court’s jurisdiction continues over the matter for the purpose of ensuring compliance.

**P04** The court shall, however, award possession of the premises to the landlord if the tenant fails to pay all rent accrued to the date of trial, as determined due in the judgment, within the period prescribed by the court pursuant to this subdivision.

**P05** The tenant shall, however, retain any rights conferred by Section 1174.

**P06** (b) If the court determines that there has been no substantial breach of Section 1941 of the Civil Code or of any warranty of habitability by the landlord or if the tenant fails to pay all rent accrued to the date of trial, as required by the court pursuant to subdivision (a), then judgment shall be entered in favor of the landlord, and the landlord shall be the prevailing party for the purposes of awarding costs or attorneys’ fees pursuant to any statute or the contract of the parties.

**P07** (c) As used in this section, “substantial breach” means the failure of the landlord to comply with applicable building and housing code standards which materially affect health and safety.

**P08** (d) Nothing in this section is intended to deny the tenant the right to a trial by jury.

**P09** Nothing in this section shall limit or supersede any provision of Chapter 12.75 (commencing with Section 7060) of Division 7 of Title 1 of the Government Code.
-/

/-!
## Choices made where the text is open

- "Rent accrued ... as adjusted pursuant to this subdivision": I used the reasonable rental value total as the rent required when there is a substantial breach. Should it ever exceed the contract rent, or be capped by it?
- When there is no substantial breach, the text only says the tenant must pay "all rent accrued ... as required by the court"; I used the contract rent accrued. Is that intended?
- If there is no substantial breach, the landlord wins whether or not the tenant paid (judgment for landlord under (b)). Is that right?
- The payment period (at most five days, or the Section 1013 mail period) is not checked; I rely on the header flag for whether payment was on time.
- Header gap: no field for the tenant's rights under Section 1174 (relief from forfeiture) that survive a failure to pay.
- Is a habitability defense raised on the Section 1941 basis the same as "any warranty of habitability"? I treat them as one flag.
- Whether `paymentPeriodDays` over 5 (without service by mail) changes the outcome when the tenant paid within that longer period.
-/

/-!
## Points a checker marked as unclear or missing

- rentRequiredCents gives the contract rent when there is no substantial breach. The section does not say what rent is owed in that case (P06 simply enters judgment for the landlord), so this is a modelling choice, not a counterexample.
- the payment period is not checked against the cap of 5 days or the Section 1013 mail period (P02). Only the tenantPaidWithinPeriod flag counts, so a court-set period longer than allowed cannot change the result.
- not modelled at all: repair orders and continuing jurisdiction (P03), the rent limit until repairs are done (P02(4)), costs/fees only where a statute or contract provides (P02(5), P06), Section 1174 rights (P05), jury trial (P08), Gov. Code Ch. 12.75 (P09).
-/

namespace CaliforniaLaw.CCP.S1174_2

/-- One unlawful detainer trial. Money in cents, time in days. -/
structure Case where
  /-- Proceeding involves residential premises (P01). -/
  residential : Bool := true
  /-- The proceeding is after default in payment of rent (P01). -/
  defaultInRent : Bool := true
  /-- Tenant raised as an affirmative defense breach of Civil Code 1941 or of a warranty of habitability (P01). -/
  habitabilityDefenseRaised : Bool := false
  /-- Landlord failed to comply with applicable building and housing code standards (P07). -/
  landlordFailedCodeStandards : Bool := false
  /-- Those failures materially affect health and safety (P07). -/
  materiallyAffectsHealthSafety : Bool := false
  /-- Rent accrued to the date of trial at the contract rate (P02). -/
  contractRentAccruedCents : Nat := 0
  /-- Reasonable rental value of the premises in its untenantable state, summed over the same period up to the date of trial (P02). -/
  reasonableRentalValueAccruedCents : Nat := 0
  /-- Days the court allowed for the tenant to pay after judgment (at most 5, or per Section 1013 if mailed) (P02). -/
  paymentPeriodDays : Nat := 5
  /-- The tenant paid all rent due as determined in the judgment within that period (P02, P04, P06). -/
  tenantPaidWithinPeriod : Bool := false
  deriving DecidableEq, Repr

/-- Result of the case on possession. -/
inductive Outcome where
  /-- Judgment for the landlord; landlord is prevailing party (P04, P06). -/
  | landlordWins
  /-- Possession denied to landlord; tenant is the prevailing party (P02). -/
  | tenantWins
  /-- This section does not apply (no residential rent-default case with the defense). -/
  | notCovered
  deriving DecidableEq, Repr

-- "(a) In an unlawful detainer proceeding involving residential premises after default in payment
-- of rent and in which the tenant has raised as an affirmative defense a breach of the landlord's
-- obligations under Section 1941 ... or of any warranty of habitability"
def applies (c : Case) : Bool :=
  c.residential && c.defaultInRent && c.habitabilityDefenseRaised

-- "(c) 'substantial breach' means the failure of the landlord to comply with applicable building
-- and housing code standards which materially affect health and safety."
def substantialBreach (c : Case) : Bool :=
  c.landlordFailedCodeStandards && c.materiallyAffectsHealthSafety

/-- Who wins possession and prevailing-party status. Does NOT cover amounts, repair orders, jury rights or Section 1174 rights. -/
-- "If the court finds that a substantial breach has occurred, the court ... shall deny possession
-- to the landlord and adjudge the tenant to be the prevailing party, conditioned upon the payment
-- by the tenant of the rent that has accrued ... within a reasonable period of time not exceeding
-- five days" / "The court shall, however, award possession of the premises to the landlord if the
-- tenant fails to pay all rent accrued ... within the period" / "(b) If the court determines that
-- there has been no substantial breach ... or if the tenant fails to pay all rent accrued ...
-- then judgment shall be entered in favor of the landlord, and the landlord shall be the
-- prevailing party".
-- The payment period length is not checked (the court sets it; the header flag says whether the
-- tenant paid within it).
def outcome (c : Case) : Outcome :=
  if applies c then
    if substantialBreach c && c.tenantPaidWithinPeriod then Outcome.tenantWins
    else Outcome.landlordWins
  else Outcome.notCovered

/-- Rent in cents the tenant must pay to the date of trial to keep possession: the reasonable rental value if a substantial breach exists (P02); the contract rent accrued if there is none (P06); 0 if the section does not apply. Does NOT cover costs or fees. -/
-- "(2) shall deny possession ... conditioned upon the payment by the tenant of the rent that has
-- accrued to the date of the trial as adjusted pursuant to this subdivision" and "(4) shall order
-- that the monthly rent be limited to the reasonable rental value of the premises".
def rentRequiredCents (c : Case) : Nat :=
  if applies c then
    if substantialBreach c then c.reasonableRentalValueAccruedCents
    else c.contractRentAccruedCents
  else 0

private def base : Case :=
  { habitabilityDefenseRaised := true, landlordFailedCodeStandards := true,
    materiallyAffectsHealthSafety := true, contractRentAccruedCents := 3000,
    reasonableRentalValueAccruedCents := 2000 }

#guard outcome { base with tenantPaidWithinPeriod := true } == Outcome.tenantWins
#guard outcome { base with tenantPaidWithinPeriod := false } == Outcome.landlordWins
#guard outcome { base with materiallyAffectsHealthSafety := false, tenantPaidWithinPeriod := true } == Outcome.landlordWins
#guard outcome { base with landlordFailedCodeStandards := false, tenantPaidWithinPeriod := true } == Outcome.landlordWins
#guard outcome { base with habitabilityDefenseRaised := false } == Outcome.notCovered
#guard outcome { base with residential := false } == Outcome.notCovered
#guard outcome { base with defaultInRent := false } == Outcome.notCovered
#guard rentRequiredCents base == 2000
#guard rentRequiredCents { base with materiallyAffectsHealthSafety := false } == 3000
#guard rentRequiredCents { base with habitabilityDefenseRaised := false } == 0
#guard rentRequiredCents { base with reasonableRentalValueAccruedCents := 0 } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- not residential (P01): section applies only to residential premises
#guard (outcome {residential := false, habitabilityDefenseRaised := true, landlordFailedCodeStandards := true, materiallyAffectsHealthSafety := true, tenantPaidWithinPeriod := true} == Outcome.notCovered)

-- no rent default (P01): must be after default in payment of rent
#guard (outcome {defaultInRent := false, habitabilityDefenseRaised := true, landlordFailedCodeStandards := true, materiallyAffectsHealthSafety := true, tenantPaidWithinPeriod := true} == Outcome.notCovered)

-- no habitability defense (P01): tenant must raise the defense
#guard (outcome {habitabilityDefenseRaised := false, landlordFailedCodeStandards := true, materiallyAffectsHealthSafety := true, tenantPaidWithinPeriod := true} == Outcome.notCovered)

-- substantial breach, tenant pays (P02 P07): possession denied to landlord, tenant prevails on payment
#guard (outcome {habitabilityDefenseRaised := true, landlordFailedCodeStandards := true, materiallyAffectsHealthSafety := true, tenantPaidWithinPeriod := true} == Outcome.tenantWins)

-- substantial breach, tenant fails to pay (P04 P06): tenant failed to pay accrued rent within the period
#guard (outcome {habitabilityDefenseRaised := true, landlordFailedCodeStandards := true, materiallyAffectsHealthSafety := true, tenantPaidWithinPeriod := false} == Outcome.landlordWins)

-- code failure not material, tenant pays (P06 P07): not a substantial breach, so judgment for landlord
#guard (outcome {habitabilityDefenseRaised := true, landlordFailedCodeStandards := true, materiallyAffectsHealthSafety := false, tenantPaidWithinPeriod := true} == Outcome.landlordWins)

-- material but no code failure (P06 P07): substantial breach needs a failure to comply with code standards
#guard (outcome {habitabilityDefenseRaised := true, landlordFailedCodeStandards := false, materiallyAffectsHealthSafety := true, tenantPaidWithinPeriod := true} == Outcome.landlordWins)

-- no breach at all, paid (P06): no substantial breach: judgment for landlord
#guard (outcome {habitabilityDefenseRaised := true, tenantPaidWithinPeriod := true} == Outcome.landlordWins)

-- rent: substantial breach (P02): rent adjusted to reasonable rental value in untenantable state
#guard (rentRequiredCents {habitabilityDefenseRaised := true, landlordFailedCodeStandards := true, materiallyAffectsHealthSafety := true, contractRentAccruedCents := 150000, reasonableRentalValueAccruedCents := 90000} == 90000)

-- rent: substantial breach, unpaid (P02): amount due does not depend on whether it was paid
#guard (rentRequiredCents {habitabilityDefenseRaised := true, landlordFailedCodeStandards := true, materiallyAffectsHealthSafety := true, contractRentAccruedCents := 150000, reasonableRentalValueAccruedCents := 90000, tenantPaidWithinPeriod := false} == 90000)

-- rent: not material (P06 P07): no substantial breach: contract rent
#guard (rentRequiredCents {habitabilityDefenseRaised := true, landlordFailedCodeStandards := true, materiallyAffectsHealthSafety := false, contractRentAccruedCents := 150000, reasonableRentalValueAccruedCents := 90000} == 150000)

-- rent: no breach (P06): no substantial breach: contract rent
#guard (rentRequiredCents {habitabilityDefenseRaised := true, contractRentAccruedCents := 120000, reasonableRentalValueAccruedCents := 60000} == 120000)

-- rent: not residential (P01): section does not apply
#guard (rentRequiredCents {residential := false, habitabilityDefenseRaised := true, landlordFailedCodeStandards := true, materiallyAffectsHealthSafety := true, contractRentAccruedCents := 150000, reasonableRentalValueAccruedCents := 90000} == 0)

-- rent: no defense raised (P01): section does not apply
#guard (rentRequiredCents {habitabilityDefenseRaised := false, contractRentAccruedCents := 150000, reasonableRentalValueAccruedCents := 90000} == 0)

-- rent: breach with zero rental value (P02): reasonable rental value of untenantable premises is zero
#guard (rentRequiredCents {habitabilityDefenseRaised := true, landlordFailedCodeStandards := true, materiallyAffectsHealthSafety := true, contractRentAccruedCents := 150000, reasonableRentalValueAccruedCents := 0} == 0)

end CaliforniaLaw.CCP.S1174_2
