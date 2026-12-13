/-!
# Civil Code § 1587

Status: **passed**

## The law

Stats. 2014, Ch. 144, Sec. 2 (AB 1847, 2013-14 session). In force from 2015-01-01.

**P01** A proposal is revoked by any of the following:

**P02** (a) By the communication of notice of revocation by the proposer to the other party, in the manner prescribed by Sections 1581 and 1583, before his or her acceptance has been communicated to the former.

**P03** (b) By the lapse of the time prescribed in the
proposal for its acceptance or, if no time is prescribed, the lapse of a reasonable time without communication of the acceptance.

**P04** (c) By the failure of the acceptor to fulfill a condition precedent to acceptance.

**P05** (d) By the death or legal incapacity to make decisions of the proposer.
-/

/-!
## Choices made where the text is open

- Does a prescribed time "lapse" when elapsed days equal the limit, or only when they exceed it? Used: only when they exceed it.
- "Reasonable time" is decided by a court; taken from the given flag.
- Whether the notice was in the prescribed manner (Sections 1581 and 1583) is taken from the given flag.
- Does the death or incapacity of the proposer revoke the proposal even if acceptance was already communicated? The text says so without limit; modelled that way.
- Days elapsed exactly equal to the prescribed time (e.g. 5 of 5): whether the time has "lapsed".
- Acceptance already communicated, then proposer dies, loses capacity, or a condition fails: whether a proposal already accepted can still be revoked under (b)-(d).
-/

/-!
## Points a checker marked as unclear or missing

- with a prescribed time of t days, lapse is elapsed > t (so day t is still open). Treating day t as the last day for acceptance is a fair reading.
- when a time is prescribed, reasonableTimeLapsed is ignored. This fits 'or, if no time is prescribed'.
- a revocation notice and an acceptance communicated at the same moment cannot be expressed. acceptanceCommunicatedBeforeRevocation = false is treated as the revocation being 'before'.
-/

namespace CaliforniaLaw.CIV.S1587

/-- Facts about a proposal (offer) and events after it was made. -/
structure Case where
  /-- Proposer communicated a notice of revocation to the other party (P02). -/
  revocationNoticeCommunicated : Bool := false
  /-- That notice was communicated in the manner prescribed by Civil Code 1581 and 1583 (a legal question left to those sections) (P02). -/
  noticeInPrescribedManner : Bool := false
  /-- The acceptance had already been communicated to the proposer before the revocation notice was communicated (P02). -/
  acceptanceCommunicatedBeforeRevocation : Bool := false
  /-- Time prescribed in the proposal for acceptance, in days; none if no time was prescribed (P03). -/
  timePrescribedDays : Option Nat := none
  /-- Days elapsed since the proposal without communication of acceptance (P03). -/
  daysElapsedWithoutAcceptance : Nat := 0
  /-- If no time was prescribed: a reasonable time has lapsed without communication of acceptance (a court-decided question, one yes/no) (P03). -/
  reasonableTimeLapsed : Bool := false
  /-- The proposal had a condition precedent to acceptance and the acceptor failed to fulfill it (P04). -/
  conditionPrecedentFailed : Bool := false
  /-- The proposer died (P05). -/
  proposerDied : Bool := false
  /-- The proposer lost legal capacity to make decisions (P05). -/
  proposerLostCapacity : Bool := false
  deriving DecidableEq, Repr

/-- True if the proposal is revoked by any of (a)-(d) (P01-P05). Does NOT cover whether a contract was otherwise formed or whether acceptance was valid. -/
-- P01: "A proposal is revoked by any of the following:"
-- (a) "By the communication of notice of revocation by the proposer to the other party, in the
-- manner prescribed by Sections 1581 and 1583, before his or her acceptance has been
-- communicated to the former."
-- (b) "By the lapse of the time prescribed in the proposal for its acceptance or, if no time is
-- prescribed, the lapse of a reasonable time without communication of the acceptance."
-- (c) "By the failure of the acceptor to fulfill a condition precedent to acceptance."
-- (d) "By the death or legal incapacity to make decisions of the proposer."
-- Reading: with a prescribed time, time lapses when elapsed days exceed it (see the open points above).
def isRevoked (c : Case) : Bool :=
  let byNotice :=
    c.revocationNoticeCommunicated && c.noticeInPrescribedManner
    && !c.acceptanceCommunicatedBeforeRevocation
  let byLapse :=
    match c.timePrescribedDays with
    | some t => decide (c.daysElapsedWithoutAcceptance > t)
    | none => c.reasonableTimeLapsed
  byNotice || byLapse || c.conditionPrecedentFailed || c.proposerDied || c.proposerLostCapacity

#guard isRevoked {} = false
#guard isRevoked { revocationNoticeCommunicated := true, noticeInPrescribedManner := true } = true
#guard isRevoked { revocationNoticeCommunicated := true, noticeInPrescribedManner := false } = false
#guard isRevoked { revocationNoticeCommunicated := true, noticeInPrescribedManner := true, acceptanceCommunicatedBeforeRevocation := true } = false
#guard isRevoked { timePrescribedDays := some 10, daysElapsedWithoutAcceptance := 10 } = false
#guard isRevoked { timePrescribedDays := some 10, daysElapsedWithoutAcceptance := 11 } = true
#guard isRevoked { timePrescribedDays := some 10, daysElapsedWithoutAcceptance := 9 } = false
#guard isRevoked { timePrescribedDays := some 10, daysElapsedWithoutAcceptance := 5, reasonableTimeLapsed := true } = false
#guard isRevoked { timePrescribedDays := none, reasonableTimeLapsed := true } = true
#guard isRevoked { timePrescribedDays := none, daysElapsedWithoutAcceptance := 1000 } = false
#guard isRevoked { conditionPrecedentFailed := true } = true
#guard isRevoked { proposerDied := true } = true
#guard isRevoked { proposerLostCapacity := true } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nothing happened (P01): no ground
#guard (isRevoked {} == false)

-- proper notice before acceptance (P02): (a)
#guard (isRevoked {revocationNoticeCommunicated := true, noticeInPrescribedManner := true} == true)

-- notice not in prescribed manner (P02): must be in manner of 1581 and 1583
#guard (isRevoked {revocationNoticeCommunicated := true, noticeInPrescribedManner := false} == false)

-- notice after acceptance communicated (P02): must precede acceptance
#guard (isRevoked {revocationNoticeCommunicated := true, noticeInPrescribedManner := true, acceptanceCommunicatedBeforeRevocation := true} == false)

-- manner flag without notice (P02): no notice communicated
#guard (isRevoked {noticeInPrescribedManner := true} == false)

-- prescribed time lapsed (P03): time prescribed has lapsed
#guard (isRevoked {timePrescribedDays := some 5, daysElapsedWithoutAcceptance := 6} == true)

-- prescribed time not lapsed (P03): still within prescribed time
#guard (isRevoked {timePrescribedDays := some 5, daysElapsedWithoutAcceptance := 4} == false)

-- prescribed time well lapsed (P03): time prescribed has lapsed
#guard (isRevoked {timePrescribedDays := some 0, daysElapsedWithoutAcceptance := 30} == true)

-- prescribed time, reasonable flag irrelevant (P03): reasonable-time rule only if no time is prescribed
#guard (isRevoked {timePrescribedDays := some 10, daysElapsedWithoutAcceptance := 3, reasonableTimeLapsed := true} == false)

-- no time, reasonable lapsed (P03): reasonable time lapsed
#guard (isRevoked {timePrescribedDays := (none : Option Nat), reasonableTimeLapsed := true} == true)

-- no time, reasonable not lapsed, many days (P03): reasonable-time test decided by flag
#guard (isRevoked {timePrescribedDays := (none : Option Nat), daysElapsedWithoutAcceptance := 1000, reasonableTimeLapsed := false} == false)

-- condition precedent failed (P04): (c)
#guard (isRevoked {conditionPrecedentFailed := true} == true)

-- proposer died (P05): (d) death
#guard (isRevoked {proposerDied := true} == true)

-- proposer lost capacity (P05): (d) incapacity
#guard (isRevoked {proposerLostCapacity := true} == true)

-- bad notice but death (P02 P05): any of the grounds
#guard (isRevoked {revocationNoticeCommunicated := true, noticeInPrescribedManner := false, proposerDied := true} == true)

-- bad notice but time lapsed (P02 P03): any of the grounds
#guard (isRevoked {revocationNoticeCommunicated := true, timePrescribedDays := some 2, daysElapsedWithoutAcceptance := 3} == true)

-- time not lapsed but condition failed (P03 P04): any of the grounds
#guard (isRevoked {timePrescribedDays := some 10, daysElapsedWithoutAcceptance := 1, conditionPrecedentFailed := true} == true)

end CaliforniaLaw.CIV.S1587
