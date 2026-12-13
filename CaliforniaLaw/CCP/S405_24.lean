/-!
# Code of Civil Procedure § 405.24

Status: **passed**

## The law

Stats. 1992, Ch. 883, Sec. 2 (AB 3620, 1991-92 session). In force from 1993-01-01.

**P01** From the time of recording the notice of pendency of action, a purchaser, encumbrancer, or other transferee of the real property described in the notice shall be deemed to have constructive notice of the pendency of the noticed action as it relates to the real property and only of its pendency against parties not fictitiously named.

**P02** The rights and interest of the claimant in the property, as ultimately determined in the pending noticed action, shall relate back to the date of the recording of the notice.
-/

/-!
## Choices made where the text is open

- "From the time of recording" is read as requiring that the acquisition occurs after recording, using the header flag. Whether an acquisition at the very moment of recording counts is not settled by the text or the header.
- Transferee who acquired before recording (otherwise qualifying): P01 says notice is deemed "from the time of recording" but does not say whether it reaches someone who acquired earlier; left out.
-/

/-!
## Points a checker marked as unclear or missing

- the code also requires that the transferee acquired after recording. The text says 'from the time of recording' a transferee is deemed to have notice; restricting it to post-recording acquirers is a fair reading of who the deemed notice operates on.
- P02 relation-back of the claimant's ultimately determined rights to the recording date is not modelled; no function addresses priority.
-/

namespace CaliforniaLaw.CCP.S405_24

/-- Facts about a recorded notice of pendency of action and a transferee (CCP 405.24). -/
structure Case where
  /-- The notice of pendency of action has been recorded (P01). -/
  noticeRecorded : Bool := false
  /-- The acquisition by the purchaser, encumbrancer or transferee occurred after the time of recording (P01). -/
  acquiredAfterRecording : Bool := false
  /-- The real property acquired is the property described in the notice (P01). -/
  propertyIsDescribedProperty : Bool := false
  /-- The party in question is fictitiously named in the noticed action (P01). -/
  partyFictitiouslyNamed : Bool := false
  deriving DecidableEq, Repr

/-- True if the transferee is deemed to have constructive notice of the pendency of the action against this party as it relates to the property. Does NOT cover other forms of notice or the claimant's ultimate rights. -/
-- "From the time of recording the notice of pendency of action, a purchaser, encumbrancer, or
-- other transferee of the real property described in the notice shall be deemed to have
-- constructive notice of the pendency of the noticed action as it relates to the real property
-- and only of its pendency against parties not fictitiously named."
def hasConstructiveNotice (c : Case) : Bool :=
  c.noticeRecorded && c.acquiredAfterRecording && c.propertyIsDescribedProperty
    && !c.partyFictitiouslyNamed

def full : Case :=
  { noticeRecorded := true, acquiredAfterRecording := true, propertyIsDescribedProperty := true }

#guard hasConstructiveNotice full == true
#guard hasConstructiveNotice { full with partyFictitiouslyNamed := true } == false
#guard hasConstructiveNotice { full with noticeRecorded := false } == false
#guard hasConstructiveNotice { full with acquiredAfterRecording := false } == false
#guard hasConstructiveNotice { full with propertyIsDescribedProperty := false } == false
#guard hasConstructiveNotice {} == false
#guard hasConstructiveNotice { full with partyFictitiouslyNamed := false } == true
#guard hasConstructiveNotice { noticeRecorded := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- recorded, acquired after, described property, named party (P01): all conditions of P01
#guard (hasConstructiveNotice {noticeRecorded := true, acquiredAfterRecording := true, propertyIsDescribedProperty := true, partyFictitiouslyNamed := false} == true)

-- fictitiously named party (P01): only of pendency against parties not fictitiously named
#guard (hasConstructiveNotice {noticeRecorded := true, acquiredAfterRecording := true, propertyIsDescribedProperty := true, partyFictitiouslyNamed := true} == false)

-- notice not recorded (P01): runs from the time of recording
#guard (hasConstructiveNotice {noticeRecorded := false, acquiredAfterRecording := true, propertyIsDescribedProperty := true, partyFictitiouslyNamed := false} == false)

-- property not the described property (P01): only transferees of the property described in the notice
#guard (hasConstructiveNotice {noticeRecorded := true, acquiredAfterRecording := true, propertyIsDescribedProperty := false, partyFictitiouslyNamed := false} == false)

-- all defaults (P01): nothing recorded
#guard (hasConstructiveNotice {} == false)

-- not recorded and not described (P01): two conditions missing
#guard (hasConstructiveNotice {noticeRecorded := false, acquiredAfterRecording := true, propertyIsDescribedProperty := false, partyFictitiouslyNamed := false} == false)

-- not recorded, fictitious (P01): two conditions missing
#guard (hasConstructiveNotice {noticeRecorded := false, acquiredAfterRecording := true, propertyIsDescribedProperty := true, partyFictitiouslyNamed := true} == false)

-- not described, fictitious (P01): two conditions missing
#guard (hasConstructiveNotice {noticeRecorded := true, acquiredAfterRecording := true, propertyIsDescribedProperty := false, partyFictitiouslyNamed := true} == false)

-- acquired before, not recorded (P01): no recording at all
#guard (hasConstructiveNotice {noticeRecorded := false, acquiredAfterRecording := false, propertyIsDescribedProperty := true, partyFictitiouslyNamed := false} == false)

-- acquired before, fictitious party (P01): never of pendency against fictitiously named parties
#guard (hasConstructiveNotice {noticeRecorded := true, acquiredAfterRecording := false, propertyIsDescribedProperty := true, partyFictitiouslyNamed := true} == false)

-- acquired before, other property (P01): not the described property
#guard (hasConstructiveNotice {noticeRecorded := true, acquiredAfterRecording := false, propertyIsDescribedProperty := false, partyFictitiouslyNamed := false} == false)

-- all bad (P01): no condition met
#guard (hasConstructiveNotice {noticeRecorded := false, acquiredAfterRecording := false, propertyIsDescribedProperty := false, partyFictitiouslyNamed := true} == false)

end CaliforniaLaw.CCP.S405_24
