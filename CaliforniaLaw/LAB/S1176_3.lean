/-!
# Labor Code § 1176.3

Status: **passed**

## The law

Stats. 1987, Ch. 863, Sec. 2. In force from between 1987-01-01 and 1989-01-01 (exact day not in files).

**P01** (a) Within 120 days of the receipt of a petition requesting the adoption, amendment, or repeal of a regulation, the commission shall notify the petitioner in writing of the receipt of the petition, set the matter for consideration at a public meeting, and issue a written decision taking one of the following actions:

**P02** (1) Setting the matter for public hearing pursuant to Section 1178 or 1178.5.

**P03** (2) Denying the petition.

**P04** A decision denying a petition shall include a statement explaining the reasons for the denial.

**P05** (b) The petitioner may request reconsideration of any part or all of a decision denying a petition pursuant to paragraph (2) of subdivision (a) of Section 1176.3.

**P06** The commission’s reconsideration of any matter relating to a petition shall be subject to subdivision (a), except that a decision to deny reconsideration shall be final.

**P07** (c) In cases where a petition is referred to a wage board, the commission shall complete its final actions on the petition within 90 days after completion of the public hearing process pursuant to subdivision (c) of Section 1178.5.
-/

/-!
## Choices made where the text is open

- P01: "within 120 days" is read as inclusive: the 120th day after receipt is still on time. Counting rules for weekends and holidays are not given.
- P06: for a reconsideration the 120 days is counted from the request for reconsideration (header says so); the text only says "subject to subdivision (a)".
- P07: it is unclear whether the 90-day limit replaces or runs alongside the 120-day limit in (a) for petitions sent to a wage board; both are reported separately.
- P05/P06: a decision to deny reconsideration is final; this is not modelled as it has no deadline effect.
-/

/-!
## Points a checker marked as unclear or missing

- 'within 120 days of the receipt' is read as receipt day + 120, with that day counting. For reconsideration, the deadline runs from receipt of the request. Both are fair readings of P06's 'subject to subdivision (a)'.
- the model gives only deadlines. It does not check that the decision is one of the two permitted actions, that a denial states its reasons (P04), or that a denial of reconsideration is final.
-/

namespace CaliforniaLaw.LAB.S1176_3

/-- A petition to the commission. -/
structure Case where
  /-- Day number (days since any fixed origin) on which the commission received the petition, or the request for reconsideration if this is a reconsideration (P01, P06). -/
  receivedDay : Nat := 0
  /-- This is a reconsideration of a decision; a decision to deny reconsideration is final (P05, P06). -/
  isReconsideration : Bool := false
  /-- The petition was referred to a wage board (P07). -/
  referredToWageBoard : Bool := false
  /-- Day number on which the public hearing process under Section 1178.5(c) was completed, if it has been (P07). -/
  hearingCompletedDay : Option Nat := none
  deriving DecidableEq, Repr

/-- Last day number by which the commission must notify the petitioner in writing, set the matter for a public meeting, and issue a written decision: 120 days after receipt (P01, P06). -/
/- (a) "Within 120 days of the receipt of a petition ... the commission shall notify the petitioner in writing ... set the matter for consideration at a public meeting, and issue a written decision"
   "The commission's reconsideration of any matter relating to a petition shall be subject to subdivision (a)"
   Read as: day 120 after receipt is the last allowed day (inclusive); same for reconsideration. -/
def lastDayForDecision (c : Case) : Nat :=
  c.receivedDay + 120

/-- Last day number by which the commission must complete final actions on a petition referred to a wage board: 90 days after completion of the public hearing process (P07). none if not referred or the hearing is not complete. -/
/- (c) "In cases where a petition is referred to a wage board, the commission shall complete its final actions on the petition within 90 days after completion of the public hearing process" -/
def lastDayForFinalAction (c : Case) : Option Nat :=
  if c.referredToWageBoard then
    match c.hearingCompletedDay with
    | some d => some (d + 90)
    | none => none
  else none

#guard lastDayForDecision {} == 120
#guard lastDayForDecision { receivedDay := 10 } == 130
#guard lastDayForDecision { receivedDay := 1000 } == 1120
#guard lastDayForDecision { receivedDay := 5, isReconsideration := true } == 125
#guard lastDayForFinalAction {} == none
#guard lastDayForFinalAction { referredToWageBoard := true } == none
#guard lastDayForFinalAction { referredToWageBoard := true, hearingCompletedDay := some 50 } == some 140
#guard lastDayForFinalAction { referredToWageBoard := true, hearingCompletedDay := some 0 } == some 90
#guard lastDayForFinalAction { hearingCompletedDay := some 50 } == none

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- received day 0 (P01): within 120 days of receipt
#guard (lastDayForDecision {receivedDay := 0} == 120)

-- received day 100 (P01): 100 + 120
#guard (lastDayForDecision {receivedDay := 100} == 220)

-- received day 1 (P01): 1 + 120
#guard (lastDayForDecision {receivedDay := 1} == 121)

-- reconsideration request day 50 (P05 P06): reconsideration subject to subdivision (a)
#guard (lastDayForDecision {receivedDay := 50, isReconsideration := true} == 170)

-- referred petition deadline unchanged (P01): 30 + 120
#guard (lastDayForDecision {receivedDay := 30, referredToWageBoard := true, hearingCompletedDay := some 200} == 150)

-- wage board, hearing done day 10 (P07): 90 days after hearing completion
#guard (lastDayForFinalAction {referredToWageBoard := true, hearingCompletedDay := some 10} == some 100)

-- wage board, hearing done day 365 (P07): 365 + 90
#guard (lastDayForFinalAction {receivedDay := 5, referredToWageBoard := true, hearingCompletedDay := some 365} == some 455)

-- wage board, hearing not complete (P07): deadline runs from hearing completion
#guard (lastDayForFinalAction {referredToWageBoard := true} == (none : Option Nat))

-- not referred (P07): only referred petitions
#guard (lastDayForFinalAction {referredToWageBoard := false, hearingCompletedDay := some 10} == (none : Option Nat))

-- defaults (P07): not referred
#guard (lastDayForFinalAction {} == (none : Option Nat))

-- hearing done day 0 (P07): 0 + 90
#guard (lastDayForFinalAction {referredToWageBoard := true, hearingCompletedDay := some 0} == some 90)

-- reconsideration day 0 (P06): subdivision (a) timeline
#guard (lastDayForDecision {receivedDay := 0, isReconsideration := true} == 120)

end CaliforniaLaw.LAB.S1176_3
