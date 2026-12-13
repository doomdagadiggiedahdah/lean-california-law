/-!
# Business and Professions Code § 17510.3

Status: **passed**

## The law

Stats. 2005, Ch. 212, Sec. 1 (SB 878, 2005-06 session). In force from 2006-01-01.

**P01** (a) Prior to any solicitation or sales solicitation for charitable purposes, the solicitor or seller shall exhibit to the prospective donor or purchaser a card entitled “Solicitation or Sale for Charitable Purposes Card.” The card shall be signed and dated under penalty of perjury by an individual who is a principal, staff member, or officer of the soliciting organization.

**P02** The card shall give the name and address of the soliciting organization or the person who signed the card and the name and business address of the paid individual who is
doing the actual soliciting.

**P03** In lieu of exhibiting a card, the solicitor or seller may distribute during the course of the solicitation any printed material, such as a solicitation brochure, provided the material complies with the standards set forth below, and provided that the solicitor or seller informs the prospective donor or purchaser that the information as required below is contained in the printed material.

**P04** Information on the card or printed material shall be presented in at least 10-point type and shall include the following:

**P05** (1) The name and address of the combined campaign, each organization, or fund on behalf of which all or any part of the money collected will be utilized for charitable purposes.

**P06** (2) If there is no organization or fund, the manner in which the money collected will
be utilized for charitable purposes.

**P07** (3) The non-tax-exempt status of the organization or fund, if the organization or fund for which the money or funds are being solicited does not have a charitable tax exemption under both federal and state law.

**P08** (4) The percentage of the total gift or purchase price which may be deducted as a charitable contribution under both federal and state law.

**P09** If no portion is so deductible the card shall state that “This contribution is not tax deductible.”

**P10** (5) If the organization making the solicitation represents any nongovernmental organization by any name which includes, but is not limited to, the term “officer,” “peace officer,” “police,” “law enforcement,” “reserve officer,” “deputy,” “California Highway Patrol,” “Highway Patrol,” “deputy sheriff,” “firefighter,” or “fire marshall,”
which would reasonably be understood to imply that the organization is composed of law enforcement or firefighting personnel, the solicitor shall give the total number of members in the organization and the number of members working or living within the county where the solicitation is being made, and if the solicitation is for advertising, the statewide circulation of the publication in which the solicited ad will appear.

**P11** (6) If the organization making the solicitation represents any nongovernmental organization by any name which includes, but is not limited to, the term “veteran” or “veterans,” which would reasonably be understood to imply that the organization is composed of veterans, the solicitor shall give the total number of members in the organization and the number of members working or living within the county where the solicitation is being made.

**P12** This paragraph does not apply to federally chartered or state incorporated veterans’
organizations with 200 or more dues paying members or to a thrift store operated or controlled by a federally chartered or state incorporated veterans’ organization.

**P13** This paragraph does not apply to any state incorporated community-based organization that provides direct services to veterans and their families and qualifies as a tax-exempt organization under Section 501(c)(3) or 501(c)(19) of the Internal Revenue Code and Section 23701d of the Revenue and Taxation Code.

**P14** (b) Knowing and willful noncompliance by any individual volunteer who receives no compensation of any type from or in connection with a solicitation by any charitable organization shall subject the solicitor or seller to the penalties of the law.

**P15** (c) When the solicitation is not a sales solicitation, any individual volunteer who receives no compensation of any type from, or in connection with, a solicitation by any
charitable organization may comply with the disclosure provisions by providing the name and address of the charitable organization on behalf of which all or any part of the money collected will be utilized for charitable purposes, by stating the charitable purposes for which the solicitation is made, and by stating to the person solicited that information about revenues and expenses of the organization, including its administration and fundraising costs, may be obtained by contacting the organization’s office at the address disclosed.

**P16** The organization shall provide this information to the person solicited within seven days after receipt of the request.

**P17** (d) A volunteer who receives no compensation of any type from, or in connection with, a solicitation or sales solicitation by a charitable organization which has qualified for a tax exemption under Section 501(c)(3) of the Internal Revenue Code of 1954, and who is 18 years of age or younger, is
not required to make any disclosures pursuant to this section.

**P18** (e) If any provision of this section or the application thereof to any person or circumstances is held invalid, that invalidity shall not affect other provisions or applications of this section which can be given effect without the invalid provision or application, and to this end the provisions of this section are severable.
-/

/-!
## Choices made where the text is open

- P17: "18 years of age or younger" is read as age 18 or under; exempt at exactly 18. The exemption applies to both sales and non-sales solicitations.
- P17: the exemption needs the volunteer to be uncompensated and the organization to be 501(c)(3); it overrides the short disclosure in (c).
- P12: the exemption for veterans' organizations needs 200 or more dues paying members; the thrift store exemption is read as having no member count, since "with 200 or more" attaches to the organizations.
- P12-P13: the exemptions are read as applying to paragraph (6) only, not to the law enforcement paragraph (5).
- P15: whether the short disclosure also applies when the volunteer works for an organization that is not a charity is not addressed; the rule only tests for uncompensated volunteer and non-sales.
- P10: "would reasonably be understood to imply" is taken as the given yes/no flag.
- P13 refers to IRC and Revenue and Taxation Code sections not in the files; the header gives it as one yes/no.
-/

/-!
## Points a checker marked as unclear or missing

- The P12 thrift-store exemption is applied without the 200-member threshold. The text could be read either way ('with 200 or more dues paying members' may or may not reach the parent organization of a thrift store).
- membershipCountsRequired assumes full disclosure applies, so it ignores the P17 exemption and the P15 short form. That is stated in its doc.
- P10 statewide circulation for advertising solicitations, P04 10-point type, P05-P09 content items, P14 penalties, and the P16 seven-day response are not modelled.
-/

namespace CaliforniaLaw.BPC.S17510_3

/-- How much disclosure the solicitor owes (P01, P15, P17). -/
inductive DisclosureDuty where
  /-- No disclosure required (P17). -/
  | none
  /-- The full card or printed-material disclosure is required (P01-P13). -/
  | fullDisclosure
  /-- Full disclosure, but the volunteer may instead give the shorter volunteer disclosure of (c) (P15). -/
  | fullOrVolunteerShort
  deriving DecidableEq, Repr

/-- Facts about a solicitation for charitable purposes. -/
structure Case where
  /-- The solicitation is a sales solicitation (not merely a request for donations) (P01, P15). -/
  isSalesSolicitation : Bool := false
  /-- The person soliciting is a volunteer who receives no compensation of any type from or in connection with the solicitation (P14, P15, P17). -/
  uncompensatedVolunteer : Bool := false
  /-- Age in years of the volunteer (P17). -/
  volunteerAge : Nat := 30
  /-- The charitable organization has qualified for a tax exemption under Section 501(c)(3) (P17). -/
  orgIs501c3 : Bool := false
  /-- The organization is represented by a nongovernmental name that includes terms such as "officer", "police", "deputy", "firefighter" and would reasonably be understood to imply law enforcement or firefighting personnel (P10). -/
  nameImpliesLawEnforcementOrFirefighter : Bool := false
  /-- The organization is represented by a nongovernmental name including "veteran" or "veterans" that would reasonably be understood to imply it is composed of veterans (P11). -/
  nameImpliesVeterans : Bool := false
  /-- The organization is a federally chartered or state incorporated veterans' organization (P12). -/
  isChartedOrIncorporatedVeteransOrg : Bool := false
  /-- Number of dues paying members of that veterans' organization (P12). -/
  duesPayingMembers : Nat := 0
  /-- The solicitation is by a thrift store operated or controlled by a federally chartered or state incorporated veterans' organization (P12). -/
  isVeteransOrgThriftStore : Bool := false
  /-- The organization is a state incorporated community-based organization providing direct services to veterans and families and qualifying as tax-exempt under IRC 501(c)(3) or (c)(19) and Rev. & Tax. Code 23701d (P13). -/
  isQualifyingCommunityVeteransServiceOrg : Bool := false
  deriving DecidableEq, Repr

/-- The level of disclosure required of the solicitor before soliciting (P01, P15, P17). An uncompensated volunteer aged 18 or younger for a 501(c)(3) organization owes none; an uncompensated volunteer in a non-sales solicitation may use the short disclosure; otherwise full disclosure. Does NOT cover penalties. -/
/- "(d) A volunteer who receives no compensation of any type ... by a charitable organization
   which has qualified for a tax exemption under Section 501(c)(3) ..., and who is 18 years of
   age or younger, is not required to make any disclosures pursuant to this section."
   "(c) When the solicitation is not a sales solicitation, any individual volunteer who receives
   no compensation ... may comply with the disclosure provisions by providing [a shorter
   disclosure]." Otherwise (a): the full card or printed material. -/
def disclosureDuty (c : Case) : DisclosureDuty :=
  if c.uncompensatedVolunteer && c.orgIs501c3 && decide (c.volunteerAge ≤ 18) then
    DisclosureDuty.none
  else if c.uncompensatedVolunteer && !c.isSalesSolicitation then
    DisclosureDuty.fullOrVolunteerShort
  else
    DisclosureDuty.fullDisclosure

/-- Whether the veterans paragraph (6) is switched off by one of its exemptions. -/
def veteransExempt (c : Case) : Bool :=
  (c.isChartedOrIncorporatedVeteransOrg && decide (c.duesPayingMembers ≥ 200)) ||
  c.isVeteransOrgThriftStore || c.isQualifyingCommunityVeteransServiceOrg

/-- Whether the full disclosure must include membership counts (total members and members working or living in the county) under paragraph (5) or (6) (P10-P13), after the veterans exemptions (200 or more dues paying members, thrift store, community organization). Assumes the full disclosure applies; does NOT cover the advertising circulation figure. -/
/- "(5) If the organization ... represents any nongovernmental organization by any name which
   includes ... 'officer,' 'peace officer,' 'police' ... the solicitor shall give the total
   number of members ... and the number of members working or living within the county"
   "(6) ... 'veteran' or 'veterans' ... This paragraph does not apply to federally chartered or
   state incorporated veterans' organizations with 200 or more dues paying members or to a
   thrift store operated or controlled by [such an organization]. This paragraph does not apply
   to any state incorporated community-based organization that provides direct services to
   veterans ..." The exemptions apply to paragraph (6) only. -/
def membershipCountsRequired (c : Case) : Bool :=
  c.nameImpliesLawEnforcementOrFirefighter ||
  (c.nameImpliesVeterans && !veteransExempt c)

#guard disclosureDuty {} == DisclosureDuty.fullDisclosure
#guard disclosureDuty { isSalesSolicitation := true } == DisclosureDuty.fullDisclosure
#guard disclosureDuty { uncompensatedVolunteer := true } == DisclosureDuty.fullOrVolunteerShort
#guard disclosureDuty { uncompensatedVolunteer := true, isSalesSolicitation := true } == DisclosureDuty.fullDisclosure
#guard disclosureDuty { uncompensatedVolunteer := true, orgIs501c3 := true, volunteerAge := 18 } == DisclosureDuty.none
#guard disclosureDuty { uncompensatedVolunteer := true, orgIs501c3 := true, volunteerAge := 19 } == DisclosureDuty.fullOrVolunteerShort
#guard disclosureDuty { uncompensatedVolunteer := true, orgIs501c3 := true, volunteerAge := 17, isSalesSolicitation := true } == DisclosureDuty.none
#guard disclosureDuty { uncompensatedVolunteer := true, orgIs501c3 := false, volunteerAge := 15 } == DisclosureDuty.fullOrVolunteerShort
#guard disclosureDuty { uncompensatedVolunteer := false, orgIs501c3 := true, volunteerAge := 15 } == DisclosureDuty.fullDisclosure
#guard membershipCountsRequired {} == false
#guard membershipCountsRequired { nameImpliesLawEnforcementOrFirefighter := true } == true
#guard membershipCountsRequired { nameImpliesVeterans := true } == true
#guard membershipCountsRequired { nameImpliesVeterans := true, isChartedOrIncorporatedVeteransOrg := true, duesPayingMembers := 200 } == false
#guard membershipCountsRequired { nameImpliesVeterans := true, isChartedOrIncorporatedVeteransOrg := true, duesPayingMembers := 199 } == true
#guard membershipCountsRequired { nameImpliesVeterans := true, isVeteransOrgThriftStore := true } == false
#guard membershipCountsRequired { nameImpliesVeterans := true, isQualifyingCommunityVeteransServiceOrg := true } == false
#guard membershipCountsRequired { nameImpliesLawEnforcementOrFirefighter := true, isQualifyingCommunityVeteransServiceOrg := true } == true
#guard membershipCountsRequired { nameImpliesVeterans := false, isChartedOrIncorporatedVeteransOrg := true, duesPayingMembers := 5 } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- paid solicitor (P01): default full card disclosure
#guard (disclosureDuty {} == DisclosureDuty.fullDisclosure)

-- paid solicitor, non-sales (P01 P15): (c) only for uncompensated volunteers
#guard (disclosureDuty {isSalesSolicitation := false, uncompensatedVolunteer := false} == DisclosureDuty.fullDisclosure)

-- volunteer age 18, 501c3, sales (P17): 18 or younger, 501(c)(3), covers sales solicitation
#guard (disclosureDuty {isSalesSolicitation := true, uncompensatedVolunteer := true, volunteerAge := 18, orgIs501c3 := true} == DisclosureDuty.none)

-- volunteer age 17, 501c3, non-sales (P17): under 18
#guard (disclosureDuty {uncompensatedVolunteer := true, volunteerAge := 17, orgIs501c3 := true} == DisclosureDuty.none)

-- volunteer age 19, 501c3, non-sales (P15 P17): over 18, falls to (c)
#guard (disclosureDuty {uncompensatedVolunteer := true, volunteerAge := 19, orgIs501c3 := true} == DisclosureDuty.fullOrVolunteerShort)

-- volunteer age 19, 501c3, sales (P15 P17): (c) excludes sales solicitations
#guard (disclosureDuty {isSalesSolicitation := true, uncompensatedVolunteer := true, volunteerAge := 19, orgIs501c3 := true} == DisclosureDuty.fullDisclosure)

-- volunteer age 18, not 501c3, non-sales (P15 P17): (d) needs 501(c)(3)
#guard (disclosureDuty {uncompensatedVolunteer := true, volunteerAge := 18, orgIs501c3 := false} == DisclosureDuty.fullOrVolunteerShort)

-- volunteer age 18, not 501c3, sales (P01 P17): neither (c) nor (d)
#guard (disclosureDuty {isSalesSolicitation := true, uncompensatedVolunteer := true, volunteerAge := 18} == DisclosureDuty.fullDisclosure)

-- paid minor for 501c3 (P17): (d) needs uncompensated volunteer
#guard (disclosureDuty {uncompensatedVolunteer := false, volunteerAge := 16, orgIs501c3 := true} == DisclosureDuty.fullDisclosure)

-- adult volunteer non-sales (P15): (c)
#guard (disclosureDuty {uncompensatedVolunteer := true, volunteerAge := 30} == DisclosureDuty.fullOrVolunteerShort)

-- law enforcement name (P10): (5)
#guard (membershipCountsRequired {nameImpliesLawEnforcementOrFirefighter := true} == true)

-- law enforcement name with chartered vets 300 members (P10 P12): P12 exemption only to paragraph (6)
#guard (membershipCountsRequired {nameImpliesLawEnforcementOrFirefighter := true, isChartedOrIncorporatedVeteransOrg := true, duesPayingMembers := 300} == true)

-- veterans name, no exemption (P11): (6)
#guard (membershipCountsRequired {nameImpliesVeterans := true} == true)

-- veterans chartered 200 (P11 P12): 200 or more exempt
#guard (membershipCountsRequired {nameImpliesVeterans := true, isChartedOrIncorporatedVeteransOrg := true, duesPayingMembers := 200} == false)

-- veterans chartered 199 (P11 P12): under 200
#guard (membershipCountsRequired {nameImpliesVeterans := true, isChartedOrIncorporatedVeteransOrg := true, duesPayingMembers := 199} == true)

-- veterans chartered 201 (P11 P12): over 200
#guard (membershipCountsRequired {nameImpliesVeterans := true, isChartedOrIncorporatedVeteransOrg := true, duesPayingMembers := 201} == false)

-- veterans unchartered 500 (P11 P12): exemption needs federal charter or state incorporation
#guard (membershipCountsRequired {nameImpliesVeterans := true, duesPayingMembers := 500} == true)

-- veterans thrift store (P11 P12): thrift store exemption
#guard (membershipCountsRequired {nameImpliesVeterans := true, isVeteransOrgThriftStore := true} == false)

-- veterans community org (P11 P13): P13 exemption
#guard (membershipCountsRequired {nameImpliesVeterans := true, isQualifyingCommunityVeteransServiceOrg := true} == false)

-- neither name (P10 P11): no triggering name
#guard (membershipCountsRequired {} == false)

-- chartered 199, no veterans name (P11 P12): paragraph (6) not triggered
#guard (membershipCountsRequired {isChartedOrIncorporatedVeteransOrg := true, duesPayingMembers := 199} == false)

-- veterans 199 chartered plus community org (P12 P13): P13 exemption applies independently
#guard (membershipCountsRequired {nameImpliesVeterans := true, isChartedOrIncorporatedVeteransOrg := true, duesPayingMembers := 199, isQualifyingCommunityVeteransServiceOrg := true} == false)

end CaliforniaLaw.BPC.S17510_3
