/-!
# Labor Code § 1155.3

Status: **passed**

## The law

Stats. 1975, 3 Ex. Sess., Ch. 1. In force from between 1975-01-01 and 1977-01-01 (exact day not in files).

**P01** (a) Where there is in effect a collective-bargaining contract covering agricultural employees, the duty to bargain collectively shall also mean that no party to such contract shall terminate or modify such contract, unless the party desiring such termination or modification does all of the following:

**P02** (1) Serves a written notice upon the other party to the contract of the proposed termination or modification not less than 60 days prior to the expiration date thereof, or, in the event such contract contains no expiration date, 60 days prior to the time it is proposed to make such termination or modification.

**P03** (2) Offers to meet and confer with the other party for the purpose of negotiating a new contract or a contract containing the proposed modifications.

**P04** (3) Notifies the Conciliation Service of the State of California within 30 days after such notice of the existence of a dispute, provided no agreement has been reached by that time.

**P05** (4) Continues in full force and effect, without resorting to strike or lockout, all the terms and conditions of the existing contract, for a period of 60 days after such notice is given, or until the expiration date of such contract, whichever occurs later.

**P06** (b) The duties imposed upon agricultural employers and labor organizations by paragraphs (2), (3), and (4) of subdivision (a) shall become inapplicable upon an intervening certification of the board that the labor organization or individual which is a party to the contract has been superseded as, or has ceased to be the representative of the employees, subject to the provisions of Chapter 5 (commencing with Section 1156) of this part, and the duties so imposed shall not be construed to require either party to discuss or agree to any modification of the terms and conditions contained in a contract for a fixed period, if such modification is to become effective before such terms and conditions can be reopened under the provisions of the contract.

**P07** Any agricultural employee who engages in a strike within the 60-day period specified in this section shall lose his status as an agricultural employee of the agricultural employer engaged in the particular labor dispute, for the purposes of Section 1153 to 1154 inclusive, and Chapters 5 (commencing with Section 1156) and 6 (commencing with Section 1160) of this part, but such loss of status for such employee shall terminate if and when he is reemployed by such employer.
-/

/-!
## Choices made where the text is open

- The second clause of (b) (no duty to discuss or agree to a modification that takes effect before reopening is allowed) is read as removing only the duty (2) to offer to meet and confer. It might also relieve duties (3) and (4). Confirm.
- The Conciliation Service notice (3) is required on or after the notice day and no later than 30 days after it. The text says only "within 30 days after such notice"; a notice given before the written notice is treated as not counting.
- "Not less than 60 days prior" is read as notice day plus 60 being on or before the expiration day (or the proposed change day), so exactly 60 days is enough.
- If no contract is in effect, there is no duty, and complies returns true.
- P06's board certification makes duties (2), (3) and (4) inapplicable but not the written notice (1).
- "No agreement had been reached by that time" in (3): the header gives one field, noAgreementAfter30Days; if agreement was reached, no Conciliation Service notice is required.
- No contract in effect (contractInEffect false): the section does not apply, so it is unclear whether complies should be true or false.
- No expiration date and notice more than 60 days before the proposed change: "60 days prior" (without "not less than") could mean exactly 60 or at least 60.
- Conciliation Service notified before the notice was served: unclear whether that is "within 30 days after such notice".
- Effect of modificationBeforeReopenable on compliance: P06 only says the duties do not require discussing such a modification.
- daysTermsMustContinue when notice is served after the expiration date.
-/

/-!
## Points a checker marked as unclear or missing

- the code reads the second half of P06 as removing only the duty to offer to meet and confer (2) when the modification would take effect before the contract can be reopened. That is a fair reading.
- P04 requires Conciliation Service notice 'within 30 days after such notice'. The code requires it between notice day and notice day + 30. That is a fair reading.
- P07 (an employee who strikes in the 60-day window loses status) is not modelled.
-/

namespace CaliforniaLaw.LAB.S1155_3

/-- Facts about a collective-bargaining contract covering agricultural employees and a
party who wants to terminate or modify it (P01). All days are counted on one common day
number line (a larger number is a later day). -/
structure Case where
  /-- P01: a collective-bargaining contract covering agricultural employees is in effect. -/
  contractInEffect : Bool := true
  /-- P02: the contract's expiration day; `none` if the contract has no expiration date. -/
  expirationDay : Option Nat := none
  /-- P02: the day the party proposes the termination or modification to take place
  (used when there is no expiration date). -/
  proposedChangeDay : Nat := 0
  /-- P02: the day a written notice of the proposed termination/modification was served on the
  other party; `none` if no written notice was served. -/
  noticeDay : Option Nat := none
  /-- P03: the party offered to meet and confer to negotiate a new contract or one with the
  proposed modifications. -/
  offeredToMeetAndConfer : Bool := false
  /-- P04: no agreement had been reached 30 days after the notice. -/
  noAgreementAfter30Days : Bool := true
  /-- P04: the day the party notified the state Conciliation Service of the dispute;
  `none` if never notified. -/
  conciliationNotifiedDay : Option Nat := none
  /-- P05: the party kept all terms and conditions of the existing contract in full force,
  without strike or lockout, through the whole required period. -/
  keptTermsInForceWithoutStrikeOrLockout : Bool := false
  /-- P06: the board certified an intervening finding that the labor organization/individual
  party to the contract was superseded or ceased to represent the employees. -/
  boardCertifiedSuperseded : Bool := false
  /-- P06: the contract is for a fixed period and the proposed modification would take effect
  before the contract's terms can be reopened under its own provisions. -/
  modificationBeforeReopenable : Bool := false
  deriving DecidableEq, Repr

/-- Whether the party desiring termination or modification has done everything P01 requires
(true = complies, no violation of the duty to bargain). Takes P02-P06 into account (the
written 60-day notice; the other requirements become inapplicable after a board certification
under P06). Does NOT cover the strike consequence for employees in P07 or any remedy. -/
-- (a) "... no party to such contract shall terminate or modify such contract, unless the party
-- desiring such termination or modification does all of the following: (1) Serves a written
-- notice ... not less than 60 days prior to the expiration date thereof, or, in the event such
-- contract contains no expiration date, 60 days prior to the time it is proposed to make such
-- termination or modification. (2) Offers to meet and confer ... (3) Notifies the Conciliation
-- Service ... within 30 days after such notice of the existence of a dispute, provided no
-- agreement has been reached by that time. (4) Continues in full force and effect, without
-- resorting to strike or lockout, all the terms and conditions of the existing contract, for a
-- period of 60 days after such notice is given, or until the expiration date of such contract,
-- whichever occurs later."
-- (b) "The duties ... by paragraphs (2), (3), and (4) ... shall become inapplicable upon an
-- intervening certification of the board ... and the duties so imposed shall not be construed to
-- require either party to discuss or agree to any modification ... if such modification is to
-- become effective before such terms and conditions can be reopened under the provisions of the
-- contract."
-- Readings (the open points above): the second part of (b) removes only the duty (2) to meet and confer;
-- the Conciliation Service notice must fall on or after the notice day and no later than 30 days
-- after it; no contract in effect -> no duty -> true.
def complies (c : Case) : Bool :=
  let target := match c.expirationDay with
    | some e => e
    | none => c.proposedChangeDay
  let noticeOk := match c.noticeDay with
    | some n => decide (n + 60 ≤ target)
    | none => false
  let conciliationOk :=
    if c.noAgreementAfter30Days then
      match c.noticeDay, c.conciliationNotifiedDay with
      | some n, some d => decide (n ≤ d) && decide (d ≤ n + 30)
      | _, _ => false
    else true
  !c.contractInEffect
    || (noticeOk
        && (c.boardCertifiedSuperseded
            || ((c.modificationBeforeReopenable || c.offeredToMeetAndConfer)
                && conciliationOk
                && c.keptTermsInForceWithoutStrikeOrLockout)))

/-- The number of days after the notice is given that the existing contract's terms must be
kept in force (P05): 60 days after notice, or until the expiration date, whichever is later.
Returned as days counted from the notice day; 0 if no notice was served. Does NOT cover
whether the party actually kept them. -/
-- (4) "... for a period of 60 days after such notice is given, or until the expiration date of
-- such contract, whichever occurs later."
def daysTermsMustContinue (c : Case) : Nat :=
  match c.noticeDay with
  | none => 0
  | some n =>
    match c.expirationDay with
    | none => 60
    | some e => if 60 ≤ e - n then e - n else 60

/-- Test helper: a fully compliant party with a contract expiring on day 200, notice on day 100. -/
def goodCase : Case :=
  { expirationDay := some 200, noticeDay := some 100, offeredToMeetAndConfer := true,
    conciliationNotifiedDay := some 120, keptTermsInForceWithoutStrikeOrLockout := true }

#guard complies goodCase = true
#guard complies { goodCase with noticeDay := some 140, conciliationNotifiedDay := some 150 } = true
#guard complies { goodCase with noticeDay := some 141 } = false
#guard complies { goodCase with noticeDay := none } = false
#guard complies { goodCase with contractInEffect := false, noticeDay := none } = true
#guard complies { goodCase with offeredToMeetAndConfer := false } = false
#guard complies { goodCase with offeredToMeetAndConfer := false, modificationBeforeReopenable := true } = true
#guard complies { goodCase with conciliationNotifiedDay := some 130 } = true
#guard complies { goodCase with conciliationNotifiedDay := some 131 } = false
#guard complies { goodCase with conciliationNotifiedDay := none } = false
#guard complies { goodCase with conciliationNotifiedDay := none, noAgreementAfter30Days := false } = true
#guard complies { goodCase with keptTermsInForceWithoutStrikeOrLockout := false } = false
#guard complies { goodCase with offeredToMeetAndConfer := false, conciliationNotifiedDay := none, keptTermsInForceWithoutStrikeOrLockout := false, boardCertifiedSuperseded := true } = true
#guard complies { goodCase with boardCertifiedSuperseded := true, noticeDay := some 141 } = false
#guard complies { goodCase with expirationDay := none, proposedChangeDay := 160 } = true
#guard complies { goodCase with expirationDay := none, proposedChangeDay := 159 } = false
#guard daysTermsMustContinue {} = 0
#guard daysTermsMustContinue goodCase = 100
#guard daysTermsMustContinue { goodCase with expirationDay := some 160 } = 60
#guard daysTermsMustContinue { goodCase with expirationDay := some 150 } = 60
#guard daysTermsMustContinue { goodCase with expirationDay := some 161 } = 61
#guard daysTermsMustContinue { goodCase with expirationDay := none } = 60

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all duties met, notice exactly 60 days, conciliation exactly 30 days (P01 P02 P03 P04 P05): 200-140=60 is not less than 60; 170-140=30 is within 30
#guard (complies {expirationDay := some 200, noticeDay := some 140, offeredToMeetAndConfer := true, conciliationNotifiedDay := some 170, keptTermsInForceWithoutStrikeOrLockout := true} == true)

-- notice 59 days before expiration (P02): 200-141=59, less than 60
#guard (complies {expirationDay := some 200, noticeDay := some 141, offeredToMeetAndConfer := true, conciliationNotifiedDay := some 170, keptTermsInForceWithoutStrikeOrLockout := true} == false)

-- notice 61 days before expiration (P02 P04): 200-139=61 >= 60; 160-139=21 <= 30
#guard (complies {expirationDay := some 200, noticeDay := some 139, offeredToMeetAndConfer := true, conciliationNotifiedDay := some 160, keptTermsInForceWithoutStrikeOrLockout := true} == true)

-- conciliation 31 days after notice (P04): 171-140=31, more than 30 days
#guard (complies {expirationDay := some 200, noticeDay := some 140, offeredToMeetAndConfer := true, conciliationNotifiedDay := some 171, keptTermsInForceWithoutStrikeOrLockout := true} == false)

-- conciliation 29 days after notice (P04): 169-140=29
#guard (complies {expirationDay := some 200, noticeDay := some 140, offeredToMeetAndConfer := true, conciliationNotifiedDay := some 169, keptTermsInForceWithoutStrikeOrLockout := true} == true)

-- never notified conciliation, no agreement (P04): must notify when no agreement reached
#guard (complies {expirationDay := some 200, noticeDay := some 140, offeredToMeetAndConfer := true, conciliationNotifiedDay := none, keptTermsInForceWithoutStrikeOrLockout := true} == false)

-- never notified conciliation, agreement reached (P04): provided no agreement has been reached
#guard (complies {expirationDay := some 200, noticeDay := some 140, offeredToMeetAndConfer := true, noAgreementAfter30Days := false, conciliationNotifiedDay := none, keptTermsInForceWithoutStrikeOrLockout := true} == true)

-- no offer to meet (P03): must offer to meet and confer
#guard (complies {expirationDay := some 200, noticeDay := some 140, offeredToMeetAndConfer := false, conciliationNotifiedDay := some 170, keptTermsInForceWithoutStrikeOrLockout := true} == false)

-- terms not kept (P05): must keep terms without strike or lockout
#guard (complies {expirationDay := some 200, noticeDay := some 140, offeredToMeetAndConfer := true, conciliationNotifiedDay := some 170, keptTermsInForceWithoutStrikeOrLockout := false} == false)

-- no written notice (P02): written notice required
#guard (complies {expirationDay := some 200, noticeDay := none, offeredToMeetAndConfer := true, conciliationNotifiedDay := some 170, keptTermsInForceWithoutStrikeOrLockout := true} == false)

-- no expiration date, notice exactly 60 days before proposed change (P02): 200-140=60 days prior
#guard (complies {expirationDay := none, proposedChangeDay := 200, noticeDay := some 140, offeredToMeetAndConfer := true, conciliationNotifiedDay := some 170, keptTermsInForceWithoutStrikeOrLockout := true} == true)

-- no expiration date, notice 59 days before (P02): 200-141=59, not 60 days prior
#guard (complies {expirationDay := none, proposedChangeDay := 200, noticeDay := some 141, offeredToMeetAndConfer := true, conciliationNotifiedDay := some 171, keptTermsInForceWithoutStrikeOrLockout := true} == false)

-- board certified, only notice given (P06): paragraphs (2)-(4) inapplicable after certification; notice was timely
#guard (complies {expirationDay := some 200, noticeDay := some 140, boardCertifiedSuperseded := true} == true)

-- board certified, no notice (P06 P02): certification does not remove paragraph (1)
#guard (complies {expirationDay := some 200, noticeDay := none, boardCertifiedSuperseded := true, offeredToMeetAndConfer := true, keptTermsInForceWithoutStrikeOrLockout := true} == false)

-- board certified, late notice (P06 P02): 200-141=59, notice still required in time
#guard (complies {expirationDay := some 200, noticeDay := some 141, boardCertifiedSuperseded := true} == false)

-- terms: expiration later than 60 days (P05): max(60, 200-100=100)
#guard (daysTermsMustContinue {expirationDay := some 200, noticeDay := some 100} == 100)

-- terms: expiration exactly 60 days (P05): max(60, 60)
#guard (daysTermsMustContinue {expirationDay := some 160, noticeDay := some 100} == 60)

-- terms: expiration 61 days (P05): max(60, 61)
#guard (daysTermsMustContinue {expirationDay := some 161, noticeDay := some 100} == 61)

-- terms: expiration 59 days (P05): max(60, 59)
#guard (daysTermsMustContinue {expirationDay := some 159, noticeDay := some 100} == 60)

-- terms: no expiration date (P05): 60 days after notice
#guard (daysTermsMustContinue {expirationDay := none, proposedChangeDay := 300, noticeDay := some 100} == 60)

-- terms: no notice (P05): header: 0 if no notice
#guard (daysTermsMustContinue {expirationDay := some 200, noticeDay := none} == 0)

end CaliforniaLaw.LAB.S1155_3
