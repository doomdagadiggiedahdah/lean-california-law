/-!
# Code of Civil Procedure § 116.540

Status: **passed**

## The law

Stats. 2022, Ch. 620, Sec. 3 (SB 1311, 2021-22 session). In force from 2023-01-01.

**P01** (a) Except as permitted by this section, no individual other than the plaintiff and the defendant may take part in the conduct or defense of a small claims action.

**P02** (b) Except as additionally provided in subdivision (i), a corporation may appear and participate in a small claims action only through a regular employee, or a duly appointed or elected officer or director, who is employed, appointed, or elected for purposes other than solely representing the corporation in small claims court.

**P03** (c) A party who is not a corporation or a natural person may appear and participate in a small claims action only through a regular employee, or a duly appointed or elected officer or director, or in the case of a
partnership, a partner, engaged for purposes other than solely representing the party in small claims court.

**P04** (d) If a party is an individual doing business as a sole proprietorship, the party may appear and participate in a small claims action by a representative and without personally appearing if both of the following conditions are met:

**P05** (1) The claim can be proved or disputed by evidence of an account that constitutes a business record as defined in Section 1271 of the Evidence Code, and there is no other issue of fact in the case.

**P06** (2) The representative is a regular employee of the party for purposes other than solely representing the party in small claims actions and is qualified to testify to the identity and mode of preparation of the business record.

**P07** (e) A plaintiff who is a service member is not required to personally appear, and may submit declarations to serve as evidence supporting their claim, appear via video appearance, or allow another individual to appear and participate on their behalf, if the service member is assigned to a location more than 100 miles from the court where the action is proceeding, or is otherwise unable to personally appear due to the performance of military duty, the representative is serving without compensation, other than compensation from the United States or the State of California, and, except as to representatives who are employed by the United States or the State of California, the representative has appeared in small claims actions on behalf of others no more than four times during the calendar year.

**P08** The defendant may file a claim in the same action in an amount not to exceed the jurisdictional limits stated in Sections 116.220, 116.221, and 116.231.

**P09** (f) A party incarcerated in a county jail, a Department of Corrections and Rehabilitation facility, or a Division of Juvenile Facilities facility is not required to personally appear, and may submit declarations to serve as evidence supporting their claim, or may authorize another individual to appear and participate on their behalf if that individual is serving without compensation and has appeared in small claims actions on behalf of others no more than four times during the calendar year.

**P10** (g) A defendant who is a nonresident owner of real property may defend against a claim relating to that property without personally appearing by (1) submitting written declarations to serve as evidence supporting their defense, (2) allowing another individual to appear and participate on their behalf if that individual is serving without compensation and has appeared in small claims actions on behalf of others no more than four times during the
calendar year, or (3) taking the action described in both (1) and (2).

**P11** (h) A party who is an owner of rental real property may appear and participate in a small claims action through a property agent under contract with the owner to manage the rental of that property, if (1) the owner has retained the property agent principally to manage the rental of that property and not principally to represent the owner in small claims court, and (2) the claim relates to the rental property.

**P12** (i) A party that is an association created to manage a common interest development, as defined in Section 4100 or in Sections 6528 and 6534 of the Civil Code, may appear and participate in a small claims action through an agent, a management company representative, or bookkeeper who appears on behalf of that association.

**P13** (j) At the hearing of
a small claims action, the court shall require any individual who is appearing as a representative of a party under subdivisions (b) to (i), inclusive, to file a declaration stating (1) that the individual is authorized to appear for the party, and (2) the basis for that authorization.

**P14** If the representative is appearing under subdivision (b), (c), (d), (h), or (i), the declaration also shall state that the individual is not employed solely to represent the party in small claims court.

**P15** If the representative is appearing under subdivision (e), (f), or (g), the declaration also shall state that the representative is serving without compensation, and has appeared in small claims actions on behalf of others no more than four times during the calendar year.

**P16** (k) A spouse who sues or who is sued with their spouse may appear and participate on behalf of their spouse if (1) the claim is a joint claim, (2) the represented spouse has given their consent,
and (3) the court determines that the interests of justice would be served.
( l ) If the court determines that a party cannot properly present their claim or defense and needs assistance, the court may in its discretion allow another individual to assist that party.

**P17** (m) Nothing in this section shall operate or be construed to authorize an attorney to participate in a small claims action except as expressly provided in Section 116.530.
-/

/-!
## Choices made where the text is open

- "Has appeared ... no more than four times during the calendar year" is read as at most four earlier appearances (the current one not counted). A person should confirm whether the current appearance counts.
- In (e) the list "assigned to a location more than 100 miles ... or is otherwise unable ... , the representative is serving without compensation ..., and ... no more than four times" is read as: far-or-unable AND unpaid AND (government employee OR at most four appearances). A person should confirm the grouping of "or" and "and".
- The four-appearance cap in (f) and (g) has no government-employee exception in the text, so none is applied there.
- The declaration in (j) is read as a condition of appearing for representatives under (b)-(i), not for spouses (k), court-allowed assistants (l) or attorneys (m).
- The header gives no way to tell a partner from another insider, so partners are treated as insiders for any entity kind other than individuals, and a CID association is allowed to appear through insiders as well as through (i) agents.
- Unpaid representatives under (e), (f), (g) may be any individual; whether they must also be non-attorneys is left to (m) and Section 116.530.
- The defendant's counterclaim in P08 is not modelled (jurisdictional limits are in other sections).
- Representative who has not filed the P13 declaration: whether that bars appearing, or is only a procedural duty the court enforces.
- CID association appearing through an insider (officer/employee) under (b)/(c) rather than (i).
- Representatives of kinds other than "otherIndividual" (e.g. spouse, property agent) qualifying under (e), (f) or (g).
- Whether "repEngagedSolelyForSmallClaims" matters for a property agent under (h), which uses its own "principally" test.
-/

/-!
## Points a checker marked as unclear or missing

- For (i) association agents, the code requires that they are not engaged solely for small claims. P12 has no such limit, but P14 requires the (i) declaration to state it. The code's reading is fair.
- P15 literally requires (e) representatives to declare 4 or fewer appearances, even when US/CA-employed, though P07 waives the cap for them. The code folds the declaration into one Bool, so this tension is not resolved.
- RepKind.self returns true for corporations and other entities, which can only act through people (P02/P03 'only through').
- RepKind.insider lumps employee, officer, director and partner. (d) allows only a regular employee for a sole proprietor, and the facts cannot tell an officer apart.
- The (e)/(f)/(g) options of declarations or video without a representative are not modelled.
- (k) requires the spouse to sue or be sued with the other spouse. Only jointClaim is captured.
-/

namespace CaliforniaLaw.CCP.S116_540

/-- What the party is (P02-P04, P12). -/
inductive PartyKind where
  /-- A natural person not doing business as a sole proprietorship. -/
  | individual
  /-- An individual doing business as a sole proprietorship (P04). -/
  | soleProprietor
  /-- A corporation (P02). -/
  | corporation
  /-- A party that is neither a corporation nor a natural person, e.g. a partnership (P03). -/
  | otherEntity
  /-- An association created to manage a common interest development (P12). -/
  | cidAssociation
  deriving DecidableEq, Repr

/-- Who is appearing for the party (P01-P17). -/
inductive RepKind where
  /-- The party itself appears; no representative. -/
  | self
  /-- A regular employee, duly appointed or elected officer or director, or (for a partnership) a partner (P02, P03, P06). -/
  | insider
  /-- An agent, management company representative, or bookkeeper of a CID association (P12). -/
  | associationAgent
  /-- A property agent under contract to manage the owner's rental property (P11). -/
  | propertyAgent
  /-- The party's spouse (P16). -/
  | spouse
  /-- Another individual allowed by the court to assist a party who cannot properly present the case (P16, subdivision l). -/
  | courtAssistant
  /-- An attorney (P17). -/
  | attorney
  /-- Any other individual (P07, P09, P10: unpaid representative). -/
  | otherIndividual
  deriving DecidableEq, Repr

/-- Facts about who may appear for a party in a small claims action. -/
structure Case where
  /-- Kind of party (P02-P04, P12). -/
  partyKind : PartyKind := PartyKind.individual
  /-- The party is the plaintiff (true) or the defendant (false) (P07, P10). -/
  partyIsPlaintiff : Bool := true
  /-- Kind of person appearing for the party (P01). -/
  rep : RepKind := RepKind.self
  /-- Representative is employed, appointed, elected, or engaged solely to represent the party in small claims court (P02, P03, P06, P14). -/
  repEngagedSolelyForSmallClaims : Bool := false
  /-- Sole proprietor: claim can be proved or disputed by a business record (Evidence Code 1271) account and there is no other issue of fact (P05). -/
  claimIsBusinessRecordOnly : Bool := false
  /-- Representative is qualified to testify to the identity and mode of preparation of the business record (P06). -/
  repQualifiedToTestifyRecord : Bool := false
  /-- Party is a service member (plaintiff) (P07). -/
  partyIsServiceMember : Bool := false
  /-- Service member is assigned more than 100 miles from the court or is otherwise unable to appear personally due to military duty (P07). -/
  serviceMemberFarOrUnable : Bool := false
  /-- Party is incarcerated in a county jail, a Department of Corrections and Rehabilitation facility, or a Division of Juvenile Facilities facility (P09). -/
  partyIncarcerated : Bool := false
  /-- Party is a defendant who is a nonresident owner of real property and the claim relates to that property (P10). -/
  nonresidentOwnerDefending : Bool := false
  /-- Representative is paid compensation other than compensation from the United States or California (P07, P09, P10). -/
  repCompensated : Bool := false
  /-- Representative is employed by the United States or California (P07). -/
  repIsGovernmentEmployee : Bool := false
  /-- Number of earlier small claims appearances by the representative on behalf of others during the calendar year (P07, P09, P10). -/
  repAppearancesThisYear : Nat := 0
  /-- Party owns rental real property (P11). -/
  partyOwnsRentalProperty : Bool := false
  /-- The agent was retained principally to manage the rental, not principally to represent the owner in small claims court (P11). -/
  agentRetainedPrincipallyToManage : Bool := false
  /-- The claim relates to the rental property (P11). -/
  claimRelatesToRental : Bool := false
  /-- The claim is a joint claim of the spouses (P16). -/
  jointClaim : Bool := false
  /-- The represented spouse has consented (P16). -/
  spouseConsented : Bool := false
  /-- The court determines the interests of justice would be served (P16). -/
  courtFindsJusticeServed : Bool := false
  /-- The court determines the party cannot properly present the claim and needs assistance, and allows this individual to assist (P16). -/
  courtAllowsAssistance : Bool := false
  /-- Section 116.530 expressly allows the attorney to participate (P17). -/
  attorneyAllowedBy116_530 : Bool := false
  /-- The representative has filed the declaration required at the hearing (authorization, its basis, and the statements in P14/P15) (P13-P15). -/
  declarationFiled : Bool := false
  deriving DecidableEq, Repr

-- Unpaid-representative cap: "has appeared in small claims actions on behalf of others no more than
-- four times during the calendar year" (earlier appearances <= 4).
def withinFour (c : Case) : Bool := decide (c.repAppearancesThisYear ≤ 4)

-- (b), (c): corporation, other entity, (i) CID association: regular employee, officer, director or
-- partner not engaged solely for small claims. (d): sole proprietor through a representative who is a
-- regular employee, claim provable by a business record, representative qualified to testify.
def insiderOk (c : Case) : Bool :=
  !c.repEngagedSolelyForSmallClaims &&
  (c.partyKind == PartyKind.corporation || c.partyKind == PartyKind.otherEntity ||
   c.partyKind == PartyKind.cidAssociation ||
   (c.partyKind == PartyKind.soleProprietor && c.claimIsBusinessRecordOnly &&
    c.repQualifiedToTestifyRecord))

-- (e) plaintiff service member, far from court or unable due to military duty; unpaid (other than by
-- the US or California); and, unless employed by the US or California, at most four earlier appearances.
def underE (c : Case) : Bool :=
  c.partyIsPlaintiff && c.partyIsServiceMember && c.serviceMemberFarOrUnable &&
  !c.repCompensated && (c.repIsGovernmentEmployee || withinFour c)

-- (f) incarcerated party; unpaid; at most four earlier appearances.
def underF (c : Case) : Bool :=
  c.partyIncarcerated && !c.repCompensated && withinFour c

-- (g) defendant who is a nonresident owner of real property; unpaid; at most four earlier appearances.
def underG (c : Case) : Bool :=
  !c.partyIsPlaintiff && c.nonresidentOwnerDefending && !c.repCompensated && withinFour c

/-- True when the named individual may appear and participate for the party under this section (subdivisions a-m).
A party appearing itself is allowed. Does NOT cover whether a defendant's counterclaim is within jurisdictional limits (P08). -/
-- (a) "no individual other than the plaintiff and the defendant may take part in the conduct or
-- defense of a small claims action" except as the section permits.
-- (j) "the court shall require any individual who is appearing as a representative of a party under
-- subdivisions (b) to (i), inclusive, to file a declaration" -- read as a condition for (b)-(i).
-- (k) "A spouse ... may appear ... if (1) the claim is a joint claim, (2) the represented spouse has
-- given their consent, and (3) the court determines that the interests of justice would be served."
-- (l) the court may allow another individual to assist. (m) attorney only as 116.530 provides.
-- (h) property agent: owner of rental property, retained principally to manage, claim relates to it.
-- (i) association: "an agent, a management company representative, or bookkeeper".
def mayAppear (c : Case) : Bool :=
  match c.rep with
  | RepKind.self => true
  | RepKind.insider => c.declarationFiled && insiderOk c
  | RepKind.associationAgent =>
    c.declarationFiled && !c.repEngagedSolelyForSmallClaims &&
    c.partyKind == PartyKind.cidAssociation
  | RepKind.propertyAgent =>
    c.declarationFiled && !c.repEngagedSolelyForSmallClaims && c.partyOwnsRentalProperty &&
    c.agentRetainedPrincipallyToManage && c.claimRelatesToRental
  | RepKind.spouse => c.jointClaim && c.spouseConsented && c.courtFindsJusticeServed
  | RepKind.courtAssistant => c.courtAllowsAssistance
  | RepKind.attorney => c.attorneyAllowedBy116_530
  | RepKind.otherIndividual => c.declarationFiled && (underE c || underF c || underG c)

#guard mayAppear {}
#guard mayAppear { partyKind := PartyKind.corporation, rep := RepKind.insider, declarationFiled := true }
#guard !mayAppear { partyKind := PartyKind.corporation, rep := RepKind.insider }
#guard !mayAppear
  { partyKind := PartyKind.corporation, rep := RepKind.insider, declarationFiled := true,
    repEngagedSolelyForSmallClaims := true }
#guard mayAppear { partyKind := PartyKind.otherEntity, rep := RepKind.insider, declarationFiled := true }
#guard !mayAppear { partyKind := PartyKind.individual, rep := RepKind.insider, declarationFiled := true }
#guard mayAppear
  { partyKind := PartyKind.soleProprietor, rep := RepKind.insider, declarationFiled := true,
    claimIsBusinessRecordOnly := true, repQualifiedToTestifyRecord := true }
#guard !mayAppear
  { partyKind := PartyKind.soleProprietor, rep := RepKind.insider, declarationFiled := true,
    claimIsBusinessRecordOnly := true }
#guard mayAppear
  { partyKind := PartyKind.cidAssociation, rep := RepKind.associationAgent, declarationFiled := true }
#guard !mayAppear
  { partyKind := PartyKind.corporation, rep := RepKind.associationAgent, declarationFiled := true }
#guard mayAppear
  { rep := RepKind.propertyAgent, declarationFiled := true, partyOwnsRentalProperty := true,
    agentRetainedPrincipallyToManage := true, claimRelatesToRental := true }
#guard !mayAppear
  { rep := RepKind.propertyAgent, declarationFiled := true, partyOwnsRentalProperty := true,
    agentRetainedPrincipallyToManage := true }
#guard mayAppear
  { rep := RepKind.spouse, jointClaim := true, spouseConsented := true, courtFindsJusticeServed := true }
#guard !mayAppear { rep := RepKind.spouse, jointClaim := true, spouseConsented := true }
#guard mayAppear { rep := RepKind.courtAssistant, courtAllowsAssistance := true }
#guard !mayAppear { rep := RepKind.courtAssistant }
#guard !mayAppear { rep := RepKind.attorney }
#guard mayAppear { rep := RepKind.attorney, attorneyAllowedBy116_530 := true }
#guard mayAppear
  { rep := RepKind.otherIndividual, declarationFiled := true, partyIsServiceMember := true,
    serviceMemberFarOrUnable := true, repAppearancesThisYear := 4 }
#guard !mayAppear
  { rep := RepKind.otherIndividual, declarationFiled := true, partyIsServiceMember := true,
    serviceMemberFarOrUnable := true, repAppearancesThisYear := 5 }
#guard mayAppear
  { rep := RepKind.otherIndividual, declarationFiled := true, partyIsServiceMember := true,
    serviceMemberFarOrUnable := true, repAppearancesThisYear := 9, repIsGovernmentEmployee := true }
#guard !mayAppear
  { rep := RepKind.otherIndividual, declarationFiled := true, partyIsServiceMember := true,
    serviceMemberFarOrUnable := true, repCompensated := true }
#guard !mayAppear
  { rep := RepKind.otherIndividual, declarationFiled := true, partyIsServiceMember := true,
    serviceMemberFarOrUnable := true, partyIsPlaintiff := false }
#guard !mayAppear
  { rep := RepKind.otherIndividual, partyIsServiceMember := true, serviceMemberFarOrUnable := true }
#guard mayAppear
  { rep := RepKind.otherIndividual, declarationFiled := true, partyIncarcerated := true,
    repAppearancesThisYear := 4 }
#guard !mayAppear
  { rep := RepKind.otherIndividual, declarationFiled := true, partyIncarcerated := true,
    repAppearancesThisYear := 5 }
#guard !mayAppear
  { rep := RepKind.otherIndividual, declarationFiled := true, partyIncarcerated := true,
    repAppearancesThisYear := 9, repIsGovernmentEmployee := true }
#guard mayAppear
  { rep := RepKind.otherIndividual, declarationFiled := true, partyIsPlaintiff := false,
    nonresidentOwnerDefending := true }
#guard !mayAppear
  { rep := RepKind.otherIndividual, declarationFiled := true, partyIsPlaintiff := true,
    nonresidentOwnerDefending := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- party appears personally (P01): plaintiff and defendant may take part
#guard (mayAppear {rep := RepKind.self} == true)

-- corporation regular employee (P02): employee not solely for small claims
#guard (mayAppear {partyKind := PartyKind.corporation, rep := RepKind.insider, declarationFiled := true} == true)

-- corporation employee solely for small claims (P02): must be for purposes other than solely representing
#guard (mayAppear {partyKind := PartyKind.corporation, rep := RepKind.insider, repEngagedSolelyForSmallClaims := true, declarationFiled := true} == false)

-- partnership partner (P03): P03 partner or employee
#guard (mayAppear {partyKind := PartyKind.otherEntity, rep := RepKind.insider, declarationFiled := true} == true)

-- sole proprietor employee, business record (P04 P05 P06): both (d) conditions met
#guard (mayAppear {partyKind := PartyKind.soleProprietor, rep := RepKind.insider, claimIsBusinessRecordOnly := true, repQualifiedToTestifyRecord := true, declarationFiled := true} == true)

-- sole proprietor rep not qualified (P06): must be qualified to testify to record
#guard (mayAppear {partyKind := PartyKind.soleProprietor, rep := RepKind.insider, claimIsBusinessRecordOnly := true, repQualifiedToTestifyRecord := false, declarationFiled := true} == false)

-- sole proprietor other fact issues (P05): claim must be provable by business record only
#guard (mayAppear {partyKind := PartyKind.soleProprietor, rep := RepKind.insider, claimIsBusinessRecordOnly := false, repQualifiedToTestifyRecord := true, declarationFiled := true} == false)

-- individual with friend, no ground (P01): no exception applies
#guard (mayAppear {rep := RepKind.otherIndividual, declarationFiled := true} == false)

-- service member, 4 prior appearances (P07): no more than four times
#guard (mayAppear {rep := RepKind.otherIndividual, partyIsServiceMember := true, serviceMemberFarOrUnable := true, repAppearancesThisYear := 4, declarationFiled := true} == true)

-- service member, 5 prior appearances (P07): more than four
#guard (mayAppear {rep := RepKind.otherIndividual, partyIsServiceMember := true, serviceMemberFarOrUnable := true, repAppearancesThisYear := 5, declarationFiled := true} == false)

-- service member, 5 appearances, government employee rep (P07): count limit excepted for US/CA employees
#guard (mayAppear {rep := RepKind.otherIndividual, partyIsServiceMember := true, serviceMemberFarOrUnable := true, repIsGovernmentEmployee := true, repAppearancesThisYear := 5, declarationFiled := true} == true)

-- service member who is defendant (P07): (e) is for a plaintiff
#guard (mayAppear {partyIsPlaintiff := false, rep := RepKind.otherIndividual, partyIsServiceMember := true, serviceMemberFarOrUnable := true, declarationFiled := true} == false)

-- incarcerated, 4 appearances (P09): unpaid, no more than four
#guard (mayAppear {rep := RepKind.otherIndividual, partyIncarcerated := true, repAppearancesThisYear := 4, declarationFiled := true} == true)

-- incarcerated, 5 appearances (P09): over four
#guard (mayAppear {rep := RepKind.otherIndividual, partyIncarcerated := true, repAppearancesThisYear := 5, declarationFiled := true} == false)

-- incarcerated, 5 appearances, government employee (P09): government exception is only in (e)
#guard (mayAppear {rep := RepKind.otherIndividual, partyIncarcerated := true, repIsGovernmentEmployee := true, repAppearancesThisYear := 5, declarationFiled := true} == false)

-- nonresident owner defendant (P10): unpaid rep, zero appearances
#guard (mayAppear {partyIsPlaintiff := false, rep := RepKind.otherIndividual, nonresidentOwnerDefending := true, declarationFiled := true} == true)

-- rental owner property agent (P11): both (h) conditions
#guard (mayAppear {rep := RepKind.propertyAgent, partyOwnsRentalProperty := true, agentRetainedPrincipallyToManage := true, claimRelatesToRental := true, declarationFiled := true} == true)

-- property agent, claim unrelated (P11): claim must relate to rental
#guard (mayAppear {rep := RepKind.propertyAgent, partyOwnsRentalProperty := true, agentRetainedPrincipallyToManage := true, claimRelatesToRental := false, declarationFiled := true} == false)

-- CID association agent (P12): (i)
#guard (mayAppear {partyKind := PartyKind.cidAssociation, rep := RepKind.associationAgent, declarationFiled := true} == true)

-- spouse, all conditions (P16): (k) three conditions
#guard (mayAppear {rep := RepKind.spouse, jointClaim := true, spouseConsented := true, courtFindsJusticeServed := true, declarationFiled := true} == true)

-- spouse without consent (P16): consent required
#guard (mayAppear {rep := RepKind.spouse, jointClaim := true, spouseConsented := false, courtFindsJusticeServed := true, declarationFiled := true} == false)

-- court-allowed assistant (P16): (l) court discretion
#guard (mayAppear {rep := RepKind.courtAssistant, courtAllowsAssistance := true, declarationFiled := true} == true)

-- attorney not allowed by 116.530 (P17): no authorization for attorneys
#guard (mayAppear {rep := RepKind.attorney, declarationFiled := true} == false)

-- attorney allowed by 116.530 (P17): except as provided in 116.530
#guard (mayAppear {rep := RepKind.attorney, attorneyAllowedBy116_530 := true, declarationFiled := true} == true)

end CaliforniaLaw.CCP.S116_540
