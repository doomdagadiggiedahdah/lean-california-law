/-!
# Civil Code § 3333.7

Status: **passed**

## The law

Stats. 2001, Ch. 298, Sec. 1 (SB 871, 2001-02 session). In force from 2002-01-01.

**P01** (a) Notwithstanding any other provision of law, any person who suffers injury that is proximately caused by the driver of a commercial motor vehicle shall be entitled to recover treble damages from the driver’s employer where it is shown both that the driver of a commercial motor vehicle was under the influence of alcohol or a controlled substance at the time that the injury was caused and that the driver’s employer willfully failed at the time of the injury to comply with any of the requirements of federal law described in subdivision

**P02** (a) of Section 34520 of the Vehicle Code in regard to the involved driver.

**P03** (b) For the purposes of subdivision (a), “willfully failed” has the same meaning as “willful failure” as defined in paragraph (3) of subdivision (c) of Section 34623 of the Vehicle Code.

**P04** (c) For purposes of subdivision (a), an “employer” is a person or entity who employs the driver or who contracts with an owner-operator, who meets the requirements set forth in subdivision (b) of Section 34624 of the Vehicle Code, to provide transportation services, and who is required to engage in mandatory substance abuse testing pursuant to subdivision (a) of Section 34520 of the Vehicle Code.

**P05** This subdivision shall not be construed to change the definition of “employer,” “employee,” or “independent contractor” for any purpose.

**P06** (d) Nothing in this section
is intended to preclude or affect existing rights.
-/

/-!
## Choices made where the text is open

- P04: the "who is required to engage in mandatory substance abuse testing" clause is read as applying to both the employer-of-driver and the owner-operator-contract alternatives. Please confirm.
- P01/P03: the header has separate fields for "failed a federal requirement" and "willful"; both are required. Please confirm that is intended.
- P01: "any person who suffers injury" is not limited to a claimant who is not the driver; no such fact is modelled.
- Defendant employs the driver but is not required to do substance abuse testing: "and who is required to engage in mandatory substance abuse testing" could qualify both kinds of employer or only the one that contracts with an owner-operator.
- failureWillful true while employerFailedFederalRequirement false: these facts contradict each other.
-/

/-!
## Points a checker marked as unclear or missing

- P04 'employs the driver or who contracts with an owner-operator ..., and who is required to engage in mandatory substance abuse testing'. The code attaches the testing requirement to both routes, (employs || contracts) && requiredToTest. That is the natural grammatical reading.
- P01 requires the willful failure to be 'in regard to the involved driver'. This is folded into the meaning of employerFailedFederalRequirement and is not a separate fact, so a failure that concerns another driver can only be handled by setting that field false.
-/

namespace CaliforniaLaw.CIV.S3333_7

/-- Facts about one injury claim against a commercial driver's employer. -/
structure Case where
  /-- The claimant suffered injury proximately caused by the driver of a commercial motor vehicle (P01). -/
  injuryCausedByCommercialDriver : Bool := false
  /-- The driver was under the influence of alcohol or a controlled substance when the injury was caused (P01). -/
  driverUnderInfluence : Bool := false
  /-- At the time of injury the employer failed to comply with a federal-law requirement described in Vehicle Code 34520(a) regarding this driver (P01-P02). -/
  employerFailedFederalRequirement : Bool := false
  /-- That failure was "willful failure" as defined in Vehicle Code 34623(c)(3); decided under that other section, one yes/no field (P03). -/
  failureWillful : Bool := false
  /-- The defendant employs the driver (P04). -/
  employsDriver : Bool := false
  /-- The defendant contracts with an owner-operator who meets Vehicle Code 34624(b) to provide transportation services (P04). -/
  contractsWithQualifyingOwnerOperator : Bool := false
  /-- The defendant is required to conduct mandatory substance abuse testing under Vehicle Code 34520(a) (P04). -/
  requiredToTest : Bool := false
  /-- The claimant's ordinary (single) damages, in cents (P01). -/
  damagesCents : Nat := 0
  deriving DecidableEq, Repr

/-- Amount in cents the injured person may recover from the driver's employer under this section: three times damagesCents if all conditions hold, else 0. Does NOT cover recovery from the driver or under other law (P06). -/
/- P01: "any person who suffers injury that is proximately caused by the driver of a commercial motor vehicle shall be entitled to recover treble damages from the driver's employer where it is shown both that the driver ... was under the influence of alcohol or a controlled substance ... and that the driver's employer willfully failed at the time of the injury to comply with any of the requirements of federal law described in subdivision (a) of Section 34520"
   P03: "willfully failed" = "willful failure" (one yes/no field).
   P04: "an 'employer' is a person or entity who employs the driver or who contracts with an owner-operator, who meets the requirements ..., and who is required to engage in mandatory substance abuse testing".
   Reading: the "and ... required to test" attaches to the whole "employs ... or contracts ..." group. -/
def employerTrebleRecoveryCents (c : Case) : Nat :=
  if c.injuryCausedByCommercialDriver && c.driverUnderInfluence
      && c.employerFailedFederalRequirement && c.failureWillful
      && (c.employsDriver || c.contractsWithQualifyingOwnerOperator)
      && c.requiredToTest then
    3 * c.damagesCents
  else 0

def base3337 : Case :=
  { injuryCausedByCommercialDriver := true, driverUnderInfluence := true,
    employerFailedFederalRequirement := true, failureWillful := true,
    employsDriver := true, requiredToTest := true, damagesCents := 1000 }

#guard employerTrebleRecoveryCents base3337 == 3000
#guard employerTrebleRecoveryCents { base3337 with damagesCents := 0 } == 0
#guard employerTrebleRecoveryCents { base3337 with damagesCents := 1 } == 3
#guard employerTrebleRecoveryCents { base3337 with driverUnderInfluence := false } == 0
#guard employerTrebleRecoveryCents { base3337 with failureWillful := false } == 0
#guard employerTrebleRecoveryCents { base3337 with employerFailedFederalRequirement := false } == 0
#guard employerTrebleRecoveryCents { base3337 with requiredToTest := false } == 0
#guard employerTrebleRecoveryCents { base3337 with employsDriver := false } == 0
#guard employerTrebleRecoveryCents { base3337 with employsDriver := false, contractsWithQualifyingOwnerOperator := true } == 3000
#guard employerTrebleRecoveryCents { base3337 with injuryCausedByCommercialDriver := false } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- employer, all conditions (P01 P02 P03 P04): treble of 100000
#guard (employerTrebleRecoveryCents {injuryCausedByCommercialDriver := true, driverUnderInfluence := true, employerFailedFederalRequirement := true, failureWillful := true, employsDriver := true, requiredToTest := true, damagesCents := 100000} == 300000)

-- odd damages trebled (P01): 3 x 12345 = 37035
#guard (employerTrebleRecoveryCents {injuryCausedByCommercialDriver := true, driverUnderInfluence := true, employerFailedFederalRequirement := true, failureWillful := true, employsDriver := true, requiredToTest := true, damagesCents := 12345} == 37035)

-- contractor with owner-operator (P01 P04): contracting entity required to test is an employer
#guard (employerTrebleRecoveryCents {injuryCausedByCommercialDriver := true, driverUnderInfluence := true, employerFailedFederalRequirement := true, failureWillful := true, contractsWithQualifyingOwnerOperator := true, requiredToTest := true, damagesCents := 50000} == 150000)

-- contractor not required to test (P04): contracting entity must be required to test
#guard (employerTrebleRecoveryCents {injuryCausedByCommercialDriver := true, driverUnderInfluence := true, employerFailedFederalRequirement := true, failureWillful := true, contractsWithQualifyingOwnerOperator := true, requiredToTest := false, damagesCents := 50000} == 0)

-- neither employs nor contracts (P04): not an employer
#guard (employerTrebleRecoveryCents {injuryCausedByCommercialDriver := true, driverUnderInfluence := true, employerFailedFederalRequirement := true, failureWillful := true, requiredToTest := true, damagesCents := 50000} == 0)

-- driver not under influence (P01): both showings required
#guard (employerTrebleRecoveryCents {injuryCausedByCommercialDriver := true, driverUnderInfluence := false, employerFailedFederalRequirement := true, failureWillful := true, employsDriver := true, requiredToTest := true, damagesCents := 100000} == 0)

-- failure not willful (P01 P03): failure must be willful
#guard (employerTrebleRecoveryCents {injuryCausedByCommercialDriver := true, driverUnderInfluence := true, employerFailedFederalRequirement := true, failureWillful := false, employsDriver := true, requiredToTest := true, damagesCents := 100000} == 0)

-- employer complied (P01): no failure
#guard (employerTrebleRecoveryCents {injuryCausedByCommercialDriver := true, driverUnderInfluence := true, employerFailedFederalRequirement := false, failureWillful := false, employsDriver := true, requiredToTest := true, damagesCents := 100000} == 0)

-- injury not caused by commercial driver (P01): injury must be proximately caused by commercial driver
#guard (employerTrebleRecoveryCents {injuryCausedByCommercialDriver := false, driverUnderInfluence := true, employerFailedFederalRequirement := true, failureWillful := true, employsDriver := true, requiredToTest := true, damagesCents := 100000} == 0)

-- zero damages (P01): three times zero
#guard (employerTrebleRecoveryCents {injuryCausedByCommercialDriver := true, driverUnderInfluence := true, employerFailedFederalRequirement := true, failureWillful := true, employsDriver := true, requiredToTest := true, damagesCents := 0} == 0)

-- one cent (P01): three times one
#guard (employerTrebleRecoveryCents {injuryCausedByCommercialDriver := true, driverUnderInfluence := true, employerFailedFederalRequirement := true, failureWillful := true, employsDriver := true, requiredToTest := true, damagesCents := 1} == 3)

-- both employs and contracts (P04): employer either way
#guard (employerTrebleRecoveryCents {injuryCausedByCommercialDriver := true, driverUnderInfluence := true, employerFailedFederalRequirement := true, failureWillful := true, employsDriver := true, contractsWithQualifyingOwnerOperator := true, requiredToTest := true, damagesCents := 20000} == 60000)

-- under influence but nothing else (P01): no willful failure by employer
#guard (employerTrebleRecoveryCents {injuryCausedByCommercialDriver := true, driverUnderInfluence := true, employsDriver := true, requiredToTest := true, damagesCents := 100000} == 0)

end CaliforniaLaw.CIV.S3333_7
