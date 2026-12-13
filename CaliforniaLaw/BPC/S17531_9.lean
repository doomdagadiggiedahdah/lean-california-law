/-!
# Business and Professions Code § 17531.9

Status: **passed**

## The law

Stats. 1965, Ch. 725. In force from between 1965-01-01 and 1967-01-01 (exact day not in files).

**P01** Any person violating any of the provisions of Section 17531.7 or 17531.8 may be enjoined by any superior court of competent jurisdiction upon action for injunction, brought by the Attorney General or any district attorney in this state, and the superior court shall, after proof of violation, issue an injunction or other appropriate order restraining such conduct.

**P02** This injunctive remedy shall not be construed to limit the district attorney of the county wherein the violation occurred from prosecuting criminal action for any violations of Section 17531.7 or 17531.8.
-/

/-!
## Points a checker marked as unclear or missing

- P02 (the county DA's criminal prosecution is not limited) is not modelled. It does not change mustIssueInjunction.
- 'superior court' and 'of competent jurisdiction' are merged into one Bool.
-/

namespace CaliforniaLaw.BPC.S17531_9

/-- Who brings the injunction action. -/
inductive Plaintiff where
  /-- The Attorney General (P01). -/
  | attorneyGeneral
  /-- A district attorney in this state (P01). -/
  | districtAttorney
  /-- Anyone else (P01). -/
  | other
  deriving DecidableEq, Repr

/-- An action for injunction. -/
structure Case where
  /-- Who brings the action (P01). -/
  plaintiff : Plaintiff := Plaintiff.other
  /-- The action is brought in a superior court of competent jurisdiction (P01). -/
  superiorCourt : Bool := true
  /-- A violation of Section 17531.7 or 17531.8 has been proved (P01). Those sections are not in this section; one yes/no field. -/
  violationProved : Bool := false
  deriving DecidableEq, Repr

/-- True if the court must issue an injunction or other appropriate order restraining the conduct (P01). Does NOT cover criminal prosecution, which P02 says this remedy does not limit. -/
-- "Any person violating any of the provisions of Section 17531.7 or 17531.8 may be
-- enjoined by any superior court of competent jurisdiction upon action for injunction,
-- brought by the Attorney General or any district attorney in this state, and the
-- superior court shall, after proof of violation, issue an injunction or other
-- appropriate order restraining such conduct."
def mustIssueInjunction (c : Case) : Bool :=
  (c.plaintiff == Plaintiff.attorneyGeneral || c.plaintiff == Plaintiff.districtAttorney)
    && c.superiorCourt && c.violationProved

#guard mustIssueInjunction { plaintiff := .attorneyGeneral, violationProved := true } == true
#guard mustIssueInjunction { plaintiff := .districtAttorney, violationProved := true } == true
#guard mustIssueInjunction { plaintiff := .other, violationProved := true } == false
#guard mustIssueInjunction { plaintiff := .attorneyGeneral, violationProved := false } == false
#guard mustIssueInjunction { plaintiff := .districtAttorney, violationProved := false } == false
#guard mustIssueInjunction { plaintiff := .attorneyGeneral, violationProved := true, superiorCourt := false } == false
#guard mustIssueInjunction { plaintiff := .districtAttorney, violationProved := true, superiorCourt := false } == false
#guard mustIssueInjunction {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- AG proves violation (P01): AG action, superior court, proof
#guard (mustIssueInjunction {plaintiff := Plaintiff.attorneyGeneral, violationProved := true} == true)

-- DA proves violation (P01): DA action, superior court, proof
#guard (mustIssueInjunction {plaintiff := Plaintiff.districtAttorney, violationProved := true} == true)

-- other plaintiff proves violation (P01): only AG or DA may bring the action
#guard (mustIssueInjunction {plaintiff := Plaintiff.other, violationProved := true} == false)

-- AG no proof (P01): after proof of violation
#guard (mustIssueInjunction {plaintiff := Plaintiff.attorneyGeneral, violationProved := false} == false)

-- DA no proof (P01): after proof of violation
#guard (mustIssueInjunction {plaintiff := Plaintiff.districtAttorney} == false)

-- AG not superior court (P01): superior court of competent jurisdiction
#guard (mustIssueInjunction {plaintiff := Plaintiff.attorneyGeneral, superiorCourt := false, violationProved := true} == false)

-- DA not superior court (P01): superior court of competent jurisdiction
#guard (mustIssueInjunction {plaintiff := Plaintiff.districtAttorney, superiorCourt := false, violationProved := true} == false)

-- defaults (P01): other plaintiff, no proof
#guard (mustIssueInjunction {} == false)

-- other plaintiff, not superior (P01): fails two conditions
#guard (mustIssueInjunction {plaintiff := Plaintiff.other, superiorCourt := false, violationProved := true} == false)

-- AG, not superior, no proof (P01): fails two conditions
#guard (mustIssueInjunction {plaintiff := Plaintiff.attorneyGeneral, superiorCourt := false} == false)

-- AG explicit superior (P01): all met
#guard (mustIssueInjunction {plaintiff := Plaintiff.attorneyGeneral, superiorCourt := true, violationProved := true} == true)

-- DA explicit superior (P01): all met
#guard (mustIssueInjunction {plaintiff := Plaintiff.districtAttorney, superiorCourt := true, violationProved := true} == true)

end CaliforniaLaw.BPC.S17531_9
