/-!
# Labor Code § 1146

Status: **passed**

## The law

Stats. 1975, 3 Ex. Sess., Ch. 1. In force from between 1975-01-01 and 1977-01-01 (exact day not in files).

**P01** The board is authorized to delegate to any group of three or more board members any or all the powers which it may itself exercise.

**P02** A vacancy in the board shall not impair the right of the remaining members to exercise all the powers of the board, and three members shall at all times constitute a quorum.

**P03** A vacancy shall be filled in the same manner as an original appointment.
-/

/-!
## Choices made where the text is open

- Should a delegate group be limited to seated members (group size not above seatedMembers)? I only check size is 3 or more.
- Is "three members" a quorum meaning at least three, and must those present be seated members? I used at least three present, ignoring seatedMembers.
- P03 (vacancy filled in the same manner as the original appointment) is not modelled; the header has no fact for it.
- Whether a quorum or delegation is valid when membersPresent or delegateGroupSize exceeds seatedMembers (inconsistent facts).
-/

/-!
## Points a checker marked as unclear or missing

- P03 (how vacancies are filled) and which powers may be delegated are not modelled. seatedMembers is unused, which fits P02.
-/

namespace CaliforniaLaw.LAB.S1146

/-- Facts about the board's membership and a delegation (P01-P03). -/
structure Case where
  /-- Number of board members currently seated, excluding vacancies (P02). -/
  seatedMembers : Nat := 0
  /-- Number of board members present at a meeting (P02). -/
  membersPresent : Nat := 0
  /-- Number of board members in the group to which powers would be delegated (P01). -/
  delegateGroupSize : Nat := 0
  deriving DecidableEq, Repr

/-- True if the board may delegate its powers to the group of that size (P01): three or more members. Does NOT cover which powers. -/
-- "The board is authorized to delegate to any group of three or more board members any
-- or all the powers which it may itself exercise."
-- Plainest reading: only the group size matters (3 or more).
def mayDelegate (c : Case) : Bool :=
  decide (3 ≤ c.delegateGroupSize)

/-- True if the members present form a quorum able to exercise all the board's powers, vacancies notwithstanding (P02): three present. Does NOT cover how a vacancy is filled (same manner as original appointment, P03). -/
-- "A vacancy in the board shall not impair the right of the remaining members to
-- exercise all the powers of the board, and three members shall at all times
-- constitute a quorum."
-- Plainest reading: three or more present is a quorum; vacancies do not change this.
def hasQuorum (c : Case) : Bool :=
  decide (3 ≤ c.membersPresent)

#guard mayDelegate { delegateGroupSize := 3 } == true
#guard mayDelegate { delegateGroupSize := 2 } == false
#guard mayDelegate { delegateGroupSize := 4 } == true
#guard mayDelegate {} == false
#guard hasQuorum { membersPresent := 3 } == true
#guard hasQuorum { membersPresent := 2 } == false
#guard hasQuorum { membersPresent := 4, seatedMembers := 5 } == true
#guard hasQuorum { membersPresent := 2, seatedMembers := 4 } == false
#guard hasQuorum { membersPresent := 3, seatedMembers := 3 } == true
#guard hasQuorum {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- delegate to 3 (P01): three or more
#guard (mayDelegate {seatedMembers := 5, delegateGroupSize := 3} == true)

-- delegate to 2 (P01): fewer than three
#guard (mayDelegate {seatedMembers := 5, delegateGroupSize := 2} == false)

-- delegate to 4 (P01): three or more
#guard (mayDelegate {seatedMembers := 5, delegateGroupSize := 4} == true)

-- delegate to 0 (P01): fewer than three
#guard (mayDelegate {seatedMembers := 5, delegateGroupSize := 0} == false)

-- delegate to 1 (P01): fewer than three
#guard (mayDelegate {seatedMembers := 5, delegateGroupSize := 1} == false)

-- delegate to 3 with vacancies (P01 P02): vacancy does not impair powers
#guard (mayDelegate {seatedMembers := 3, delegateGroupSize := 3} == true)

-- 3 present (P02): three constitute a quorum
#guard (hasQuorum {seatedMembers := 5, membersPresent := 3} == true)

-- 2 present (P02): under three
#guard (hasQuorum {seatedMembers := 5, membersPresent := 2} == false)

-- 4 present (P02): at least three
#guard (hasQuorum {seatedMembers := 5, membersPresent := 4} == true)

-- 3 present with vacancies, 3 seated (P02): vacancy does not impair; three is quorum
#guard (hasQuorum {seatedMembers := 3, membersPresent := 3} == true)

-- 0 present (P02): under three
#guard (hasQuorum {seatedMembers := 5, membersPresent := 0} == false)

-- 2 seated 2 present (P02): three needed at all times
#guard (hasQuorum {seatedMembers := 2, membersPresent := 2} == false)

end CaliforniaLaw.LAB.S1146
