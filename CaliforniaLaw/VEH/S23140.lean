/-!
# Vehicle Code § 23140

Status: **passed**

## The law

Stats. 2007, Ch. 263, Sec. 32 (AB 310, 2007-08 session). In force from 2008-01-01.

**P01** (a) It is unlawful for a person under the age of 21 years who has 0.05 percent or more, by weight, of alcohol in his or her blood to drive a vehicle.

**P02** (b) A person may be found to be in violation of subdivision (a) if the person was, at the time of driving, under the age of 21 years and under the influence of, or affected by, an alcoholic beverage regardless of whether a chemical test was made to determine that person’s blood-alcohol concentration and if the trier of fact finds that the person had consumed an alcoholic beverage and was driving a vehicle while having a concentration of 0.05 percent or more, by weight, of alcohol in his or her blood.

**P03** (c) Notwithstanding any provision of law to the contrary, upon a finding that a person has violated this section, the clerk of the court shall prepare within 10 days after the finding and immediately forward to the department an abstract of the record of the court in which the finding is made.

**P04** That abstract shall be a public record and available for public inspection in the same manner as other records reported under Section 1803.
-/

/-!
## Choices made where the text is open

- Under (a), I read a BAC of 0.05 or more as enough on its own; (b) says a violation "may be found" on other proof. Confirm (b) is only an extra route and does not also require the trier's finding when a test shows 0.05 or more.
- Under (b), I require both "under the influence of, or affected by" and the trier's finding of consumption and 0.05 or more. Confirm both are needed.
- "Within 10 days after the finding" is read as 10 calendar days (findingDay + 10). Confirm no exclusion of weekends or holidays.
- The list of facts has no flag for "a finding of violation was made", so abstractDueDay returns findingDay + 10 whether or not there was a finding. A person should confirm the caller handles that.
- P04 (the abstract is a public record under Section 1803) is not modelled.
- Trier of fact finds BAC of 0.05 or more but the person was not shown to be under the influence or affected (bacThousandths recorded below 50): whether (b) or (a) still yields a violation.
- What abstractDueDay should return when there is no finding of violation.
-/

/-!
## Points a checker marked as unclear or missing

- P02 is permissive ('may be found'). The code treats influence + finding as enough for a violation, which is a fair reading.
-/

namespace CaliforniaLaw.VEH.S23140

/-- Facts about one alleged under-21 drinking-driving matter (VEH 23140). -/
structure Case where
  /-- P01-P02: age in years at the time of driving. -/
  ageYears : Nat := 20
  /-- P01: the person drove a vehicle. -/
  drove : Bool := true
  /-- P01: blood alcohol by weight, in thousandths of a percent (0.05 percent = 50). -/
  bacThousandths : Nat := 0
  /-- P02: a chemical test was made. -/
  chemicalTestMade : Bool := false
  /-- P02: the person was under the influence of or affected by an alcoholic beverage at the time of driving. -/
  underInfluenceOrAffected : Bool := false
  /-- P02: the trier of fact finds the person had consumed an alcoholic beverage and was driving with a concentration of 0.05 percent or more by weight. -/
  triedFindsBac05 : Bool := false
  /-- P03: day number on which the court found a violation of this section. -/
  findingDay : Nat := 0
  deriving DecidableEq, Repr

/-- P01-P02: whether the person is in violation (true) under (a) via BAC of 0.05 percent or more, or under (b) via influence plus the trier's finding, with or without a chemical test. -/
/-
(a) "It is unlawful for a person under the age of 21 years who has 0.05 percent or more,
by weight, of alcohol in his or her blood to drive a vehicle."
(b) "A person may be found to be in violation of subdivision (a) if the person was, at the
time of driving, under the age of 21 years and under the influence of, or affected by, an
alcoholic beverage regardless of whether a chemical test was made ... and if the trier of
fact finds that the person had consumed an alcoholic beverage and was driving a vehicle
while having a concentration of 0.05 percent or more ..."
Reading: path (a) = under 21, drove, BAC >= 50. Path (b) = under 21, drove, influenced
or affected AND the trier's finding (both required; chemical test not needed).
-/
def isViolation (c : Case) : Bool :=
  c.drove && decide (c.ageYears < 21) &&
  (decide (c.bacThousandths ≥ 50) || (c.underInfluenceOrAffected && c.triedFindsBac05))

/-- P03: the last day number (same scale as findingDay) by which the clerk must prepare and forward the abstract to the department, i.e. findingDay + 10. Applies only if there is a finding of violation. -/
/-
(c) "the clerk of the court shall prepare within 10 days after the finding and immediately
forward to the department an abstract of the record"
Reading: 10 calendar days, so the due day is findingDay + 10 (day 10 itself is in time).
-/
def abstractDueDay (c : Case) : Nat :=
  c.findingDay + 10

#guard isViolation ({ ageYears := 20, bacThousandths := 50 } : Case) == true
#guard isViolation ({ ageYears := 20, bacThousandths := 49 } : Case) == false
#guard isViolation ({ ageYears := 21, bacThousandths := 50 } : Case) == false
#guard isViolation ({ ageYears := 20, bacThousandths := 51 } : Case) == true
#guard isViolation ({ ageYears := 20, bacThousandths := 49, underInfluenceOrAffected := true, triedFindsBac05 := true } : Case) == true
#guard isViolation ({ ageYears := 20, underInfluenceOrAffected := true } : Case) == false
#guard isViolation ({ ageYears := 20, triedFindsBac05 := true } : Case) == false
#guard isViolation ({ ageYears := 21, underInfluenceOrAffected := true, triedFindsBac05 := true } : Case) == false
#guard isViolation ({ ageYears := 20, drove := false, bacThousandths := 80 } : Case) == false
#guard abstractDueDay ({ findingDay := 100 } : Case) == 110
#guard abstractDueDay ({ findingDay := 0 } : Case) == 10

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- age 20, BAC exactly 0.05 (P01): 0.05 percent or more
#guard (isViolation {ageYears := 20, bacThousandths := 50} == true)

-- age 20, BAC 0.049 (P01): below 0.05 and no (b) finding
#guard (isViolation {ageYears := 20, bacThousandths := 49} == false)

-- age 20, BAC 0.051 (P01): above 0.05
#guard (isViolation {ageYears := 20, bacThousandths := 51} == true)

-- age 21, BAC 0.08 (P01): not under 21
#guard (isViolation {ageYears := 21, bacThousandths := 80} == false)

-- age 18, BAC 0.05 (P01): under 21 with 0.05
#guard (isViolation {ageYears := 18, bacThousandths := 50} == true)

-- did not drive (P01): offense requires driving
#guard (isViolation {ageYears := 20, drove := false, bacThousandths := 80} == false)

-- BAC 0.10 with chemical test (P01): 0.05 or more
#guard (isViolation {ageYears := 20, bacThousandths := 100, chemicalTestMade := true} == true)

-- (b) without chemical test (P02): under influence plus trier's finding, regardless of test
#guard (isViolation {ageYears := 20, underInfluenceOrAffected := true, triedFindsBac05 := true} == true)

-- (b) with chemical test (P02): regardless of whether a test was made
#guard (isViolation {ageYears := 20, chemicalTestMade := true, underInfluenceOrAffected := true, triedFindsBac05 := true} == true)

-- influence but no finding (P02): (b) needs the trier's finding; BAC 0
#guard (isViolation {ageYears := 20, underInfluenceOrAffected := true} == false)

-- (b) facts but age 21 (P02): must be under 21
#guard (isViolation {ageYears := 21, underInfluenceOrAffected := true, triedFindsBac05 := true} == false)

-- abstract due 10 days after finding (P03): 5 + 10
#guard (abstractDueDay {ageYears := 20, bacThousandths := 60, findingDay := 5} == 15)

-- abstract due from day 100 (P03): 100 + 10
#guard (abstractDueDay {ageYears := 19, bacThousandths := 50, findingDay := 100} == 110)

end CaliforniaLaw.VEH.S23140
