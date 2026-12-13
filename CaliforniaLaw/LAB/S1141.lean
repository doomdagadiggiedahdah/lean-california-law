/-!
# Labor Code § 1141

Status: **passed**

## The law

Stats. 2025, Ch. 139, Sec. 4 (AB 288, 2025-26 session). In force from 2026-01-01.

**P01** (a) There is hereby created in the Labor and Workforce Development Agency the Agricultural Labor Relations Board, which shall consist of five members and which shall have exclusive jurisdiction over all phases of the administration of this part.

**P02** (b) The members of the board shall be appointed by the Governor with the advice and consent of the Senate.

**P03** The term of office of the members shall be five years, and the terms shall be staggered at one-year intervals.

**P04** Upon the initial appointment, one member shall be appointed for a term ending January 1, 1977, one member shall be appointed for a term ending January 1, 1978, one member shall be appointed for a term ending January 1, 1979, one member shall be appointed for a term ending January 1, 1980, and one member shall be
appointed for a term ending January 1, 1981.

**P05** Any individual appointed to fill a vacancy of any member shall be appointed only for the unexpired term of the member to whose term they are succeeding.

**P06** The Governor shall designate one member to serve as chairperson of the board.

**P07** Any member of the board may be removed by the Governor, upon notice and hearing, for neglect of duty or malfeasance in office, but for no other cause.
-/

/-!
## Choices made where the text is open

- P07: "upon notice and hearing" — I require both. The text does not say how long before the hearing the notice must be given.
- P07: if the removal is for a proper ground and also for another cause, I answer "not removable" (the text says "for no other cause"). It could be read as allowing removal when a proper ground exists.
- P07: neglect of duty and malfeasance are court-decided; I use the header facts.
- Notice and hearing given, a permitted ground (neglect or malfeasance) exists, and `otherCause` is also true: whether a removal resting partly on another cause is allowed is not settled.
-/

/-!
## Points a checker marked as unclear or missing

- when neglect is proven and another cause is also cited, the code says the member cannot be removed. It is equally arguable that the removal is still 'for neglect of duty'.
- only removal (P07) is modelled. The five-member composition, appointment with Senate consent, five-year staggered terms, initial term end dates, vacancy terms and chair designation (P01–P06) have no Lean counterpart.
-/

namespace CaliforniaLaw.LAB.S1141

/-- Facts about removing a board member (LAB 1141(b)). -/
structure Case where
  /-- P07: the Governor gave the member notice. -/
  noticeGiven : Bool := false
  /-- P07: the Governor held a hearing. -/
  hearingHeld : Bool := false
  /-- P07: the ground is neglect of duty. -/
  neglectOfDuty : Bool := false
  /-- P07: the ground is malfeasance in office. -/
  malfeasance : Bool := false
  /-- P07: the removal is for any other cause. -/
  otherCause : Bool := false
  deriving DecidableEq, Repr

/-- Answer: 1 if the Governor may remove the member, else 0. Does NOT cover appointment or terms. -/
-- P07 "Any member of the board may be removed by the Governor, upon notice and hearing, for neglect of duty or
-- malfeasance in office, but for no other cause."
-- Reading: notice AND hearing AND (neglect OR malfeasance); removal for any other cause is not allowed, so if the
-- removal is also for another cause I answer 0.
def removable (c : Case) : Nat :=
  if c.noticeGiven && c.hearingHeld && (c.neglectOfDuty || c.malfeasance) && !c.otherCause
  then 1 else 0

#guard removable {} == 0
#guard removable { noticeGiven := true, hearingHeld := true, neglectOfDuty := true } == 1
#guard removable { noticeGiven := true, hearingHeld := true, malfeasance := true } == 1
#guard removable { noticeGiven := true, hearingHeld := true, neglectOfDuty := true, malfeasance := true } == 1
#guard removable { noticeGiven := false, hearingHeld := true, neglectOfDuty := true } == 0
#guard removable { noticeGiven := true, hearingHeld := false, neglectOfDuty := true } == 0
#guard removable { noticeGiven := true, hearingHeld := true } == 0
#guard removable { noticeGiven := true, hearingHeld := true, otherCause := true } == 0
#guard removable { noticeGiven := true, hearingHeld := true, neglectOfDuty := true, otherCause := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- notice, hearing, neglect (P07): permitted ground with notice and hearing
#guard (removable {noticeGiven := true, hearingHeld := true, neglectOfDuty := true} == 1)

-- notice, hearing, malfeasance (P07): permitted ground
#guard (removable {noticeGiven := true, hearingHeld := true, malfeasance := true} == 1)

-- notice, hearing, both grounds (P07): permitted grounds
#guard (removable {noticeGiven := true, hearingHeld := true, neglectOfDuty := true, malfeasance := true} == 1)

-- no notice (P07): notice required
#guard (removable {hearingHeld := true, neglectOfDuty := true} == 0)

-- no hearing (P07): hearing required
#guard (removable {noticeGiven := true, neglectOfDuty := true} == 0)

-- neither notice nor hearing (P07): notice and hearing required
#guard (removable {neglectOfDuty := true} == 0)

-- malfeasance, no notice (P07): notice required
#guard (removable {hearingHeld := true, malfeasance := true} == 0)

-- malfeasance, no hearing (P07): hearing required
#guard (removable {noticeGiven := true, malfeasance := true} == 0)

-- malfeasance only (P07): notice and hearing required
#guard (removable {malfeasance := true} == 0)

-- notice and hearing, no ground (P07): needs a permitted ground
#guard (removable {noticeGiven := true, hearingHeld := true} == 0)

-- notice and hearing, other cause (P07): but for no other cause
#guard (removable {noticeGiven := true, hearingHeld := true, otherCause := true} == 0)

-- other cause only (P07): no other cause
#guard (removable {otherCause := true} == 0)

-- nothing (P07): no ground
#guard (removable {} == 0)

end CaliforniaLaw.LAB.S1141
