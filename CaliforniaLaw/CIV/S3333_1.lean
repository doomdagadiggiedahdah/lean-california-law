/-!
# Civil Code § 3333.1

Status: **passed**

## The law

Stats. 1976, Ch. 1079. In force from between 1976-01-01 and 1978-01-01 (exact day not in files).

**P01** (a) In the event the defendant so elects, in an action for personal injury against a health care provider based upon professional negligence, he may introduce evidence of any amount payable as a benefit to the plaintiff as a result of the personal injury pursuant to the United States Social Security Act, any state or federal income disability or worker’s compensation act, any health, sickness or income-disability insurance, accident insurance that provides health benefits or income-disability coverage, and any contract or agreement of any group, organization, partnership, or corporation to provide, pay for, or reimburse the cost of medical,
hospital, dental, or other health care services.

**P02** Where the defendant elects to introduce such evidence, the plaintiff may introduce evidence of any amount which the plaintiff has paid or contributed to secure his right to any insurance benefits concerning which the defendant has introduced evidence.

**P03** (b) No source of collateral benefits introduced pursuant to subdivision (a) shall recover any amount against the plaintiff nor shall it be subrogated to the rights of the plaintiff against a defendant.

**P04** (c) For the purposes of this section:

**P05** (1) “Health care provider” means any person licensed or certified pursuant to Division 2 (commencing with Section 500) of the Business and Professions Code, or licensed pursuant to the Osteopathic Initiative Act, or the Chiropractic Initiative Act, or licensed pursuant to Chapter 2.5
(commencing with Section 1440) of Division 2 of the Health and Safety Code; and any clinic, health dispensary, or health facility, licensed pursuant to Division 2 (commencing with Section 1200) of the Health and Safety Code. “Health care provider” includes the legal representatives of a health care provider;

**P06** (2) “Professional negligence” means a negligent act or omission to act by a health care provider in the rendering of professional services, which act or omission is the proximate cause of a personal injury or wrongful death, provided that such services are within the scope of services for which the provider is licensed and which are not within any restriction imposed by the licensing agency or licensed hospital.
-/

/-!
## Choices made where the text is open

- P02 says the plaintiff may rebut "where the defendant elects to introduce"; I required that the defendant may introduce under (a), not merely that they elected. Please confirm.
- P02 speaks only of "insurance benefits"; I applied it to every listed source (Social Security, workers' comp, contracts), not just insurance. Please confirm.
- P03 (no recovery or subrogation by collateral sources) is not modelled because the header has no function for it.
- Header may be missing a fact: whether the defendant actually introduced the evidence (as opposed to electing).
- P05/P06 definitions (licensing, scope of license) are taken as given in the header booleans and not checked.
- Plaintiff's rebuttal for Social Security, disability/workers' compensation, or health care contract benefits: P02 speaks only of "insurance benefits", and it is unclear whether these sources count.
-/

/-!
## Points a checker marked as unclear or missing

- Whether a group or corporate contract to provide or reimburse health care (healthCareContract) counts as 'insurance benefits' under P02 is debatable, so it is not used as a counterexample.
- plaintiffMayRebut treats 'defendant elects and may introduce' as 'has introduced'. That is acceptable.
- audit 1 case 0: Narrow reading: P01 lists acts separately from 'insurance', so benefits under a disability or workers' compensation act are not 'insurance benefits' and the plaintiff cannot rebut. Broad reading: state income-disability schemes funded by employee contributions are insurance in substance, and the plaintiff here paid to secure them, so rebuttal is allowed. The words support both readings.
- audit 1 case 1: Narrow reading: P01 treats Social Security Act benefits as a category separate from 'insurance', so they are not 'insurance benefits' and rebuttal is barred. Broad reading: Social Security is contributory social insurance, and the plaintiff 'contributed' to secure the right to it, so rebuttal is allowed. Both readings are defensible.
- P03 (b), which bars recovery or subrogation by an introduced collateral source, is not modeled.
-/

namespace CaliforniaLaw.CIV.S3333_1

/-- Kind of collateral benefit source listed in P01. -/
inductive BenefitSource where
  /-- US Social Security Act benefit. -/
  | socialSecurity
  /-- State or federal income disability or worker's compensation act benefit. -/
  | disabilityOrWorkersComp
  /-- Health, sickness or income-disability insurance, or accident insurance providing health or income-disability coverage. -/
  | insurance
  /-- Contract or agreement of a group, organization, partnership or corporation to provide, pay for or reimburse medical, hospital, dental or other health care. -/
  | healthCareContract
  /-- Any other source not listed in P01. -/
  | other
  deriving DecidableEq, Repr

/-- A personal injury lawsuit and a proposed piece of collateral-benefit evidence. -/
structure Case where
  /-- True if the action is one for personal injury (P01). -/
  isPersonalInjuryAction : Bool := true
  /-- True if the defendant is a health care provider as defined in P05 (licensed person or facility, or legal representative). -/
  defendantIsHealthCareProvider : Bool := true
  /-- True if the claim is based on professional negligence as defined in P06 (negligent act in rendering professional services that proximately caused the injury or death, within the scope of the provider's license and not within a licensing restriction). One yes/no. -/
  basedOnProfessionalNegligence : Bool := true
  /-- True if the defendant elects to introduce collateral benefit evidence (P01). -/
  defendantElects : Bool := false
  /-- Source of the benefit the defendant wants to introduce (P01). -/
  source : BenefitSource := BenefitSource.insurance
  /-- True if the benefit is payable to the plaintiff as a result of the personal injury (P01). -/
  payableBecauseOfInjury : Bool := true
  /-- True if the plaintiff paid or contributed to secure the right to the benefits in question (P02). -/
  plaintiffPaidForBenefit : Bool := false
  deriving DecidableEq, Repr

/-- Whether the defendant may introduce evidence of the benefit under subdivision (a). True means allowed. Does NOT cover admissibility rules outside this section. -/
-- "In the event the defendant so elects, in an action for personal injury against a health care
-- provider based upon professional negligence, he may introduce evidence of any amount payable as
-- a benefit to the plaintiff as a result of the personal injury pursuant to the United States
-- Social Security Act, any state or federal income disability or worker's compensation act, any
-- health, sickness or income-disability insurance, accident insurance ..., and any contract or
-- agreement of any group, organization, partnership, or corporation to provide, pay for, or
-- reimburse the cost of medical, hospital, dental, or other health care services."
-- Plainest reading: every condition must hold, and the source must be one of the listed kinds.
def defendantMayIntroduce (c : Case) : Bool :=
  c.isPersonalInjuryAction && c.defendantIsHealthCareProvider && c.basedOnProfessionalNegligence
    && c.defendantElects && c.payableBecauseOfInjury && c.source != BenefitSource.other

/-- Whether the plaintiff may introduce evidence of amounts the plaintiff paid or contributed to secure the benefits (P02). True means allowed. -/
-- "Where the defendant elects to introduce such evidence, the plaintiff may introduce evidence of
-- any amount which the plaintiff has paid or contributed to secure his right to any insurance
-- benefits concerning which the defendant has introduced evidence."
-- Reading: the defendant's evidence must be allowed (we treat "elects and may introduce" as
-- "has introduced"), and the plaintiff must have paid or contributed.
def plaintiffMayRebut (c : Case) : Bool :=
  defendantMayIntroduce c && c.plaintiffPaidForBenefit

#guard defendantMayIntroduce { defendantElects := true } = true
#guard defendantMayIntroduce {} = false
#guard defendantMayIntroduce { defendantElects := true, source := BenefitSource.other } = false
#guard defendantMayIntroduce { defendantElects := true, source := BenefitSource.socialSecurity } = true
#guard defendantMayIntroduce { defendantElects := true, basedOnProfessionalNegligence := false } = false
#guard defendantMayIntroduce { defendantElects := true, defendantIsHealthCareProvider := false } = false
#guard defendantMayIntroduce { defendantElects := true, payableBecauseOfInjury := false } = false
#guard defendantMayIntroduce { defendantElects := true, isPersonalInjuryAction := false } = false
#guard plaintiffMayRebut { defendantElects := true, plaintiffPaidForBenefit := true } = true
#guard plaintiffMayRebut { defendantElects := true } = false
#guard plaintiffMayRebut { plaintiffPaidForBenefit := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- elects, insurance (P01): all conditions of (a) met
#guard (defendantMayIntroduce {defendantElects := true, source := BenefitSource.insurance} == true)

-- no election (P01): only if defendant so elects
#guard (defendantMayIntroduce {defendantElects := false} == false)

-- other source (P01): source not listed
#guard (defendantMayIntroduce {defendantElects := true, source := BenefitSource.other} == false)

-- social security (P01): listed source
#guard (defendantMayIntroduce {defendantElects := true, source := BenefitSource.socialSecurity} == true)

-- disability or workers comp (P01): listed source
#guard (defendantMayIntroduce {defendantElects := true, source := BenefitSource.disabilityOrWorkersComp} == true)

-- health care contract (P01): listed source
#guard (defendantMayIntroduce {defendantElects := true, source := BenefitSource.healthCareContract} == true)

-- defendant not health care provider (P01 P05): action must be against a health care provider
#guard (defendantMayIntroduce {defendantElects := true, defendantIsHealthCareProvider := false} == false)

-- not professional negligence (P01 P06): action must be based on professional negligence
#guard (defendantMayIntroduce {defendantElects := true, basedOnProfessionalNegligence := false} == false)

-- not personal injury action (P01): action must be for personal injury
#guard (defendantMayIntroduce {defendantElects := true, isPersonalInjuryAction := false} == false)

-- benefit not payable because of injury (P01): benefit must be payable as a result of the personal injury
#guard (defendantMayIntroduce {defendantElects := true, payableBecauseOfInjury := false} == false)

-- plaintiff paid for insurance, defendant introduced (P02): plaintiff may introduce amounts paid to secure insurance benefits
#guard (plaintiffMayRebut {defendantElects := true, source := BenefitSource.insurance, plaintiffPaidForBenefit := true} == true)

-- plaintiff did not pay (P02): nothing paid or contributed
#guard (plaintiffMayRebut {defendantElects := true, source := BenefitSource.insurance, plaintiffPaidForBenefit := false} == false)

-- defendant did not elect (P02): right arises only where defendant elects to introduce
#guard (plaintiffMayRebut {defendantElects := false, source := BenefitSource.insurance, plaintiffPaidForBenefit := true} == false)

-- rebuttal where defendant not health care provider (P01 P02): defendant could not introduce such evidence under (a)
#guard (plaintiffMayRebut {defendantElects := true, defendantIsHealthCareProvider := false, source := BenefitSource.insurance, plaintiffPaidForBenefit := true} == false)

-- rebuttal for unlisted source (P01 P02): no such evidence introducible under (a)
#guard (plaintiffMayRebut {defendantElects := true, source := BenefitSource.other, plaintiffPaidForBenefit := true} == false)

end CaliforniaLaw.CIV.S3333_1
