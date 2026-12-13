/-!
# Labor Code § 1151

Status: **passed**

## The law

Stats. 1975, 3 Ex. Sess., Ch. 1. In force from between 1975-01-01 and 1977-01-01 (exact day not in files).

**P01** For the purpose of all hearings and investigations, which, in the opinion of the board, are necessary and proper for the exercise of the powers vested in it by Chapters 5 (commencing with Section 1156) and 6 (commencing with Section 1160) of this part:

**P02** (a) The board, or its duly authorized agents or agencies, shall at all reasonable times have access to, for the purpose of examination, and the right to copy, any evidence of any person being investigated or proceeded against that relates to any matter under investigation or in question.

**P03** The members of the board or their designees or their duly authorized agents shall have the right of free access to all places of labor.

**P04** The board, or any member thereof, shall upon application of any party to such proceedings, forthwith issue to such party subpoenas requiring the attendance and testimony of witnesses or the production of any evidence in such proceeding or investigation requested in such application.

**P05** Within five days after the service of a subpoena on any person requiring the production of any evidence in his possession or under his control, such person may petition the board to revoke, and the board shall revoke, such subpoena if in its opinion the evidence whose production is required does not relate to any matter under investigation, or any matter in question in such proceedings, or if in its opinion such subpoena does not describe with sufficient particularity the evidence whose production is required.

**P06** Any member of the board, or any agent or agency designated by the board for such purposes, may administer oaths and affirmations, examine witnesses, and receive evidence.

**P07** Such attendance of witnesses and the production of such evidence may be required from any place in the state at any designated place of hearing.

**P08** (b) In case of contumacy or refusal to obey a subpoena issued to any person, any superior court in any county within the jurisdiction of which the inquiry is carried on, or within the jurisdiction of which such person allegedly guilty of contumacy or refusal to obey is found or resides or transacts business, shall, upon application by the board, have jurisdiction to issue to such person an order requiring such person to appear before the board, its member, agent, or agency, there to produce evidence if so ordered, or there to give testimony touching the matter under investigation or in question.

**P09** Any failure to obey such order of the court may be punished by such court as a contempt thereof.
-/

/-!
## Choices made where the text is open

- "Within five days after the service": I counted the petition as timely when the day count is 0 to 5 inclusive. Does day 5 count, and are calendar days meant?
-/

/-!
## Points a checker marked as unclear or missing

- the board's duty to revoke is tied to a petition filed within 5 days of service (day 5 counted as timely). That is a fair reading of 'Within five days after the service ... may petition ..., and the board shall revoke'.
- access rights, the duty to issue subpoenas, oaths, and court enforcement (P02-P04, P06-P09) are not modeled.
-/

namespace CaliforniaLaw.LAB.S1151

/-- A petition to revoke a board subpoena for production of evidence (P05). -/
structure Case where
  /-- The subpoena requires production of evidence in the person's possession or control (P05). -/
  requiresProduction : Bool := true
  /-- Days between service of the subpoena and the petition to the board to revoke it; `none` if no petition was made (P05). -/
  daysToPetition : Option Nat := none
  /-- In the board's opinion, the evidence required does not relate to any matter under investigation or in question (P05). -/
  boardFindsUnrelated : Bool := false
  /-- In the board's opinion, the subpoena does not describe the evidence with sufficient particularity (P05). -/
  boardFindsNotParticular : Bool := false
  deriving DecidableEq, Repr

/-- Whether the board must revoke the subpoena (P05): a timely petition (within 5 days after service) was made on a production subpoena and the board finds either unrelated evidence or insufficient particularity. Does NOT cover court enforcement (P08-P09). -/
/- "Within five days after the service of a subpoena on any person requiring the production of
   any evidence in his possession or under his control, such person may petition the board to
   revoke, and the board shall revoke, such subpoena if in its opinion the evidence ... does not
   relate to any matter under investigation, or any matter in question ..., or if in its opinion
   such subpoena does not describe with sufficient particularity the evidence..."
   Day 5 counts as timely (within five days). -/
def mustRevoke (c : Case) : Bool :=
  c.requiresProduction &&
  (match c.daysToPetition with
   | some d => decide (d ≤ 5)
   | none => false) &&
  (c.boardFindsUnrelated || c.boardFindsNotParticular)

#guard mustRevoke { daysToPetition := some 5, boardFindsUnrelated := true } == true
#guard mustRevoke { daysToPetition := some 6, boardFindsUnrelated := true } == false
#guard mustRevoke { daysToPetition := some 4, boardFindsNotParticular := true } == true
#guard mustRevoke { daysToPetition := some 0, boardFindsUnrelated := true } == true
#guard mustRevoke { daysToPetition := none, boardFindsUnrelated := true } == false
#guard mustRevoke { daysToPetition := some 3 } == false
#guard mustRevoke { requiresProduction := false, daysToPetition := some 3, boardFindsUnrelated := true } == false
#guard mustRevoke { daysToPetition := some 2, boardFindsUnrelated := true, boardFindsNotParticular := true } == true
#guard mustRevoke {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- day 5, unrelated (P05): within five days
#guard (mustRevoke {daysToPetition := some 5, boardFindsUnrelated := true} == true)

-- day 6, unrelated (P05): after five days
#guard (mustRevoke {daysToPetition := some 6, boardFindsUnrelated := true} == false)

-- day 4, unrelated (P05): within five days
#guard (mustRevoke {daysToPetition := some 4, boardFindsUnrelated := true} == true)

-- same day, not particular (P05): within five days
#guard (mustRevoke {daysToPetition := some 0, boardFindsNotParticular := true} == true)

-- no petition (P05): a petition is needed
#guard (mustRevoke {boardFindsUnrelated := true, boardFindsNotParticular := true} == false)

-- not a production subpoena (P05): P05 covers subpoenas for production of evidence
#guard (mustRevoke {requiresProduction := false, daysToPetition := some 2, boardFindsUnrelated := true} == false)

-- timely, no findings (P05): neither ground found
#guard (mustRevoke {daysToPetition := some 2} == false)

-- timely, both findings (P05): either ground suffices
#guard (mustRevoke {daysToPetition := some 3, boardFindsUnrelated := true, boardFindsNotParticular := true} == true)

-- day 5, not particular only (P05): particularity ground
#guard (mustRevoke {daysToPetition := some 5, boardFindsNotParticular := true} == true)

-- day 6, both findings (P05): late petition
#guard (mustRevoke {daysToPetition := some 6, boardFindsUnrelated := true, boardFindsNotParticular := true} == false)

-- day 30, both (P05): late petition
#guard (mustRevoke {daysToPetition := some 30, boardFindsUnrelated := true, boardFindsNotParticular := true} == false)

-- day 1, unrelated (P05): within five days
#guard (mustRevoke {daysToPetition := some 1, boardFindsUnrelated := true} == true)

end CaliforniaLaw.LAB.S1151
