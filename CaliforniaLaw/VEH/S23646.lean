/-!
# Vehicle Code § 23646

Status: **passed**

## The law

Stats. 2017, Ch. 485, Sec. 31 (SB 611, 2017-18 session). In force from 2018-01-01.

**P01** (a) Each county alcohol program administrator or the administrator’s designee shall develop, implement, operate, and administer an alcohol and drug problem assessment program pursuant to this article for each person described in subdivision (b).

**P02** The alcohol and drug problem assessment program may include a referral and client tracking component.

**P03** (b) (1) The court shall order a person to participate in an alcohol and drug problem assessment program pursuant to this section and Sections 23647 to 23649, inclusive, and the related regulations of the State Department of Health Care Services, if the person was convicted of a violation of Section 23152 or 23153 that occurred within 10 years of a separate violation of Section 23152 or 23153 that
resulted in a conviction.

**P04** (2) A court may order a person convicted of a violation of Section 23152 or 23153 to attend an alcohol and drug problem assessment program pursuant to this article.

**P05** (3) The court shall order a person convicted of a violation of Section 23152 or 23153 who has previously been convicted of a violation of Section 23152 or 23153 that occurred more than 10 years ago, or has been previously convicted of a violation of subdivision (f) of Section 647 of the Penal Code, to attend and complete an alcohol and drug problem assessment program under this article.

**P06** In order to determine whether a previous conviction for a violation occurring more than 10 years ago exists, the court shall rely on state summary criminal history information, local summary history information, or records made available to the judge through the district attorney.

**P07** (c) The State Department of Health Care Services shall establish minimum specifications for alcohol and other drug problem assessments and reports.
-/

/-!
## Choices made where the text is open

- A gap of exactly 10 years between violations: (b)(1) says "within 10 years" and (b)(3) says "more than 10 years ago". Which applies at exactly 10 years is left to the caller's fields; both lead to mustOrder here, so the result is the same.
- (b)(1) does not say which violation is earlier; the header treats it as one yes/no field.
- (b)(2) "may order" is read as applying to every conviction not covered by a mandatory case.
- (b)(3) requires "attend and complete"; (b)(1) only "participate". The Order type does not distinguish them.
- The 647(f) prior has no 10-year limit in the text; modelled as applying at any age.
- The sources the court must rely on (P06) are not modelled.
-/

/-!
## Points a checker marked as unclear or missing

- P03 orders 'participate', while P05 orders 'attend and complete'. The model merges both into mustOrder. The section gives both as mandatory, so the shall/may/none result is correct, although the model does not keep the difference in content.
- P03 measures 'within 10 years' between the current violation and the separate prior violation. P05 measures 'more than 10 years ago', apparently from now. The two windows can overlap or leave gaps, but both are given as Bool facts, and either one makes the order mandatory, so the result is unaffected.
-/

namespace CaliforniaLaw.VEH.S23646

/-- Whether the court must or may order assessment program participation. -/
inductive Order where
  /-- The court shall order participation. -/
  | mustOrder
  /-- The court may, but need not, order participation. -/
  | mayOrder
  /-- The section gives no ordering authority. -/
  | none
  deriving DecidableEq, Repr

/-- A defendant's situation under VEH 23646. -/
structure Case where
  /-- P03-P05: the person was convicted of a violation of Vehicle Code Section 23152 or 23153 in the current case. -/
  convictedNow : Bool := false
  /-- P03: the current violation occurred within 10 years of a separate violation of 23152 or 23153 that resulted in a conviction. -/
  priorViolationWithin10Years : Bool := false
  /-- P05: the person was previously convicted of a 23152 or 23153 violation that occurred more than 10 years ago. -/
  priorViolationOver10YearsAgo : Bool := false
  /-- P05: the person was previously convicted of a violation of Penal Code Section 647(f). -/
  priorPC647fConviction : Bool := false
  deriving DecidableEq, Repr

-- Whether the court must, may, or cannot order the person into an alcohol and drug problem
-- assessment program: mustOrder if convicted and any prior listed in P03 or P05; otherwise mayOrder if convicted; none if not convicted.
-- Does NOT cover county program duties or Department specifications.
/-
(b)(1) "The court shall order a person to participate in an alcohol and drug problem assessment
program ... if the person was convicted of a violation of Section 23152 or 23153 that occurred
within 10 years of a separate violation of Section 23152 or 23153 that resulted in a conviction."
(b)(2) "A court may order a person convicted of a violation of Section 23152 or 23153 to attend ..."
(b)(3) "The court shall order a person convicted of a violation of Section 23152 or 23153 who has
previously been convicted of a violation of Section 23152 or 23153 that occurred more than 10 years
ago, or has been previously convicted of a violation of subdivision (f) of Section 647 of the Penal Code,
to attend and complete an alcohol and drug problem assessment program under this article."
-/
def courtOrder (c : Case) : Order :=
  if !c.convictedNow then Order.none
  else if c.priorViolationWithin10Years || c.priorViolationOver10YearsAgo || c.priorPC647fConviction
  then Order.mustOrder
  else Order.mayOrder

#guard courtOrder ({} : Case) == Order.none
#guard courtOrder ({ convictedNow := true } : Case) == Order.mayOrder
#guard courtOrder ({ convictedNow := true, priorViolationWithin10Years := true } : Case) == Order.mustOrder
#guard courtOrder ({ convictedNow := true, priorViolationOver10YearsAgo := true } : Case) == Order.mustOrder
#guard courtOrder ({ convictedNow := true, priorPC647fConviction := true } : Case) == Order.mustOrder
#guard courtOrder ({ convictedNow := false, priorViolationWithin10Years := true } : Case) == Order.none
#guard courtOrder ({ convictedNow := false, priorPC647fConviction := true } : Case) == Order.none
#guard courtOrder ({ convictedNow := false, priorViolationOver10YearsAgo := true } : Case) == Order.none
#guard courtOrder ({ convictedNow := true, priorViolationWithin10Years := true, priorViolationOver10YearsAgo := true, priorPC647fConviction := true } : Case) == Order.mustOrder

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- default (P03 P04): not convicted
#guard (courtOrder {} == Order.none)

-- convicted, no priors (P04): court may order
#guard (courtOrder {convictedNow := true} == Order.mayOrder)

-- convicted, prior within 10 years (P03): (b)(1) shall
#guard (courtOrder {convictedNow := true, priorViolationWithin10Years := true} == Order.mustOrder)

-- convicted, prior over 10 years (P05): (b)(3) shall
#guard (courtOrder {convictedNow := true, priorViolationOver10YearsAgo := true} == Order.mustOrder)

-- convicted, prior 647(f) (P05): (b)(3) shall
#guard (courtOrder {convictedNow := true, priorPC647fConviction := true} == Order.mustOrder)

-- convicted, all priors (P03 P05): shall
#guard (courtOrder {convictedNow := true, priorViolationWithin10Years := true, priorViolationOver10YearsAgo := true, priorPC647fConviction := true} == Order.mustOrder)

-- convicted, over10 and 647f (P05): shall
#guard (courtOrder {convictedNow := true, priorViolationOver10YearsAgo := true, priorPC647fConviction := true} == Order.mustOrder)

-- not convicted, prior within 10 (P03): requires current conviction
#guard (courtOrder {priorViolationWithin10Years := true} == Order.none)

-- not convicted, prior over 10 (P05): requires current conviction
#guard (courtOrder {priorViolationOver10YearsAgo := true} == Order.none)

-- not convicted, 647f (P05): requires current conviction
#guard (courtOrder {priorPC647fConviction := true} == Order.none)

-- not convicted, all priors (P03 P05): requires current conviction
#guard (courtOrder {priorViolationWithin10Years := true, priorViolationOver10YearsAgo := true, priorPC647fConviction := true} == Order.none)

-- convicted, within10 not may (P03): mandatory, not discretionary
#guard (decide (courtOrder {convictedNow := true, priorViolationWithin10Years := true} ≠ Order.mayOrder))

end CaliforniaLaw.VEH.S23646
