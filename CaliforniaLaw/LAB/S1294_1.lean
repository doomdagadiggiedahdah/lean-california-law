/-!
# Labor Code § 1294.1

Status: **passed**

## The law

Stats. 1995, Ch. 887, Sec. 4 (SB 443, 1995-96 session). In force from 1996-01-01.

**P01** (a) No minor under the age of 16 years shall be employed or permitted to work in either of the following:

**P02** (1) Any occupation declared particularly hazardous for the employment of minors below the age of 16 years in Section 570.71 of Subpart E-1 of Part 570 of Title 29 of the Code of Federal Regulations, as that regulation may be revised from time to time.

**P03** (2) Any occupation excluded from the application of Subpart C of Part 570 of Title 29 of the Code of Federal Regulations, as set forth in Section 570.33 and paragraph (b) of Section 570.34 thereof, as those regulations may be revised from time to time.

**P04** (b) No minor shall be employed or permitted to work in any occupation declared particularly hazardous for the employment of minors between 16 and 18 years of age, or declared detrimental to their health or well-being, in Subpart E of Part 570 of Title 29 of the Code of Federal Regulations, as those regulations may be revised from time to time.

**P05** (c) Nothing in this section shall prohibit a minor engaged in the processing and delivery of newspapers from entering areas of a newspaper plant, other than areas where printing presses are located, for purposes related to the processing or delivery of newspapers.
-/

/-!
## Choices made where the text is open

- Whether an occupation is hazardous or excluded under the federal regulations "as revised from time to time" is taken as a given fact; the current federal text is not in this section.
- P04 says "No minor"; I read it as any minor under 18 (the hazard list is for ages 16 to 18, and detrimental work is also covered). The text does not state an upper age explicitly, so a person should confirm that 18 is the cutoff.
- P05 says "Nothing in this section shall prohibit..." so the exception overrides both (a) and (b); I applied it to both, and only when the area is not one with printing presses.
- A minor "engaged in the processing and delivery of newspapers" is taken as the given fact newspaperMinorEnteringPlantArea; the exception only covers entering plant areas, not other work.
- Whether a person aged 18 or older is a "minor" under subdivision (b): the section does not define "minor", so ages 18+ are left out.
-/

/-!
## Points a checker marked as unclear or missing

- The code takes 'minor' to mean under 18. The section does not define the term, and under 18 is the natural reading.
-/

namespace CaliforniaLaw.LAB.S1294_1

/-- One minor's work situation under LAB 1294.1. -/
structure Case where
  /-- Age of the minor in whole years (P01, P04). -/
  ageYears : Nat := 0
  /-- The minor is employed or permitted to work in the occupation at issue (P01, P04). -/
  employedOrPermitted : Bool := false
  /-- The occupation is declared particularly hazardous for minors below 16 in 29 CFR 570.71 (Subpart E-1 of Part 570), as revised (P02). -/
  hazardousUnder16Section57071 : Bool := false
  /-- The occupation is excluded from Subpart C of Part 570 as set forth in 29 CFR 570.33 or 570.34(b), as revised (P03). -/
  excludedFromSubpartC : Bool := false
  /-- The occupation is declared particularly hazardous for minors 16 to 18, or detrimental to their health or well-being, in Subpart E of Part 570 of 29 CFR, as revised (P04). -/
  hazardousOrDetrimentalSubpartE : Bool := false
  /-- The only work at issue is a minor engaged in processing and delivery of newspapers entering an area of a newspaper plant, for purposes related to that processing or delivery (P05). -/
  newspaperMinorEnteringPlantArea : Bool := false
  /-- That area of the newspaper plant is one where printing presses are located (P05). -/
  areaHasPrintingPresses : Bool := false
  deriving DecidableEq, Repr

/-- True if LAB 1294.1 prohibits the minor's employment or work: (a) under 16 in a (a)(1) or (a)(2) occupation, or (b) under 18 in a Subpart E occupation, unless the newspaper entry exception in (c) applies. Does NOT cover other sections or other law. -/
-- "(a) No minor under the age of 16 years shall be employed or permitted to work in either of the following: (1) [Section 570.71 hazardous] (2) [excluded from Subpart C]"
-- "(b) No minor shall be employed or permitted to work in any occupation declared particularly hazardous for ... 16 and 18 ..., or declared detrimental ..., in Subpart E"
-- "(c) Nothing in this section shall prohibit a minor engaged in the processing and delivery of newspapers from entering areas of a newspaper plant, other than areas where printing presses are located..."
-- Reading: (b) covers every minor, i.e. under 18. The (c) exception applies to the whole section, but not to press areas.
def newspaperException (c : Case) : Bool :=
  c.newspaperMinorEnteringPlantArea && !c.areaHasPrintingPresses

def workProhibited (c : Case) : Bool :=
  c.employedOrPermitted && !newspaperException c &&
  ((decide (c.ageYears < 16) && (c.hazardousUnder16Section57071 || c.excludedFromSubpartC)) ||
   (decide (c.ageYears < 18) && c.hazardousOrDetrimentalSubpartE))

#guard workProhibited { ageYears := 15, employedOrPermitted := true, hazardousUnder16Section57071 := true } == true
#guard workProhibited { ageYears := 16, employedOrPermitted := true, hazardousUnder16Section57071 := true } == false
#guard workProhibited { ageYears := 15, employedOrPermitted := true, excludedFromSubpartC := true } == true
#guard workProhibited { ageYears := 16, employedOrPermitted := true, excludedFromSubpartC := true } == false
#guard workProhibited { ageYears := 17, employedOrPermitted := true, hazardousOrDetrimentalSubpartE := true } == true
#guard workProhibited { ageYears := 18, employedOrPermitted := true, hazardousOrDetrimentalSubpartE := true } == false
#guard workProhibited { ageYears := 15, employedOrPermitted := true, hazardousOrDetrimentalSubpartE := true } == true
#guard workProhibited { ageYears := 15, employedOrPermitted := false, hazardousUnder16Section57071 := true } == false
#guard workProhibited { ageYears := 15, employedOrPermitted := true } == false
#guard workProhibited { ageYears := 15, employedOrPermitted := true, hazardousUnder16Section57071 := true, newspaperMinorEnteringPlantArea := true } == false
#guard workProhibited { ageYears := 15, employedOrPermitted := true, hazardousUnder16Section57071 := true, newspaperMinorEnteringPlantArea := true, areaHasPrintingPresses := true } == true
#guard workProhibited { ageYears := 17, employedOrPermitted := true, hazardousOrDetrimentalSubpartE := true, newspaperMinorEnteringPlantArea := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- age 15 in 570.71 occupation (P01 P02): under 16 in (a)(1) occupation
#guard (workProhibited {ageYears := 15, employedOrPermitted := true, hazardousUnder16Section57071 := true} == true)

-- age 16 in 570.71 occupation (P01 P02): (a) only applies under 16
#guard (workProhibited {ageYears := 16, employedOrPermitted := true, hazardousUnder16Section57071 := true} == false)

-- age 15 excluded from Subpart C (P01 P03): under 16 in (a)(2) occupation
#guard (workProhibited {ageYears := 15, employedOrPermitted := true, excludedFromSubpartC := true} == true)

-- age 16 excluded from Subpart C (P03): not under 16
#guard (workProhibited {ageYears := 16, employedOrPermitted := true, excludedFromSubpartC := true} == false)

-- age 14 excluded from Subpart C (P03): under 16
#guard (workProhibited {ageYears := 14, employedOrPermitted := true, excludedFromSubpartC := true} == true)

-- age 16 Subpart E (P04): no minor in Subpart E occupation
#guard (workProhibited {ageYears := 16, employedOrPermitted := true, hazardousOrDetrimentalSubpartE := true} == true)

-- age 17 Subpart E (P04): minor in Subpart E occupation
#guard (workProhibited {ageYears := 17, employedOrPermitted := true, hazardousOrDetrimentalSubpartE := true} == true)

-- age 15 Subpart E (P04): (b) applies to any minor
#guard (workProhibited {ageYears := 15, employedOrPermitted := true, hazardousOrDetrimentalSubpartE := true} == true)

-- age 17 no listed occupation (P01 P04): occupation not listed
#guard (workProhibited {ageYears := 17, employedOrPermitted := true} == false)

-- age 15 no listed occupation (P01): occupation not listed
#guard (workProhibited {ageYears := 15, employedOrPermitted := true} == false)

-- not employed (P01 P04): not employed or permitted to work
#guard (workProhibited {ageYears := 15, employedOrPermitted := false, hazardousUnder16Section57071 := true, hazardousOrDetrimentalSubpartE := true} == false)

-- newspaper minor in non-press area (P05): newspaper exception
#guard (workProhibited {ageYears := 16, employedOrPermitted := true, hazardousOrDetrimentalSubpartE := true, newspaperMinorEnteringPlantArea := true, areaHasPrintingPresses := false} == false)

-- newspaper minor in press area (P04 P05): exception excludes press areas
#guard (workProhibited {ageYears := 16, employedOrPermitted := true, hazardousOrDetrimentalSubpartE := true, newspaperMinorEnteringPlantArea := true, areaHasPrintingPresses := true} == true)

-- age 15 newspaper non-press area, 570.71 (P02 P05): nothing in this section prohibits; covers (a) too
#guard (workProhibited {ageYears := 15, employedOrPermitted := true, hazardousUnder16Section57071 := true, newspaperMinorEnteringPlantArea := true, areaHasPrintingPresses := false} == false)

-- age 15 newspaper press area, 570.71 (P02 P05): press area excluded from exception
#guard (workProhibited {ageYears := 15, employedOrPermitted := true, hazardousUnder16Section57071 := true, newspaperMinorEnteringPlantArea := true, areaHasPrintingPresses := true} == true)

end CaliforniaLaw.LAB.S1294_1
