/-!
# Labor Code § 1288

Status: **passed**

## The law

Stats. 2017, Ch. 561, Sec. 147 (AB 1516, 2017-18 session). In force from 2018-01-01.

**P01** Citations issued pursuant to this chapter shall be classified according to the nature of the violation and shall indicate the classification on the face thereof, as follows:

**P02** (a) Class “A” violations are violations of Section 1290, 1292, 1293, 1293.1, 1294, 1294.1, 1294.5, 1308, 1308.1, or 1392, and any other violations that the director determines present an imminent danger to minor employees or a substantial probability that death or serious physical harm would result therefrom.

**P03** The violation of Section 1391 for the third or subsequent time shall also constitute a class “A” violation.

**P04** A physical condition or one or more practices, means, methods, or operations in use in a place of employment may constitute a violation.

**P05** A class “A” violation is
subject to a civil penalty in an amount not less than five thousand dollars ($5,000) and not exceeding ten thousand dollars ($10,000) for each and every violation.

**P06** Willful or repeated violations shall receive higher civil penalties than those imposed for comparable nonwillful or first violations, not to exceed ten thousand dollars ($10,000).

**P07** (b) Class “B” violations are violations of Section 1299 or 1308.5, or a violation of Section 1391 for the first and second time, and those other violations that the director determines have a direct or immediate relationship to the health, safety, or security of minor employees, other than class “A” violations.

**P08** A class “B” violation is subject to a civil penalty in an amount not less than five hundred dollars ($500) and not to exceed one thousand dollars ($1,000) for each and every violation.

**P09** Willful or repeated violations shall receive higher civil penalties than those imposed for comparable nonwillful or
first violations.

**P10** A second violation of Section 1391 is subject to a civil penalty of one thousand dollars ($1,000).

**P11** (c) This section does not preclude the imposition of criminal penalties provided for in this chapter.
-/

/-!
## Choices made where the text is open

- P06/P09: willful or repeated violations "shall receive higher civil penalties" but no amount is given. I did not model any higher figure; only the range is returned.
- P09 vs P10: a second Section 1391 violation is set at exactly $1,000, which is also the class B ceiling. Does a willful or repeated second violation get more than $1,000? I assumed no (fixed at $1,000).
- P10: a second 1391 violation that the director also finds to be an imminent danger would be class A under my precedence rule, so the $1,000 figure would not apply. Please confirm.
- P02/P07: sections are matched as exact text strings (so "1293" and "1293.1" are separate).
- P03/P07: Section 1391 is identified only through occurrence1391 (0 means not 1391); sectionViolated is not checked for "1391".
- Maximum penalty for willful or repeated class B violations: P09 requires higher penalties than comparable first violations but, unlike P06, states no cap.
- Minimum penalty for willful or repeated violations: the section requires a higher penalty but gives no figure.
- A second Section 1391 violation that the director finds presents imminent danger: class A (with $5,000-$10,000) or the fixed $1,000 in P10.
-/

/-!
## Points a checker marked as unclear or missing

- P09 (willful or repeated class B penalties must be higher) has no explicit cap, unlike P06. The code keeps the P08 $1,000 maximum for willful class B. Reading P08's cap as still binding is fair.
- willfulOrRepeated is unused. The 'higher than comparable nonwillful or first violations' rule in P06/P09 cannot be checked because there is no comparable-penalty input.
-/

namespace CaliforniaLaw.LAB.S1288

/-- Class of a citation for a violation (P01-P10). -/
inductive ViolationClass where
  /-- Class "A" (P02, P03). -/
  | classA
  /-- Class "B" (P07). -/
  | classB
  /-- Neither class A nor class B under this section. -/
  | unclassified
  deriving DecidableEq, Repr

/-- Facts about one citation issued under this chapter for one violation. -/
structure Case where
  /-- The Labor Code section number violated, as text, e.g. "1290" or "1293.1"; "" if the violation is of no listed section (P02, P07). -/
  sectionViolated : String := ""
  /-- If the violation is of Section 1391: which occurrence this is for the violator, counting this one (1 = first, 2 = second, 3 = third or later); 0 if not a Section 1391 violation (P03, P07, P10). -/
  occurrence1391 : Nat := 0
  /-- The director has determined that the violation presents an imminent danger to minor employees or a substantial probability that death or serious physical harm would result (P02). -/
  directorFindsImminentDanger : Bool := false
  /-- The director has determined that the violation has a direct or immediate relationship to the health, safety, or security of minor employees (P07). -/
  directorFindsDirectRelation : Bool := false
  /-- The violation is willful or repeated, as opposed to nonwillful and first (P06, P09). -/
  willfulOrRepeated : Bool := false
  deriving DecidableEq, Repr

def classASections : List String :=
  ["1290", "1292", "1293", "1293.1", "1294", "1294.1", "1294.5", "1308", "1308.1", "1392"]

def classBSections : List String := ["1299", "1308.5"]

/-- The class of the violation. Class A takes precedence over class B (P07 "other than class A"). Sections listed in P02 and a third or later Section 1391 violation are A; Sections 1299, 1308.5 and a first or second Section 1391 violation are B; director determinations make A or B as in P02 and P07. Does not cover criminal penalties (P11). -/
/- P02: "Class 'A' violations are violations of Section 1290, 1292, 1293, 1293.1, 1294, 1294.1, 1294.5, 1308, 1308.1, or 1392, and any other violations that the director determines present an imminent danger ..."
   P03: "The violation of Section 1391 for the third or subsequent time shall also constitute a class 'A' violation."
   P07: "Class 'B' violations are violations of Section 1299 or 1308.5, or a violation of Section 1391 for the first and second time, and those other violations that the director determines have a direct or immediate relationship to the health, safety, or security of minor employees, other than class 'A' violations." -/
def violationClass (c : Case) : ViolationClass :=
  if classASections.contains c.sectionViolated || c.occurrence1391 ≥ 3 || c.directorFindsImminentDanger then
    ViolationClass.classA
  else if classBSections.contains c.sectionViolated || c.occurrence1391 == 1 || c.occurrence1391 == 2
      || c.directorFindsDirectRelation then
    ViolationClass.classB
  else
    ViolationClass.unclassified

/-- Lowest civil penalty in cents that may be imposed for this violation: class A 500000, class B 50000, a second Section 1391 violation exactly 100000, unclassified 0. Does not say how much higher willful or repeated violations must be (the section gives no figure). -/
/- P05: "not less than five thousand dollars ($5,000)". P08: "not less than five hundred dollars ($500)". P10: "A second violation of Section 1391 is subject to a civil penalty of one thousand dollars ($1,000)." -/
def minPenaltyCents (c : Case) : Nat :=
  match violationClass c with
  | ViolationClass.classA => 500000
  | ViolationClass.classB => if c.occurrence1391 == 2 then 100000 else 50000
  | ViolationClass.unclassified => 0

/-- Highest civil penalty in cents that may be imposed for this violation: class A 1000000, class B 100000, a second Section 1391 violation exactly 100000, unclassified 0. Does not cover criminal penalties. -/
/- P05: "not exceeding ten thousand dollars ($10,000)". P06: "not to exceed ten thousand dollars". P08: "not to exceed one thousand dollars ($1,000)". P10: second 1391 violation $1,000. -/
def maxPenaltyCents (c : Case) : Nat :=
  match violationClass c with
  | ViolationClass.classA => 1000000
  | ViolationClass.classB => 100000
  | ViolationClass.unclassified => 0

#guard violationClass { sectionViolated := "1290" } == ViolationClass.classA
#guard violationClass { sectionViolated := "1293.1" } == ViolationClass.classA
#guard violationClass { sectionViolated := "1293.2" } == ViolationClass.unclassified
#guard violationClass { sectionViolated := "1391", occurrence1391 := 3 } == ViolationClass.classA
#guard violationClass { sectionViolated := "1391", occurrence1391 := 2 } == ViolationClass.classB
#guard violationClass { sectionViolated := "1391", occurrence1391 := 1 } == ViolationClass.classB
#guard violationClass { sectionViolated := "1299" } == ViolationClass.classB
#guard violationClass { sectionViolated := "1308.5" } == ViolationClass.classB
#guard violationClass { sectionViolated := "1299", directorFindsImminentDanger := true } == ViolationClass.classA
#guard violationClass { directorFindsDirectRelation := true } == ViolationClass.classB
#guard violationClass {} == ViolationClass.unclassified
#guard minPenaltyCents { sectionViolated := "1290" } == 500000
#guard maxPenaltyCents { sectionViolated := "1290" } == 1000000
#guard minPenaltyCents { sectionViolated := "1299" } == 50000
#guard maxPenaltyCents { sectionViolated := "1299" } == 100000
#guard minPenaltyCents { sectionViolated := "1391", occurrence1391 := 2 } == 100000
#guard maxPenaltyCents { sectionViolated := "1391", occurrence1391 := 2 } == 100000
#guard minPenaltyCents { sectionViolated := "1391", occurrence1391 := 1 } == 50000
#guard minPenaltyCents {} == 0
#guard maxPenaltyCents {} == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 1290 is A (P02): listed in P02
#guard (decide (violationClass {sectionViolated := "1290"} = ViolationClass.classA))

-- 1392 is A (P02): listed in P02
#guard (decide (violationClass {sectionViolated := "1392"} = ViolationClass.classA))

-- 1293.1 is A (P02): listed in P02
#guard (decide (violationClass {sectionViolated := "1293.1"} = ViolationClass.classA))

-- 1299 is B (P07): listed in P07
#guard (decide (violationClass {sectionViolated := "1299"} = ViolationClass.classB))

-- 1308.5 is B (P07): listed in P07
#guard (decide (violationClass {sectionViolated := "1308.5"} = ViolationClass.classB))

-- 1391 first is B (P07): first time is B
#guard (decide (violationClass {sectionViolated := "1391", occurrence1391 := 1} = ViolationClass.classB))

-- 1391 second is B (P07): second time is B
#guard (decide (violationClass {sectionViolated := "1391", occurrence1391 := 2} = ViolationClass.classB))

-- 1391 third is A (P03): third or subsequent is A
#guard (decide (violationClass {sectionViolated := "1391", occurrence1391 := 3} = ViolationClass.classA))

-- director imminent danger is A (P02): director determination
#guard (decide (violationClass {directorFindsImminentDanger := true} = ViolationClass.classA))

-- director direct relation is B (P07): director determination
#guard (decide (violationClass {directorFindsDirectRelation := true} = ViolationClass.classB))

-- both director findings is A (P02 P07): B excludes class A violations
#guard (decide (violationClass {directorFindsImminentDanger := true, directorFindsDirectRelation := true} = ViolationClass.classA))

-- 1299 with imminent danger is A (P02 P07): director finding makes A, B is other than A
#guard (decide (violationClass {sectionViolated := "1299", directorFindsImminentDanger := true} = ViolationClass.classA))

-- unlisted, no finding (P02 P07): neither class
#guard (decide (violationClass {sectionViolated := "1300"} = ViolationClass.unclassified))

-- A min (P05): not less than $5,000
#guard (minPenaltyCents {sectionViolated := "1308"} == 500000)

-- A max (P05): not exceeding $10,000
#guard (maxPenaltyCents {sectionViolated := "1308"} == 1000000)

-- A willful max still capped (P06): P06 not to exceed $10,000
#guard (maxPenaltyCents {sectionViolated := "1290", willfulOrRepeated := true} == 1000000)

-- B min (P08): not less than $500
#guard (minPenaltyCents {sectionViolated := "1299"} == 50000)

-- B max (P08): not to exceed $1,000
#guard (maxPenaltyCents {sectionViolated := "1299"} == 100000)

-- second 1391 min (P10): fixed $1,000
#guard (minPenaltyCents {sectionViolated := "1391", occurrence1391 := 2} == 100000)

-- second 1391 max (P10): fixed $1,000
#guard (maxPenaltyCents {sectionViolated := "1391", occurrence1391 := 2} == 100000)

-- first 1391 min (P08): class B minimum
#guard (minPenaltyCents {sectionViolated := "1391", occurrence1391 := 1} == 50000)

-- third 1391 min (P03 P05): class A minimum
#guard (minPenaltyCents {sectionViolated := "1391", occurrence1391 := 3} == 500000)

-- unclassified max (P02 P07): no civil penalty under this section
#guard (maxPenaltyCents {sectionViolated := "1300"} == 0)

end CaliforniaLaw.LAB.S1288
