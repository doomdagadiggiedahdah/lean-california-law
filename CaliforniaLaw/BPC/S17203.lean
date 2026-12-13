/-!
# Business and Professions Code § 17203

Status: **passed**

## The law

Amended November 2, 2004, by initiative Proposition 64, Sec. 2.. In force from between 2004-11-02 and 2004-12-22 (exact day not in files).

**P01** Injunctive Relief—Court Orders
Any person who engages, has engaged, or proposes to engage in unfair competition may be enjoined in any court of competent jurisdiction.

**P02** The court may make such orders or judgments, including the appointment of a receiver, as may be necessary to prevent the use or employment by any person of any practice which constitutes unfair competition, as defined in this chapter, or as may be necessary to restore to any person in interest any money or property, real or personal, which may have been acquired by means of such unfair competition.

**P03** Any person may pursue representative claims or relief on behalf of others only if the claimant meets the standing requirements of Section 17204 and complies with Section 382 of the Code of Civil Procedure, but these limitations do not apply to claims brought under this chapter by the Attorney General, or any district attorney, county counsel, city attorney, or city prosecutor in this state.
-/

/-!
## Choices made where the text is open

- P01 says a person "may be enjoined"; this leaves the decision to the court. I treat it as true whenever the conduct and a competent court are present.
- P03: the header makes the public-official fact separate from standing and CCP 382; I let listed officials skip both requirements, as the text says.
-/

/-!
## Points a checker marked as unclear or missing

- the public-official exception covers claims 'brought under this chapter'. The model assumes every claim is under this chapter. That is fair, since the whole Case is about this chapter.
- P02 (the court's power to make orders, including a receiver and restitution) is not modeled. No function answers that question.
-/

namespace CaliforniaLaw.BPC.S17203

/-- Facts about a claim under the unfair competition chapter (BPC 17203). -/
structure Case where
  /-- The person engages, has engaged, or proposes to engage in unfair competition as defined in the chapter; one yes/no field (P01). -/
  engagesInUnfairCompetition : Bool := false
  /-- The claim is brought in a court of competent jurisdiction (P01). -/
  courtOfCompetentJurisdiction : Bool := true
  /-- The claimant is the Attorney General, a district attorney, county counsel, city attorney, or city prosecutor of this state (P03). -/
  claimantIsPublicOfficial : Bool := false
  /-- The claimant meets the standing requirements of Section 17204 (P03). -/
  meetsStandingOf17204 : Bool := false
  /-- The claimant complies with Code of Civil Procedure Section 382 (P03). -/
  compliesWithCCP382 : Bool := false
  /-- The claim is brought on behalf of others (representative claim) (P03). -/
  isRepresentativeClaim : Bool := false
  deriving DecidableEq, Repr

/-- True if the person may be enjoined (P01). Does NOT cover the scope of orders or restitution. -/
/- "Any person who engages, has engaged, or proposes to engage in unfair competition may be enjoined in any
court of competent jurisdiction." Both the conduct and a competent court are needed. -/
def mayBeEnjoined (c : Case) : Bool :=
  c.engagesInUnfairCompetition && c.courtOfCompetentJurisdiction

/-- True if the claimant may pursue the claim as brought, i.e. a representative claim is allowed only if the claimant is a listed public official, or meets 17204 standing and complies with CCP 382; non-representative claims are not restricted by this rule. Does NOT cover the merits. -/
/- "Any person may pursue representative claims or relief on behalf of others only if the claimant meets the
standing requirements of Section 17204 and complies with Section 382 of the Code of Civil Procedure, but these
limitations do not apply to claims brought under this chapter by the Attorney General, or any district attorney,
county counsel, city attorney, or city prosecutor in this state."
"and" joins both private-claimant conditions; "but ... do not apply" lifts both for listed officials. -/
def mayPursueClaimAsBrought (c : Case) : Bool :=
  !c.isRepresentativeClaim
    || c.claimantIsPublicOfficial
    || (c.meetsStandingOf17204 && c.compliesWithCCP382)

#guard mayBeEnjoined { engagesInUnfairCompetition := true } = true
#guard mayBeEnjoined { engagesInUnfairCompetition := true, courtOfCompetentJurisdiction := false } = false
#guard mayBeEnjoined { engagesInUnfairCompetition := false } = false
#guard mayBeEnjoined {} = false
#guard mayPursueClaimAsBrought {} = true
#guard mayPursueClaimAsBrought { isRepresentativeClaim := true } = false
#guard mayPursueClaimAsBrought { isRepresentativeClaim := true, claimantIsPublicOfficial := true } = true
#guard mayPursueClaimAsBrought { isRepresentativeClaim := true, meetsStandingOf17204 := true } = false
#guard mayPursueClaimAsBrought { isRepresentativeClaim := true, compliesWithCCP382 := true } = false
#guard mayPursueClaimAsBrought { isRepresentativeClaim := true, meetsStandingOf17204 := true, compliesWithCCP382 := true } = true
#guard mayPursueClaimAsBrought { isRepresentativeClaim := false, meetsStandingOf17204 := false } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- engages, competent court (P01): person engaging in unfair competition may be enjoined in court of competent jurisdiction
#guard (mayBeEnjoined {engagesInUnfairCompetition := true} == true)

-- engages, competent court explicit (P01): P01
#guard (mayBeEnjoined {engagesInUnfairCompetition := true, courtOfCompetentJurisdiction := true} == true)

-- no unfair competition (P01): no unfair competition
#guard (mayBeEnjoined {engagesInUnfairCompetition := false} == false)

-- engages, court lacks jurisdiction (P01): only in court of competent jurisdiction
#guard (mayBeEnjoined {engagesInUnfairCompetition := true, courtOfCompetentJurisdiction := false} == false)

-- neither (P01): no unfair competition
#guard (mayBeEnjoined {engagesInUnfairCompetition := false, courtOfCompetentJurisdiction := false} == false)

-- non-representative claim, no standing (P03): limitations apply only to representative claims
#guard (mayPursueClaimAsBrought {isRepresentativeClaim := false} == true)

-- representative, standing and 382 (P03): both conditions met
#guard (mayPursueClaimAsBrought {isRepresentativeClaim := true, meetsStandingOf17204 := true, compliesWithCCP382 := true} == true)

-- representative, standing only (P03): must also comply with CCP 382
#guard (mayPursueClaimAsBrought {isRepresentativeClaim := true, meetsStandingOf17204 := true, compliesWithCCP382 := false} == false)

-- representative, 382 only (P03): must also meet 17204 standing
#guard (mayPursueClaimAsBrought {isRepresentativeClaim := true, meetsStandingOf17204 := false, compliesWithCCP382 := true} == false)

-- representative, neither (P03): neither condition met
#guard (mayPursueClaimAsBrought {isRepresentativeClaim := true} == false)

-- representative, public official, neither (P03): limitations do not apply to listed public officials
#guard (mayPursueClaimAsBrought {isRepresentativeClaim := true, claimantIsPublicOfficial := true} == true)

-- representative, public official, standing only (P03): public official exemption
#guard (mayPursueClaimAsBrought {isRepresentativeClaim := true, claimantIsPublicOfficial := true, meetsStandingOf17204 := true} == true)

-- non-representative, public official (P03): not representative
#guard (mayPursueClaimAsBrought {claimantIsPublicOfficial := true} == true)

-- non-representative, everything else true (P03): not representative
#guard (mayPursueClaimAsBrought {isRepresentativeClaim := false, meetsStandingOf17204 := true, compliesWithCCP382 := true, claimantIsPublicOfficial := true} == true)

-- enjoin ignores representative status (P01): P01 does not depend on P03 limits
#guard (mayBeEnjoined {engagesInUnfairCompetition := true, isRepresentativeClaim := true} == true)

end CaliforniaLaw.BPC.S17203
