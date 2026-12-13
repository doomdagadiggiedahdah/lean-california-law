/-!
# Code of Civil Procedure § 464

Status: **passed**

## The law

Stats. 1994, Ch. 1269, Sec. 2.8 (AB 2208, 1993-94 session). In force from 1995-01-01.

**P01** (a) The plaintiff and defendant, respectively, may be allowed, on motion, to make a supplemental complaint or answer, alleging facts material to the case occurring after the former complaint or answer.

**P02** (b) The plaintiff and defendant, or petitioner and respondent, may, in any action in which the support of children is an issue, file a supplemental complaint seeking a judgment or order of paternity or support for a child of the mother and father of the child whose paternity
and support are already in issue before the court.

**P03** A supplemental complaint for paternity or child support may be filed without leave of court either before or after final judgment in the underlying action.

**P04** (c) Upon the filing of a supplemental complaint, the court clerk shall issue an amended or supplemental summons pursuant to Section 412.10.

**P05** Service of the supplemental summons and complaint shall be made in the manner provided for the initial service of a summons by this code.
-/

/-!
## Choices made where the text is open

- Must a paternity/support supplemental complaint under (b) also allege facts occurring after the former pleading, as (a) requires? I assumed not: each kind is tested only under its own subdivision.
- The child in (b) is read as a child of the parents whose child's paternity and support are already in issue (not the same child). Please confirm.
- Whether a general supplemental complaint filed after final judgment needs leave or may be allowed at all: the section is silent.
-/

/-!
## Points a checker marked as unclear or missing

- needsLeaveOfCourt returns false for every paternityOrSupport complaint, even one outside (b) (e.g. child of different parents). P03 literally says 'a supplemental complaint for paternity or child support', but its place in (b) suggests the exemption only covers (b) complaints.
- The clerk's duty to issue an amended/supplemental summons (P04) and the manner-of-service requirement (P05) are not modeled.
-/

namespace CaliforniaLaw.CCP.S464

/-- What kind of supplemental pleading is filed. -/
inductive Kind where
  /-- P01: a general supplemental complaint or answer alleging later facts. -/
  | generalSupplemental
  /-- P02: a supplemental complaint seeking a paternity or support judgment/order for a child. -/
  | paternityOrSupport
  deriving DecidableEq, Repr

/-- Facts about a supplemental pleading. -/
structure Case where
  /-- The kind of pleading. -/
  kind : Kind := Kind.generalSupplemental
  /-- P01: the facts alleged are material to the case. -/
  factsMaterial : Bool := true
  /-- P01: the facts alleged occurred after the former complaint or answer. -/
  factsOccurredAfterFormerPleading : Bool := true
  /-- P02: the support of children is an issue in the action. -/
  childSupportIsIssue : Bool := false
  /-- P02: the child is a child of the mother and father whose paternity and support are already in issue before the court. -/
  childOfParentsAlreadyInIssue : Bool := false
  /-- P03: final judgment in the underlying action has already been entered. (Either way, no leave is needed for paternity/support.) -/
  afterFinalJudgment : Bool := false
  deriving DecidableEq, Repr

/-- True if the supplemental pleading may be allowed/filed under (a) or (b): for the general kind, material facts occurring after the former pleading (on motion); for paternity/support, child support is an issue and the child is of the parents already in issue. -/
-- (a) "may be allowed, on motion, to make a supplemental complaint or answer, alleging facts
-- material to the case occurring after the former complaint or answer."
-- (b) "in any action in which the support of children is an issue, file a supplemental complaint
-- seeking a judgment or order of paternity or support for a child of the mother and father of the
-- child whose paternity and support are already in issue before the court."
-- Plainest reading: each kind is tested only against its own subdivision.
def maySupplement (c : Case) : Bool :=
  match c.kind with
  | Kind.generalSupplemental => c.factsMaterial && c.factsOccurredAfterFormerPleading
  | Kind.paternityOrSupport => c.childSupportIsIssue && c.childOfParentsAlreadyInIssue

/-- True if leave of court (a motion) is required to file it: true for the general kind, false for paternity/support complaints before or after final judgment (P01, P03). -/
-- "A supplemental complaint for paternity or child support may be filed without leave of court
-- either before or after final judgment in the underlying action."
def needsLeaveOfCourt (c : Case) : Bool :=
  match c.kind with
  | Kind.generalSupplemental => true
  | Kind.paternityOrSupport => false

#guard maySupplement {} = true
#guard maySupplement { factsMaterial := false } = false
#guard maySupplement { factsOccurredAfterFormerPleading := false } = false
#guard maySupplement { kind := Kind.paternityOrSupport } = false
#guard maySupplement { kind := Kind.paternityOrSupport, childSupportIsIssue := true } = false
#guard maySupplement { kind := Kind.paternityOrSupport, childOfParentsAlreadyInIssue := true } = false
#guard maySupplement { kind := Kind.paternityOrSupport, childSupportIsIssue := true, childOfParentsAlreadyInIssue := true } = true
#guard maySupplement { kind := Kind.paternityOrSupport, childSupportIsIssue := true, childOfParentsAlreadyInIssue := true, factsMaterial := false } = true
#guard needsLeaveOfCourt {} = true
#guard needsLeaveOfCourt { kind := Kind.paternityOrSupport } = false
#guard needsLeaveOfCourt { kind := Kind.paternityOrSupport, afterFinalJudgment := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- general: material later facts (P01): material facts occurring after former pleading
#guard (maySupplement {kind := Kind.generalSupplemental} == true)

-- general: not material (P01): facts must be material
#guard (maySupplement {kind := Kind.generalSupplemental, factsMaterial := false} == false)

-- general: facts before former pleading (P01): facts must occur after former pleading
#guard (maySupplement {kind := Kind.generalSupplemental, factsOccurredAfterFormerPleading := false} == false)

-- general: neither (P01): both requirements fail
#guard (maySupplement {kind := Kind.generalSupplemental, factsMaterial := false, factsOccurredAfterFormerPleading := false} == false)

-- general: child support facts don't help (P01 P02): general kind still needs material facts
#guard (maySupplement {kind := Kind.generalSupplemental, factsMaterial := false, childSupportIsIssue := true, childOfParentsAlreadyInIssue := true} == false)

-- paternity: both conditions (P02): support in issue, child of the same parents
#guard (maySupplement {kind := Kind.paternityOrSupport, childSupportIsIssue := true, childOfParentsAlreadyInIssue := true} == true)

-- paternity: support not in issue (P02): must be action where support of children is in issue
#guard (maySupplement {kind := Kind.paternityOrSupport, childSupportIsIssue := false, childOfParentsAlreadyInIssue := true} == false)

-- paternity: different parents (P02): child must be of the mother and father already in issue
#guard (maySupplement {kind := Kind.paternityOrSupport, childSupportIsIssue := true, childOfParentsAlreadyInIssue := false} == false)

-- paternity: after final judgment (P02 P03): may be filed before or after final judgment
#guard (maySupplement {kind := Kind.paternityOrSupport, childSupportIsIssue := true, childOfParentsAlreadyInIssue := true, afterFinalJudgment := true} == true)

-- paternity: later-facts test not required (P02): (b) does not require facts occurring after the former pleading
#guard (maySupplement {kind := Kind.paternityOrSupport, childSupportIsIssue := true, childOfParentsAlreadyInIssue := true, factsOccurredAfterFormerPleading := false} == true)

-- leave: general (P01): allowed on motion
#guard (needsLeaveOfCourt {kind := Kind.generalSupplemental} == true)

-- leave: paternity before judgment (P03): without leave of court
#guard (needsLeaveOfCourt {kind := Kind.paternityOrSupport, childSupportIsIssue := true, childOfParentsAlreadyInIssue := true} == false)

-- leave: paternity after judgment (P03): without leave before or after final judgment
#guard (needsLeaveOfCourt {kind := Kind.paternityOrSupport, childSupportIsIssue := true, childOfParentsAlreadyInIssue := true, afterFinalJudgment := true} == false)

-- audit 1 case 0 (whole section): Subdivision (b) is available only where child support is already an issue and the child is of the parents already in issue. Here both facts are false (defaults), so the paternity/support supplemental complaint is not authorized.
#guard !(maySupplement { kind := Kind.paternityOrSupport } == true)

end CaliforniaLaw.CCP.S464
