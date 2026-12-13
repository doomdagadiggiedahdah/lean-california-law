/-!
# Vehicle Code § 23153

Status: **passed**

## The law

Stats. 2016, Ch. 765, Sec. 2 (AB 2687, 2015-16 session). In force from 2017-01-01.

**P01** (a) It is unlawful for a person, while under the influence of any alcoholic beverage, to drive a vehicle and concurrently do any act forbidden by law, or neglect any duty imposed by law in driving the vehicle, which act or neglect proximately causes bodily injury to any person other than the driver.

**P02** (b) It is unlawful for a person, while having 0.08 percent or more, by weight, of alcohol in his or her blood to drive a vehicle and concurrently do any act forbidden by law, or neglect any duty imposed by law in driving the vehicle, which act or neglect proximately causes bodily injury to any person other than the driver.

**P03** In any
prosecution under this subdivision, it is a rebuttable presumption that the person had 0.08 percent or more, by weight, of alcohol in his or her blood at the time of driving the vehicle if the person had 0.08 percent or more, by weight, of alcohol in his or her blood at the time of the performance of a chemical test within three hours after driving.

**P04** (c) In proving the person neglected any duty imposed by law in driving the vehicle, it is not necessary to prove that any specific section of this code was violated.

**P05** (d) It is unlawful for a person, while having 0.04 percent or more, by weight, of alcohol in his or her blood
to drive a commercial motor vehicle, as defined in Section 15210 and concurrently to do any act forbidden by law or neglect any duty imposed by law in driving the vehicle, which act or neglect proximately causes bodily injury to any person other than the driver.

**P06** In a
prosecution under this subdivision, it is a rebuttable presumption that the person had 0.04 percent or more, by weight, of alcohol in his or her blood at the time of driving the vehicle if the person had 0.04 percent or more, by weight, of alcohol in his or her blood at the time of performance of a chemical test within three hours after driving.

**P07** (e) Commencing July 1, 2018, it shall be unlawful for a person, while having 0.04 percent or more, by weight, of alcohol in his or her blood to drive a motor vehicle when a passenger for hire is a passenger in the vehicle at the time of the offense, and concurrently to do any act forbidden by law or neglect any duty imposed by law in driving the vehicle, which act or neglect proximately causes bodily injury to any person other than the driver.

**P08** For purposes of this subdivision, “passenger for hire” means a passenger for whom consideration is contributed or expected as a condition of carriage in the vehicle, whether directly or indirectly flowing to the owner, operator, agent, or any other person having an interest in the vehicle.

**P09** In a prosecution under this subdivision, it is a rebuttable presumption that the person had 0.04
percent or more, by weight, of alcohol in his or her blood at the time of driving the vehicle if the person had 0.04 percent or more, by weight, of alcohol in his or her blood at the time of performance of a chemical test within three hours after driving.

**P10** (f) It is unlawful for a person, while under the influence of any drug, to drive a vehicle and concurrently do any act forbidden by law, or neglect any duty imposed by law in driving the vehicle, which act or neglect proximately causes bodily injury to any person other than the driver.

**P11** (g) It is unlawful for a person, while under the combined influence of any alcoholic beverage and drug, to drive a vehicle and concurrently do any act forbidden by law, or neglect any duty imposed by law in driving the vehicle, which act or neglect proximately causes bodily injury to any person other than the driver.
-/

/-!
## Choices made where the text is open

- Subdivision (e) "commencing July 1, 2018": read as including July 1, 2018 itself.
- "Within three hours after driving": read as 180 minutes or less (180 included).
- The presumptions are applied only through bacAtLeast for the same threshold in the same subdivision; presumptionRebutted removes the test-based route but an independently proven actual blood alcohol level still counts.
- In (e), "motor vehicle" is read as any vehicle kind in the header (ordinary or commercial).
- Dates before 2017-01-01 (before this version took effect) are not treated specially.
- Whether the subdivision (a)/(f)/(g) "under the influence" facts are proven is left to the header's input facts; no inference from blood alcohol to "under the influence" is made.
- A proven BAC at driving below the limit together with a test result at or above the limit within three hours: how the proven value and the presumption interact is not stated.
- A test taken with zero minutes elapsed or other edge reading of "within three hours" beyond the 180-minute boundary is not further specified.
-/

/-!
## Points a checker marked as unclear or missing

- When bacAtDriving is proven below the threshold but an unrebutted test within 3 hours is at or above it, the code still finds the threshold met; whether the proven level itself rebuts the presumption is left to the presumptionRebutted flag, which is a fair modeling choice.
- 'within three hours' is treated as inclusive of exactly 180 minutes; a fair reading.
- P07 (e) requires driving a 'motor vehicle', but VehicleKind only distinguishes ordinary vs commercial. A non-motor vehicle (e.g. a vehicle that is not motorized) with a passenger for hire and BAC >= 0.04 is treated as unlawful under (e) by the code; the facts cannot express that the vehicle is not a motor vehicle.
-/

namespace CaliforniaLaw.VEH.S23153

/-- Kind of vehicle driven (P01, P05, P07). -/
inductive VehicleKind where
  /-- Any vehicle that is not a commercial motor vehicle (P01). -/
  | ordinary
  /-- A commercial motor vehicle as defined in Section 15210 (P05). -/
  | commercial
  deriving DecidableEq, Repr

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 2017
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about one incident of driving (VEH 23153). -/
structure Case where
  /-- Kind of vehicle driven (P01, P05). -/
  vehicle : VehicleKind := .ordinary
  /-- Date of the driving (P07: subdivision (e) starts July 1, 2018). -/
  offenseDate : Date := {}
  /-- Person was under the influence of an alcoholic beverage while driving (P01). -/
  underInfluenceAlcohol : Bool := false
  /-- Person was under the influence of a drug while driving (P10). -/
  underInfluenceDrug : Bool := false
  /-- Person was under the combined influence of alcohol and a drug while driving (P11). -/
  underCombinedInfluence : Bool := false
  /-- Actual blood alcohol at time of driving, in thousandths of a percent by weight (0.08% = 80), if proven. none = not proven (P02). -/
  bacAtDriving : Option Nat := none
  /-- Blood alcohol from a chemical test, in thousandths of a percent by weight (0.08% = 80), if a test was done (P03). -/
  testBac : Option Nat := none
  /-- Minutes between driving and the chemical test (P03: within three hours = 180). -/
  testMinutesAfterDriving : Nat := 0
  /-- The defense has successfully rebutted the presumption from the chemical test (P03, P06, P09). -/
  presumptionRebutted : Bool := false
  /-- A passenger for hire (consideration contributed or expected as condition of carriage) was in the vehicle (P07, P08). -/
  passengerForHire : Bool := false
  /-- Concurrently with driving, the person did an act forbidden by law or neglected a duty imposed by law in driving; no specific code section need be proven (P01, P04). -/
  actOrNeglect : Bool := false
  /-- That act or neglect proximately caused bodily injury to a person other than the driver (P01). -/
  causedInjuryToOther : Bool := false
  deriving DecidableEq, Repr

-- Helper: is blood alcohol at least `thr` (thousandths of a percent)?
-- P03: "it is a rebuttable presumption that the person had 0.08 percent or more ... at the time of driving ... if the person had 0.08 percent or more ... at the time of the performance of a chemical test within three hours after driving."
-- P06 and P09 give the same presumption for 0.04 percent. Either the proven actual level or an unrebutted test within 180 minutes (inclusive) suffices.
def bacAtLeast (c : Case) (thr : Nat) : Bool :=
  (match c.bacAtDriving with
    | some n => decide (thr ≤ n)
    | none => false)
  ||
  (match c.testBac with
    | some t => decide (thr ≤ t) && decide (c.testMinutesAfterDriving ≤ 180) && !c.presumptionRebutted
    | none => false)

-- Helper: on or after July 1, 2018 (P07: "Commencing July 1, 2018").
def onOrAfterJuly2018 (d : Date) : Bool :=
  decide (20180701 ≤ d.year * 10000 + d.month * 100 + d.day)

/-- Is the person's conduct unlawful under any subdivision (a)-(g) of this section? true = yes. Does NOT cover penalties. -/
-- P01 (a): "while under the influence of any alcoholic beverage, to drive a vehicle and concurrently do any act forbidden by law, or neglect any duty imposed by law in driving the vehicle, which act or neglect proximately causes bodily injury to any person other than the driver."
-- P02 (b): same with "0.08 percent or more, by weight, of alcohol in his or her blood".
-- P04 (c): "it is not necessary to prove that any specific section of this code was violated."
-- P05 (d): "0.04 percent or more ... to drive a commercial motor vehicle".
-- P07 (e): "Commencing July 1, 2018 ... 0.04 percent or more ... drive a motor vehicle when a passenger for hire is a passenger".
-- P10 (f): "under the influence of any drug"; P11 (g): "under the combined influence of any alcoholic beverage and drug".
-- Every subdivision needs the act or neglect AND the injury to another; then any one of (a)-(g) suffices.
def isUnlawful (c : Case) : Bool :=
  let conduct : Bool := c.actOrNeglect && c.causedInjuryToOther
  let subA : Bool := c.underInfluenceAlcohol
  let subB : Bool := bacAtLeast c 80
  let subD : Bool := (c.vehicle == VehicleKind.commercial) && bacAtLeast c 40
  let subE : Bool := onOrAfterJuly2018 c.offenseDate && c.passengerForHire && bacAtLeast c 40
  let subF : Bool := c.underInfluenceDrug
  let subG : Bool := c.underCombinedInfluence
  conduct && (subA || subB || subD || subE || subF || subG)

#guard isUnlawful {} == false
#guard isUnlawful { underInfluenceAlcohol := true, actOrNeglect := true, causedInjuryToOther := true } == true
#guard isUnlawful { underInfluenceAlcohol := true, actOrNeglect := true, causedInjuryToOther := false } == false
#guard isUnlawful { underInfluenceAlcohol := true, actOrNeglect := false, causedInjuryToOther := true } == false
#guard isUnlawful { bacAtDriving := some 80, actOrNeglect := true, causedInjuryToOther := true } == true
#guard isUnlawful { bacAtDriving := some 79, actOrNeglect := true, causedInjuryToOther := true } == false
#guard isUnlawful { testBac := some 80, testMinutesAfterDriving := 180, actOrNeglect := true, causedInjuryToOther := true } == true
#guard isUnlawful { testBac := some 80, testMinutesAfterDriving := 181, actOrNeglect := true, causedInjuryToOther := true } == false
#guard isUnlawful { testBac := some 80, testMinutesAfterDriving := 60, presumptionRebutted := true, actOrNeglect := true, causedInjuryToOther := true } == false
#guard isUnlawful { vehicle := VehicleKind.commercial, bacAtDriving := some 40, actOrNeglect := true, causedInjuryToOther := true } == true
#guard isUnlawful { vehicle := VehicleKind.commercial, bacAtDriving := some 39, actOrNeglect := true, causedInjuryToOther := true } == false
#guard isUnlawful { vehicle := VehicleKind.ordinary, bacAtDriving := some 40, actOrNeglect := true, causedInjuryToOther := true } == false
#guard isUnlawful { bacAtDriving := some 40, passengerForHire := true, offenseDate := { year := 2018, month := 7, day := 1 }, actOrNeglect := true, causedInjuryToOther := true } == true
#guard isUnlawful { bacAtDriving := some 40, passengerForHire := true, offenseDate := { year := 2018, month := 6, day := 30 }, actOrNeglect := true, causedInjuryToOther := true } == false
#guard isUnlawful { bacAtDriving := some 40, passengerForHire := false, offenseDate := { year := 2019, month := 1, day := 1 }, actOrNeglect := true, causedInjuryToOther := true } == false
#guard isUnlawful { underInfluenceDrug := true, actOrNeglect := true, causedInjuryToOther := true } == true
#guard isUnlawful { underCombinedInfluence := true, actOrNeglect := true, causedInjuryToOther := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- alcohol influence causing injury (P01): subdivision (a)
#guard (isUnlawful {underInfluenceAlcohol := true, actOrNeglect := true, causedInjuryToOther := true} == true)

-- alcohol influence no injury (P01): injury to another required
#guard (isUnlawful {underInfluenceAlcohol := true, actOrNeglect := true, causedInjuryToOther := false} == false)

-- alcohol influence no act (P01): act or neglect required
#guard (isUnlawful {underInfluenceAlcohol := true, actOrNeglect := false, causedInjuryToOther := true} == false)

-- BAC 0.08 exactly (P02): 0.08 percent or more
#guard (isUnlawful {bacAtDriving := some 80, actOrNeglect := true, causedInjuryToOther := true} == true)

-- BAC 0.079 ordinary vehicle (P02): below 0.08, no other ground
#guard (isUnlawful {bacAtDriving := some 79, actOrNeglect := true, causedInjuryToOther := true} == false)

-- BAC 0.081 (P02): above 0.08
#guard (isUnlawful {bacAtDriving := some 81, actOrNeglect := true, causedInjuryToOther := true} == true)

-- commercial BAC 0.04 (P05): 0.04 or more in commercial vehicle
#guard (isUnlawful {vehicle := VehicleKind.commercial, bacAtDriving := some 40, actOrNeglect := true, causedInjuryToOther := true} == true)

-- commercial BAC 0.039 (P05): below 0.04
#guard (isUnlawful {vehicle := VehicleKind.commercial, bacAtDriving := some 39, actOrNeglect := true, causedInjuryToOther := true} == false)

-- ordinary BAC 0.05 no passenger (P02 P05): 0.04 limit only for commercial or passenger for hire
#guard (isUnlawful {bacAtDriving := some 50, actOrNeglect := true, causedInjuryToOther := true} == false)

-- test 0.08 at 180 minutes (P03): presumption for test within three hours
#guard (isUnlawful {testBac := some 80, testMinutesAfterDriving := 180, actOrNeglect := true, causedInjuryToOther := true} == true)

-- test 0.08 at 181 minutes (P03): no presumption after three hours; nothing else proven
#guard (isUnlawful {testBac := some 80, testMinutesAfterDriving := 181, actOrNeglect := true, causedInjuryToOther := true} == false)

-- test 0.08 at 179 minutes (P03): within three hours
#guard (isUnlawful {testBac := some 80, testMinutesAfterDriving := 179, actOrNeglect := true, causedInjuryToOther := true} == true)

-- presumption rebutted (P03): rebuttable presumption rebutted
#guard (isUnlawful {testBac := some 80, testMinutesAfterDriving := 60, presumptionRebutted := true, actOrNeglect := true, causedInjuryToOther := true} == false)

-- commercial test 0.04 within 2 hours (P06): commercial presumption at 0.04
#guard (isUnlawful {vehicle := VehicleKind.commercial, testBac := some 40, testMinutesAfterDriving := 120, actOrNeglect := true, causedInjuryToOther := true} == true)

-- passenger for hire 0.04 on July 1 2018 (P07): subdivision (e) commences July 1, 2018
#guard (isUnlawful {offenseDate := {year := 2018, month := 7, day := 1}, passengerForHire := true, bacAtDriving := some 40, actOrNeglect := true, causedInjuryToOther := true} == true)

-- passenger for hire 0.04 on June 30 2018 (P07): before subdivision (e) begins
#guard (isUnlawful {offenseDate := {year := 2018, month := 6, day := 30}, passengerForHire := true, bacAtDriving := some 40, actOrNeglect := true, causedInjuryToOther := true} == false)

-- passenger for hire 0.039 in 2019 (P07): below 0.04
#guard (isUnlawful {offenseDate := {year := 2019, month := 1, day := 1}, passengerForHire := true, bacAtDriving := some 39, actOrNeglect := true, causedInjuryToOther := true} == false)

-- passenger for hire test 0.04 within 3 hours in 2019 (P07 P09): presumption under (e)
#guard (isUnlawful {offenseDate := {year := 2019, month := 3, day := 1}, passengerForHire := true, testBac := some 40, testMinutesAfterDriving := 90, actOrNeglect := true, causedInjuryToOther := true} == true)

-- drug influence (P10): subdivision (f)
#guard (isUnlawful {underInfluenceDrug := true, actOrNeglect := true, causedInjuryToOther := true} == true)

-- combined influence (P11): subdivision (g)
#guard (isUnlawful {underCombinedInfluence := true, actOrNeglect := true, causedInjuryToOther := true} == true)

-- drug influence no injury (P10): injury required
#guard (isUnlawful {underInfluenceDrug := true, actOrNeglect := true} == false)

-- nothing impaired (P01): no impairment ground
#guard (isUnlawful {actOrNeglect := true, causedInjuryToOther := true} == false)

end CaliforniaLaw.VEH.S23153
