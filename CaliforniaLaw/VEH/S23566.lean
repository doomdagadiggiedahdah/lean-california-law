/-!
# Vehicle Code § 23566

Status: **passed**

## The law

Stats. 2010, Ch. 301, Sec. 6 (AB 1601, 2009-10 session). In force from 2011-01-01.

**P01** (a) If a person is convicted of a violation of Section 23153 and the offense occurred within 10 years of two or more separate violations of Section 23103, as specified in Section 23103.5, or Section 23152 or 23153, or any combination of these violations, that resulted in convictions, that person shall be punished by imprisonment in the state prison for a term of two, three, or four years and by a fine of
not less than one thousand fifteen dollars ($1,015) nor more than five thousand dollars ($5,000).

**P02** The person’s privilege to operate a motor vehicle shall be revoked by the Department of Motor Vehicles pursuant to paragraph (6) of subdivision (a) of Section 13352.

**P03** The court shall require the person to surrender the driver’s license to the court in accordance with Section 13550.

**P04** (b) If a person is convicted of a violation of Section 23153, and the act or neglect proximately causes great bodily injury, as defined in Section 12022.7 of the Penal Code, to any person other than the driver, and the offense occurred within 10 years of two or more separate violations of Section 23103, as specified in Section 23103.5, or Section 23152 or 23153, or any combination of these violations, that resulted in convictions, that person shall be punished by imprisonment in the state prison for a term of two, three, or four years and by a fine of not less than one
thousand fifteen dollars ($1,015) nor more than five thousand dollars ($5,000).

**P05** The person’s privilege to operate a motor vehicle shall be revoked by the Department of Motor Vehicles pursuant to paragraph (6) of subdivision (a) of Section 13352.

**P06** The court shall require the person to surrender the driver’s license to the court in accordance with Section 13550.

**P07** (c) If a person is convicted under subdivision (b), and the offense for which the person is convicted occurred within 10 years of four or more separate violations of Section 23103, as specified in Section 23103.5, or Section 23152 or 23153, or any combination of these violations, that resulted in convictions, that person shall, in addition and consecutive to the sentences imposed under subdivision (b), be punished by an additional term of imprisonment in the state prison for three years.

**P08** The enhancement allegation provided in this subdivision
shall be pleaded and proved as provided by law.

**P09** (d) A person convicted of Section 23153 punishable under this section shall be designated as a habitual traffic offender for a period of three years, subsequent to the conviction.

**P10** The person shall be advised of this designation pursuant to subdivision (b) of Section 13350.

**P11** (e) A person confined in state prison under this section shall be ordered by the court to participate in an alcohol or drug program, or both, that is available at the prison during the person’s confinement.

**P12** Completion of an alcohol or drug program under this section does not meet the program completion requirement of paragraph (6) of subdivision (a) of Section 13352, unless the drug or alcohol program is licensed under Section 11836 of the Health and Safety Code, or is a program specified in Section 8001 of the Penal Code.
-/

/-!
## Choices made where the text is open

- Subdivision (a) already covers anyone convicted of 23153 with two or more priors, so (b) adds no extra term. I treat (a) and (b) as one 2-4 year term, not two. Is that right?
- The (c) enhancement says "convicted under subdivision (b)" and four or more priors; I require great bodily injury, 4+ priors, and pleaded and proved.
- The header gives only a count of priors within 10 years of the current offense, so the 10-year computation is not checked here.
- Is the (c) enhancement the full three years in every case, or can the court reduce it? The text says "three years", so I use 3.
-/

/-!
## Points a checker marked as unclear or missing

- The code applies the (c) three-year enhancement only when enhancementPleadedAndProved is true. P08 requires the allegation to be pleaded and proved, so this is a fair way to model it.
- The maximum fine ($5,000), revocation (P02, P05), license surrender (P03, P06), the advisement (P10), and the prison program rules (P11, P12) are not computed.
-/

namespace CaliforniaLaw.VEH.S23566

/-- A person being sentenced. -/
structure Case where
  /-- Convicted of a violation of Section 23153 (P01). -/
  convictedOf23153 : Bool := false
  /-- Number of separate prior violations of Section 23103 (as specified in 23103.5), 23152 or 23153, resulting in convictions, with the current offense within 10 years of them (P01, P07). -/
  priorConvictionsWithin10Years : Nat := 0
  /-- The act or neglect proximately caused great bodily injury (Penal Code 12022.7) to a person other than the driver (P04). -/
  greatBodilyInjuryToOther : Bool := false
  /-- The subdivision (c) enhancement was pleaded and proved as provided by law (P08). -/
  enhancementPleadedAndProved : Bool := false
  deriving DecidableEq, Repr

/- (a) "convicted of a violation of Section 23153 and the offense occurred within 10 years of two or more separate
   violations ... that resulted in convictions". -/
def subdivisionA (c : Case) : Bool :=
  c.convictedOf23153 && Nat.ble 2 c.priorConvictionsWithin10Years

/- (b) "convicted of a violation of Section 23153, and the act or neglect proximately causes great bodily injury ...
   to any person other than the driver, and the offense occurred within 10 years of two or more separate violations". -/
def subdivisionB (c : Case) : Bool :=
  subdivisionA c && c.greatBodilyInjuryToOther

/- (c) "If a person is convicted under subdivision (b), and ... within 10 years of four or more separate violations
   ..., that person shall, in addition and consecutive ..., be punished by an additional term ... of three years.
   The enhancement allegation ... shall be pleaded and proved as provided by law." -/
def subdivisionC (c : Case) : Bool :=
  subdivisionB c && Nat.ble 4 c.priorConvictionsWithin10Years && c.enhancementPleadedAndProved

/-- Minimum total state prison term in years: 2 if subdivision (a) or (b) applies, plus 3 if the (c) enhancement applies (P01, P04, P07); 0 if none apply. Does not cover fines, revocation or program duties. -/
/- "a term of two, three, or four years" for (a) or (b) (one term, since (b) cases also meet (a)); (c) adds three years. -/
def minPrisonYears (c : Case) : Nat :=
  (if subdivisionA c || subdivisionB c then 2 else 0) + (if subdivisionC c then 3 else 0)

/-- Maximum total state prison term in years: 4 if (a) or (b) applies, plus 3 if the (c) enhancement applies (consecutive; requires conviction under (b), 4 or more priors, pleaded and proved) (P01, P04, P07, P08); 0 if none apply. -/
def maxPrisonYears (c : Case) : Nat :=
  (if subdivisionA c || subdivisionB c then 4 else 0) + (if subdivisionC c then 3 else 0)

/-- Minimum fine in cents ($1,015 = 101500) if (a) or (b) applies (P01, P04); 0 if neither applies. -/
/- "a fine of not less than one thousand fifteen dollars ($1,015)" -/
def minFineCents (c : Case) : Nat :=
  if subdivisionA c || subdivisionB c then 101500 else 0

/-- Years of habitual traffic offender designation after conviction: 3 if the person is convicted of 23153 and punishable under this section (P09); 0 otherwise. -/
/- (d) "A person convicted of Section 23153 punishable under this section shall be designated as a habitual traffic
   offender for a period of three years, subsequent to the conviction." -/
def habitualOffenderYears (c : Case) : Nat :=
  if c.convictedOf23153 && (subdivisionA c || subdivisionB c) then 3 else 0

#guard minPrisonYears {} == 0
#guard minPrisonYears { convictedOf23153 := true, priorConvictionsWithin10Years := 1 } == 0
#guard minPrisonYears { convictedOf23153 := true, priorConvictionsWithin10Years := 2 } == 2
#guard maxPrisonYears { convictedOf23153 := true, priorConvictionsWithin10Years := 2 } == 4
#guard maxPrisonYears { convictedOf23153 := true, priorConvictionsWithin10Years := 2, greatBodilyInjuryToOther := true } == 4
#guard maxPrisonYears { convictedOf23153 := true, priorConvictionsWithin10Years := 4, greatBodilyInjuryToOther := true, enhancementPleadedAndProved := true } == 7
#guard minPrisonYears { convictedOf23153 := true, priorConvictionsWithin10Years := 4, greatBodilyInjuryToOther := true, enhancementPleadedAndProved := true } == 5
#guard maxPrisonYears { convictedOf23153 := true, priorConvictionsWithin10Years := 3, greatBodilyInjuryToOther := true, enhancementPleadedAndProved := true } == 4
#guard maxPrisonYears { convictedOf23153 := true, priorConvictionsWithin10Years := 4, greatBodilyInjuryToOther := true, enhancementPleadedAndProved := false } == 4
#guard maxPrisonYears { convictedOf23153 := true, priorConvictionsWithin10Years := 4, greatBodilyInjuryToOther := false, enhancementPleadedAndProved := true } == 4
#guard minFineCents { convictedOf23153 := true, priorConvictionsWithin10Years := 2 } == 101500
#guard minFineCents { convictedOf23153 := false, priorConvictionsWithin10Years := 2 } == 0
#guard habitualOffenderYears { convictedOf23153 := true, priorConvictionsWithin10Years := 2 } == 3
#guard habitualOffenderYears { convictedOf23153 := true, priorConvictionsWithin10Years := 1 } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- (a) two priors: min 2 (P01): two or more priors: two, three, or four years
#guard (minPrisonYears {convictedOf23153 := true, priorConvictionsWithin10Years := 2} == 2)

-- (a) two priors: max 4 (P01): upper term four years
#guard (maxPrisonYears {convictedOf23153 := true, priorConvictionsWithin10Years := 2} == 4)

-- one prior: no term (P01): needs two or more priors
#guard (minPrisonYears {convictedOf23153 := true, priorConvictionsWithin10Years := 1} == 0 && maxPrisonYears {convictedOf23153 := true, priorConvictionsWithin10Years := 1} == 0)

-- three priors: (a) applies (P01): more than two priors
#guard (maxPrisonYears {convictedOf23153 := true, priorConvictionsWithin10Years := 3} == 4)

-- not convicted of 23153 (P01): section applies only on a 23153 conviction
#guard (maxPrisonYears {convictedOf23153 := false, priorConvictionsWithin10Years := 5, greatBodilyInjuryToOther := true, enhancementPleadedAndProved := true} == 0)

-- (b) GBI, two priors (P04): (b) same two-to-four range
#guard (minPrisonYears {convictedOf23153 := true, priorConvictionsWithin10Years := 2, greatBodilyInjuryToOther := true} == 2 && maxPrisonYears {convictedOf23153 := true, priorConvictionsWithin10Years := 2, greatBodilyInjuryToOther := true} == 4)

-- (c) GBI, four priors, pleaded and proved: min (P04 P07 P08): 2 + consecutive 3
#guard (minPrisonYears {convictedOf23153 := true, priorConvictionsWithin10Years := 4, greatBodilyInjuryToOther := true, enhancementPleadedAndProved := true} == 5)

-- (c) GBI, four priors, pleaded and proved: max (P04 P07 P08): 4 + consecutive 3
#guard (maxPrisonYears {convictedOf23153 := true, priorConvictionsWithin10Years := 4, greatBodilyInjuryToOther := true, enhancementPleadedAndProved := true} == 7)

-- (c) five priors (P07): four or more priors
#guard (maxPrisonYears {convictedOf23153 := true, priorConvictionsWithin10Years := 5, greatBodilyInjuryToOther := true, enhancementPleadedAndProved := true} == 7)

-- three priors: no enhancement (P07): enhancement needs four or more
#guard (maxPrisonYears {convictedOf23153 := true, priorConvictionsWithin10Years := 3, greatBodilyInjuryToOther := true, enhancementPleadedAndProved := true} == 4)

-- four priors, not pleaded and proved (P07 P08): enhancement must be pleaded and proved
#guard (minPrisonYears {convictedOf23153 := true, priorConvictionsWithin10Years := 4, greatBodilyInjuryToOther := true, enhancementPleadedAndProved := false} == 2 && maxPrisonYears {convictedOf23153 := true, priorConvictionsWithin10Years := 4, greatBodilyInjuryToOther := true, enhancementPleadedAndProved := false} == 4)

-- four priors, no GBI (P01 P07): enhancement only for conviction under (b)
#guard (maxPrisonYears {convictedOf23153 := true, priorConvictionsWithin10Years := 4, greatBodilyInjuryToOther := false, enhancementPleadedAndProved := true} == 4)

-- fine minimum applies (P01): not less than $1,015
#guard (minFineCents {convictedOf23153 := true, priorConvictionsWithin10Years := 2} == 101500)

-- fine minimum under (b) (P04): same $1,015 minimum
#guard (minFineCents {convictedOf23153 := true, priorConvictionsWithin10Years := 4, greatBodilyInjuryToOther := true, enhancementPleadedAndProved := true} == 101500)

-- no fine with one prior (P01): section does not apply
#guard (minFineCents {convictedOf23153 := true, priorConvictionsWithin10Years := 1} == 0)

-- habitual offender 3 years (P09): convicted of 23153 punishable under this section
#guard (habitualOffenderYears {convictedOf23153 := true, priorConvictionsWithin10Years := 2} == 3)

-- no habitual designation with one prior (P09): not punishable under this section
#guard (habitualOffenderYears {convictedOf23153 := true, priorConvictionsWithin10Years := 1} == 0)

-- no habitual designation without 23153 (P09): needs a 23153 conviction
#guard (habitualOffenderYears {convictedOf23153 := false, priorConvictionsWithin10Years := 3} == 0)

end CaliforniaLaw.VEH.S23566
