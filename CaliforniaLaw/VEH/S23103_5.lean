/-!
# Vehicle Code § 23103.5

Status: **passed**

## The law

Stats. 2025, Ch. 689, Sec. 18 (AB 366, 2025-26 session). In force from 2026-01-01.

**P01** (a) If the prosecution agrees to a plea of guilty or nolo contendere to a charge of a violation of Section 23103 in satisfaction of, or as a substitute for, an original charge of a violation of Section 23152, the prosecution shall state for the record a factual basis for the satisfaction or substitution, including whether or not there had been consumption of an alcoholic beverage or ingestion or administration of a drug, or both, by the defendant in connection with the offense.

**P02** The statement shall set forth the facts that show whether or not there was a consumption of an alcoholic beverage or the ingestion or administration of a drug by the defendant in connection with the offense.

**P03** (b) The court shall advise the defendant, prior to the acceptance of the plea
offered pursuant to a factual statement pursuant to subdivision (a), of the consequences of a conviction of a violation of Section 23103 as set forth in subdivision (c).

**P04** (c) If the court accepts the defendant’s plea of guilty or nolo contendere to a charge of a violation of Section 23103 and the prosecutor’s statement under subdivision (a) states that there was consumption of an alcoholic beverage or the ingestion or administration of a drug by the defendant in connection with the offense, the resulting conviction shall be a prior offense for the purposes of Section 23540, 23546, 23550, 23560, 23566, or 23622, as specified in those sections.

**P05** (d) The court shall notify the Department of Motor Vehicles of each conviction of Section 23103 that is required under this section to be a prior offense for purposes of Section 23540, 23546, 23550, 23560, 23566, or 23622.

**P06** (e) Except as provided in paragraph (1) of subdivision (f), if the court places the defendant on probation for a conviction of Section 23103 that is required under this section to be a prior offense for purposes of Section 23540, 23546, 23550, 23560, 23566, or 23622, the court shall order the defendant to enroll in an alcohol and drug education program licensed under Chapter 9 (commencing with Section 11836) of Part 2 of Division 10.5 of the Health and Safety Code and complete, at a minimum, the educational component of that program, as a condition of probation.

**P07** If compelling circumstances exist that mitigate against including the education component in the order, the court may make an affirmative finding to that effect.

**P08** The court shall state the compelling circumstances and the affirmative finding on the record, and may, in these cases, exclude the educational component from the order.

**P09** (f) (1) If the court places on probation a defendant convicted of a violation of Section 23103 that is required under this section to be a prior offense for purposes of Section 23540, 23546, 23550, 23560, 23566, or 23622, and that offense occurred within 10 years of a separate conviction of a violation of Section 23103, as specified in this section, or within 10 years of a conviction of a violation of Section 23152 or 23153, the court shall order the defendant to participate for nine months or longer, as ordered by the court, in a program licensed under Chapter 9 (commencing with Section 11836) of Part 2 of Division 10.5 of the Health and Safety Code that consists of at least 60 hours of program activities, including education, group counseling, and individual interview sessions.

**P10** (2) The court shall revoke the person’s probation, except for good cause shown, for the failure to enroll in, participate in, or
complete a program specified in paragraph (1).

**P11** (g) Commencing January 1, 2019, the court may require a person convicted on or after January 1, 2019, of a violation of Section 23103, as described in this section, to install a functioning, certified ignition interlock device on any vehicle that the person operates and prohibit that person from operating a motor vehicle unless that vehicle is equipped with a functioning, certified ignition interlock device.

**P12** If the court orders the ignition interlock device restriction, the term shall be determined by the court for a period of at least three months, but no longer than the term specified in Section 23575.3 that would have applied to the defendant had the defendant instead been convicted of a violation
of Section 23152, from the date of conviction.

**P13** The court shall notify the Department of Motor Vehicles, as specified in subdivision (a) of Section 1803, of the terms of the restrictions in accordance with subdivision (a) of Section 1804.

**P14** The Department of Motor Vehicles shall place the restriction in the person’s records in the Department of Motor Vehicles.

**P15** A person who is required to install a functioning, certified ignition interlock device pursuant to this subdivision shall submit the “Verification of Installation” form described in paragraph (2) of subdivision (g) of Section 13386 and maintain the ignition interlock device as required under subdivision (f) of Section 23575.3.

**P16** The department shall monitor the installation and maintenance of the ignition interlock device installed pursuant to this subdivision.

**P17** (h) The Department of Motor Vehicles shall include in its annual report to the Legislature under Section 1821 an evaluation of the
effectiveness of the programs described in subdivisions (e) and (g) as to treating persons convicted of violating Section 23103.

**P18** (i) This section shall remain in effect only until January 1,
2033, and as of that date is repealed, unless a later enacted statute, that is enacted before January 1,
2033, deletes or extends that date.
-/

/-!
## Choices made where the text is open

- "A violation of Section 23103, as described in this section" in (g) is read as any accepted plea under (a); it could instead mean only a conviction that is a prior offense (with the consumption statement). Confirm.
- If the Section 23575.3 maximum is less than three months, (g) is contradictory ("at least three months, but no longer than ..."); the rule returns that maximum unchanged.
- (g) says the court "may" order the interlock; the rule gives only the maximum term it may order, not whether it will.
- In (f)(1), "separate conviction of Section 23103, as specified in this section" is taken as the single input withinTenYearsOfPriorConviction.
- The (e) educational-component order and the compelling-circumstances exception have no output in the header, so they are not modelled.
- The repeal on January 1, 2033 (P18) is not modelled; the section is treated as in force.
- Whether the ignition interlock in (g) is open to any Section 23103 conviction from a substituted plea ("as described in this section") or only to one that counts as a prior offense (statement says no consumption, or plea not accepted).
- A 23575.3 cap below three months (e.g. 0, 1 or 2): the minimum of three months is more than the cap, and the section does not say which wins.
- The statement says consumption and the plea was accepted, but the plea was not a substitution for a Section 23152 charge: it is unclear whether that counts as a "statement under subdivision (a)".
- The section is repealed January 1, 2033; there is no date field, so this is not tested.
-/

/-!
## Points a checker marked as unclear or missing

- P11 'a violation of Section 23103, as described in this section'. The code reads this as a plea accepted in substitution for a 23152 charge, without needing the consumption statement. Another reading would require it to be a P04 prior offense. Both are fair.
- there is no date field, so the P18 repeal on 2033-01-01 cannot be applied.
- the P12 minimum of 3 months is not modelled. If the 23575.3 term is under 3 months, maxInterlockMonths returns that smaller number with no conflict flagged.
- the (e) education-program order and its compelling-circumstances exclusion (P06-P08) have no output function. The courtFoundCompellingCircumstances field is unused.
-/

namespace CaliforniaLaw.VEH.S23103_5

/-- Facts about a plea to Section 23103 in place of Section 23152 (VEH 23103.5). Durations in months. -/
structure Case where
  /-- P01: the prosecution agreed to a guilty or nolo contendere plea to Section 23103 in satisfaction of or substitution for an original Section 23152 charge. -/
  pleaSubstitutedFor23152 : Bool := false
  /-- P04: the court accepted the plea. -/
  courtAcceptedPlea : Bool := false
  /-- P04: the prosecutor's statement said there was consumption of alcohol or ingestion or administration of a drug by the defendant in connection with the offense. -/
  statementSaysConsumption : Bool := false
  /-- P06: the court placed the defendant on probation for the conviction. -/
  placedOnProbation : Bool := false
  /-- P07-P08: compelling circumstances exist and the court made an affirmative finding on the record excluding the education component. -/
  courtFoundCompellingCircumstances : Bool := false
  /-- P09: the offense occurred within 10 years of a separate conviction of Section 23103 that counts as a prior under this section, or of a conviction of Section 23152 or 23153. -/
  withinTenYearsOfPriorConviction : Bool := false
  /-- P10: the defendant failed to enroll in, participate in, or complete the required program. -/
  failedProgram : Bool := false
  /-- P10: good cause was shown for that failure. -/
  goodCauseForFailure : Bool := false
  /-- P11: the person was convicted on or after January 1, 2019. -/
  convictedOnOrAfter2019 : Bool := true
  /-- P12: months of the longest ignition interlock term under Section 23575.3 that would have applied had the person been convicted of Section 23152. -/
  maxInterlockMonthsUnder23575_3 : Nat := 0
  deriving DecidableEq, Repr

/-- True if the conviction is a prior offense for Sections 23540, 23546, 23550, 23560, 23566 or 23622 (P04). -/
-- (c) "If the court accepts the defendant's plea of guilty or nolo contendere to a charge of a
-- violation of Section 23103 and the prosecutor's statement under subdivision (a) states that
-- there was consumption of an alcoholic beverage or the ingestion or administration of a drug by
-- the defendant in connection with the offense, the resulting conviction shall be a prior
-- offense ..."
-- (a) supplies the plea in satisfaction of or substitution for a Section 23152 charge.
def isPriorOffense (c : Case) : Bool :=
  c.pleaSubstitutedFor23152 && c.courtAcceptedPlea && c.statementSaysConsumption

/-- Minimum months of licensed program participation the court must order as a probation condition under (f)(1) (nine); 0 if (f)(1) does not apply. Does NOT cover the educational-component order in (e). -/
-- (f)(1) "If the court places on probation a defendant convicted of a violation of Section 23103
-- that is required under this section to be a prior offense ..., and that offense occurred
-- within 10 years of a separate conviction of a violation of Section 23103, as specified in this
-- section, or within 10 years of a conviction of a violation of Section 23152 or 23153, the court
-- shall order the defendant to participate for nine months or longer ... in a program ..."
def requiredProgramMonths (c : Case) : Nat :=
  if isPriorOffense c && c.placedOnProbation && c.withinTenYearsOfPriorConviction then 9 else 0

/-- True if the court must revoke probation (except for good cause) for failure to enroll in, participate in or complete the (f)(1) program (P10). -/
-- (f)(2) "The court shall revoke the person's probation, except for good cause shown, for the
-- failure to enroll in, participate in, or complete a program specified in paragraph (1)."
def mustRevokeProbation (c : Case) : Bool :=
  decide (0 < requiredProgramMonths c) && c.failedProgram && !c.goodCauseForFailure

/-- Maximum months of ignition interlock restriction the court may order under (g); 0 if the court may not order one under this section. -/
-- (g) "Commencing January 1, 2019, the court may require a person convicted on or after January
-- 1, 2019, of a violation of Section 23103, as described in this section, to install a
-- functioning, certified ignition interlock device ... the term shall be determined by the court
-- for a period of at least three months, but no longer than the term specified in Section
-- 23575.3 that would have applied ... had the defendant instead been convicted of a violation of
-- Section 23152".
-- Reading: "as described in this section" = plea accepted in substitution for 23152; the
-- consumption statement is not needed.
def maxInterlockMonths (c : Case) : Nat :=
  if c.pleaSubstitutedFor23152 && c.courtAcceptedPlea && c.convictedOnOrAfter2019
  then c.maxInterlockMonthsUnder23575_3 else 0

#guard isPriorOffense {} = false
#guard isPriorOffense { pleaSubstitutedFor23152 := true, courtAcceptedPlea := true, statementSaysConsumption := true } = true
#guard isPriorOffense { pleaSubstitutedFor23152 := true, courtAcceptedPlea := true, statementSaysConsumption := false } = false
#guard isPriorOffense { pleaSubstitutedFor23152 := true, courtAcceptedPlea := false, statementSaysConsumption := true } = false
#guard isPriorOffense { pleaSubstitutedFor23152 := false, courtAcceptedPlea := true, statementSaysConsumption := true } = false
#guard requiredProgramMonths { pleaSubstitutedFor23152 := true, courtAcceptedPlea := true, statementSaysConsumption := true, placedOnProbation := true, withinTenYearsOfPriorConviction := true } = 9
#guard requiredProgramMonths { pleaSubstitutedFor23152 := true, courtAcceptedPlea := true, statementSaysConsumption := true, placedOnProbation := true } = 0
#guard requiredProgramMonths { pleaSubstitutedFor23152 := true, courtAcceptedPlea := true, statementSaysConsumption := true, withinTenYearsOfPriorConviction := true } = 0
#guard requiredProgramMonths { pleaSubstitutedFor23152 := true, courtAcceptedPlea := true, placedOnProbation := true, withinTenYearsOfPriorConviction := true } = 0
#guard mustRevokeProbation { pleaSubstitutedFor23152 := true, courtAcceptedPlea := true, statementSaysConsumption := true, placedOnProbation := true, withinTenYearsOfPriorConviction := true, failedProgram := true } = true
#guard mustRevokeProbation { pleaSubstitutedFor23152 := true, courtAcceptedPlea := true, statementSaysConsumption := true, placedOnProbation := true, withinTenYearsOfPriorConviction := true, failedProgram := true, goodCauseForFailure := true } = false
#guard mustRevokeProbation { pleaSubstitutedFor23152 := true, courtAcceptedPlea := true, statementSaysConsumption := true, placedOnProbation := true, withinTenYearsOfPriorConviction := true } = false
#guard mustRevokeProbation { pleaSubstitutedFor23152 := true, courtAcceptedPlea := true, statementSaysConsumption := true, placedOnProbation := true, failedProgram := true } = false
#guard maxInterlockMonths { pleaSubstitutedFor23152 := true, courtAcceptedPlea := true, maxInterlockMonthsUnder23575_3 := 12 } = 12
#guard maxInterlockMonths { pleaSubstitutedFor23152 := true, courtAcceptedPlea := true, convictedOnOrAfter2019 := false, maxInterlockMonthsUnder23575_3 := 12 } = 0
#guard maxInterlockMonths { pleaSubstitutedFor23152 := true, courtAcceptedPlea := false, maxInterlockMonthsUnder23575_3 := 12 } = 0
#guard maxInterlockMonths { maxInterlockMonthsUnder23575_3 := 12 } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- prior offense: all elements (P01 P04): plea accepted and statement says consumption
#guard (isPriorOffense {pleaSubstitutedFor23152 := true, courtAcceptedPlea := true, statementSaysConsumption := true} == true)

-- plea not accepted (P04): court must accept the plea
#guard (isPriorOffense {pleaSubstitutedFor23152 := true, courtAcceptedPlea := false, statementSaysConsumption := true} == false)

-- statement says no consumption (P04): statement must say consumption
#guard (isPriorOffense {pleaSubstitutedFor23152 := true, courtAcceptedPlea := true, statementSaysConsumption := false} == false)

-- nothing (P04): no plea
#guard (isPriorOffense {} == false)

-- program: prior, probation, within 10 years (P09): nine months or longer
#guard (requiredProgramMonths {pleaSubstitutedFor23152 := true, courtAcceptedPlea := true, statementSaysConsumption := true, placedOnProbation := true, withinTenYearsOfPriorConviction := true} == 9)

-- program: not within 10 years (P09): (f)(1) needs a conviction within 10 years
#guard (requiredProgramMonths {pleaSubstitutedFor23152 := true, courtAcceptedPlea := true, statementSaysConsumption := true, placedOnProbation := true, withinTenYearsOfPriorConviction := false} == 0)

-- program: no probation (P09): (f)(1) applies only on probation
#guard (requiredProgramMonths {pleaSubstitutedFor23152 := true, courtAcceptedPlea := true, statementSaysConsumption := true, placedOnProbation := false, withinTenYearsOfPriorConviction := true} == 0)

-- program: not a prior offense (P04 P09): (f)(1) applies only to convictions that are priors
#guard (requiredProgramMonths {pleaSubstitutedFor23152 := true, courtAcceptedPlea := true, statementSaysConsumption := false, placedOnProbation := true, withinTenYearsOfPriorConviction := true} == 0)

-- program: compelling circumstances do not excuse (f) (P07 P08 P09): compelling-circumstances exclusion is only for the (e) educational component
#guard (requiredProgramMonths {pleaSubstitutedFor23152 := true, courtAcceptedPlea := true, statementSaysConsumption := true, placedOnProbation := true, withinTenYearsOfPriorConviction := true, courtFoundCompellingCircumstances := true} == 9)

-- revoke: failed, no good cause (P10): shall revoke for failure
#guard (mustRevokeProbation {pleaSubstitutedFor23152 := true, courtAcceptedPlea := true, statementSaysConsumption := true, placedOnProbation := true, withinTenYearsOfPriorConviction := true, failedProgram := true} == true)

-- revoke: good cause (P10): except for good cause shown
#guard (mustRevokeProbation {pleaSubstitutedFor23152 := true, courtAcceptedPlea := true, statementSaysConsumption := true, placedOnProbation := true, withinTenYearsOfPriorConviction := true, failedProgram := true, goodCauseForFailure := true} == false)

-- revoke: completed program (P10): no failure
#guard (mustRevokeProbation {pleaSubstitutedFor23152 := true, courtAcceptedPlea := true, statementSaysConsumption := true, placedOnProbation := true, withinTenYearsOfPriorConviction := true, failedProgram := false} == false)

-- revoke: (f)(1) program not required (P09 P10): P10 covers only the (f)(1) program
#guard (mustRevokeProbation {pleaSubstitutedFor23152 := true, courtAcceptedPlea := true, statementSaysConsumption := true, placedOnProbation := true, withinTenYearsOfPriorConviction := false, failedProgram := true} == false)

-- interlock max 12 (P11 P12): no longer than the 23575.3 term
#guard (maxInterlockMonths {pleaSubstitutedFor23152 := true, courtAcceptedPlea := true, statementSaysConsumption := true, maxInterlockMonthsUnder23575_3 := 12} == 12)

-- interlock max 24 (P12): cap is the 23575.3 term
#guard (maxInterlockMonths {pleaSubstitutedFor23152 := true, courtAcceptedPlea := true, statementSaysConsumption := true, maxInterlockMonthsUnder23575_3 := 24} == 24)

-- interlock max exactly 3 (P12): minimum 3 equals cap 3
#guard (maxInterlockMonths {pleaSubstitutedFor23152 := true, courtAcceptedPlea := true, statementSaysConsumption := true, maxInterlockMonthsUnder23575_3 := 3} == 3)

-- interlock: convicted before 2019 (P11): only persons convicted on or after Jan 1, 2019
#guard (maxInterlockMonths {pleaSubstitutedFor23152 := true, courtAcceptedPlea := true, statementSaysConsumption := true, convictedOnOrAfter2019 := false, maxInterlockMonthsUnder23575_3 := 12} == 0)

end CaliforniaLaw.VEH.S23103_5
