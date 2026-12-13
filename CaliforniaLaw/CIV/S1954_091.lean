/-!
# Civil Code § 1954.091

Status: **passed**

## The law

Stats. 2022, Ch. 645, Sec. 1 (AB 1991, 2021-22 session). In force from 2023-01-01.

**P01** (a) Section 310.3 of Chapter 3 (commencing with Section 301.1) of Part 2 of Title 24 (the California Building Standards Code) of the California Code of Regulations shall not be interpreted to restrict the duration of occupancy for shelter program participants.

**P02** (b) (1) This chapter shall not be interpreted to either confer or deny any tenant rights or protections for persons who hire pursuant to Section 1940, or any rights that the tenant may otherwise be entitled to under any applicable federal, state, or local law.

**P03** (2) Notwithstanding paragraph (1), a shelter program participant of
a shelter program that complies with the requirements described in Section 1954.09 shall be entitled to all of the following:

**P04** (A) A shelter program participant’s continued occupancy in a motel or hotel does not constitute a new tenancy.

**P05** (B) A shelter program participant shall not be considered a person who hires pursuant to Section 1940 for the purposes of Section 1161 of the Code of Civil Procedure.

**P06** (C) Receipt of a written termination policy.

**P07** (D) Disclosure of a termination notice procedure.

**P08** (E) Thirty days’ notice prior to termination, except as described in Section 1954.09.

**P09** (F) Right to appeal termination pursuant to the grievance policy required by Section 1954.09.
-/

/-!
## Choices made where the text is open

- P08: "except as described in Section 1954.09" is read, as the header does, to cover both direct-threat immediate removal and self-exit; the text of 1954.09 is not in this section.
- P08: the notice entitlement is given to any participant in a complying program (not only those in a motel or hotel); only P04 requires a motel or hotel.
- P03: "a shelter program that complies" is the header flag; I did not check 1954.09 requirements.
- P05, P06, P07, P09: entitlements not computed by the two signatures; left out.
-/

/-!
## Points a checker marked as unclear or missing

- P08 says 30 days' notice 'except as described in Section 1954.09'. The section doesn't say what those exceptions are. The code hard-codes two (direct threat, self-exit) that can't be checked against this text; any other 1954.09 exception can't be expressed.
- P05-P07 and P09 (CCP 1161 status, written termination policy, notice procedure disclosure, appeal right) have no decision function. P01 (Title 24 310.3 duration) isn't modeled.
-/

namespace CaliforniaLaw.CIV.S1954_091

/-- Facts about a shelter program participant (CIV 1954.091). -/
structure Case where
  /-- P03: the person is a shelter program participant. -/
  isShelterProgramParticipant : Bool := false
  /-- P03: the shelter program complies with the requirements of Section 1954.09. This is decided by that section; it is one yes/no here. -/
  programCompliesWith1954_09 : Bool := false
  /-- P04: the participant's occupancy is in a motel or hotel (rather than another shelter site). -/
  occupiesMotelOrHotel : Bool := false
  /-- P08: the termination is for a "direct threat" permitting immediate removal under Section 1954.09. -/
  directThreatImmediateRemoval : Bool := false
  /-- P08: the participant has self-exited, exempting 30-day notice under Section 1954.09. -/
  participantSelfExited : Bool := false
  deriving DecidableEq, Repr

/-- True if the participant is entitled under P03-P04 to have continued occupancy in a motel or hotel not constitute a new tenancy: a participant in a complying program occupying a motel or hotel. Does NOT cover other rights, which this chapter neither grants nor denies (P02). -/
-- (b)(2) "a shelter program participant of a shelter program that complies with the requirements described in Section 1954.09 shall be entitled to ... (A) A shelter program participant's continued occupancy in a motel or hotel does not constitute a new tenancy."
def continuedOccupancyNotNewTenancy (c : Case) : Bool :=
  c.isShelterProgramParticipant && c.programCompliesWith1954_09 && c.occupiesMotelOrHotel

/-- Days of notice before termination the participant is entitled to under P03 and P08: 30 for a participant in a complying program, except 0 when 1954.09 excepts it (direct threat or self-exit); 0 if the participant has no such entitlement. -/
-- (b)(2)(E) "Thirty days' notice prior to termination, except as described in Section 1954.09."
def entitledNoticeDays (c : Case) : Nat :=
  if c.isShelterProgramParticipant && c.programCompliesWith1954_09 then
    (if c.directThreatImmediateRemoval || c.participantSelfExited then 0 else 30)
  else 0

#guard continuedOccupancyNotNewTenancy { isShelterProgramParticipant := true, programCompliesWith1954_09 := true, occupiesMotelOrHotel := true } = true
#guard continuedOccupancyNotNewTenancy { isShelterProgramParticipant := true, programCompliesWith1954_09 := true } = false
#guard continuedOccupancyNotNewTenancy { isShelterProgramParticipant := true, occupiesMotelOrHotel := true } = false
#guard continuedOccupancyNotNewTenancy { programCompliesWith1954_09 := true, occupiesMotelOrHotel := true } = false
#guard entitledNoticeDays { isShelterProgramParticipant := true, programCompliesWith1954_09 := true } = 30
#guard entitledNoticeDays { isShelterProgramParticipant := true, programCompliesWith1954_09 := true, directThreatImmediateRemoval := true } = 0
#guard entitledNoticeDays { isShelterProgramParticipant := true, programCompliesWith1954_09 := true, participantSelfExited := true } = 0
#guard entitledNoticeDays { isShelterProgramParticipant := true } = 0
#guard entitledNoticeDays { programCompliesWith1954_09 := true } = 0
#guard entitledNoticeDays { isShelterProgramParticipant := true, programCompliesWith1954_09 := true, occupiesMotelOrHotel := true } = 30

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- complying participant in motel (P03 P04): continued occupancy in motel is not a new tenancy
#guard (continuedOccupancyNotNewTenancy { isShelterProgramParticipant := true, programCompliesWith1954_09 := true, occupiesMotelOrHotel := true } == true)

-- complying participant not in motel (P04): P04 speaks only of motel or hotel occupancy
#guard (continuedOccupancyNotNewTenancy { isShelterProgramParticipant := true, programCompliesWith1954_09 := true, occupiesMotelOrHotel := false } == false)

-- noncomplying program, motel (P03 P04): entitlement only for complying programs
#guard (continuedOccupancyNotNewTenancy { isShelterProgramParticipant := true, programCompliesWith1954_09 := false, occupiesMotelOrHotel := true } == false)

-- not a participant, motel (P03): only shelter program participants
#guard (continuedOccupancyNotNewTenancy { isShelterProgramParticipant := false, programCompliesWith1954_09 := true, occupiesMotelOrHotel := true } == false)

-- motel, direct threat irrelevant (P04 P08): notice exception doesn't affect P04
#guard (continuedOccupancyNotNewTenancy { isShelterProgramParticipant := true, programCompliesWith1954_09 := true, occupiesMotelOrHotel := true, directThreatImmediateRemoval := true } == true)

-- complying participant notice (P03 P08): thirty days' notice before termination
#guard (entitledNoticeDays { isShelterProgramParticipant := true, programCompliesWith1954_09 := true } == 30)

-- complying participant in motel notice (P03 P08): location doesn't matter for notice
#guard (entitledNoticeDays { isShelterProgramParticipant := true, programCompliesWith1954_09 := true, occupiesMotelOrHotel := true } == 30)

-- direct threat (P08): exception described in 1954.09
#guard (entitledNoticeDays { isShelterProgramParticipant := true, programCompliesWith1954_09 := true, directThreatImmediateRemoval := true } == 0)

-- self-exit (P08): exception described in 1954.09
#guard (entitledNoticeDays { isShelterProgramParticipant := true, programCompliesWith1954_09 := true, participantSelfExited := true } == 0)

-- direct threat and self-exit (P08): both exceptions
#guard (entitledNoticeDays { isShelterProgramParticipant := true, programCompliesWith1954_09 := true, directThreatImmediateRemoval := true, participantSelfExited := true } == 0)

-- noncomplying program notice (P02 P03): P08 right only for complying programs
#guard (entitledNoticeDays { isShelterProgramParticipant := true, programCompliesWith1954_09 := false } == 0)

-- not participant notice (P03): only shelter program participants
#guard (entitledNoticeDays { isShelterProgramParticipant := false, programCompliesWith1954_09 := true } == 0)

-- defaults (P03): no participant in complying program
#guard (entitledNoticeDays {} == 0)

end CaliforniaLaw.CIV.S1954_091
