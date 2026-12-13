/-!
# Labor Code § 1101

Status: **passed**

## The law

Stats. 1937, Ch. 90. In force from between 1937-01-01 and 1939-01-01 (exact day not in files).

**P01** No employer shall make, adopt, or enforce any rule, regulation, or policy:

**P02** (a) Forbidding or preventing employees from engaging or participating in politics or from becoming candidates for public office.

**P03** (b) Controlling or directing, or tending to control or direct the political activities or affiliations of employees.
-/

/-!
## Choices made where the text is open

- (a) "engaging or participating in politics or from becoming candidates": read as two separate prohibited aims, either one enough.
- (b) "political activities or affiliations": read as either one enough.
- "tending to control or direct": how strong a tendency counts is for a court; the facts are taken as given booleans.
- Exact in-force date of the 1937 text is not in the files.
-/

/-!
## Points a checker marked as unclear or missing

- Whether the actor is an 'employer', and whether the measure is a 'rule, regulation, or policy', are folded into a single boolean.
-/

namespace CaliforniaLaw.LAB.S1101

/-- Facts about one employer rule, regulation, or policy. -/
structure Case where
  /-- The employer makes, adopts, or enforces the rule, regulation, or policy (P01). -/
  employerMakesAdoptsOrEnforces : Bool := true
  /-- It forbids or prevents employees from engaging or participating in politics (P02). -/
  forbidsPolitics : Bool := false
  /-- It forbids or prevents employees from becoming candidates for public office (P02). -/
  forbidsCandidacy : Bool := false
  /-- It controls or directs, or tends to control or direct, employees' political activities (P03). -/
  controlsPoliticalActivities : Bool := false
  /-- It controls or directs, or tends to control or direct, employees' political affiliations (P03). -/
  controlsPoliticalAffiliations : Bool := false
  deriving DecidableEq, Repr

/-- Whether the employer's conduct violates the section (P01-P03). Does NOT cover remedies or penalties. -/
-- "No employer shall make, adopt, or enforce any rule, regulation, or policy: (a) Forbidding or preventing employees from engaging or participating in politics or from becoming candidates for public office. (b) Controlling or directing, or tending to control or direct, the political activities or affiliations of employees."
-- (a) and (b) are alternatives; within each, "or" means any one suffices.
def isProhibited (c : Case) : Bool :=
  c.employerMakesAdoptsOrEnforces
    && (c.forbidsPolitics || c.forbidsCandidacy
        || c.controlsPoliticalActivities || c.controlsPoliticalAffiliations)

#guard isProhibited {} = false
#guard isProhibited { forbidsPolitics := true } = true
#guard isProhibited { forbidsCandidacy := true } = true
#guard isProhibited { controlsPoliticalActivities := true } = true
#guard isProhibited { controlsPoliticalAffiliations := true } = true
#guard isProhibited { forbidsPolitics := true, employerMakesAdoptsOrEnforces := false } = false
#guard isProhibited { forbidsPolitics := true, forbidsCandidacy := true, controlsPoliticalActivities := true, controlsPoliticalAffiliations := true } = true
#guard isProhibited { employerMakesAdoptsOrEnforces := false } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nothing political (P01): no prohibited content
#guard (isProhibited {} == false)

-- forbids politics (P01 P02): (a)
#guard (isProhibited {forbidsPolitics := true} == true)

-- forbids candidacy (P01 P02): (a)
#guard (isProhibited {forbidsCandidacy := true} == true)

-- controls activities (P01 P03): (b)
#guard (isProhibited {controlsPoliticalActivities := true} == true)

-- controls affiliations (P01 P03): (b)
#guard (isProhibited {controlsPoliticalAffiliations := true} == true)

-- all four (P01 P02 P03): (a) and (b)
#guard (isProhibited {forbidsPolitics := true, forbidsCandidacy := true, controlsPoliticalActivities := true, controlsPoliticalAffiliations := true} == true)

-- not made/adopted/enforced by employer (P01): only employer making, adopting, or enforcing
#guard (isProhibited {employerMakesAdoptsOrEnforces := false, forbidsPolitics := true} == false)

-- not employer, controls affiliations (P01 P03): only employer making, adopting, or enforcing
#guard (isProhibited {employerMakesAdoptsOrEnforces := false, controlsPoliticalAffiliations := true} == false)

-- explicit employer none (P01): no prohibited content
#guard (isProhibited {employerMakesAdoptsOrEnforces := true} == false)

-- candidacy and affiliations (P02 P03): either suffices
#guard (isProhibited {forbidsCandidacy := true, controlsPoliticalAffiliations := true} == true)

-- politics and activities (P02 P03): either suffices
#guard (isProhibited {forbidsPolitics := true, controlsPoliticalActivities := true} == true)

-- not employer nothing (P01): nothing
#guard (isProhibited {employerMakesAdoptsOrEnforces := false} == false)

end CaliforniaLaw.LAB.S1101
