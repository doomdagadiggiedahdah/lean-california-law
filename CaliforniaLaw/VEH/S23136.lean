/-!
# Vehicle Code § 23136

Status: **passed**

## The law

Stats. 1996, Ch. 10, Sec. 18 (AB 1869, 1995-96 session). In force from 1996-02-09.

**P01** (a) Notwithstanding Sections 23152 and 23153, it is unlawful for a person under the age of 21 years who has a blood-alcohol concentration of 0.01 percent or greater, as measured by a preliminary alcohol screening test or other chemical test, to drive a vehicle.

**P02** However, this section shall not be a bar to prosecution under Section 23152 or 23153 or any other provision of law.

**P03** (b) A person shall be found to be in violation of subdivision (a) if the person was, at the time of driving, under the age of 21 years, and the trier of fact finds that the person had consumed an alcoholic beverage and was driving a vehicle with a blood-alcohol concentration of 0.01 percent or greater, as measured by a preliminary alcohol screening test or other chemical test.

**P04** (c) (1) Any person under the age of 21 years who drives a motor vehicle is deemed to have given his or her consent to a preliminary alcohol screening test or other chemical test for the purpose of determining the presence of alcohol in the person, if lawfully detained for an alleged violation of subdivision (a).

**P05** (2) The testing shall be incidental to a lawful detention and administered at the direction of a peace officer having reasonable cause to believe the person was driving a motor vehicle in violation of subdivision (a).

**P06** (3) The person shall be told that his or her failure to submit to, or the failure to complete, a preliminary alcohol screening test or other chemical test as requested will result in the suspension or revocation of the person’s privilege to operate a motor vehicle for a period of one year to three years, as provided in Section 13353.1.
-/

/-!
## Choices made where the text is open

- Subdivision (a) on its face does not mention consuming alcohol; (b) adds the trier's finding of consumption. Following the header's description, I require all of: under 21, driving, measured BAC of 0.01 percent or more, and consumption. Confirm that consumption is required and not only a way to prove (a).
- The text says "driving a vehicle" in (a) and "motor vehicle" in (c); the header has one driving flag.
- P02 and P04-P06 (other prosecutions, deemed consent, how tests are given, the warning) are not modelled, as the header says.
- Under 21, driving, BAC 0.01+ measured, but no finding of consumption of an alcoholic beverage: P01 does not mention consumption, P03 does (and the header requires it).
- BAC 0.01+ but not measured by a preliminary alcohol screening test or other chemical test: whether "as measured by" is an element or just a description of proof.
-/

/-!
## Points a checker marked as unclear or missing

- P01 'drive a vehicle' vs P04 'motor vehicle': the code has only one driving flag, which is fine for (a).
- audit 1 case 0: Reading 1: subdivision (a) lists the offense elements (under 21, measured BAC of 0.01% or more, driving), all of which are met here; (b) is phrased with 'if' and only states one sufficient way to be found in violation, so the claim is true. Reading 2: (b) would add nothing unless it sets out what the trier of fact must find, which makes consuming an alcoholic beverage a required element; with no such finding there is no violation, so the claim is false.
-/

namespace CaliforniaLaw.VEH.S23136

/-- Facts about one driver (VEH 23136). -/
structure Case where
  /-- Age in whole years at the time of driving (P01, P03). -/
  ageYears : Nat := 21
  /-- Whether the person was driving a vehicle (P01). -/
  driving : Bool := false
  /-- Blood-alcohol concentration in thousandths of a percent (0.01 percent = 10), as measured by a preliminary alcohol screening test or other chemical test (P01). -/
  bacThousandthsPercent : Nat := 0
  /-- The BAC was measured by a preliminary alcohol screening test or other chemical test (P01). -/
  measuredByPasOrChemicalTest : Bool := true
  /-- The trier of fact finds the person had consumed an alcoholic beverage (P03). -/
  consumedAlcoholicBeverage : Bool := false
  deriving DecidableEq, Repr

/-- True if the person violates subdivision (a): under 21, driving, with a measured BAC of 0.01 percent or more, and having consumed alcohol. Does NOT cover prosecution under other sections, consent to testing, or license suspension. -/
/-
(a) "it is unlawful for a person under the age of 21 years who has a blood-alcohol
concentration of 0.01 percent or greater, as measured by a preliminary alcohol screening test
or other chemical test, to drive a vehicle."
(b) "A person shall be found to be in violation of subdivision (a) if the person was, at the
time of driving, under the age of 21 years, and the trier of fact finds that the person had
consumed an alcoholic beverage and was driving a vehicle with a blood-alcohol concentration of
0.01 percent or greater, as measured by a preliminary alcohol screening test or other chemical
test."
Reading (as the header's description): all of under 21, driving, measured BAC >= 10, and
consumed alcohol. Exactly 0.01 percent counts; age 21 does not. (Listed in the open points above.)
-/
def violatesUnder21Rule (c : Case) : Bool :=
  decide (c.ageYears < 21) && c.driving && c.measuredByPasOrChemicalTest &&
  decide (c.bacThousandthsPercent ≥ 10) && c.consumedAlcoholicBeverage

def youngDriver : Case :=
  { ageYears := 20, driving := true, bacThousandthsPercent := 10, consumedAlcoholicBeverage := true }

#guard violatesUnder21Rule ({} : Case) == false
#guard violatesUnder21Rule youngDriver == true
#guard violatesUnder21Rule { youngDriver with bacThousandthsPercent := 9 } == false
#guard violatesUnder21Rule { youngDriver with bacThousandthsPercent := 11 } == true
#guard violatesUnder21Rule { youngDriver with ageYears := 21 } == false
#guard violatesUnder21Rule { youngDriver with ageYears := 0 } == true
#guard violatesUnder21Rule { youngDriver with driving := false } == false
#guard violatesUnder21Rule { youngDriver with measuredByPasOrChemicalTest := false } == false
#guard violatesUnder21Rule { youngDriver with consumedAlcoholicBeverage := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- age 20, BAC 0.01 exactly, consumed (P01 P03): under 21, driving, 0.01 percent or greater
#guard (violatesUnder21Rule {ageYears := 20, driving := true, bacThousandthsPercent := 10, consumedAlcoholicBeverage := true} == true)

-- age 20, BAC 0.009 (P01 P03): below 0.01 percent
#guard (violatesUnder21Rule {ageYears := 20, driving := true, bacThousandthsPercent := 9, consumedAlcoholicBeverage := true} == false)

-- age 20, BAC 0.011 (P01 P03): above 0.01 percent
#guard (violatesUnder21Rule {ageYears := 20, driving := true, bacThousandthsPercent := 11, consumedAlcoholicBeverage := true} == true)

-- age 21 exactly (P01 P03): not under 21
#guard (violatesUnder21Rule {ageYears := 21, driving := true, bacThousandthsPercent := 10, consumedAlcoholicBeverage := true} == false)

-- age 22 (P01): not under 21
#guard (violatesUnder21Rule {ageYears := 22, driving := true, bacThousandthsPercent := 50, consumedAlcoholicBeverage := true} == false)

-- age 16 at 0.01 (P01 P03): under 21
#guard (violatesUnder21Rule {ageYears := 16, driving := true, bacThousandthsPercent := 10, consumedAlcoholicBeverage := true} == true)

-- not driving (P01): offense is to drive a vehicle
#guard (violatesUnder21Rule {ageYears := 20, driving := false, bacThousandthsPercent := 50, consumedAlcoholicBeverage := true} == false)

-- high BAC still violates (no bar from 23152) (P01 P02): 0.12 is 0.01 or greater; other prosecutions not barred
#guard (violatesUnder21Rule {ageYears := 19, driving := true, bacThousandthsPercent := 120, consumedAlcoholicBeverage := true} == true)

-- zero BAC (P01): below 0.01
#guard (violatesUnder21Rule {ageYears := 18, driving := true, bacThousandthsPercent := 0, consumedAlcoholicBeverage := true} == false)

-- defaults (age 21, not driving) (P01): not under 21, not driving
#guard (violatesUnder21Rule {} == false)

-- age 20 at 0.02, driving (P01 P03): 0.02 is over 0.01
#guard (violatesUnder21Rule {ageYears := 20, driving := true, bacThousandthsPercent := 20, consumedAlcoholicBeverage := true} == true)

-- age 20 at 0.01, not driving (P01 P03): must be driving
#guard (violatesUnder21Rule {ageYears := 20, driving := false, bacThousandthsPercent := 10, consumedAlcoholicBeverage := true} == false)

-- age 21 at 0.009 just under both (P01): neither age nor BAC element
#guard (violatesUnder21Rule {ageYears := 21, driving := true, bacThousandthsPercent := 9, consumedAlcoholicBeverage := true} == false)

end CaliforniaLaw.VEH.S23136
