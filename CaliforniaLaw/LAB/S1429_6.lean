/-!
# Labor Code § 1429.6

Status: **passed**

## The law

Stats. 2024, Ch. 394, Sec. 3 (AB 2364, 2023-24 session). In force from 2025-01-01.

**P01** (a) The department shall contract with the University of California, Los Angeles Labor Center to conduct a study evaluating opportunities to improve worker safety and safeguard employment rights in the janitorial industry.

**P02** The University of California, Los Angeles Labor Center may subcontract, in whole or in part, the responsibility for conducting the study to another University of California Labor Center; the Labor Occupational Health Program, University of California, Berkeley; the University of California, San Francisco, Division of Occupational, Environmental, and Climate Medicine; the University of California, Berkeley, School of Public Health, Division of Environmental Health Sciences; or the California Center of Occupational and Environmental Health.

**P03** (b) The entity or entities with which a contract or subcontract is entered into pursuant to subdivision (a) shall conduct the study in the manner described in this section.

**P04** No later than May 1, 2026, the University of California, Los Angeles Labor Center and its subcontractors, if any, shall issue a report that includes, but is not limited to, all of the following:

**P05** (1) Typical production rates in the janitorial industry based on cleaning frequency and the type of public and private sector facility being cleaned.

**P06** The information shall be derived, in part and where available, from janitorial service contracts pertaining to the largest state and local government facilities, public university and community college facilities, and the largest commercial real estate and high-tech and biotech facilities in the following counties:

**P07** Alameda, Los Angeles, Orange, Sacramento, San Diego, San Mateo, and Santa Clara.

**P08** The names of the contracting
entity and the janitorial contractor may be omitted in the report.

**P09** (2) Production rates before, during, and after the COVID-19 public health emergency.

**P10** (3) Assessment of the risk of ergonomic and other injuries associated with cleaning frequencies and production rates.

**P11** (4) Analysis of California workers’ compensation data in the janitorial industry showing types of injury, frequency of reporting, and cost of treatment over the last 10 years.

**P12** (5) The prevalence of wage theft in the janitorial industry and how it impacts production rates and worker recruitment and retention.

**P13** (6) Whether production rates and the prevalence of wage theft differ between employers that are signatories to
collective bargaining agreements and those that are not.

**P14** (7) The impacts of gender, race, national origin, disability, and age on production rates and compliance with labor laws.

**P15** (c) No later than June 15, 2025, the department shall convene an advisory committee comprised of representatives from the department, the Division of Occupational Safety and Health, the Division of Workers’ Compensation, the Civil Rights Department, a recognized or certified collective bargaining agent that represents janitorial workers throughout the state, employers and labor management groups in the janitorial industry, the University of California, Los Angeles Labor Center, and other relevant subject matter experts to make recommendations regarding the scope of the study required pursuant to subdivision (b).

**P16** (d) If the advisory committee
does not issue recommendations regarding the scope of the study by August 15, 2025, the University of California, Los Angeles Labor Center and its subcontractors, if any, shall complete the study pursuant to the factors listed in subdivision (b) in a manner that best fulfills the purposes of this section.

**P17** (e) On or before May 15, 2026, the department shall forward the completed report described in subdivision (b) to the members of the advisory committee and the Chairs of the Assembly Committee on Labor and Employment and the Senate Committee on Labor, Public Employment and Retirement.

**P18** The report shall be submitted in compliance with Section 9795 of the Government Code.

**P19** (f) In conducting the study required pursuant to subdivision (b), the University of California, Los Angeles and any subcontractors shall consider and be guided by the recommendations of the advisory committee, if
any, only so long as the recommendations would not substantially increase the cost of the study or cause the report to be issued after the required submission date pursuant to subdivision (b).

**P20** (g) This section shall remain in effect only until January 1, 2027, and as of that date is repealed.
-/

/-!
## Choices made where the text is open

- P19 says the team follows recommendations "if any". I require the committee to have issued them by August 15, 2025 (the header's fact). Recommendations issued late are not covered; should they be?
- "Substantially increase the cost" and "cause the report to be issued after the required date" are taken from the header's yes/no facts; what counts as substantial is for a court or the department.
- sectionInEffect does not check the start date (2025-01-01); it is 1 for any date before 2027-01-01, per the header.
- Dates before January 1, 2025 (the in-force date): the section text only gives the repeal date, so whether sectionInEffect should be 1 before the start date is not settled by the words.
- Whether timely recommendations still bind once the section is repealed (date interplay with mustFollowRecommendations).
-/

/-!
## Points a checker marked as unclear or missing

- P19 says 'recommendations ..., if any' without a date. The code requires them to have been issued by August 15, 2025 (P16). Recommendations issued late are treated as not binding. P16's fallback supports that reading, but P19 alone does not state it.
- Not modelled: the report deadline of May 1, 2026 (P04), the report contents (P05-P14), committee convening by June 15, 2025 (P15), the department forwarding by May 15, 2026 (P17), and the permitted subcontractors (P02).
-/

namespace CaliforniaLaw.LAB.S1429_6

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 2025
  /-- Month, 1 to 12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- The janitorial study and advisory committee situation (P15-P20). -/
structure Case where
  /-- The date on which the question is asked (P20). -/
  today : Date := {}
  /-- True if the advisory committee issued recommendations on the study scope by August 15, 2025 (P16). -/
  committeeRecommendedByDeadline : Bool := false
  /-- True if following the recommendations would substantially increase the cost of the study (P19). -/
  recommendationsRaiseCostSubstantially : Bool := false
  /-- True if following the recommendations would cause the report to be issued after the required date (P19). -/
  recommendationsDelayReport : Bool := false
  deriving DecidableEq, Repr

/-- 1 if the section is still in effect on `today` (before January 1, 2027, P20), else 0. -/
/- "This section shall remain in effect only until January 1, 2027, and as of that date is repealed."
   In effect on every date before 2027-01-01; repealed on 2027-01-01 itself. -/
def sectionInEffect (c : Case) : Nat :=
  if c.today.year < 2027 then 1 else 0

/-- 1 if the study team must consider and be guided by the committee's recommendations: committeeRecommendedByDeadline and neither cost nor delay is triggered (P16, P19); else 0. Does not cover the content of the study. -/
/- "...shall consider and be guided by the recommendations of the advisory committee, if any, only so long as the recommendations would not substantially increase the cost of the study or cause the report to be issued after the required submission date" -/
def mustFollowRecommendations (c : Case) : Nat :=
  if c.committeeRecommendedByDeadline && !c.recommendationsRaiseCostSubstantially && !c.recommendationsDelayReport
  then 1 else 0

#guard sectionInEffect { today := { year := 2026, month := 12, day := 31 } } == 1
#guard sectionInEffect { today := { year := 2027, month := 1, day := 1 } } == 0
#guard sectionInEffect { today := { year := 2027, month := 1, day := 2 } } == 0
#guard sectionInEffect { today := { year := 2025, month := 1, day := 1 } } == 1
#guard sectionInEffect { today := { year := 2028, month := 6, day := 1 } } == 0
#guard sectionInEffect { } == 1
#guard mustFollowRecommendations { committeeRecommendedByDeadline := true } == 1
#guard mustFollowRecommendations { } == 0
#guard mustFollowRecommendations { committeeRecommendedByDeadline := true, recommendationsRaiseCostSubstantially := true } == 0
#guard mustFollowRecommendations { committeeRecommendedByDeadline := true, recommendationsDelayReport := true } == 0
#guard mustFollowRecommendations { committeeRecommendedByDeadline := true, recommendationsRaiseCostSubstantially := true, recommendationsDelayReport := true } == 0
#guard mustFollowRecommendations { recommendationsRaiseCostSubstantially := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- Dec 31 2026 in effect (P20): day before repeal
#guard (sectionInEffect {today := {year := 2026, month := 12, day := 31}} == 1)

-- Jan 1 2027 repealed (P20): repealed as of that date
#guard (sectionInEffect {today := {year := 2027, month := 1, day := 1}} == 0)

-- Jan 2 2027 repealed (P20): after repeal
#guard (sectionInEffect {today := {year := 2027, month := 1, day := 2}} == 0)

-- Dec 31 2027 repealed (P20): after repeal
#guard (sectionInEffect {today := {year := 2027, month := 12, day := 31}} == 0)

-- mid 2025 in effect (P20): before repeal
#guard (sectionInEffect {today := {year := 2025, month := 6, day := 15}} == 1)

-- May 1 2026 in effect (P20): before repeal
#guard (sectionInEffect {today := {year := 2026, month := 5, day := 1}} == 1)

-- 2030 repealed (P20): after repeal
#guard (sectionInEffect {today := {year := 2030, month := 3, day := 1}} == 0)

-- recommendations timely, no problems (P16 P19): must be guided
#guard (mustFollowRecommendations {committeeRecommendedByDeadline := true} == 1)

-- no timely recommendations (P16): none to follow
#guard (mustFollowRecommendations {} == 0)

-- timely but raise cost (P19): cost limit
#guard (mustFollowRecommendations {committeeRecommendedByDeadline := true, recommendationsRaiseCostSubstantially := true} == 0)

-- timely but delay report (P19): date limit
#guard (mustFollowRecommendations {committeeRecommendedByDeadline := true, recommendationsDelayReport := true} == 0)

-- timely, both problems (P19): both limits
#guard (mustFollowRecommendations {committeeRecommendedByDeadline := true, recommendationsRaiseCostSubstantially := true, recommendationsDelayReport := true} == 0)

-- not timely, cost problem (P16 P19): none timely
#guard (mustFollowRecommendations {recommendationsRaiseCostSubstantially := true} == 0)

end CaliforniaLaw.LAB.S1429_6
