/-!
# Labor Code § 1156

Status: **passed**

## The law

Stats. 2023, Ch. 7, Sec. 4 (AB 113, 2023-24 session). In force from 2023-05-15.

**P01** (a) Representatives designated by the submission of authorization cards or other proof of support or selected by a secret ballot by the majority of the agricultural employees in the bargaining unit shall be the exclusive representatives of all the agricultural employees in such unit for the purpose of collective bargaining with respect to rates of pay, wages, hours of employment, or other conditions of employment.

**P02** Any individual agricultural employee or a group of agricultural employees shall have the right at any time to present grievances to their agricultural employer and to have such grievances adjusted, without the intervention of the bargaining representative, as long as the adjustment is not inconsistent with the terms of a collective-bargaining contract or agreement then in effect, if the bargaining representative has been given opportunity to be present at such adjustment.

**P03** (b) This
section shall remain in effect only until January 1, 2028, and as of that date is repealed.
-/

/-!
## Choices made where the text is open

- P01: "by the majority of the agricultural employees" is read as applying to both routes (cards/proof and secret ballot); the header gives the majority as a fact. Please confirm.
- P02: the grievance right is read as requiring both that the adjustment is not inconsistent with a contract and that the representative was given the opportunity to be present.
- P03: repeal is read as taking effect on 2028-01-01, so the section applies on dates through 2027-12-31.
- Dates before the section's in-force date (2023-05-15): the section does not say whether it applies, and the header only mentions the repeal date.
-/

/-!
## Points a checker marked as unclear or missing

- P02 gives a right to present grievances 'at any time'. The conditions (consistent with any CBA in effect, and the representative given a chance to be present) attach to having grievances adjusted without the representative. The code models only the adjustment right, which is a fair reading of that function's scope.
- P01 'by the majority' is read as qualifying both card designation and secret-ballot selection. The code bakes 'majority' into both inputs, which is a fair reading.
- 'Majority' is taken as given in the Bool fields. Head counts are not computed.
- The right to *present* grievances 'at any time' is unconditional. Only the adjustment depends on the P02 conditions. The code models just one combined 'mayAdjustGrievanceDirectly' and has no separate output for presenting.
-/

namespace CaliforniaLaw.LAB.S1156

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 2024
  /-- Month, 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about agricultural bargaining representation (LAB 1156). -/
structure Case where
  /-- P03: the date for which the section is being applied. -/
  onDate : Date := {}
  /-- P01: the representative was designated by authorization cards or other proof of support from a majority of agricultural employees in the bargaining unit. -/
  designatedByMajorityProof : Bool := false
  /-- P01: the representative was selected by secret ballot by a majority of agricultural employees in the unit. -/
  selectedBySecretBallotMajority : Bool := false
  /-- P02: the grievance adjustment is inconsistent with the terms of a collective-bargaining agreement then in effect. -/
  adjustmentInconsistentWithAgreement : Bool := false
  /-- P02: the bargaining representative has been given opportunity to be present at the adjustment. -/
  repGivenOpportunityToBePresent : Bool := false
  deriving DecidableEq, Repr

/- (b) "This section shall remain in effect only until January 1, 2028, and as of that date is
   repealed." In effect on every date before 2028-01-01. This version is in force from
   2023-05-15 (stated in the section's header), so also not before that date. -/
def sectionInEffect (c : Case) : Bool :=
  decide (c.onDate.year * 10000 + c.onDate.month * 100 + c.onDate.day ≥ 20230515)
    && decide (c.onDate.year * 10000 + c.onDate.month * 100 + c.onDate.day < 20280101)

/-- Whether the representative is the exclusive representative of all agricultural employees in the unit for collective bargaining on pay, wages, hours, and other conditions (P01), given the section is in effect on the date (repealed January 1, 2028, P03). -/
/- (a) "Representatives designated by the submission of authorization cards or other proof of
   support or selected by a secret ballot by the majority of the agricultural employees in the
   bargaining unit shall be the exclusive representatives of all the agricultural employees in
   such unit ..." Either route ("or") suffices. -/
def isExclusiveRepresentative (c : Case) : Bool :=
  sectionInEffect c && (c.designatedByMajorityProof || c.selectedBySecretBallotMajority)

/-- Whether an individual employee or group may present and have grievances adjusted with the employer without the representative's intervention (P02), given the section is in effect on the date (P03). -/
/- "Any individual agricultural employee or a group of agricultural employees shall have the right
   at any time to present grievances to their agricultural employer and to have such grievances
   adjusted, without the intervention of the bargaining representative, as long as the adjustment
   is not inconsistent with the terms of a collective-bargaining contract or agreement then in
   effect, if the bargaining representative has been given opportunity to be present at such
   adjustment." Both conditions are required. -/
def mayAdjustGrievanceDirectly (c : Case) : Bool :=
  sectionInEffect c && !c.adjustmentInconsistentWithAgreement && c.repGivenOpportunityToBePresent

#guard isExclusiveRepresentative { designatedByMajorityProof := true } == true
#guard isExclusiveRepresentative { selectedBySecretBallotMajority := true } == true
#guard isExclusiveRepresentative { designatedByMajorityProof := true, onDate := { year := 2020, month := 6, day := 1 } } == false
#guard isExclusiveRepresentative { designatedByMajorityProof := true, onDate := { year := 2023, month := 5, day := 15 } } == true
#guard isExclusiveRepresentative { designatedByMajorityProof := true, onDate := { year := 2023, month := 5, day := 14 } } == false
#guard mayAdjustGrievanceDirectly { repGivenOpportunityToBePresent := true, onDate := { year := 2023, month := 5, day := 14 } } == false
#guard isExclusiveRepresentative {} == false
#guard isExclusiveRepresentative { onDate := { year := 2027, month := 12, day := 31 }, designatedByMajorityProof := true } == true
#guard isExclusiveRepresentative { onDate := { year := 2028, month := 1, day := 1 }, designatedByMajorityProof := true } == false
#guard isExclusiveRepresentative { onDate := { year := 2030, month := 6, day := 1 }, selectedBySecretBallotMajority := true } == false
#guard mayAdjustGrievanceDirectly { repGivenOpportunityToBePresent := true } == true
#guard mayAdjustGrievanceDirectly {} == false
#guard mayAdjustGrievanceDirectly { repGivenOpportunityToBePresent := true, adjustmentInconsistentWithAgreement := true } == false
#guard mayAdjustGrievanceDirectly { onDate := { year := 2027, month := 12, day := 31 }, repGivenOpportunityToBePresent := true } == true
#guard mayAdjustGrievanceDirectly { onDate := { year := 2028, month := 1, day := 1 }, repGivenOpportunityToBePresent := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- cards majority, 2024 (P01 P03): designated by majority proof of support while in effect
#guard (isExclusiveRepresentative {onDate := {year := 2024, month := 6, day := 1}, designatedByMajorityProof := true} == true)

-- secret ballot majority, 2024 (P01 P03): selected by secret ballot majority
#guard (isExclusiveRepresentative {onDate := {year := 2024, month := 6, day := 1}, selectedBySecretBallotMajority := true} == true)

-- both methods (P01 P03): either method suffices
#guard (isExclusiveRepresentative {onDate := {year := 2025, month := 3, day := 10}, designatedByMajorityProof := true, selectedBySecretBallotMajority := true} == true)

-- no majority designation (P01): neither cards nor ballot majority
#guard (isExclusiveRepresentative {onDate := {year := 2024, month := 6, day := 1}} == false)

-- day before repeal (P01 P03): still in effect until January 1, 2028
#guard (isExclusiveRepresentative {onDate := {year := 2027, month := 12, day := 31}, designatedByMajorityProof := true} == true)

-- repeal date (P01 P03): repealed as of January 1, 2028
#guard (isExclusiveRepresentative {onDate := {year := 2028, month := 1, day := 1}, designatedByMajorityProof := true} == false)

-- after repeal (P01 P03): repealed
#guard (isExclusiveRepresentative {onDate := {year := 2028, month := 1, day := 2}, selectedBySecretBallotMajority := true} == false)

-- grievance ok (P02 P03): consistent with agreement and rep given opportunity
#guard (mayAdjustGrievanceDirectly {onDate := {year := 2024, month := 6, day := 1}, repGivenOpportunityToBePresent := true} == true)

-- grievance rep not given opportunity (P02): rep must be given opportunity to be present
#guard (mayAdjustGrievanceDirectly {onDate := {year := 2024, month := 6, day := 1}, repGivenOpportunityToBePresent := false} == false)

-- grievance inconsistent with agreement (P02): adjustment inconsistent with contract in effect
#guard (mayAdjustGrievanceDirectly {onDate := {year := 2024, month := 6, day := 1}, repGivenOpportunityToBePresent := true, adjustmentInconsistentWithAgreement := true} == false)

-- grievance both fail (P02): both conditions fail
#guard (mayAdjustGrievanceDirectly {onDate := {year := 2024, month := 6, day := 1}, adjustmentInconsistentWithAgreement := true} == false)

-- grievance day before repeal (P02 P03): still in effect
#guard (mayAdjustGrievanceDirectly {onDate := {year := 2027, month := 12, day := 31}, repGivenOpportunityToBePresent := true} == true)

-- grievance on repeal date (P02 P03): repealed as of that date
#guard (mayAdjustGrievanceDirectly {onDate := {year := 2028, month := 1, day := 1}, repGivenOpportunityToBePresent := true} == false)

-- grievance late 2029 (P02 P03): repealed
#guard (mayAdjustGrievanceDirectly {onDate := {year := 2029, month := 5, day := 5}, repGivenOpportunityToBePresent := true} == false)

-- audit 1 case 0 (whole section): This version of the section, which makes reps designated by authorization cards exclusive representatives, takes force on 2023-05-15. On 2020-06-01 it was not in force, so it gives no exclusive-representative status.
#guard (isExclusiveRepresentative { designatedByMajorityProof := true, onDate := { year := 2020, month := 6, day := 1 } } == false)

-- audit 1 case 1 (whole section): 2023-05-14 is one day before the section takes force, so P02's right to adjust grievances directly is not given by this section on that date.
#guard (mayAdjustGrievanceDirectly { repGivenOpportunityToBePresent := true, onDate := { year := 2023, month := 5, day := 14 } } == false)

end CaliforniaLaw.LAB.S1156
