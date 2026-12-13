/-!
# Code of Civil Procedure § 405.60

Status: **passed**

## The law

Stats. 1992, Ch. 883, Sec. 2 (AB 3620, 1991-92 session). In force from 1993-01-01.

**P01** Upon the withdrawal of a notice of pendency of action pursuant to Section 405.50 or upon recordation of a certified copy of an order expunging a notice of pendency of action pursuant to this title, neither the notice nor any information derived from it, prior to the recording of a certified copy of the judgment or decree issued in the action, shall constitute actual or constructive notice of any of the matters contained, claimed, alleged, or contended therein, or of any of the matters related to the action, or create a duty of inquiry in any person thereafter
dealing with the affected property.
-/

/-!
## Choices made where the text is open

- The phrase "prior to the recording of a certified copy of the judgment or decree" sits after "any information derived from it". It could limit only the information, leaving the notice itself without effect even after judgment is recorded. I applied it to the whole rule: if judgment was already recorded, this section decides nothing.
- Header gap: no fact says whether the person dealing with the property did so before or after the withdrawal or expungement. "Thereafter" in the text implies this. I assumed the facts describe a person dealing afterwards.
-/

/-!
## Points a checker marked as unclear or missing

- P01 - the code applies the 'prior to the recording of ... judgment' limit to both the notice effect and the duty of inquiry. That is a fair reading.
- P01 - there is no fact for whether the person dealt with the property 'thereafter' (after the trigger). There is also none for whether the knowledge came from the notice or from an independent source. Either could change whether the section applies.
-/

namespace CaliforniaLaw.CCP.S405_60

/-- Result of the section. -/
inductive Effect where
  /-- The notice and information derived from it give no actual or constructive notice and create no duty of inquiry (P01). -/
  | noNotice
  /-- This section does not remove the notice's effect; other law decides. -/
  | notDecidedHere
  deriving DecidableEq, Repr

/-- Facts about a notice of pendency of action and a person later dealing with the property. -/
structure Case where
  /-- The notice was withdrawn under Section 405.50 (P01). -/
  withdrawn : Bool := false
  /-- A certified copy of an order expunging the notice, under this title, has been recorded (P01). -/
  expungingOrderRecorded : Bool := false
  /-- A certified copy of the judgment or decree in the action had already been recorded at the time in question (P01). -/
  judgmentRecordedBefore : Bool := false
  deriving DecidableEq, Repr

/-- Whether the notice or information derived from it counts as actual or constructive notice of matters in the action, or creates a duty of inquiry for persons thereafter dealing with the property. Does NOT cover other sources of notice. -/
-- "Upon the withdrawal of a notice of pendency of action pursuant to Section 405.50 or upon
-- recordation of a certified copy of an order expunging a notice of pendency of action ..., neither
-- the notice nor any information derived from it, prior to the recording of a certified copy of the
-- judgment or decree issued in the action, shall constitute actual or constructive notice ... or
-- create a duty of inquiry in any person thereafter dealing with the affected property."
-- Reading: withdrawal OR expunging order triggers it; the "prior to recording of judgment" limit
-- applies to the whole effect (see the open points above).
def noticeEffect (c : Case) : Effect :=
  if (c.withdrawn || c.expungingOrderRecorded) && !c.judgmentRecordedBefore then
    Effect.noNotice
  else
    Effect.notDecidedHere

#guard noticeEffect { withdrawn := true } == Effect.noNotice
#guard noticeEffect { expungingOrderRecorded := true } == Effect.noNotice
#guard noticeEffect { withdrawn := true, expungingOrderRecorded := true } == Effect.noNotice
#guard noticeEffect {} == Effect.notDecidedHere
#guard noticeEffect { judgmentRecordedBefore := true } == Effect.notDecidedHere
#guard noticeEffect { withdrawn := true, judgmentRecordedBefore := true } == Effect.notDecidedHere
#guard noticeEffect { expungingOrderRecorded := true, judgmentRecordedBefore := true } == Effect.notDecidedHere
#guard noticeEffect { withdrawn := true, expungingOrderRecorded := true, judgmentRecordedBefore := true } == Effect.notDecidedHere

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- withdrawn, no judgment recorded (P01): withdrawal under 405.50 before judgment recorded: no notice, no duty of inquiry
#guard (noticeEffect {withdrawn := true} == Effect.noNotice)

-- expunging order recorded, no judgment (P01): recordation of certified copy of expunging order before judgment recorded
#guard (noticeEffect {expungingOrderRecorded := true} == Effect.noNotice)

-- withdrawn and expunged, no judgment (P01): either trigger suffices; both present
#guard (noticeEffect {withdrawn := true, expungingOrderRecorded := true} == Effect.noNotice)

-- neither withdrawn nor expunged (P01): no triggering event, section does not apply
#guard (noticeEffect {} == Effect.notDecidedHere)

-- neither trigger, judgment recorded (P01): no trigger and judgment recorded
#guard (noticeEffect {judgmentRecordedBefore := true} == Effect.notDecidedHere)

-- withdrawn but judgment already recorded (P01): the rule only operates prior to recording of the judgment
#guard (noticeEffect {withdrawn := true, judgmentRecordedBefore := true} == Effect.notDecidedHere)

-- expunged but judgment already recorded (P01): the rule only operates prior to recording of the judgment
#guard (noticeEffect {expungingOrderRecorded := true, judgmentRecordedBefore := true} == Effect.notDecidedHere)

-- both triggers, judgment already recorded (P01): after judgment recorded the section says nothing
#guard (noticeEffect {withdrawn := true, expungingOrderRecorded := true, judgmentRecordedBefore := true} == Effect.notDecidedHere)

-- withdrawn not notDecidedHere (P01): withdrawal before judgment removes notice effect
#guard (noticeEffect {withdrawn := true, judgmentRecordedBefore := false} != Effect.notDecidedHere)

-- expunged explicit fields (P01): expungement alone suffices
#guard (decide (noticeEffect {withdrawn := false, expungingOrderRecorded := true, judgmentRecordedBefore := false} = Effect.noNotice))

-- nothing happened not noNotice (P01): without withdrawal or expungement the notice keeps its effect under other law
#guard (noticeEffect {withdrawn := false, expungingOrderRecorded := false, judgmentRecordedBefore := false} != Effect.noNotice)

-- judgment recorded beats expungement (P01): time window ends with judgment recording
#guard (noticeEffect {expungingOrderRecorded := true, judgmentRecordedBefore := true} != Effect.noNotice)

end CaliforniaLaw.CCP.S405_60
