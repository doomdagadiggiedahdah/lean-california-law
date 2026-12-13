/-!
# Labor Code § 558.1

Status: **passed**

## The law

Stats. 2015, Ch. 803, Sec. 10 (SB 588, 2015-16 session). In force from 2016-01-01.

**P01** (a) Any employer or other person acting on behalf of an employer, who violates, or causes to be violated, any provision regulating minimum wages or hours and days of work in any order of the Industrial Welfare Commission, or violates, or causes to be violated, Sections 203, 226, 226.7, 1193.6, 1194, or 2802, may be held liable as the employer for such violation.

**P02** (b) For purposes of this section, the term “other person acting on behalf of an employer” is limited to a natural person who is an owner, director, officer, or managing agent of the employer, and the term “managing agent” has the same meaning as in subdivision (b) of Section 3294 of the Civil Code.

**P03** (c) Nothing in this section shall be construed to limit the definition of employer under existing law.
-/

/-!
## Choices made where the text is open

- "May be held liable" is read as a power or permission, so true means liability is allowed, not required.
- The employer itself is treated as qualifying whether or not it is a natural person; the "natural person" limit in (b) applies only to "other person acting on behalf of an employer".
- Whether a person is a "managing agent" under Civil Code 3294(b) is a header fact; its meaning is not in this section.
- The text "minimum wages or hours and days of work in any order of the IWC" is taken as one category (iwcOrderWageHours); the header does not split wages from hours.
-/

/-!
## Points a checker marked as unclear or missing

- 'may be held liable' is permissive. liableAsEmployer = true is read as eligibility for liability, not as a finding of liability.
- P03 (existing employer definitions not limited) is outside the model. Role.employer is taken as given.
- Civil Code 3294(b) 'managing agent' is not defined in this section. It is taken as an input Bool.
-/

namespace CaliforniaLaw.LAB.S558_1

/-- The provision violated (P01). -/
inductive Provision where
  /-- A provision on minimum wages or hours and days of work in an Industrial Welfare Commission order. -/
  | iwcOrderWageHours
  /-- Labor Code section 203. -/
  | s203
  /-- Labor Code section 226. -/
  | s226
  /-- Labor Code section 226.7. -/
  | s2267
  /-- Labor Code section 1193.6. -/
  | s11936
  /-- Labor Code section 1194. -/
  | s1194
  /-- Labor Code section 2802. -/
  | s2802
  /-- Any other provision. -/
  | other
  deriving DecidableEq, Repr

/-- The person's role relative to the employer (P02). -/
inductive Role where
  /-- The employer itself. -/
  | employer
  /-- Owner of the employer. -/
  | owner
  /-- Director of the employer. -/
  | director
  /-- Officer of the employer. -/
  | officer
  /-- Managing agent of the employer. -/
  | managingAgent
  /-- Any other person. -/
  | other
  deriving DecidableEq, Repr

/-- A violation and the person alleged to be liable. -/
structure Case where
  /-- Provision violated (P01). -/
  provision : Provision := Provision.iwcOrderWageHours
  /-- Person's role (P02). -/
  role : Role := Role.other
  /-- The person is a natural person (not an entity) (P02). -/
  isNaturalPerson : Bool := true
  /-- The person violated, or caused to be violated, the provision (P01). -/
  violatedOrCaused : Bool := true
  /-- For role managingAgent: the person meets the meaning of "managing agent" in Civil Code 3294(b) (P02). -/
  meetsCivil3294bManagingAgent : Bool := false
  deriving DecidableEq, Repr

/-- Helper: the provision is one listed in subdivision (a). -/
/- (a) "...any provision regulating minimum wages or hours and days of work in any order of the
   Industrial Welfare Commission, or ... Sections 203, 226, 226.7, 1193.6, 1194, or 2802" -/
def provisionCovered (p : Provision) : Bool :=
  match p with
  | Provision.other => false
  | _ => true

/-- Helper: the person is the employer or an "other person acting on behalf of an employer". -/
/- (b) "the term 'other person acting on behalf of an employer' is limited to a natural person who
   is an owner, director, officer, or managing agent of the employer, and the term 'managing
   agent' has the same meaning as in subdivision (b) of Section 3294 of the Civil Code."
   "Natural person" qualifies all four roles. The employer itself needs no such limit. -/
def personQualifies (c : Case) : Bool :=
  match c.role with
  | Role.employer => true
  | Role.owner => c.isNaturalPerson
  | Role.director => c.isNaturalPerson
  | Role.officer => c.isNaturalPerson
  | Role.managingAgent => c.isNaturalPerson && c.meetsCivil3294bManagingAgent
  | Role.other => false

/-- Whether the person may be held liable as the employer under this section. Does NOT cover liability under the existing definition of employer in other law (P03). -/
/- (a) "Any employer or other person acting on behalf of an employer, who violates, or causes to
   be violated, any provision ... may be held liable as the employer for such violation." -/
def liableAsEmployer (c : Case) : Bool :=
  c.violatedOrCaused && provisionCovered c.provision && personQualifies c

#guard liableAsEmployer ({ role := Role.employer } : Case)
#guard liableAsEmployer ({ role := Role.employer, isNaturalPerson := false } : Case)
#guard liableAsEmployer ({ role := Role.owner } : Case)
#guard !liableAsEmployer ({ role := Role.owner, isNaturalPerson := false } : Case)
#guard liableAsEmployer ({ role := Role.director, provision := Provision.s203 } : Case)
#guard liableAsEmployer ({ role := Role.officer, provision := Provision.s2802 } : Case)
#guard !liableAsEmployer ({ role := Role.managingAgent } : Case)
#guard liableAsEmployer ({ role := Role.managingAgent, meetsCivil3294bManagingAgent := true } : Case)
#guard !liableAsEmployer ({ role := Role.managingAgent, meetsCivil3294bManagingAgent := true, isNaturalPerson := false } : Case)
#guard !liableAsEmployer ({ role := Role.other } : Case)
#guard !liableAsEmployer ({ role := Role.employer, provision := Provision.other } : Case)
#guard !liableAsEmployer ({ role := Role.owner, violatedOrCaused := false } : Case)

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- employer, IWC wage order (P01): any employer who violates
#guard (liableAsEmployer {role := Role.employer} == true)

-- employer entity (P01): natural person limit is only for other persons
#guard (liableAsEmployer {role := Role.employer, isNaturalPerson := false, provision := Provision.s203} == true)

-- owner natural person, s226 (P01 P02): owner is a person acting on behalf
#guard (liableAsEmployer {role := Role.owner, provision := Provision.s226} == true)

-- owner entity (P02): must be a natural person
#guard (liableAsEmployer {role := Role.owner, isNaturalPerson := false} == false)

-- director, s2267 (P01 P02): director, listed section
#guard (liableAsEmployer {role := Role.director, provision := Provision.s2267} == true)

-- officer, s11936 (P01 P02): officer, listed section
#guard (liableAsEmployer {role := Role.officer, provision := Provision.s11936} == true)

-- officer, s1194 (P01 P02): listed section
#guard (liableAsEmployer {role := Role.officer, provision := Provision.s1194} == true)

-- director, s2802 (P01 P02): listed section
#guard (liableAsEmployer {role := Role.director, provision := Provision.s2802} == true)

-- managing agent meeting 3294(b) (P02): managing agent per Civil Code 3294(b)
#guard (liableAsEmployer {role := Role.managingAgent, meetsCivil3294bManagingAgent := true} == true)

-- managing agent not meeting 3294(b) (P02): term has the meaning of 3294(b)
#guard (liableAsEmployer {role := Role.managingAgent} == false)

-- other person (P02): limited to owner, director, officer, managing agent
#guard (liableAsEmployer {role := Role.other} == false)

-- officer, other provision (P01): not a listed provision
#guard (liableAsEmployer {role := Role.officer, provision := Provision.other} == false)

-- employer, other provision (P01): not a listed provision
#guard (liableAsEmployer {role := Role.employer, provision := Provision.other} == false)

-- officer did not violate or cause (P01): must violate or cause violation
#guard (liableAsEmployer {role := Role.officer, violatedOrCaused := false} == false)

end CaliforniaLaw.LAB.S558_1
