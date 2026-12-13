/-!
# Commercial Code § 3119

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 6 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** In an action for breach of an obligation for which a third person is answerable over pursuant to this division or Division 4 (commencing with Section 4101), the defendant may give the third person written notice of the litigation, and the person notified may then give similar notice to any other person who is answerable over.

**P02** If the notice states (1) that the person notified may come in and defend and (2) that failure to do so will bind the person notified in an action later brought by the person giving the notice as to any determination of fact common to the two
litigations, the person notified is so bound unless after seasonable receipt of the notice the person notified does come in and defend.
-/

/-!
## Choices made where the text is open

- "Seasonable" receipt is left to the court; the header supplies it as a yes/no fact. Coming in and defending only counts if "after seasonable receipt"; the header has no separate timing for that, so cameInAndDefended is taken at face value.
- Notice not received seasonably and person did not defend: P02 literally says "is so bound unless after seasonable receipt ... does come in and defend", which read literally would still bind; the header says not bound. Left out.
- Notice not received seasonably but person came in and defended anyway.
-/

/-!
## Points a checker marked as unclear or missing

- P02 literally says the person is bound 'unless after seasonable receipt of the notice the person notified does come in and defend'. Read literally, a person who received the notice too late and did not defend is still bound. The code instead treats seasonable receipt as a precondition for being bound, so it returns 0 when receipt was not seasonable. Treating it as a precondition is a fair reading, but it departs from the strict grammar.
- The binding effect covers only fact determinations common to both litigations, and only in a later action by the person who gave the notice. That scope is not modelled; the output is just a yes/no for 'bound'.
-/

namespace CaliforniaLaw.COM.S3119

/-- A vouching-in notice in a breach action. -/
structure Case where
  /-- The action is for breach of an obligation for which a third person is answerable over under this division or Division 4 (P01). -/
  thirdPersonAnswerableOver : Bool := false
  /-- The defendant (or a previously notified person) gave the third person written notice of the litigation (P01). -/
  writtenNoticeGiven : Bool := false
  /-- The notice states that the person notified may come in and defend (P02). -/
  noticeStatesMayDefend : Bool := false
  /-- The notice states that failure to do so will bind the person notified in a later action by the notifier as to any fact determination common to both litigations (P02). -/
  noticeStatesBound : Bool := false
  /-- The person notified received the notice seasonably, i.e. in time to come in and defend (P02). -/
  noticeReceivedSeasonably : Bool := false
  /-- After receipt of the notice, the person notified came in and defended (P02). -/
  cameInAndDefended : Bool := false
  deriving DecidableEq, Repr

/-- 1 if the person notified is bound, in a later action by the notifier, by determinations of fact common to the two litigations: the notice was written, stated both required statements, was received seasonably, and the person did not come in and defend; else 0 (including when the notice was not received seasonably). Does NOT cover other effects of the notice. -/
-- P01: "In an action for breach of an obligation for which a third person is answerable over ...,
-- the defendant may give the third person written notice of the litigation"
-- P02: "If the notice states (1) that the person notified may come in and defend and (2) that
-- failure to do so will bind the person notified ... the person notified is so bound unless after
-- seasonable receipt of the notice the person notified does come in and defend."
-- Reading: bound iff all of the preconditions hold and the person did not come in and defend.
def personNotifiedBound (c : Case) : Nat :=
  if c.thirdPersonAnswerableOver && c.writtenNoticeGiven && c.noticeStatesMayDefend
      && c.noticeStatesBound && c.noticeReceivedSeasonably && !c.cameInAndDefended then 1 else 0

#guard personNotifiedBound { thirdPersonAnswerableOver := true, writtenNoticeGiven := true, noticeStatesMayDefend := true, noticeStatesBound := true, noticeReceivedSeasonably := true } = 1
#guard personNotifiedBound { thirdPersonAnswerableOver := true, writtenNoticeGiven := true, noticeStatesMayDefend := true, noticeStatesBound := true, noticeReceivedSeasonably := true, cameInAndDefended := true } = 0
#guard personNotifiedBound { thirdPersonAnswerableOver := true, writtenNoticeGiven := true, noticeStatesMayDefend := true, noticeStatesBound := true } = 0
#guard personNotifiedBound { thirdPersonAnswerableOver := true, writtenNoticeGiven := true, noticeStatesBound := true, noticeReceivedSeasonably := true } = 0
#guard personNotifiedBound { thirdPersonAnswerableOver := true, writtenNoticeGiven := true, noticeStatesMayDefend := true, noticeReceivedSeasonably := true } = 0
#guard personNotifiedBound { thirdPersonAnswerableOver := true, noticeStatesMayDefend := true, noticeStatesBound := true, noticeReceivedSeasonably := true } = 0
#guard personNotifiedBound { writtenNoticeGiven := true, noticeStatesMayDefend := true, noticeStatesBound := true, noticeReceivedSeasonably := true } = 0
#guard personNotifiedBound {} = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all met, did not defend (P01 P02): bound unless comes in and defends
#guard (personNotifiedBound {thirdPersonAnswerableOver := true, writtenNoticeGiven := true, noticeStatesMayDefend := true, noticeStatesBound := true, noticeReceivedSeasonably := true, cameInAndDefended := false} == 1)

-- came in and defended (P02): defended after seasonable receipt
#guard (personNotifiedBound {thirdPersonAnswerableOver := true, writtenNoticeGiven := true, noticeStatesMayDefend := true, noticeStatesBound := true, noticeReceivedSeasonably := true, cameInAndDefended := true} == 0)

-- missing may-defend statement (P02): notice must state (1)
#guard (personNotifiedBound {thirdPersonAnswerableOver := true, writtenNoticeGiven := true, noticeStatesMayDefend := false, noticeStatesBound := true, noticeReceivedSeasonably := true} == 0)

-- missing bound statement (P02): notice must state (2)
#guard (personNotifiedBound {thirdPersonAnswerableOver := true, writtenNoticeGiven := true, noticeStatesMayDefend := true, noticeStatesBound := false, noticeReceivedSeasonably := true} == 0)

-- no written notice (P01): written notice required
#guard (personNotifiedBound {thirdPersonAnswerableOver := true, writtenNoticeGiven := false, noticeStatesMayDefend := true, noticeStatesBound := true, noticeReceivedSeasonably := true} == 0)

-- not answerable over (P01): section applies to persons answerable over
#guard (personNotifiedBound {thirdPersonAnswerableOver := false, writtenNoticeGiven := true, noticeStatesMayDefend := true, noticeStatesBound := true, noticeReceivedSeasonably := true} == 0)

-- nothing (P01 P02): no notice
#guard (personNotifiedBound {} == 0)

-- missing both statements (P02): notice must state both
#guard (personNotifiedBound {thirdPersonAnswerableOver := true, writtenNoticeGiven := true, noticeStatesMayDefend := false, noticeStatesBound := false, noticeReceivedSeasonably := true} == 0)

-- missing statement and defended (P02): defective notice and defended
#guard (personNotifiedBound {thirdPersonAnswerableOver := true, writtenNoticeGiven := true, noticeStatesMayDefend := true, noticeStatesBound := false, noticeReceivedSeasonably := true, cameInAndDefended := true} == 0)

-- not answerable, not written (P01): no qualifying notice
#guard (personNotifiedBound {thirdPersonAnswerableOver := false, writtenNoticeGiven := false, noticeStatesMayDefend := true, noticeStatesBound := true, noticeReceivedSeasonably := true} == 0)

-- not written, defended (P01 P02): no written notice and defended
#guard (personNotifiedBound {thirdPersonAnswerableOver := true, writtenNoticeGiven := false, noticeStatesMayDefend := true, noticeStatesBound := true, noticeReceivedSeasonably := true, cameInAndDefended := true} == 0)

-- not answerable, defended (P01 P02): outside section and defended
#guard (personNotifiedBound {thirdPersonAnswerableOver := false, writtenNoticeGiven := true, noticeStatesMayDefend := true, noticeStatesBound := true, noticeReceivedSeasonably := true, cameInAndDefended := true} == 0)

end CaliforniaLaw.COM.S3119
