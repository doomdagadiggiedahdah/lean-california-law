/-!
# Code of Civil Procedure § 488.060

Status: **passed**

## The law

Stats. 1982, Ch. 1198, Sec. 50. In force from 1983-07-01.

**P01** The notice of attachment shall inform the person notified of all of the following:

**P02** (a) The capacity in which the person is notified.

**P03** (b) The specific property which is sought to be attached.

**P04** (c) The person’s rights under the attachment, including the right to make a third-party claim pursuant to Division 4 (commencing with Section 720.010) of Title 9.

**P05** (d) The person’s duties under the attachment.
-/

/-!
## Choices made where the text is open

- A notice that states the third-party claim right but no other rights (statesRights false): whether that alone satisfies "the person's rights under the attachment" is not settled.
-/

namespace CaliforniaLaw.CCP.S488_060

/-- Facts about one notice of attachment given to one person (CCP 488.060). -/
structure Case where
  /-- The notice informs the person of the capacity in which they are notified (P02). -/
  statesCapacity : Bool := false
  /-- The notice informs the person of the specific property sought to be attached (P03). -/
  statesSpecificProperty : Bool := false
  /-- The notice informs the person of their rights under the attachment (P04). -/
  statesRights : Bool := false
  /-- The notice specifically includes the right to make a third-party claim under Division 4 (commencing with Section 720.010) of Title 9 (P04). -/
  statesThirdPartyClaimRight : Bool := false
  /-- The notice informs the person of their duties under the attachment (P05). -/
  statesDuties : Bool := false
  deriving DecidableEq, Repr

/-- True if the notice contains everything P01-P05 require. Does NOT cover the effect of a defective notice or how it is served. -/
-- "The notice of attachment shall inform the person notified of all of the following:
--  (a) The capacity in which the person is notified. (b) The specific property which is sought
--  to be attached. (c) The person's rights under the attachment, including the right to make a
--  third-party claim ... (d) The person's duties under the attachment."
-- "All of" means every item; the third-party claim right is part of (c).
def noticeIsComplete (c : Case) : Bool :=
  c.statesCapacity && c.statesSpecificProperty && c.statesRights
    && c.statesThirdPartyClaimRight && c.statesDuties

#guard noticeIsComplete { statesCapacity := true, statesSpecificProperty := true, statesRights := true, statesThirdPartyClaimRight := true, statesDuties := true } == true
#guard noticeIsComplete {} == false
#guard noticeIsComplete { statesSpecificProperty := true, statesRights := true, statesThirdPartyClaimRight := true, statesDuties := true } == false
#guard noticeIsComplete { statesCapacity := true, statesRights := true, statesThirdPartyClaimRight := true, statesDuties := true } == false
#guard noticeIsComplete { statesCapacity := true, statesSpecificProperty := true, statesThirdPartyClaimRight := true, statesDuties := true } == false
#guard noticeIsComplete { statesCapacity := true, statesSpecificProperty := true, statesRights := true, statesDuties := true } == false
#guard noticeIsComplete { statesCapacity := true, statesSpecificProperty := true, statesRights := true, statesThirdPartyClaimRight := true } == false
#guard noticeIsComplete { statesCapacity := true, statesSpecificProperty := true, statesThirdPartyClaimRight := true, statesDuties := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- complete notice (P01 P02 P03 P04 P05): all items
#guard (noticeIsComplete { statesCapacity := true, statesSpecificProperty := true, statesRights := true, statesThirdPartyClaimRight := true, statesDuties := true } == true)

-- missing capacity (P02): capacity required
#guard (noticeIsComplete { statesSpecificProperty := true, statesRights := true, statesThirdPartyClaimRight := true, statesDuties := true } == false)

-- missing property (P03): property required
#guard (noticeIsComplete { statesCapacity := true, statesRights := true, statesThirdPartyClaimRight := true, statesDuties := true } == false)

-- missing third-party claim right (P04): rights including third-party claim
#guard (noticeIsComplete { statesCapacity := true, statesSpecificProperty := true, statesRights := true, statesDuties := true } == false)

-- missing rights and third-party (P04): rights required
#guard (noticeIsComplete { statesCapacity := true, statesSpecificProperty := true, statesDuties := true } == false)

-- missing duties (P05): duties required
#guard (noticeIsComplete { statesCapacity := true, statesSpecificProperty := true, statesRights := true, statesThirdPartyClaimRight := true } == false)

-- empty notice (P01): nothing stated
#guard (noticeIsComplete {} == false)

-- only capacity (P01 P02): others missing
#guard (noticeIsComplete { statesCapacity := true } == false)

-- only duties (P01 P05): others missing
#guard (noticeIsComplete { statesDuties := true } == false)

-- missing capacity and duties (P02 P05): two missing
#guard (noticeIsComplete { statesSpecificProperty := true, statesRights := true, statesThirdPartyClaimRight := true } == false)

-- only rights items (P04): others missing
#guard (noticeIsComplete { statesRights := true, statesThirdPartyClaimRight := true } == false)

-- missing property and third-party (P03 P04): two missing
#guard (noticeIsComplete { statesCapacity := true, statesRights := true, statesDuties := true } == false)

end CaliforniaLaw.CCP.S488_060
