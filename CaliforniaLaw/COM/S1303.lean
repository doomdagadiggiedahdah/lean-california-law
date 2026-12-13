/-!
# Commercial Code § 1303

Status: **passed**

## The law

Stats. 2006, Ch. 254, Sec. 23 (SB 1481, 2005-06 session). In force from 2007-01-01.

**P01** (a) A “course of performance” is a sequence of conduct between the parties to a particular transaction that exists if:

**P02** (1) the agreement of the parties with respect to the transaction involves repeated occasions for performance by a party; and

**P03** (2) the other party, with knowledge of the nature of the performance and opportunity for objection to it, accepts the performance or acquiesces in it without objection.

**P04** (b) A “course of dealing” is a sequence of conduct concerning previous transactions between the parties to a particular transaction that is fairly to be regarded as establishing a common basis of understanding for interpreting their expressions and other conduct.

**P05** (c) A “usage of trade” is any practice or method
of dealing having such regularity of observance in a place, vocation, or trade as to justify an expectation that it will be observed with respect to the transaction in question.

**P06** The existence and scope of such a usage must be proved as facts.

**P07** If it is established that such a usage is embodied in a trade code or similar record, the interpretation of the record is a question of law.

**P08** (d) A course of performance or course of dealing between the parties or usage of trade in the vocation or trade in which they are engaged or of which they are or should be aware is relevant in ascertaining the meaning of the parties’ agreement, may give particular meaning to specific terms of the agreement, and may supplement or qualify the terms of the agreement.

**P09** A usage of trade applicable in the place in which part of the performance under the agreement is to occur may be so utilized as to that part of the performance.

**P10** (e) Except as otherwise provided in subdivision (f),
the express terms of an agreement and any applicable course of performance, course of dealing, or usage of trade must be construed whenever reasonable as consistent with each other.

**P11** If such a construction is unreasonable:

**P12** (1) express terms prevail over course of performance, course of dealing, and usage of trade;

**P13** (2) course of performance prevails over course of dealing and usage of trade;

**P14** (3) course of dealing prevails over usage of trade.

**P15** (f) Subject to Section 2209, a course of performance is relevant to show a waiver or modification of any term inconsistent with the course of performance.

**P16** (g) Evidence of a relevant usage of trade offered by one party is not admissible unless that party has given the other party notice that the court finds sufficient to prevent unfair surprise to the other party.
-/

/-!
## Choices made where the text is open

- (e) begins "Except as otherwise provided in subdivision (f)", but (f) is about waiver or modification and does not obviously conflict with (e). I did not model any exception. Who decides how (f) overrides the priority order?
- Whether construing sources as consistent is "reasonable" is a court question. It is taken as a given fact (consistentConstructionReasonable).
- If several sources exist and a lower-ranked one is the only one in conflict, I still return the highest-ranked existing source. Is that right?
- P16 "notice that the court finds sufficient": I require both notice given and a court finding of sufficiency. If no usage evidence is offered, the function returns false.
- (f) is "Subject to Section 2209". That section is outside this file, so waiver and modification are not modelled.
- The list of facts has no facts for a course of dealing or a usage of trade existing as defined in (b) and (c). hasCourseDealing and hasUsage are taken as given.
- Only one applicable source and consistent construction deemed unreasonable: nothing to conflict with, so whether the result is that source or `none` is not settled by the words.
- Usage evidence not offered at all: whether "admissible" is true or false is not addressed.
- Court finds notice sufficient while no notice was given: contradictory facts.
-/

/-!
## Points a checker marked as unclear or missing

- P10 is 'Except as otherwise provided in subdivision (f)', and P15 lets a course of performance show waiver or modification of an inconsistent term. There is no fact for waiver or modification, so prevailingSource returns expressTerms even where the course of performance shows the express term was waived or modified.
- P04, P05-P07, P08-P09 (whether a course of dealing or usage of trade exists, the fact-versus-law questions, and place-specific usage limited to part of the performance) are not modelled; the has* flags are taken as given.
-/

namespace CaliforniaLaw.COM.S1303

/-- A source of meaning for an agreement (P12-P14). -/
inductive Source where
  | expressTerms
  | courseOfPerformance
  | courseOfDealing
  | usageOfTrade
  deriving DecidableEq, Repr

/-- Facts about a transaction (COM 1303). -/
structure Case where
  /-- P02: the agreement involves repeated occasions for performance by a party. -/
  repeatedPerformance : Bool := false
  /-- P03: the other party knew the nature of the performance. -/
  otherPartyKnewNature : Bool := false
  /-- P03: the other party had opportunity to object. -/
  hadOpportunityToObject : Bool := false
  /-- P03: the other party accepted or acquiesced in the performance without objection. -/
  acceptedWithoutObjection : Bool := false
  /-- P16: a party offers evidence of a usage of trade. -/
  usageEvidenceOffered : Bool := false
  /-- P16: that party gave the other party notice of the usage. -/
  noticeGiven : Bool := false
  /-- P16: the court finds the notice sufficient to prevent unfair surprise. -/
  courtFindsNoticeSufficient : Bool := false
  /-- P10: an express term exists on the point. -/
  hasExpressTerm : Bool := false
  /-- P10: an applicable course of performance exists. -/
  hasCoursePerformance : Bool := false
  /-- P10: an applicable course of dealing exists. -/
  hasCourseDealing : Bool := false
  /-- P10: an applicable usage of trade exists. -/
  hasUsage : Bool := false
  /-- P10-P11: it is reasonable to construe all applicable sources as consistent (court question). -/
  consistentConstructionReasonable : Bool := true
  deriving DecidableEq, Repr

/-- True if a course of performance exists under (a) (P01-P03). Not about its effect. -/
/- P01-P03: "A 'course of performance' is a sequence of conduct between the parties to a particular
   transaction that exists if: (1) the agreement of the parties with respect to the transaction
   involves repeated occasions for performance by a party; and (2) the other party, with knowledge
   of the nature of the performance and opportunity for objection to it, accepts the performance or
   acquiesces in it without objection." All conditions are joined by "and". -/
def courseOfPerformanceExists (c : Case) : Bool :=
  c.repeatedPerformance && c.otherPartyKnewNature && c.hadOpportunityToObject && c.acceptedWithoutObjection

/-- True if evidence of a usage of trade offered by a party is admissible under (g) (P16). -/
/- P16: "Evidence of a relevant usage of trade offered by one party is not admissible unless that party
   has given the other party notice that the court finds sufficient to prevent unfair surprise".
   Read: notice given AND the court finds it sufficient. If no evidence is offered, false. -/
def usageEvidenceAdmissible (c : Case) : Bool :=
  c.usageEvidenceOffered && c.noticeGiven && c.courtFindsNoticeSufficient

/-- Which source prevails under (e) (P10-P14) when construing consistently is unreasonable.
`none` means no priority needed (consistent construction is reasonable) or no applicable source.
Does NOT cover waiver or modification under (f). -/
/- P10-P11: sources "must be construed whenever reasonable as consistent with each other. If such a
   construction is unreasonable:"
   P12: "express terms prevail over course of performance, course of dealing, and usage of trade;"
   P13: "course of performance prevails over course of dealing and usage of trade;"
   P14: "course of dealing prevails over usage of trade."
   So the highest-ranked source that exists prevails. The "Except as ... subdivision (f)" is not modelled. -/
def prevailingSource (c : Case) : Option Source :=
  if c.consistentConstructionReasonable then none
  else if c.hasExpressTerm then some Source.expressTerms
  else if c.hasCoursePerformance then some Source.courseOfPerformance
  else if c.hasCourseDealing then some Source.courseOfDealing
  else if c.hasUsage then some Source.usageOfTrade
  else none

#guard courseOfPerformanceExists {} == false
#guard courseOfPerformanceExists { repeatedPerformance := true, otherPartyKnewNature := true, hadOpportunityToObject := true, acceptedWithoutObjection := true } == true
#guard courseOfPerformanceExists { repeatedPerformance := true, otherPartyKnewNature := true, hadOpportunityToObject := true } == false
#guard courseOfPerformanceExists { otherPartyKnewNature := true, hadOpportunityToObject := true, acceptedWithoutObjection := true } == false
#guard usageEvidenceAdmissible { usageEvidenceOffered := true, noticeGiven := true, courtFindsNoticeSufficient := true } == true
#guard usageEvidenceAdmissible { usageEvidenceOffered := true, noticeGiven := true } == false
#guard usageEvidenceAdmissible { usageEvidenceOffered := true, courtFindsNoticeSufficient := true } == false
#guard prevailingSource { hasExpressTerm := true, hasUsage := true } == none
#guard prevailingSource { consistentConstructionReasonable := false, hasExpressTerm := true, hasUsage := true } == some Source.expressTerms
#guard prevailingSource { consistentConstructionReasonable := false, hasCoursePerformance := true, hasCourseDealing := true } == some Source.courseOfPerformance
#guard prevailingSource { consistentConstructionReasonable := false, hasCourseDealing := true, hasUsage := true } == some Source.courseOfDealing
#guard prevailingSource { consistentConstructionReasonable := false, hasUsage := true } == some Source.usageOfTrade
#guard prevailingSource { consistentConstructionReasonable := false } == none

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- course of performance exists (P01 P02 P03): all elements
#guard (courseOfPerformanceExists {repeatedPerformance := true, otherPartyKnewNature := true, hadOpportunityToObject := true, acceptedWithoutObjection := true} == true)

-- single performance (P02): needs repeated occasions
#guard (courseOfPerformanceExists {repeatedPerformance := false, otherPartyKnewNature := true, hadOpportunityToObject := true, acceptedWithoutObjection := true} == false)

-- no knowledge (P03): needs knowledge
#guard (courseOfPerformanceExists {repeatedPerformance := true, otherPartyKnewNature := false, hadOpportunityToObject := true, acceptedWithoutObjection := true} == false)

-- no opportunity to object (P03): needs opportunity
#guard (courseOfPerformanceExists {repeatedPerformance := true, otherPartyKnewNature := true, hadOpportunityToObject := false, acceptedWithoutObjection := true} == false)

-- objected (P03): must accept without objection
#guard (courseOfPerformanceExists {repeatedPerformance := true, otherPartyKnewNature := true, hadOpportunityToObject := true, acceptedWithoutObjection := false} == false)

-- usage admissible with sufficient notice (P16): sufficient notice
#guard (usageEvidenceAdmissible {usageEvidenceOffered := true, noticeGiven := true, courtFindsNoticeSufficient := true} == true)

-- usage notice insufficient (P16): court must find sufficient
#guard (usageEvidenceAdmissible {usageEvidenceOffered := true, noticeGiven := true, courtFindsNoticeSufficient := false} == false)

-- usage no notice (P16): no notice
#guard (usageEvidenceAdmissible {usageEvidenceOffered := true, noticeGiven := false, courtFindsNoticeSufficient := false} == false)

-- consistent construction reasonable (P10): construe consistently
#guard (prevailingSource {hasExpressTerm := true, hasCoursePerformance := true, hasCourseDealing := true, hasUsage := true, consistentConstructionReasonable := true} == (none : Option Source))

-- express over all (P11 P12): express terms prevail
#guard (prevailingSource {hasExpressTerm := true, hasCoursePerformance := true, hasCourseDealing := true, hasUsage := true, consistentConstructionReasonable := false} == some Source.expressTerms)

-- express over usage (P12): express terms prevail
#guard (prevailingSource {hasExpressTerm := true, hasUsage := true, consistentConstructionReasonable := false} == some Source.expressTerms)

-- express over performance (P12): express terms prevail
#guard (prevailingSource {hasExpressTerm := true, hasCoursePerformance := true, consistentConstructionReasonable := false} == some Source.expressTerms)

-- performance over dealing and usage (P13): performance prevails
#guard (prevailingSource {hasCoursePerformance := true, hasCourseDealing := true, hasUsage := true, consistentConstructionReasonable := false} == some Source.courseOfPerformance)

-- performance over usage (P13): performance prevails
#guard (prevailingSource {hasCoursePerformance := true, hasUsage := true, consistentConstructionReasonable := false} == some Source.courseOfPerformance)

-- dealing over usage (P14): dealing prevails
#guard (prevailingSource {hasCourseDealing := true, hasUsage := true, consistentConstructionReasonable := false} == some Source.courseOfDealing)

-- no sources (P10): no applicable source
#guard (prevailingSource {consistentConstructionReasonable := false} == (none : Option Source))

-- dealing over usage but reasonable (P10): construe consistently
#guard (prevailingSource {hasCourseDealing := true, hasUsage := true, consistentConstructionReasonable := true} == (none : Option Source))

end CaliforniaLaw.COM.S1303
