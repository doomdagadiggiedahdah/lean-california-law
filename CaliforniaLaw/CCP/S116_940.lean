/-!
# Code of Civil Procedure § 116.940

Status: **passed**

## The law

Stats. 2013, Ch. 76, Sec. 21 (AB 383, 2013-14 session). In force from 2014-01-01.

**P01** (a) Except as otherwise provided in this section or in rules adopted by the Judicial Council, which are consistent with the requirements of this section, the characteristics of the small claims advisory service required by Section 116.260 shall be determined by each county, or by the superior court in a county where the small claims advisory service is administered by the court, in accordance with
local needs and conditions.

**P02** (b) Each advisory service shall provide the following services:

**P03** (1) Individual personal advisory services, in person or by telephone, and by any other means reasonably calculated to provide timely and appropriate assistance.

**P04** The topics covered by individual personal advisory services shall include, but not be limited to, preparation of small claims court filings, procedures, including procedures related to the conduct of the hearing, and information on the collection of small claims court judgments.

**P05** (2) Recorded telephone messages may be used to supplement the individual personal advisory services, but shall not be the sole means of providing advice available in the county.

**P06** (3) Adjacent counties, superior courts in adjacent
counties, or any combination thereof, may provide advisory services jointly.

**P07** (c) In a county in which the number of small claims actions filed annually is 1,000 or less as averaged over the immediately preceding two fiscal years, the county or the superior court may elect to exempt itself from the requirements set forth in subdivision (b).

**P08** If the small claims advisory service is administered by the county, this exemption shall be formally noticed through the adoption of a resolution by the board of supervisors.

**P09** If the small claims advisory service is administered by the superior court, this exemption shall be formally noticed through adoption of a local rule.

**P10** If a county or court so exempts itself, the county or court shall nevertheless provide the following minimum advisory services in accordance with rules adopted by the Judicial Council:

**P11** (1) Recorded telephone messages
providing general information relating to small claims actions filed in the county shall be provided during regular business hours.

**P12** (2) Small claims information booklets shall be provided in the court clerk’s office of each superior court, appropriate county offices, and in any other location that is convenient to prospective small claims litigants in the county.

**P13** (d) The advisory service shall operate in conjunction and cooperation with the small claims division, and shall be administered so as to avoid the existence or appearance of a conflict of interest between the individuals providing the advisory services and any party to a particular small claims action or any judicial officer deciding small claims actions.

**P14** (e) Advisers may be volunteers, and shall be members of the State Bar, law students, paralegals, or
persons experienced in resolving minor disputes, and shall be familiar with small claims court rules and procedures.

**P15** Advisers may not appear in court as an advocate for any party.

**P16** (f) Advisers, including independent contractors, other employees, and volunteers, have the immunity conferred by Section 818.9 of the Government Code with respect to advice provided as a public service on behalf of a court or county to small claims litigants and potential litigants under this chapter.

**P17** (g) This section does not preclude a court or county from contracting with a third party to provide small claims advisory services as described in this section.
-/

/-!
## Choices made where the text is open

- "1,000 or less as averaged over the immediately preceding two fiscal years": I used the plain mean, so the sum of the two years must be 2,000 or less. Confirm no rounding is intended.
- The exemption is optional ("may elect"). I require both the election and the formal notice (resolution or local rule) before the minimum-only level applies. Confirm that an elected but unnoticed exemption gives no relief.
- P01 leaves characteristics of the service to each county/court and Judicial Council rules; not modelled.
- Which of resolution (county-administered) or local rule (court-administered) is needed is folded into one fact in the header.
-/

/-!
## Points a checker marked as unclear or missing

- P08/P09 say the exemption 'shall be formally noticed'. The code treats formal notice as a condition for the exemption to take effect, which is a fair reading.
- Who administers the service (county or court) is not a separate fact; formal notice is a single Bool covering both the resolution and the local-rule route. Adviser qualifications, conflicts and immunity (P13-P16) are not modelled.
-/

namespace CaliforniaLaw.CCP.S116_940

/-- What a county or court must provide (P02, P10). -/
inductive Requirement where
  /-- Full subdivision (b) services: individual personal advice (in person, phone or other means) on filings, procedures and collection, plus any recorded messages as a supplement only. -/
  | fullServices
  /-- Only the minimum: recorded telephone messages in business hours and information booklets in clerk's office, county offices and convenient places. -/
  | minimumOnly
  deriving DecidableEq, Repr

/-- Facts about one county's small claims advisory service (CCP 116.940). -/
structure Case where
  /-- P07: small claims actions filed in the first of the two immediately preceding fiscal years. -/
  filingsYearOne : Nat := 0
  /-- P07: small claims actions filed in the second of the two immediately preceding fiscal years. -/
  filingsYearTwo : Nat := 0
  /-- P07: the county or superior court elected to exempt itself. -/
  electedExemption : Bool := false
  /-- P08-P09: the exemption was formally noticed (board of supervisors resolution if county-administered; local rule if court-administered). -/
  exemptionFormallyNoticed : Bool := false
  deriving DecidableEq, Repr

/-- Which level of advisory services the county or court must provide: `minimumOnly` if the two-year average of filings is 1,000 or less and it elected and formally noticed the exemption; otherwise `fullServices`. Does NOT cover adviser qualifications, immunity or conflicts rules. -/
-- "In a county in which the number of small claims actions filed annually is 1,000 or less
-- as averaged over the immediately preceding two fiscal years, the county or the superior
-- court may elect to exempt itself from the requirements set forth in subdivision (b)."
-- "this exemption shall be formally noticed through the adoption of a resolution ... or a local rule."
-- Average <= 1000 is the same as sum <= 2000.
def requiredServices (c : Case) : Requirement :=
  if decide (c.filingsYearOne + c.filingsYearTwo ≤ 2000) && c.electedExemption && c.exemptionFormallyNoticed then
    Requirement.minimumOnly
  else
    Requirement.fullServices

#guard requiredServices {} == Requirement.fullServices
#guard requiredServices { filingsYearOne := 1000, filingsYearTwo := 1000, electedExemption := true, exemptionFormallyNoticed := true } == Requirement.minimumOnly
#guard requiredServices { filingsYearOne := 1001, filingsYearTwo := 1000, electedExemption := true, exemptionFormallyNoticed := true } == Requirement.fullServices
#guard requiredServices { filingsYearOne := 999, filingsYearTwo := 1000, electedExemption := true, exemptionFormallyNoticed := true } == Requirement.minimumOnly
#guard requiredServices { filingsYearOne := 1000, filingsYearTwo := 1000, electedExemption := true } == Requirement.fullServices
#guard requiredServices { filingsYearOne := 10, filingsYearTwo := 10, exemptionFormallyNoticed := true } == Requirement.fullServices
#guard requiredServices { filingsYearOne := 2001, filingsYearTwo := 0, electedExemption := true, exemptionFormallyNoticed := true } == Requirement.fullServices
#guard requiredServices { electedExemption := true, exemptionFormallyNoticed := true } == Requirement.minimumOnly

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- average exactly 1000, exempt (P07 P08 P10): 1000 or less
#guard (requiredServices {filingsYearOne := 1000, filingsYearTwo := 1000, electedExemption := true, exemptionFormallyNoticed := true} == Requirement.minimumOnly)

-- average 1000.5 (P07): 2001/2 = 1000.5 is over 1000
#guard (requiredServices {filingsYearOne := 1000, filingsYearTwo := 1001, electedExemption := true, exemptionFormallyNoticed := true} == Requirement.fullServices)

-- average 1001 (P07): over 1000
#guard (requiredServices {filingsYearOne := 1001, filingsYearTwo := 1001, electedExemption := true, exemptionFormallyNoticed := true} == Requirement.fullServices)

-- average 999.5 (P07): 1999/2 under 1000
#guard (requiredServices {filingsYearOne := 999, filingsYearTwo := 1000, electedExemption := true, exemptionFormallyNoticed := true} == Requirement.minimumOnly)

-- uneven years averaging 1000 (P07): averaged over two years; one year over 1000 is fine
#guard (requiredServices {filingsYearOne := 1500, filingsYearTwo := 500, electedExemption := true, exemptionFormallyNoticed := true} == Requirement.minimumOnly)

-- one year 2000 other 0 (P07): average 1000
#guard (requiredServices {filingsYearOne := 0, filingsYearTwo := 2000, electedExemption := true, exemptionFormallyNoticed := true} == Requirement.minimumOnly)

-- one year 3000 other 0 (P07): average 1500
#guard (requiredServices {filingsYearOne := 3000, filingsYearTwo := 0, electedExemption := true, exemptionFormallyNoticed := true} == Requirement.fullServices)

-- small county, no election (P02 P07): exemption is elective
#guard (requiredServices {filingsYearOne := 100, filingsYearTwo := 100, electedExemption := false} == Requirement.fullServices)

-- small county, elected but not noticed (P08 P09): exemption must be formally noticed
#guard (requiredServices {filingsYearOne := 100, filingsYearTwo := 100, electedExemption := true, exemptionFormallyNoticed := false} == Requirement.fullServices)

-- zero filings, exempt (P07 P10): 0 average
#guard (requiredServices {filingsYearOne := 0, filingsYearTwo := 0, electedExemption := true, exemptionFormallyNoticed := true} == Requirement.minimumOnly)

-- large county, no election (P02): not eligible
#guard (requiredServices {filingsYearOne := 5000, filingsYearTwo := 6000} == Requirement.fullServices)

-- defaults (P02): no exemption elected
#guard (requiredServices {} == Requirement.fullServices)

end CaliforniaLaw.CCP.S116_940
