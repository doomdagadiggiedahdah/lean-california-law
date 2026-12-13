/-!
# Labor Code § 1299

Status: **passed**

## The law

Stats. 2017, Ch. 561, Sec. 150 (AB 1516, 2017-18 session). In force from 2018-01-01.

**P01** Every person, or agent or officer thereof, employing minors, either directly or indirectly through third persons, shall keep on file all permits and certificates, either to work or to employ, issued under this chapter or Part 27 (commencing with Section 48000) of the Education Code.

**P02** The files shall be open at all times to the inspection of the school attendance and probation officers, the State Board of Education, and the officers of the Division of Labor Standards Enforcement.
-/

/-!
## Choices made where the text is open

- "the school attendance and probation officers" is read as two kinds of officer (school attendance officers; probation officers), not one combined role.
- The inspection duty is applied only to an employer of minors; a person who employs no minors has no files to open.
- Whether the files must be open to a listed inspector when the employer of minors has 0 permits issued, so there is nothing on file.
-/

namespace CaliforniaLaw.LAB.S1299

/-- Who asks to inspect the files (P02). -/
inductive Inspector where
  /-- School attendance officer. -/
  | schoolAttendance
  /-- Probation officer. -/
  | probation
  /-- The State Board of Education. -/
  | stateBoardOfEducation
  /-- Officer of the Division of Labor Standards Enforcement. -/
  | dlse
  /-- Anyone else. -/
  | other
  deriving DecidableEq, Repr

structure Case where
  /-- The person (or their agent or officer) employs minors, directly or through third persons (P01). -/
  employsMinors : Bool := false
  /-- Number of permits and certificates, to work or to employ, issued under this chapter or Part 27 of the Education Code, for the minors employed (P01). -/
  permitsIssued : Nat := 0
  /-- Who asks to inspect the files (P02). -/
  inspector : Inspector := Inspector.other
  deriving DecidableEq, Repr

/-- The number of permits and certificates the employer must keep on file. Does not cover how long to keep them. -/
/- P01: "Every person, or agent or officer thereof, employing minors, either directly or indirectly through third persons, shall keep on file all permits and certificates, either to work or to employ, issued under this chapter or Part 27 (commencing with Section 48000) of the Education Code."
   "All" permits: the whole issued count must be kept. -/
def permitsRequiredOnFile (c : Case) : Nat :=
  if c.employsMinors then c.permitsIssued else 0

/-- True if the employer must make the files open to this inspector at any time. Does not cover access by other persons. -/
/- P02: "The files shall be open at all times to the inspection of the school attendance and probation officers, the State Board of Education, and the officers of the Division of Labor Standards Enforcement."
   Read as four listed inspectors; the duty exists only for an employer of minors. -/
def mustOpenFilesToInspector (c : Case) : Bool :=
  c.employsMinors &&
    (match c.inspector with
     | Inspector.other => false
     | _ => true)

#guard permitsRequiredOnFile {} = 0
#guard permitsRequiredOnFile { employsMinors := true, permitsIssued := 3 } = 3
#guard permitsRequiredOnFile { employsMinors := true, permitsIssued := 0 } = 0
#guard permitsRequiredOnFile { employsMinors := false, permitsIssued := 3 } = 0
#guard mustOpenFilesToInspector { employsMinors := true, inspector := Inspector.schoolAttendance } = true
#guard mustOpenFilesToInspector { employsMinors := true, inspector := Inspector.probation } = true
#guard mustOpenFilesToInspector { employsMinors := true, inspector := Inspector.stateBoardOfEducation } = true
#guard mustOpenFilesToInspector { employsMinors := true, inspector := Inspector.dlse } = true
#guard mustOpenFilesToInspector { employsMinors := true, inspector := Inspector.other } = false
#guard mustOpenFilesToInspector { employsMinors := false, inspector := Inspector.dlse } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- employer keeps all permits (P01): all permits and certificates
#guard (permitsRequiredOnFile {employsMinors := true, permitsIssued := 3} == 3)

-- one permit (P01): all of them
#guard (permitsRequiredOnFile {employsMinors := true, permitsIssued := 1} == 1)

-- zero permits (P01): none were issued
#guard (permitsRequiredOnFile {employsMinors := true, permitsIssued := 0} == 0)

-- not employing minors (P01): the duty applies only to employers of minors
#guard (permitsRequiredOnFile {employsMinors := false, permitsIssued := 5} == 0)

-- many permits (P01): all of them
#guard (permitsRequiredOnFile {employsMinors := true, permitsIssued := 250} == 250)

-- school attendance officer (P02): listed
#guard (mustOpenFilesToInspector {employsMinors := true, permitsIssued := 2, inspector := Inspector.schoolAttendance} == true)

-- probation officer (P02): listed
#guard (mustOpenFilesToInspector {employsMinors := true, permitsIssued := 2, inspector := Inspector.probation} == true)

-- State Board of Education (P02): listed
#guard (mustOpenFilesToInspector {employsMinors := true, permitsIssued := 2, inspector := Inspector.stateBoardOfEducation} == true)

-- DLSE officer (P02): listed
#guard (mustOpenFilesToInspector {employsMinors := true, permitsIssued := 2, inspector := Inspector.dlse} == true)

-- other person (P02): not listed
#guard (mustOpenFilesToInspector {employsMinors := true, permitsIssued := 2, inspector := Inspector.other} == false)

-- not employing minors, DLSE asks (P01 P02): no duty to keep files, so no duty to open them
#guard (mustOpenFilesToInspector {employsMinors := false, permitsIssued := 2, inspector := Inspector.dlse} == false)

-- not employing minors, probation asks (P01 P02): no duty
#guard (mustOpenFilesToInspector {employsMinors := false, inspector := Inspector.probation} == false)

end CaliforniaLaw.LAB.S1299
