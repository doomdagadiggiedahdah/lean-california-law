/-!
# Labor Code § 1186.5

Status: **passed**

## The law

Stats. 2007, Ch. 480, Sec. 1 (SB 812, 2007-08 session). In force from 2008-01-01.

**P01** Notwithstanding any other provision of law, pharmacists engaged in the practice of pharmacy who are employed in the mercantile industry, as defined by Wage Order 7 of the Industrial Welfare Commission, shall be permitted to adopt alternative workweek schedules allowed by the provisions of Wage Order 4, including the provisions for alternative workweeks that can be adopted by employees working in the health care industry.
-/

/-!
## Choices made where the text is open

- Whether an employer is in the mercantile industry under Wage Order 7, and which schedules Wage Order 4 allows, are given as facts; the section does not define them.
-/

namespace CaliforniaLaw.LAB.S1186_5

/-- Facts about a pharmacist and a proposed alternative workweek (LAB 1186.5). -/
structure Case where
  /-- The employee is a pharmacist engaged in the practice of pharmacy. P01 -/
  isPharmacistPracticing : Bool := false
  /-- The employer is in the mercantile industry as defined by Wage Order 7. P01 -/
  employedInMercantileIndustry : Bool := false
  /-- The proposed schedule is an alternative workweek schedule allowed by Wage Order 4 (including those for health care industry employees). P01 -/
  scheduleAllowedByWageOrder4 : Bool := false
  deriving DecidableEq, Repr

/-- True if the pharmacist is permitted by this section to adopt the schedule. It does NOT cover the adoption procedure (e.g. votes) required by other law. -/
-- "Notwithstanding any other provision of law, pharmacists engaged in the practice of pharmacy who are employed in the mercantile industry,
-- as defined by Wage Order 7 ... shall be permitted to adopt alternative workweek schedules allowed by the provisions of Wage Order 4"
-- All three facts must hold.
def mayAdoptSchedule (c : Case) : Bool :=
  c.isPharmacistPracticing && c.employedInMercantileIndustry && c.scheduleAllowedByWageOrder4

#guard mayAdoptSchedule { isPharmacistPracticing := true, employedInMercantileIndustry := true, scheduleAllowedByWageOrder4 := true } = true
#guard mayAdoptSchedule { isPharmacistPracticing := false, employedInMercantileIndustry := true, scheduleAllowedByWageOrder4 := true } = false
#guard mayAdoptSchedule { isPharmacistPracticing := true, employedInMercantileIndustry := false, scheduleAllowedByWageOrder4 := true } = false
#guard mayAdoptSchedule { isPharmacistPracticing := true, employedInMercantileIndustry := true, scheduleAllowedByWageOrder4 := false } = false
#guard mayAdoptSchedule { isPharmacistPracticing := false, employedInMercantileIndustry := false, scheduleAllowedByWageOrder4 := true } = false
#guard mayAdoptSchedule { isPharmacistPracticing := true, employedInMercantileIndustry := false, scheduleAllowedByWageOrder4 := false } = false
#guard mayAdoptSchedule { isPharmacistPracticing := false, employedInMercantileIndustry := true, scheduleAllowedByWageOrder4 := false } = false
#guard mayAdoptSchedule {} = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all three facts (P01): practicing pharmacist in mercantile industry may adopt Wage Order 4 schedule
#guard (mayAdoptSchedule {isPharmacistPracticing := true, employedInMercantileIndustry := true, scheduleAllowedByWageOrder4 := true} == true)

-- all three facts (decide) (P01): same as above
#guard (decide (mayAdoptSchedule {isPharmacistPracticing := true, employedInMercantileIndustry := true, scheduleAllowedByWageOrder4 := true} = true))

-- not a practicing pharmacist (P01): section only covers pharmacists engaged in practice of pharmacy
#guard (mayAdoptSchedule {isPharmacistPracticing := false, employedInMercantileIndustry := true, scheduleAllowedByWageOrder4 := true} == false)

-- not mercantile (P01): section only covers mercantile industry under Wage Order 7
#guard (mayAdoptSchedule {isPharmacistPracticing := true, employedInMercantileIndustry := false, scheduleAllowedByWageOrder4 := true} == false)

-- schedule not allowed by WO4 (P01): only schedules allowed by Wage Order 4
#guard (mayAdoptSchedule {isPharmacistPracticing := true, employedInMercantileIndustry := true, scheduleAllowedByWageOrder4 := false} == false)

-- only pharmacist (P01): missing two conditions
#guard (mayAdoptSchedule {isPharmacistPracticing := true} == false)

-- only mercantile (P01): missing two conditions
#guard (mayAdoptSchedule {employedInMercantileIndustry := true} == false)

-- only schedule (P01): missing two conditions
#guard (mayAdoptSchedule {scheduleAllowedByWageOrder4 := true} == false)

-- nothing (P01): no conditions met
#guard (mayAdoptSchedule {} == false)

-- all false explicit (P01): no conditions met
#guard (mayAdoptSchedule {isPharmacistPracticing := false, employedInMercantileIndustry := false, scheduleAllowedByWageOrder4 := false} == false)

-- not pharmacist, not mercantile (P01): two conditions missing
#guard (mayAdoptSchedule {isPharmacistPracticing := false, employedInMercantileIndustry := false, scheduleAllowedByWageOrder4 := true} == false)

-- not mercantile decide (P01): mercantile required
#guard (decide (mayAdoptSchedule {isPharmacistPracticing := true, employedInMercantileIndustry := false, scheduleAllowedByWageOrder4 := true} = false))

end CaliforniaLaw.LAB.S1186_5
