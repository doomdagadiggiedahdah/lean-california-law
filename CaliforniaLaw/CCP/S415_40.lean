/-!
# Code of Civil Procedure § 415.40

Status: **passed**

## The law

Stats. 1982, Ch. 249, Sec. 1. In force from between 1982-01-01 and 1984-01-01 (exact day not in files).

**P01** A summons may be served on a person outside this state in any manner provided by this article or by sending a copy of the summons and of the complaint to the person to be served by first-class mail, postage prepaid, requiring a return receipt.

**P02** Service of a summons by this form of mail is deemed complete on the 10th day after such mailing.
-/

/-!
## Choices made where the text is open

- Whether service is complete if no return receipt is ever signed or returned is not stated; the rule only requires that the mailing required one.
- "10th day after such mailing" is read as mailing day plus 10 (the mailing day is not counted); weekends and holidays are not adjusted.
-/

namespace CaliforniaLaw.CCP.S415_40

/-- A summons served on a person outside California by mail (CCP 415.40). -/
structure Case where
  /-- P01: the person to be served is outside this state. -/
  personOutsideState : Bool := true
  /-- P01: a copy of the summons AND of the complaint were both sent. -/
  summonsAndComplaintSent : Bool := true
  /-- P01: sent by first-class mail. -/
  firstClass : Bool := true
  /-- P01: postage prepaid. -/
  postagePrepaid : Bool := true
  /-- P01: the mailing required a return receipt. -/
  returnReceiptRequired : Bool := true
  /-- P02: the day of mailing, as a day number (days from any fixed origin). -/
  mailingDay : Nat := 0
  deriving DecidableEq, Repr

/-- Whether this mailing is a valid way to serve under P01 (true = yes). Does not cover other methods of service. -/
-- "A summons may be served on a person outside this state ... by sending a copy of the summons and of
-- the complaint to the person to be served by first-class mail, postage prepaid, requiring a return receipt."
-- All the listed elements are required.
def mailServiceValid (c : Case) : Bool :=
  c.personOutsideState && c.summonsAndComplaintSent && c.firstClass && c.postagePrepaid && c.returnReceiptRequired

/-- Day number on which mail service is deemed complete (P02: 10th day after mailing), same day numbering as mailingDay; none if the mail method is not valid. -/
-- "Service of a summons by this form of mail is deemed complete on the 10th day after such mailing."
def completionDay (c : Case) : Option Nat :=
  if mailServiceValid c then some (c.mailingDay + 10) else none

#guard mailServiceValid {} = true
#guard mailServiceValid { personOutsideState := false } = false
#guard mailServiceValid { summonsAndComplaintSent := false } = false
#guard mailServiceValid { firstClass := false } = false
#guard mailServiceValid { postagePrepaid := false } = false
#guard mailServiceValid { returnReceiptRequired := false } = false
#guard completionDay {} = some 10
#guard completionDay { mailingDay := 100 } = some 110
#guard completionDay { mailingDay := 100, firstClass := false } = none
#guard completionDay { mailingDay := 0, personOutsideState := false } = none

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- valid mailing (P01): all requirements met
#guard (mailServiceValid {} == true)

-- person in state (P01): only for person outside this state
#guard (mailServiceValid {personOutsideState := false} == false)

-- summons only (P01): summons and complaint both
#guard (mailServiceValid {summonsAndComplaintSent := false} == false)

-- not first class (P01): first-class mail
#guard (mailServiceValid {firstClass := false} == false)

-- postage not prepaid (P01): postage prepaid
#guard (mailServiceValid {postagePrepaid := false} == false)

-- no return receipt (P01): requiring a return receipt
#guard (mailServiceValid {returnReceiptRequired := false} == false)

-- complete day 10 (P02): 10th day after mailing
#guard (completionDay {mailingDay := 0} == some 10)

-- complete day 15 (P02): 5 + 10
#guard (completionDay {mailingDay := 5} == some 15)

-- complete day 110 (P02): 100 + 10
#guard (completionDay {mailingDay := 100} == some 110)

-- not day 9 after (P02): 10th day, not 9th
#guard (completionDay {mailingDay := 5} != some 14)

-- not day 11 after (P02): 10th day, not 11th
#guard (completionDay {mailingDay := 5} != some 16)

-- invalid no completion (P01 P02): not this form of mail
#guard (completionDay {mailingDay := 5, firstClass := false} == (none : Option Nat))

-- in state no completion (P01 P02): method not valid
#guard (completionDay {mailingDay := 5, personOutsideState := false} == (none : Option Nat))

-- no receipt no completion (P01 P02): method not valid
#guard (completionDay {returnReceiptRequired := false} == (none : Option Nat))

end CaliforniaLaw.CCP.S415_40
