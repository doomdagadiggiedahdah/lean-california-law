/-!
# Labor Code § 1394

Status: **passed**

## The law

Stats. 2017, Ch. 561, Sec. 168 (AB 1516, 2017-18 session). In force from 2018-01-01.

**P01** This chapter and Chapter 2 (commencing with Section 1285) do not prohibit or prevent either of the following:

**P02** (a) The employment of any minor at agricultural, horticultural, viticultural, or domestic labor during the time the public schools are not in session, or during other than school hours, when the work performed is for or under the control of his parent or guardian and is performed upon or in connection with premises owned, operated or controlled by the parent or guardian.

**P03** However, nothing herein shall permit children under schoolage to work at these occupations while the public schools are in session.

**P04** (b) The full-time employment of minors who meet all other legal employment
requirements, if they are exempt from compulsory school attendance under Section 48231 of the Education Code.
-/

/-!
## Choices made where the text is open

- P02: "during the time the public schools are not in session, or during other than school hours" - I read it as either condition being enough.
- P03: "children under schoolage" - I take it to remove the (a) exception for under-school-age minors whenever schools are in session, even outside school hours.
- P02: the parent conditions ("for or under the control of" and "upon or in connection with premises") are both required.
- P03 restricts "these occupations" only; I applied it to exception (a) only, not (b).
- Part-time employment of an exempt minor who meets all other requirements: (b) speaks only of full-time employment; whether part-time is also not prevented is not stated.
- Whether P03 ("nothing herein shall permit children under schoolage ...") also limits exception (b) for an under-schoolage minor exempt under 48231 while schools are in session.
-/

/-!
## Points a checker marked as unclear or missing

- P03 ('nothing herein') is applied only to (a), not (b). That is a fair reading, because the proviso sits inside (a).
- exceptionB requires full-time employment. P04 exempts only 'full-time employment', so part-time work by a 48231-exempt minor is not covered by (b). That is a fair literal reading.
-/

namespace CaliforniaLaw.LAB.S1394

/-- Kind of work (P02). -/
inductive WorkKind where
  /-- Agricultural, horticultural, viticultural, or domestic labor. -/
  | farmOrDomestic
  /-- Any other work. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about one minor's employment. -/
structure Case where
  /-- Kind of work performed (P02). -/
  work : WorkKind := WorkKind.other
  /-- True if the public schools are in session at the time of the work (P02, P03). -/
  schoolsInSession : Bool := false
  /-- True if the work is during school hours (P02). -/
  duringSchoolHours : Bool := false
  /-- True if the work is for or under the control of the minor's parent or guardian (P02). -/
  forOrUnderParentControl : Bool := false
  /-- True if the work is on or in connection with premises owned, operated or controlled by the parent or guardian (P02). -/
  onParentPremises : Bool := false
  /-- True if the minor is under school age (P03). -/
  underSchoolAge : Bool := false
  /-- True if the employment is full-time (P04). -/
  fullTime : Bool := false
  /-- True if the minor meets all other legal employment requirements (P04). -/
  meetsOtherRequirements : Bool := false
  /-- True if the minor is exempt from compulsory school attendance under Education Code 48231 (P04). -/
  exemptUnder48231 : Bool := false
  deriving DecidableEq, Repr

-- P02: "(a) The employment of any minor at agricultural, horticultural, viticultural, or domestic
-- labor during the time the public schools are not in session, or during other than school hours,
-- when the work performed is for or under the control of his parent or guardian and is performed
-- upon or in connection with premises owned, operated or controlled by the parent or guardian."
-- P03: "However, nothing herein shall permit children under schoolage to work at these
-- occupations while the public schools are in session."
-- Reading: the time condition is "not in session" OR "not school hours"; the parent conditions
-- are both required; the P03 proviso removes under-school-age children whenever schools are in session.
def exceptionA (c : Case) : Bool :=
  c.work == WorkKind.farmOrDomestic
  && (!c.schoolsInSession || !c.duringSchoolHours)
  && c.forOrUnderParentControl
  && c.onParentPremises
  && !(c.underSchoolAge && c.schoolsInSession)

-- P04: "(b) The full-time employment of minors who meet all other legal employment requirements,
-- if they are exempt from compulsory school attendance under Section 48231 of the Education Code."
def exceptionB (c : Case) : Bool :=
  c.fullTime && c.meetsOtherRequirements && c.exemptUnder48231

-- P01: "do not prohibit or prevent either of the following" - either exception suffices.
/-- True if this chapter and Chapter 2 do not prohibit or prevent the employment, under exception (a) or (b) (P02-P04). Does NOT cover whether other law permits the work. -/
def employmentNotPrevented (c : Case) : Bool :=
  exceptionA c || exceptionB c

#guard employmentNotPrevented { work := .farmOrDomestic, forOrUnderParentControl := true, onParentPremises := true }
#guard !employmentNotPrevented { work := .farmOrDomestic, schoolsInSession := true, duringSchoolHours := true, forOrUnderParentControl := true, onParentPremises := true }
#guard employmentNotPrevented { work := .farmOrDomestic, schoolsInSession := true, duringSchoolHours := false, forOrUnderParentControl := true, onParentPremises := true }
#guard !employmentNotPrevented { work := .farmOrDomestic, schoolsInSession := true, duringSchoolHours := false, underSchoolAge := true, forOrUnderParentControl := true, onParentPremises := true }
#guard employmentNotPrevented { work := .farmOrDomestic, schoolsInSession := false, underSchoolAge := true, forOrUnderParentControl := true, onParentPremises := true }
#guard !employmentNotPrevented { work := .farmOrDomestic, forOrUnderParentControl := false, onParentPremises := true }
#guard !employmentNotPrevented { work := .farmOrDomestic, forOrUnderParentControl := true, onParentPremises := false }
#guard !employmentNotPrevented { work := .other, forOrUnderParentControl := true, onParentPremises := true }
#guard employmentNotPrevented { fullTime := true, meetsOtherRequirements := true, exemptUnder48231 := true }
#guard !employmentNotPrevented { fullTime := true, meetsOtherRequirements := true, exemptUnder48231 := false }
#guard !employmentNotPrevented { fullTime := true, meetsOtherRequirements := false, exemptUnder48231 := true }
#guard !employmentNotPrevented { fullTime := false, meetsOtherRequirements := true, exemptUnder48231 := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- farm work for parent, schools out (P02): exception (a) when schools not in session
#guard (employmentNotPrevented {work := WorkKind.farmOrDomestic, schoolsInSession := false, forOrUnderParentControl := true, onParentPremises := true} == true)

-- farm work, in session, outside school hours (P02): other than school hours
#guard (employmentNotPrevented {work := WorkKind.farmOrDomestic, schoolsInSession := true, duringSchoolHours := false, forOrUnderParentControl := true, onParentPremises := true} == true)

-- under school age, in session, outside hours (P02 P03): under-schoolage children may not work at these occupations while schools in session
#guard (employmentNotPrevented {work := WorkKind.farmOrDomestic, schoolsInSession := true, duringSchoolHours := false, forOrUnderParentControl := true, onParentPremises := true, underSchoolAge := true} == false)

-- under school age, schools out (P02 P03): P03 limit applies only while schools in session
#guard (employmentNotPrevented {work := WorkKind.farmOrDomestic, schoolsInSession := false, forOrUnderParentControl := true, onParentPremises := true, underSchoolAge := true} == true)

-- during school hours (P02): not outside session or school hours
#guard (employmentNotPrevented {work := WorkKind.farmOrDomestic, schoolsInSession := true, duringSchoolHours := true, forOrUnderParentControl := true, onParentPremises := true} == false)

-- other work for parent (P02): only agricultural/horticultural/viticultural/domestic labor
#guard (employmentNotPrevented {work := WorkKind.other, schoolsInSession := false, forOrUnderParentControl := true, onParentPremises := true} == false)

-- not for parent (P02): must be for or under control of parent
#guard (employmentNotPrevented {work := WorkKind.farmOrDomestic, schoolsInSession := false, forOrUnderParentControl := false, onParentPremises := true} == false)

-- not on parent premises (P02): must be on parent's premises
#guard (employmentNotPrevented {work := WorkKind.farmOrDomestic, schoolsInSession := false, forOrUnderParentControl := true, onParentPremises := false} == false)

-- full-time exempt minor (P04): exception (b)
#guard (employmentNotPrevented {fullTime := true, meetsOtherRequirements := true, exemptUnder48231 := true} == true)

-- full-time, not exempt (P04): must be exempt under 48231
#guard (employmentNotPrevented {fullTime := true, meetsOtherRequirements := true, exemptUnder48231 := false} == false)

-- full-time exempt, fails other requirements (P04): must meet all other legal requirements
#guard (employmentNotPrevented {fullTime := true, meetsOtherRequirements := false, exemptUnder48231 := true} == false)

-- nothing applies (P01): neither exception
#guard (employmentNotPrevented {} == false)

-- farm work during school hours, but (b) met (P02 P04): either exception suffices
#guard (employmentNotPrevented {work := WorkKind.farmOrDomestic, schoolsInSession := true, duringSchoolHours := true, fullTime := true, meetsOtherRequirements := true, exemptUnder48231 := true} == true)

end CaliforniaLaw.LAB.S1394
