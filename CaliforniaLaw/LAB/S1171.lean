/-!
# Labor Code § 1171

Status: **passed**

## The law

Stats. 2000, Ch. 365, Sec. 3 (SB 945, 1999-00 session). In force from 2001-01-01.

**P01** The provisions of this chapter shall apply to and include men, women and minors employed in any occupation, trade, or industry, whether compensation is measured by time, piece, or otherwise, but shall not include any individual employed as an outside salesman or any individual participating in a national service program carried out using assistance provided under Section 12571 of Title 42 of the United States Code.

**P02** Any individual participating in a national service program pursuant to Section 12571 of Title 42 of the United States Code shall be informed by the nonprofit, educational institution or other entity using his or her service, prior to the commencement of service of the requirement, if any, to work hours in excess of eight hours per day, or 40 hours per week, or both, and shall have the opportunity to opt out of that national service program at that time.

**P03** Individuals participating in a national service program pursuant to Section 12571 of Title 42 of the United States Code shall not be discriminated against or be denied continued participation in the program for refusing to work overtime for a legitimate reason.
-/

/-!
## Choices made where the text is open

- "Legitimate reason" (P03) is not defined; I used the header's yes/no fact `refusalLegitimate`. A court or person must decide what counts.
- "Outside salesman" (P01) is not defined; I used the header's yes/no fact `outsideSalesman`.
- P02 requires both notice and an opt-out opportunity; I treated a missing either one as a breach. Please confirm that reading.
- P01 excludes national service participants from the chapter, yet P02 and P03 still apply to them. I treated these as independent rules.
- P02 and P03 apply to participants "pursuant to" Section 12571, while P01 says "using assistance provided under" it. I treated both as the same header fact `nationalServiceParticipant`.
- P03 does not say how much "because of" the refusal must be shown; I rely on the header facts `discriminatedAgainst` and `deniedContinuedParticipation` already being causally tied to the refusal.
- Header gap: P02 says the duty falls on the entity using the service, and no field says whether the participant actually ended up opting out or starting service. I judged this unnecessary, so I changed nothing.
- P02, program with no overtime requirement and no opt-out offered: "shall have the opportunity to opt out ... at that time" can be read as a separate duty owed to every participant, or as tied to the overtime notice ("the requirement, if any"). Left out.
- P03, refusal marked legitimate but `refusedOvertime` false: the fields contradict each other, so no answer is forced. Left out.
-/

/-!
## Points a checker marked as unclear or missing

- P02 says a participant 'shall be informed ... of the requirement, if any, ... and shall have the opportunity to opt out ... at that time.' Read literally, the opt-out clause is not tied to there being an overtime requirement, so a participant whose program has no overtime requirement and who is offered no opt-out might count as a breach. The code makes the whole P02 duty depend on requiresOvertime, so noticeDutyBreached {nationalServiceParticipant := true, requiresOvertime := false} == false. That is a fair reading: 'at that time' points back to the moment of informing, and if there is no requirement there is nothing to inform about. So this is not a counterexample.
- 'informed ... of the requirement, if any' could also mean the entity must tell the participant when there is NO overtime requirement. The code puts no duty on the entity in that case. This is a fair reading of 'if any'.
- P01 excludes participants in a program 'carried out using assistance provided under' 42 U.S.C. 12571, while P02 and P03 say 'pursuant to Section 12571'. The code uses one flag, nationalServiceParticipant, for both. The two phrases most likely mean the same group, but the wording is different.
- requiresOvertime is a single yes/no fact. The section does not say what happens when an overtime requirement only starts after service has begun. The code cannot tell that case apart from a requirement that existed from the start, and P02 only talks about notice before service starts.
-/

namespace CaliforniaLaw.LAB.S1171

/-- One individual and the entity using their work or service (LAB 1171, P01-P03). -/
structure Case where
  /-- P01: the individual is employed in any occupation, trade, or industry
      (any pay basis: time, piece, or otherwise; any sex or age). -/
  employed : Bool := false
  /-- P01: the individual is an "outside salesman". The section does not define the
      term; this is one yes/no answer taken from whatever definition applies. -/
  outsideSalesman : Bool := false
  /-- P01, P02, P03: the individual participates in a national service program carried
      out using assistance provided under 42 U.S.C. Section 12571. -/
  nationalServiceParticipant : Bool := false
  /-- P02: the program requires work in excess of eight hours per day, or in excess of
      40 hours per week, or both. False if it has no such requirement. -/
  requiresOvertime : Bool := false
  /-- P02: the nonprofit, educational institution or other entity using the
      individual's service informed them of the overtime requirement
      before service commenced. -/
  informedBeforeStart : Bool := false
  /-- P02: at that time (before service commenced) the individual was given the
      opportunity to opt out of the program. -/
  optOutOffered : Bool := false
  /-- P03: the individual refused to work overtime. -/
  refusedOvertime : Bool := false
  /-- P03: the refusal was for a legitimate reason. The section does not define
      "legitimate"; this is one yes/no answer decided elsewhere (e.g. by a court). -/
  refusalLegitimate : Bool := false
  /-- P03: the individual was discriminated against because of the refusal. -/
  discriminatedAgainst : Bool := false
  /-- P03: the individual was denied continued participation in the program
      because of the refusal. -/
  deniedContinuedParticipation : Bool := false
  deriving DecidableEq, Repr

/-- Whether the provisions of this chapter apply to and include the individual (P01).
    True = covered, false = excluded or not employed. Does NOT cover whether any
    particular provision (overtime pay, etc.) of the chapter was complied with. -/
-- P01: "The provisions of this chapter shall apply to and include men, women and minors
-- employed in any occupation, trade, or industry, whether compensation is measured by
-- time, piece, or otherwise, but shall not include any individual employed as an outside
-- salesman or any individual participating in a national service program carried out
-- using assistance provided under Section 12571 of Title 42 of the United States Code."
-- Covered iff employed, and neither an outside salesman nor a national service participant.
def chapterApplies (c : Case) : Bool :=
  c.employed && !c.outsideSalesman && !c.nationalServiceParticipant

/-- Whether the entity broke the P02 duty: a national service participant with an
    overtime requirement must be informed before service starts and be given the
    opportunity to opt out then. True = the duty was breached. False = no breach or
    no duty. Does NOT cover any penalty or remedy. -/
-- P02: "Any individual participating in a national service program ... shall be informed
-- by the nonprofit, educational institution or other entity using his or her service,
-- prior to the commencement of service of the requirement, if any, to work hours in excess
-- of eight hours per day, or 40 hours per week, or both, and shall have the opportunity to
-- opt out of that national service program at that time."
-- Duty exists only if there is an overtime requirement. Both "informed" AND "opt-out
-- opportunity" are needed, so a breach is a failure of either one.
def noticeDutyBreached (c : Case) : Bool :=
  c.nationalServiceParticipant && c.requiresOvertime &&
    !(c.informedBeforeStart && c.optOutOffered)

/-- Whether the P03 ban was violated: a national service participant was
    discriminated against or denied continued participation for refusing overtime for
    a legitimate reason. True = violated. Does NOT cover any penalty or remedy. -/
-- P03: "Individuals participating in a national service program ... shall not be
-- discriminated against or be denied continued participation in the program for refusing
-- to work overtime for a legitimate reason."
-- Violated if participant refused for a legitimate reason and suffered either harm.
-- "Legitimate" is taken as the given yes/no fact refusalLegitimate.
def discriminationProhibitedViolated (c : Case) : Bool :=
  c.nationalServiceParticipant && c.refusedOvertime && c.refusalLegitimate &&
    (c.discriminatedAgainst || c.deniedContinuedParticipation)

-- Tests
#guard chapterApplies { employed := true } == true
#guard chapterApplies { employed := false } == false
#guard chapterApplies { employed := true, outsideSalesman := true } == false
#guard chapterApplies { employed := true, nationalServiceParticipant := true } == false
#guard noticeDutyBreached { nationalServiceParticipant := true, requiresOvertime := true } == true
#guard noticeDutyBreached { nationalServiceParticipant := true, requiresOvertime := true, informedBeforeStart := true } == true
#guard noticeDutyBreached { nationalServiceParticipant := true, requiresOvertime := true, informedBeforeStart := true, optOutOffered := true } == false
#guard noticeDutyBreached { nationalServiceParticipant := true, requiresOvertime := false } == false
#guard noticeDutyBreached { requiresOvertime := true } == false
#guard discriminationProhibitedViolated { nationalServiceParticipant := true, refusedOvertime := true, refusalLegitimate := true, discriminatedAgainst := true } == true
#guard discriminationProhibitedViolated { nationalServiceParticipant := true, refusedOvertime := true, refusalLegitimate := true, deniedContinuedParticipation := true } == true
#guard discriminationProhibitedViolated { nationalServiceParticipant := true, refusedOvertime := true, refusalLegitimate := false, discriminatedAgainst := true } == false
#guard discriminationProhibitedViolated { nationalServiceParticipant := true, refusedOvertime := true, refusalLegitimate := true } == false
#guard discriminationProhibitedViolated { refusedOvertime := true, refusalLegitimate := true, discriminatedAgainst := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- plain employee covered (P01): employed in any occupation, not salesman or participant
#guard (chapterApplies {employed := true} == true)

-- not employed (P01): chapter applies to those employed
#guard (chapterApplies {} == false)

-- outside salesman excluded (P01): shall not include any individual employed as an outside salesman
#guard (chapterApplies {employed := true, outsideSalesman := true} == false)

-- national service participant excluded (P01): shall not include any individual participating in a national service program
#guard (chapterApplies {employed := true, nationalServiceParticipant := true} == false)

-- salesman and participant excluded (P01): both exclusions apply
#guard (chapterApplies {employed := true, outsideSalesman := true, nationalServiceParticipant := true} == false)

-- overtime program, not informed, no opt-out (P02): shall be informed and have opportunity to opt out
#guard (noticeDutyBreached {nationalServiceParticipant := true, requiresOvertime := true} == true)

-- overtime program, informed and opt-out given (P02): both requirements met
#guard (noticeDutyBreached {nationalServiceParticipant := true, requiresOvertime := true, informedBeforeStart := true, optOutOffered := true} == false)

-- informed but no opt-out (P02): shall have the opportunity to opt out at that time
#guard (noticeDutyBreached {nationalServiceParticipant := true, requiresOvertime := true, informedBeforeStart := true} == true)

-- opt-out but not informed (P02): shall be informed prior to commencement of service
#guard (noticeDutyBreached {nationalServiceParticipant := true, requiresOvertime := true, optOutOffered := true} == true)

-- not a participant (P02): duty runs only to national service participants
#guard (noticeDutyBreached {employed := true, requiresOvertime := true} == false)

-- no overtime requirement, everything done (P02): nothing required was omitted
#guard (noticeDutyBreached {nationalServiceParticipant := true, informedBeforeStart := true, optOutOffered := true} == false)

-- participant also employed, not informed (P01 P02): P02 applies to any participating individual even though P01 excludes them from the chapter
#guard (noticeDutyBreached {employed := true, nationalServiceParticipant := true, requiresOvertime := true} == true)

-- discriminated for legitimate refusal (P03): shall not be discriminated against for refusing overtime for a legitimate reason
#guard (discriminationProhibitedViolated {nationalServiceParticipant := true, refusedOvertime := true, refusalLegitimate := true, discriminatedAgainst := true} == true)

-- denied participation for legitimate refusal (P03): shall not be denied continued participation
#guard (discriminationProhibitedViolated {nationalServiceParticipant := true, refusedOvertime := true, refusalLegitimate := true, deniedContinuedParticipation := true} == true)

-- both harms for legitimate refusal (P03): either harm suffices
#guard (discriminationProhibitedViolated {nationalServiceParticipant := true, refusedOvertime := true, refusalLegitimate := true, discriminatedAgainst := true, deniedContinuedParticipation := true} == true)

-- legitimate refusal, no harm (P03): no discrimination or denial occurred
#guard (discriminationProhibitedViolated {nationalServiceParticipant := true, refusedOvertime := true, refusalLegitimate := true} == false)

-- refusal not legitimate (P03): ban protects only refusals for a legitimate reason
#guard (discriminationProhibitedViolated {nationalServiceParticipant := true, refusedOvertime := true, discriminatedAgainst := true, deniedContinuedParticipation := true} == false)

-- no refusal (P03): ban is about harm for refusing overtime
#guard (discriminationProhibitedViolated {nationalServiceParticipant := true, discriminatedAgainst := true} == false)

-- not a participant, legitimate refusal, discriminated (P03): P03 protects national service participants only
#guard (discriminationProhibitedViolated {employed := true, refusedOvertime := true, refusalLegitimate := true, discriminatedAgainst := true} == false)

end CaliforniaLaw.LAB.S1171
