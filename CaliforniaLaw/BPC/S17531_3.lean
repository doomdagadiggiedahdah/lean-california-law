/-!
# Business and Professions Code § 17531.3

Status: **passed**

## The law

Stats. 2016, Ch. 185, Sec. 2 (AB 2609, 2015-16 session). In force from 2017-01-01.

**P01** (a) For purposes of this section, the following terms have the following meanings:

**P02** (1) “Educational conference” means a conference, forum, camp, or other similar event, intended to develop the leadership, career, or college readiness of a student or provide some other form of educational benefit, when participation in the event is represented as being limited to students receiving an award, invitation,
or nomination to participate in the event.

**P03** (2) “Educational conference organization” or “organization” means a person, partnership, corporation, or other entity that operates in a for-profit manner and that plans and advertises educational conferences to students residing in the State of California.

**P04** (3) “Student” means a person who is enrolled in elementary or secondary school, grade kindergarten through grade 12, at the time an educational conference is arranged with an educational conference organization.

**P05** (b) An educational conference organization that provides materials related to an educational conference directly to a school or any employee thereof for purposes of distribution to a student shall comply with all of the following:

**P06** (1) The
organization shall provide the materials in a sealed envelope or other packaging addressed to the parent or legal guardian of the student.

**P07** (2) The organization shall include with the materials all of the following disclosures, in clear and conspicuous language:

**P08** (A) That the materials constitute a solicitation for the sale of a product.

**P09** (B) The legal form of the organization making the solicitation, including the for-profit status of the organization.

**P10** (C) The legal owner, if any, of the organization making the solicitation.

**P11** (D) The specific eligibility criteria required for participation in the solicited educational conference or conferences, if any.

**P12** (E) An itemized list of the costs to participate in the educational conference and the total price of participating in the educational conference, including estimated expenses not included in the price of the educational conference.

**P13** (F) That attendance at an educational conference may not affect a student’s chances of being admitted to college and that a parent or guardian should contact the student’s school counselor for more information.

**P14** (G) Whether or not a nomination from a teacher or school administrator is required to participate in the educational conference, or if an individual may be self-nominated or nominated by a parent or guardian.

**P15** (H) The total amount, if any, of funding or other support, including employment or grants for school supplies,
the organization has provided to the student’s school or the school’s employees during the last three years before the date of the solicitation.

**P16** (I) A phone number, email address, or Internet Web site that a parent or guardian may use to contact a government agency within the relevant jurisdiction for purposes of filing a complaint related to the solicitation or the educational conference itself.

**P17** (3) The organization shall provide the disclosures described in paragraph (2) on separate documents addressed to the school and to any employee thereof who is asked to distribute materials to a student.
-/

/-!
## Choices made where the text is open

- "Student" is defined as enrolled in K-12 "at the time an educational conference is arranged"; the header has one field (studentInK12) so the moment is not separated from the time the materials are delivered.
- Whether "clear and conspicuous" is a separate duty or part of each disclosure: I require it for all disclosures together (one field).
- Paragraph (3) says the disclosures go on separate documents addressed to the school and each employee asked to distribute; I treat this as a further condition of compliance.
- Whether the organization must also be shown to "plan and advertise" the specific conference in question is not separated in the header.
- The header has no field for which of several disclosure items an "if any" applies to beyond the "true also if none" convention; I rely on that convention.
-/

/-!
## Points a checker marked as unclear or missing

- complies returns false for an organization that is not covered. Such an organization has no (b) duties, so 'false' means 'not covered' and does not mean 'in breach'. The doc says this.
- P17 is read as requiring separate documents for the school and each distributing employee. If no employee is asked, the single Bool still has to be true.
- Planning and advertising (P03) are merged into one fact, and so are the itemized list and the total price (P12).
-/

namespace CaliforniaLaw.BPC.S17531_3

/-- Facts about an educational conference organization's materials (P01-P17). -/
structure Case where
  /-- The conference is intended to develop leadership, career or college readiness of a student, or give another educational benefit (P02). -/
  intendedEducationalBenefit : Bool := false
  /-- Participation is represented as limited to students receiving an award, invitation or nomination (P02). -/
  representedAsLimitedToAwardees : Bool := false
  /-- The entity operates in a for-profit manner (P03). -/
  forProfit : Bool := false
  /-- The entity plans and advertises educational conferences to students residing in California (P03). -/
  advertisesToCaliforniaStudents : Bool := false
  /-- The recipient is enrolled in grades K-12 when the conference is arranged (P04). -/
  studentInK12 : Bool := false
  /-- The organization provides materials directly to a school or its employee for distribution to a student (P05). -/
  materialsDirectlyToSchoolOrEmployee : Bool := false
  /-- Materials are in a sealed envelope or other packaging addressed to the student's parent or legal guardian (P06). -/
  sealedAddressedToParent : Bool := false
  /-- Disclosures are in clear and conspicuous language (P07). -/
  clearAndConspicuous : Bool := false
  /-- Discloses the materials are a solicitation for sale of a product (P08). -/
  disclosesSolicitation : Bool := false
  /-- Discloses legal form and for-profit status (P09). -/
  disclosesLegalForm : Bool := false
  /-- Discloses legal owner, if any; true also if there is no owner (P10). -/
  disclosesOwner : Bool := false
  /-- Discloses specific eligibility criteria, if any; true also if none (P11). -/
  disclosesEligibility : Bool := false
  /-- Discloses itemized costs and total price including estimated expenses not in the price (P12). -/
  disclosesItemizedCosts : Bool := false
  /-- Discloses attendance may not affect college admission chances and parent should contact school counselor (P13). -/
  disclosesCollegeAdmissionsNote : Bool := false
  /-- Discloses whether teacher/administrator nomination is required or self/parent nomination is allowed (P14). -/
  disclosesNominationRule : Bool := false
  /-- Discloses total funding or support given to the school or its employees in the last three years; true also if none (P15). -/
  disclosesSchoolFunding : Bool := false
  /-- Gives a phone number, email or website for contacting a government agency to file a complaint (P16). -/
  disclosesComplaintContact : Bool := false
  /-- Disclosures are on separate documents addressed to the school and to each employee asked to distribute materials (P17). -/
  disclosuresOnSeparateDocuments : Bool := false
  deriving DecidableEq, Repr

/-- Helper: subdivision (b) applies. See `isCovered`. -/
def coveredBasis (c : Case) : Bool :=
  c.intendedEducationalBenefit && c.representedAsLimitedToAwardees
    && c.forProfit && c.advertisesToCaliforniaStudents
    && c.studentInK12 && c.materialsDirectlyToSchoolOrEmployee

/-- True if the organization is covered by subdivision (b) and complies with all of paragraphs (1)-(3). False if it is covered but fails any, or is not covered. Does not cover penalties. -/
/- "(b) An educational conference organization that provides materials related to an
educational conference directly to a school or any employee thereof for purposes of
distribution to a student shall comply with all of the following: (1) ... sealed envelope or
other packaging addressed to the parent or legal guardian ... (2) ... all of the following
disclosures, in clear and conspicuous language: (A) ... (I) ... (3) ... separate documents
addressed to the school and to any employee thereof who is asked to distribute materials."
Reading: "in clear and conspicuous language" qualifies every disclosure (A)-(I). Paragraph (3)
is read as an extra duty: the disclosures go on separate documents. -/
def complies (c : Case) : Bool :=
  coveredBasis c
    && c.sealedAddressedToParent
    && c.clearAndConspicuous
    && c.disclosesSolicitation
    && c.disclosesLegalForm
    && c.disclosesOwner
    && c.disclosesEligibility
    && c.disclosesItemizedCosts
    && c.disclosesCollegeAdmissionsNote
    && c.disclosesNominationRule
    && c.disclosesSchoolFunding
    && c.disclosesComplaintContact
    && c.disclosuresOnSeparateDocuments

/-- True if subdivision (b) applies to this organization and these materials. -/
/- "(a)(2) 'Educational conference' means a conference ... intended to develop the leadership,
career, or college readiness of a student or provide some other form of educational benefit,
when participation in the event is represented as being limited to students receiving an
award, invitation, or nomination ... (a)(3) 'Educational conference organization' ... operates
in a for-profit manner and that plans and advertises educational conferences to students
residing in the State of California. (a)(4) 'Student' means a person who is enrolled in
elementary or secondary school, grade kindergarten through grade 12 ..."
Reading: covered = for-profit and advertises to California students, the event meets the
educational conference definition, the recipient is a K-12 student, and the materials go
directly to a school or its employee. -/
def isCovered (c : Case) : Bool := coveredBasis c

/-- Helper for tests: a covered case that complies with everything. -/
def fullCase : Case :=
  { intendedEducationalBenefit := true, representedAsLimitedToAwardees := true
    forProfit := true, advertisesToCaliforniaStudents := true, studentInK12 := true
    materialsDirectlyToSchoolOrEmployee := true, sealedAddressedToParent := true
    clearAndConspicuous := true, disclosesSolicitation := true, disclosesLegalForm := true
    disclosesOwner := true, disclosesEligibility := true, disclosesItemizedCosts := true
    disclosesCollegeAdmissionsNote := true, disclosesNominationRule := true
    disclosesSchoolFunding := true, disclosesComplaintContact := true
    disclosuresOnSeparateDocuments := true }

-- Tests
#guard isCovered fullCase
#guard complies fullCase
#guard !isCovered { fullCase with forProfit := false }
#guard !complies { fullCase with forProfit := false }
#guard !isCovered { fullCase with materialsDirectlyToSchoolOrEmployee := false }
#guard !isCovered { fullCase with studentInK12 := false }
#guard !isCovered { fullCase with representedAsLimitedToAwardees := false }
#guard isCovered { fullCase with sealedAddressedToParent := false }
#guard !complies { fullCase with sealedAddressedToParent := false }
#guard !complies { fullCase with clearAndConspicuous := false }
#guard !complies { fullCase with disclosesSolicitation := false }
#guard !complies { fullCase with disclosesComplaintContact := false }
#guard !complies { fullCase with disclosuresOnSeparateDocuments := false }
#guard !complies { fullCase with disclosesSchoolFunding := false }
#guard !complies {}

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all coverage facts true (P01 P02 P03 P04 P05): educational conference, for-profit organization advertising to CA students, K-12 student, materials given to school for distribution
#guard (isCovered { intendedEducationalBenefit := true, representedAsLimitedToAwardees := true, forProfit := true, advertisesToCaliforniaStudents := true, studentInK12 := true, materialsDirectlyToSchoolOrEmployee := true } == true)

-- not for profit (P03 P05): organization must operate in a for-profit manner
#guard (isCovered { intendedEducationalBenefit := true, representedAsLimitedToAwardees := true, advertisesToCaliforniaStudents := true, studentInK12 := true, materialsDirectlyToSchoolOrEmployee := true } == false)

-- materials not sent through school (P05): (b) only applies to materials provided directly to a school or employee for distribution
#guard (isCovered { intendedEducationalBenefit := true, representedAsLimitedToAwardees := true, forProfit := true, advertisesToCaliforniaStudents := true, studentInK12 := true } == false)

-- not a K-12 student (P04 P05): distribution must be to a student, defined as K-12 enrollee
#guard (isCovered { intendedEducationalBenefit := true, representedAsLimitedToAwardees := true, forProfit := true, advertisesToCaliforniaStudents := true, materialsDirectlyToSchoolOrEmployee := true } == false)

-- not represented as limited to awardees (P02 P05): not an educational conference without the award/invitation/nomination representation
#guard (isCovered { intendedEducationalBenefit := true, forProfit := true, advertisesToCaliforniaStudents := true, studentInK12 := true, materialsDirectlyToSchoolOrEmployee := true } == false)

-- no educational purpose (P02 P05): not an educational conference
#guard (isCovered { representedAsLimitedToAwardees := true, forProfit := true, advertisesToCaliforniaStudents := true, studentInK12 := true, materialsDirectlyToSchoolOrEmployee := true } == false)

-- does not advertise to CA students (P03 P05): not an educational conference organization
#guard (isCovered { intendedEducationalBenefit := true, representedAsLimitedToAwardees := true, forProfit := true, studentInK12 := true, materialsDirectlyToSchoolOrEmployee := true } == false)

-- full compliance (P05 P06 P07 P08 P09 P10 P11 P12 P13 P14 P15 P16 P17): covered and every requirement met
#guard (complies { intendedEducationalBenefit := true, representedAsLimitedToAwardees := true, forProfit := true, advertisesToCaliforniaStudents := true, studentInK12 := true, materialsDirectlyToSchoolOrEmployee := true, sealedAddressedToParent := true, clearAndConspicuous := true, disclosesSolicitation := true, disclosesLegalForm := true, disclosesOwner := true, disclosesEligibility := true, disclosesItemizedCosts := true, disclosesCollegeAdmissionsNote := true, disclosesNominationRule := true, disclosesSchoolFunding := true, disclosesComplaintContact := true, disclosuresOnSeparateDocuments := true } == true)

-- all requirements met but not covered (P05): function returns false when not covered (not for profit)
#guard (complies { intendedEducationalBenefit := true, representedAsLimitedToAwardees := true, advertisesToCaliforniaStudents := true, studentInK12 := true, materialsDirectlyToSchoolOrEmployee := true, sealedAddressedToParent := true, clearAndConspicuous := true, disclosesSolicitation := true, disclosesLegalForm := true, disclosesOwner := true, disclosesEligibility := true, disclosesItemizedCosts := true, disclosesCollegeAdmissionsNote := true, disclosesNominationRule := true, disclosesSchoolFunding := true, disclosesComplaintContact := true, disclosuresOnSeparateDocuments := true } == false)

-- covered, not sealed (P06): must be sealed and addressed to parent
#guard (complies { intendedEducationalBenefit := true, representedAsLimitedToAwardees := true, forProfit := true, advertisesToCaliforniaStudents := true, studentInK12 := true, materialsDirectlyToSchoolOrEmployee := true, clearAndConspicuous := true, disclosesSolicitation := true, disclosesLegalForm := true, disclosesOwner := true, disclosesEligibility := true, disclosesItemizedCosts := true, disclosesCollegeAdmissionsNote := true, disclosesNominationRule := true, disclosesSchoolFunding := true, disclosesComplaintContact := true, disclosuresOnSeparateDocuments := true } == false)

-- covered, not clear and conspicuous (P07): disclosures must be clear and conspicuous
#guard (complies { intendedEducationalBenefit := true, representedAsLimitedToAwardees := true, forProfit := true, advertisesToCaliforniaStudents := true, studentInK12 := true, materialsDirectlyToSchoolOrEmployee := true, sealedAddressedToParent := true, disclosesSolicitation := true, disclosesLegalForm := true, disclosesOwner := true, disclosesEligibility := true, disclosesItemizedCosts := true, disclosesCollegeAdmissionsNote := true, disclosesNominationRule := true, disclosesSchoolFunding := true, disclosesComplaintContact := true, disclosuresOnSeparateDocuments := true } == false)

-- missing solicitation disclosure (P08): (A) required
#guard (complies { intendedEducationalBenefit := true, representedAsLimitedToAwardees := true, forProfit := true, advertisesToCaliforniaStudents := true, studentInK12 := true, materialsDirectlyToSchoolOrEmployee := true, sealedAddressedToParent := true, clearAndConspicuous := true, disclosesLegalForm := true, disclosesOwner := true, disclosesEligibility := true, disclosesItemizedCosts := true, disclosesCollegeAdmissionsNote := true, disclosesNominationRule := true, disclosesSchoolFunding := true, disclosesComplaintContact := true, disclosuresOnSeparateDocuments := true } == false)

-- missing legal form disclosure (P09): (B) required
#guard (complies { intendedEducationalBenefit := true, representedAsLimitedToAwardees := true, forProfit := true, advertisesToCaliforniaStudents := true, studentInK12 := true, materialsDirectlyToSchoolOrEmployee := true, sealedAddressedToParent := true, clearAndConspicuous := true, disclosesSolicitation := true, disclosesOwner := true, disclosesEligibility := true, disclosesItemizedCosts := true, disclosesCollegeAdmissionsNote := true, disclosesNominationRule := true, disclosesSchoolFunding := true, disclosesComplaintContact := true, disclosuresOnSeparateDocuments := true } == false)

-- missing itemized costs (P12): (E) required
#guard (complies { intendedEducationalBenefit := true, representedAsLimitedToAwardees := true, forProfit := true, advertisesToCaliforniaStudents := true, studentInK12 := true, materialsDirectlyToSchoolOrEmployee := true, sealedAddressedToParent := true, clearAndConspicuous := true, disclosesSolicitation := true, disclosesLegalForm := true, disclosesOwner := true, disclosesEligibility := true, disclosesCollegeAdmissionsNote := true, disclosesNominationRule := true, disclosesSchoolFunding := true, disclosesComplaintContact := true, disclosuresOnSeparateDocuments := true } == false)

-- missing college admissions note (P13): (F) required
#guard (complies { intendedEducationalBenefit := true, representedAsLimitedToAwardees := true, forProfit := true, advertisesToCaliforniaStudents := true, studentInK12 := true, materialsDirectlyToSchoolOrEmployee := true, sealedAddressedToParent := true, clearAndConspicuous := true, disclosesSolicitation := true, disclosesLegalForm := true, disclosesOwner := true, disclosesEligibility := true, disclosesItemizedCosts := true, disclosesNominationRule := true, disclosesSchoolFunding := true, disclosesComplaintContact := true, disclosuresOnSeparateDocuments := true } == false)

-- missing school funding disclosure (P15): (H) required
#guard (complies { intendedEducationalBenefit := true, representedAsLimitedToAwardees := true, forProfit := true, advertisesToCaliforniaStudents := true, studentInK12 := true, materialsDirectlyToSchoolOrEmployee := true, sealedAddressedToParent := true, clearAndConspicuous := true, disclosesSolicitation := true, disclosesLegalForm := true, disclosesOwner := true, disclosesEligibility := true, disclosesItemizedCosts := true, disclosesCollegeAdmissionsNote := true, disclosesNominationRule := true, disclosesComplaintContact := true, disclosuresOnSeparateDocuments := true } == false)

-- missing complaint contact (P16): (I) required
#guard (complies { intendedEducationalBenefit := true, representedAsLimitedToAwardees := true, forProfit := true, advertisesToCaliforniaStudents := true, studentInK12 := true, materialsDirectlyToSchoolOrEmployee := true, sealedAddressedToParent := true, clearAndConspicuous := true, disclosesSolicitation := true, disclosesLegalForm := true, disclosesOwner := true, disclosesEligibility := true, disclosesItemizedCosts := true, disclosesCollegeAdmissionsNote := true, disclosesNominationRule := true, disclosesSchoolFunding := true, disclosuresOnSeparateDocuments := true } == false)

-- no separate documents to school (P17): paragraph (3) required
#guard (complies { intendedEducationalBenefit := true, representedAsLimitedToAwardees := true, forProfit := true, advertisesToCaliforniaStudents := true, studentInK12 := true, materialsDirectlyToSchoolOrEmployee := true, sealedAddressedToParent := true, clearAndConspicuous := true, disclosesSolicitation := true, disclosesLegalForm := true, disclosesOwner := true, disclosesEligibility := true, disclosesItemizedCosts := true, disclosesCollegeAdmissionsNote := true, disclosesNominationRule := true, disclosesSchoolFunding := true, disclosesComplaintContact := true } == false)

-- missing owner and nomination rule (P10 P14): (C) and (G) required
#guard (complies { intendedEducationalBenefit := true, representedAsLimitedToAwardees := true, forProfit := true, advertisesToCaliforniaStudents := true, studentInK12 := true, materialsDirectlyToSchoolOrEmployee := true, sealedAddressedToParent := true, clearAndConspicuous := true, disclosesSolicitation := true, disclosesLegalForm := true, disclosesEligibility := true, disclosesItemizedCosts := true, disclosesCollegeAdmissionsNote := true, disclosesSchoolFunding := true, disclosesComplaintContact := true, disclosuresOnSeparateDocuments := true } == false)

-- covered, nothing done (P05 P06 P07): covered and no requirement met
#guard (complies { intendedEducationalBenefit := true, representedAsLimitedToAwardees := true, forProfit := true, advertisesToCaliforniaStudents := true, studentInK12 := true, materialsDirectlyToSchoolOrEmployee := true } == false)

-- all requirements but nothing covered (P05): compliance facts do not make subdivision (b) apply
#guard (isCovered { sealedAddressedToParent := true, clearAndConspicuous := true, disclosesSolicitation := true, disclosesLegalForm := true, disclosesOwner := true, disclosesEligibility := true, disclosesItemizedCosts := true, disclosesCollegeAdmissionsNote := true, disclosesNominationRule := true, disclosesSchoolFunding := true, disclosesComplaintContact := true, disclosuresOnSeparateDocuments := true } == false)

end CaliforniaLaw.BPC.S17531_3
