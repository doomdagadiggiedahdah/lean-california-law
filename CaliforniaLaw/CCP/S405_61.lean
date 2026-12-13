/-!
# Code of Civil Procedure § 405.61

Status: **passed**

## The law

Stats. 1992, Ch. 883, Sec. 2 (AB 3620, 1991-92 session). In force from 1993-01-01.

**P01** Upon the withdrawal of a notice of pendency of action pursuant to Section 405.50 or upon recordation of a certified copy of an order expunging a notice of pendency of action pursuant to this title, no person except a nonfictitious party to the action at the time of recording of the notice of withdrawal or order, who thereafter becomes, by conveyance recorded prior to the recording of a certified copy of the judgment or decree issued in the action, a purchaser, transferee, mortgagee, or other encumbrancer for a valuable consideration of any interest in the real property subject to the action, shall be deemed to have actual knowledge of the action or any of the
matters contained, claimed, or alleged therein, or of any of the matters related to the action, irrespective of whether that person possessed actual knowledge of the action or matter and irrespective of when or how the knowledge was obtained.

**P02** It is the intent of the Legislature that this section shall provide for the absolute and complete free transferability of real property after the expungement or withdrawal of a notice of pendency of action.
-/

/-!
## Choices made where the text is open

- P01 can be read two ways. (1) The "who thereafter becomes ... a purchaser ... " clause describes the protected person, with a nonfictitious party excepted (my choice). (2) The clause describes the excepted party, so everyone else is protected whether or not they acquire any interest. Under (2) protectedFromDeemedKnowledge would be: noticeWithdrawnOrExpunged and not (party and became and valuable and recorded before judgment). Please confirm.
- Whether a person who is a nonfictitious party but did not acquire an interest is protected: under my reading, no.
- P02 (intent of "absolute and complete free transferability") might be used by a court to resolve P01 toward wider protection; not modelled.
-/

/-!
## Points a checker marked as unclear or missing

- The sentence is hard to parse: 'no person except a nonfictitious party ..., who thereafter becomes ... a purchaser ... shall be deemed to have actual knowledge'. The code takes the protected class to be purchasers or encumbrancers for value whose conveyance was recorded before the judgment, excluding nonfictitious parties. That is a fair reading.
- 'thereafter' (the acquisition must come after the withdrawal or expungement) has no field of its own. It is folded into the description of becameTransfereeOrEncumbrancer.
-/

namespace CaliforniaLaw.CCP.S405_61

/-- Facts about a person and real property after a notice of pendency of action is withdrawn or expunged (P01). -/
structure Case where
  /-- Whether the notice was withdrawn under Section 405.50, or a certified copy of an expungement order under this title was recorded (P01). -/
  noticeWithdrawnOrExpunged : Bool := false
  /-- Whether the person is a nonfictitious party to the action at the time of recording the withdrawal or order (P01). -/
  isNonfictitiousParty : Bool := false
  /-- Whether the person thereafter became a purchaser, transferee, mortgagee, or other encumbrancer of an interest in the property subject to the action (P01). -/
  becameTransfereeOrEncumbrancer : Bool := false
  /-- Whether this was for valuable consideration (P01). -/
  forValuableConsideration : Bool := false
  /-- Whether the conveyance was recorded before a certified copy of the judgment or decree in the action was recorded (P01). -/
  conveyanceRecordedBeforeJudgment : Bool := false
  deriving DecidableEq, Repr

/-- Whether this section prevents the person from being deemed to have actual knowledge of the action and its matters (true means protected; irrespective of actual knowledge). False means this section gives no such protection. Does not cover other rules on knowledge. -/
-- "Upon the withdrawal of a notice of pendency of action ... or upon recordation of a certified copy
-- of an order expunging ..., no person except a nonfictitious party to the action at the time of
-- recording ..., who thereafter becomes, by conveyance recorded prior to the recording of a
-- certified copy of the judgment or decree issued in the action, a purchaser, transferee, mortgagee,
-- or other encumbrancer for a valuable consideration of any interest in the real property ...
-- shall be deemed to have actual knowledge of the action ..."
-- Reading chosen: the protected class is the person who thereafter becomes a purchaser etc. (by a
-- conveyance recorded before judgment, for value); a nonfictitious party is excepted from that class.
def protectedFromDeemedKnowledge (c : Case) : Bool :=
  c.noticeWithdrawnOrExpunged && !c.isNonfictitiousParty &&
    c.becameTransfereeOrEncumbrancer && c.forValuableConsideration &&
    c.conveyanceRecordedBeforeJudgment

#guard protectedFromDeemedKnowledge { noticeWithdrawnOrExpunged := true, becameTransfereeOrEncumbrancer := true, forValuableConsideration := true, conveyanceRecordedBeforeJudgment := true } = true
#guard protectedFromDeemedKnowledge { noticeWithdrawnOrExpunged := true, isNonfictitiousParty := true, becameTransfereeOrEncumbrancer := true, forValuableConsideration := true, conveyanceRecordedBeforeJudgment := true } = false
#guard protectedFromDeemedKnowledge { noticeWithdrawnOrExpunged := false, becameTransfereeOrEncumbrancer := true, forValuableConsideration := true, conveyanceRecordedBeforeJudgment := true } = false
#guard protectedFromDeemedKnowledge { noticeWithdrawnOrExpunged := true, becameTransfereeOrEncumbrancer := false, forValuableConsideration := true, conveyanceRecordedBeforeJudgment := true } = false
#guard protectedFromDeemedKnowledge { noticeWithdrawnOrExpunged := true, becameTransfereeOrEncumbrancer := true, forValuableConsideration := false, conveyanceRecordedBeforeJudgment := true } = false
#guard protectedFromDeemedKnowledge { noticeWithdrawnOrExpunged := true, becameTransfereeOrEncumbrancer := true, forValuableConsideration := true, conveyanceRecordedBeforeJudgment := false } = false
#guard protectedFromDeemedKnowledge { } = false
#guard protectedFromDeemedKnowledge { noticeWithdrawnOrExpunged := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- non-party purchaser for value before judgment (P01 P02): not deemed to have actual knowledge
#guard (protectedFromDeemedKnowledge {noticeWithdrawnOrExpunged := true, becameTransfereeOrEncumbrancer := true, forValuableConsideration := true, conveyanceRecordedBeforeJudgment := true} == true)

-- notice not withdrawn or expunged (P01): section operates only upon withdrawal or expungement
#guard (protectedFromDeemedKnowledge {noticeWithdrawnOrExpunged := false, becameTransfereeOrEncumbrancer := true, forValuableConsideration := true, conveyanceRecordedBeforeJudgment := true} == false)

-- nonfictitious party purchaser (P01): nonfictitious parties excepted
#guard (protectedFromDeemedKnowledge {noticeWithdrawnOrExpunged := true, isNonfictitiousParty := true, becameTransfereeOrEncumbrancer := true, forValuableConsideration := true, conveyanceRecordedBeforeJudgment := true} == false)

-- no valuable consideration (P01): must be for valuable consideration
#guard (protectedFromDeemedKnowledge {noticeWithdrawnOrExpunged := true, becameTransfereeOrEncumbrancer := true, forValuableConsideration := false, conveyanceRecordedBeforeJudgment := true} == false)

-- recorded after judgment (P01): conveyance must be recorded before judgment
#guard (protectedFromDeemedKnowledge {noticeWithdrawnOrExpunged := true, becameTransfereeOrEncumbrancer := true, forValuableConsideration := true, conveyanceRecordedBeforeJudgment := false} == false)

-- did not acquire interest (P01): must become purchaser/transferee/encumbrancer
#guard (protectedFromDeemedKnowledge {noticeWithdrawnOrExpunged := true, becameTransfereeOrEncumbrancer := false, forValuableConsideration := true, conveyanceRecordedBeforeJudgment := true} == false)

-- defaults (P01): nothing withdrawn
#guard (protectedFromDeemedKnowledge {} == false)

-- not withdrawn and party (P01): neither withdrawn nor non-party
#guard (protectedFromDeemedKnowledge {isNonfictitiousParty := true, becameTransfereeOrEncumbrancer := true, forValuableConsideration := true, conveyanceRecordedBeforeJudgment := true} == false)

-- party without value (P01): party and no value
#guard (protectedFromDeemedKnowledge {noticeWithdrawnOrExpunged := true, isNonfictitiousParty := true, becameTransfereeOrEncumbrancer := true, conveyanceRecordedBeforeJudgment := true} == false)

-- no interest and no value (P01): not a purchaser for value
#guard (protectedFromDeemedKnowledge {noticeWithdrawnOrExpunged := true, conveyanceRecordedBeforeJudgment := true} == false)

-- only withdrawn (P01): no qualifying conveyance
#guard (protectedFromDeemedKnowledge {noticeWithdrawnOrExpunged := true} == false)

-- value but after judgment, not withdrawn (P01): multiple elements missing
#guard (protectedFromDeemedKnowledge {becameTransfereeOrEncumbrancer := true, forValuableConsideration := true} == false)

end CaliforniaLaw.CCP.S405_61
