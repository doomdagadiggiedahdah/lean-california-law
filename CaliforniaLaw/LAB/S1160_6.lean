/-!
# Labor Code § 1160.6

Status: **passed**

## The law

Stats. 1975, 3 Ex. Sess., Ch. 1. In force from between 1975-01-01 and 1977-01-01 (exact day not in files).

**P01** Whenever it is charged that any person has engaged in an unfair labor practice within the meaning of paragraph (1), (2), or (3) of subdivision (d), or of subdivision (g), of Section 1154, or of Section 1155, the preliminary investigation of such charge shall be made forthwith and given priority over all other cases except cases of like character in the office where it is filed or to which it is referred.

**P02** If, after such investigation, the officer or regional attorney to whom the matter may be referred has reasonable cause to believe such charge is true and that a complaint should issue, he shall, on behalf of the board, petition the superior court in the county in which the unfair labor practice in question has occurred, is alleged to have occurred, or where the person alleged to have committed the unfair labor practice resides or transacts business, for appropriate injunctive relief pending the final adjudication of the board with respect to the matter.

**P03** The officer or regional attorney shall make all reasonable efforts to advise the party against whom the restraining order is sought of his intention to seek such order at least 24 hours prior to doing so.

**P04** In the event the officer or regional attorney has been unable to advise such party of his intent at least 24 hours in advance, he shall submit a declaration to the court under penalty of perjury setting forth in detail the efforts he has made.

**P05** Upon the filing of any such petition, the superior court shall have jurisdiction to grant such injunctive relief or temporary restraining order as it deems just and proper.

**P06** Upon the filing of any such petition, the board shall cause notice thereof to be served upon any person involved in the charge and such person, including the charging party, shall be given an opportunity to appear by counsel and present any relevant testimony.

**P07** For the purposes of this section, the superior court shall be deemed to have jurisdiction of a labor organization either in the county in which such organization maintains its principal office, or in any county in which its duly authorized officers or agents are engaged in promoting or protecting the interests of employee members.

**P08** The service of legal process upon such officer or agent shall constitute service upon the labor organization and make such organization a party to the suit.

**P09** In situations where such relief is appropriate, the procedure specified herein shall apply to charges with respect to paragraph (4) of subdivision (d) of Section 1154.
-/

/-!
## Choices made where the text is open

- Does "In situations where such relief is appropriate" (P09) limit only the Section 1154(d)(4) charges, or every charge? I applied it only to (d)(4), as the header suggests.
- Is the labor-organization jurisdiction rule (P07) an addition to the counties in P02, or does it replace them for labor organizations? I treated it as an addition.
- P07 speaks of "jurisdiction" while P02 speaks of the county for the petition (venue). I treated them as the same test.
- The mandatory "shall petition" in P02 is modelled only on the stated conditions. Whether the petition must also be filed in a proper county is a separate check (countyHasJurisdiction).
- A listed charge (P01) with reasonable cause where injunctive relief is not appropriate: P02 says to petition "for appropriate injunctive relief", and it is unclear whether a petition is still required when no relief would be appropriate.
-/

/-!
## Points a checker marked as unclear or missing

- Priority of the investigation (P01), the court's discretion (P05), notice and hearing rights (P06) and service on agents (P08) are not modeled.
-/

namespace CaliforniaLaw.LAB.S1160_6

/-- Which kind of unfair labor practice is charged (P01, P09). -/
inductive ChargeKind where
  /-- Within paragraph (1), (2) or (3) of subdivision (d), or subdivision (g), of Section 1154, or Section 1155 (P01). -/
  | listedCharge
  /-- Within paragraph (4) of subdivision (d) of Section 1154 (P09). Covered only where injunctive relief is appropriate. -/
  | section1154d4
  /-- Any other charge. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about an unfair labor practice charge and an injunction petition (LAB 1160.6). -/
structure Case where
  /-- Kind of charge (P01, P09). -/
  chargeKind : ChargeKind := ChargeKind.listedCharge
  /-- Injunctive relief is appropriate in the situation (P09). Matters for Section 1154(d)(4) charges. -/
  reliefAppropriate : Bool := true
  /-- After preliminary investigation, the officer or regional attorney has reasonable cause to believe the charge is true and that a complaint should issue (P02). -/
  reasonableCauseComplaintShouldIssue : Bool := false
  /-- A restraining order is sought (P03, P04). -/
  restrainingOrderSought : Bool := false
  /-- Hours of advance notice of intent to seek the order actually given to the party; none if the party was not advised (P03). -/
  hoursAdvanceNoticeGiven : Option Nat := none
  /-- The county where the petition is filed is one in which the unfair labor practice occurred or is alleged to have occurred, or where the person alleged to have committed it resides or transacts business (P02). -/
  countyIsPracticeOrRespondentCounty : Bool := false
  /-- The respondent is a labor organization (P07). -/
  respondentIsLaborOrganization : Bool := false
  /-- The county is where that organization maintains its principal office (P07). -/
  countyIsOrganizationPrincipalOffice : Bool := false
  /-- The county is one where its duly authorized officers or agents are engaged in promoting or protecting the interests of employee members (P07). -/
  countyHasOrganizationAgents : Bool := false
  deriving DecidableEq, Repr

/-- True if the officer or regional attorney must, on behalf of the board, petition the superior court for injunctive relief: the charge is a listed charge, or a Section 1154(d)(4) charge where relief is appropriate, and there is reasonable cause to believe it true and that a complaint should issue (P01, P02, P09). -/
-- "If, after such investigation, the officer or regional attorney ... has reasonable cause to
-- believe such charge is true and that a complaint should issue, he shall, on behalf of the board,
-- petition the superior court ... for appropriate injunctive relief"
-- "In situations where such relief is appropriate, the procedure specified herein shall apply to
-- charges with respect to paragraph (4) of subdivision (d) of Section 1154."
-- I read the appropriateness condition as attaching only to the (d)(4) charges.
def mustPetitionForInjunction (c : Case) : Bool :=
  c.reasonableCauseComplaintShouldIssue
    && (match c.chargeKind with
        | ChargeKind.listedCharge => true
        | ChargeKind.section1154d4 => c.reliefAppropriate
        | ChargeKind.other => false)

/-- True if the officer or regional attorney must submit a declaration under penalty of perjury detailing efforts to advise the party: a restraining order is sought and the party was not advised at least 24 hours in advance (P03, P04). -/
-- "In the event the officer or regional attorney has been unable to advise such party of his
-- intent at least 24 hours in advance, he shall submit a declaration to the court under penalty of
-- perjury setting forth in detail the efforts he has made."
-- Exactly 24 hours counts as "at least 24 hours".
def declarationRequired (c : Case) : Bool :=
  c.restrainingOrderSought
    && (match c.hoursAdvanceNoticeGiven with
        | none => true
        | some h => decide (h < 24))

/-- True if the superior court of the county where the petition is filed has proper venue/jurisdiction: the practice or respondent county (P02), or for a labor organization respondent also its principal office county or a county where its agents are engaged in promoting members' interests (P07). -/
-- "...in the county in which the unfair labor practice in question has occurred, is alleged to
-- have occurred, or where the person alleged to have committed the unfair labor practice resides
-- or transacts business" and "the superior court shall be deemed to have jurisdiction of a labor
-- organization either in the county in which such organization maintains its principal office, or
-- in any county in which its duly authorized officers or agents are engaged in promoting or
-- protecting the interests of employee members."
def countyHasJurisdiction (c : Case) : Bool :=
  c.countyIsPracticeOrRespondentCounty
    || (c.respondentIsLaborOrganization
        && (c.countyIsOrganizationPrincipalOffice || c.countyHasOrganizationAgents))

#guard mustPetitionForInjunction { reasonableCauseComplaintShouldIssue := true } = true
#guard mustPetitionForInjunction {} = false
#guard mustPetitionForInjunction { reasonableCauseComplaintShouldIssue := true, chargeKind := ChargeKind.section1154d4 } = true
#guard mustPetitionForInjunction { reasonableCauseComplaintShouldIssue := true, chargeKind := ChargeKind.section1154d4, reliefAppropriate := false } = false
#guard mustPetitionForInjunction { reasonableCauseComplaintShouldIssue := true, chargeKind := ChargeKind.other } = false
#guard mustPetitionForInjunction { reasonableCauseComplaintShouldIssue := true, reliefAppropriate := false } = true
#guard declarationRequired { restrainingOrderSought := true, hoursAdvanceNoticeGiven := some 24 } = false
#guard declarationRequired { restrainingOrderSought := true, hoursAdvanceNoticeGiven := some 23 } = true
#guard declarationRequired { restrainingOrderSought := true, hoursAdvanceNoticeGiven := some 25 } = false
#guard declarationRequired { restrainingOrderSought := true } = true
#guard declarationRequired { hoursAdvanceNoticeGiven := some 1 } = false
#guard countyHasJurisdiction { countyIsPracticeOrRespondentCounty := true } = true
#guard countyHasJurisdiction {} = false
#guard countyHasJurisdiction { respondentIsLaborOrganization := true, countyIsOrganizationPrincipalOffice := true } = true
#guard countyHasJurisdiction { respondentIsLaborOrganization := true, countyHasOrganizationAgents := true } = true
#guard countyHasJurisdiction { countyIsOrganizationPrincipalOffice := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- listed charge with cause (P01 P02): shall petition
#guard (mustPetitionForInjunction {chargeKind := ChargeKind.listedCharge, reasonableCauseComplaintShouldIssue := true} == true)

-- listed charge no cause (P02): needs reasonable cause
#guard (mustPetitionForInjunction {chargeKind := ChargeKind.listedCharge, reasonableCauseComplaintShouldIssue := false} == false)

-- d4 appropriate with cause (P02 P09): procedure applies to (d)(4) where relief appropriate
#guard (mustPetitionForInjunction {chargeKind := ChargeKind.section1154d4, reliefAppropriate := true, reasonableCauseComplaintShouldIssue := true} == true)

-- d4 not appropriate (P09): only in situations where relief appropriate
#guard (mustPetitionForInjunction {chargeKind := ChargeKind.section1154d4, reliefAppropriate := false, reasonableCauseComplaintShouldIssue := true} == false)

-- d4 appropriate no cause (P02 P09): needs reasonable cause
#guard (mustPetitionForInjunction {chargeKind := ChargeKind.section1154d4, reliefAppropriate := true, reasonableCauseComplaintShouldIssue := false} == false)

-- other charge (P01): not a covered charge
#guard (mustPetitionForInjunction {chargeKind := ChargeKind.other, reasonableCauseComplaintShouldIssue := true} == false)

-- declaration: notice exactly 24h (P03 P04): at least 24 hours given
#guard (declarationRequired {restrainingOrderSought := true, hoursAdvanceNoticeGiven := some 24} == false)

-- declaration: notice 23h (P04): less than 24 hours
#guard (declarationRequired {restrainingOrderSought := true, hoursAdvanceNoticeGiven := some 23} == true)

-- declaration: notice 25h (P04): more than 24 hours
#guard (declarationRequired {restrainingOrderSought := true, hoursAdvanceNoticeGiven := some 25} == false)

-- declaration: not advised (P04): unable to advise
#guard (declarationRequired {restrainingOrderSought := true, hoursAdvanceNoticeGiven := none} == true)

-- declaration: no order sought (P03 P04): duty tied to seeking order
#guard (declarationRequired {restrainingOrderSought := false, hoursAdvanceNoticeGiven := none} == false)

-- declaration: 0 hours (P04): under 24 hours
#guard (declarationRequired {restrainingOrderSought := true, hoursAdvanceNoticeGiven := some 0} == true)

-- jurisdiction: practice county (P02): county where practice occurred or respondent resides
#guard (countyHasJurisdiction {countyIsPracticeOrRespondentCounty := true} == true)

-- jurisdiction: none (P02): no qualifying county
#guard (countyHasJurisdiction {} == false)

-- jurisdiction: union principal office (P07): principal office county
#guard (countyHasJurisdiction {respondentIsLaborOrganization := true, countyIsOrganizationPrincipalOffice := true} == true)

-- jurisdiction: union agents (P07): agents promoting members' interests
#guard (countyHasJurisdiction {respondentIsLaborOrganization := true, countyHasOrganizationAgents := true} == true)

-- jurisdiction: union, no tie (P07): no qualifying county
#guard (countyHasJurisdiction {respondentIsLaborOrganization := true} == false)

-- jurisdiction: non-union principal office flag (P07): P07 applies only to labor organizations
#guard (countyHasJurisdiction {respondentIsLaborOrganization := false, countyIsOrganizationPrincipalOffice := true} == false)

end CaliforniaLaw.LAB.S1160_6
