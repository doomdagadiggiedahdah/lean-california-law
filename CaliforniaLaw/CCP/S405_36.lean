/-!
# Code of Civil Procedure § 405.36

Status: **passed**

## The law

Stats. 1992, Ch. 883, Sec. 2 (AB 3620, 1991-92 session). In force from 1993-01-01.

**P01** Once a notice of pending action has been expunged, the claimant may not record another notice of pending action as to the affected property without leave of the court in which the action is pending.
-/

/-!
## Choices made where the text is open

- The text says "notice of pending action" (not "pendency of action"); I read it as the same notice of pendency of action. A person should confirm.
- Whether leave must be obtained before recording (not after) is read from "without leave"; the header has only a single leave fact, so timing is not modelled.
-/

/-!
## Points a checker marked as unclear or missing

- leaveGranted is defined as leave from the court where the action is pending. Leave from some other court has no separate fact and must be encoded as false.
-/

namespace CaliforniaLaw.CCP.S405_36

/-- Facts about recording a new notice of pending action (CCP 405.36). -/
structure Case where
  /-- A notice of pending action was previously expunged (P01). -/
  previouslyExpunged : Bool := false
  /-- The new notice concerns the same (affected) property (P01). -/
  sameProperty : Bool := false
  /-- The person recording is the claimant (P01). -/
  isClaimant : Bool := true
  /-- The court in which the action is pending has given leave to record another notice (P01). -/
  leaveGranted : Bool := false
  deriving DecidableEq, Repr

/-- Whether the claimant may record another notice as to the property (P01): false only if a notice was expunged, same property, the person is the claimant, and no leave was given. Does NOT cover whether the notice is otherwise proper. -/
-- P01: "Once a notice of pending action has been expunged, the claimant may not record another notice of pending action as to the affected property without leave of the court in which the action is pending."
def mayRecordNewNotice (c : Case) : Bool :=
  !(c.previouslyExpunged && c.sameProperty && c.isClaimant && !c.leaveGranted)

#guard mayRecordNewNotice { previouslyExpunged := true, sameProperty := true } == false
#guard mayRecordNewNotice { previouslyExpunged := true, sameProperty := true, leaveGranted := true } == true
#guard mayRecordNewNotice { previouslyExpunged := false, sameProperty := true } == true
#guard mayRecordNewNotice { previouslyExpunged := true, sameProperty := false } == true
#guard mayRecordNewNotice { previouslyExpunged := true, sameProperty := true, isClaimant := false } == true
#guard mayRecordNewNotice {} == true
#guard mayRecordNewNotice { previouslyExpunged := true, sameProperty := true, isClaimant := true, leaveGranted := false } == false
#guard mayRecordNewNotice { previouslyExpunged := false, sameProperty := false, isClaimant := false, leaveGranted := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- expunged, same property, claimant, no leave (P01): may not record without leave
#guard (mayRecordNewNotice {previouslyExpunged := true, sameProperty := true, isClaimant := true, leaveGranted := false} == false)

-- same, with defaults for claimant and leave (P01): claimant by default, no leave
#guard (mayRecordNewNotice {previouslyExpunged := true, sameProperty := true} == false)

-- leave granted (P01): leave of the court allows it
#guard (mayRecordNewNotice {previouslyExpunged := true, sameProperty := true, isClaimant := true, leaveGranted := true} == true)

-- nothing expunged (P01): bar applies only once a notice has been expunged
#guard (mayRecordNewNotice {previouslyExpunged := false, sameProperty := true, isClaimant := true, leaveGranted := false} == true)

-- different property (P01): bar is only as to the affected property
#guard (mayRecordNewNotice {previouslyExpunged := true, sameProperty := false, isClaimant := true, leaveGranted := false} == true)

-- not the claimant (P01): bar is on the claimant
#guard (mayRecordNewNotice {previouslyExpunged := true, sameProperty := true, isClaimant := false, leaveGranted := false} == true)

-- all defaults (P01): nothing expunged
#guard (mayRecordNewNotice {} == true)

-- not expunged, leave anyway (P01): no bar
#guard (mayRecordNewNotice {previouslyExpunged := false, sameProperty := true, leaveGranted := true} == true)

-- different property with leave (P01): no bar
#guard (mayRecordNewNotice {previouslyExpunged := true, sameProperty := false, leaveGranted := true} == true)

-- not claimant with leave (P01): no bar
#guard (mayRecordNewNotice {previouslyExpunged := true, sameProperty := true, isClaimant := false, leaveGranted := true} == true)

-- expunged only, other facts false (P01): not the affected property nor the claimant
#guard (mayRecordNewNotice {previouslyExpunged := true, sameProperty := false, isClaimant := false} == true)

-- leave flips the result (P01): leave of court is the exception
#guard ((mayRecordNewNotice {previouslyExpunged := true, sameProperty := true} == false) && (mayRecordNewNotice {previouslyExpunged := true, sameProperty := true, leaveGranted := true} == true))

end CaliforniaLaw.CCP.S405_36
