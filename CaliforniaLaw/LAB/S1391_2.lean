/-!
# Labor Code § 1391.2

Status: **passed**

## The law

Stats. 1977, Ch. 765. In force from between 1977-01-01 and 1979-01-01 (exact day not in files).

**P01** (a) Notwithstanding Sections 1391 and 1391.1, any minor under 18 years of age who has been graduated from a high school maintaining a four-year course above the eighth grade of the elementary schools, or who has had an equal amount of education in a private school or by private tuition, or who has been awarded a certificate of proficiency pursuant to Section 48412 of the Education Code, may be employed for the same hours as an adult may be employed in performing the same work.

**P02** (b) Notwithstanding the provisions of the orders of the Industrial Welfare Commission, no employer shall pay any minor described in this section in his employ at wage rates less than the rates paid to adult employees in the same establishment for the same quantity and quality of the same classification of work; provided, however, that nothing herein shall prohibit a variation of rates of pay for such minors and adult employees engaged in the same classification of work based upon a difference in seniority, length of service, ability, skill, difference in duties or services performed, whether regularly or occasionally, difference in the shift or time of day worked, hours of work, or other reasonable differentiation, when exercised in good faith.
-/

/-!
## Choices made where the text is open

- Whether a pay difference rests on a good-faith, reasonable differentiation is for a court. I use the one yes/no field and treat any true value as a full defence.
- "Under 18 years of age" is read as applying to all three education routes (graduate, equal education, certificate), not only the first.
- P02 says "no employer shall pay any minor described in this section ... less than the rates paid to adult employees ... for the same quantity and quality of the same classification of work". I assume adultRateCents already refers to the matching adult work and compare the two rates directly. The header has no fact for the case where there is no comparable adult.
- The header has no minimum age. A very young minor who meets an education route is treated as described, though other law may bar the employment.
-/

/-!
## Points a checker marked as unclear or missing

- The good-faith differentiation is a single yes/no field and does not check whether it actually accounts for the whole pay difference.
- P02 compares against adults in the same establishment doing the same quantity and quality of the same classification of work. That comparison is assumed inside adultRateCents.
-/

namespace CaliforniaLaw.LAB.S1391_2

/-- Facts about one minor employee (LAB 1391.2). -/
structure Case where
  /-- Age in years (P01: under 18). -/
  ageYears : Nat := 17
  /-- Graduated from a high school maintaining a four-year course above the eighth grade (P01). -/
  graduatedFourYearHighSchool : Bool := false
  /-- Has an equal amount of education in a private school or by private tuition (P01). -/
  equalPrivateEducation : Bool := false
  /-- Has been awarded a certificate of proficiency under Education Code Section 48412 (P01). -/
  hasCertificateOfProficiency : Bool := false
  /-- Hourly wage the employer pays the minor, in cents (P02). -/
  minorRateCents : Nat := 0
  /-- Hourly wage paid to adult employees in the same establishment for the same quantity and quality of the same classification of work, in cents (P02). -/
  adultRateCents : Nat := 0
  /-- The lower rate is based, in good faith, on a difference in seniority, length of service, ability, skill, duties or services performed, shift or time of day, hours of work, or other reasonable differentiation (P02). A court-decided matter; one yes/no field. -/
  goodFaithDifferentiation : Bool := false
  deriving DecidableEq, Repr

/-- A minor described in this section: under 18 and graduated, or equal private education, or certificate of proficiency. -/
def isDescribedMinor (c : Case) : Bool :=
  decide (c.ageYears < 18) &&
  (c.graduatedFourYearHighSchool || c.equalPrivateEducation || c.hasCertificateOfProficiency)

/-- 1 if the person is a minor "described in this section" (under 18 and graduated from four-year high school, or equal private education, or has a certificate of proficiency), so that may be employed for the same hours as an adult in the same work notwithstanding Sections 1391 and 1391.1; 0 otherwise. Does NOT cover other limits on minors' work. -/
/- (a) "any minor under 18 years of age who has been graduated from a high school maintaining a four-year course above
   the eighth grade ..., or who has had an equal amount of education in a private school or by private tuition, or who
   has been awarded a certificate of proficiency pursuant to Section 48412 of the Education Code, may be employed for
   the same hours as an adult may be employed in performing the same work." The "or"s join the three kinds of
   education; "under 18" applies to all of them. -/
def minorMayWorkAdultHours (c : Case) : Nat :=
  if isDescribedMinor c then 1 else 0

/-- 1 if paying the minor violates (b): the minor is described in this section, is paid less than the adult rate, and there is no good-faith differentiation; 0 otherwise. -/
/- (b) "no employer shall pay any minor described in this section ... at wage rates less than the rates paid to adult
   employees in the same establishment for the same quantity and quality of the same classification of work; provided,
   however, that nothing herein shall prohibit a variation of rates ... based upon a difference in seniority, length of
   service, ability, skill, difference in duties ..., difference in the shift or time of day worked, hours of work, or
   other reasonable differentiation, when exercised in good faith." -/
def minorPayViolation (c : Case) : Nat :=
  if isDescribedMinor c && decide (c.minorRateCents < c.adultRateCents) && !c.goodFaithDifferentiation then 1 else 0

def grad : Case := { graduatedFourYearHighSchool := true }

#guard minorMayWorkAdultHours grad == 1
#guard minorMayWorkAdultHours { grad with ageYears := 18 } == 0
#guard minorMayWorkAdultHours { grad with ageYears := 17 } == 1
#guard minorMayWorkAdultHours {} == 0
#guard minorMayWorkAdultHours { equalPrivateEducation := true } == 1
#guard minorMayWorkAdultHours { hasCertificateOfProficiency := true } == 1
#guard minorMayWorkAdultHours { hasCertificateOfProficiency := true, ageYears := 18 } == 0
#guard minorPayViolation { grad with minorRateCents := 999, adultRateCents := 1000 } == 1
#guard minorPayViolation { grad with minorRateCents := 1000, adultRateCents := 1000 } == 0
#guard minorPayViolation { grad with minorRateCents := 1001, adultRateCents := 1000 } == 0
#guard minorPayViolation { grad with minorRateCents := 999, adultRateCents := 1000, goodFaithDifferentiation := true } == 0
#guard minorPayViolation { minorRateCents := 999, adultRateCents := 1000 } == 0
#guard minorPayViolation { grad with ageYears := 18, minorRateCents := 999, adultRateCents := 1000 } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 17, graduated (P01): minor under 18 who graduated
#guard (minorMayWorkAdultHours {graduatedFourYearHighSchool := true} == 1)

-- 17, nothing (P01): no qualifying education
#guard (minorMayWorkAdultHours {} == 0)

-- 16, certificate (P01): certificate of proficiency
#guard (minorMayWorkAdultHours {ageYears := 16, hasCertificateOfProficiency := true} == 1)

-- 15, private education (P01): equal private education
#guard (minorMayWorkAdultHours {ageYears := 15, equalPrivateEducation := true} == 1)

-- 18, graduated (P01): not under 18
#guard (minorMayWorkAdultHours {ageYears := 18, graduatedFourYearHighSchool := true} == 0)

-- paid less, no justification (P02): less than adult rate
#guard (minorPayViolation {graduatedFourYearHighSchool := true, minorRateCents := 1500, adultRateCents := 1600} == 1)

-- paid one cent less (P02): one under
#guard (minorPayViolation {graduatedFourYearHighSchool := true, minorRateCents := 1599, adultRateCents := 1600} == 1)

-- paid equal (P02): not less
#guard (minorPayViolation {graduatedFourYearHighSchool := true, minorRateCents := 1600, adultRateCents := 1600} == 0)

-- paid more (P02): not less
#guard (minorPayViolation {graduatedFourYearHighSchool := true, minorRateCents := 1601, adultRateCents := 1600} == 0)

-- paid less, good faith differentiation (P02): proviso permits variation
#guard (minorPayViolation {hasCertificateOfProficiency := true, minorRateCents := 1500, adultRateCents := 1600, goodFaithDifferentiation := true} == 0)

-- paid less, minor not described (P02): (b) covers only minors described in this section
#guard (minorPayViolation {minorRateCents := 1500, adultRateCents := 1600} == 0)

-- paid less, age 18 (P01 P02): not a minor described in this section
#guard (minorPayViolation {ageYears := 18, graduatedFourYearHighSchool := true, minorRateCents := 1500, adultRateCents := 1600} == 0)

end CaliforniaLaw.LAB.S1391_2
