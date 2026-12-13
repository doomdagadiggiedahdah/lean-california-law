/-!
# Civil Code § 1947.13

Status: **passed**

## The law

Stats. 2020, Ch. 37, Sec. 10 (AB 3088, 2019-20 session). In force from 2020-08-31.

**P01** (a) Notwithstanding subdivision (a) of Section 1947.12, upon the expiration of rental restrictions, the following shall apply:

**P02** (1) The owner of an assisted housing development who demonstrates, under penalty of perjury, compliance with all applicable provisions of Sections 65863.10, 65863.11, and 65863.13 of the Government Code and any other applicable federal, state, or local law or regulation
may establish the initial unassisted rental rate for units in the applicable housing development.

**P03** Any subsequent rent increase in the development shall be subject to Section 1947.12.

**P04** (2) The owner of a deed-restricted affordable housing unit or an affordable housing unit subject to a regulatory restriction contained in an agreement with a government agency limiting rental rates that is not within an assisted housing development may, subject to any applicable federal, state, or local law or regulation, establish the initial rental rate for the unit upon the expiration of the restriction.

**P05** Any subsequent rent increase for the unit shall be subject to Section 1947.12.

**P06** (b) For purposes of this section:

**P07** (1) “Assisted housing development” has the same meaning as defined in paragraph (3) of subdivision (a) of Section 65863.10 of the Government Code.

**P08** (2) “Expiration of rental restrictions” has the same meaning as defined in paragraph (5) of subdivision (a) of Section 65863.10 of the Government Code.

**P09** (c) This section shall remain in effect until January 1, 2030, and as of that date is repealed.

**P10** (d) Any waiver of the rights under this section shall be void as contrary to public policy.

**P11** (e) This section shall not be construed to preempt any local law.
-/

/-!
## Choices made where the text is open

- P09: "remain in effect until January 1, 2030, and as of that date is repealed": I treat 2030-01-01 itself as repealed (the section works only for dates before it). Also whether rent set before repeal stays valid afterwards is not stated.
- P02: for an assisted development, "any other applicable federal, state, or local law" is folded into the one fact ownerDemonstratedCompliance; the section does not say who decides whether the demonstration is adequate.
- P04: "subject to any applicable ... law" is read as a condition (otherLawPermits must be true); it could instead only mean that other law still applies in addition.
- P03/P05: a subsequent increase is "subject to Section 1947.12" only when this section was used; otherwise the section is silent and I return false.
- P10: waiver being void is not modelled; header has no waiver fact. Header facts seem sufficient otherwise.
- P11: "shall not be construed to preempt any local law" has no input fact; local law is only reflected through otherLawPermits for restricted units, not for assisted ones beyond the compliance fact.
- Whether asOf dates before the section took effect (2020-08-31) should make maySetInitialRate false.
- Whether laterIncreasesSubjectTo1947_12 is false when the initial rate was set before 2030 but the question is asked after the repeal date.
- For an assisted development, whether otherLawPermits = false defeats the right when ownerDemonstratedCompliance is true.
-/

/-!
## Points a checker marked as unclear or missing

- P03 makes subsequent increases 'in the development' subject to 1947.12 without saying the owner must have used (a)(1). The code ties laterIncreasesSubjectTo1947_12 to maySetInitialRate. That is a fair reading of what this section itself decides.
- A unit that is deed-restricted but inside an assisted housing development must be classed as assistedDevelopment. P04 excludes such units from (a)(2), and the enum's documentation follows that.
- For an assisted development, the code requires only the perjury-backed demonstration of compliance and does not separately check otherLawPermits. (a)(1) puts compliance with other law inside the demonstration itself, so this is a fair reading.
- The waiver (P10) and non-preemption (P11) provisions are not modelled.
-/

namespace CaliforniaLaw.CIV.S1947_13

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat
  /-- Month 1-12. -/
  month : Nat
  /-- Day 1-31. -/
  day : Nat
  deriving DecidableEq, Repr

/-- Kind of unit whose rental restrictions have expired (P01-P05). -/
inductive UnitKind where
  /-- Unit in an assisted housing development (as defined in Gov. Code 65863.10(a)(3)) (P02, P07). -/
  | assistedDevelopment
  /-- Deed-restricted or regulatory-agreement-restricted affordable unit not within an assisted housing development (P04). -/
  | restrictedUnitOutsideAssisted
  /-- Anything else. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about one unit and one owner (P01-P11). -/
structure Case where
  /-- Kind of unit (P02, P04). -/
  unitKind : UnitKind := .other
  /-- The rental restrictions have expired, as defined in Gov. Code 65863.10(a)(5). Decided by that section; one yes/no (P01, P08). -/
  restrictionsExpired : Bool := false
  /-- For an assisted development: the owner demonstrated under penalty of perjury compliance with Gov. Code 65863.10, 65863.11, 65863.13 and any other applicable federal, state or local law (P02). -/
  ownerDemonstratedCompliance : Bool := false
  /-- For a restricted unit outside an assisted development: setting the initial rate is permitted by any applicable federal, state or local law or regulation (P04). -/
  otherLawPermits : Bool := true
  /-- The date on which the question is asked; the section is repealed as of 2030-01-01 (P09). -/
  asOf : Date := { year := 2026, month := 1, day := 1 }
  deriving DecidableEq, Repr

-- Helper: the section is in force on the date asked about.
-- It is in force from 2020-08-31 (stated at the top of the section) and "shall remain in effect until
-- January 1, 2030, and as of that date is repealed" (P09), so 2030-01-01 itself is out.
def inForceOn (d : Date) : Bool :=
  (decide (d.year > 2020) ||
    (d.year == 2020 && (decide (d.month > 8) || (d.month == 8 && decide (d.day ≥ 31))))) &&
  decide (d.year < 2030)

/-- Whether the owner may establish the initial unassisted rental rate under this section on expiration of the restrictions (P01-P05, P09). False after the repeal date 2030-01-01. -/
/- (a)(1) "The owner of an assisted housing development who demonstrates, under penalty of perjury,
   compliance with all applicable provisions of Sections 65863.10, 65863.11, and 65863.13 of the
   Government Code and any other applicable federal, state, or local law or regulation may establish
   the initial unassisted rental rate for units in the applicable housing development."
   (a)(2) "The owner of a deed-restricted affordable housing unit or an affordable housing unit subject
   to a regulatory restriction ... that is not within an assisted housing development may, subject to
   any applicable federal, state, or local law or regulation, establish the initial rental rate for the
   unit upon the expiration of the restriction."
   (c) "This section shall remain in effect until January 1, 2030, and as of that date is repealed."
   Both need expiration of the restrictions; the power exists only while the section is in force. -/
def maySetInitialRate (c : Case) : Bool :=
  inForceOn c.asOf && c.restrictionsExpired &&
    (match c.unitKind with
     | UnitKind.assistedDevelopment => c.ownerDemonstratedCompliance
     | UnitKind.restrictedUnitOutsideAssisted => c.otherLawPermits
     | UnitKind.other => false)

/-- Whether any subsequent rent increase for the unit is subject to Section 1947.12: true when the owner used this section to set the initial rate (P03, P05); false otherwise (this section says nothing then). -/
/- (a)(1) "Any subsequent rent increase in the development shall be subject to Section 1947.12."
   (a)(2) "Any subsequent rent increase for the unit shall be subject to Section 1947.12."
   Applies when the owner used this section to set the initial rate. -/
def laterIncreasesSubjectTo1947_12 (c : Case) : Bool :=
  maySetInitialRate c

#guard maySetInitialRate { unitKind := .assistedDevelopment, restrictionsExpired := true, ownerDemonstratedCompliance := true } = true
#guard maySetInitialRate { unitKind := .assistedDevelopment, restrictionsExpired := true } = false
#guard maySetInitialRate { unitKind := .restrictedUnitOutsideAssisted, restrictionsExpired := true } = true
#guard maySetInitialRate { unitKind := .restrictedUnitOutsideAssisted, restrictionsExpired := true, otherLawPermits := false } = false
#guard maySetInitialRate { unitKind := .other, restrictionsExpired := true, ownerDemonstratedCompliance := true } = false
#guard maySetInitialRate { unitKind := .restrictedUnitOutsideAssisted } = false
#guard maySetInitialRate { unitKind := .restrictedUnitOutsideAssisted, restrictionsExpired := true, asOf := { year := 2029, month := 12, day := 31 } } = true
#guard maySetInitialRate { unitKind := .restrictedUnitOutsideAssisted, restrictionsExpired := true, asOf := { year := 2030, month := 1, day := 1 } } = false
#guard maySetInitialRate { unitKind := .restrictedUnitOutsideAssisted, restrictionsExpired := true, asOf := { year := 2019, month := 6, day := 1 } } = false
#guard maySetInitialRate { unitKind := .restrictedUnitOutsideAssisted, restrictionsExpired := true, asOf := { year := 2020, month := 8, day := 30 } } = false
#guard maySetInitialRate { unitKind := .restrictedUnitOutsideAssisted, restrictionsExpired := true, asOf := { year := 2020, month := 8, day := 31 } } = true
#guard laterIncreasesSubjectTo1947_12 { unitKind := .assistedDevelopment, restrictionsExpired := true, ownerDemonstratedCompliance := true } = true
#guard laterIncreasesSubjectTo1947_12 { unitKind := .assistedDevelopment, restrictionsExpired := true } = false
#guard laterIncreasesSubjectTo1947_12 { unitKind := .restrictedUnitOutsideAssisted, restrictionsExpired := true, asOf := { year := 2030, month := 1, day := 1 } } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- assisted development, compliance shown (P01 P02): owner demonstrating compliance may set initial unassisted rate
#guard (maySetInitialRate {unitKind := UnitKind.assistedDevelopment, restrictionsExpired := true, ownerDemonstratedCompliance := true} == true)

-- assisted development, no compliance shown (P02): must demonstrate compliance under penalty of perjury
#guard (maySetInitialRate {unitKind := UnitKind.assistedDevelopment, restrictionsExpired := true, ownerDemonstratedCompliance := false} == false)

-- assisted development, restrictions not expired (P01): applies only upon expiration of rental restrictions
#guard (maySetInitialRate {unitKind := UnitKind.assistedDevelopment, restrictionsExpired := false, ownerDemonstratedCompliance := true} == false)

-- restricted unit outside assisted, law permits (P04): may establish initial rate upon expiration, no perjury showing required
#guard (maySetInitialRate {unitKind := UnitKind.restrictedUnitOutsideAssisted, restrictionsExpired := true, otherLawPermits := true} == true)

-- restricted unit outside assisted, other law forbids (P04): subject to applicable federal, state, local law
#guard (maySetInitialRate {unitKind := UnitKind.restrictedUnitOutsideAssisted, restrictionsExpired := true, otherLawPermits := false} == false)

-- restricted unit, restriction not expired (P04): upon the expiration of the restriction
#guard (maySetInitialRate {unitKind := UnitKind.restrictedUnitOutsideAssisted, restrictionsExpired := false, otherLawPermits := true} == false)

-- other unit kind (P02 P04): section covers only the two kinds
#guard (maySetInitialRate {unitKind := UnitKind.other, restrictionsExpired := true, ownerDemonstratedCompliance := true} == false)

-- day before repeal (P02 P09): still in effect until January 1, 2030
#guard (maySetInitialRate {unitKind := UnitKind.assistedDevelopment, restrictionsExpired := true, ownerDemonstratedCompliance := true, asOf := ⟨2029, 12, 31⟩} == true)

-- repeal date (P09): repealed as of January 1, 2030
#guard (maySetInitialRate {unitKind := UnitKind.assistedDevelopment, restrictionsExpired := true, ownerDemonstratedCompliance := true, asOf := ⟨2030, 1, 1⟩} == false)

-- day after repeal (P09): repealed
#guard (maySetInitialRate {unitKind := UnitKind.restrictedUnitOutsideAssisted, restrictionsExpired := true, asOf := ⟨2030, 1, 2⟩} == false)

-- later increases, assisted used section (P03): subsequent increase subject to 1947.12
#guard (laterIncreasesSubjectTo1947_12 {unitKind := UnitKind.assistedDevelopment, restrictionsExpired := true, ownerDemonstratedCompliance := true} == true)

-- later increases, restricted unit used section (P05): subsequent increase subject to 1947.12
#guard (laterIncreasesSubjectTo1947_12 {unitKind := UnitKind.restrictedUnitOutsideAssisted, restrictionsExpired := true} == true)

-- later increases, assisted without compliance (P02 P03): section not used (header)
#guard (laterIncreasesSubjectTo1947_12 {unitKind := UnitKind.assistedDevelopment, restrictionsExpired := true, ownerDemonstratedCompliance := false} == false)

-- later increases, other unit (P03 P05): section says nothing
#guard (laterIncreasesSubjectTo1947_12 {unitKind := UnitKind.other, restrictionsExpired := true} == false)

-- audit 1 case 0 (whole section): On 2019-06-01 the section was not yet in force, so it gave the owner no power to set the initial rate on that date. The opposing argument is that the header's function names only the 2030 repeal as a cutoff, but a statute cannot grant a power before it takes effect.
#guard (maySetInitialRate ({ unitKind := .restrictedUnitOutsideAssisted, restrictionsExpired := true, asOf := { year := 2019, month := 6, day := 1 } } : Case) == false)

end CaliforniaLaw.CIV.S1947_13
