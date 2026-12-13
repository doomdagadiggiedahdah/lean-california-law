/-!
# Labor Code § 1164

Status: **passed**

## The law

Stats. 2023, Ch. 7, Sec. 16 (AB 113, 2023-24 session). In force from 2023-05-15.

**P01** (a) An agricultural employer or a labor organization certified as the exclusive bargaining agent of a bargaining unit of agricultural employees may file with the board, at any time following (1) 90 days after a renewed demand to bargain by an agricultural employer or a labor organization certified prior to January 1, 2003, which meets the conditions specified in Section 1164.11, (2) 90 days after an initial request to bargain by an agricultural employer or a labor organization certified after January 1, 2003, (3) 60 days after the board has certified the labor organization pursuant to subdivision (f) of Section 1156.3, or (4) 60 days after the board has dismissed a decertification petition upon a finding that the employer has unlawfully initiated, supported, sponsored, or assisted in the filing of a decertification petition a
declaration that the parties have failed to reach a collective bargaining agreement and a request that the board issue an order directing the parties to mandatory mediation and conciliation of their issues. “Agricultural employer,” for purposes of this chapter, means an agricultural employer, as defined in subdivision (c) of Section 1140.4, who has employed or engaged 25 or more agricultural employees during any calendar week in the year preceding the filing of a declaration pursuant to this subdivision.

**P02** (b) Upon receipt of a declaration pursuant to subdivision (a), the board shall immediately issue an order directing the parties to mandatory mediation and conciliation of their issues.

**P03** The board shall request from the California State Mediation and Conciliation Service a list of nine mediators who have experience in labor mediation.

**P04** The California State Mediation and Conciliation Service may include names chosen from its own mediators, or from
a list of names supplied by the American Arbitration Association or the Federal Mediation Service.

**P05** The parties shall select a mediator from the list within seven days of receipt of the list.

**P06** If the parties cannot agree on a mediator, they shall strike names from the list until a mediator is chosen by process of elimination.

**P07** If a party refuses to participate in selecting a mediator, the other party may choose a mediator from the list.

**P08** The costs of mediation and conciliation shall be borne equally by the parties.

**P09** (c) Upon appointment, the mediator shall immediately schedule meetings at a time and location reasonably accessible to the parties.

**P10** Mediation shall proceed for a period of 30 days.

**P11** Upon expiration of the 30-day period, if the parties do not resolve the issues to their mutual satisfaction, the mediator shall certify that the mediation process has been exhausted.

**P12** Upon mutual agreement of the parties, the mediator may extend the mediation
period for an additional 30 days.

**P13** (d) Within 21 days, the mediator shall file a report with the board that resolves all of the issues between the parties and establishes the final terms of a collective bargaining agreement, including all issues subject to mediation and all issues resolved by the parties prior to the certification of the exhaustion of the mediation process.

**P14** The report shall also include a statement of the entire economic value of the collective bargaining agreement as determined by stipulation of the parties or by the mediator.

**P15** With respect to any issues in dispute between the parties, the report shall include the basis for the mediator’s determination.

**P16** The mediator’s determination shall be supported by the record.

**P17** (e) In resolving the issues in dispute, the
mediator may consider those factors commonly considered in similar proceedings, including:

**P18** (1) The stipulations of the parties.

**P19** (2) The financial condition of the employer and its ability to meet the costs of the contract in those instances where the employer claims an inability to meet the union’s wage and benefit demands.

**P20** (3) The corresponding wages, benefits, and terms and conditions of employment in other collective bargaining agreements covering similar agricultural operations with similar labor requirements.

**P21** (4) The corresponding wages, benefits, and terms and conditions of employment prevailing in comparable firms or industries in geographical areas with similar economic conditions, taking into account the size of the employer, the skills,
experience, and training required of the employees, and the difficulty and nature of the work performed.

**P22** (5) The average consumer prices for goods and services according to the California Consumer Price Index, and the overall cost of living, in the area where the work is performed.
-/

/-!
## Choices made where the text is open

- "At any time following 90 days after" / "60 days after": read as the filing allowed once the full 90 (or 60) days have elapsed, so day 90 (or 60) itself is allowed. It could mean only from day 91 (or 61).
- The 25-employee definition of "agricultural employer" is applied to the employer in every filing, including filings by a labor organization, since the definition is stated "for purposes of this chapter".
- The statement that the section's triggers (1) and (2) depend on when the labor organization was certified (before or after January 1, 2003) is taken as already reflected in the trigger kind; the exact date "January 1, 2003" itself falls in neither group in the text.
- P13: the 21-day period for the mediator's report has no stated start ("Within 21 days"); this is left open. Possibly it runs from the certification of exhaustion.
- P16: "supported by the record" is left to review, not modelled.
- P12: the extension needs agreement of "the parties" and the mediator "may" extend; the model treats party agreement alone as enough for 60 days, and does not limit the number of extensions.
- Filing on exactly day 90 (or day 60): "at any time following 90 days after" could include or exclude the 90th day.
- A certified labor organization filing against an employer with fewer than 25 agricultural employees: whether the 25-employee definition limits union filings.
-/

/-!
## Points a checker marked as unclear or missing

- 'at any time following 90 days after' is read as daysSince >= threshold; daysSince > threshold is also arguable.
- trigger kind (1)'s requirements (certification before 2003-01-01 and the Section 1164.11 conditions) and kind (2)'s (certification after 2003-01-01) are assumed by the kind label; the date of certification is not a fact, so the 2003 split cannot be checked.
- the mediator's extension under P12 is discretionary ('may'), but maxMediationDays treats mutual agreement as giving 60 days. That is fair as a maximum.
-/

namespace CaliforniaLaw.LAB.S1164

/-- Which event starts the waiting period before a declaration may be filed (P01). -/
inductive TriggerKind where
  /-- (1) Renewed demand to bargain by an agricultural employer or a labor organization certified before 2003-01-01, meeting the conditions of Section 1164.11; 90 days. -/
  | renewedDemandPre2003
  /-- (2) Initial request to bargain by an agricultural employer or a labor organization certified after 2003-01-01; 90 days. -/
  | initialRequestPost2003
  /-- (3) Board certified the labor organization under Section 1156.3(f); 60 days. -/
  | boardCertified
  /-- (4) Board dismissed a decertification petition on finding the employer unlawfully initiated, supported, sponsored or assisted it; 60 days. -/
  | decertDismissedEmployerAssisted
  deriving DecidableEq, Repr

/-- One triggering event and time elapsed (P01). -/
structure Trigger where
  /-- Kind of event. -/
  kind : TriggerKind := .initialRequestPost2003
  /-- Whole days elapsed since the event up to the filing. -/
  daysSince : Nat := 0
  deriving DecidableEq, Repr

/-- Facts about one filing of a declaration of failure to reach agreement (P01-P13). -/
structure Case where
  /-- The filer is an agricultural employer (true) rather than a certified exclusive bargaining agent labor organization (false) (P01). -/
  filerIsEmployer : Bool := true
  /-- If the filer is a labor organization: it is certified as exclusive bargaining agent of a bargaining unit of agricultural employees (P01). -/
  filerUnionCertified : Bool := true
  /-- The employer is an agricultural employer as defined in Section 1140.4(c) (P01). Decided by that section. -/
  employerIs1140_4cAgEmployer : Bool := true
  /-- Largest number of agricultural employees employed or engaged during any calendar week in the year preceding the filing (P01; 25 or more required). -/
  maxAgEmployeesAnyWeekPriorYear : Nat := 0
  /-- Triggering events that have occurred (P01). -/
  triggers : List Trigger := []
  /-- The parties mutually agree to extend mediation (P12). -/
  partiesAgreeToExtend : Bool := false
  deriving DecidableEq, Repr

/- P01: "(1) 90 days after a renewed demand ..., (2) 90 days after an initial request ..., (3) 60 days after
   the board has certified ..., or (4) 60 days after the board has dismissed a decertification petition ..." -/
def thresholdDays : TriggerKind → Nat
  | .renewedDemandPre2003 => 90
  | .initialRequestPost2003 => 90
  | .boardCertified => 60
  | .decertDismissedEmployerAssisted => 60

/- P01: "at any time following" the waiting period; read as the waiting days having fully elapsed
   (daysSince at least the threshold). -/
def triggerElapsed (t : Trigger) : Bool := decide (thresholdDays t.kind ≤ t.daysSince)

/-- True when the declaration may be filed with the board under subdivision (a): the filer qualifies, the employer meets the 25-employee definition, and some trigger's waiting period (90 or 60 days by kind) has elapsed. Does not cover what the board then does. -/
/- P01: "An agricultural employer or a labor organization certified as the exclusive bargaining agent of a
   bargaining unit of agricultural employees may file with the board, at any time following [one of the four
   waiting periods] a declaration that the parties have failed to reach a collective bargaining agreement ...
   'Agricultural employer,' for purposes of this chapter, means an agricultural employer, as defined in
   subdivision (c) of Section 1140.4, who has employed or engaged 25 or more agricultural employees during
   any calendar week in the year preceding the filing of a declaration". -/
def mayFileDeclaration (c : Case) : Bool :=
  (c.filerIsEmployer || c.filerUnionCertified) && c.employerIs1140_4cAgEmployer &&
    decide (25 ≤ c.maxAgEmployeesAnyWeekPriorYear) && c.triggers.any triggerElapsed

/-- Maximum days the mediation period may run: 30, or 60 if the parties mutually agree to the 30-day extension (P10, P12). Does not cover the 21-day report period (P13). -/
/- P10: "Mediation shall proceed for a period of 30 days."
   P12: "Upon mutual agreement of the parties, the mediator may extend the mediation period for an
   additional 30 days." -/
def maxMediationDays (c : Case) : Nat :=
  if c.partiesAgreeToExtend then 60 else 30

#guard mayFileDeclaration { maxAgEmployeesAnyWeekPriorYear := 25, triggers := [{ kind := .initialRequestPost2003, daysSince := 90 }] } == true
#guard mayFileDeclaration { maxAgEmployeesAnyWeekPriorYear := 25, triggers := [{ kind := .initialRequestPost2003, daysSince := 89 }] } == false
#guard mayFileDeclaration { maxAgEmployeesAnyWeekPriorYear := 25, triggers := [{ kind := .renewedDemandPre2003, daysSince := 89 }] } == false
#guard mayFileDeclaration { maxAgEmployeesAnyWeekPriorYear := 25, triggers := [{ kind := .boardCertified, daysSince := 60 }] } == true
#guard mayFileDeclaration { maxAgEmployeesAnyWeekPriorYear := 25, triggers := [{ kind := .boardCertified, daysSince := 59 }] } == false
#guard mayFileDeclaration { maxAgEmployeesAnyWeekPriorYear := 25, triggers := [{ kind := .decertDismissedEmployerAssisted, daysSince := 60 }] } == true
#guard mayFileDeclaration { maxAgEmployeesAnyWeekPriorYear := 25, triggers := [{ kind := .decertDismissedEmployerAssisted, daysSince := 59 }] } == false
#guard mayFileDeclaration { maxAgEmployeesAnyWeekPriorYear := 24, triggers := [{ kind := .boardCertified, daysSince := 60 }] } == false
#guard mayFileDeclaration { maxAgEmployeesAnyWeekPriorYear := 25, triggers := [] } == false
#guard mayFileDeclaration { maxAgEmployeesAnyWeekPriorYear := 25, employerIs1140_4cAgEmployer := false, triggers := [{ kind := .boardCertified, daysSince := 60 }] } == false
#guard mayFileDeclaration { filerIsEmployer := false, filerUnionCertified := false, maxAgEmployeesAnyWeekPriorYear := 25, triggers := [{ kind := .boardCertified, daysSince := 60 }] } == false
#guard mayFileDeclaration { filerIsEmployer := false, maxAgEmployeesAnyWeekPriorYear := 25, triggers := [{ kind := .boardCertified, daysSince := 60 }] } == true
#guard mayFileDeclaration { maxAgEmployeesAnyWeekPriorYear := 30, triggers := [{ kind := .boardCertified, daysSince := 10 }, { kind := .initialRequestPost2003, daysSince := 95 }] } == true
#guard maxMediationDays {} == 30
#guard maxMediationDays { partiesAgreeToExtend := true } == 60

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- employer, 25 employees, initial request 91 days (P01): exactly 25 employees, past 90 days
#guard (mayFileDeclaration {maxAgEmployeesAnyWeekPriorYear := 25, triggers := [{kind := .initialRequestPost2003, daysSince := 91}]} == true)

-- 24 employees (P01): fewer than 25
#guard (mayFileDeclaration {maxAgEmployeesAnyWeekPriorYear := 24, triggers := [{kind := .initialRequestPost2003, daysSince := 91}]} == false)

-- 26 employees (P01): over 25
#guard (mayFileDeclaration {maxAgEmployeesAnyWeekPriorYear := 26, triggers := [{kind := .initialRequestPost2003, daysSince := 200}]} == true)

-- initial request 89 days (P01): 90 days not yet passed
#guard (mayFileDeclaration {maxAgEmployeesAnyWeekPriorYear := 30, triggers := [{kind := .initialRequestPost2003, daysSince := 89}]} == false)

-- renewed demand 91 days (P01): 90-day trigger passed
#guard (mayFileDeclaration {maxAgEmployeesAnyWeekPriorYear := 30, triggers := [{kind := .renewedDemandPre2003, daysSince := 91}]} == true)

-- renewed demand 89 days (P01): not 90 days
#guard (mayFileDeclaration {maxAgEmployeesAnyWeekPriorYear := 30, triggers := [{kind := .renewedDemandPre2003, daysSince := 89}]} == false)

-- renewed demand 61 days (P01): renewed demand needs 90 days, not 60
#guard (mayFileDeclaration {maxAgEmployeesAnyWeekPriorYear := 30, triggers := [{kind := .renewedDemandPre2003, daysSince := 61}]} == false)

-- board certified 61 days (P01): 60 days passed
#guard (mayFileDeclaration {maxAgEmployeesAnyWeekPriorYear := 30, triggers := [{kind := .boardCertified, daysSince := 61}]} == true)

-- board certified 59 days (P01): 60 days not passed
#guard (mayFileDeclaration {maxAgEmployeesAnyWeekPriorYear := 30, triggers := [{kind := .boardCertified, daysSince := 59}]} == false)

-- decert dismissed 61 days (P01): 60 days passed
#guard (mayFileDeclaration {maxAgEmployeesAnyWeekPriorYear := 30, triggers := [{kind := .decertDismissedEmployerAssisted, daysSince := 61}]} == true)

-- decert dismissed 59 days (P01): 60 days not passed
#guard (mayFileDeclaration {maxAgEmployeesAnyWeekPriorYear := 30, triggers := [{kind := .decertDismissedEmployerAssisted, daysSince := 59}]} == false)

-- no triggers (P01): no triggering event
#guard (mayFileDeclaration {maxAgEmployeesAnyWeekPriorYear := 30, triggers := []} == false)

-- one trigger met among several (P01): any one trigger suffices
#guard (mayFileDeclaration {maxAgEmployeesAnyWeekPriorYear := 30, triggers := [{kind := .boardCertified, daysSince := 59}, {kind := .initialRequestPost2003, daysSince := 120}]} == true)

-- certified union files (P01): certified labor organization may file
#guard (mayFileDeclaration {filerIsEmployer := false, filerUnionCertified := true, maxAgEmployeesAnyWeekPriorYear := 30, triggers := [{kind := .boardCertified, daysSince := 61}]} == true)

-- uncertified union (P01): union must be certified
#guard (mayFileDeclaration {filerIsEmployer := false, filerUnionCertified := false, maxAgEmployeesAnyWeekPriorYear := 30, triggers := [{kind := .boardCertified, daysSince := 61}]} == false)

-- not 1140.4(c) employer (P01): definition requires 1140.4(c) employer
#guard (mayFileDeclaration {employerIs1140_4cAgEmployer := false, maxAgEmployeesAnyWeekPriorYear := 30, triggers := [{kind := .initialRequestPost2003, daysSince := 120}]} == false)

-- mediation default (P10): 30 days
#guard (maxMediationDays {} == 30)

-- mediation extended (P10 P12): 30 + 30
#guard (maxMediationDays {partiesAgreeToExtend := true} == 60)

end CaliforniaLaw.LAB.S1164
