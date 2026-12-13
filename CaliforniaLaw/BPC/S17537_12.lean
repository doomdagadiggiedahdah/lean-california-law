/-!
# Business and Professions Code § 17537.12

Status: **passed**

## The law

Stats. 2009, Ch. 140, Sec. 20 (AB 1164, 2009-10 session). In force from 2010-01-01.

**P01** (a) This section shall be known and may be cited as the Truth in Music Advertising Act.

**P02** (b) As used in this section, the following terms have the following meanings unless the context clearly indicates otherwise:

**P03** (1) “Performing group” means a vocal or instrumental group seeking to use the name of another group that has previously
released a commercial sound recording under that name.

**P04** (2) “Person” means the performing group or its promoter, manager, or agent. “Person” does not include the performance venue or its owners, managers, or operators, unless the performance venue owns or produces the performing group, or knew or should have known that the performing group does not have a legal right to perform.

**P05** (3) “Recording group” means a vocal or instrumental group, at least one of whose members has previously released a commercial sound recording under that group’s name and in which the member or members have a legal right by virtue of use or operation under the group name without having abandoned the name or affiliation with the group.

**P06** (4) “Sound recording” means a work that results from the fixation on a material object of a series of musical,
spoken, or other sounds regardless of the nature of the material object, such as a disk, tape, or other phonorecord, in which the sounds are embodied.

**P07** (c) No person shall advertise or conduct a live musical performance or production through the use of a false, deceptive, or misleading affiliation, connection, or association between a performing group and a recording group unless any of the following apply:

**P08** (1) The performing group is the authorized registrant and owner of a federal service mark for the group registered in the United States Patent and Trademark Office.

**P09** (2) At least one member of the performing group was previously a member of the recording group and has a legal right by virtue of use or operation under the group name without having abandoned the name or affiliation of the group.

**P10** (3) The live musical performance or production is identified in all advertising and promotion as a salute or tribute, and the name of the vocal or instrumental group performing is not so closely related or similar to that used by the recording group that it would tend to confuse or mislead the public.

**P11** (4) The advertising does not relate to a live musical performance or production taking place in this state.

**P12** (5) The performance or production is expressly authorized by the recording group.

**P13** (d) (1) Any person who violates any of the provisions of this section shall be subject to a civil penalty not to exceed two thousand five hundred dollars ($2,500) per violation, as provided in subdivision (a) of Section 17206.

**P14** An action for a civil
penalty shall be brought by a public prosecutor as provided in subdivision (a) of Section 17206 and shall be enforceable as a civil judgment.

**P15** (2) Any person who violates any of the provisions of this section shall be subject to the equitable remedies described in Chapter 5 (commencing with Section 17200) of Part 2.

**P16** (3) Nothing in this section shall preclude prosecution of a violation of this section under any other provision of law.
-/

/-!
## Choices made where the text is open

- Exception (c)(3) needs both: the tribute label in all advertising AND a name not so close as to confuse. I read the "and" as requiring both.
- Exceptions (c)(1) to (c)(5) are read as "any one is enough" ("unless any of the following apply").
- The penalty "not to exceed $2,500 per violation" is given as the maximum, 250000 cents times the number of violations. A court may set less. What counts as one violation (each advertisement or each performance) is taken from numberOfViolations.
- Whether the exceptions apply per advertisement or to the whole conduct is not stated; the rules treat the Case as one situation.
- A venue is a "person" if it owns or produces the group OR knew or should have known of no legal right; either one is enough.
- The definition of "performing group" (a group seeking to use the name of another group) is taken as given by the case facts, not checked.
- A violation found but numberOfViolations is 0: whether the penalty is 0 or one violation is assumed.
- The "unless the context clearly indicates otherwise" qualifier on the definitions could change who counts as a "person" in unusual cases.
-/

/-!
## Points a checker marked as unclear or missing

- whether the 'performing group' definition in P03 (seeking to use another group's name, which previously released a recording under that name) is satisfied is not a separate input. It is assumed through misleadingAffiliation and isRecordingGroup.
- P13 sets a maximum ('not to exceed'). maxCivilPenaltyCents gives the cap of 250000 × violations, so a smaller penalty is within it.
- P11 exempts only 'advertising' that does not relate to a performance in California. The model has no field separating advertising from conducting a performance. It applies !performanceInCalifornia to both, so conducting a performance outside California is never a violation. Read literally, P11 does not exempt conduct.
-/

namespace CaliforniaLaw.BPC.S17537_12

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day 1-31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- What kind of actor is responsible for the advertising or performance (P04). -/
inductive Actor where
  /-- The performing group itself, or its promoter, manager or agent: a "person". -/
  | performerSide
  /-- The performance venue or its owners, managers, operators. -/
  | venueSide
  /-- Anyone else (ticketing site, media outlet, etc.): not a "person". -/
  | other
  deriving DecidableEq, Repr

/-- One advertisement/performance situation. -/
structure Case where
  /-- Date of the advertising or live performance in question. Act in force from 2010-01-01. -/
  conductDate : Date := {}
  /-- P04: who is acting. -/
  actor : Actor := Actor.other
  /-- P04: (venue only) the venue owns or produces the performing group. -/
  venueOwnsOrProducesGroup : Bool := false
  /-- P04: (venue only) the venue knew or should have known the performing group has no legal right to perform. -/
  venueKnewNoRightToPerform : Bool := false
  /-- P05: at least one member of the other group previously released a commercial sound recording under that group's name. -/
  memberReleasedCommercialRecording : Bool := false
  /-- P05: that member(s) still has a legal right to the name by use or operation, and has not abandoned the name or affiliation. If false, the other group is not a "recording group". -/
  memberKeepsLegalRightToName : Bool := false
  /-- P07: the advertising or performance gives a false, deceptive or misleading affiliation, connection or association between the performing group and the recording group. -/
  misleadingAffiliation : Bool := false
  /-- P08: performing group is the authorized registrant and owner of a federal service mark for the name at the USPTO. -/
  holdsFederalServiceMark : Bool := false
  /-- P09: at least one performing-group member was previously a member of the recording group. -/
  memberFormerlyInRecordingGroup : Bool := false
  /-- P09: that member has a legal right to the name by use or operation, without having abandoned the name or affiliation. -/
  formerMemberHasLegalRightToName : Bool := false
  /-- P10: the performance is identified in all advertising and promotion as a salute or tribute. -/
  identifiedAsTributeInAllAds : Bool := false
  /-- P10: the performing group's name is so close or similar to the recording group's that it would tend to confuse or mislead the public. -/
  nameTendsToConfuse : Bool := false
  /-- P11: the advertised performance takes place in California. -/
  performanceInCalifornia : Bool := true
  /-- P12: the performance is expressly authorized by the recording group. -/
  expresslyAuthorizedByRecordingGroup : Bool := false
  /-- P13: number of separate violations (each separate misleading advertisement or performance). -/
  numberOfViolations : Nat := 1
  deriving DecidableEq, Repr

/-- Helper: a is on or after b. -/
def dateGe (a b : Date) : Bool :=
  a.year > b.year || (a.year == b.year && (a.month > b.month || (a.month == b.month && a.day >= b.day)))

/- (b)(2) "'Person' means the performing group or its promoter, manager, or agent. 'Person' does not include the performance venue or its owners, managers, or operators,
   unless the performance venue owns or produces the performing group, or knew or should have known that the performing group does not have a legal right to perform." -/
def isPerson (c : Case) : Bool :=
  match c.actor with
  | Actor.performerSide => true
  | Actor.venueSide => c.venueOwnsOrProducesGroup || c.venueKnewNoRightToPerform
  | Actor.other => false

/- (b)(3) "Recording group" ... at least one of whose members has previously released a commercial sound recording under that group's name and in which the member or members have a legal right ..." -/
def isRecordingGroup (c : Case) : Bool :=
  c.memberReleasedCommercialRecording && c.memberKeepsLegalRightToName

/- (c)(1)-(5): any one exception defeats the violation. (3) needs both the tribute label AND a name that does not tend to confuse. -/
def anyExceptionApplies (c : Case) : Bool :=
  c.holdsFederalServiceMark
  || (c.memberFormerlyInRecordingGroup && c.formerMemberHasLegalRightToName)
  || (c.identifiedAsTributeInAllAds && !c.nameTendsToConfuse)
  || !c.performanceInCalifornia
  || c.expresslyAuthorizedByRecordingGroup

/-- True if a "person" violates subdivision (c): conduct on/after 2010-01-01, actor is a person, other group is a recording group, misleading affiliation, and none of the five exceptions applies. Does NOT cover remedies. -/
/- "(c) No person shall advertise or conduct a live musical performance or production through the use of a false, deceptive, or misleading affiliation, connection, or association
   between a performing group and a recording group unless any of the following apply: ..." -/
def isViolation (c : Case) : Bool :=
  dateGe c.conductDate { year := 2010, month := 1, day := 1 }
  && isPerson c && isRecordingGroup c && c.misleadingAffiliation && !anyExceptionApplies c

/-- Maximum civil penalty in cents under (d)(1): $2,500 (250000 cents) per violation, times the number of violations, 0 if no violation. Does NOT cover equitable remedies or other prosecution. -/
/- "(d)(1) Any person who violates any of the provisions of this section shall be subject to a civil penalty not to exceed two thousand five hundred dollars ($2,500) per violation" -/
def maxCivilPenaltyCents (c : Case) : Nat :=
  if isViolation c then 250000 * c.numberOfViolations else 0

/-- Test helper: a plain violation on 2010-01-01. -/
def baseViolation : Case :=
  { conductDate := { year := 2010, month := 1, day := 1 }, actor := Actor.performerSide,
    memberReleasedCommercialRecording := true, memberKeepsLegalRightToName := true,
    misleadingAffiliation := true }

#guard isViolation baseViolation = true
#guard isViolation { baseViolation with conductDate := { year := 2009, month := 12, day := 31 } } = false
#guard isViolation { baseViolation with actor := Actor.other } = false
#guard isViolation { baseViolation with actor := Actor.venueSide } = false
#guard isViolation { baseViolation with actor := Actor.venueSide, venueOwnsOrProducesGroup := true } = true
#guard isViolation { baseViolation with actor := Actor.venueSide, venueKnewNoRightToPerform := true } = true
#guard isViolation { baseViolation with memberKeepsLegalRightToName := false } = false
#guard isViolation { baseViolation with misleadingAffiliation := false } = false
#guard isViolation { baseViolation with holdsFederalServiceMark := true } = false
#guard isViolation { baseViolation with memberFormerlyInRecordingGroup := true } = true
#guard isViolation { baseViolation with memberFormerlyInRecordingGroup := true, formerMemberHasLegalRightToName := true } = false
#guard isViolation { baseViolation with identifiedAsTributeInAllAds := true, nameTendsToConfuse := true } = true
#guard isViolation { baseViolation with identifiedAsTributeInAllAds := true, nameTendsToConfuse := false } = false
#guard isViolation { baseViolation with performanceInCalifornia := false } = false
#guard isViolation { baseViolation with expresslyAuthorizedByRecordingGroup := true } = false
#guard maxCivilPenaltyCents { baseViolation with numberOfViolations := 3 } = 750000
#guard maxCivilPenaltyCents { baseViolation with numberOfViolations := 0 } = 0
#guard maxCivilPenaltyCents { baseViolation with misleadingAffiliation := false } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- performer misleads, no exception (P03 P04 P05 P07): person, recording group, misleading affiliation, no exception
#guard (isViolation {conductDate := {year := 2015, month := 6, day := 1}, actor := Actor.performerSide, memberReleasedCommercialRecording := true, memberKeepsLegalRightToName := true, misleadingAffiliation := true} == true)

-- day before act in force (P07): conduct before 2010-01-01
#guard (isViolation {conductDate := {year := 2009, month := 12, day := 31}, actor := Actor.performerSide, memberReleasedCommercialRecording := true, memberKeepsLegalRightToName := true, misleadingAffiliation := true} == false)

-- first day in force (P07): on/after 2010-01-01
#guard (isViolation {conductDate := {year := 2010, month := 1, day := 1}, actor := Actor.performerSide, memberReleasedCommercialRecording := true, memberKeepsLegalRightToName := true, misleadingAffiliation := true} == true)

-- venue alone not a person (P04): venue excluded from 'person'
#guard (isViolation {conductDate := {year := 2015, month := 6, day := 1}, actor := Actor.venueSide, memberReleasedCommercialRecording := true, memberKeepsLegalRightToName := true, misleadingAffiliation := true} == false)

-- venue owns or produces group (P04): venue that owns/produces group is a person
#guard (isViolation {conductDate := {year := 2015, month := 6, day := 1}, actor := Actor.venueSide, venueOwnsOrProducesGroup := true, memberReleasedCommercialRecording := true, memberKeepsLegalRightToName := true, misleadingAffiliation := true} == true)

-- venue knew no right to perform (P04): venue that knew or should have known is a person
#guard (isViolation {conductDate := {year := 2015, month := 6, day := 1}, actor := Actor.venueSide, venueKnewNoRightToPerform := true, memberReleasedCommercialRecording := true, memberKeepsLegalRightToName := true, misleadingAffiliation := true} == true)

-- other actor (P04): not a person
#guard (isViolation {conductDate := {year := 2015, month := 6, day := 1}, actor := Actor.other, memberReleasedCommercialRecording := true, memberKeepsLegalRightToName := true, misleadingAffiliation := true} == false)

-- other group member abandoned name (P05): not a recording group
#guard (isViolation {conductDate := {year := 2015, month := 6, day := 1}, actor := Actor.performerSide, memberReleasedCommercialRecording := true, memberKeepsLegalRightToName := false, misleadingAffiliation := true} == false)

-- no misleading affiliation (P07): prohibition needs misleading affiliation
#guard (isViolation {conductDate := {year := 2015, month := 6, day := 1}, actor := Actor.performerSide, memberReleasedCommercialRecording := true, memberKeepsLegalRightToName := true, misleadingAffiliation := false} == false)

-- federal service mark (P08): exception (1)
#guard (isViolation {conductDate := {year := 2015, month := 6, day := 1}, actor := Actor.performerSide, memberReleasedCommercialRecording := true, memberKeepsLegalRightToName := true, misleadingAffiliation := true, holdsFederalServiceMark := true} == false)

-- former member with legal right (P09): exception (2)
#guard (isViolation {conductDate := {year := 2015, month := 6, day := 1}, actor := Actor.performerSide, memberReleasedCommercialRecording := true, memberKeepsLegalRightToName := true, misleadingAffiliation := true, memberFormerlyInRecordingGroup := true, formerMemberHasLegalRightToName := true} == false)

-- former member without legal right (P09): exception (2) needs the legal right too
#guard (isViolation {conductDate := {year := 2015, month := 6, day := 1}, actor := Actor.performerSide, memberReleasedCommercialRecording := true, memberKeepsLegalRightToName := true, misleadingAffiliation := true, memberFormerlyInRecordingGroup := true, formerMemberHasLegalRightToName := false} == true)

-- tribute with non-confusing name (P10): exception (3)
#guard (isViolation {conductDate := {year := 2015, month := 6, day := 1}, actor := Actor.performerSide, memberReleasedCommercialRecording := true, memberKeepsLegalRightToName := true, misleadingAffiliation := true, identifiedAsTributeInAllAds := true, nameTendsToConfuse := false} == false)

-- tribute with confusing name (P10): exception (3) fails if name tends to confuse
#guard (isViolation {conductDate := {year := 2015, month := 6, day := 1}, actor := Actor.performerSide, memberReleasedCommercialRecording := true, memberKeepsLegalRightToName := true, misleadingAffiliation := true, identifiedAsTributeInAllAds := true, nameTendsToConfuse := true} == true)

-- performance outside California (P11): exception (4)
#guard (isViolation {conductDate := {year := 2015, month := 6, day := 1}, actor := Actor.performerSide, memberReleasedCommercialRecording := true, memberKeepsLegalRightToName := true, misleadingAffiliation := true, performanceInCalifornia := false} == false)

-- expressly authorized (P12): exception (5)
#guard (isViolation {conductDate := {year := 2015, month := 6, day := 1}, actor := Actor.performerSide, memberReleasedCommercialRecording := true, memberKeepsLegalRightToName := true, misleadingAffiliation := true, expresslyAuthorizedByRecordingGroup := true} == false)

-- penalty one violation (P13): $2,500 per violation
#guard (maxCivilPenaltyCents {conductDate := {year := 2015, month := 6, day := 1}, actor := Actor.performerSide, memberReleasedCommercialRecording := true, memberKeepsLegalRightToName := true, misleadingAffiliation := true, numberOfViolations := 1} == 250000)

-- penalty three violations (P13): 3 x 250000
#guard (maxCivilPenaltyCents {conductDate := {year := 2015, month := 6, day := 1}, actor := Actor.performerSide, memberReleasedCommercialRecording := true, memberKeepsLegalRightToName := true, misleadingAffiliation := true, numberOfViolations := 3} == 750000)

-- penalty with exception (P12 P13): no violation, no penalty
#guard (maxCivilPenaltyCents {conductDate := {year := 2015, month := 6, day := 1}, actor := Actor.performerSide, memberReleasedCommercialRecording := true, memberKeepsLegalRightToName := true, misleadingAffiliation := true, expresslyAuthorizedByRecordingGroup := true, numberOfViolations := 3} == 0)

-- penalty, venue owns group, two violations (P04 P13): 2 x 250000
#guard (maxCivilPenaltyCents {conductDate := {year := 2015, month := 6, day := 1}, actor := Actor.venueSide, venueOwnsOrProducesGroup := true, memberReleasedCommercialRecording := true, memberKeepsLegalRightToName := true, misleadingAffiliation := true, numberOfViolations := 2} == 500000)

end CaliforniaLaw.BPC.S17537_12
