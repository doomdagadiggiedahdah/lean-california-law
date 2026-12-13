/-!
# Vehicle Code § 23152.5

Status: **passed**

## The law

Stats. 2019, Ch. 68, Sec. 1 (AB 127, 2019-20 session). In force from 2019-07-10.

**P01** Notwithstanding Section 23152, a person who is under the influence of a drug or the combined influence of an alcoholic beverage and drug who is under the supervision of, and on the property of, the Department of the California Highway Patrol may drive a vehicle for purposes of conducting research on impaired driving.
-/

/-!
## Choices made where the text is open

- "under the supervision of, and on the property of" is read as BOTH being required (supervision and CHP property). Please confirm.
- "for purposes of conducting research on impaired driving" is modelled as a single fact (forImpairedDrivingResearch); whether a given activity really is such research, and what counts as CHP "supervision", is left to a person or court.
- "may drive a vehicle" is read as requiring that the person is actually driving (isDriving); the exception is not given when not driving.
- Alcohol-only impairment is read as outside the exception, since the text names only a drug or the combined influence of alcohol and a drug.
- The exception is read as applying only to driving on or after 2019-07-10 (per the header); the text itself states no retroactive effect.
- `isDriving := false` with every other condition met: P01 says the person "may drive", so it is unclear whether the exception "applies" when the person was not driving at all (nothing to excuse) or whether it should be reported as not applying.
-/

/-!
## Points a checker marked as unclear or missing

- 'may drive a vehicle' is a permission, not a fact. The code returns false when isDriving = false. Reading that as 'the exception has nothing to apply to unless the person drives' is fair and does not change any outcome under Section 23152.
- Date has no validity check, so impossible dates (e.g. month 13, day 0, 2019-07-40) are accepted and judged by plain comparison. The section says nothing about this; it is an input-validation matter, not a difference in meaning.
- The section overrides only Section 23152 ('Notwithstanding Section 23152'). Whether the person is liable under any other law is outside the model. The doc comment says so; this is a scope limit, not an error.
- 'drug', 'supervision', 'property of the CHP' and 'research on impaired driving' are not defined in the section. The model takes them as plain Booleans, so any argument over what counts (e.g. CHP-leased land, or research run by a third party with CHP oversight) is left to whoever fills in the facts.
-/

namespace CaliforniaLaw.VEH.S23152_5

/-- A calendar date (Gregorian). Used for the date of the driving occasion. -/
structure Date where
  /-- Four-digit year, e.g. 2019. -/
  year : Nat := 2020
  /-- Month number, 1 to 12. -/
  month : Nat := 1
  /-- Day of the month, 1 to 31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- One occasion on which a person drove a vehicle while impaired. Source: VEH 23152.5, P01
(in force from 2019-07-10; Stats. 2019, Ch. 68). -/
structure Case where
  /-- The calendar date on which the driving took place. P01 is in force only from 2019-07-10;
  on earlier dates it gives no exception. -/
  drivingDate : Date := {}
  /-- The person was driving a vehicle on this occasion (P01 "may drive a vehicle"). -/
  isDriving : Bool := true
  /-- The person was under the influence of a drug (P01 "under the influence of a drug"). True whenever a drug
  impairs the person, even if they also drank some alcohol that did not itself impair them.
  False if no drug impairs them. Independent of the next field. -/
  underInfluenceOfDrug : Bool := false
  /-- The person was under the combined influence of an alcoholic beverage and a drug, i.e. alcohol and a drug
  together impair them (P01). May be true together with `underInfluenceOfDrug`. If the person is impaired by
  alcohol alone and no drug is involved, both this field and `underInfluenceOfDrug` are false. -/
  underCombinedInfluenceAlcoholAndDrug : Bool := false
  /-- The person was under the supervision of the Department of the California Highway Patrol while driving (P01). -/
  underCHPSupervision : Bool := false
  /-- The person was on the property of the Department of the California Highway Patrol while driving (P01). -/
  onCHPProperty : Bool := false
  /-- The driving was done for the purpose of conducting research on impaired driving (P01). -/
  forImpairedDrivingResearch : Bool := false
  deriving DecidableEq, Repr

/-- Helper: the driving date is on or after 2019-07-10, the day the section came into force
("In force from 2019-07-10"). -/
def onOrAfterEffectiveDate (d : Date) : Bool :=
  d.year > 2019 ||
  (d.year == 2019 && (d.month > 7 || (d.month == 7 && d.day >= 10)))

/-- Whether P01 lets this person drive despite the Section 23152 prohibition on driving under the influence:
`true` if the exception applies on these facts (including that the driving date is on or after 2019-07-10),
`false` if it does not.
It does NOT say whether the person is guilty of or liable under Section 23152 or any other law
(for example, driving with a blood alcohol level of 0.08 percent or more, or any other section),
and it does not cover any penalty, licensing consequence or other offense. -/
-- P01: "Notwithstanding Section 23152, a person who is under the influence of a drug or the
-- combined influence of an alcoholic beverage and drug who is under the supervision of, and on the
-- property of, the Department of the California Highway Patrol may drive a vehicle for purposes of
-- conducting research on impaired driving."
-- Reading: (drug OR alcohol+drug) AND supervision AND CHP property AND research purpose AND driving
-- AND date on/after 2019-07-10. "supervision of, and on the property of" is read as both required.
-- Alcohol alone is not covered. "may drive" is read as requiring that the person is driving.
def exceptionApplies (c : Case) : Bool :=
  onOrAfterEffectiveDate c.drivingDate &&
  c.isDriving &&
  (c.underInfluenceOfDrug || c.underCombinedInfluenceAlcoholAndDrug) &&
  c.underCHPSupervision &&
  c.onCHPProperty &&
  c.forImpairedDrivingResearch

-- Tests
-- all conditions met, drug only
#guard exceptionApplies { drivingDate := { year := 2020, month := 1, day := 1 }, underInfluenceOfDrug := true, underCHPSupervision := true, onCHPProperty := true, forImpairedDrivingResearch := true } == true
-- combined influence only
#guard exceptionApplies { drivingDate := { year := 2020, month := 1, day := 1 }, underCombinedInfluenceAlcoholAndDrug := true, underCHPSupervision := true, onCHPProperty := true, forImpairedDrivingResearch := true } == true
-- exactly on the effective date
#guard exceptionApplies { drivingDate := { year := 2019, month := 7, day := 10 }, underInfluenceOfDrug := true, underCHPSupervision := true, onCHPProperty := true, forImpairedDrivingResearch := true } == true
-- one day before the effective date
#guard exceptionApplies { drivingDate := { year := 2019, month := 7, day := 9 }, underInfluenceOfDrug := true, underCHPSupervision := true, onCHPProperty := true, forImpairedDrivingResearch := true } == false
-- earlier month in 2019
#guard exceptionApplies { drivingDate := { year := 2019, month := 6, day := 30 }, underInfluenceOfDrug := true, underCHPSupervision := true, onCHPProperty := true, forImpairedDrivingResearch := true } == false
-- alcohol alone (no drug)
#guard exceptionApplies { drivingDate := { year := 2020, month := 1, day := 1 }, underCHPSupervision := true, onCHPProperty := true, forImpairedDrivingResearch := true } == false
-- not supervised
#guard exceptionApplies { drivingDate := { year := 2020, month := 1, day := 1 }, underInfluenceOfDrug := true, onCHPProperty := true, forImpairedDrivingResearch := true } == false
-- not on CHP property
#guard exceptionApplies { drivingDate := { year := 2020, month := 1, day := 1 }, underInfluenceOfDrug := true, underCHPSupervision := true, forImpairedDrivingResearch := true } == false
-- not for research
#guard exceptionApplies { drivingDate := { year := 2020, month := 1, day := 1 }, underInfluenceOfDrug := true, underCHPSupervision := true, onCHPProperty := true } == false
-- not driving
#guard exceptionApplies { drivingDate := { year := 2020, month := 1, day := 1 }, isDriving := false, underInfluenceOfDrug := true, underCHPSupervision := true, onCHPProperty := true, forImpairedDrivingResearch := true } == false
-- later month, earlier day (2019-08-01)
#guard exceptionApplies { drivingDate := { year := 2019, month := 8, day := 1 }, underInfluenceOfDrug := true, underCHPSupervision := true, onCHPProperty := true, forImpairedDrivingResearch := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- drug, all conditions, first day in force (P01): drug influence, CHP supervision and property, research purpose, on 2019-07-10
#guard (exceptionApplies {drivingDate := ⟨2019, 7, 10⟩, underInfluenceOfDrug := true, underCHPSupervision := true, onCHPProperty := true, forImpairedDrivingResearch := true} == true)

-- drug, all conditions, day before in force (P01): section not in force until 2019-07-10
#guard (exceptionApplies {drivingDate := ⟨2019, 7, 9⟩, underInfluenceOfDrug := true, underCHPSupervision := true, onCHPProperty := true, forImpairedDrivingResearch := true} == false)

-- drug, all conditions, day after in force (P01): in force from 2019-07-10
#guard (exceptionApplies {drivingDate := ⟨2019, 7, 11⟩, underInfluenceOfDrug := true, underCHPSupervision := true, onCHPProperty := true, forImpairedDrivingResearch := true} == true)

-- month before in force, later day number (P01): June 2019 is before 2019-07-10
#guard (exceptionApplies {drivingDate := ⟨2019, 6, 30⟩, underInfluenceOfDrug := true, underCHPSupervision := true, onCHPProperty := true, forImpairedDrivingResearch := true} == false)

-- next month, earlier day number (P01): 2019-08-01 is after 2019-07-10
#guard (exceptionApplies {drivingDate := ⟨2019, 8, 1⟩, underInfluenceOfDrug := true, underCHPSupervision := true, onCHPProperty := true, forImpairedDrivingResearch := true} == true)

-- previous year, later month (P01): 2018 is before the section is in force
#guard (exceptionApplies {drivingDate := ⟨2018, 12, 31⟩, underInfluenceOfDrug := true, underCHPSupervision := true, onCHPProperty := true, forImpairedDrivingResearch := true} == false)

-- next year, earlier month (P01): 2020-01-01 is after 2019-07-10
#guard (exceptionApplies {drivingDate := ⟨2020, 1, 1⟩, underInfluenceOfDrug := true, underCHPSupervision := true, onCHPProperty := true, forImpairedDrivingResearch := true} == true)

-- combined alcohol and drug, all conditions (P01): combined influence of alcohol and drug is covered
#guard (exceptionApplies {drivingDate := ⟨2023, 3, 15⟩, underCombinedInfluenceAlcoholAndDrug := true, underCHPSupervision := true, onCHPProperty := true, forImpairedDrivingResearch := true} == true)

-- both drug and combined, all conditions (P01): either kind of influence qualifies
#guard (exceptionApplies {drivingDate := ⟨2023, 3, 15⟩, underInfluenceOfDrug := true, underCombinedInfluenceAlcoholAndDrug := true, underCHPSupervision := true, onCHPProperty := true, forImpairedDrivingResearch := true} == true)

-- alcohol only, all other conditions (P01): alcohol alone is not drug or combined alcohol-and-drug influence
#guard (exceptionApplies {drivingDate := ⟨2023, 3, 15⟩, underCHPSupervision := true, onCHPProperty := true, forImpairedDrivingResearch := true} == false)

-- drug, no CHP supervision (P01): must be under supervision of CHP
#guard (exceptionApplies {drivingDate := ⟨2023, 3, 15⟩, underInfluenceOfDrug := true, onCHPProperty := true, forImpairedDrivingResearch := true} == false)

-- drug, not on CHP property (P01): must be on CHP property as well as supervised
#guard (exceptionApplies {drivingDate := ⟨2023, 3, 15⟩, underInfluenceOfDrug := true, underCHPSupervision := true, forImpairedDrivingResearch := true} == false)

-- drug, neither supervision nor property (P01): supervision and property both required
#guard (exceptionApplies {drivingDate := ⟨2023, 3, 15⟩, underInfluenceOfDrug := true, forImpairedDrivingResearch := true} == false)

-- drug, not for research (P01): driving must be for purposes of research on impaired driving
#guard (exceptionApplies {drivingDate := ⟨2023, 3, 15⟩, underInfluenceOfDrug := true, underCHPSupervision := true, onCHPProperty := true} == false)

-- combined, no supervision (P01): supervision required for combined influence too
#guard (exceptionApplies {drivingDate := ⟨2023, 3, 15⟩, underCombinedInfluenceAlcoholAndDrug := true, onCHPProperty := true, forImpairedDrivingResearch := true} == false)

-- combined, not for research (P01): research purpose required for combined influence too
#guard (exceptionApplies {drivingDate := ⟨2023, 3, 15⟩, underCombinedInfluenceAlcoholAndDrug := true, underCHPSupervision := true, onCHPProperty := true} == false)

-- combined, day before in force (P01): not in force before 2019-07-10
#guard (exceptionApplies {drivingDate := ⟨2019, 7, 9⟩, underCombinedInfluenceAlcoholAndDrug := true, underCHPSupervision := true, onCHPProperty := true, forImpairedDrivingResearch := true} == false)

-- all defaults (P01): no drug influence, no supervision, no property, no research
#guard (exceptionApplies {} == false)

end CaliforniaLaw.VEH.S23152_5
