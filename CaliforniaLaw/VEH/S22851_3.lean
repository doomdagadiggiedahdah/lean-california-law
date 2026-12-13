/-!
# Vehicle Code § 22851.3

Status: **passed**

## The law

Stats. 2003, Ch. 67, Sec. 1 (AB 478, 2003-04 session). In force from 2004-01-01.

**P01** Whenever a peace officer, as defined in Chapter 4.5 (commencing with Section 830) of Title 3 of Part 2 of the Penal Code, or any other employee of a public agency authorized pursuant to Section 22669, removes, or causes the removal of, a vehicle pursuant to Section 22669 and the public agency or, at the request of the public agency, the lienholder determines the estimated value of the vehicle is five hundred dollars ($500) or less, the public agency that removed, or caused the removal of, the vehicle shall cause the disposal of the vehicle under this section, subject to all of the following requirements:

**P02** (a) Not less than 72 hours before the vehicle is removed, the peace officer or the authorized public employee has securely attached to the vehicle a distinctive notice which states that the vehicle will be removed by the public agency.

**P03** This subdivision does not apply to abandoned vehicles removed pursuant to subdivision (d) of Section 22669 which are determined by the public agency to have an estimated value of three hundred dollars ($300) or less.

**P04** (b) Immediately after removal of the vehicle, the public agency which removed, or caused the removal of, the vehicle shall notify the Stolen Vehicle System of the Department of Justice in Sacramento of the removal.

**P05** (c) The public agency that removed, or caused the removal of, the vehicle or, at the request of the public agency, the lienholder shall obtain a copy of the names and addresses of all persons having an interest in the vehicle, if any, from the Department of Motor Vehicles either directly or by use of the California Law Enforcement Telecommunications System.

**P06** This subdivision does not require the public agency or lienholder to obtain a copy of the actual record on file at the Department of Motor Vehicles.

**P07** (d) Within 48 hours of the removal, excluding weekends and holidays, the public agency that removed, or caused the removal of, the vehicle or, at the request of the public agency, the lienholder shall send a notice to the registered and legal owners at their addresses of record with the Department of Motor Vehicles, and to any other person known to have an interest in the vehicle.

**P08** A notice sent by the public agency shall be sent by certified or first-class mail, and a notice sent by the lienholder shall be sent by certified mail.

**P09** The notice shall include all of the following information:

**P10** (1) The name, address, and telephone number of the public agency providing the notice.

**P11** (2) The location of the place of storage and description of the vehicle which shall include, if available, the vehicle make, license plate number, vehicle identification number, and mileage.

**P12** (3) The authority and purpose for the removal of the vehicle.

**P13** (4) A statement that the vehicle may be disposed of 15 days from the date of the notice.

**P14** (5) A statement that the owners and interested persons, or their agents, have the opportunity for a poststorage hearing before the public agency that removed, or caused the removal of, the vehicle to determine the validity of the storage if a request for a hearing is made in person, in writing, or by telephone within 10 days from the date of notice; that, if the owner or interested person, or his or her agent, disagrees with the decision of the public agency, the decision may be reviewed pursuant to Section 11523 of the Government Code; and that during the time of the initial hearing, or during the time the decision is being reviewed pursuant to Section 11523 of the Government Code, the vehicle in question may not be disposed of.

**P15** (e) (1) A requested hearing shall be conducted within 48 hours of the request, excluding weekends and holidays.

**P16** The public agency that removed the vehicle may authorize its own officers to conduct the hearing if the hearing officer is not the same person who directed the storage of the vehicle.

**P17** (2) Failure of either the registered or legal owner or interested person, or his or her agent, to request or to attend a scheduled hearing shall satisfy the poststorage validity hearing requirement of this section.

**P18** (f) The public agency employing the person, or utilizing the services of a contractor or franchiser pursuant to subdivision (b) of Section 22669, that removed, or caused the removal of, the vehicle and that directed any towing or storage, is responsible for the costs incurred for towing and storage if it is determined in the hearing that reasonable grounds to believe that the vehicle was abandoned are not established.

**P19** (g) An authorization for disposal may not be issued by the public agency that removed, or caused the removal of, the vehicle to a lienholder who is storing the vehicle prior to the conclusion of a requested poststorage hearing or any judicial review of that hearing.

**P20** (h) If, after 15 days from the notification date, the vehicle remains unclaimed and the towing and storage fees have not been paid, and if no request for a poststorage hearing was requested or a poststorage hearing was not attended, the public agency that removed, or caused the removal of, the vehicle shall provide to the lienholder who is storing the vehicle, on a form approved by the Department of Motor Vehicles, authorization to dispose of the vehicle.

**P21** The lienholder may request the public agency to provide the authorization to dispose of the vehicle.

**P22** (i) If the vehicle is claimed by the owner or his or her agent within 15 days of the notice date, the lienholder who is storing the vehicle may collect reasonable fees for services rendered, but may not collect lien sale fees as provided in Section 22851.12.

**P23** (j) Disposal of the vehicle by the lienholder who is storing the vehicle may only be to a licensed dismantler or scrap iron processor.

**P24** A copy of the public agency’s authorization for disposal shall be forwarded to the licensed dismantler within five days of disposal to a licensed dismantler.

**P25** A copy of the public agency’s authorization for disposal shall be retained by the lienholder who stored the vehicle for a period of 90 days if the vehicle is disposed of to a scrap iron processor.

**P26** (k) If the names and addresses of the registered and legal owners of the vehicle are not available from the records of the Department of Motor Vehicles, either directly or by use of the California Law Enforcement Telecommunications System, the public agency may issue to the lienholder who stored the vehicle an authorization for disposal at any time after the removal.

**P27** The lienholder may request the public agency to issue an authorization for disposal after the lienholder ascertains that the names and addresses of the registered and legal owners of the vehicle are not available from the records of the Department of Motor Vehicles either directly or by use of the California Law Enforcement Telecommunications System.
( l ) A vehicle disposed of pursuant to this section may not be reconstructed or made operable, unless it is a vehicle that qualifies for either horseless carriage license plates or historical vehicle license plates, pursuant to Section 5004, in which case the vehicle may be reconstructed or made operable.
-/

/-!
## Choices made where the text is open

- P20 says "after 15 days"; this is read as 15 or more days since the notice (as the header describes). "After 15 days" could mean 16 or more.
- P20 "no request ... was requested or a hearing was not attended": a requester who did not attend is treated as having finished the hearing (P17), so disposal is allowed even if hearingAndReviewConcluded is false. Confirm.
- P19 applies to the owner-records-unavailable path (P26) as well, so a pending hearing blocks that path too.
- The section's applicability (value 50000 cents or less) is also applied in disposalAuthorizationAllowed and agencyPaysTowStorage; the header only says so for the notice rule. Confirm.
- P03: "determined by the public agency to have an estimated value of $300 or less" is taken from estimatedValueCents; the header has no separate field for the agency's determination.
- P18: the hearing determination is read as the only trigger for agency cost responsibility; no cost amounts are modelled.
- The P27 text runs the lienholder-request sentence into subdivision (l) (no reconstruction); (l) is not modelled.
- The 10-day hearing-request window (P14) is a fact in the header (hearingRequested), not checked here.
- A hearing was requested and the requester did not attend, but the hearing is not marked concluded: P20 treats non-attendance as satisfying the requirement, while P19 bars authorization before the requested hearing concludes; it is unclear whether a hearing nobody attended counts as concluded.
- Owner records unavailable but the vehicle was claimed or fees were paid: P26 says "at any time after the removal" without repeating P20's conditions.
-/

/-!
## Points a checker marked as unclear or missing

- P20 'after 15 days from the notification date' is coded as daysSinceNotice >= 15. P13 ('may be disposed of 15 days from the date of the notice') supports counting day 15, while a strict 'after' reading would need day 16. P22 ('claimed within 15 days') overlaps on day 15. Either reading is fair.
- if a hearing was requested, attended and concluded (vehicle upheld as abandoned), P20 does not on its words mandate authorization, and the code returns false. The section does not say what happens after an attended hearing, so this is silence rather than a contradiction.
- P26 (k) authorization 'at any time after the removal' is coded as still blocked by a pending requested hearing (P19). That is a fair way to combine (g) and (k).
- claim-within-15-days fees (P22), the 48-hour notice timing and mail method (P07-P08), notice contents (P09-P14), disposal recipients (P23-P25), and the reconstruction bar with its horseless-carriage/historical exception ((l)) are not modeled.
-/

namespace CaliforniaLaw.VEH.S22851_3

/-- Facts about one vehicle removed under VEH 22669 and valued at $500 or less (VEH 22851.3). -/
structure Case where
  /-- Estimated value of the vehicle in cents, as determined by the public agency or at its request the lienholder (P01). The section applies when this is 50000 or less. -/
  estimatedValueCents : Nat := 0
  /-- The vehicle is an abandoned vehicle removed under subdivision (d) of Section 22669 (P03). -/
  removedAsAbandonedUnder22669d : Bool := false
  /-- Days from the date of the notice sent to owners, until now (P13, P20, P22). -/
  daysSinceNotice : Nat := 0
  /-- Someone requested a poststorage hearing within 10 days of the notice date (P14). -/
  hearingRequested : Bool := false
  /-- The requested hearing has been concluded, including any judicial review (P19). -/
  hearingAndReviewConcluded : Bool := false
  /-- The requesting owner or interested person failed to attend the scheduled hearing (P17, P20). -/
  hearingNotAttended : Bool := false
  /-- The vehicle is still unclaimed (P20). -/
  unclaimed : Bool := true
  /-- Towing and storage fees have been paid (P20). -/
  feesPaid : Bool := false
  /-- Names and addresses of the registered and legal owners are NOT available from DMV records, directly or via CLETS (P26). -/
  ownerRecordsUnavailable : Bool := false
  /-- At the hearing it was determined that reasonable grounds to believe the vehicle was abandoned were not established (P18). -/
  abandonmentGroundsNotEstablished : Bool := false
  deriving DecidableEq, Repr

-- Helper: the section applies only to a vehicle valued at $500 or less.
-- "the estimated value of the vehicle is five hundred dollars ($500) or less"
def sectionApplies (c : Case) : Bool := c.estimatedValueCents ≤ 50000

/-- Minimum hours before removal that the distinctive notice must have been attached to the vehicle: 72 (P02), or 0 for an abandoned vehicle removed under 22669(d) valued at $300 (30000 cents) or less (P03). Does NOT cover whether the section applies at all. -/
-- "Not less than 72 hours before the vehicle is removed ... This subdivision does not apply to abandoned vehicles
-- removed pursuant to subdivision (d) of Section 22669 which are determined ... to have an estimated value of
-- three hundred dollars ($300) or less."
def noticeHoursBeforeRemoval (c : Case) : Nat :=
  if c.removedAsAbandonedUnder22669d && c.estimatedValueCents ≤ 30000 then 0 else 72

-- Helper: a requested hearing (or review) is still pending. A requester who failed to attend has
-- satisfied the hearing requirement (P17), so that is not treated as pending.
-- "An authorization for disposal may not be issued ... prior to the conclusion of a requested poststorage hearing
-- or any judicial review of that hearing."
def hearingPending (c : Case) : Bool :=
  c.hearingRequested && !c.hearingAndReviewConcluded && !c.hearingNotAttended

/-- True if the public agency may/must give the storing lienholder an authorization for disposal now (P19, P20, P26): either owner records are unavailable (any time after removal, subject to P19), or 15+ days have passed since notice, vehicle unclaimed, fees unpaid, and no hearing was requested or the hearing was not attended; never while a requested hearing or review is unconcluded. Does NOT cover who may buy the vehicle. -/
-- "(h) If, after 15 days from the notification date, the vehicle remains unclaimed and the towing and storage fees
-- have not been paid, and if no request for a poststorage hearing was requested or a poststorage hearing was not
-- attended, the public agency ... shall provide to the lienholder ... authorization to dispose of the vehicle."
-- "(k) If the names and addresses of the registered and legal owners ... are not available ..., the public agency
-- may issue to the lienholder ... an authorization for disposal at any time after the removal."
-- Read: "after 15 days" is taken as 15 or more days (as the header says).
def disposalAuthorizationAllowed (c : Case) : Bool :=
  sectionApplies c && !hearingPending c &&
    (c.ownerRecordsUnavailable ||
      (15 ≤ c.daysSinceNotice && c.unclaimed && !c.feesPaid && (!c.hearingRequested || c.hearingNotAttended)))

/-- True if the public agency is responsible for towing and storage costs (P18). -/
-- "is responsible for the costs incurred for towing and storage if it is determined in the hearing that reasonable
-- grounds to believe that the vehicle was abandoned are not established."
def agencyPaysTowStorage (c : Case) : Bool :=
  sectionApplies c && c.abandonmentGroundsNotEstablished

#guard noticeHoursBeforeRemoval {} == 72
#guard noticeHoursBeforeRemoval { removedAsAbandonedUnder22669d := true, estimatedValueCents := 30000 } == 0
#guard noticeHoursBeforeRemoval { removedAsAbandonedUnder22669d := true, estimatedValueCents := 30001 } == 72
#guard noticeHoursBeforeRemoval { removedAsAbandonedUnder22669d := true, estimatedValueCents := 29999 } == 0
#guard noticeHoursBeforeRemoval { removedAsAbandonedUnder22669d := false, estimatedValueCents := 100 } == 72
#guard disposalAuthorizationAllowed { daysSinceNotice := 15 } == true
#guard disposalAuthorizationAllowed { daysSinceNotice := 14 } == false
#guard disposalAuthorizationAllowed { daysSinceNotice := 16 } == true
#guard disposalAuthorizationAllowed { daysSinceNotice := 20, feesPaid := true } == false
#guard disposalAuthorizationAllowed { daysSinceNotice := 20, unclaimed := false } == false
#guard disposalAuthorizationAllowed { daysSinceNotice := 20, hearingRequested := true } == false
#guard disposalAuthorizationAllowed { daysSinceNotice := 20, hearingRequested := true, hearingAndReviewConcluded := true } == false
#guard disposalAuthorizationAllowed { daysSinceNotice := 20, hearingRequested := true, hearingNotAttended := true } == true
#guard disposalAuthorizationAllowed { daysSinceNotice := 0, ownerRecordsUnavailable := true } == true
#guard disposalAuthorizationAllowed { ownerRecordsUnavailable := true, hearingRequested := true } == false
#guard disposalAuthorizationAllowed { daysSinceNotice := 20, estimatedValueCents := 50001 } == false
#guard disposalAuthorizationAllowed { daysSinceNotice := 20, estimatedValueCents := 50000 } == true
#guard agencyPaysTowStorage { abandonmentGroundsNotEstablished := true } == true
#guard agencyPaysTowStorage {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- abandoned 22669(d) at $300 (P02 P03): $300 or less: notice subdivision does not apply
#guard (noticeHoursBeforeRemoval {estimatedValueCents := 30000, removedAsAbandonedUnder22669d := true} == 0)

-- abandoned 22669(d) at $299.99 (P02 P03): under $300
#guard (noticeHoursBeforeRemoval {estimatedValueCents := 29999, removedAsAbandonedUnder22669d := true} == 0)

-- abandoned 22669(d) at $300.01 (P02 P03): over $300, 72 hours required
#guard (noticeHoursBeforeRemoval {estimatedValueCents := 30001, removedAsAbandonedUnder22669d := true} == 72)

-- abandoned 22669(d) at $500 (P02 P03): over $300
#guard (noticeHoursBeforeRemoval {estimatedValueCents := 50000, removedAsAbandonedUnder22669d := true} == 72)

-- not 22669(d) at $300 (P02 P03): exception only for abandoned vehicles under 22669(d)
#guard (noticeHoursBeforeRemoval {estimatedValueCents := 30000} == 72)

-- not 22669(d) at $100 (P02 P03): exception only for 22669(d)
#guard (noticeHoursBeforeRemoval {estimatedValueCents := 10000} == 72)

-- 15 days, unclaimed, unpaid, no hearing (P13 P20): 15 days from notice date reached
#guard (disposalAuthorizationAllowed {daysSinceNotice := 15} == true)

-- 14 days (P20): 15 days not yet passed
#guard (disposalAuthorizationAllowed {daysSinceNotice := 14} == false)

-- 16 days (P20): after 15 days
#guard (disposalAuthorizationAllowed {daysSinceNotice := 16} == true)

-- fees paid (P20): fees must be unpaid
#guard (disposalAuthorizationAllowed {daysSinceNotice := 20, feesPaid := true} == false)

-- claimed (P20): vehicle must remain unclaimed
#guard (disposalAuthorizationAllowed {daysSinceNotice := 20, unclaimed := false} == false)

-- hearing requested but not attended, concluded (P17 P20): hearing not attended satisfies requirement
#guard (disposalAuthorizationAllowed {daysSinceNotice := 20, hearingRequested := true, hearingNotAttended := true, hearingAndReviewConcluded := true} == true)

-- hearing requested and pending (P19 P20): no authorization before conclusion of requested hearing
#guard (disposalAuthorizationAllowed {daysSinceNotice := 20, hearingRequested := true} == false)

-- hearing requested, attended, concluded (P20): P20 needs no request or non-attendance; P26 not met
#guard (disposalAuthorizationAllowed {daysSinceNotice := 20, hearingRequested := true, hearingAndReviewConcluded := true} == false)

-- owner records unavailable right after removal (P26): any time after removal
#guard (disposalAuthorizationAllowed {ownerRecordsUnavailable := true} == true)

-- owner records unavailable but hearing pending (P19 P26): P19 bars authorization before hearing concludes
#guard (disposalAuthorizationAllowed {ownerRecordsUnavailable := true, hearingRequested := true} == false)

-- owner records unavailable, hearing concluded (P19 P26): hearing concluded, P26 allows any time
#guard (disposalAuthorizationAllowed {ownerRecordsUnavailable := true, hearingRequested := true, hearingAndReviewConcluded := true} == true)

-- abandonment grounds not established (P18): agency responsible for costs
#guard (agencyPaysTowStorage {hearingRequested := true, hearingAndReviewConcluded := true, abandonmentGroundsNotEstablished := true} == true)

-- abandonment grounds established (P18): no determination against abandonment
#guard (agencyPaysTowStorage {hearingRequested := true, hearingAndReviewConcluded := true} == false)

-- no hearing (P18): no hearing determination
#guard (agencyPaysTowStorage {daysSinceNotice := 20} == false)

end CaliforniaLaw.VEH.S22851_3
