/-!
# Code of Civil Procedure § 116.870

Status: **passed**

## The law

Stats. 2015, Ch. 451, Sec. 2 (SB 491, 2015-16 session). In force from 2017-01-01.

**P01** (a) Sections 16250 to 16381, inclusive, of the Vehicle Code, regarding the suspension of the judgment debtor’s privilege to operate a motor vehicle for failing to satisfy a judgment, apply if the judgment (1) was for damage to property in excess of one thousand dollars ($1,000) or for bodily injury to, or death of, a person in any amount, and (2) resulted from the operation of a motor vehicle upon a
California highway by the defendant, or by any other person for whose conduct the defendant was liable, unless the liability resulted from the defendant’s signing the application of a minor for a driver’s license.

**P02** (b) This section shall become operative on January 1, 2017.
-/

/-!
## Choices made where the text is open

- P01: the "unless the liability resulted from the defendant's signing the application of a minor" could attach only to the "any other person for whose conduct the defendant was liable" part or to the whole of (2). Since the exception only matters for liability for another's conduct, I applied it as removing the case entirely whenever the field is true. Confirm.
- P02: the section is operative on 2017-01-01; I treat the as-of date on or after that day as operative and say nothing about judgments entered before then.
- Whether a judgment entered before January 1, 2017 is covered when the question is asked after that date; the section does not say whether it reaches earlier judgments.
- Whether "liability resulted from signing the minor's application" excludes the case when the defendant was also liable on another basis (e.g. also the owner of the vehicle).
-/

/-!
## Points a checker marked as unclear or missing

- the 'unless' clause (liability from signing a minor's license application) removes the case entirely. When that flag is true the defendant was not personally the driver, so this is a fair reading.
-/

namespace CaliforniaLaw.CCP.S116_870

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 2017
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about a judgment and whether the Vehicle Code license-suspension provisions apply to it. Money in cents. -/
structure Case where
  /-- P02: the date on which the question is asked; the section is operative on 2017-01-01. -/
  asOfDate : Date := {}
  /-- P01(a)(1): amount of the judgment awarded for damage to property, in cents. -/
  propertyDamageJudgmentCents : Nat := 0
  /-- P01(a)(1): the judgment was for bodily injury to, or death of, a person (any amount). -/
  bodilyInjuryOrDeath : Bool := false
  /-- P01(a)(2): the judgment resulted from operation of a motor vehicle upon a California highway. -/
  fromMotorVehicleOnCaliforniaHighway : Bool := false
  /-- P01(a)(2): the operator was the defendant or another person for whose conduct the defendant was liable. -/
  operatorWasDefendantOrPersonDefendantLiableFor : Bool := false
  /-- P01(a)(2): the defendant's liability resulted from the defendant's signing a minor's application for a driver's license. -/
  liabilityFromSigningMinorLicenseApplication : Bool := false
  deriving DecidableEq, Repr

/-- Helper: a date as a comparable number yyyymmdd. -/
def dateKey (d : Date) : Nat := d.year * 10000 + d.month * 100 + d.day

/-- True if Vehicle Code sections 16250 to 16381 (suspension of the judgment debtor's driving privilege for not satisfying a judgment) apply to the judgment. Does NOT cover whether the suspension is actually ordered or lifted. -/
-- P01: "apply if the judgment (1) was for damage to property in excess of one thousand dollars ($1,000) or for bodily injury to, or death of, a person in any amount, and (2) resulted from the operation of a motor vehicle upon a California highway by the defendant, or by any other person for whose conduct the defendant was liable, unless the liability resulted from the defendant's signing the application of a minor for a driver's license."
-- "unless" is read as removing the whole case when the liability came from signing a minor's license application.
-- P02: "This section shall become operative on January 1, 2017."
def vehicleCodeSuspensionApplies (c : Case) : Bool :=
  decide (20170101 ≤ dateKey c.asOfDate)
    && (decide (100000 < c.propertyDamageJudgmentCents) || c.bodilyInjuryOrDeath)
    && c.fromMotorVehicleOnCaliforniaHighway
    && c.operatorWasDefendantOrPersonDefendantLiableFor
    && !c.liabilityFromSigningMinorLicenseApplication

def base : Case :=
  { bodilyInjuryOrDeath := true, fromMotorVehicleOnCaliforniaHighway := true,
    operatorWasDefendantOrPersonDefendantLiableFor := true }

#guard vehicleCodeSuspensionApplies {} == false
#guard vehicleCodeSuspensionApplies base == true
#guard vehicleCodeSuspensionApplies { base with asOfDate := Date.mk 2016 12 31 } == false
#guard vehicleCodeSuspensionApplies { base with asOfDate := Date.mk 2017 1 1 } == true
#guard vehicleCodeSuspensionApplies { base with bodilyInjuryOrDeath := false, propertyDamageJudgmentCents := 100000 } == false
#guard vehicleCodeSuspensionApplies { base with bodilyInjuryOrDeath := false, propertyDamageJudgmentCents := 100001 } == true
#guard vehicleCodeSuspensionApplies { base with bodilyInjuryOrDeath := false, propertyDamageJudgmentCents := 99999 } == false
#guard vehicleCodeSuspensionApplies { base with propertyDamageJudgmentCents := 1 } == true
#guard vehicleCodeSuspensionApplies { base with fromMotorVehicleOnCaliforniaHighway := false } == false
#guard vehicleCodeSuspensionApplies { base with operatorWasDefendantOrPersonDefendantLiableFor := false } == false
#guard vehicleCodeSuspensionApplies { base with liabilityFromSigningMinorLicenseApplication := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- property damage $1,000.01 applies (P01 P02): property damage in excess of $1,000 from defendant's driving on a California highway
#guard (vehicleCodeSuspensionApplies {propertyDamageJudgmentCents := 100001, fromMotorVehicleOnCaliforniaHighway := true, operatorWasDefendantOrPersonDefendantLiableFor := true} == true)

-- property damage exactly $1,000 does not apply (P01): must be in excess of $1,000
#guard (vehicleCodeSuspensionApplies {propertyDamageJudgmentCents := 100000, fromMotorVehicleOnCaliforniaHighway := true, operatorWasDefendantOrPersonDefendantLiableFor := true} == false)

-- property damage $999.99 does not apply (P01): under $1,000
#guard (vehicleCodeSuspensionApplies {propertyDamageJudgmentCents := 99999, fromMotorVehicleOnCaliforniaHighway := true, operatorWasDefendantOrPersonDefendantLiableFor := true} == false)

-- large property damage applies (P01): well over $1,000
#guard (vehicleCodeSuspensionApplies {propertyDamageJudgmentCents := 5000000, fromMotorVehicleOnCaliforniaHighway := true, operatorWasDefendantOrPersonDefendantLiableFor := true} == true)

-- bodily injury any amount applies (P01): bodily injury or death in any amount
#guard (vehicleCodeSuspensionApplies {bodilyInjuryOrDeath := true, fromMotorVehicleOnCaliforniaHighway := true, operatorWasDefendantOrPersonDefendantLiableFor := true} == true)

-- bodily injury with small property damage applies (P01): bodily injury qualifies even though property damage is under $1,000
#guard (vehicleCodeSuspensionApplies {propertyDamageJudgmentCents := 50000, bodilyInjuryOrDeath := true, fromMotorVehicleOnCaliforniaHighway := true, operatorWasDefendantOrPersonDefendantLiableFor := true} == true)

-- no qualifying judgment (P01): no property damage over $1,000 and no bodily injury or death
#guard (vehicleCodeSuspensionApplies {fromMotorVehicleOnCaliforniaHighway := true, operatorWasDefendantOrPersonDefendantLiableFor := true} == false)

-- not from motor vehicle on California highway (P01): condition (2) requires operation of a motor vehicle on a California highway
#guard (vehicleCodeSuspensionApplies {propertyDamageJudgmentCents := 200000, bodilyInjuryOrDeath := true, operatorWasDefendantOrPersonDefendantLiableFor := true} == false)

-- operator not defendant or person defendant liable for (P01): operator must be defendant or someone for whose conduct defendant was liable
#guard (vehicleCodeSuspensionApplies {bodilyInjuryOrDeath := true, fromMotorVehicleOnCaliforniaHighway := true} == false)

-- liability from signing minor's license application (P01): unless clause excludes liability from signing a minor's application
#guard (vehicleCodeSuspensionApplies {bodilyInjuryOrDeath := true, fromMotorVehicleOnCaliforniaHighway := true, operatorWasDefendantOrPersonDefendantLiableFor := true, liabilityFromSigningMinorLicenseApplication := true} == false)

-- minor signing with property damage over limit (P01): exception applies to property damage judgments too
#guard (vehicleCodeSuspensionApplies {propertyDamageJudgmentCents := 100001, fromMotorVehicleOnCaliforniaHighway := true, operatorWasDefendantOrPersonDefendantLiableFor := true, liabilityFromSigningMinorLicenseApplication := true} == false)

-- asked Dec 31 2016 not operative (P01 P02): section operative January 1, 2017
#guard (vehicleCodeSuspensionApplies {asOfDate := {year := 2016, month := 12, day := 31}, bodilyInjuryOrDeath := true, fromMotorVehicleOnCaliforniaHighway := true, operatorWasDefendantOrPersonDefendantLiableFor := true} == false)

-- asked Jan 2 2017 operative (P01 P02): after operative date
#guard (vehicleCodeSuspensionApplies {asOfDate := {year := 2017, month := 1, day := 2}, bodilyInjuryOrDeath := true, fromMotorVehicleOnCaliforniaHighway := true, operatorWasDefendantOrPersonDefendantLiableFor := true} == true)

-- asked 2020 property over limit (P01 P02): operative and all conditions met
#guard (vehicleCodeSuspensionApplies {asOfDate := {year := 2020, month := 6, day := 15}, propertyDamageJudgmentCents := 100001, fromMotorVehicleOnCaliforniaHighway := true, operatorWasDefendantOrPersonDefendantLiableFor := true} == true)

end CaliforniaLaw.CCP.S116_870
