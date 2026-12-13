/-!
# Business and Professions Code § 17577.3

Status: **passed**

## The law

Stats. 2018, Ch. 932, Sec. 1 (SB 981, 2017-18 session). In force from 2019-01-01.

**P01** (a) A contract or offer which is subject to approval, for the sale, lease, or rental of a water treatment device shall be deemed a home solicitation contract or offer, as defined in subdivision (a) of Section 1689.5 of the Civil Code regardless of where the contract or offer was made, and shall be subject to the provisions of Sections 1689.5 to 1689.13, inclusive, of the Civil Code if the contract or offer arises out of a scheduled presentation to promote the sale, lease, or rental of a water treatment device to a person invited to attend the presentation at a location other than a private residence.

**P02** (b) A water treatment device or any other materials that are the subject of a contract offer described in subdivision (a) may
be delivered and installed during the rescission period provided in Sections 1689.5 to 1689.13, inclusive, of the Civil Code.

**P03** Notwithstanding any other law, if a buyer exercises his or her right to rescind the contract in accordance with those rescission provisions, the seller shall be responsible for all costs in removing the installed water treatment device or any other materials and shall remove that device or any other materials within 20 days of the rescission.

**P04** If the seller’s services result in the alteration of property of the buyer, the seller shall restore the property to substantially as good condition as it was at the time the services were rendered.

**P05** (c) A water treatment device or any other materials that are the subject of a contract offer described in subdivision (a) shall be delivered and installed in accordance with Section 7163 and the federal Truth in Lending Act (15 U.S.C.

**P06** Sec. 1601 et seq.), as applicable.
-/

/-!
## Choices made where the text is open

- "A contract or offer which is subject to approval": the text does not say who must approve or what approval means. I used the header fact subjectToApproval as given.
- "Within 20 days of the rescission": I counted day 20 as on time and day 21 as late; whether the count starts on the day of rescission or the day after is not stated.
- P01 requires the presentation to be to "a person invited to attend" and at a place that is not a private residence; I required all of the header facts together (the plainest reading).
- P05 and P06 are one sentence cut in two (citation to the federal Truth in Lending Act); I treated both as not modelled. Section 7163 and the federal act are not in the source.
- P03 also makes the seller pay all removal costs and P04 requires restoring altered property; neither has a header fact, so they are not modelled.
- Whether the removal duty applies when the buyer rescinds but the device was never installed is not stated.
-/

/-!
## Points a checker marked as unclear or missing

- P01 requires the presentation to be to 'a person invited to attend'; the code requires the buyer to be the invitee (buyerInvited). A contract with a non-invited buyer arising from a presentation to invitees is a fair-reading edge.
- 'within 20 days of the rescission' read as day 20 inclusive; reasonable.
- Seller's responsibility for all removal costs (P03), restoration of altered property (P04), permission to deliver/install during the rescission period (P02), and compliance with Section 7163 and TILA (P05-P06) are not modeled.
-/

namespace CaliforniaLaw.BPC.S17577_3

/-- Facts about a water treatment device contract. -/
structure Case where
  /-- The contract or offer is for sale, lease, or rental of a water treatment device. (P01) -/
  isWaterTreatmentDeviceContract : Bool := false
  /-- The contract or offer is subject to approval. (P01) -/
  subjectToApproval : Bool := false
  /-- The contract or offer arises out of a scheduled presentation to promote sale, lease, or rental of a water treatment device. (P01) -/
  arisesFromScheduledPresentation : Bool := false
  /-- The buyer was invited to attend the presentation. (P01) -/
  buyerInvited : Bool := false
  /-- The presentation was at a location other than a private residence. (P01) -/
  presentationNotAtPrivateResidence : Bool := false
  /-- The buyer exercised the right to rescind in accordance with Civil Code 1689.5 to 1689.13. (P03) -/
  buyerRescinded : Bool := false
  /-- Days elapsed since rescission until the seller removed the device and materials; use 0 if not yet removed and see `removed`. Days. (P03) -/
  daysSinceRescission : Nat := 0
  /-- The seller has removed the installed device and other materials. (P03) -/
  removed : Bool := false
  deriving DecidableEq, Repr

/-- True if the contract or offer is deemed a home solicitation contract subject to Civil Code 1689.5 to 1689.13, regardless of where made. Does not cover the Civil Code rules themselves. (P01) -/
/- "(a) A contract or offer which is subject to approval, for the sale, lease, or rental of a water treatment device shall be deemed a home solicitation contract or offer ... regardless of where the contract or offer was made, ... if the contract or offer arises out of a scheduled presentation to promote the sale, lease, or rental of a water treatment device to a person invited to attend the presentation at a location other than a private residence."
   Reading: all five conditions are required together. -/
def isHomeSolicitation (c : Case) : Bool :=
  c.isWaterTreatmentDeviceContract && c.subjectToApproval && c.arisesFromScheduledPresentation
    && c.buyerInvited && c.presentationNotAtPrivateResidence

/-- True if the seller has met the removal duty: the contract is covered, the buyer rescinded, and the seller removed the device and materials within 20 days of rescission. False if not covered or not rescinded or not removed in time. Does not cover who bears the cost or property restoration. (P03) -/
/- "if a buyer exercises his or her right to rescind the contract in accordance with those rescission provisions, the seller shall be responsible for all costs in removing the installed water treatment device or any other materials and shall remove that device or any other materials within 20 days of the rescission."
   Reading: day 20 after rescission is still within 20 days. -/
def removalOnTime (c : Case) : Bool :=
  isHomeSolicitation c && c.buyerRescinded && c.removed && decide (c.daysSinceRescission ≤ 20)

/-- Helper for tests: a covered contract. -/
def coveredCase : Case :=
  { isWaterTreatmentDeviceContract := true, subjectToApproval := true,
    arisesFromScheduledPresentation := true, buyerInvited := true,
    presentationNotAtPrivateResidence := true }

#guard isHomeSolicitation coveredCase == true
#guard isHomeSolicitation { coveredCase with isWaterTreatmentDeviceContract := false } == false
#guard isHomeSolicitation { coveredCase with subjectToApproval := false } == false
#guard isHomeSolicitation { coveredCase with arisesFromScheduledPresentation := false } == false
#guard isHomeSolicitation { coveredCase with buyerInvited := false } == false
#guard isHomeSolicitation { coveredCase with presentationNotAtPrivateResidence := false } == false
#guard removalOnTime { coveredCase with buyerRescinded := true, removed := true, daysSinceRescission := 20 } == true
#guard removalOnTime { coveredCase with buyerRescinded := true, removed := true, daysSinceRescission := 19 } == true
#guard removalOnTime { coveredCase with buyerRescinded := true, removed := true, daysSinceRescission := 0 } == true
#guard removalOnTime { coveredCase with buyerRescinded := true, removed := true, daysSinceRescission := 21 } == false
#guard removalOnTime { coveredCase with buyerRescinded := true, removed := false, daysSinceRescission := 5 } == false
#guard removalOnTime { coveredCase with buyerRescinded := false, removed := true, daysSinceRescission := 5 } == false
#guard removalOnTime { coveredCase with subjectToApproval := false, buyerRescinded := true, removed := true, daysSinceRescission := 5 } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions met (P01): all elements of (a)
#guard (isHomeSolicitation {isWaterTreatmentDeviceContract := true, subjectToApproval := true, arisesFromScheduledPresentation := true, buyerInvited := true, presentationNotAtPrivateResidence := true} == true)

-- not a water device (P01): must be water treatment device
#guard (isHomeSolicitation {subjectToApproval := true, arisesFromScheduledPresentation := true, buyerInvited := true, presentationNotAtPrivateResidence := true} == false)

-- not subject to approval (P01): must be subject to approval
#guard (isHomeSolicitation {isWaterTreatmentDeviceContract := true, arisesFromScheduledPresentation := true, buyerInvited := true, presentationNotAtPrivateResidence := true} == false)

-- no scheduled presentation (P01): must arise from scheduled presentation
#guard (isHomeSolicitation {isWaterTreatmentDeviceContract := true, subjectToApproval := true, buyerInvited := true, presentationNotAtPrivateResidence := true} == false)

-- buyer not invited (P01): person invited to attend
#guard (isHomeSolicitation {isWaterTreatmentDeviceContract := true, subjectToApproval := true, arisesFromScheduledPresentation := true, presentationNotAtPrivateResidence := true} == false)

-- presentation at private residence (P01): location must be other than a private residence
#guard (isHomeSolicitation {isWaterTreatmentDeviceContract := true, subjectToApproval := true, arisesFromScheduledPresentation := true, buyerInvited := true} == false)

-- removed day 19 (P03): within 20 days
#guard (removalOnTime {isWaterTreatmentDeviceContract := true, subjectToApproval := true, arisesFromScheduledPresentation := true, buyerInvited := true, presentationNotAtPrivateResidence := true, buyerRescinded := true, removed := true, daysSinceRescission := 19} == true)

-- removed day 20 (P03): within 20 days includes day 20
#guard (removalOnTime {isWaterTreatmentDeviceContract := true, subjectToApproval := true, arisesFromScheduledPresentation := true, buyerInvited := true, presentationNotAtPrivateResidence := true, buyerRescinded := true, removed := true, daysSinceRescission := 20} == true)

-- removed day 21 (P03): late
#guard (removalOnTime {isWaterTreatmentDeviceContract := true, subjectToApproval := true, arisesFromScheduledPresentation := true, buyerInvited := true, presentationNotAtPrivateResidence := true, buyerRescinded := true, removed := true, daysSinceRescission := 21} == false)

-- not removed (P03): not removed
#guard (removalOnTime {isWaterTreatmentDeviceContract := true, subjectToApproval := true, arisesFromScheduledPresentation := true, buyerInvited := true, presentationNotAtPrivateResidence := true, buyerRescinded := true} == false)

-- not rescinded (P03): no rescission
#guard (removalOnTime {isWaterTreatmentDeviceContract := true, subjectToApproval := true, arisesFromScheduledPresentation := true, buyerInvited := true, presentationNotAtPrivateResidence := true, removed := true, daysSinceRescission := 5} == false)

-- not covered (P01 P03): contract not covered by (a)
#guard (removalOnTime {isWaterTreatmentDeviceContract := true, subjectToApproval := true, arisesFromScheduledPresentation := true, buyerInvited := true, buyerRescinded := true, removed := true, daysSinceRescission := 5} == false)

end CaliforniaLaw.BPC.S17577_3
