/-!
# Labor Code § 1308.10

Status: **passed**

## The law

Stats. 2016, Ch. 31, Sec. 178 (SB 836, 2015-16 session). In force from 2016-06-27.

**P01** (a) Prior to the employment of a minor under the age of 16 years in any of the circumstances listed in subdivision (a) of Section 1308.5, the Labor Commissioner may issue a temporary permit authorizing employment of the minor to enable a parent or guardian of the minor to meet the requirement for a permit under subdivision (a) of Section 1308.5 and to establish a trust account for the minor or to produce the documentation required by the Labor Commissioner for the issuance of a permit under Section 1308.5, subject to all of the following conditions:

**P02** (1) A temporary permit shall be valid for a period not to exceed 10 days from the date of issuance.

**P03** (2) A
temporary permit shall not be issued for the employment of a minor if the minor’s parent or guardian has previously applied for or been issued a permit by the Labor Commissioner pursuant to Section 1308.5 or a temporary permit pursuant to this section for employment of the minor.

**P04** (3) For infants who are subject to the requirements of Section 1308.8, a temporary permit shall not be issued before the requirements of that section are met.

**P05** (4) The Division of Labor Standards Enforcement shall prepare and make available on its Internet Web site the application form for a temporary permit.

**P06** An applicant for a temporary permit shall submit a completed application and application fee online to the division.

**P07** Upon receipt of the completed application and fee, the division shall immediately issue a temporary permit.

**P08** (b) The
Labor Commissioner shall set forth the fee in an amount sufficient to pay for the costs of administering the online temporary minor’s entertainment work permit program, but not to exceed fifty dollars ($50).
-/

/-!
## Choices made where the text is open

- P01 says the Commissioner "may" issue a temporary permit; P07 says the division "shall immediately issue" on a complete application. Read as mandatory once all conditions hold. Is any discretion left?
- "Not to exceed 10 days from the date of issuance": read as day 10 still valid, day 11 not. Is the issuance day day 0 or day 1?
- P03 bars a permit if the parent or guardian "previously applied for" a permit; read as any earlier application, even one that was denied.
- P08 fee cap: read as the smaller of per-application cost and $50. "Sufficient to pay" could mean the fee is at least the cost, so a cost above $50 leaves a shortfall.
- Header has no field for whether the minor's age is "under 16" at employment or at application; the application-time age is used.
- Maximum fee when per-application cost is below $50: "an amount sufficient to pay for the costs" may mean at least the cost (so up to $50) or about equal to the cost.
- Whether "not to exceed 10 days from the date of issuance" counts the issuance day as day 0 or day 1 (only tested on the header's days-since reading).
-/

/-!
## Points a checker marked as unclear or missing

- P08 says the fee is 'sufficient to pay for the costs of administering' the program but 'not to exceed $50'. The code caps the fee at the smaller of the per-application cost and $50. The words fix only the $50 ceiling and a sufficiency target; they do not expressly say the fee may not exceed cost. Reading the fee as cost-recovery, bounded by cost, is still fair.
- P02 says 'not to exceed 10 days from the date of issuance'. The code treats day 10 as still valid. That is a fair reading.
-/

namespace CaliforniaLaw.LAB.S1308_10

/-- Facts about one application for a temporary minor's entertainment work permit (LAB 1308.10). -/
structure Case where
  /-- The minor's age in whole years (P01). -/
  minorAgeYears : Nat := 0
  /-- The employment is in a circumstance listed in subdivision (a) of Section 1308.5 (P01). -/
  inListedCircumstance : Bool := false
  /-- The minor's employment has NOT yet begun when the application is made; the permit is only available "prior to the employment" (P01). -/
  employmentNotYetBegun : Bool := true
  /-- The minor's parent or guardian has previously applied for or been issued a permit under 1308.5 or a temporary permit for this minor's employment (P03). -/
  priorPermitApplicationOrIssue : Bool := false
  /-- The minor is an infant subject to the requirements of Section 1308.8 (P04). -/
  infantSubject1308_8 : Bool := false
  /-- The requirements of Section 1308.8 have been met (P04). -/
  requirements1308_8Met : Bool := false
  /-- A completed application and fee were submitted online to the division (P06). -/
  completedApplicationAndFee : Bool := false
  /-- Days since the temporary permit was issued (P02). -/
  daysSinceIssuance : Nat := 0
  /-- The cost of administering the online temporary permit program, in cents PER APPLICATION (program total cost divided by number of applications), which bounds the fee (P08). -/
  adminCostPerApplicationCents : Nat := 0
  deriving DecidableEq, Repr

/-- True if the division must issue a temporary permit on this application (P01, P03, P04, P06, P07). Does NOT cover the regular permit under 1308.5. -/
-- "Prior to the employment of a minor under the age of 16 years in any of the circumstances listed
--  in subdivision (a) of Section 1308.5 ... A temporary permit shall not be issued ... if the
--  minor's parent or guardian has previously applied for or been issued a permit ... For infants
--  ... a temporary permit shall not be issued before the requirements of that section are met.
--  Upon receipt of the completed application and fee, the division shall immediately issue a
--  temporary permit."
-- (a) says the Commissioner "may" issue; P07 says "shall" once the application is complete.
-- Read: shall, when every condition holds.
def mustIssueTemporaryPermit (c : Case) : Bool :=
  decide (c.minorAgeYears < 16) && c.inListedCircumstance && c.employmentNotYetBegun
    && !c.priorPermitApplicationOrIssue
    && (!c.infantSubject1308_8 || c.requirements1308_8Met)
    && c.completedApplicationAndFee

/-- True if an issued temporary permit is still valid (not more than 10 days from issuance, P02). -/
-- "valid for a period not to exceed 10 days from the date of issuance." Day 10 is still valid.
def permitStillValid (c : Case) : Bool :=
  decide (c.daysSinceIssuance ≤ 10)

/-- Maximum application fee in cents the Labor Commissioner may set: enough to cover per-application administration costs but not above $50 (P08). -/
-- "in an amount sufficient to pay for the costs of administering ... but not to exceed fifty
--  dollars ($50)." The cap is the smaller of the per-application cost and 5000 cents.
def maxFeeCents (c : Case) : Nat :=
  if c.adminCostPerApplicationCents < 5000 then c.adminCostPerApplicationCents else 5000

def okCase : Case :=
  { minorAgeYears := 15, inListedCircumstance := true, completedApplicationAndFee := true }

#guard mustIssueTemporaryPermit okCase == true
#guard mustIssueTemporaryPermit { okCase with minorAgeYears := 16 } == false
#guard mustIssueTemporaryPermit { okCase with minorAgeYears := 0 } == true
#guard mustIssueTemporaryPermit { okCase with inListedCircumstance := false } == false
#guard mustIssueTemporaryPermit { okCase with employmentNotYetBegun := false } == false
#guard mustIssueTemporaryPermit { okCase with priorPermitApplicationOrIssue := true } == false
#guard mustIssueTemporaryPermit { okCase with infantSubject1308_8 := true } == false
#guard mustIssueTemporaryPermit { okCase with infantSubject1308_8 := true, requirements1308_8Met := true } == true
#guard mustIssueTemporaryPermit { okCase with completedApplicationAndFee := false } == false
#guard permitStillValid { daysSinceIssuance := 0 } == true
#guard permitStillValid { daysSinceIssuance := 10 } == true
#guard permitStillValid { daysSinceIssuance := 11 } == false
#guard maxFeeCents { adminCostPerApplicationCents := 4999 } == 4999
#guard maxFeeCents { adminCostPerApplicationCents := 5000 } == 5000
#guard maxFeeCents { adminCostPerApplicationCents := 5001 } == 5000
#guard maxFeeCents { adminCostPerApplicationCents := 0 } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions met, age 15 (P01 P06 P07): under 16, completed application and fee
#guard (mustIssueTemporaryPermit {minorAgeYears := 15, inListedCircumstance := true, completedApplicationAndFee := true} == true)

-- age 16 (P01): only minors under 16
#guard (mustIssueTemporaryPermit {minorAgeYears := 16, inListedCircumstance := true, completedApplicationAndFee := true} == false)

-- not a listed circumstance (P01): must be a 1308.5(a) circumstance
#guard (mustIssueTemporaryPermit {minorAgeYears := 10, completedApplicationAndFee := true} == false)

-- employment already begun (P01): only prior to employment
#guard (mustIssueTemporaryPermit {minorAgeYears := 10, inListedCircumstance := true, employmentNotYetBegun := false, completedApplicationAndFee := true} == false)

-- prior permit application (P03): no temporary permit after a prior application or permit
#guard (mustIssueTemporaryPermit {minorAgeYears := 10, inListedCircumstance := true, priorPermitApplicationOrIssue := true, completedApplicationAndFee := true} == false)

-- infant, 1308.8 not met (P04): infant requirements first
#guard (mustIssueTemporaryPermit {minorAgeYears := 0, inListedCircumstance := true, infantSubject1308_8 := true, completedApplicationAndFee := true} == false)

-- infant, 1308.8 met (P04 P07): requirements met
#guard (mustIssueTemporaryPermit {minorAgeYears := 0, inListedCircumstance := true, infantSubject1308_8 := true, requirements1308_8Met := true, completedApplicationAndFee := true} == true)

-- no completed application and fee (P06 P07): duty triggered only on receipt of completed application and fee
#guard (mustIssueTemporaryPermit {minorAgeYears := 10, inListedCircumstance := true} == false)

-- day 9 valid (P02): under 10 days
#guard (permitStillValid {daysSinceIssuance := 9} == true)

-- day 10 valid (P02): not exceeding 10 days
#guard (permitStillValid {daysSinceIssuance := 10} == true)

-- day 11 invalid (P02): exceeds 10 days
#guard (permitStillValid {daysSinceIssuance := 11} == false)

-- day 0 valid (P02): date of issuance
#guard (permitStillValid {daysSinceIssuance := 0} == true)

-- fee cap cost exactly $50 (P08): cost and cap both $50
#guard (maxFeeCents {adminCostPerApplicationCents := 5000} == 5000)

-- fee cap cost $50.01 (P08): cannot exceed $50
#guard (maxFeeCents {adminCostPerApplicationCents := 5001} == 5000)

-- fee cap cost $80 (P08): cannot exceed $50
#guard (maxFeeCents {adminCostPerApplicationCents := 8000} == 5000)

end CaliforniaLaw.LAB.S1308_10
