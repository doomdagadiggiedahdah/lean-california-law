/-!
# Business and Professions Code § 17210

Status: **passed**

## The law

Stats. 1999, Ch. 354, Sec. 1 (SB 1171, 1999-00 session). In force from 2000-01-01.

**P01** (a) For purposes of this section, “hotel” means any hotel, motel, bed and breakfast inn, or other similar transient lodging establishment, but it does not include any residential hotel as defined in Section 50519 of the Health and Safety Code. “Innkeeper” means the owner or operator of a hotel, or the duly authorized agent or employee of the owner or operator.

**P02** (b) For purposes of this section, “handbill” means, and is specifically limited to, any tangible commercial solicitation to guests of the hotel urging that they patronize any commercial enterprise.

**P03** (c) Every person (hereinafter “distributor”) engages in unfair competition for purposes of this chapter who deposits, places, throws, scatters, casts, or otherwise distributes any handbill to any individual guest rooms in any hotel, including, but not limited to, placing, throwing, leaving, or attaching any handbill adjacent to, upon, or underneath any guest room door, doorknob, or guest room entryway, where either the innkeeper has expressed objection to handbill distribution, either orally to the distributor or by the posting of a sign or other notice in a conspicuous place within the lobby area and at all points of access from the exterior of the premises to guest room areas indicating that handbill distribution is prohibited, or the distributor has received written notice pursuant to subdivision (e) that the innkeeper has expressed objection to the distribution of handbills to guest rooms in the hotel.

**P04** (d) Every person (hereinafter “contractor”) engages in unfair competition for purposes of this chapter who causes or directs any other person, firm, business, or entity to distribute, or cause the distribution of, any handbill to any individual guest rooms in any hotel in violation of subdivision (c) of this section, if the contractor has received written notice from the innkeeper objecting to the distribution of handbills to individual guest rooms in the hotel.

**P05** (e) Every contractor who causes or directs any distributor to distribute, or cause the distribution of, any handbills to any individual guest rooms in any hotel, if the contractor has received written notice from the innkeeper or from any other contractor or intermediary pursuant to this subdivision, objecting to the distribution of handbills to individual guest rooms in the hotel has failed to provide a written copy of that notice to each distributor prior to the commencement of distribution of handbills by the distributor or by any person hired or retained by the distributor for that purpose, or, within 24 hours following the receipt of the notice by the contractor if received after the commencement of distribution, and has failed to instruct and demand any distributor to not distribute, or to cease the distribution of, the handbills to individual guest rooms in any hotel for which such a notice has been received is in violation of this section.

**P06** (f) Any written notice given, or caused to be given, by the innkeeper pursuant to or required by any provision of this section shall be deemed to be in full force and effect until such time as the notice is revoked in writing.

**P07** (g) Nothing in this section shall be deemed to prohibit the distribution of a handbill to guest rooms in any hotel where the distribution has been requested or approved in writing by the innkeeper, or to any individual guest room when the occupant thereof has affirmatively requested or approved the distribution of the handbill during the duration of the guest’s occupancy.
-/

/-!
## Choices made where the text is open

- In P05, the "and" between "failed to provide a written copy" and "failed to instruct and demand" could mean both failures are required or each alone is enough. I require both, as the header says.
- Does "within 24 hours" include exactly 24 hours? I treat 24 as on time and 25 as late.
- Does the written-approval exception in P07 also apply to the notice duty in P05? I apply it only to P03 and P04 (distribution), not to P05.
- The occupant-approval exception in P07 applies to "any individual guest room". The header has one flag for the whole scenario, so I treat occupant approval as excusing the distribution in the case.
- Written revocation (P06) is applied to written notices. I did not let it cancel an oral objection or a posted sign.
- Does an unrevoked written notice that reached the contractor after distribution started and a posted sign interact? Not modelled.
- The header has no fact for whether the contractor's notice is still in force apart from noticeRevokedInWriting, so that one flag is used for both distributor and contractor notices.
- Whether the sign in P03 is "conspicuous" is left to the facts (postedSignAllPlaces); I take that as already decided.
- Whether innkeeper written approval or occupant approval (P07) also excuses a contractor from the notice-forwarding duty in (e).
- Notice received before distribution began, no copy before start but a copy given within 24 hours after receipt: the 24-hour window is stated only for notices received after commencement.
- Whether a contractor violates (e) when the distributor did not actually distribute to guest rooms.
-/

/-!
## Points a checker marked as unclear or missing

- The code treats the two failures in P05 (no timely copy, no instruction to stop) as both required for a violation, following the 'and'. This is a fair literal reading.
- The P07 approval exceptions are not applied to the contractor's notice duty under (e). P07 talks only about prohibiting distribution, so this is defensible.
- There is a single noticeRevokedInWriting flag for every written notice. The facts cannot express a case where the distributor's notice was revoked but the contractor's was not, or the other way round.
- contractorViolatesNoticeDuty does not check isHandbill. A contractor directing distribution of non-handbill material after a notice would still be flagged.
-/

namespace CaliforniaLaw.BPC.S17210

/-- How the innkeeper expressed objection to handbill distribution (P03). -/
inductive Objection where
  /-- No oral objection or qualifying sign. -/
  | noObjection
  /-- Innkeeper objected orally to the distributor (P03). -/
  | oralToDistributor
  /-- Innkeeper posted a sign/notice prohibiting handbills in a conspicuous place in the lobby area AND at all points of access from the exterior to guest room areas (P03). -/
  | postedSignAllPlaces
  /-- A sign was posted but not in the lobby and at all exterior access points (P03). -/
  | postedSignIncomplete
  deriving DecidableEq, Repr

/-- One handbill distribution scenario at one hotel (P01-P07). -/
structure Case where
  /-- The establishment is a hotel, motel, bed and breakfast inn, or similar transient lodging (P01). -/
  isTransientLodging : Bool := true
  /-- The establishment is a residential hotel as defined in Health and Safety Code 50519 (decided elsewhere) (P01). -/
  isResidentialHotel : Bool := false
  /-- The item is a tangible commercial solicitation to guests urging them to patronize a commercial enterprise (P02). -/
  isHandbill : Bool := true
  /-- The handbill was deposited, placed, thrown, scattered, cast or otherwise distributed to individual guest rooms, including at or on a door, doorknob or entryway (P03). -/
  distributedToGuestRooms : Bool := false
  /-- How the innkeeper objected other than by written notice, for the distributor's liability (P03). -/
  objection : Objection := Objection.noObjection
  /-- The distributor received written notice "pursuant to subdivision (e)" that the innkeeper objects to handbill distribution to guest rooms: in practice the written copy of the innkeeper's objection, whether given by the innkeeper or forwarded by a contractor or intermediary (P03, P05, P06). -/
  distributorReceivedWrittenNotice : Bool := false
  /-- The innkeeper revoked the written notice in writing (P06). -/
  noticeRevokedInWriting : Bool := false
  /-- The innkeeper requested or approved the distribution in writing (P07). -/
  approvedInWritingByInnkeeper : Bool := false
  /-- The occupant of the individual guest room affirmatively requested or approved the distribution during the occupancy (P07). -/
  occupantApproved : Bool := false
  /-- The person caused or directed another person, firm or entity to distribute handbills to guest rooms, i.e. is a contractor (P04, P05). -/
  isContractor : Bool := false
  /-- The contractor received written notice objecting to distribution directly from the innkeeper (P04, P05). -/
  contractorReceivedNoticeFromInnkeeper : Bool := false
  /-- The contractor received written notice objecting to distribution from another contractor or an intermediary (not from the innkeeper) (P05). -/
  contractorReceivedNoticeFromContractorOrIntermediary : Bool := false
  /-- The notice was received by the contractor after distribution had commenced (P05). -/
  noticeReceivedAfterDistributionStarted : Bool := false
  /-- The contractor gave a written copy of the notice to each distributor before the distributor (or its hirees) began distributing (P05). -/
  copyGivenBeforeStart : Bool := false
  /-- Hours between the contractor's receipt of the notice and giving each distributor a written copy; none if never given (P05). -/
  hoursUntilCopyGiven : Option Nat := none
  /-- The contractor instructed and demanded that every distributor not distribute, or cease distributing, handbills to guest rooms at that hotel (P05). -/
  contractorInstructedToStop : Bool := false
  deriving DecidableEq, Repr

/-- P01: a covered hotel: transient lodging, not a residential hotel. -/
def isHotel (c : Case) : Bool := c.isTransientLodging && !c.isResidentialHotel

/-- P03/P06: the innkeeper's objection is in force: oral, complete sign, or unrevoked written notice. -/
def objectionInForce (c : Case) : Bool :=
  c.objection == Objection.oralToDistributor
  || c.objection == Objection.postedSignAllPlaces
  || (c.distributorReceivedWrittenNotice && !c.noticeRevokedInWriting)

/-- P07: distribution approved by the innkeeper in writing or by the occupant. -/
def approved (c : Case) : Bool := c.approvedInWritingByInnkeeper || c.occupantApproved

/-- 1 if the distributor engages in unfair competition under subdivision (c) (objection by oral statement, qualifying sign, or received written notice; not excused by written innkeeper approval or occupant approval; hotel not residential); else 0. Does NOT cover contractors. -/
-- P03: "Every person ... engages in unfair competition ... who deposits, places, throws, ... any
-- handbill to any individual guest rooms in any hotel ... where either the innkeeper has expressed
-- objection ..., either orally to the distributor or by the posting of a sign ... in the lobby area
-- and at all points of access ..., or the distributor has received written notice pursuant to
-- subdivision (e)"
-- P07: "Nothing in this section shall be deemed to prohibit the distribution ... requested or
-- approved in writing by the innkeeper, or ... the occupant"
def distributorUnfair (c : Case) : Nat :=
  if isHotel c && c.isHandbill && c.distributedToGuestRooms
     && objectionInForce c && !approved c then 1 else 0

/-- 1 if the contractor engages in unfair competition under subdivision (d): causes or directs distribution in violation of (c) after receiving written notice from the INNKEEPER itself (notice only from another contractor or intermediary does not count here); else 0. Does NOT cover the notice-forwarding duty of (e). -/
-- P04: "Every person ... who causes or directs any other person ... to distribute ... any handbill
-- to any individual guest rooms in any hotel in violation of subdivision (c) of this section, if
-- the contractor has received written notice from the innkeeper objecting"
-- Reading: notice must still be in force (P06), and the distribution must violate (c).
def contractorUnfair (c : Case) : Nat :=
  if c.isContractor && c.contractorReceivedNoticeFromInnkeeper && !c.noticeRevokedInWriting
     && decide (distributorUnfair c = 1) then 1 else 0

/-- The contractor gave each distributor a copy on time: before start if the notice came before
distribution began, otherwise within 24 hours of receipt (P05). -/
def copyOnTime (c : Case) : Bool :=
  if c.noticeReceivedAfterDistributionStarted then
    (match c.hoursUntilCopyGiven with
     | some h => decide (h ≤ 24)
     | none => false)
  else c.copyGivenBeforeStart

/-- 1 if the contractor violates subdivision (e), having received written notice from the innkeeper or from another contractor or intermediary: it BOTH failed to give a written copy to each distributor (before start, or within 24 hours of receipt if received after start) AND failed to instruct and demand that distributors stop (reading: both failures are required); else 0. -/
-- P05: "... has failed to provide a written copy of that notice to each distributor prior to the
-- commencement of distribution ..., or, within 24 hours following the receipt of the notice by
-- the contractor if received after the commencement of distribution, and has failed to instruct
-- and demand any distributor to not distribute, or to cease the distribution ... is in violation
-- of this section."
-- Reading: both failures required (the "and"); 24 hours inclusive. Written-approval exceptions of
-- (g) are not applied, since (e) imposes a notice duty and not a ban on distribution.
def contractorViolatesNoticeDuty (c : Case) : Nat :=
  if isHotel c && c.isContractor
     && (c.contractorReceivedNoticeFromInnkeeper
         || c.contractorReceivedNoticeFromContractorOrIntermediary)
     && !c.noticeRevokedInWriting
     && !copyOnTime c && !c.contractorInstructedToStop then 1 else 0

#guard distributorUnfair { distributedToGuestRooms := true, objection := Objection.oralToDistributor } = 1
#guard distributorUnfair { distributedToGuestRooms := true, objection := Objection.postedSignAllPlaces } = 1
#guard distributorUnfair { distributedToGuestRooms := true, objection := Objection.postedSignIncomplete } = 0
#guard distributorUnfair { distributedToGuestRooms := true } = 0
#guard distributorUnfair { distributedToGuestRooms := true, distributorReceivedWrittenNotice := true } = 1
#guard distributorUnfair {
  distributedToGuestRooms := true, distributorReceivedWrittenNotice := true,
  noticeRevokedInWriting := true } = 0
#guard distributorUnfair {
  distributedToGuestRooms := true, objection := Objection.oralToDistributor,
  approvedInWritingByInnkeeper := true } = 0
#guard distributorUnfair {
  distributedToGuestRooms := true, objection := Objection.oralToDistributor,
  occupantApproved := true } = 0
#guard distributorUnfair {
  distributedToGuestRooms := true, objection := Objection.oralToDistributor,
  isResidentialHotel := true } = 0
#guard distributorUnfair {
  distributedToGuestRooms := true, objection := Objection.oralToDistributor,
  isHandbill := false } = 0
#guard distributorUnfair { objection := Objection.oralToDistributor } = 0
#guard contractorUnfair {
  isContractor := true, distributedToGuestRooms := true,
  distributorReceivedWrittenNotice := true, contractorReceivedNoticeFromInnkeeper := true } = 1
#guard contractorUnfair {
  isContractor := true, distributedToGuestRooms := true,
  distributorReceivedWrittenNotice := true,
  contractorReceivedNoticeFromContractorOrIntermediary := true } = 0
#guard contractorUnfair {
  isContractor := true, distributedToGuestRooms := true,
  contractorReceivedNoticeFromInnkeeper := true } = 0
#guard contractorViolatesNoticeDuty {
  isContractor := true,
  contractorReceivedNoticeFromContractorOrIntermediary := true } = 1
#guard contractorViolatesNoticeDuty {
  isContractor := true, contractorReceivedNoticeFromInnkeeper := true,
  copyGivenBeforeStart := true } = 0
#guard contractorViolatesNoticeDuty {
  isContractor := true, contractorReceivedNoticeFromInnkeeper := true,
  contractorInstructedToStop := true } = 0
#guard contractorViolatesNoticeDuty {
  isContractor := true, contractorReceivedNoticeFromInnkeeper := true,
  noticeReceivedAfterDistributionStarted := true, hoursUntilCopyGiven := some 24 } = 0
#guard contractorViolatesNoticeDuty {
  isContractor := true, contractorReceivedNoticeFromInnkeeper := true,
  noticeReceivedAfterDistributionStarted := true, hoursUntilCopyGiven := some 25 } = 1
#guard contractorViolatesNoticeDuty {
  isContractor := true, contractorReceivedNoticeFromInnkeeper := true,
  noticeReceivedAfterDistributionStarted := true, hoursUntilCopyGiven := some 23 } = 0
#guard contractorViolatesNoticeDuty { isContractor := true } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- oral objection (P03): innkeeper objected orally to distributor
#guard (distributorUnfair {distributedToGuestRooms := true, objection := Objection.oralToDistributor} == 1)

-- sign in all places (P03): qualifying sign posted
#guard (distributorUnfair {distributedToGuestRooms := true, objection := Objection.postedSignAllPlaces} == 1)

-- sign incomplete (P03): sign must be in lobby and at all access points
#guard (distributorUnfair {distributedToGuestRooms := true, objection := Objection.postedSignIncomplete} == 0)

-- no objection (P03): no objection expressed
#guard (distributorUnfair {distributedToGuestRooms := true} == 0)

-- written notice received (P03 P05): written notice of objection
#guard (distributorUnfair {distributedToGuestRooms := true, distributorReceivedWrittenNotice := true} == 1)

-- written notice revoked (P06): notice no longer in force once revoked in writing
#guard (distributorUnfair {distributedToGuestRooms := true, distributorReceivedWrittenNotice := true, noticeRevokedInWriting := true} == 0)

-- revoked notice but oral objection (P03 P06): oral objection independently suffices
#guard (distributorUnfair {distributedToGuestRooms := true, distributorReceivedWrittenNotice := true, noticeRevokedInWriting := true, objection := Objection.oralToDistributor} == 1)

-- innkeeper written approval (P07): approved in writing by innkeeper
#guard (distributorUnfair {distributedToGuestRooms := true, objection := Objection.oralToDistributor, approvedInWritingByInnkeeper := true} == 0)

-- occupant approved (P07): occupant requested or approved
#guard (distributorUnfair {distributedToGuestRooms := true, objection := Objection.postedSignAllPlaces, occupantApproved := true} == 0)

-- residential hotel (P01): residential hotel excluded
#guard (distributorUnfair {distributedToGuestRooms := true, objection := Objection.oralToDistributor, isResidentialHotel := true} == 0)

-- not transient lodging (P01): not a hotel
#guard (distributorUnfair {distributedToGuestRooms := true, objection := Objection.oralToDistributor, isTransientLodging := false} == 0)

-- not a handbill (P02): not a handbill
#guard (distributorUnfair {distributedToGuestRooms := true, objection := Objection.oralToDistributor, isHandbill := false} == 0)

-- not to guest rooms (P03): not distributed to guest rooms
#guard (distributorUnfair {distributedToGuestRooms := false, objection := Objection.oralToDistributor} == 0)

-- contractor with innkeeper notice (P04): directs violating distribution after innkeeper notice
#guard (contractorUnfair {isContractor := true, distributedToGuestRooms := true, objection := Objection.oralToDistributor, contractorReceivedNoticeFromInnkeeper := true} == 1)

-- contractor notice only from intermediary (P04): (d) needs notice from the innkeeper
#guard (contractorUnfair {isContractor := true, distributedToGuestRooms := true, objection := Objection.oralToDistributor, contractorReceivedNoticeFromContractorOrIntermediary := true} == 0)

-- contractor, no violation of (c) (P04): distribution not in violation of (c)
#guard (contractorUnfair {isContractor := true, distributedToGuestRooms := true, contractorReceivedNoticeFromInnkeeper := true} == 0)

-- contractor, innkeeper approved in writing (P04 P07): approved distribution is not prohibited
#guard (contractorUnfair {isContractor := true, distributedToGuestRooms := true, objection := Objection.oralToDistributor, contractorReceivedNoticeFromInnkeeper := true, approvedInWritingByInnkeeper := true} == 0)

-- notice duty: both failures (P05): no copy, no instruction
#guard (contractorViolatesNoticeDuty {isContractor := true, distributedToGuestRooms := true, contractorReceivedNoticeFromInnkeeper := true, copyGivenBeforeStart := false, hoursUntilCopyGiven := none, contractorInstructedToStop := false} == 1)

-- notice duty: instructed (P05): both failures required
#guard (contractorViolatesNoticeDuty {isContractor := true, distributedToGuestRooms := true, contractorReceivedNoticeFromInnkeeper := true, copyGivenBeforeStart := false, hoursUntilCopyGiven := none, contractorInstructedToStop := true} == 0)

-- notice duty: copy before start (P05): copy given before start
#guard (contractorViolatesNoticeDuty {isContractor := true, distributedToGuestRooms := true, contractorReceivedNoticeFromInnkeeper := true, copyGivenBeforeStart := true, contractorInstructedToStop := false} == 0)

-- after start, copy at 24 hours (P05): within 24 hours
#guard (contractorViolatesNoticeDuty {isContractor := true, distributedToGuestRooms := true, contractorReceivedNoticeFromInnkeeper := true, noticeReceivedAfterDistributionStarted := true, hoursUntilCopyGiven := some 24, contractorInstructedToStop := false} == 0)

-- after start, copy at 23 hours (P05): within 24 hours
#guard (contractorViolatesNoticeDuty {isContractor := true, distributedToGuestRooms := true, contractorReceivedNoticeFromInnkeeper := true, noticeReceivedAfterDistributionStarted := true, hoursUntilCopyGiven := some 23, contractorInstructedToStop := false} == 0)

-- after start, copy at 25 hours (P05): late copy and no instruction
#guard (contractorViolatesNoticeDuty {isContractor := true, distributedToGuestRooms := true, contractorReceivedNoticeFromInnkeeper := true, noticeReceivedAfterDistributionStarted := true, hoursUntilCopyGiven := some 25, contractorInstructedToStop := false} == 1)

-- intermediary notice, nothing done (P05): (e) covers notice from another contractor or intermediary
#guard (contractorViolatesNoticeDuty {isContractor := true, distributedToGuestRooms := true, contractorReceivedNoticeFromContractorOrIntermediary := true, noticeReceivedAfterDistributionStarted := true, hoursUntilCopyGiven := none, contractorInstructedToStop := false} == 1)

-- no notice received (P05): duty arises only on notice
#guard (contractorViolatesNoticeDuty {isContractor := true, distributedToGuestRooms := true, contractorInstructedToStop := false} == 0)

end CaliforniaLaw.BPC.S17210
