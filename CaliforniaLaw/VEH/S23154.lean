/-!
# Vehicle Code § 23154

Status: **passed**

## The law

Stats. 2007, Ch. 749, Sec. 5 (AB 1165, 2007-08 session). In force from 2009-01-01.

**P01** (a) It is unlawful for a person who is on probation for a violation of Section 23152 or 23153 to operate a motor vehicle at any time with a blood-alcohol concentration of 0.01 percent or greater, as measured by a preliminary alcohol screening test or other chemical test.

**P02** (b) A person may be found to be in violation of subdivision (a) if the person was, at the time of driving, on probation for a violation of Section 23152 or 23153, and the trier of fact finds that the person had consumed an alcoholic beverage and was driving a vehicle with a blood-alcohol concentration of 0.01 percent or greater, as measured by a preliminary alcohol screening test or other chemical test.

**P03** (c) (1) A person who is on probation for a violation of Section 23152 or 23153 who drives a motor vehicle is deemed to have given his or her consent to a preliminary alcohol screening test or other chemical test for the purpose of determining the presence of alcohol in the person, if lawfully detained for an alleged violation of subdivision (a).

**P04** (2) The testing shall be incidental to a lawful detention and administered at the direction of a peace officer having reasonable cause to believe the person is driving a motor vehicle in violation of subdivision (a).

**P05** (3) The person shall be told that his or her failure to submit to, or the failure to complete, a preliminary alcohol screening test or other chemical test as requested will result in the suspension or revocation of the person’s privilege to operate a motor vehicle for a period of one year to three years, as provided in Section 13353.1.
-/

/-!
## Choices made where the text is open

- Subdivision (b) says a person "may be found" in violation if the trier of fact finds consumption plus driving with BAC of 0.01 or more. I read (b) as a way to prove (a), so consumption is not an extra element and the field consumedAlcoholicBeverage is unused. Should consumption be required?
- (a) says "operate" and (b) says "driving"; I treat them as the same (operatedMotorVehicle).
- "At the time of driving" for probation (b) versus no time stated in (a): I use the one field for both.
- Whether a test taken later than the driving still counts as the BAC "at the time" is not stated; the header has no field for it.
- All other elements met but no finding that the person consumed an alcoholic beverage: (a) does not require it, while (b) lists it as part of the finding, so it may or may not be required.
-/

/-!
## Points a checker marked as unclear or missing

- P02 lets a violation be found when the trier of fact finds the person had consumed an alcoholic beverage. The code does not require that finding and uses only the elements in P01. P01 on its own makes the conduct unlawful without any consumption finding, so this is a fair reading.
- The BAC is in thousandths of a percent, and the test is 10 <= bac, so exactly 0.01% counts. That matches '0.01 percent or greater'.
-/

namespace CaliforniaLaw.VEH.S23154

/-- A driving incident (VEH 23154). -/
structure Case where
  /-- P01, P02: at the time of driving, person was on probation for a violation of Section 23152 or 23153. -/
  onProbationFor23152Or23153 : Bool := false
  /-- P01: person operated a motor vehicle. -/
  operatedMotorVehicle : Bool := false
  /-- P01: measured blood-alcohol concentration, in thousandths of a percent (0.01 percent = 10). -/
  bacThousandthsPercent : Nat := 0
  /-- P01: the measurement came from a preliminary alcohol screening test or other chemical test. -/
  measuredByPASOrChemicalTest : Bool := false
  /-- P02: the trier of fact finds the person had consumed an alcoholic beverage. -/
  consumedAlcoholicBeverage : Bool := false
  deriving DecidableEq, Repr

/-- True if the person may be found in violation of subdivisions (a)/(b) (P01, P02). Does not cover penalties, testing consent, or license suspension. -/
/- (a) "It is unlawful for a person who is on probation for a violation of Section 23152 or 23153 to
   operate a motor vehicle at any time with a blood-alcohol concentration of 0.01 percent or greater, as
   measured by a preliminary alcohol screening test or other chemical test."
   (b) "A person may be found to be in violation of subdivision (a) if ... on probation ..., and the trier of
   fact finds that the person had consumed an alcoholic beverage and was driving ... with a blood-alcohol
   concentration of 0.01 percent or greater ..."
   Reading: (b) is a way of proving (a) and adds nothing that (a) lacks, so the test is (a)'s elements.
   Consumption is not separately required. -/
def isViolation (c : Case) : Bool :=
  c.onProbationFor23152Or23153
  && c.operatedMotorVehicle
  && decide (10 ≤ c.bacThousandthsPercent)
  && c.measuredByPASOrChemicalTest

#guard isViolation { onProbationFor23152Or23153 := true, operatedMotorVehicle := true, bacThousandthsPercent := 10, measuredByPASOrChemicalTest := true }
#guard !(isViolation { onProbationFor23152Or23153 := true, operatedMotorVehicle := true, bacThousandthsPercent := 9, measuredByPASOrChemicalTest := true })
#guard isViolation { onProbationFor23152Or23153 := true, operatedMotorVehicle := true, bacThousandthsPercent := 11, measuredByPASOrChemicalTest := true }
#guard !(isViolation { onProbationFor23152Or23153 := false, operatedMotorVehicle := true, bacThousandthsPercent := 80, measuredByPASOrChemicalTest := true })
#guard !(isViolation { onProbationFor23152Or23153 := true, operatedMotorVehicle := false, bacThousandthsPercent := 80, measuredByPASOrChemicalTest := true })
#guard !(isViolation { onProbationFor23152Or23153 := true, operatedMotorVehicle := true, bacThousandthsPercent := 80, measuredByPASOrChemicalTest := false })
#guard isViolation { onProbationFor23152Or23153 := true, operatedMotorVehicle := true, bacThousandthsPercent := 10, measuredByPASOrChemicalTest := true, consumedAlcoholicBeverage := true }
#guard !(isViolation {})

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- BAC exactly 0.01 (P01 P02): 0.01 percent or greater
#guard (isViolation {onProbationFor23152Or23153 := true, operatedMotorVehicle := true, bacThousandthsPercent := 10, measuredByPASOrChemicalTest := true, consumedAlcoholicBeverage := true} == true)

-- BAC 0.009 (P01): below 0.01
#guard (isViolation {onProbationFor23152Or23153 := true, operatedMotorVehicle := true, bacThousandthsPercent := 9, measuredByPASOrChemicalTest := true, consumedAlcoholicBeverage := true} == false)

-- BAC 0.011 (P01): above 0.01
#guard (isViolation {onProbationFor23152Or23153 := true, operatedMotorVehicle := true, bacThousandthsPercent := 11, measuredByPASOrChemicalTest := true, consumedAlcoholicBeverage := true} == true)

-- BAC 0.08 (P01): well above 0.01
#guard (isViolation {onProbationFor23152Or23153 := true, operatedMotorVehicle := true, bacThousandthsPercent := 80, measuredByPASOrChemicalTest := true, consumedAlcoholicBeverage := true} == true)

-- BAC zero (P01): no alcohol
#guard (isViolation {onProbationFor23152Or23153 := true, operatedMotorVehicle := true, bacThousandthsPercent := 0, measuredByPASOrChemicalTest := true, consumedAlcoholicBeverage := true} == false)

-- not on probation (P01): must be on probation
#guard (isViolation {onProbationFor23152Or23153 := false, operatedMotorVehicle := true, bacThousandthsPercent := 50, measuredByPASOrChemicalTest := true, consumedAlcoholicBeverage := true} == false)

-- did not operate vehicle (P01): must operate a motor vehicle
#guard (isViolation {onProbationFor23152Or23153 := true, operatedMotorVehicle := false, bacThousandthsPercent := 50, measuredByPASOrChemicalTest := true, consumedAlcoholicBeverage := true} == false)

-- not measured by PAS or chemical test (P01): must be measured by such test
#guard (isViolation {onProbationFor23152Or23153 := true, operatedMotorVehicle := true, bacThousandthsPercent := 50, measuredByPASOrChemicalTest := false, consumedAlcoholicBeverage := true} == false)

-- defaults (P01): nothing present
#guard (isViolation {} == false)

-- not on probation, BAC 0.009 (P01): both fail
#guard (isViolation {operatedMotorVehicle := true, bacThousandthsPercent := 9, measuredByPASOrChemicalTest := true, consumedAlcoholicBeverage := true} == false)

-- BAC 0.01 not measured (P01): not measured by test
#guard (isViolation {onProbationFor23152Or23153 := true, operatedMotorVehicle := true, bacThousandthsPercent := 10, consumedAlcoholicBeverage := true} == false)

-- BAC 0.20 (P01): above 0.01
#guard (isViolation {onProbationFor23152Or23153 := true, operatedMotorVehicle := true, bacThousandthsPercent := 200, measuredByPASOrChemicalTest := true, consumedAlcoholicBeverage := true} == true)

end CaliforniaLaw.VEH.S23154
