/-!
# Labor Code § 238.5

Status: **passed**

## The law

Stats. 2023, Ch. 656, Sec. 1 (AB 520, 2023-24 session). In force from 2024-01-01.

**P01** (a) (1) Any individual, business entity, or public entity, regardless of its form, that, as part of its business, contracts for services in the property services or long-term care industries shall be jointly and severally liable for any unpaid wages, including interest, where the individual, business entity, or public entity has been provided notice, by any party, of any proceeding or investigation by the Labor Commissioner in which the employer is found liable for those unpaid wages, to the extent the amounts are for services performed under that contract.

**P02** (2) The issue of joint and several liability under this section shall be determined (A) in a proceeding under Section
98 if the contracting individual, business entity, or public entity is provided notice in the administrative complaint alleging such liability and named a defendant in the course of the Section 98 proceeding, (B) in an administrative proceeding brought by the Labor Commissioner to investigate, prosecute, or recover unpaid wages and interest pursuant to a citation, or in a court action brought by the Labor Commissioner, if the contracting individual, business entity, or public entity is provided preliminary notice by the Labor Commissioner of joint and several liability under this section at least 30 days prior to issuance of a citation, or filing of a court action, or (C) by a court in an action pursuant to Section 98.2.

**P03** No action for a violation or enforcement of this section shall be brought under Part 13 (commencing with Section 2698) of Division 2.

**P04** (b) The joint and several liability provided by this section shall not apply to unpaid wages owed to employees covered by a bona fide collective bargaining agreement, if the agreement expressly provides for wages, hours of work, working conditions, a process to resolve disputes concerning nonpayment of wages, and a waiver of the joint and several liability provided by this section.

**P05** (c) An employer that contracts to provide services in the property services or long-term care industries shall, before entering into such a contract, provide written notice to the other party to the prospective contract of any unsatisfied final judgments against the employer for nonpayment of wages.

**P06** The notice shall also provide the text of this section.

**P07** The failure of the employer to provide notice under this subdivision shall not be a defense to the joint
and several liability provided by this section.

**P08** (d) An employer that contracts to provide services in the property services or long-term care industries shall provide, within 30 days of the entry of the judgment, written notice of any unsatisfied final judgments against the employer for nonpayment of wages to any parties with which the employer is presently under contract to provide services in the property services or long-term care industries.

**P09** The failure of the employer to provide notice under this subdivision shall not be a defense to the joint and several liability provided by this section.

**P10** (e) For the purposes of this section, the following definitions apply:

**P11** (1) “Property services” means janitorial, security
guard, valet parking, landscaping, and gardening services.

**P12** (2) “Long-term care” has the same definition as in Section 238.4.

**P13** (3) “Public entity” means a city, county, city and county, district, public authority, public agency, and any other political subdivision or public corporation in the state, but does not include the state.

**P14** (f) This section shall not be interpreted to impose joint liability on an individual or the owner of a home-based business, for any property
services, to the extent that the property services are provided at the individual or home-based business owner’s primary residence, provided that the primary residence does not have multiple housing units.
-/

/-!
## Choices made where the text is open

- P02: it is unclear whether the forum rules (A)-(C) are conditions of liability or only say where the issue is decided. I made them conditions: liability is 0 in any other forum.
- P02(B): "at least 30 days prior" is read as 30 or more days (30 itself is enough).
- P02 (A): the notice and the defendant naming are both required ("and"), as in the header.
- P01: "notice, by any party" is taken as the header's single yes/no field; the text does not say when the notice must be given relative to the wages or the finding.
- P14: the home exemption is applied only to property services, as written ("for any property services"), not to long-term care. It covers "to the extent" services are at the primary residence; the header has one yes/no, so it is all or nothing.
- P01: "regardless of its form" and "individual" overlap with the home-based owner exception; an individual contractor outside P14 is covered.
- P13: the State itself is excluded. I also exclude the State if it contracts as "business entity"; the text does not say.
- P04: the collective bargaining exclusion needs all five items, with "and" read as every one.
- The header does not say if interest is limited to services under the contract; I assume the header's amounts already are.
- Forum `otherForum`: P02 lists where the issue "shall be determined" but does not say liability is zero elsewhere.
- A claim with `coveredByBonaFideCba` false but all the cba terms set true.
-/

/-!
## Points a checker marked as unclear or missing

- liability is set to zero unless one of the P02 forum routes is satisfied. P02 says where the issue 'shall be determined', so this is a fair reading.
- the (f) home-residence exemption is modeled all-or-nothing per case rather than 'to the extent' per service location. This is fair given one contract per case.
- the P03 PAGA bar and the employer notice duties (P05-P09) are not modeled. The code does not let a failure of notice act as a defense, which is consistent with P07/P09.
-/

namespace CaliforniaLaw.LAB.S238_5

/-- Industry of the services the contractor contracted for (P01, P11, P12). -/
inductive Industry where
  /-- Janitorial, security guard, valet parking, landscaping or gardening services (P11). -/
  | propertyServices
  /-- Long-term care, as defined in Labor Code Section 238.4 (P12). -/
  | longTermCare
  /-- Any other industry. -/
  | other
  deriving DecidableEq, Repr

/-- Kind of party that contracted for the services (P01, P13). -/
inductive ContractorKind where
  /-- An individual (not acting through a business entity). -/
  | individual
  /-- A business entity, whatever its form. -/
  | businessEntity
  /-- A public entity: city, county, city and county, district, public authority, public agency,
      or other political subdivision or public corporation in the state (P13). -/
  | publicEntity
  /-- The State of California itself (excluded from "public entity", P13). -/
  | theState
  deriving DecidableEq, Repr

/-- Where and how the liability question is being decided (P02). -/
inductive Forum where
  /-- A Labor Code Section 98 proceeding (P02 (A)). -/
  | section98
  /-- A Labor Commissioner citation proceeding or Labor Commissioner court action (P02 (B)). -/
  | citationOrCommissionerCourtAction
  /-- A court action under Section 98.2 (P02 (C)). -/
  | section98_2
  /-- Any other forum. -/
  | otherForum
  deriving DecidableEq, Repr

/-- One employee's unpaid-wage claim against the employer. -/
structure WageClaim where
  /-- Unpaid wages, in cents, for services performed under the contract in question (P01). -/
  wagesUnderContractCents : Nat := 0
  /-- Interest, in cents, on those unpaid wages (P01). -/
  interestUnderContractCents : Nat := 0
  /-- The employee is covered by a bona fide collective bargaining agreement (P04). -/
  coveredByBonaFideCba : Bool := false
  /-- That agreement expressly provides for wages (P04). -/
  cbaProvidesWages : Bool := false
  /-- That agreement expressly provides for hours of work (P04). -/
  cbaProvidesHours : Bool := false
  /-- That agreement expressly provides for working conditions (P04). -/
  cbaProvidesWorkingConditions : Bool := false
  /-- That agreement expressly provides a process to resolve disputes about nonpayment of wages (P04). -/
  cbaProvidesDisputeProcess : Bool := false
  /-- That agreement expressly waives the joint and several liability of this section (P04). -/
  cbaWaivesJointLiability : Bool := false
  deriving DecidableEq, Repr

/-- The situation of one contractor and the employer it contracted with. -/
structure Case where
  /-- What kind of party the contractor is (P01, P13). -/
  contractorKind : ContractorKind := ContractorKind.businessEntity
  /-- The contractor contracted for these services as part of its business (P01). -/
  contractedAsPartOfItsBusiness : Bool := true
  /-- Industry of the contracted services (P01, P11, P12). -/
  industry : Industry := Industry.other
  /-- The contractor was given notice, by any party, of a Labor Commissioner proceeding or
      investigation (P01). -/
  contractorGivenNotice : Bool := false
  /-- In that proceeding or investigation the employer is found liable for the unpaid wages (P01). -/
  employerFoundLiable : Bool := false
  /-- The wage claims, each with its own amounts and collective bargaining facts. -/
  claims : List WageClaim := []
  /-- The forum in which joint liability is being decided (P02). -/
  forum : Forum := Forum.otherForum
  /-- For a Section 98 proceeding: the contractor got notice in the administrative complaint that
      such liability was alleged (P02 (A)). -/
  notifiedInSection98Complaint : Bool := false
  /-- For a Section 98 proceeding: the contractor was named a defendant in it (P02 (A)). -/
  namedDefendantInSection98 : Bool := false
  /-- For a citation or Labor Commissioner court action: the Labor Commissioner gave the contractor
      preliminary notice of joint and several liability (P02 (B)). -/
  preliminaryNoticeGiven : Bool := false
  /-- Days between that preliminary notice and issuance of the citation or filing of the court
      action (P02 (B), at least 30 needed). -/
  preliminaryNoticeDaysBeforeCitationOrFiling : Nat := 0
  /-- The contractor is an individual or owner of a home-based business (P14). -/
  contractorIsIndividualOrHomeBusinessOwner : Bool := false
  /-- The property services were provided at that person's primary residence (P14). -/
  servicesAtContractorPrimaryResidence : Bool := false
  /-- That primary residence has multiple housing units (P14). -/
  primaryResidenceHasMultipleUnits : Bool := false
  deriving DecidableEq, Repr

/-- The collective bargaining carve-out applies to this claim (P04). -/
-- "The joint and several liability provided by this section shall not apply to unpaid wages owed to
-- employees covered by a bona fide collective bargaining agreement, if the agreement expressly
-- provides for wages, hours of work, working conditions, a process to resolve disputes concerning
-- nonpayment of wages, and a waiver of the joint and several liability provided by this section."
-- All five items are needed ("and").
def cbaExcludes (w : WageClaim) : Bool :=
  w.coveredByBonaFideCba && w.cbaProvidesWages && w.cbaProvidesHours
    && w.cbaProvidesWorkingConditions && w.cbaProvidesDisputeProcess && w.cbaWaivesJointLiability

/-- The forum conditions for deciding joint liability are met (P02). -/
-- "(A) in a proceeding under Section 98 if the contracting ... is provided notice in the
-- administrative complaint alleging such liability and named a defendant ..., (B) in an
-- administrative proceeding brought by the Labor Commissioner ... or in a court action brought by
-- the Labor Commissioner, if the contracting ... is provided preliminary notice by the Labor
-- Commissioner of joint and several liability under this section at least 30 days prior to issuance
-- of a citation, or filing of a court action, or (C) by a court in an action pursuant to Section 98.2."
-- Reading: liability can be imposed only in one of these forums with its conditions met.
def forumSatisfied (c : Case) : Bool :=
  match c.forum with
  | Forum.section98 => c.notifiedInSection98Complaint && c.namedDefendantInSection98
  | Forum.citationOrCommissionerCourtAction =>
      c.preliminaryNoticeGiven && decide (c.preliminaryNoticeDaysBeforeCitationOrFiling ≥ 30)
  | Forum.section98_2 => true
  | Forum.otherForum => false

/-- Total unpaid wages plus interest, in cents, for which the contractor is jointly and severally
    liable under this section (P01-P04, P14), limited to services under the contract and excluding
    employees covered by a qualifying collective bargaining agreement. 0 if no liability. It does NOT
    cover PAGA actions (P03), the employer's notice duties (P05-P09; failure to give them is no
    defense), or other remedies. -/
-- "Any individual, business entity, or public entity, regardless of its form, that, as part of its
-- business, contracts for services in the property services or long-term care industries shall be
-- jointly and severally liable for any unpaid wages, including interest, where the individual,
-- business entity, or public entity has been provided notice, by any party, of any proceeding or
-- investigation by the Labor Commissioner in which the employer is found liable for those unpaid
-- wages, to the extent the amounts are for services performed under that contract."
-- "'Public entity' ... does not include the state."
-- (f) "This section shall not be interpreted to impose joint liability on an individual or the owner
-- of a home-based business, for any property services, to the extent that the property services are
-- provided at the individual or home-based business owner's primary residence, provided that the
-- primary residence does not have multiple housing units."
def jointLiabilityCents (c : Case) : Nat :=
  let homeExempt : Bool :=
    c.contractorIsIndividualOrHomeBusinessOwner && c.industry == Industry.propertyServices
      && c.servicesAtContractorPrimaryResidence && !c.primaryResidenceHasMultipleUnits
  let applies : Bool :=
    c.contractedAsPartOfItsBusiness && c.industry != Industry.other
      && c.contractorKind != ContractorKind.theState
      && c.contractorGivenNotice && c.employerFoundLiable && forumSatisfied c && !homeExempt
  if applies then
    c.claims.foldl
      (fun acc w =>
        if cbaExcludes w then acc else acc + w.wagesUnderContractCents + w.interestUnderContractCents)
      0
  else 0

def base : Case :=
  { industry := Industry.propertyServices, contractorGivenNotice := true, employerFoundLiable := true,
    forum := Forum.section98_2,
    claims := [{ wagesUnderContractCents := 1000, interestUnderContractCents := 50 },
               { wagesUnderContractCents := 2000, interestUnderContractCents := 100 }] }

def fullCba : WageClaim :=
  { wagesUnderContractCents := 5000, interestUnderContractCents := 500, coveredByBonaFideCba := true,
    cbaProvidesWages := true, cbaProvidesHours := true, cbaProvidesWorkingConditions := true,
    cbaProvidesDisputeProcess := true, cbaWaivesJointLiability := true }

#guard jointLiabilityCents base == 3150
#guard jointLiabilityCents { base with industry := Industry.longTermCare } == 3150
#guard jointLiabilityCents { base with industry := Industry.other } == 0
#guard jointLiabilityCents { base with contractorGivenNotice := false } == 0
#guard jointLiabilityCents { base with employerFoundLiable := false } == 0
#guard jointLiabilityCents { base with contractedAsPartOfItsBusiness := false } == 0
#guard jointLiabilityCents { base with contractorKind := ContractorKind.theState } == 0
#guard jointLiabilityCents { base with contractorKind := ContractorKind.publicEntity } == 3150
#guard jointLiabilityCents { base with forum := Forum.otherForum } == 0
#guard jointLiabilityCents { base with forum := Forum.section98 } == 0
#guard jointLiabilityCents { base with forum := Forum.section98, notifiedInSection98Complaint := true } == 0
#guard jointLiabilityCents { base with forum := Forum.section98, notifiedInSection98Complaint := true, namedDefendantInSection98 := true } == 3150
#guard jointLiabilityCents { base with forum := Forum.citationOrCommissionerCourtAction, preliminaryNoticeGiven := true, preliminaryNoticeDaysBeforeCitationOrFiling := 30 } == 3150
#guard jointLiabilityCents { base with forum := Forum.citationOrCommissionerCourtAction, preliminaryNoticeGiven := true, preliminaryNoticeDaysBeforeCitationOrFiling := 29 } == 0
#guard jointLiabilityCents { base with forum := Forum.citationOrCommissionerCourtAction, preliminaryNoticeGiven := false, preliminaryNoticeDaysBeforeCitationOrFiling := 40 } == 0
#guard jointLiabilityCents { base with claims := base.claims ++ [fullCba] } == 3150
#guard jointLiabilityCents { base with claims := base.claims ++ [{ fullCba with cbaWaivesJointLiability := false }] } == 8650
#guard jointLiabilityCents { base with claims := base.claims ++ [{ fullCba with cbaProvidesHours := false }] } == 8650
#guard jointLiabilityCents { base with claims := base.claims ++ [{ fullCba with coveredByBonaFideCba := false }] } == 8650
#guard jointLiabilityCents { base with contractorIsIndividualOrHomeBusinessOwner := true, servicesAtContractorPrimaryResidence := true } == 0
#guard jointLiabilityCents { base with contractorIsIndividualOrHomeBusinessOwner := true, servicesAtContractorPrimaryResidence := true, primaryResidenceHasMultipleUnits := true } == 3150
#guard jointLiabilityCents { base with contractorIsIndividualOrHomeBusinessOwner := true, servicesAtContractorPrimaryResidence := false } == 3150
#guard jointLiabilityCents { base with claims := [] } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- base property services, 98.2 court (P01 P02 P11): wages plus interest, 10000 + 500
#guard (jointLiabilityCents {industry := Industry.propertyServices, contractorGivenNotice := true, employerFoundLiable := true, forum := Forum.section98_2, claims := [{wagesUnderContractCents := 10000, interestUnderContractCents := 500}]} == 10500)

-- two claims summed (P01): 10500 + 20000
#guard (jointLiabilityCents {industry := Industry.propertyServices, contractorGivenNotice := true, employerFoundLiable := true, forum := Forum.section98_2, claims := [{wagesUnderContractCents := 10000, interestUnderContractCents := 500}, {wagesUnderContractCents := 20000}]} == 30500)

-- long-term care (P01 P12): long-term care covered
#guard (jointLiabilityCents {industry := Industry.longTermCare, contractorGivenNotice := true, employerFoundLiable := true, forum := Forum.section98_2, claims := [{wagesUnderContractCents := 10000, interestUnderContractCents := 500}]} == 10500)

-- other industry (P01): only property services and long-term care
#guard (jointLiabilityCents {industry := Industry.other, contractorGivenNotice := true, employerFoundLiable := true, forum := Forum.section98_2, claims := [{wagesUnderContractCents := 10000, interestUnderContractCents := 500}]} == 0)

-- contractor is the State (P01 P13): public entity excludes the state
#guard (jointLiabilityCents {contractorKind := ContractorKind.theState, industry := Industry.propertyServices, contractorGivenNotice := true, employerFoundLiable := true, forum := Forum.section98_2, claims := [{wagesUnderContractCents := 10000, interestUnderContractCents := 500}]} == 0)

-- contractor is a county (P01 P13): public entities covered
#guard (jointLiabilityCents {contractorKind := ContractorKind.publicEntity, industry := Industry.propertyServices, contractorGivenNotice := true, employerFoundLiable := true, forum := Forum.section98_2, claims := [{wagesUnderContractCents := 10000, interestUnderContractCents := 500}]} == 10500)

-- not as part of its business (P01): must contract as part of its business
#guard (jointLiabilityCents {contractedAsPartOfItsBusiness := false, industry := Industry.propertyServices, contractorGivenNotice := true, employerFoundLiable := true, forum := Forum.section98_2, claims := [{wagesUnderContractCents := 10000, interestUnderContractCents := 500}]} == 0)

-- no notice (P01): notice required
#guard (jointLiabilityCents {industry := Industry.propertyServices, contractorGivenNotice := false, employerFoundLiable := true, forum := Forum.section98_2, claims := [{wagesUnderContractCents := 10000, interestUnderContractCents := 500}]} == 0)

-- employer not found liable (P01): employer must be found liable
#guard (jointLiabilityCents {industry := Industry.propertyServices, contractorGivenNotice := true, employerFoundLiable := false, forum := Forum.section98_2, claims := [{wagesUnderContractCents := 10000, interestUnderContractCents := 500}]} == 0)

-- CBA with all five terms excluded (P04): second claim excluded by qualifying CBA
#guard (jointLiabilityCents {industry := Industry.propertyServices, contractorGivenNotice := true, employerFoundLiable := true, forum := Forum.section98_2, claims := [{wagesUnderContractCents := 10000, interestUnderContractCents := 500}, {wagesUnderContractCents := 20000, interestUnderContractCents := 100, coveredByBonaFideCba := true, cbaProvidesWages := true, cbaProvidesHours := true, cbaProvidesWorkingConditions := true, cbaProvidesDisputeProcess := true, cbaWaivesJointLiability := true}]} == 10500)

-- CBA without waiver not excluded (P04): 10500 + 20100; agreement lacks waiver
#guard (jointLiabilityCents {industry := Industry.propertyServices, contractorGivenNotice := true, employerFoundLiable := true, forum := Forum.section98_2, claims := [{wagesUnderContractCents := 10000, interestUnderContractCents := 500}, {wagesUnderContractCents := 20000, interestUnderContractCents := 100, coveredByBonaFideCba := true, cbaProvidesWages := true, cbaProvidesHours := true, cbaProvidesWorkingConditions := true, cbaProvidesDisputeProcess := true, cbaWaivesJointLiability := false}]} == 30600)

-- CBA without dispute process not excluded (P04): all five terms required
#guard (jointLiabilityCents {industry := Industry.propertyServices, contractorGivenNotice := true, employerFoundLiable := true, forum := Forum.section98_2, claims := [{wagesUnderContractCents := 20000, interestUnderContractCents := 100, coveredByBonaFideCba := true, cbaProvidesWages := true, cbaProvidesHours := true, cbaProvidesWorkingConditions := true, cbaProvidesDisputeProcess := false, cbaWaivesJointLiability := true}]} == 20100)

-- citation, preliminary notice 30 days (P02): at least 30 days
#guard (jointLiabilityCents {industry := Industry.propertyServices, contractorGivenNotice := true, employerFoundLiable := true, forum := Forum.citationOrCommissionerCourtAction, preliminaryNoticeGiven := true, preliminaryNoticeDaysBeforeCitationOrFiling := 30, claims := [{wagesUnderContractCents := 10000, interestUnderContractCents := 500}]} == 10500)

-- citation, preliminary notice 29 days (P02): less than 30 days
#guard (jointLiabilityCents {industry := Industry.propertyServices, contractorGivenNotice := true, employerFoundLiable := true, forum := Forum.citationOrCommissionerCourtAction, preliminaryNoticeGiven := true, preliminaryNoticeDaysBeforeCitationOrFiling := 29, claims := [{wagesUnderContractCents := 10000, interestUnderContractCents := 500}]} == 0)

-- citation, preliminary notice 31 days (P02): over 30 days
#guard (jointLiabilityCents {industry := Industry.propertyServices, contractorGivenNotice := true, employerFoundLiable := true, forum := Forum.citationOrCommissionerCourtAction, preliminaryNoticeGiven := true, preliminaryNoticeDaysBeforeCitationOrFiling := 31, claims := [{wagesUnderContractCents := 10000, interestUnderContractCents := 500}]} == 10500)

-- citation, no preliminary notice (P02): preliminary notice required
#guard (jointLiabilityCents {industry := Industry.propertyServices, contractorGivenNotice := true, employerFoundLiable := true, forum := Forum.citationOrCommissionerCourtAction, preliminaryNoticeGiven := false, preliminaryNoticeDaysBeforeCitationOrFiling := 45, claims := [{wagesUnderContractCents := 10000, interestUnderContractCents := 500}]} == 0)

-- section 98, notified and named (P02): (A) satisfied
#guard (jointLiabilityCents {industry := Industry.propertyServices, contractorGivenNotice := true, employerFoundLiable := true, forum := Forum.section98, notifiedInSection98Complaint := true, namedDefendantInSection98 := true, claims := [{wagesUnderContractCents := 10000, interestUnderContractCents := 500}]} == 10500)

-- section 98, named but not notified in complaint (P02): (A) needs both
#guard (jointLiabilityCents {industry := Industry.propertyServices, contractorGivenNotice := true, employerFoundLiable := true, forum := Forum.section98, notifiedInSection98Complaint := false, namedDefendantInSection98 := true, claims := [{wagesUnderContractCents := 10000, interestUnderContractCents := 500}]} == 0)

-- section 98, notified but not named (P02): (A) needs both
#guard (jointLiabilityCents {industry := Industry.propertyServices, contractorGivenNotice := true, employerFoundLiable := true, forum := Forum.section98, notifiedInSection98Complaint := true, namedDefendantInSection98 := false, claims := [{wagesUnderContractCents := 10000, interestUnderContractCents := 500}]} == 0)

-- homeowner, gardening at single-unit residence (P14): primary-residence exemption
#guard (jointLiabilityCents {contractorKind := ContractorKind.individual, industry := Industry.propertyServices, contractorGivenNotice := true, employerFoundLiable := true, forum := Forum.section98_2, contractorIsIndividualOrHomeBusinessOwner := true, servicesAtContractorPrimaryResidence := true, primaryResidenceHasMultipleUnits := false, claims := [{wagesUnderContractCents := 10000, interestUnderContractCents := 500}]} == 0)

-- homeowner, residence with multiple units (P14): exemption lost with multiple units
#guard (jointLiabilityCents {contractorKind := ContractorKind.individual, industry := Industry.propertyServices, contractorGivenNotice := true, employerFoundLiable := true, forum := Forum.section98_2, contractorIsIndividualOrHomeBusinessOwner := true, servicesAtContractorPrimaryResidence := true, primaryResidenceHasMultipleUnits := true, claims := [{wagesUnderContractCents := 10000, interestUnderContractCents := 500}]} == 10500)

-- homeowner, services not at residence (P14): exemption only at the primary residence
#guard (jointLiabilityCents {contractorKind := ContractorKind.individual, industry := Industry.propertyServices, contractorGivenNotice := true, employerFoundLiable := true, forum := Forum.section98_2, contractorIsIndividualOrHomeBusinessOwner := true, servicesAtContractorPrimaryResidence := false, claims := [{wagesUnderContractCents := 10000, interestUnderContractCents := 500}]} == 10500)

-- homeowner, long-term care at residence (P14): exemption is only for property services
#guard (jointLiabilityCents {contractorKind := ContractorKind.individual, industry := Industry.longTermCare, contractorGivenNotice := true, employerFoundLiable := true, forum := Forum.section98_2, contractorIsIndividualOrHomeBusinessOwner := true, servicesAtContractorPrimaryResidence := true, primaryResidenceHasMultipleUnits := false, claims := [{wagesUnderContractCents := 10000, interestUnderContractCents := 500}]} == 10500)

-- no claims (P01): nothing unpaid
#guard (jointLiabilityCents {industry := Industry.propertyServices, contractorGivenNotice := true, employerFoundLiable := true, forum := Forum.section98_2, claims := []} == 0)

end CaliforniaLaw.LAB.S238_5
