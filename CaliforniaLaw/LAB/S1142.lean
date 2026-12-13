/-!
# Labor Code § 1142

Status: **passed**

## The law

Stats. 2023, Ch. 7, Sec. 1 (AB 113, 2023-24 session). In force from 2023-05-15.

**P01** (a) The principal office of the board shall be in Sacramento, but it may meet and exercise any or all of its power at any other place in California.

**P02** (b) Besides the principal office in Sacramento, as provided in subdivision (a), the board may establish offices in such other cities as it shall deem necessary.

**P03** The board may delegate to the personnel of these offices such powers as it deems appropriate to determine the unit appropriate for the purpose of collective bargaining, to investigate and provide for hearings, to determine whether a question of representation exists, to direct an election by a secret ballot pursuant to the provisions of Chapter 5 (commencing with Section 1156), and to certify the results of such
election, or to certify a labor organization pursuant to Section 1156.37 and to investigate, conduct hearings and make determinations relating to unfair labor practices.

**P04** The board may review any action taken pursuant to the authority delegated under this section upon a request for a review of such action filed with the board by an interested party.

**P05** Any such review made by the board shall not, unless specifically ordered by the board, operate as a stay of any action taken.

**P06** The entire record considered by the board in considering or acting upon any such request or review shall be made available to all parties prior to such consideration or action, and the board’s findings and action thereon shall be published as a decision of the board.

**P07** (c) This section shall
remain in effect only until January 1, 2028, and as of that date is repealed.
-/

/-!
## Choices made where the text is open

- "Until January 1, 2028 ... as of that date is repealed" is read as in effect through 2027-12-31 and repealed on 2028-01-01 itself.
- The start date (in force from 2023-05-15) is not checked by sectionInEffect, per the header; dates before it are reported as in effect.
- Whether a review that is not "under way" can still be stayed by board order is not modelled; a stay requires an active review.
- Whether a board-ordered stay still operates once the section is repealed (date on or after January 1, 2028): reviewStaysAction's result for such dates is not settled by the text.
- Dates before the section's start (2023-05-15): the section does not say how they are treated, and the header excludes the start date.
-/

/-!
## Points a checker marked as unclear or missing

- sectionInEffect checks only the 2028-01-01 repeal (P07) and returns true for dates before the 2023-05-15 in-force date in the header (e.g. 2020-01-01). Its doc limits it to the repeal question, and the start date is header metadata, not a numbered piece.
- The facts do not separately model whether a review was requested by an interested party (P04). reviewUnderWay merges request and review into one flag, which does not change the stay answer under P05.
-/

namespace CaliforniaLaw.LAB.S1142

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month, 1 to 12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about a board review of a delegated action (LAB 1142). -/
structure Case where
  /-- A review of a delegated action was requested by an interested party and the board is reviewing it (P04). -/
  reviewUnderWay : Bool := false
  /-- The board specifically ordered that the review operate as a stay of the action taken (P05). -/
  boardOrderedStay : Bool := false
  /-- The date on which the question of whether the section is in effect is asked (P07). -/
  today : Date := {}
  deriving DecidableEq, Repr

/- "Any such review made by the board shall not, unless specifically ordered by the board, operate as a
stay of any action taken." The "unless" attaches to the "shall not ... stay": a stay arises only when the
board specifically orders it, and only when there is a review. -/
/-- Whether the review operates as a stay of the action taken (P05): only if a review is under way and the board specifically ordered a stay. Does NOT cover the outcome of the review. -/
def reviewStaysAction (c : Case) : Bool :=
  c.reviewUnderWay && c.boardOrderedStay

/- (c) "This section shall remain in effect only until January 1, 2028, and as of that date is repealed."
So in effect on dates before 2028-01-01; repealed on 2028-01-01 itself. -/
/-- Whether this section is still in effect on `today` (P07): it is repealed as of January 1, 2028, so it is in effect for dates before that. Does NOT cover the start date. -/
def sectionInEffect (c : Case) : Bool :=
  decide (c.today.year < 2028)

#guard reviewStaysAction { reviewUnderWay := true, boardOrderedStay := true } == true
#guard reviewStaysAction { reviewUnderWay := true, boardOrderedStay := false } == false
#guard reviewStaysAction { reviewUnderWay := false, boardOrderedStay := true } == false
#guard reviewStaysAction {} == false
#guard sectionInEffect { today := { year := 2027, month := 12, day := 31 } } == true
#guard sectionInEffect { today := { year := 2028, month := 1, day := 1 } } == false
#guard sectionInEffect { today := { year := 2028, month := 6, day := 15 } } == false
#guard sectionInEffect { today := { year := 2023, month := 5, day := 15 } } == true
#guard sectionInEffect { today := { year := 2030, month := 1, day := 1 } } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- review, no stay ordered (P04 P05): review does not operate as a stay unless specifically ordered
#guard (reviewStaysAction {reviewUnderWay := true, boardOrderedStay := false} == false)

-- review, stay ordered (P04 P05): board specifically ordered the stay
#guard (reviewStaysAction {reviewUnderWay := true, boardOrderedStay := true} == true)

-- no review, stay flag (P05): no review under way, so no review operates as a stay
#guard (reviewStaysAction {reviewUnderWay := false, boardOrderedStay := true} == false)

-- nothing (P05): no review and no order
#guard (reviewStaysAction {} == false)

-- day before repeal (P07): in effect until January 1, 2028
#guard (sectionInEffect {today := {year := 2027, month := 12, day := 31}} == true)

-- repeal date (P07): repealed as of January 1, 2028
#guard (sectionInEffect {today := {year := 2028, month := 1, day := 1}} == false)

-- day after repeal (P07): after repeal
#guard (sectionInEffect {today := {year := 2028, month := 1, day := 2}} == false)

-- early 2027 (P07): before 2028
#guard (sectionInEffect {today := {year := 2027, month := 1, day := 1}} == true)

-- December 2026 (P07): before 2028
#guard (sectionInEffect {today := {year := 2026, month := 12, day := 13}} == true)

-- mid 2029 (P07): after repeal
#guard (sectionInEffect {today := {year := 2029, month := 6, day := 1}} == false)

-- December 2027 start (P07): before 2028
#guard (sectionInEffect {today := {year := 2027, month := 12, day := 1}} == true)

-- end of 2028 (P07): after repeal
#guard (sectionInEffect {today := {year := 2028, month := 12, day := 31}} == false)

-- stay ordered, before repeal (P05 P07): both conditions met while in effect
#guard (reviewStaysAction {reviewUnderWay := true, boardOrderedStay := true, today := {year := 2027, month := 6, day := 1}} == true && sectionInEffect {reviewUnderWay := true, boardOrderedStay := true, today := {year := 2027, month := 6, day := 1}} == true)

end CaliforniaLaw.LAB.S1142
