/-!
# Civil Code § 1786.54

Status: **passed**

## The law

Stats. 1975, Ch. 1272. In force from between 1975-01-01 and 1977-01-01 (exact day not in files).

**P01** This title does not apply to any investigative consumer report which by its terms is limited to disclosures from public records relating to land and land titles or which is a report issued preliminary to the issuance of a policy of title insurance, and it does not apply to any person whose records are maintained for the primary purpose of reporting those portions of public records which impart constructive notice under the law of matters relating to land and land titles and which may be issued as the basis for the issuance of a policy of title insurance.
-/

/-!
## Choices made where the text is open

- Does the "preliminary to a title insurance policy" alternative also require the item to be an investigative consumer report? I read the sentence as saying yes ("any investigative consumer report which ... or which is a report issued preliminary ...").
- For persons, "and which may be issued as the basis for ... title insurance" is read as a second required condition, not an alternative.
- The exact day this section came into force is not in the files; it does not change the rule.
- A report limited to land title records or preliminary to title insurance that is not flagged as an investigative consumer report: whether the "report issued preliminary" clause must also be an investigative consumer report, and what the result should be when the item is not one.
-/

/-!
## Points a checker marked as unclear or missing

- P01 'or which is a report issued preliminary to ... title insurance' — the code requires that the item also be an investigative consumer report. This fits the grammar ('any investigative consumer report which ... or which ...') and the title only governs such reports.
-/

namespace CaliforniaLaw.CIV.S1786_54

/-- A report or a person asked about under CIV 1786.54. -/
structure Case where
  /-- The item is an investigative consumer report (P01). -/
  isInvestigativeConsumerReport : Bool := false
  /-- By its terms the report is limited to disclosures from public records relating to land and land titles (P01). -/
  limitedToLandTitlePublicRecords : Bool := false
  /-- The report is issued preliminary to the issuance of a title insurance policy (P01). -/
  preliminaryToTitleInsurance : Bool := false
  /-- The question concerns a person whose records are maintained for the primary purpose of reporting portions of public records imparting constructive notice of matters relating to land and land titles (P01). -/
  recordsPrimarilyLandConstructiveNotice : Bool := false
  /-- Those portions may be issued as the basis for issuing a title insurance policy (P01). -/
  usableAsBasisForTitleInsurance : Bool := false
  deriving DecidableEq, Repr

/-- Whether this title (the Investigative Consumer Reporting Agencies Act) is excluded, i.e. does NOT apply, to the report or person described. Returns true if exempt. -/
-- "This title does not apply to any investigative consumer report which by its terms is limited
-- to disclosures from public records relating to land and land titles or which is a report
-- issued preliminary to the issuance of a policy of title insurance, and it does not apply to
-- any person whose records are maintained for the primary purpose of reporting those portions
-- of public records which impart constructive notice ... and which may be issued as the basis
-- for the issuance of a policy of title insurance."
-- Reading: both "or" alternatives attach to an investigative consumer report; for the person,
-- both the primary purpose and the title-insurance-basis conditions are needed.
def titleDoesNotApply (c : Case) : Bool :=
  (c.isInvestigativeConsumerReport
    && (c.limitedToLandTitlePublicRecords || c.preliminaryToTitleInsurance))
  || (c.recordsPrimarilyLandConstructiveNotice && c.usableAsBasisForTitleInsurance)

#guard titleDoesNotApply {} == false
#guard titleDoesNotApply { isInvestigativeConsumerReport := true } == false
#guard titleDoesNotApply { isInvestigativeConsumerReport := true, limitedToLandTitlePublicRecords := true } == true
#guard titleDoesNotApply { isInvestigativeConsumerReport := true, preliminaryToTitleInsurance := true } == true
#guard titleDoesNotApply { limitedToLandTitlePublicRecords := true } == false
#guard titleDoesNotApply { preliminaryToTitleInsurance := true } == false
#guard titleDoesNotApply { recordsPrimarilyLandConstructiveNotice := true } == false
#guard titleDoesNotApply { usableAsBasisForTitleInsurance := true } == false
#guard titleDoesNotApply { recordsPrimarilyLandConstructiveNotice := true, usableAsBasisForTitleInsurance := true } == true
#guard titleDoesNotApply { isInvestigativeConsumerReport := true, limitedToLandTitlePublicRecords := true, preliminaryToTitleInsurance := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- ICR limited to land title records (P01): first exclusion
#guard (titleDoesNotApply {isInvestigativeConsumerReport := true, limitedToLandTitlePublicRecords := true} == true)

-- ICR preliminary to title insurance (P01): second exclusion
#guard (titleDoesNotApply {isInvestigativeConsumerReport := true, preliminaryToTitleInsurance := true} == true)

-- ICR both land-limited and preliminary (P01): either suffices
#guard (titleDoesNotApply {isInvestigativeConsumerReport := true, limitedToLandTitlePublicRecords := true, preliminaryToTitleInsurance := true} == true)

-- ICR with no land features (P01): no exclusion met
#guard (titleDoesNotApply {isInvestigativeConsumerReport := true} == false)

-- person with land constructive-notice records usable for title insurance (P01): person exclusion
#guard (titleDoesNotApply {recordsPrimarilyLandConstructiveNotice := true, usableAsBasisForTitleInsurance := true} == true)

-- person exclusion also with ICR flag (P01): person exclusion
#guard (titleDoesNotApply {isInvestigativeConsumerReport := true, recordsPrimarilyLandConstructiveNotice := true, usableAsBasisForTitleInsurance := true} == true)

-- person records not usable for title insurance (P01): 'and which may be issued as the basis' is required
#guard (titleDoesNotApply {recordsPrimarilyLandConstructiveNotice := true, usableAsBasisForTitleInsurance := false} == false)

-- usable for title insurance but records not primarily land notice (P01): primary-purpose condition missing
#guard (titleDoesNotApply {recordsPrimarilyLandConstructiveNotice := false, usableAsBasisForTitleInsurance := true} == false)

-- ICR not land-limited, person records not usable (P01): neither exclusion complete
#guard (titleDoesNotApply {isInvestigativeConsumerReport := true, recordsPrimarilyLandConstructiveNotice := true} == false)

-- ICR preliminary plus partial person facts (P01): report exclusion met
#guard (titleDoesNotApply {isInvestigativeConsumerReport := true, preliminaryToTitleInsurance := true, usableAsBasisForTitleInsurance := true} == true)

-- nothing (P01): no exclusion
#guard (titleDoesNotApply {} == false)

-- ICR, only usable for title insurance (P01): no exclusion complete
#guard (titleDoesNotApply {isInvestigativeConsumerReport := true, usableAsBasisForTitleInsurance := true} == false)

end CaliforniaLaw.CIV.S1786_54
