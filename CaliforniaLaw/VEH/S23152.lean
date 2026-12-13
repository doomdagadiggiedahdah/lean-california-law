/-!
# Vehicle Code § 23152

Status: **passed**

## The law

Stats. 2016, Ch. 765, Sec. 1 (AB 2687, 2015-16 session). In force from 2017-01-01.

**P01** (a) It is unlawful for a person who is under the influence of any alcoholic beverage to drive a vehicle.

**P02** (b) It is unlawful for a person who has 0.08 percent or more, by weight, of alcohol in his or her blood to drive a vehicle.

**P03** For purposes of this article and Section 34501.16, percent, by weight, of alcohol in a person’s blood is based upon grams of alcohol per 100 milliliters of blood or grams of alcohol per 210 liters of breath.

**P04** In any prosecution under this subdivision, it is a rebuttable presumption that the person had 0.08 percent or more, by weight, of alcohol in his or her blood at the time of driving
the vehicle if the person had 0.08 percent or more, by weight, of alcohol in his or her blood at the time of the performance of a chemical test within three hours after the driving.

**P05** (c) It is unlawful for a person who is addicted to the use of any drug to drive a vehicle.

**P06** This subdivision shall not apply to a person who is participating in a narcotic treatment program approved pursuant to Article 3 (commencing with Section 11875) of Chapter 1 of Part 3 of Division 10.5 of the Health and Safety Code.

**P07** (d) It is unlawful for a person who has 0.04 percent or more, by weight, of alcohol in his or her blood to drive a
commercial motor vehicle, as defined in Section 15210.

**P08** In a prosecution under this subdivision, it is a rebuttable presumption that the person had 0.04 percent or more, by weight, of alcohol in his or her blood at the time of driving the vehicle if the person had 0.04 percent or more, by weight, of alcohol in his or her blood at the time of the performance of a chemical test within three hours after the driving.

**P09** (e) Commencing July 1, 2018, it shall be unlawful for a person who has 0.04 percent or more, by weight, of alcohol in his or her blood to drive a motor vehicle when a passenger for hire is a passenger in the vehicle at the time of the offense.

**P10** For purposes of this subdivision, “passenger for hire” means a passenger for whom consideration is contributed or expected as a condition of carriage in the vehicle, whether directly or indirectly flowing to the owner, operator, agent, or any other person having an interest in the vehicle.

**P11** In a prosecution under this subdivision, it is a rebuttable presumption that the person had 0.04 percent or more, by weight, of alcohol in his or her blood at the time of driving the vehicle if the person had 0.04 percent or more, by weight, of alcohol in his or her blood at the time of the performance of a chemical test within three hours after the driving.

**P12** (f) It is unlawful for a person who is under the influence of any drug to drive a vehicle.

**P13** (g) It is unlawful for a person who is under the combined influence of any alcoholic beverage and drug to drive a vehicle.
-/

/-!
## Choices made where the text is open

- P04/P08/P11: when a presumption is rebutted and no actual level at driving is proven, I treat the level as below the threshold (no violation of that subdivision). The law does not say what else a rebuttal may show; a court decides.
- P09: "Commencing July 1, 2018" is compared with the date of driving (July 1, 2018 itself is included). The text says "time of the offense"; I assumed the same date.
- P09/P10: "passenger for hire is a passenger ... at the time of the offense" is taken from the single passengerForHire fact. Please confirm that this fact is meant to cover the time of driving.
- P07: subdivision (d) uses commercialMotorVehicle only; I did not also require motorVehicle (a commercial motor vehicle is a motor vehicle per the header).
- P06: the narcotic-program exemption is applied to subdivision (c) only, as "this subdivision" reads.
- Counting: a driver who violates several subdivisions (e.g. (b) and (d)) gets a count above 1, as the header defines. Please confirm that is the intended use.
- P03/P04: the header truncates test results to thousandths of a percent. The section gives no rounding rule, so this is the header's choice, not the law's.
- Header: no missing fact found.
- Driving before 2017-01-01 (before this version was in force): the section does not say whether its subdivisions apply to such dates, so no situation uses a date before 2017.
-/

/-!
## Points a checker marked as unclear or missing

- P03 gives no rounding rule. The code truncates beyond the third decimal (0.0795 percent becomes 79, under 0.08). That is a fair reading, but the section does not require it.
- P04/P08/P11 with several tests. The code triggers the presumption if ANY test within 180 minutes reaches the threshold, even when another test within the window is lower. The words 'a chemical test' allow this reading.
- 'within three hours' is read as inclusive (180 minutes counts). That is reasonable.
- an unrebutted presumption with no other proof is treated as establishing the level. That is a fair reading of 'rebuttable presumption'.
- the section is stated to be in force from 2017-01-01, but the code does not check drivingDate against that date for (a) to (d), (f) or (g). The operative text itself sets a date only for (e).
- The presumptions (P04/P08/P11) are modelled as: any test within 180 min at or above the threshold establishes the level unless the rebuttal flag is set. Conflicting tests (one above and one below the threshold within 3 h) are left to the rebuttal flags. This is a fair reading of 'a chemical test'.
- rebuttedPresumption04 also defeats the 0.08 presumption, because a level below 0.04 is below 0.08. This is logically consistent with the words.
- The section is in force from 2017-01-01, but the code does not check the date for (a)-(d), (f) or (g). Driving before 2017 falls under earlier versions of the law, which are outside this section.
- minutesAfterDriving is a whole number of minutes with no rounding rule. A test at 180 min 30 s is past three hours (P04/P08/P11), but if it is entered as 180 it triggers the presumption. Only ceiling rounding gives the right answer.
- motorVehicle and commercialMotorVehicle are independent Bools. The field doc says a commercial motor vehicle is also a motor vehicle, but the code does not enforce this. With commercialMotorVehicle := true, motorVehicle := false, passengerForHire, 0.04+ and a date on or after 2018-07-01, (e) is not counted. This input contradicts the field docs, so it is not listed as a counterexample.
-/

namespace CaliforniaLaw.VEH.S23152

/-- A calendar date. -/
structure Date where
  /-- Year, e.g. 2018. -/
  year : Nat := 2017
  /-- Month, 1 to 12. -/
  month : Nat := 1
  /-- Day of month, 1 to 31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- A chemical test (blood or breath) of the driver's alcohol level. -/
structure ChemTest where
  /-- Alcohol result in thousandths of a percent by weight (grams per 100 mL of blood,
  or breath converted at grams per 210 liters), so 0.08 percent is 80 and 0.04 percent is 40.
  The section gives no rounding rule: enter the reported figure with any digits beyond the
  third decimal place of a percent dropped (truncated), e.g. 0.0795 percent is 79. (P02, P03) -/
  bacThousandths : Nat := 0
  /-- Minutes between the end of driving and the performance of the test. The presumptions
  apply only if this is at most 180 (three hours). (P04, P08, P11) -/
  minutesAfterDriving : Nat := 0
  deriving DecidableEq, Repr

/-- The facts about one occasion of driving. -/
structure Case where
  /-- The person drove a vehicle on this occasion. (P01 to P13) -/
  drove : Bool := true
  /-- Date of the driving. Subdivision (e) applies only from July 1, 2018. (P09) -/
  drivingDate : Date := {}
  /-- Court-decided question: the person was under the influence of an alcoholic beverage
  while driving. (P01) -/
  underInfluenceAlcohol : Bool := false
  /-- Court-decided question: the person was under the influence of a drug while driving. (P12) -/
  underInfluenceDrug : Bool := false
  /-- Court-decided question: the person was under the combined influence of an alcoholic
  beverage and a drug while driving. (P13) -/
  underCombinedInfluence : Bool := false
  /-- The vehicle driven was a motor vehicle (subdivision (e) requires a "motor vehicle";
  the others say "vehicle"). A commercial motor vehicle is also a motor vehicle. (P09) -/
  motorVehicle : Bool := true
  /-- The person's actual blood alcohol at the time of driving, in thousandths of a percent
  by weight (80 = 0.08 percent), if the court finds it established by evidence other than the
  presumptions; none if not established. When this is `some`, it controls: it is the level at
  driving, and the presumptions and the two rebuttal fields below are not used. When `none`,
  the tests and rebuttal fields decide. (P02, P03, P04, P08, P11) -/
  provenBacAtDriving : Option Nat := none
  /-- Every chemical test performed after the driving, in any order (empty if none). A
  presumption at a threshold is triggered if ANY test in the list performed within 180 minutes
  after driving reads at or above that threshold. (P04, P08, P11) -/
  tests : List ChemTest := []
  /-- Used only when `provenBacAtDriving` is none. The 0.08 percent presumption (used for
  subdivision (b), P04) has been rebutted: the level at driving is shown to be below 0.08. -/
  rebuttedPresumption08 : Bool := false
  /-- Used only when `provenBacAtDriving` is none. The 0.04 percent presumption (used for
  subdivisions (d) and (e), P08, P11) has been rebutted: the level at driving is shown to be
  below 0.04. Independent of `rebuttedPresumption08`; either may be true alone. -/
  rebuttedPresumption04 : Bool := false
  /-- The person is addicted to the use of a drug. (P05) -/
  addictedToDrug : Bool := false
  /-- The person is participating in a narcotic treatment program approved under Article 3
  of Chapter 1 of Part 3 of Division 10.5 of the Health and Safety Code. (P06) -/
  inApprovedNarcoticProgram : Bool := false
  /-- The vehicle driven was a commercial motor vehicle as defined in Section 15210
  (decided by that section). (P07) -/
  commercialMotorVehicle : Bool := false
  /-- A passenger for hire was a passenger in the vehicle at the time: someone for whom
  consideration is contributed or expected as a condition of carriage, directly or
  indirectly flowing to the owner, operator, agent or anyone with an interest in the
  vehicle. (P09, P10) -/
  passengerForHire : Bool := false
  deriving DecidableEq, Repr

/-- Number of the unlawful-driving subdivisions (a) to (g) of this section that the
person violated on this occasion: 0 means none, otherwise the count of subdivisions
violated (each of (a), (b), (c), (d), (e), (f), (g) counts once). Does NOT cover
penalties, license suspension, Section 34501.16, or any other section. -/
/- Quoted law, by piece:
 P01 (a) "It is unlawful for a person who is under the influence of any alcoholic beverage to drive a vehicle."
 P02 (b) "...who has 0.08 percent or more, by weight, of alcohol in his or her blood to drive a vehicle."
 P04 "...it is a rebuttable presumption that the person had 0.08 percent or more ... at the time of driving
      ... if the person had 0.08 percent or more ... at the time of the performance of a chemical test
      within three hours after the driving."
 P05 (c) "...who is addicted to the use of any drug to drive a vehicle."
 P06 "This subdivision shall not apply to a person who is participating in a narcotic treatment program
      approved pursuant to Article 3 ..." (applies to (c) only)
 P07 (d) "...who has 0.04 percent or more ... to drive a commercial motor vehicle, as defined in Section 15210."
 P08, P11 same 3-hour presumption at 0.04 for (d) and (e).
 P09 (e) "Commencing July 1, 2018, ... 0.04 percent or more ... to drive a motor vehicle when a passenger
      for hire is a passenger in the vehicle at the time of the offense."
 P10 passenger for hire: consideration contributed or expected (header fact passengerForHire).
 P12 (f) "...under the influence of any drug to drive a vehicle."
 P13 (g) "...under the combined influence of any alcoholic beverage and drug to drive a vehicle."
 Reading choices (see the open points above): a rebutted presumption with no proven level means the level
 is below the threshold; the July 1, 2018 start is compared with the driving date. -/
def violationCount (c : Case) : Nat :=
  let hit := fun (n : Nat) =>
    c.tests.any (fun t => decide (t.minutesAfterDriving ≤ 180) && decide (n ≤ t.bacThousandths))
  -- level at driving is at least 0.08 percent
  let at08 : Bool :=
    match c.provenBacAtDriving with
    | some n => decide (80 ≤ n)
    -- A finding that the level was below 0.04 also shows it was below 0.08, so it rebuts
    -- the 0.08 presumption too. The reverse does not hold (below 0.08 may still be 0.04 or more).
    | none => hit 80 && !c.rebuttedPresumption08 && !c.rebuttedPresumption04
  -- level at driving is at least 0.04 percent
  let at04 : Bool :=
    match c.provenBacAtDriving with
    | some n => decide (40 ≤ n)
    | none => hit 40 && !c.rebuttedPresumption04
  -- on or after July 1, 2018
  let eInForce : Bool :=
    decide (2018 < c.drivingDate.year) ||
    (decide (c.drivingDate.year = 2018) && decide (7 ≤ c.drivingDate.month))
  let n := fun (b : Bool) => if b then 1 else 0
  if c.drove then
    n c.underInfluenceAlcohol                                   -- (a)
    + n at08                                                    -- (b)
    + n (c.addictedToDrug && !c.inApprovedNarcoticProgram)      -- (c)
    + n (c.commercialMotorVehicle && at04)                      -- (d)
    + n (eInForce && c.motorVehicle && c.passengerForHire && at04) -- (e)
    + n c.underInfluenceDrug                                    -- (f)
    + n c.underCombinedInfluence                                -- (g)
  else 0

#guard violationCount {} = 0
#guard violationCount { underInfluenceAlcohol := true } = 1
#guard violationCount { tests := [{ bacThousandths := 80, minutesAfterDriving := 180 }] } = 1
#guard violationCount { tests := [{ bacThousandths := 79, minutesAfterDriving := 10 }] } = 0
#guard violationCount { tests := [{ bacThousandths := 80, minutesAfterDriving := 181 }] } = 0
#guard violationCount { tests := [{ bacThousandths := 80, minutesAfterDriving := 30 }], rebuttedPresumption08 := true } = 0
#guard violationCount { tests := [{ bacThousandths := 90, minutesAfterDriving := 10 }], rebuttedPresumption04 := true } = 0
#guard violationCount { commercialMotorVehicle := true, tests := [{ bacThousandths := 90, minutesAfterDriving := 10 }], rebuttedPresumption08 := true } = 1
#guard violationCount { commercialMotorVehicle := true, tests := [{ bacThousandths := 40, minutesAfterDriving := 180 }] } = 1
#guard violationCount { commercialMotorVehicle := true, tests := [{ bacThousandths := 39, minutesAfterDriving := 5 }] } = 0
#guard violationCount { commercialMotorVehicle := true, tests := [{ bacThousandths := 80, minutesAfterDriving := 5 }] } = 2
#guard violationCount { passengerForHire := true, drivingDate := { year := 2018, month := 7, day := 1 }, tests := [{ bacThousandths := 40, minutesAfterDriving := 60 }] } = 1
#guard violationCount { passengerForHire := true, drivingDate := { year := 2018, month := 6, day := 30 }, tests := [{ bacThousandths := 40, minutesAfterDriving := 60 }] } = 0
#guard violationCount { addictedToDrug := true } = 1
#guard violationCount { addictedToDrug := true, inApprovedNarcoticProgram := true } = 0
#guard violationCount { provenBacAtDriving := some 79, tests := [{ bacThousandths := 90, minutesAfterDriving := 10 }] } = 0
#guard violationCount { provenBacAtDriving := some 80 } = 1
#guard violationCount { drove := false, underInfluenceAlcohol := true } = 0
#guard violationCount { underInfluenceAlcohol := true, underInfluenceDrug := true, underCombinedInfluence := true } = 3

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nothing wrong (P01 P02 P05 P07 P09 P12 P13): no condition of any subdivision is met
#guard (violationCount {} == 0)

-- under influence of alcohol only (P01): (a) only
#guard (violationCount {underInfluenceAlcohol := true} == 1)

-- under influence but did not drive (P01 P12 P13): every subdivision requires driving
#guard (violationCount {drove := false, underInfluenceAlcohol := true, underInfluenceDrug := true, underCombinedInfluence := true} == 0)

-- proven BAC exactly 0.08 (P02): 0.08 or more: (b)
#guard (violationCount {provenBacAtDriving := some 80} == 1)

-- proven BAC 0.079 (P02): below 0.08, not commercial, no passenger for hire
#guard (violationCount {provenBacAtDriving := some 79} == 0)

-- test 0.08 at exactly 180 minutes (P02 P04): test within three hours at 0.08 raises unrebutted presumption: (b)
#guard (violationCount {tests := [{bacThousandths := 80, minutesAfterDriving := 180}]} == 1)

-- test 0.08 at 181 minutes (P02 P04): test outside three hours gives no presumption and nothing else proves the level
#guard (violationCount {tests := [{bacThousandths := 80, minutesAfterDriving := 181}]} == 0)

-- test 0.079 within three hours (P02 P04): test below 0.08 gives no presumption under (b)
#guard (violationCount {tests := [{bacThousandths := 79, minutesAfterDriving := 30}]} == 0)

-- test 0.09 but 0.08 presumption rebutted (P02 P04): rebuttable presumption has been rebutted
#guard (violationCount {tests := [{bacThousandths := 90, minutesAfterDriving := 60}], rebuttedPresumption08 := true} == 0)

-- two tests, only the in-time one counts (P02 P04): the 100-minute test reads 0.085, at least 0.08, within three hours: (b)
#guard (violationCount {tests := [{bacThousandths := 100, minutesAfterDriving := 200}, {bacThousandths := 85, minutesAfterDriving := 100}]} == 1)

-- proven level controls over test (P02 P04): level at driving proven as 0.05, below 0.08; not commercial
#guard (violationCount {provenBacAtDriving := some 50, tests := [{bacThousandths := 90, minutesAfterDriving := 60}]} == 0)

-- addicted to drug (P05): (c)
#guard (violationCount {addictedToDrug := true} == 1)

-- addicted but in approved narcotic program (P05 P06): (c) does not apply to program participants
#guard (violationCount {addictedToDrug := true, inApprovedNarcoticProgram := true} == 0)

-- commercial vehicle, proven exactly 0.04 (P07): (d) only; below 0.08
#guard (violationCount {commercialMotorVehicle := true, provenBacAtDriving := some 40} == 1)

-- commercial vehicle, proven 0.039 (P07): below 0.04
#guard (violationCount {commercialMotorVehicle := true, provenBacAtDriving := some 39} == 0)

-- commercial, test 0.09, only 0.08 presumption rebutted (P04 P07 P08): (b) rebutted, but 0.04 presumption stands: (d)
#guard (violationCount {commercialMotorVehicle := true, tests := [{bacThousandths := 90, minutesAfterDriving := 60}], rebuttedPresumption08 := true} == 1)

-- commercial, test 0.05, 0.04 presumption rebutted (P07 P08): (d) presumption rebutted; 0.05 is below 0.08 so no (b) presumption
#guard (violationCount {commercialMotorVehicle := true, tests := [{bacThousandths := 50, minutesAfterDriving := 60}], rebuttedPresumption04 := true} == 0)

-- commercial, proven 0.08 (P02 P07): (b) and (d)
#guard (violationCount {commercialMotorVehicle := true, provenBacAtDriving := some 80} == 2)

-- passenger for hire on July 1, 2018 at 0.04 (P09 P10): (e) starts July 1, 2018
#guard (violationCount {drivingDate := {year := 2018, month := 7, day := 1}, passengerForHire := true, provenBacAtDriving := some 40} == 1)

-- passenger for hire on June 30, 2018 at 0.04 (P09): before (e) commenced
#guard (violationCount {drivingDate := {year := 2018, month := 6, day := 30}, passengerForHire := true, provenBacAtDriving := some 40} == 0)

-- passenger for hire 2019 at 0.039 (P09): below 0.04
#guard (violationCount {drivingDate := {year := 2019, month := 3, day := 1}, passengerForHire := true, provenBacAtDriving := some 39} == 0)

-- passenger for hire, not a motor vehicle (P09): (e) needs a motor vehicle; 0.05 below 0.08
#guard (violationCount {drivingDate := {year := 2019, month := 3, day := 1}, passengerForHire := true, motorVehicle := false, provenBacAtDriving := some 50} == 0)

-- passenger for hire, test 0.04 at 180 minutes, commercial (P07 P08 P09 P11): 0.04 presumption gives (d) and (e)
#guard (violationCount {drivingDate := {year := 2019, month := 3, day := 1}, passengerForHire := true, commercialMotorVehicle := true, tests := [{bacThousandths := 40, minutesAfterDriving := 180}]} == 2)

-- drug, alcohol and combined influence (P01 P12 P13): (a), (f), (g) each count once
#guard (violationCount {underInfluenceAlcohol := true, underInfluenceDrug := true, underCombinedInfluence := true} == 3)

-- audit 1 case 0 (whole section): Only (b) could apply here: the date is before July 1, 2018 and the vehicle is not commercial, so (d) and (e) are out, and the other facts are false. A 0.09 test within three hours sets up the 0.08 presumption, but that presumption is only rebuttable, and a finding that the level at driving was below 0.04 also shows it was below 0.08, which rebuts it. The other side would say the 0.08 rebuttal flag is false, so (b) applies and the count is 1. But that reading lets a separate flag override a finding of fact that settles the 0.08 question, so it is not a fair reading of the section, and the count is 0.
#guard (violationCount { tests := [{ bacThousandths := 90, minutesAfterDriving := 10 }], rebuttedPresumption04 := true } == 0)

end CaliforniaLaw.VEH.S23152
