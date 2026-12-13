/-!
# Code of Civil Procedure § 484.060

Status: **passed**

## The law

Stats. 1990, Ch. 1491, Sec. 6 (AB 3765, 1989-90 session). In force from 1991-01-01.

**P01** (a) If the defendant desires to oppose the issuance of the right to attach order sought by plaintiff or objects to the amount sought to be secured by the attachment, the defendant shall file and serve upon the plaintiff no later than five court days prior to the date set for the hearing a notice of opposition.

**P02** The notice shall state the grounds on which the defendant opposes the issuance of the order or objects to the amount sought to be secured by the attachment and shall be accompanied by an affidavit supporting any factual issues raised and points and authorities supporting any legal issues raised.

**P03** If the defendant fails to
file a notice of opposition within the time prescribed, the defendant shall not be permitted to oppose the issuance of the order.

**P04** (b) If a defendant filing a notice of opposition desires to make any claim of exemption as provided in Section 484.070, the defendant may include that claim in the notice of opposition filed pursuant to this section.

**P05** (c) The plaintiff may file and serve upon the opposing party a reply two court days prior to the date set for the hearing.
-/

/-!
## Choices made where the text is open

- P05: "may file ... a reply two court days prior to the date set for the hearing" could mean exactly two court days before or at least two court days before; I modelled it as a deadline (hearing - 2).
- P03: the section does not say what happens if the notice is filed on time but lacks the affidavit or points and authorities (P02); not modelled.
- A hearing set fewer than five court days after day 0 (e.g. hearing day 3): no filing can be five court days prior, so whether a filing on day 0 is timely is not answered by the section (the header clamps the deadline to 0).
- A reply deadline when the hearing is on day 0 or 1: same clamping issue.
- Whether the plaintiff's reply "two court days prior" is a latest day or an exact day; only the number is tested.
-/

/-!
## Points a checker marked as unclear or missing

- P03 only bars opposing 'the issuance of the order' after failing to 'file'. The code also bars amount objections and merges filing with service. That is a fair but not certain reading.
- P05 'a reply two court days prior' could mean exactly or no later than two court days before; code reads it as a deadline, which is fair.
- oppositionDeadline and replyDeadline floor at 0 (e.g. hearing day 1 -> reply deadline 0, which is only one court day prior). This is an artifact of numbering court days from 0; the operative mayOppose avoids it, and no earlier court day exists in the model.
- content requirements of P02 (grounds, affidavit, points and authorities) are not modeled; P03's bar is tied only to timely filing, as the text states.
-/

namespace CaliforniaLaw.CCP.S484_060

/-- Facts about one right to attach order hearing. Days are court-day numbers (consecutive count of court days). -/
structure Case where
  /-- Court-day number of the date set for the hearing (P01, P05). -/
  hearingCourtDay : Nat := 0
  /-- Court-day number on which the defendant filed and served the notice of opposition; none if never (P01). -/
  oppositionFiledCourtDay : Option Nat := none
  deriving DecidableEq, Repr

/- "the defendant shall file and serve upon the plaintiff no later than five court days prior to the date set for the hearing a notice of opposition."
Deadline = hearing day minus 5, floored at 0 (natural-number subtraction). -/
/-- Last court-day number on which the defendant must file and serve the notice of opposition: hearingCourtDay - 5, not below 0 (P01). -/
def oppositionDeadline (c : Case) : Nat := c.hearingCourtDay - 5

/- "If the defendant fails to file a notice of opposition within the time prescribed, the defendant shall not be permitted to oppose the issuance of the order."
Permitted only if a notice was filed at least five court days before the hearing.
The floor at 0 in oppositionDeadline is not used here: a filing fewer than five court days before the hearing is late even when the hearing is within the first five court days (d + 5 <= hearing). -/
/-- Whether the defendant is permitted to oppose issuance of the order or object to the amount: true only if a notice was filed on or before the deadline (P01, P03). -/
def mayOppose (c : Case) : Bool :=
  match c.oppositionFiledCourtDay with
  | some d => decide (d + 5 ≤ c.hearingCourtDay)
  | none => false

/- "The plaintiff may file and serve upon the opposing party a reply two court days prior to the date set for the hearing."
Read as: by hearing day minus 2 (floored at 0), per the header. -/
/-- Court-day number by which the plaintiff may file and serve a reply: hearingCourtDay - 2, not below 0 (P05). -/
def replyDeadline (c : Case) : Nat := c.hearingCourtDay - 2

#guard oppositionDeadline { hearingCourtDay := 10 } = 5
#guard oppositionDeadline { hearingCourtDay := 5 } = 0
#guard oppositionDeadline { hearingCourtDay := 3 } = 0
#guard mayOppose { hearingCourtDay := 10, oppositionFiledCourtDay := some 5 } = true
#guard mayOppose { hearingCourtDay := 10, oppositionFiledCourtDay := some 4 } = true
#guard mayOppose { hearingCourtDay := 10, oppositionFiledCourtDay := some 6 } = false
#guard mayOppose { hearingCourtDay := 10, oppositionFiledCourtDay := none } = false
#guard mayOppose { hearingCourtDay := 3, oppositionFiledCourtDay := some 0 } = false
#guard mayOppose { hearingCourtDay := 5, oppositionFiledCourtDay := some 0 } = true
#guard mayOppose { hearingCourtDay := 3, oppositionFiledCourtDay := some 1 } = false
#guard replyDeadline { hearingCourtDay := 10 } = 8
#guard replyDeadline { hearingCourtDay := 1 } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- deadline hearing 20 (P01): five court days prior
#guard (oppositionDeadline {hearingCourtDay := 20} == 15)

-- deadline hearing 5 (P01): 5 - 5
#guard (oppositionDeadline {hearingCourtDay := 5} == 0)

-- deadline hearing 100 (P01): 100 - 5
#guard (oppositionDeadline {hearingCourtDay := 100} == 95)

-- filed on deadline (P01 P03): exactly five court days prior
#guard (mayOppose {hearingCourtDay := 20, oppositionFiledCourtDay := some 15} == true)

-- filed one day late (P03): only four court days prior
#guard (mayOppose {hearingCourtDay := 20, oppositionFiledCourtDay := some 16} == false)

-- filed one day early (P01): six court days prior
#guard (mayOppose {hearingCourtDay := 20, oppositionFiledCourtDay := some 14} == true)

-- never filed (P03): no notice of opposition
#guard (mayOppose {hearingCourtDay := 20} == false)

-- filed on hearing day (P03): too late
#guard (mayOppose {hearingCourtDay := 20, oppositionFiledCourtDay := some 20} == false)

-- hearing 5 filed day 0 (P01): exactly five court days prior
#guard (mayOppose {hearingCourtDay := 5, oppositionFiledCourtDay := some 0} == true)

-- hearing 5 filed day 1 (P03): four court days prior
#guard (mayOppose {hearingCourtDay := 5, oppositionFiledCourtDay := some 1} == false)

-- hearing 100 filed 96 (P03): four court days prior
#guard (mayOppose {hearingCourtDay := 100, oppositionFiledCourtDay := some 96} == false)

-- reply hearing 20 (P05): two court days prior
#guard (replyDeadline {hearingCourtDay := 20} == 18)

-- reply hearing 2 (P05): 2 - 2
#guard (replyDeadline {hearingCourtDay := 2} == 0)

-- reply hearing 3 (P05): 3 - 2
#guard (replyDeadline {hearingCourtDay := 3} == 1)

-- audit 1 case 0 (whole section): The notice was filed on court day 0 for a hearing on court day 3, which is only three court days before the hearing, not the required five. The filing was late, so the defendant may not oppose. Treating the deadline as day 0 just because the count cannot go below zero has no basis in the text.
#guard (mayOppose { hearingCourtDay := 3, oppositionFiledCourtDay := some 0 } == false)

end CaliforniaLaw.CCP.S484_060
