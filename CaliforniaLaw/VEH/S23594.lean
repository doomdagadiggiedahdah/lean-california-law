/-!
# Vehicle Code § 23594

Status: **passed**

## The law

Stats. 1998, Ch. 118, Sec. 84 (SB 1186, 1997-98 session). In force from 1999-07-01.

**P01** (a) Except as provided in subdivision (b), the interest of any registered owner of a motor vehicle that has been used in the commission of a violation of Section 23152 or 23153 for which the owner was convicted, is subject to impoundment as provided in this section.

**P02** Upon conviction, the court may order the vehicle impounded at the registered owner’s expense for not less than one nor more than 30 days.

**P03** If the offense occurred within five
years of a prior offense which resulted in conviction of a violation of Section 23152 or 23153, the prior conviction shall also be charged in the accusatory pleading and if admitted or found to be true by the jury upon a jury trial or by the court upon a court trial, the court shall, except in an unusual case where the interests of justice would best be served by not ordering impoundment, order the vehicle impounded at the registered owner’s expense for not less than one nor more than 30 days.

**P04** If the offense occurred within five years of two or more prior offenses which resulted in convictions of violations of Section 23152 or 23153, the prior convictions shall also be charged in the accusatory pleading and if admitted or found to be true by the jury upon a jury trial or by the court upon a court trial, the court shall, except in an unusual case where the interests of justice would best be served by not ordering impoundment, order the vehicle impounded at the
registered owner’s expense for not less than one nor more than 90 days.

**P05** For the purposes of this section, the court may consider in the interests of justice factors such as whether impoundment of the vehicle would result in a loss of employment of the offender or the offender’s family, impair the ability of the offender or the offender’s family to attend school or obtain medical care, result in the loss of the vehicle because of inability to pay impoundment fees, or unfairly infringe upon community property rights or any other facts the court finds relevant.

**P06** When no impoundment is ordered in an unusual case pursuant to this section, the court shall specify on the record and shall enter in the minutes the circumstances indicating that the interests of justice would best be served by that disposition.

**P07** (b) No vehicle which may be lawfully driven on the highway with a class C or class M driver’s license,
as specified in Section 12804.9, is subject to impoundment under this section if there is a community property interest in the vehicle owned by a person other than the defendant and the vehicle is the sole vehicle available to the defendant’s immediate family which may be operated on the highway with a class C or class M driver’s license.
-/

/-!
## Choices made where the text is open

- P07 exemption: I read the three conditions (drivable with class C or M, community interest of another person, sole family vehicle) as all required together, per "and".
- P03-P04: whether an "unusual case" exists is left to the court (P05); the rules only say impoundment is mandatory unless the court finds one.
- P02: for no proven priors the court "may" order 1 to 30 days; the rules give only the maximum. The one-day minimum is not encoded.
- P03-P04 "within five years of a prior offense": the header supplies a count of qualifying priors already filtered for this, so the five-year computation is not modelled.
-/

namespace CaliforniaLaw.VEH.S23594

/-- Facts about one case under Vehicle Code 23594 (impound after DUI conviction). -/
structure Case where
  /-- P01: the vehicle was used in a violation of Section 23152 or 23153. -/
  usedInViolation : Bool := false
  /-- P01: the registered owner was convicted of that violation. -/
  ownerConvicted : Bool := false
  /-- P03-P04: number of prior convictions of Section 23152 or 23153 for offenses within five years before this offense, that were charged in the accusatory pleading and admitted or found true. -/
  provenPriorsWithinFiveYears : Nat := 0
  /-- P07: the vehicle may lawfully be driven with a class C or class M license. -/
  drivableWithClassCOrM : Bool := false
  /-- P07: a person other than the defendant owns a community property interest in the vehicle. -/
  communityInterestOfOther : Bool := false
  /-- P07: the vehicle is the sole vehicle available to the defendant's immediate family that can be operated on the highway with a class C or class M license. -/
  soleFamilyVehicle : Bool := false
  deriving DecidableEq, Repr

/- "(b) No vehicle which may be lawfully driven on the highway with a class C or class M driver's
license ... is subject to impoundment under this section if there is a community property interest
in the vehicle owned by a person other than the defendant and the vehicle is the sole vehicle
available to the defendant's immediate family ..."
"the interest of any registered owner of a motor vehicle that has been used in the commission of a
violation of Section 23152 or 23153 for which the owner was convicted, is subject to impoundment" -/
def subjectToImpoundment (c : Case) : Bool :=
  c.usedInViolation && c.ownerConvicted &&
    !(c.drivableWithClassCOrM && c.communityInterestOfOther && c.soleFamilyVehicle)

/-- Maximum number of days the court may order the vehicle impounded (30 for none or one proven prior, 90 for two or more proven priors). 0 if the vehicle is not subject to impoundment (no conviction, or the P07 exemption applies). Does NOT cover whether the court actually orders it, or the unusual-case exception. -/
/- "for not less than one nor more than 30 days" (none or one prior);
"within five years of two or more prior offenses ... not less than one nor more than 90 days" -/
def maxImpoundDays (c : Case) : Nat :=
  if subjectToImpoundment c then
    (if c.provenPriorsWithinFiveYears ≥ 2 then 90 else 30)
  else 0

/-- True if the court must order impoundment (at least 1 day) unless it finds an unusual case where the interests of justice favor none: the vehicle is subject to impoundment and there is at least one proven prior. False otherwise. Does NOT decide whether an unusual case exists. -/
/- "the court shall, except in an unusual case where the interests of justice would best be served by
not ordering impoundment, order the vehicle impounded" -/
def impoundMandatory (c : Case) : Bool :=
  subjectToImpoundment c && decide (c.provenPriorsWithinFiveYears ≥ 1)

-- Tests
#guard maxImpoundDays { usedInViolation := true, ownerConvicted := true } = 30
#guard maxImpoundDays { usedInViolation := true, ownerConvicted := true, provenPriorsWithinFiveYears := 1 } = 30
#guard maxImpoundDays { usedInViolation := true, ownerConvicted := true, provenPriorsWithinFiveYears := 2 } = 90
#guard maxImpoundDays { usedInViolation := true, ownerConvicted := true, provenPriorsWithinFiveYears := 5 } = 90
#guard maxImpoundDays { usedInViolation := true, ownerConvicted := false } = 0
#guard maxImpoundDays { usedInViolation := false, ownerConvicted := true } = 0
#guard maxImpoundDays { usedInViolation := true, ownerConvicted := true, drivableWithClassCOrM := true, communityInterestOfOther := true, soleFamilyVehicle := true } = 0
#guard maxImpoundDays { usedInViolation := true, ownerConvicted := true, drivableWithClassCOrM := true, communityInterestOfOther := true, soleFamilyVehicle := false } = 30
#guard maxImpoundDays { usedInViolation := true, ownerConvicted := true, drivableWithClassCOrM := false, communityInterestOfOther := true, soleFamilyVehicle := true } = 30
#guard impoundMandatory { usedInViolation := true, ownerConvicted := true, provenPriorsWithinFiveYears := 0 } = false
#guard impoundMandatory { usedInViolation := true, ownerConvicted := true, provenPriorsWithinFiveYears := 1 } = true
#guard impoundMandatory { usedInViolation := true, ownerConvicted := false, provenPriorsWithinFiveYears := 1 } = false
#guard impoundMandatory { usedInViolation := true, ownerConvicted := true, provenPriorsWithinFiveYears := 2, drivableWithClassCOrM := true, communityInterestOfOther := true, soleFamilyVehicle := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no priors (P01 P02): 1 to 30 days
#guard (maxImpoundDays { usedInViolation := true, ownerConvicted := true, provenPriorsWithinFiveYears := 0 } == 30)

-- one prior (P03): one prior, up to 30 days
#guard (maxImpoundDays { usedInViolation := true, ownerConvicted := true, provenPriorsWithinFiveYears := 1 } == 30)

-- two priors (P04): two or more priors, up to 90 days
#guard (maxImpoundDays { usedInViolation := true, ownerConvicted := true, provenPriorsWithinFiveYears := 2 } == 90)

-- three priors (P04): two or more priors
#guard (maxImpoundDays { usedInViolation := true, ownerConvicted := true, provenPriorsWithinFiveYears := 3 } == 90)

-- owner not convicted (P01): owner must be convicted
#guard (maxImpoundDays { usedInViolation := true, ownerConvicted := false, provenPriorsWithinFiveYears := 2 } == 0)

-- vehicle not used in violation (P01): vehicle must be used in the violation
#guard (maxImpoundDays { usedInViolation := false, ownerConvicted := true } == 0)

-- exemption applies (P07): community property sole family vehicle exempt
#guard (maxImpoundDays { usedInViolation := true, ownerConvicted := true, provenPriorsWithinFiveYears := 2, drivableWithClassCOrM := true, communityInterestOfOther := true, soleFamilyVehicle := true } == 0)

-- exemption: not sole vehicle (P07): exemption needs sole vehicle
#guard (maxImpoundDays { usedInViolation := true, ownerConvicted := true, provenPriorsWithinFiveYears := 2, drivableWithClassCOrM := true, communityInterestOfOther := true, soleFamilyVehicle := false } == 90)

-- exemption: no community interest (P07): exemption needs other's community interest
#guard (maxImpoundDays { usedInViolation := true, ownerConvicted := true, drivableWithClassCOrM := true, communityInterestOfOther := false, soleFamilyVehicle := true } == 30)

-- exemption: not class C/M vehicle (P07): exemption only for class C/M vehicles
#guard (maxImpoundDays { usedInViolation := true, ownerConvicted := true, provenPriorsWithinFiveYears := 1, drivableWithClassCOrM := false, communityInterestOfOther := true, soleFamilyVehicle := true } == 30)

-- defaults (P01): no conviction
#guard (maxImpoundDays {} == 0)

-- mandatory: no priors (P02 P03): court may, not shall, with no prior
#guard (impoundMandatory { usedInViolation := true, ownerConvicted := true, provenPriorsWithinFiveYears := 0 } == false)

-- mandatory: one prior (P03): shall impound with one prior
#guard (impoundMandatory { usedInViolation := true, ownerConvicted := true, provenPriorsWithinFiveYears := 1 } == true)

-- mandatory: two priors (P04): shall impound with two priors
#guard (impoundMandatory { usedInViolation := true, ownerConvicted := true, provenPriorsWithinFiveYears := 2 } == true)

-- mandatory: exempt vehicle (P07): not subject to impoundment
#guard (impoundMandatory { usedInViolation := true, ownerConvicted := true, provenPriorsWithinFiveYears := 2, drivableWithClassCOrM := true, communityInterestOfOther := true, soleFamilyVehicle := true } == false)

-- mandatory: not convicted (P01): owner must be convicted
#guard (impoundMandatory { usedInViolation := true, ownerConvicted := false, provenPriorsWithinFiveYears := 1 } == false)

-- mandatory: partial exemption (P03 P07): exemption not fully met
#guard (impoundMandatory { usedInViolation := true, ownerConvicted := true, provenPriorsWithinFiveYears := 1, drivableWithClassCOrM := true, communityInterestOfOther := true, soleFamilyVehicle := false } == true)

-- mandatory: not used in violation (P01): vehicle not used
#guard (impoundMandatory { usedInViolation := false, ownerConvicted := true, provenPriorsWithinFiveYears := 2 } == false)

end CaliforniaLaw.VEH.S23594
