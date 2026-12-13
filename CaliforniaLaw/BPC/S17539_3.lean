/-!
# Business and Professions Code § 17539.3

Status: **passed**

## The law

Stats. 2006, Ch. 538, Sec. 25 (SB 1852, 2005-06 session). In force from 2007-01-01.

**P01** (a) Sections 17539.1 and 17539.2 do not apply to a game conducted to promote the sale of an employer’s product or service by his or her employees, when those employees are the sole eligible participants.

**P02** (b) As used in Sections 17539.1 and 17539.2, “person” includes a firm, corporation, or association, but does not include any charitable trust, corporation, or other organization exempted from taxation under Section 23701d of the Revenue and Taxation Code or Section 501(c) of
the Internal Revenue Code.

**P03** (c) Nothing in Sections 17539 to 17539.2, inclusive, shall be construed to permit any contest or any series of contests or any act or omission in connection therewith that is prohibited by any other provision of law.

**P04** (d) Nothing in Section 17539.1 or 17539.2 shall be construed to hold any newspaper publisher or radio or television broadcaster liable for publishing or broadcasting any advertisement relating to a contest, unless that publisher or broadcaster is the person conducting or holding that contest.

**P05** (e) As used in Sections 17539 to 17539.2, inclusive, “contest” includes any game, contest, puzzle, scheme, or plan that holds out or offers to prospective participants the opportunity to receive or compete for gifts, prizes, or gratuities as determined by skill or any combination of chance
and skill and that is, or in whole or in part may be, conditioned upon the payment of consideration.

**P06** (f) Sections 17539 to 17539.2, inclusive, do not apply to the mailing or otherwise sending of an application for admission, or a notification or token evidencing the right of admission, to a contest, performance, sporting event, or tournament of skill, speed, power, or endurance between, or the operation of the contest, performance, sporting event, or tournament by, participants physically present at that contest, performance, sporting event, or tournament.
-/

/-!
## Choices made where the text is open

- Should sectionsApply also require that the scheme be a "contest" under (e)? I assumed it only applies the three exclusions (P01, P02, P06) and leaves the contest test to isContest.
- P02 defines "person" for the two sections. I treated a tax-exempt organization as outside the sections entirely. A person must confirm that this is the intent.
- P06: I assumed all three conditions (admission mailing or operation, a skill/speed/power/endurance event, participants physically present) must hold together.
- P01: I assumed both conditions (employer promotion by employees, and employees as sole eligible participants) must hold together.
- P04: I required that the person only publishes or broadcasts the advertisement and does not conduct the contest.
- P03 (no permission for contests prohibited by other law) is not modelled; no header fact covers it.
- Whether "of skill, speed, power, or endurance" in P06 qualifies only "tournament" or every listed event; so the result for an admission mailing to a non-skill performance with participants present is left out.
- Whether sectionsApply should be false when the scheme is not a contest at all (the function says it does not decide violation); left out.
- Whether a publisher who does more than publish the advertisement, but does not conduct the contest, is protected under P04.
- "Contest" is defined with "includes" (P05), so it is arguable whether a scheme missing an element could still be a contest; answers treat the (e) definition as the test, as the function describes.
-/

/-!
## Points a checker marked as unclear or missing

- P05 says 'contest' 'includes' the listed schemes. isContest treats the definition as exhaustive, so a pure-chance scheme is not a contest. Reading 'includes' as a definition is fair.
- P06 - it is unclear whether 'of skill, speed, power, or endurance' qualifies only 'tournament' or every listed event. The field eventIsSkillSpeedPowerEnduranceEvent is documented as covering the whole list, so either reading can be encoded.
- P04 - publisherNotLiable adds the condition 'onlyPublishesOrBroadcastsAd'. The text shields publishers only from liability 'for publishing or broadcasting' an ad, so limiting the shield to that conduct is a fair reading.
-/

namespace CaliforniaLaw.BPC.S17539_3

/-- Facts about one person and one game, contest or act, for Sections 17539 to 17539.2. -/
structure Case where
  /-- The scheme holds out or offers participants the opportunity to receive or compete for gifts, prizes, or gratuities (P05). -/
  offersPrizes : Bool := false
  /-- Winners are determined by skill or by a combination of chance and skill (false if by pure chance) (P05). -/
  determinedBySkillOrChanceAndSkill : Bool := false
  /-- The opportunity is, or in whole or in part may be, conditioned on payment of consideration (P05). -/
  conditionedOnConsideration : Bool := false
  /-- The game is conducted to promote the sale of an employer's product or service by its employees (P01). -/
  gamePromotesEmployersProductByEmployees : Bool := false
  /-- Employees are the sole eligible participants (P01). -/
  employeesAreSoleParticipants : Bool := false
  /-- The person is a charitable trust, corporation or other organization exempt from taxation under Revenue and Taxation Code 23701d or Internal Revenue Code 501(c) (P02). -/
  personIsTaxExemptOrganization : Bool := false
  /-- The act is mailing or otherwise sending an application for admission, or a notification or token evidencing right of admission, to an event, or operating the event (P06). -/
  actIsAdmissionMailingOrEventOperation : Bool := false
  /-- The event is a contest, performance, sporting event, or tournament of skill, speed, power, or endurance (P06). -/
  eventIsSkillSpeedPowerEnduranceEvent : Bool := false
  /-- The participants are physically present at the event (P06). -/
  participantsPhysicallyPresent : Bool := false
  /-- The person is a newspaper publisher or radio or television broadcaster (P04). -/
  isPublisherOrBroadcaster : Bool := false
  /-- The person's only involvement is publishing or broadcasting an advertisement relating to the contest (P04). -/
  onlyPublishesOrBroadcastsAd : Bool := false
  /-- The person is the one conducting or holding the contest (P04). -/
  personConductsContest : Bool := false
  deriving DecidableEq, Repr

/-- True if the scheme is a "contest" under subdivision (e) (P05). Does not cover any exemption. -/
-- P05: "'contest' includes any game, contest, puzzle, scheme, or plan that holds out or offers to
-- prospective participants the opportunity to receive or compete for gifts, prizes, or gratuities as
-- determined by skill or any combination of chance and skill and that is, or in whole or in part may
-- be, conditioned upon the payment of consideration."
def isContest (c : Case) : Bool :=
  c.offersPrizes && c.determinedBySkillOrChanceAndSkill && c.conditionedOnConsideration

/-- True if Sections 17539.1 and 17539.2 apply to this person and activity, after the exclusions in P01 (employee games), P02 (tax-exempt organizations) and P06 (admission mailings and events). Does not decide whether the contest is a violation, nor the publisher rule in P04, nor whether other law prohibits it (P03). -/
-- P01: "Sections 17539.1 and 17539.2 do not apply to a game conducted to promote the sale of an
-- employer's product or service by his or her employees, when those employees are the sole eligible
-- participants."
-- P02: "'person' includes a firm, corporation, or association, but does not include any charitable
-- trust, corporation, or other organization exempted from taxation ..."
-- P06: "Sections 17539 to 17539.2 ... do not apply to the mailing or otherwise sending of an
-- application for admission ... to a contest, performance, sporting event, or tournament of skill,
-- speed, power, or endurance between, or the operation of the contest ... by, participants
-- physically present at that contest ..."
-- Reading: all three conditions of the P06 exclusion must hold. This function does not itself
-- require the scheme to be a contest; it only applies the three exclusions (see the open points above).
def sectionsApply (c : Case) : Bool :=
  let employeeGame := c.gamePromotesEmployersProductByEmployees && c.employeesAreSoleParticipants
  let admissionExcluded := c.actIsAdmissionMailingOrEventOperation
    && c.eventIsSkillSpeedPowerEnduranceEvent && c.participantsPhysicallyPresent
  !employeeGame && !c.personIsTaxExemptOrganization && !admissionExcluded

/-- True if the person is protected from liability under Sections 17539.1 and 17539.2 as a publisher or broadcaster of a contest advertisement (P04). False if the protection does not apply. -/
-- P04: "Nothing in Section 17539.1 or 17539.2 shall be construed to hold any newspaper publisher or
-- radio or television broadcaster liable for publishing or broadcasting any advertisement relating to
-- a contest, unless that publisher or broadcaster is the person conducting or holding that contest."
def publisherNotLiable (c : Case) : Bool :=
  c.isPublisherOrBroadcaster && c.onlyPublishesOrBroadcastsAd && !c.personConductsContest

#guard isContest { offersPrizes := true, determinedBySkillOrChanceAndSkill := true, conditionedOnConsideration := true } = true
#guard isContest { offersPrizes := true, determinedBySkillOrChanceAndSkill := true, conditionedOnConsideration := false } = false
#guard isContest { offersPrizes := true, determinedBySkillOrChanceAndSkill := false, conditionedOnConsideration := true } = false
#guard isContest { offersPrizes := false, determinedBySkillOrChanceAndSkill := true, conditionedOnConsideration := true } = false
#guard sectionsApply {} = true
#guard sectionsApply { gamePromotesEmployersProductByEmployees := true, employeesAreSoleParticipants := true } = false
#guard sectionsApply { gamePromotesEmployersProductByEmployees := true, employeesAreSoleParticipants := false } = true
#guard sectionsApply { gamePromotesEmployersProductByEmployees := false, employeesAreSoleParticipants := true } = true
#guard sectionsApply { personIsTaxExemptOrganization := true } = false
#guard sectionsApply { actIsAdmissionMailingOrEventOperation := true, eventIsSkillSpeedPowerEnduranceEvent := true, participantsPhysicallyPresent := true } = false
#guard sectionsApply { actIsAdmissionMailingOrEventOperation := true, eventIsSkillSpeedPowerEnduranceEvent := true, participantsPhysicallyPresent := false } = true
#guard publisherNotLiable { isPublisherOrBroadcaster := true, onlyPublishesOrBroadcastsAd := true } = true
#guard publisherNotLiable { isPublisherOrBroadcaster := true, onlyPublishesOrBroadcastsAd := true, personConductsContest := true } = false
#guard publisherNotLiable { isPublisherOrBroadcaster := false, onlyPublishesOrBroadcastsAd := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- prize, skill, consideration (P05): all elements of the (e) definition
#guard (isContest {offersPrizes := true, determinedBySkillOrChanceAndSkill := true, conditionedOnConsideration := true} == true)

-- no prizes (P05): (e) requires opportunity for gifts, prizes or gratuities
#guard (isContest {offersPrizes := false, determinedBySkillOrChanceAndSkill := true, conditionedOnConsideration := true} == false)

-- pure chance (P05): (e) requires skill or chance and skill
#guard (isContest {offersPrizes := true, determinedBySkillOrChanceAndSkill := false, conditionedOnConsideration := true} == false)

-- no consideration (P05): (e) requires conditioning on consideration
#guard (isContest {offersPrizes := true, determinedBySkillOrChanceAndSkill := true, conditionedOnConsideration := false} == false)

-- no exclusion applies (P01 P02 P06): no employee game, not tax-exempt, not admission/event
#guard (sectionsApply {offersPrizes := true, determinedBySkillOrChanceAndSkill := true, conditionedOnConsideration := true} == true)

-- employee-only promotional game (P01): P01: sections do not apply
#guard (sectionsApply {offersPrizes := true, determinedBySkillOrChanceAndSkill := true, conditionedOnConsideration := true, gamePromotesEmployersProductByEmployees := true, employeesAreSoleParticipants := true} == false)

-- employee promotion but others may enter (P01): P01 requires employees to be sole eligible participants
#guard (sectionsApply {offersPrizes := true, determinedBySkillOrChanceAndSkill := true, conditionedOnConsideration := true, gamePromotesEmployersProductByEmployees := true, employeesAreSoleParticipants := false} == true)

-- employees only but not promoting employer's product (P01): P01 requires a game to promote the employer's product by employees
#guard (sectionsApply {offersPrizes := true, determinedBySkillOrChanceAndSkill := true, conditionedOnConsideration := true, gamePromotesEmployersProductByEmployees := false, employeesAreSoleParticipants := true} == true)

-- tax-exempt organization (P02): P02: person does not include tax-exempt organizations
#guard (sectionsApply {offersPrizes := true, determinedBySkillOrChanceAndSkill := true, conditionedOnConsideration := true, personIsTaxExemptOrganization := true} == false)

-- admission mailing for in-person skill event (P06): P06 excludes this
#guard (sectionsApply {offersPrizes := true, determinedBySkillOrChanceAndSkill := true, conditionedOnConsideration := true, actIsAdmissionMailingOrEventOperation := true, eventIsSkillSpeedPowerEnduranceEvent := true, participantsPhysicallyPresent := true} == false)

-- admission mailing but participants not present (P06): P06 requires participants physically present
#guard (sectionsApply {offersPrizes := true, determinedBySkillOrChanceAndSkill := true, conditionedOnConsideration := true, actIsAdmissionMailingOrEventOperation := true, eventIsSkillSpeedPowerEnduranceEvent := true, participantsPhysicallyPresent := false} == true)

-- in-person skill event but act is something else (P06): P06 only excludes admission mailings or event operation
#guard (sectionsApply {offersPrizes := true, determinedBySkillOrChanceAndSkill := true, conditionedOnConsideration := true, actIsAdmissionMailingOrEventOperation := false, eventIsSkillSpeedPowerEnduranceEvent := true, participantsPhysicallyPresent := true} == true)

-- tax-exempt and employee game together (P01 P02): either exclusion suffices
#guard (sectionsApply {offersPrizes := true, determinedBySkillOrChanceAndSkill := true, conditionedOnConsideration := true, personIsTaxExemptOrganization := true, gamePromotesEmployersProductByEmployees := true, employeesAreSoleParticipants := true} == false)

-- publisher only running an ad for another's contest (P04): P04 protects publishers and broadcasters of contest ads
#guard (publisherNotLiable {isPublisherOrBroadcaster := true, onlyPublishesOrBroadcastsAd := true, personConductsContest := false} == true)

-- publisher conducting its own contest (P04): P04: unless the publisher is the person conducting the contest
#guard (publisherNotLiable {isPublisherOrBroadcaster := true, onlyPublishesOrBroadcastsAd := true, personConductsContest := true} == false)

-- not a publisher or broadcaster (P04): P04 covers only newspaper publishers and radio/TV broadcasters
#guard (publisherNotLiable {isPublisherOrBroadcaster := false, onlyPublishesOrBroadcastsAd := true, personConductsContest := false} == false)

end CaliforniaLaw.BPC.S17539_3
