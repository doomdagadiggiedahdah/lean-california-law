/-!
# Labor Code § 801

Status: **passed**

## The law

Stats. 1983, Ch. 1092, Sec. 195. In force from 1984-01-01.

**P01** Any person, or agent or officer thereof who violates any provision of this chapter is guilty of a misdemeanor, punishable by a fine of not less than one hundred dollars ($100) nor more than four hundred dollars ($400).
-/

/-!
## Choices made where the text is open

- Does the violation need to be knowing or willful? The text has no mental state, so I require none.
- Is a person who is neither a person, agent nor officer ever guilty? I treat that flag as required.
-/

namespace CaliforniaLaw.LAB.S801

/-- Facts about one alleged violation of this chapter (P01). -/
structure Case where
  /-- P01: the defendant is a person, or an agent or officer of a person. -/
  isPersonAgentOrOfficer : Bool := true
  /-- P01: the defendant violated a provision of this chapter (Labor Code chapter containing section 801). -/
  violatedChapterProvision : Bool := false
  deriving DecidableEq, Repr

/-- Whether the defendant is guilty of a misdemeanor under this section (P01). Does NOT cover other penalties, or whether a violation occurred beyond the given field. -/
-- "Any person, or agent or officer thereof who violates any provision of this chapter is guilty of a misdemeanor"
def isGuilty (c : Case) : Bool :=
  c.isPersonAgentOrOfficer && c.violatedChapterProvision

/-- Minimum fine in cents (P01: $100 = 10000 cents). `none` if the defendant is not guilty under this section. Does NOT cover penalty assessments or surcharges. -/
-- "punishable by a fine of not less than one hundred dollars ($100)"
def minFineCents (c : Case) : Option Nat :=
  if isGuilty c then some 10000 else none

/-- Maximum fine in cents (P01: $400 = 40000 cents). `none` if the defendant is not guilty under this section. Does NOT cover penalty assessments or surcharges. -/
-- "nor more than four hundred dollars ($400)"
def maxFineCents (c : Case) : Option Nat :=
  if isGuilty c then some 40000 else none

#guard isGuilty ({ violatedChapterProvision := true } : Case) == true
#guard isGuilty ({} : Case) == false
#guard isGuilty ({ isPersonAgentOrOfficer := false, violatedChapterProvision := true } : Case) == false
#guard minFineCents ({ violatedChapterProvision := true } : Case) == some 10000
#guard maxFineCents ({ violatedChapterProvision := true } : Case) == some 40000
#guard minFineCents ({} : Case) == none
#guard maxFineCents ({} : Case) == none
#guard minFineCents ({ isPersonAgentOrOfficer := false, violatedChapterProvision := true } : Case) == none
#guard maxFineCents ({ isPersonAgentOrOfficer := false, violatedChapterProvision := true } : Case) == none

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- person violates (P01): person who violates is guilty of a misdemeanor
#guard (isGuilty {violatedChapterProvision := true} == true)

-- person violates, min fine (P01): not less than $100
#guard (minFineCents {violatedChapterProvision := true} == some 10000)

-- person violates, max fine (P01): nor more than $400
#guard (maxFineCents {violatedChapterProvision := true} == some 40000)

-- no violation (P01): no violation
#guard (isGuilty ({} : Case) == false)

-- no violation, min (P01): not guilty
#guard (minFineCents ({} : Case) == (none : Option Nat))

-- no violation, max (P01): not guilty
#guard (maxFineCents ({} : Case) == (none : Option Nat))

-- not person/agent/officer, violates (P01): applies to a person, agent or officer
#guard (isGuilty {isPersonAgentOrOfficer := false, violatedChapterProvision := true} == false)

-- not person, min (P01): not guilty under this section
#guard (minFineCents {isPersonAgentOrOfficer := false, violatedChapterProvision := true} == (none : Option Nat))

-- not person, max (P01): not guilty under this section
#guard (maxFineCents {isPersonAgentOrOfficer := false, violatedChapterProvision := true} == (none : Option Nat))

-- neither (P01): no violation
#guard (isGuilty {isPersonAgentOrOfficer := false} == false)

-- neither, min (P01): not guilty
#guard (minFineCents {isPersonAgentOrOfficer := false} == (none : Option Nat))

-- neither, max (P01): not guilty
#guard (maxFineCents {isPersonAgentOrOfficer := false} == (none : Option Nat))

end CaliforniaLaw.LAB.S801
