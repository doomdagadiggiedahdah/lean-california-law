/-!
# Labor Code § 1406

Status: **passed**

## The law

Stats. 2022, Ch. 752, Sec. 3 (AB 1601, 2021-22 session). In force from 2023-01-01.

**P01** (a) In any investigation or proceeding under this chapter, the Labor Commissioner has, in addition to all other powers granted by law, the authority to examine the books and records of an employer.

**P02** (b) The Labor Commissioner may enforce the notice requirements in Section 1401 and subdivision (a) of Section 1410, including investigating an alleged violation and ordering appropriate temporary relief to mitigate the violation pending the completion of a full investigation or hearing, through the procedures set forth in Section 98.3 or
1197.1, including by issuance of a citation against an employer who violates this chapter.

**P03** If a citation is issued, the procedures for issuing, contesting, and enforcing judgments for citations and civil penalties issued by the commissioner shall be the same as those set forth in Section 1197.1, as appropriate.
-/

/-!
## Choices made where the text is open

- The citation power in P02 depends only on which provision was violated. Must the matter also be under this chapter? I assumed not.
- P02 says the procedures are those of Section 98.3 "or" 1197.1, and P03 says "as appropriate". Which procedure applies in which case is left to the other sections and is not modelled.
- Which actions count as "appropriate temporary relief" is left to the Labor Commissioner and is not modelled.
- Whether a 1401 or 1410(a) notice violation may be enforced/cited when the matter is not an investigation or proceeding "under this chapter" (P02 does not repeat the P01 qualifier).
- P02 closes with "issuance of a citation against an employer who violates this chapter", which could be read as allowing a citation for any chapter violation, not only the notice requirements; the test above treats the enforcement package as tied to the notice requirements.
-/

/-!
## Points a checker marked as unclear or missing

- P02 — 'including by issuance of a citation against an employer who violates this chapter' could be read as a general power to cite any violation of the chapter. The code limits this section's enforcement and citation power to the notice requirements of §1401 and §1410(a), which the sentence's structure fairly supports.
- P02-P03 — the choice between §98.3 and §1197.1 procedures, temporary relief, and the procedures for contesting citations are not modeled.
-/

namespace CaliforniaLaw.LAB.S1406

/-- Which provision an employer is alleged to have violated. -/
inductive Violation where
  /-- Notice requirements in Section 1401 (P02). -/
  | notice1401
  /-- Notice requirements in subdivision (a) of Section 1410 (P02). -/
  | notice1410a
  /-- Any other requirement of the chapter. -/
  | otherChapterProvision
  deriving DecidableEq, Repr

/-- Facts about an alleged employer violation. -/
structure Case where
  /-- The provision allegedly violated (P02). -/
  violation : Violation := Violation.otherChapterProvision
  /-- Whether the matter is an investigation or proceeding under this chapter (P01). -/
  underThisChapter : Bool := true
  deriving DecidableEq, Repr

/-- Whether the Labor Commissioner may, under this section, enforce the violation by investigation, temporary relief and a citation (P02). True only for violations of Section 1401 or Section 1410(a) notice requirements. Does NOT cover powers granted elsewhere, or the books-and-records power (P01). -/
-- P02: "The Labor Commissioner may enforce the notice requirements in Section 1401 and
--   subdivision (a) of Section 1410, including investigating an alleged violation and ordering
--   appropriate temporary relief ... through the procedures set forth in Section 98.3 or 1197.1,
--   including by issuance of a citation against an employer who violates this chapter."
-- Reading chosen: this power depends only on which provision was violated, not on underThisChapter.
def mayCiteViolation (c : Case) : Bool :=
  match c.violation with
  | Violation.notice1401 => true
  | Violation.notice1410a => true
  | Violation.otherChapterProvision => false

/-- Whether the Labor Commissioner may examine the employer's books and records (P01): in any investigation or proceeding under this chapter. -/
-- P01: "In any investigation or proceeding under this chapter, the Labor Commissioner has, in
--   addition to all other powers granted by law, the authority to examine the books and records
--   of an employer."
def mayExamineBooks (c : Case) : Bool :=
  c.underThisChapter

#guard mayCiteViolation { violation := Violation.notice1401 } == true
#guard mayCiteViolation { violation := Violation.notice1410a } == true
#guard mayCiteViolation { violation := Violation.otherChapterProvision } == false
#guard mayCiteViolation { violation := Violation.notice1401, underThisChapter := false } == true
#guard mayCiteViolation {} == false
#guard mayExamineBooks { underThisChapter := true } == true
#guard mayExamineBooks { underThisChapter := false } == false
#guard mayExamineBooks { violation := Violation.notice1401 } == true
#guard mayExamineBooks { violation := Violation.otherChapterProvision, underThisChapter := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- cite 1401 notice (P02): may enforce 1401 notice requirements
#guard (mayCiteViolation {violation := Violation.notice1401} == true)

-- cite 1410(a) notice (P02): may enforce 1410(a) notice requirements
#guard (mayCiteViolation {violation := Violation.notice1410a} == true)

-- cite other provision (P02): enforcement power granted only for the notice requirements
#guard (mayCiteViolation {violation := Violation.otherChapterProvision} == false)

-- books, 1401 under chapter (P01): any investigation under this chapter
#guard (mayExamineBooks {violation := Violation.notice1401, underThisChapter := true} == true)

-- books, 1410a under chapter (P01): any investigation under this chapter
#guard (mayExamineBooks {violation := Violation.notice1410a, underThisChapter := true} == true)

-- books, other under chapter (P01): any investigation under this chapter, not limited to notice
#guard (mayExamineBooks {violation := Violation.otherChapterProvision, underThisChapter := true} == true)

-- books, not under chapter (other) (P01): power only in proceedings under this chapter
#guard (mayExamineBooks {violation := Violation.otherChapterProvision, underThisChapter := false} == false)

-- books, not under chapter (1401) (P01): power only in proceedings under this chapter
#guard (mayExamineBooks {violation := Violation.notice1401, underThisChapter := false} == false)

-- books, not under chapter (1410a) (P01): power only in proceedings under this chapter
#guard (mayExamineBooks {violation := Violation.notice1410a, underThisChapter := false} == false)

-- 1401 both powers (P01 P02): both apply in chapter investigation of 1401
#guard ((mayCiteViolation {violation := Violation.notice1401} && mayExamineBooks {violation := Violation.notice1401}) == true)

-- other: books yes, cite no (P01 P02): books power general, citation power only for notices
#guard ((mayExamineBooks {violation := Violation.otherChapterProvision} && !mayCiteViolation {violation := Violation.otherChapterProvision}) == true)

-- default case (P01 P02): default is other provision under the chapter
#guard ((mayExamineBooks {} && !mayCiteViolation {}) == true)

end CaliforniaLaw.LAB.S1406
