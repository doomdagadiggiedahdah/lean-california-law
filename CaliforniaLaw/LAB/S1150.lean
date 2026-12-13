/-!
# Labor Code § 1150

Status: **passed**

## The law

Stats. 1975, 3 Ex. Sess., Ch. 1. In force from between 1975-01-01 and 1977-01-01 (exact day not in files).

**P01** Each member of the board and the general counsel of the board shall be eligible for reappointment, and shall not engage in any other business, vocation, or employment.
-/

/-!
## Choices made where the text is open

- Whether a person who works elsewhere stays eligible for reappointment: I read the two duties as separate, so other work does not affect eligibility.
- For a person who is not a member or general counsel, the section says nothing about reappointment; the rule returns false (not covered by this section) rather than "not eligible" in a legal sense.
- "Any other business, vocation, or employment" is a single header fact; whether unpaid or incidental activity counts is left to a person.
- Eligibility for reappointment of a person who is not a board member or general counsel: the section says nothing about such persons.
-/

namespace CaliforniaLaw.LAB.S1150

/-- Facts about one person (LAB 1150). -/
structure Case where
  /-- The person is a member of the board or the general counsel of the board (P01). -/
  isBoardMemberOrGeneralCounsel : Bool := false
  /-- The person currently engages in any other business, vocation or employment (P01). -/
  engagesInOtherWork : Bool := false
  deriving DecidableEq, Repr

/-- True if the person is eligible for reappointment (P01). Does NOT cover appointment procedure. -/
/- P01: "Each member of the board and the general counsel of the board shall be eligible for reappointment"
Reading: eligibility is not affected by other work; non-members are not covered, so false here. -/
def eligibleForReappointment (c : Case) : Bool :=
  c.isBoardMemberOrGeneralCounsel

/-- True if the person's current situation is allowed: false for a board member or general counsel who engages in other business, vocation or employment (P01). -/
/- P01: "... and shall not engage in any other business, vocation, or employment." -/
def situationAllowed (c : Case) : Bool :=
  !(c.isBoardMemberOrGeneralCounsel && c.engagesInOtherWork)

#guard eligibleForReappointment { isBoardMemberOrGeneralCounsel := true } == true
#guard eligibleForReappointment { isBoardMemberOrGeneralCounsel := true, engagesInOtherWork := true } == true
#guard eligibleForReappointment {} == false
#guard situationAllowed { isBoardMemberOrGeneralCounsel := true } == true
#guard situationAllowed { isBoardMemberOrGeneralCounsel := true, engagesInOtherWork := true } == false
#guard situationAllowed { engagesInOtherWork := true } == true
#guard situationAllowed {} == true
#guard eligibleForReappointment { engagesInOtherWork := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- member eligible (P01): each member and general counsel eligible
#guard (eligibleForReappointment {isBoardMemberOrGeneralCounsel := true} == true)

-- member with other work still eligible (P01): eligibility stated without condition
#guard (eligibleForReappointment {isBoardMemberOrGeneralCounsel := true, engagesInOtherWork := true} == true)

-- member no other work allowed (P01): no prohibited activity
#guard (situationAllowed {isBoardMemberOrGeneralCounsel := true, engagesInOtherWork := false} == true)

-- member with other work not allowed (P01): shall not engage in other employment
#guard (situationAllowed {isBoardMemberOrGeneralCounsel := true, engagesInOtherWork := true} == false)

-- non-member with other work allowed (P01): restriction only on members and general counsel
#guard (situationAllowed {isBoardMemberOrGeneralCounsel := false, engagesInOtherWork := true} == true)

-- non-member no work allowed (P01): nothing prohibited
#guard (situationAllowed {} == true)

-- member: eligible and allowed (P01): both hold with no other work
#guard ((eligibleForReappointment {isBoardMemberOrGeneralCounsel := true} && situationAllowed {isBoardMemberOrGeneralCounsel := true}) == true)

-- member with work: eligible but not allowed (P01): independent clauses
#guard ((eligibleForReappointment {isBoardMemberOrGeneralCounsel := true, engagesInOtherWork := true} && !situationAllowed {isBoardMemberOrGeneralCounsel := true, engagesInOtherWork := true}) == true)

-- other work flips member's situation (P01): other work is the prohibited thing
#guard (situationAllowed {isBoardMemberOrGeneralCounsel := true} != situationAllowed {isBoardMemberOrGeneralCounsel := true, engagesInOtherWork := true})

-- other work does not change non-member (P01): no restriction on non-members
#guard (situationAllowed {engagesInOtherWork := true} == situationAllowed {engagesInOtherWork := false})

-- member vs non-member with other work differ (P01): only members restricted
#guard (situationAllowed {isBoardMemberOrGeneralCounsel := true, engagesInOtherWork := true} != situationAllowed {isBoardMemberOrGeneralCounsel := false, engagesInOtherWork := true})

-- other work does not change member eligibility (P01): eligibility unconditional
#guard (eligibleForReappointment {isBoardMemberOrGeneralCounsel := true, engagesInOtherWork := true} == eligibleForReappointment {isBoardMemberOrGeneralCounsel := true, engagesInOtherWork := false})

end CaliforniaLaw.LAB.S1150
