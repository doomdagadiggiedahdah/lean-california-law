/-!
# Business and Professions Code § 17550.45

Status: **passed**

## The law

Stats. 1994, Ch. 1123, Sec. 3 (AB 918, 1993-94 session). In force from 1995-01-01.

**P01** (a) If any assessment is not paid within 60 days of the due date, then the corporation shall notify the office of the Attorney General, which shall forthwith suspend the registration of the participant who has not paid.

**P02** The corporation shall provide a copy of this notification to the participant.

**P03** (b) The Travel Consumer Restitution Corporation or any entity set forth in Section 17204 may bring an action at law or in equity against a participant to recover any unpaid
assessment.

**P04** (c) The Travel Consumer Restitution Corporation shall be awarded costs and reasonable attorney’s fees if it prevails in any action against a participant pursuant to subdivision (b).

**P05** Those costs and attorney’s fees shall be awarded as an item of costs, as provided for in paragraph (10) of subdivision (a) and paragraph (5) of subdivision (c) of Section 1033.5 of the Code of Civil Procedure.
-/

/-!
## Choices made where the text is open

- P01: "within 60 days of the due date" - I treated payment on day dueDay + 60 as in time; confirm.
- P01: "forthwith suspend" is the Attorney General's duty; the header models only the corporation's duty to notify.
- P01: the section does not say whether a late payment made after the 60 days still requires notification; I treated it as triggered.
- P04: "prevails" is not defined (partial wins, settlements); modelled as the given boolean.
-/

namespace CaliforniaLaw.BPC.S17550_45

/-- Facts about one unpaid assessment of a participant. Days are consecutive day numbers. -/
structure Case where
  /-- Day number of the assessment's due date (P01). -/
  dueDay : Nat := 0
  /-- Day number on which it was paid; none if still unpaid (P01). -/
  paidDay : Option Nat := none
  /-- Day number of the date being asked about, used when unpaid (P01). -/
  asOfDay : Nat := 0
  /-- The Travel Consumer Restitution Corporation brought an action against the participant under subdivision (b) (P03, P04). -/
  corporationSuedParticipant : Bool := false
  /-- The corporation prevailed in that action (P04). -/
  corporationPrevailed : Bool := false
  deriving DecidableEq, Repr

/-- Whether the corporation must notify the Attorney General so the participant's registration is suspended: true if the assessment was not paid within 60 days of the due date (paid after dueDay + 60, or unpaid with asOfDay after dueDay + 60) (P01). Does NOT cover the copy to the participant (P02). -/
-- "If any assessment is not paid within 60 days of the due date, then the corporation shall notify the office of the Attorney General"
-- Plainest reading: payment on day dueDay + 60 is still within 60 days.
def suspensionTriggered (c : Case) : Bool :=
  match c.paidDay with
  | some p => decide (p > c.dueDay + 60)
  | none => decide (c.asOfDay > c.dueDay + 60)

/-- Whether the corporation must be awarded costs and reasonable attorney's fees: true if it sued the participant and prevailed (P04). -/
-- "shall be awarded costs and reasonable attorney's fees if it prevails in any action against a participant pursuant to subdivision (b)."
def feesAwarded (c : Case) : Bool := c.corporationSuedParticipant && c.corporationPrevailed

#guard suspensionTriggered { dueDay := 10, paidDay := some 70 } == false
#guard suspensionTriggered { dueDay := 10, paidDay := some 71 } == true
#guard suspensionTriggered { dueDay := 10, paidDay := some 69 } == false
#guard suspensionTriggered { dueDay := 10, asOfDay := 70 } == false
#guard suspensionTriggered { dueDay := 10, asOfDay := 71 } == true
#guard feesAwarded { corporationSuedParticipant := true, corporationPrevailed := true } == true
#guard feesAwarded { corporationSuedParticipant := true, corporationPrevailed := false } == false
#guard feesAwarded { corporationSuedParticipant := false, corporationPrevailed := true } == false
#guard feesAwarded {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- paid on day 60 (P01): paid within 60 days
#guard (suspensionTriggered {dueDay := 10, paidDay := some 70} == false)

-- paid on day 61 (P01): not paid within 60 days
#guard (suspensionTriggered {dueDay := 10, paidDay := some 71} == true)

-- paid on day 59 (P01): within 60 days
#guard (suspensionTriggered {dueDay := 10, paidDay := some 69} == false)

-- unpaid at day 60 (P01): 60 days not yet passed
#guard (suspensionTriggered {dueDay := 10, asOfDay := 70} == false)

-- unpaid at day 61 (P01): 60 days passed unpaid
#guard (suspensionTriggered {dueDay := 10, asOfDay := 71} == true)

-- unpaid at day 59 (P01): still within 60 days
#guard (suspensionTriggered {dueDay := 10, asOfDay := 69} == false)

-- paid before due (P01): paid early
#guard (suspensionTriggered {dueDay := 10, paidDay := some 5, asOfDay := 300} == false)

-- paid very late (P01): paid 190 days after due
#guard (suspensionTriggered {dueDay := 10, paidDay := some 200} == true)

-- due day 0 unpaid at 61 (P01): 61 days after due
#guard (suspensionTriggered {dueDay := 0, asOfDay := 61} == true)

-- paid late, asked early (P01): payment was not within 60 days
#guard (suspensionTriggered {dueDay := 10, paidDay := some 71, asOfDay := 0} == true)

-- paid in time, asked much later (P01): payment was within 60 days
#guard (suspensionTriggered {dueDay := 10, paidDay := some 70, asOfDay := 500} == false)

-- sued and prevailed (P04): shall be awarded costs and fees
#guard (feesAwarded {corporationSuedParticipant := true, corporationPrevailed := true} == true)

-- sued and lost (P04): did not prevail
#guard (feesAwarded {corporationSuedParticipant := true} == false)

-- no suit (P04): no action
#guard (feesAwarded {} == false)

end CaliforniaLaw.BPC.S17550_45
