/-!
# Labor Code § 1178.5

Status: **passed**

## The law

Stats. 1980, Ch. 1083. In force from between 1980-01-01 and 1982-01-01 (exact day not in files).

**P01** (a) If the commission finds that wages paid to employees may be inadequate to supply the cost of proper living, it shall select one wage board composed of an equal number of representatives of employers and employees, and a nonvoting representative of the commission, designated by the commission, who shall act as chairperson.

**P02** The wage board shall consider the findings of the commission and such other information it deems appropriate and report to the commission its recommendation of a minimum wage adequate to supply the necessary cost of proper living to, and maintain the health and welfare of employees in this state, and its recommendations on such other matters related to the minimum wage on which the commission has requested recommendations.

**P03** (b) If the commission finds that hours or conditions of labor may be prejudicial to the health or welfare of employees in any occupation, trade, or industry, it shall select a wage board composed of an equal number of representatives of employers and employees in the occupation, trade, or industry in question, and a nonvoting representative of the commission, designated by the commission, who shall act as chairperson.

**P04** The wage board shall consider the findings of the commission and such other information it deems appropriate and report to the commission its recommendation as to what action should be taken by the commission with respect to the matter under consideration.

**P05** (c) Prior to amending or rescinding any existing order or adopting any new order, and after receipt of the wage board report and recommendation, the commission shall prepare proposed regulations with respect to the matter under consideration.

**P06** The proposed regulations shall include any recommendation of the wage board which received the support of at least two-thirds of the members of the wage board.

**P07** A public hearing on the proposed regulations shall be held in each of at least three cities in this state, except when the proposed regulations would affect only an occupation, trade, or industry which is not statewide in scope, in which case a public hearing shall be held in the locality in which the occupation, trade, or industry prevails.

**P08** The proceedings shall be recorded and transcribed and shall thereafter be a matter of public record.
-/

/-!
## Choices made where the text is open

- "Members of the wage board" for the two-thirds count: I count only the voting members, as the header says, and exclude the nonvoting commission representative. Confirm.
- Whether the at-least-three hearings must be in three different cities, or whether three hearings anywhere satisfy the text: I read "each of at least three cities" as three different cities.
- "Not statewide in scope" is left to the input flag; the text does not say how to decide that.
- The count of hearings in the locality case is read as one hearing, though the text could allow more.
- A wage board with zero members, or more supporters than members.
-/

/-!
## Points a checker marked as unclear or missing

- P06 says 'two-thirds of the members of the wage board'. The code counts only voting members, leaving out the nonvoting chair. If the chair counts as a member, the threshold changes (e.g. 4 of 6 voting members is not 2/3 of 7). The code's reading is fair.
- the duties to form a board (P01/P03), prepare proposed regulations (P05), and record proceedings (P08) are not modelled.
-/

namespace CaliforniaLaw.LAB.S1178_5

/-- Facts about commission rulemaking after a wage board report (LAB 1178.5). -/
structure Case where
  /-- The proposed regulations would affect only an occupation, trade, or industry that is not statewide in scope (P07). -/
  affectsOnlyNonStatewide : Bool := false
  /-- Total number of members of the wage board (voting members; the commission representative is nonvoting) (P01, P03, P06). -/
  boardMembers : Nat := 0
  /-- Number of wage board members who supported a given recommendation (P06). -/
  membersSupporting : Nat := 0
  deriving DecidableEq, Repr

/-- Minimum number of separate public hearings the commission must hold on the proposed regulations before amending, rescinding or adopting an order: 3 (in different cities) if statewide, otherwise 1 (in the locality where the occupation, trade, or industry prevails) (P07). -/
/- "A public hearing on the proposed regulations shall be held in each of at least three cities in this
   state, except when the proposed regulations would affect only an occupation, trade, or industry which
   is not statewide in scope, in which case a public hearing shall be held in the locality in which the
   occupation, trade, or industry prevails." -/
def minPublicHearings (c : Case) : Nat :=
  if c.affectsOnlyNonStatewide then 1 else 3

/-- True when the proposed regulations must include the recommendation, because at least two-thirds of the wage board members supported it (P06). It does NOT say the commission must adopt it. -/
/- "The proposed regulations shall include any recommendation of the wage board which received the
   support of at least two-thirds of the members of the wage board."
   Two-thirds test done in whole numbers: 3 * supporting >= 2 * members. An empty board gives false. -/
def recommendationMustBeIncluded (c : Case) : Bool :=
  decide (0 < c.boardMembers) && decide (3 * c.membersSupporting ≥ 2 * c.boardMembers)

#guard minPublicHearings {} = 3
#guard minPublicHearings { affectsOnlyNonStatewide := true } = 1
#guard recommendationMustBeIncluded { boardMembers := 6, membersSupporting := 4 } = true
#guard recommendationMustBeIncluded { boardMembers := 6, membersSupporting := 3 } = false
#guard recommendationMustBeIncluded { boardMembers := 7, membersSupporting := 4 } = false
#guard recommendationMustBeIncluded { boardMembers := 7, membersSupporting := 5 } = true
#guard recommendationMustBeIncluded { boardMembers := 3, membersSupporting := 2 } = true
#guard recommendationMustBeIncluded { boardMembers := 3, membersSupporting := 1 } = false
#guard recommendationMustBeIncluded { boardMembers := 0, membersSupporting := 0 } = false
#guard recommendationMustBeIncluded { boardMembers := 5, membersSupporting := 5 } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- statewide hearings (P07): at least three cities
#guard (minPublicHearings {affectsOnlyNonStatewide := false} == 3)

-- non-statewide hearings (P07): hearing in the locality where it prevails
#guard (minPublicHearings {affectsOnlyNonStatewide := true} == 1)

-- board size irrelevant to hearings (P07): hearings depend only on scope
#guard (minPublicHearings {boardMembers := 9, membersSupporting := 9} == 3)

-- 9 members, 6 support (P06): exactly two-thirds
#guard (recommendationMustBeIncluded {boardMembers := 9, membersSupporting := 6} == true)

-- 9 members, 5 support (P06): below two-thirds
#guard (recommendationMustBeIncluded {boardMembers := 9, membersSupporting := 5} == false)

-- 9 members, 7 support (P06): above two-thirds
#guard (recommendationMustBeIncluded {boardMembers := 9, membersSupporting := 7} == true)

-- 10 members, 7 support (P06): 7/10 >= 2/3 (6.67)
#guard (recommendationMustBeIncluded {boardMembers := 10, membersSupporting := 7} == true)

-- 10 members, 6 support (P06): 6/10 < 2/3
#guard (recommendationMustBeIncluded {boardMembers := 10, membersSupporting := 6} == false)

-- 6 members, 4 support (P06): exactly two-thirds
#guard (recommendationMustBeIncluded {boardMembers := 6, membersSupporting := 4} == true)

-- 6 members, 3 support (P06): half is below two-thirds
#guard (recommendationMustBeIncluded {boardMembers := 6, membersSupporting := 3} == false)

-- 4 members, 3 support (P06): 3/4 >= 2/3
#guard (recommendationMustBeIncluded {boardMembers := 4, membersSupporting := 3} == true)

-- 4 members, 2 support (P06): 1/2 < 2/3
#guard (recommendationMustBeIncluded {boardMembers := 4, membersSupporting := 2} == false)

-- unanimous 8 (P06): all members
#guard (recommendationMustBeIncluded {boardMembers := 8, membersSupporting := 8} == true)

-- non-statewide inclusion unaffected (P06 P07): 8/12 is exactly two-thirds
#guard (recommendationMustBeIncluded {affectsOnlyNonStatewide := true, boardMembers := 12, membersSupporting := 8} == true)

end CaliforniaLaw.LAB.S1178_5
