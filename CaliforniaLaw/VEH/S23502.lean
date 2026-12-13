/-!
# Vehicle Code § 23502

Status: **passed**

## The law

Stats. 2007, Ch. 747, Sec. 32 (AB 678, 2007-08 session). In force from 2008-01-01.

**P01** (a) Notwithstanding any other provision of law, if a person who is at least 18 years of age is convicted of a first violation of Section 23140, in addition to any penalties, the court shall order the person to attend a program licensed under Section 11836 of the Health and Safety Code, subject to a fee schedule developed under paragraph (2) of subdivision (b) of Section 11837.4 of the Health and Safety Code.

**P02** (b) The attendance in a licensed driving-under-the-influence
program required under subdivision (a) shall be as follows:

**P03** (1) If, within 10 years of the current violation of Section 23140, the person has not been convicted of a separate violation of Section 23140, 23152, or 23153, or of Section 23103, with a plea of guilty under Section 23103.5, or of Section 655 of the Harbors and Navigation Code, or of Section 191.5 of, or subdivision (a) of Section 192.5 of, the Penal Code, the person shall complete, at a minimum, the education component of that licensed driving-under-the-influence program.

**P04** (2) If the person does not meet the requirements of paragraph (1), the person shall complete, at a minimum, the program described in paragraph (1) of subdivision (c) of Section 11837 of the Health and Safety Code.

**P05** (c) The person’s privilege to operate a motor vehicle shall be suspended by
the department as required under Section 13352.6, and the court shall require the person to surrender his or her driver’s license to the court in accordance with Section 13550.

**P06** (d) The court shall advise the person at the time of sentencing that the driving privilege will not be restored until the person has provided the department with proof satisfactory to the department that the person has successfully completed the driving-under-the-influence program required under this section.
-/

/-!
## Choices made where the text is open

- "First violation" of 23140 is in tension with (b)(1)/(b)(2) counting a prior separate 23140 conviction. Does "first violation" mean first within the 10 years, or ever? The header supplies convictedFirstViolation23140 as a given fact and the rules take it as given.
- In P03 the "plea of guilty under Section 23103.5" qualifier could attach only to 23103 or to the whole list; the header splits it into separate flags and each is treated as an independent prior.
- "Within 10 years of the current violation" is taken as already computed in the header flags.
- P01 "subject to a fee schedule" is not modelled; fees are outside the signature.
- P05 suspension is modelled as applying whenever the (a) order applies.
- P06 (advisement at sentencing) is not modelled; there is no fact for it.
-/

/-!
## Points a checker marked as unclear or missing

- the 10-year window is folded into the prior-conviction Bools, so the exactly-10-years and older-than-10-years limits cannot be tested. A 23103 conviction without a 23103.5 plea, and PC 192.5 subdivisions other than (a), have no fields. They are correctly not counted only because they cannot be expressed.
- the P06 advisement at sentencing and the fee schedule in P01 are not modeled.
-/

namespace CaliforniaLaw.VEH.S23502

/-- Facts about a person convicted under Vehicle Code 23140. -/
structure Case where
  /-- P01: the person's age in whole years at conviction. -/
  ageYears : Nat := 0
  /-- P01: the person is convicted of a first violation of Section 23140. -/
  convictedFirstViolation23140 : Bool := false
  /-- P03: within 10 years of the current violation, the person was convicted of a separate violation of 23140, 23152, or 23153. -/
  priorVehicleConviction10y : Bool := false
  /-- P03: within 10 years, convicted of Section 23103 with a plea of guilty under Section 23103.5. -/
  prior23103Plea10y : Bool := false
  /-- P03: within 10 years, convicted under Harbors and Navigation Code 655. -/
  priorHarborsNav655Conviction10y : Bool := false
  /-- P03: within 10 years, convicted under Penal Code 191.5 or 192.5(a). -/
  priorPenalCode191or192Conviction10y : Bool := false
  deriving DecidableEq, Repr

/-- What licensed DUI program attendance the court must order. -/
inductive ProgramOrder where
  /-- No order under this section applies. -/
  | none
  /-- At minimum the education component of the licensed program (P03). -/
  | educationComponent
  /-- At minimum the program in H&S Code 11837(c)(1) (P04). -/
  | fullProgram
  deriving DecidableEq, Repr

/-- Helper: the (a) order applies: at least 18 and convicted of a first violation of 23140. -/
-- "if a person who is at least 18 years of age is convicted of a first violation of
-- Section 23140, ... the court shall order the person to attend a program"
def orderApplies (c : Case) : Bool :=
  c.ageYears >= 18 && c.convictedFirstViolation23140

/-- Helper: any listed separate conviction within 10 years. -/
-- "has not been convicted of a separate violation of Section 23140, 23152, or 23153, or of
-- Section 23103, with a plea of guilty under Section 23103.5, or of Section 655 of the
-- Harbors and Navigation Code, or of Section 191.5 of, or subdivision (a) of Section 192.5
-- of, the Penal Code" -- any one of these counts as a prior.
def hasListedPrior (c : Case) : Bool :=
  c.priorVehicleConviction10y || c.prior23103Plea10y
    || c.priorHarborsNav655Conviction10y || c.priorPenalCode191or192Conviction10y

/-- The minimum program the court must order under (a) and (b) (P01-P04). Does NOT cover fees, suspension or license surrender. -/
-- (b)(1): no listed prior within 10 years -> at minimum the education component.
-- (b)(2): "If the person does not meet the requirements of paragraph (1)" -> full program.
def requiredProgram (c : Case) : ProgramOrder :=
  if orderApplies c then
    if hasListedPrior c then ProgramOrder.fullProgram else ProgramOrder.educationComponent
  else ProgramOrder.none

/-- True when the person's driving privilege is to be suspended and license surrendered under (c) (P05); applies when the (a) order applies. -/
-- "The person's privilege to operate a motor vehicle shall be suspended by the department ...
-- and the court shall require the person to surrender his or her driver's license"
def privilegeSuspended (c : Case) : Bool :=
  orderApplies c

#guard requiredProgram { ageYears := 18, convictedFirstViolation23140 := true } = ProgramOrder.educationComponent
#guard requiredProgram { ageYears := 17, convictedFirstViolation23140 := true } = ProgramOrder.none
#guard requiredProgram { ageYears := 30, convictedFirstViolation23140 := false } = ProgramOrder.none
#guard requiredProgram { ageYears := 30, convictedFirstViolation23140 := true, priorVehicleConviction10y := true } = ProgramOrder.fullProgram
#guard requiredProgram { ageYears := 30, convictedFirstViolation23140 := true, prior23103Plea10y := true } = ProgramOrder.fullProgram
#guard requiredProgram { ageYears := 30, convictedFirstViolation23140 := true, priorHarborsNav655Conviction10y := true } = ProgramOrder.fullProgram
#guard requiredProgram { ageYears := 30, convictedFirstViolation23140 := true, priorPenalCode191or192Conviction10y := true } = ProgramOrder.fullProgram
#guard requiredProgram { ageYears := 19, convictedFirstViolation23140 := true } = ProgramOrder.educationComponent
#guard privilegeSuspended { ageYears := 18, convictedFirstViolation23140 := true } = true
#guard privilegeSuspended { ageYears := 17, convictedFirstViolation23140 := true } = false
#guard privilegeSuspended { ageYears := 40 } = false
#guard privilegeSuspended { ageYears := 40, convictedFirstViolation23140 := true, priorVehicleConviction10y := true } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- age 18, first violation, no priors (P01 P03): at least 18 and no priors within 10 years: education component
#guard (requiredProgram {ageYears := 18, convictedFirstViolation23140 := true} == ProgramOrder.educationComponent)

-- age 17, first violation (P01): under 18, section does not apply
#guard (requiredProgram {ageYears := 17, convictedFirstViolation23140 := true} == ProgramOrder.none)

-- age 19, first violation, no priors (P01 P03): over 18
#guard (requiredProgram {ageYears := 19, convictedFirstViolation23140 := true} == ProgramOrder.educationComponent)

-- age 30, not convicted (P01): requires conviction of first violation of 23140
#guard (requiredProgram {ageYears := 30, convictedFirstViolation23140 := false} == ProgramOrder.none)

-- prior 23140/23152/23153 (P01 P04): does not meet (b)(1), so (b)(2)
#guard (requiredProgram {ageYears := 20, convictedFirstViolation23140 := true, priorVehicleConviction10y := true} == ProgramOrder.fullProgram)

-- prior 23103 with 23103.5 plea (P01 P04): listed prior
#guard (requiredProgram {ageYears := 20, convictedFirstViolation23140 := true, prior23103Plea10y := true} == ProgramOrder.fullProgram)

-- prior Harbors and Navigation 655 (P01 P04): listed prior
#guard (requiredProgram {ageYears := 20, convictedFirstViolation23140 := true, priorHarborsNav655Conviction10y := true} == ProgramOrder.fullProgram)

-- prior Penal Code 191.5 / 192.5(a) (P01 P04): listed prior
#guard (requiredProgram {ageYears := 20, convictedFirstViolation23140 := true, priorPenalCode191or192Conviction10y := true} == ProgramOrder.fullProgram)

-- age 18 with prior (P01 P04): age limit met exactly, prior present
#guard (requiredProgram {ageYears := 18, convictedFirstViolation23140 := true, priorVehicleConviction10y := true} == ProgramOrder.fullProgram)

-- age 17 with prior (P01): under 18, no order under this section
#guard (requiredProgram {ageYears := 17, convictedFirstViolation23140 := true, priorVehicleConviction10y := true} == ProgramOrder.none)

-- several priors (P04): does not meet (b)(1)
#guard (requiredProgram {ageYears := 40, convictedFirstViolation23140 := true, priorVehicleConviction10y := true, priorHarborsNav655Conviction10y := true} == ProgramOrder.fullProgram)

-- suspension age 18 convicted (P05): (c) applies to person under (a)
#guard (privilegeSuspended {ageYears := 18, convictedFirstViolation23140 := true} == true)

-- suspension age 17 (P05): (a) does not apply
#guard (privilegeSuspended {ageYears := 17, convictedFirstViolation23140 := true} == false)

-- suspension age 19 (P05): (a) applies
#guard (privilegeSuspended {ageYears := 19, convictedFirstViolation23140 := true} == true)

-- suspension not convicted (P05): (a) does not apply
#guard (privilegeSuspended {ageYears := 25, convictedFirstViolation23140 := false} == false)

-- suspension with prior (P05): (c) applies regardless of program level
#guard (privilegeSuspended {ageYears := 25, convictedFirstViolation23140 := true, priorVehicleConviction10y := true} == true)

end CaliforniaLaw.VEH.S23502
