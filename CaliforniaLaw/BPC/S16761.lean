/-!
# Business and Professions Code § 16761

Status: **passed**

## The law

Stats. 1983, Ch. 1069, Sec. 3. In force from between 1983-01-01 and 1985-01-01 (exact day not in files).

**P01** The court may award, pursuant to a motion by a person who has recovered damages pursuant to Section 16750, or by the Attorney General who has secured monetary relief pursuant to Section 16760, interest on actual damages at the rate of 10 percent per annum for the period beginning on the date of service of such person’s or the Attorney General’s complaint setting forth a claim for violation of this chapter and ending on the date of judgment, or for any shorter period therein, if the court finds that the award of interest for such period is just in the circumstances.

**P02** In determining whether an award of interest under this section for any period is just in the circumstances, the court shall consider only the following:

**P03** (a) Whether the person, the Attorney General, or the opposing party, or the representative of any of those parties, made motions or asserted claims or defenses so lacking in merit as to show that the party or representative acted intentionally for delay, or otherwise acted in bad faith.

**P04** (b) Whether, in the course of the action involved, the person, the Attorney General, or the opposing party, or the representative of any of those parties, violated any applicable rule, statute, or court order providing for sanctions for dilatory behavior or otherwise providing for expeditious proceedings.

**P05** (c) Whether the person, the Attorney General, or the opposing party, or the representative of any of those parties, engaged in conduct primarily for the purpose of delaying the litigation or increasing the cost thereof.
-/

/-!
## Choices made where the text is open

- Interest is computed on actual damages (not trebled damages) as simple interest, 365-day year, rounded down once at the end (damages * days / 3650), as the header directs.
- The days the court finds just are capped at the days from service to judgment, in case the input exceeds it.
- Whether a period is "just in the circumstances" (P02-P05) is a court judgment; the three factor flags do not change the maximum.
- Whether a party may be both the movant and the delaying party, and how that affects the "just" finding, is left to the court.
- Results where rounding at intermediate steps (e.g. taking 10% first, then prorating by days) could change the rounded-down total; I avoided such values. The section gives no rounding rule.
- daysCourtFindsJust larger than daysServiceToJudgment: the section caps the period at service-to-judgment, but the header says the input is at most that, so the result is undefined.
-/

/-!
## Points a checker marked as unclear or missing

- The section does not say simple interest, a 365-day year, or rounding down. The code picks simple interest, divides by 3650, and rounds down once, which are fair choices.
- motionMade combines 'a motion was made' with 'the movant is an eligible person or the AG'. The P02-P05 factors are recorded but not used in the calculation, which is consistent with the function computing only a maximum.
-/

namespace CaliforniaLaw.BPC.S16761

/-- Facts about a prejudgment interest motion on antitrust damages. -/
structure Case where
  /-- A motion for interest was made by a person who recovered damages under Section 16750, or by the Attorney General who secured monetary relief under Section 16760 (P01). -/
  motionMade : Bool := true
  /-- Actual damages recovered, in cents (P01). -/
  actualDamagesCents : Nat := 0
  /-- Days from service of the complaint setting forth a claim for violation of this chapter to the date of judgment (P01). -/
  daysServiceToJudgment : Nat := 0
  /-- Days within that period for which the court finds an award of interest just in the circumstances; at most daysServiceToJudgment (P01-P02). 0 if the court finds none just. -/
  daysCourtFindsJust : Nat := 0
  /-- A party or representative made meritless motions or claims showing intentional delay or bad faith (P03). Consideration only. -/
  badFaithOrMeritless : Bool := false
  /-- A party or representative violated a rule, statute or order on sanctions for dilatory behavior (P04). Consideration only. -/
  violatedDilatoryRules : Bool := false
  /-- A party or representative acted primarily to delay or raise litigation cost (P05). Consideration only. -/
  conductToDelay : Bool := false
  deriving DecidableEq, Repr

/-- The maximum interest in cents the court may award: 10 percent per annum simple interest on actual damages for daysCourtFindsJust days (use a 365-day year, rounding down). 0 if no motion. Does NOT say whether the court will in fact award it. -/
/- P01: "The court may award, pursuant to a motion ..., interest on actual damages at the rate of 10 percent per annum for the period beginning on the date of service ... and ending on the date of judgment, or for any shorter period therein, if the court finds that the award of interest for such period is just in the circumstances."
   Interest = damages * 10% * days / 365 = damages * days / 3650, rounded down once. Days are capped at the service-to-judgment period. -/
def maxInterestCents (c : Case) : Nat :=
  if c.motionMade then
    c.actualDamagesCents * (min c.daysCourtFindsJust c.daysServiceToJudgment) / 3650
  else 0

#guard maxInterestCents { actualDamagesCents := 3650, daysServiceToJudgment := 365, daysCourtFindsJust := 365 } == 365
#guard maxInterestCents { actualDamagesCents := 3650, daysServiceToJudgment := 1, daysCourtFindsJust := 1 } == 1
#guard maxInterestCents { actualDamagesCents := 3649, daysServiceToJudgment := 1, daysCourtFindsJust := 1 } == 0
#guard maxInterestCents { actualDamagesCents := 1000000, daysServiceToJudgment := 365, daysCourtFindsJust := 0 } == 0
#guard maxInterestCents { actualDamagesCents := 1000000, daysServiceToJudgment := 365, daysCourtFindsJust := 365 } == 100000
#guard maxInterestCents { actualDamagesCents := 1000000, daysServiceToJudgment := 365, daysCourtFindsJust := 364 } == 99726
#guard maxInterestCents { actualDamagesCents := 1000000, daysServiceToJudgment := 100, daysCourtFindsJust := 365 } == 27397
#guard maxInterestCents { motionMade := false, actualDamagesCents := 1000000, daysServiceToJudgment := 365, daysCourtFindsJust := 365 } == 0
#guard maxInterestCents { actualDamagesCents := 0, daysServiceToJudgment := 365, daysCourtFindsJust := 365 } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- one year on 3650.00 (P01): 10% of 365000
#guard (maxInterestCents {actualDamagesCents := 365000, daysServiceToJudgment := 365, daysCourtFindsJust := 365} == 36500)

-- one year on 10000.00 (P01): 10% of 1000000 for a year
#guard (maxInterestCents {actualDamagesCents := 1000000, daysServiceToJudgment := 400, daysCourtFindsJust := 365} == 100000)

-- two years (P01): 1000000*730/3650
#guard (maxInterestCents {actualDamagesCents := 1000000, daysServiceToJudgment := 730, daysCourtFindsJust := 730} == 200000)

-- shorter period (P01): 1000000*73/3650 = 20000
#guard (maxInterestCents {actualDamagesCents := 1000000, daysServiceToJudgment := 730, daysCourtFindsJust := 73} == 20000)

-- no motion (P01): award only on motion
#guard (maxInterestCents {motionMade := false, actualDamagesCents := 1000000, daysServiceToJudgment := 365, daysCourtFindsJust := 365} == 0)

-- court finds no period just (P01 P02): zero days
#guard (maxInterestCents {actualDamagesCents := 1000000, daysServiceToJudgment := 365, daysCourtFindsJust := 0} == 0)

-- zero damages (P01): interest on zero
#guard (maxInterestCents {actualDamagesCents := 0, daysServiceToJudgment := 365, daysCourtFindsJust := 365} == 0)

-- exactly one cent per day (P01): 3650*1/3650 = 1
#guard (maxInterestCents {actualDamagesCents := 3650, daysServiceToJudgment := 1, daysCourtFindsJust := 1} == 1)

-- just under one cent (P01): 0.9997 rounds down
#guard (maxInterestCents {actualDamagesCents := 3649, daysServiceToJudgment := 1, daysCourtFindsJust := 1} == 0)

-- just over one cent (P01): 1.0003 rounds down to 1
#guard (maxInterestCents {actualDamagesCents := 3651, daysServiceToJudgment := 1, daysCourtFindsJust := 1} == 1)

-- rounding 100 days (P01): 1000*100/3650 = 27.39
#guard (maxInterestCents {actualDamagesCents := 1000, daysServiceToJudgment := 100, daysCourtFindsJust := 100} == 27)

-- bad faith does not change max (P02 P03): consideration only
#guard (maxInterestCents {actualDamagesCents := 365000, daysServiceToJudgment := 365, daysCourtFindsJust := 365, badFaithOrMeritless := true} == 36500)

-- dilatory and delay factors (P04 P05): considerations only
#guard (maxInterestCents {actualDamagesCents := 365000, daysServiceToJudgment := 365, daysCourtFindsJust := 365, violatedDilatoryRules := true, conductToDelay := true} == 36500)

end CaliforniaLaw.BPC.S16761
