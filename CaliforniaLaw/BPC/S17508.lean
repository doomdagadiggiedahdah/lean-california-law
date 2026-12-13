/-!
# Business and Professions Code § 17508

Status: **passed**

## The law

Stats. 2016, Ch. 38, Sec. 1 (SB 1130, 2015-16 session). In force from 2017-01-01.

**P01** (a) It shall be unlawful for any person doing business in California and advertising to consumers in California to make any false or misleading advertising claim, including claims that (1) purport to be based on factual, objective, or clinical evidence, (2) compare the product’s effectiveness or safety to that of other brands or products, or (3) purport to be based on any fact.

**P02** (b) Upon written request of the Director of Consumer Affairs, the Attorney General, or any city attorney, county counsel, or district attorney, any person doing business in California and in whose behalf advertising claims are made to consumers in California, including claims that (1) purport to be based on factual, objective, or clinical evidence, (2) compare the product’s effectiveness or safety to that of other brands or products, or (3) purport to be based on any fact, shall provide to the department or official making the request evidence of the facts on which the advertising claims are based.

**P03** The request shall be made within one year of the last day on which the advertising claims were made.

**P04** Any city attorney, county counsel, or district attorney who makes a request pursuant to this subdivision shall give prior notice of the request to the Attorney General.

**P05** (c) The Director of Consumer Affairs, Attorney General, or any city attorney, county counsel, or district attorney may, upon failure of an advertiser to respond by adequately substantiating the claim within a reasonable time, or if the Director of Consumer Affairs, Attorney General, city attorney, county counsel, or district attorney shall have reason to believe that the advertising claim is false or misleading, do either or both of the following:

**P06** (1) Seek an immediate termination or modification of the claim by the person in accordance with Section 17535.

**P07** (2) Disseminate information, taking due care to protect legitimate trade secrets, concerning the veracity of the claims or why the claims are misleading to the consumers of this state.

**P08** (d) The relief
provided for in subdivision (c) is in addition to any other relief that may be sought for a violation of this chapter.

**P09** Section 17534 shall not apply to violations of this section.

**P10** (e) Nothing in this section shall be construed to hold any newspaper publisher or radio or television broadcaster liable for publishing or broadcasting any advertising claims referred to in subdivision (a), unless the publisher or broadcaster is the person making the claims.

**P11** (f) The plaintiff shall have the burden of proof in establishing any violation of this section.

**P12** (g) If an advertisement is in violation of subdivision (a) and Section 17500, the court shall not impose a separate civil penalty pursuant to Section 17536 for the violation of subdivision (a) and the violation of Section 17500 but shall impose a civil penalty for the
violation of either subdivision (a) or Section 17500.
-/

/-!
## Choices made where the text is open

- P03: "within one year" is read as 365 days, inclusive. Leap years and counting from the last claim day are not settled.
- P10: the publisher exemption is applied only to unlawfulness (P01), not to the duty to give evidence (P02), because P10 refers only to subdivision (a) claims.
- P04: the prior-notice rule is read as a condition on the local requester's request being binding. The text may only set a duty on the requester without affecting the advertiser's duty.
- P02: the advertiser is read as one that does business in California and has claims made to California consumers. The header uses the same two fields for both subdivisions.
- P12: the count is 1 whenever there is a violation; which of the two violations is penalised is left to the court.
- Request made exactly 365 or 366 days after the last claim day: "within one year" depends on leap years and on counting.
- Advertisement not unlawful under (a) but violating Section 17500: P12 does not say what count applies.
-/

/-!
## Points a checker marked as unclear or missing

- The code makes the local official's prior notice to the AG (P04) a condition of the advertiser's duty to provide evidence. The text states it as a duty of the official. Treating a non-compliant request as ineffective is a fair reading.
- P03 'within one year' is counted in days with a fixed 365-day limit. Over a span that includes Feb 29, a request on day 366 is still within one year, but the facts (days only) cannot express this, and the code returns false.
- No field records whether the request was written (P02). Any listed requester is treated as a written request.
- The P05-P07 enforcement triggers and remedies, P09 and P11 are not modeled.
-/

namespace CaliforniaLaw.BPC.S17508

/-- Who is making a written request (P02, P04). -/
inductive Requester where
  /-- No request made. -/
  | none
  /-- Director of Consumer Affairs or the Attorney General. -/
  | directorOrAttorneyGeneral
  /-- City attorney, county counsel, or district attorney. -/
  | localLawyer
  /-- Someone else. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about one advertiser and one advertisement. -/
structure Case where
  /-- The person does business in California (P01, P02). -/
  doingBusinessInCA : Bool := false
  /-- The person advertises to consumers in California, or advertising claims are made to California consumers on their behalf (P01, P02). -/
  advertisingToCAConsumers : Bool := false
  /-- The claim is false or misleading, including claims purporting to be based on fact or evidence or comparing brands (P01). One yes/no field decided by the court; plaintiff bears the burden (P11). -/
  claimFalseOrMisleading : Bool := false
  /-- The person is a newspaper publisher or radio or television broadcaster (P10). -/
  isPublisherOrBroadcaster : Bool := false
  /-- That publisher or broadcaster is itself the person making the claims (P10). -/
  publisherMadeTheClaims : Bool := false
  /-- Who made the written request for evidence (P02). -/
  requester : Requester := Requester.none
  /-- Days from the last day the advertising claims were made until the written request (P03). -/
  daysFromLastClaimToRequest : Nat := 0
  /-- A local requester gave prior notice of the request to the Attorney General (P04). -/
  priorNoticeToAG : Bool := false
  /-- The advertisement also violates Section 17500 (P12). -/
  alsoViolatesSection17500 : Bool := false
  deriving DecidableEq, Repr

/-- Whether making the claim is unlawful under subdivision (a) (P01, P10). Does NOT cover whether a plaintiff can prove it. -/
-- P01: "It shall be unlawful for any person doing business in California and advertising to consumers
-- in California to make any false or misleading advertising claim".
-- P10: "Nothing in this section shall be construed to hold any newspaper publisher or radio or
-- television broadcaster liable ... unless the publisher or broadcaster is the person making the claims."
def isUnlawful (c : Case) : Bool :=
  c.doingBusinessInCA && c.advertisingToCAConsumers && c.claimFalseOrMisleading
    && !(c.isPublisherOrBroadcaster && !c.publisherMadeTheClaims)

/-- Whether the person must provide evidence of the facts behind the claims (P02-P04): requester must be a listed official, request within one year of last claim day, and a local requester must have given prior notice to the Attorney General. -/
-- P02: "Upon written request of the Director of Consumer Affairs, the Attorney General, or any city
-- attorney, county counsel, or district attorney ... shall provide ... evidence".
-- P03: "The request shall be made within one year of the last day on which the advertising claims were made."
-- P04: local lawyers "shall give prior notice of the request to the Attorney General."
-- One year is taken as 365 days, inclusive.
def mustProvideEvidence (c : Case) : Bool :=
  c.doingBusinessInCA && c.advertisingToCAConsumers
    && decide (c.daysFromLastClaimToRequest ≤ 365)
    && (match c.requester with
        | Requester.directorOrAttorneyGeneral => true
        | Requester.localLawyer => c.priorNoticeToAG
        | _ => false)

/-- Number of separate civil penalties under Section 17536 the court may impose for the advertisement: 1 if there is a violation (even if also a violation of Section 17500), 0 if unlawful is false (P12). -/
-- P12: "the court shall not impose a separate civil penalty ... for the violation of subdivision (a)
-- and the violation of Section 17500 but shall impose a civil penalty for the violation of either".
def civilPenaltyCount (c : Case) : Nat :=
  if isUnlawful c then 1 else 0

#guard isUnlawful ({ doingBusinessInCA := true, advertisingToCAConsumers := true, claimFalseOrMisleading := true } : Case) == true
#guard isUnlawful ({ doingBusinessInCA := true, advertisingToCAConsumers := true, claimFalseOrMisleading := false } : Case) == false
#guard isUnlawful ({ doingBusinessInCA := false, advertisingToCAConsumers := true, claimFalseOrMisleading := true } : Case) == false
#guard isUnlawful ({ doingBusinessInCA := true, advertisingToCAConsumers := false, claimFalseOrMisleading := true } : Case) == false
#guard isUnlawful ({ doingBusinessInCA := true, advertisingToCAConsumers := true, claimFalseOrMisleading := true, isPublisherOrBroadcaster := true } : Case) == false
#guard isUnlawful ({ doingBusinessInCA := true, advertisingToCAConsumers := true, claimFalseOrMisleading := true, isPublisherOrBroadcaster := true, publisherMadeTheClaims := true } : Case) == true
#guard mustProvideEvidence ({ doingBusinessInCA := true, advertisingToCAConsumers := true, requester := Requester.directorOrAttorneyGeneral, daysFromLastClaimToRequest := 365 } : Case) == true
#guard mustProvideEvidence ({ doingBusinessInCA := true, advertisingToCAConsumers := true, requester := Requester.directorOrAttorneyGeneral, daysFromLastClaimToRequest := 366 } : Case) == false
#guard mustProvideEvidence ({ doingBusinessInCA := true, advertisingToCAConsumers := true, requester := Requester.localLawyer, priorNoticeToAG := true } : Case) == true
#guard mustProvideEvidence ({ doingBusinessInCA := true, advertisingToCAConsumers := true, requester := Requester.localLawyer, priorNoticeToAG := false } : Case) == false
#guard mustProvideEvidence ({ doingBusinessInCA := true, advertisingToCAConsumers := true, requester := Requester.other } : Case) == false
#guard mustProvideEvidence ({ doingBusinessInCA := true, advertisingToCAConsumers := true, requester := Requester.none } : Case) == false
#guard mustProvideEvidence ({ doingBusinessInCA := false, advertisingToCAConsumers := true, requester := Requester.directorOrAttorneyGeneral } : Case) == false
#guard civilPenaltyCount ({ doingBusinessInCA := true, advertisingToCAConsumers := true, claimFalseOrMisleading := true } : Case) == 1
#guard civilPenaltyCount ({ doingBusinessInCA := true, advertisingToCAConsumers := true, claimFalseOrMisleading := true, alsoViolatesSection17500 := true } : Case) == 1
#guard civilPenaltyCount ({ alsoViolatesSection17500 := true } : Case) == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- false claim by CA advertiser (P01): all elements met
#guard (isUnlawful {doingBusinessInCA := true, advertisingToCAConsumers := true, claimFalseOrMisleading := true} == true)

-- not doing business in CA (P01): must be doing business in California
#guard (isUnlawful {doingBusinessInCA := false, advertisingToCAConsumers := true, claimFalseOrMisleading := true} == false)

-- not advertising to CA consumers (P01): must advertise to California consumers
#guard (isUnlawful {doingBusinessInCA := true, advertisingToCAConsumers := false, claimFalseOrMisleading := true} == false)

-- claim not false (P01): only false or misleading claims
#guard (isUnlawful {doingBusinessInCA := true, advertisingToCAConsumers := true, claimFalseOrMisleading := false} == false)

-- publisher merely publishing (P10): publisher not liable for publishing others' claims
#guard (isUnlawful {doingBusinessInCA := true, advertisingToCAConsumers := true, claimFalseOrMisleading := true, isPublisherOrBroadcaster := true, publisherMadeTheClaims := false} == false)

-- publisher making own claims (P10): unless publisher is the person making the claims
#guard (isUnlawful {doingBusinessInCA := true, advertisingToCAConsumers := true, claimFalseOrMisleading := true, isPublisherOrBroadcaster := true, publisherMadeTheClaims := true} == true)

-- AG request day 100 (P02 P03): listed official within one year
#guard (mustProvideEvidence {doingBusinessInCA := true, advertisingToCAConsumers := true, requester := Requester.directorOrAttorneyGeneral, daysFromLastClaimToRequest := 100} == true)

-- AG request day 364 (P03): within one year
#guard (mustProvideEvidence {doingBusinessInCA := true, advertisingToCAConsumers := true, requester := Requester.directorOrAttorneyGeneral, daysFromLastClaimToRequest := 364} == true)

-- AG request day 400 (P03): more than one year
#guard (mustProvideEvidence {doingBusinessInCA := true, advertisingToCAConsumers := true, requester := Requester.directorOrAttorneyGeneral, daysFromLastClaimToRequest := 400} == false)

-- local requester with notice to AG (P02 P04): local official gave prior notice
#guard (mustProvideEvidence {doingBusinessInCA := true, advertisingToCAConsumers := true, requester := Requester.localLawyer, priorNoticeToAG := true, daysFromLastClaimToRequest := 30} == true)

-- local requester without notice (P04): local official must give prior notice to AG
#guard (mustProvideEvidence {doingBusinessInCA := true, advertisingToCAConsumers := true, requester := Requester.localLawyer, priorNoticeToAG := false, daysFromLastClaimToRequest := 30} == false)

-- other requester (P02): not a listed official
#guard (mustProvideEvidence {doingBusinessInCA := true, advertisingToCAConsumers := true, requester := Requester.other, daysFromLastClaimToRequest := 30} == false)

-- no request (P02): obligation arises upon written request
#guard (mustProvideEvidence {doingBusinessInCA := true, advertisingToCAConsumers := true, requester := Requester.none} == false)

-- not doing business in CA (P02): applies to persons doing business in California
#guard (mustProvideEvidence {doingBusinessInCA := false, advertisingToCAConsumers := true, requester := Requester.directorOrAttorneyGeneral, daysFromLastClaimToRequest := 30} == false)

-- penalty count, also violates 17500 (P12): no separate penalty; one penalty for either
#guard (civilPenaltyCount {doingBusinessInCA := true, advertisingToCAConsumers := true, claimFalseOrMisleading := true, alsoViolatesSection17500 := true} == 1)

-- penalty count, only (a) (P12): one violation
#guard (civilPenaltyCount {doingBusinessInCA := true, advertisingToCAConsumers := true, claimFalseOrMisleading := true} == 1)

-- penalty count, not unlawful (P12): no violation
#guard (civilPenaltyCount {doingBusinessInCA := true, advertisingToCAConsumers := true, claimFalseOrMisleading := false} == 0)

end CaliforniaLaw.BPC.S17508
