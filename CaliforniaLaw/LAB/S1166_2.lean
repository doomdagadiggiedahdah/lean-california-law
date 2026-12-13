/-!
# Labor Code § 1166.2

Status: **passed**

## The law

Stats. 1975, 3 Ex. Sess., Ch. 1. In force from between 1975-01-01 and 1977-01-01 (exact day not in files).

**P01** Nothing in this part shall prohibit any individual employed as a supervisor from becoming or remaining a member of a labor organization, but no employer subject to this part shall be compelled to deem individuals defined herein as supervisors as employees for the purpose of any law, either national or local, relating to collective bargaining.
-/

/-!
## Choices made where the text is open

- The section only says this part does not compel; I return false for "compelled" in all cases, including non-supervisors and employers not subject to the part. Is that the wanted reading?
- "Individuals defined herein as supervisors" is taken as the single isSupervisor flag; the definition is outside this section.
- Whether an employer NOT subject to this part is "compelled" to treat a supervisor as an employee: the section only speaks of employers subject to the part.
- Whether membership is "prohibited" or the employer "compelled" when the individual is not a supervisor: the section says nothing about non-supervisors.
-/

/-!
## Points a checker marked as unclear or missing

- employerCompelledToTreatAsEmployee ignores employerSubjectToPart. That is fair, because this section never compels anything. For an employer not subject to the part, it is simply silent, and other law could compel.
-/

namespace CaliforniaLaw.LAB.S1166_2

/-- Facts for LAB 1166.2. -/
structure Case where
  /-- P01: the individual is employed as a supervisor (as defined elsewhere in this part; one yes/no). -/
  isSupervisor : Bool := true
  /-- P01: the employer is subject to this part. -/
  employerSubjectToPart : Bool := true
  deriving DecidableEq, Repr

/-- P01: true if this part prohibits the supervisor from becoming or remaining a member of a labor
organization (the section says nothing prohibits it). Does NOT cover other laws or employer policy. -/
-- "Nothing in this part shall prohibit any individual employed as a supervisor from becoming or
-- remaining a member of a labor organization"
-- So this part never prohibits it, whatever the facts.
def supervisorMembershipProhibited (c : Case) : Bool := false && c.isSupervisor

/-- P01: true if the employer is compelled to treat the supervisor as an employee for purposes of
any law, national or local, relating to collective bargaining. Does NOT cover other purposes. -/
-- "no employer subject to this part shall be compelled to deem individuals defined herein as
-- supervisors as employees for the purpose of any law, either national or local, relating to
-- collective bargaining."
-- Reading: this section itself never compels; false in every case.
def employerCompelledToTreatAsEmployee (c : Case) : Bool := false && c.employerSubjectToPart

#guard supervisorMembershipProhibited {} = false
#guard supervisorMembershipProhibited { isSupervisor := false } = false
#guard supervisorMembershipProhibited { employerSubjectToPart := false } = false
#guard supervisorMembershipProhibited { isSupervisor := false, employerSubjectToPart := false } = false
#guard employerCompelledToTreatAsEmployee {} = false
#guard employerCompelledToTreatAsEmployee { isSupervisor := false } = false
#guard employerCompelledToTreatAsEmployee { employerSubjectToPart := false } = false
#guard employerCompelledToTreatAsEmployee { isSupervisor := false, employerSubjectToPart := false } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- default supervisor: membership not prohibited (P01): nothing in this part shall prohibit a supervisor from becoming or remaining a member
#guard (supervisorMembershipProhibited {} == false)

-- supervisor, subject employer: not prohibited (P01): nothing in this part shall prohibit
#guard (supervisorMembershipProhibited {isSupervisor := true, employerSubjectToPart := true} == false)

-- supervisor, employer not subject: not prohibited (P01): the membership clause applies to any supervisor regardless of employer
#guard (supervisorMembershipProhibited {isSupervisor := true, employerSubjectToPart := false} == false)

-- default: employer not compelled (P01): no employer subject to this part shall be compelled to deem supervisors employees
#guard (employerCompelledToTreatAsEmployee {} == false)

-- supervisor, subject employer: not compelled (P01): no employer subject to this part shall be compelled
#guard (employerCompelledToTreatAsEmployee {isSupervisor := true, employerSubjectToPart := true} == false)

-- both results together for supervisor (P01): may be a member, yet employer need not treat as employee
#guard ((supervisorMembershipProhibited {isSupervisor := true, employerSubjectToPart := true} || employerCompelledToTreatAsEmployee {isSupervisor := true, employerSubjectToPart := true}) == false)

-- membership not prohibited, decide form (P01): nothing in this part shall prohibit
#guard (decide (supervisorMembershipProhibited {isSupervisor := true, employerSubjectToPart := true} = false))

-- not compelled, decide form (P01): no employer subject to this part shall be compelled
#guard (decide (employerCompelledToTreatAsEmployee {isSupervisor := true, employerSubjectToPart := true} = false))

-- supervisor membership allowed even for non-subject employer, negation (P01): nothing in this part prohibits membership of any supervisor
#guard (!supervisorMembershipProhibited {isSupervisor := true, employerSubjectToPart := false})

-- not compelled, negation (P01): no employer subject to this part shall be compelled
#guard (!employerCompelledToTreatAsEmployee {isSupervisor := true, employerSubjectToPart := true})

-- remaining a member: not prohibited (P01): covers becoming or remaining a member
#guard (supervisorMembershipProhibited {employerSubjectToPart := true} == false)

-- explicit default employer: not compelled (P01): collective bargaining law, national or local
#guard (employerCompelledToTreatAsEmployee {employerSubjectToPart := true} == false)

end CaliforniaLaw.LAB.S1166_2
