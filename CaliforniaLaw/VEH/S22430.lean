/-!
# Vehicle Code § 22430

Status: **passed**

## The law

Stats. 2023, Ch. 808, Sec. 4 (AB 645, 2023-24 session). In force from 2024-01-01.

**P01** Any designated jurisdiction that used speed safety systems shall, on or before March 1 of the fifth year in which the system has been implemented, submit to its governing body and the transportation committees of the Legislature, consistent with Section 9795 of the Government Code, an evaluation of the speed safety system in their respective jurisdictions to determine the system’s impact on street safety and the system’s economic impact on the communities where the system is utilized.

**P02** The
report shall be made available on the internet websites of the respective jurisdictions and shall include all of the following information:

**P03** (a) Data, at least three months before and at least six months after implementation of each system, on the number and proportion of vehicles speeding from 11 to 15 miles per hour over the legal speed limit, inclusive, from 16 to 25 miles per hour over the legal speed limit, inclusive, 26 miles per hour over the legal speed limit, and for every violator traveling at a speed of 100 miles per hour or greater.

**P04** Data shall also be collected on the average speed of vehicles and 85th percentile speed of vehicles.

**P05** To the extent feasible, the data should be collected at the same time of day, day of week, and location.

**P06** (b) The number of notices of
violation issued under the program by month and year, the corridors or locations where violations occurred, and the number of vehicles with two or more violations in a monthly period and a yearly period.

**P07** (c) Data, before and after implementation of the system, on the number of traffic collisions that occurred where speed safety systems are used, relative to citywide data, and the transportation mode of the parties involved.

**P08** The data on traffic collisions shall be categorized by collision type and injury severity, such as property damage only, complaint of pain, other visible injury, or severe or fatal injury.

**P09** (d) The number of violations paid, the number of delinquent violations, and the number of violations for which an initial review is requested.

**P10** For the violations in which
an initial review was requested, the report shall indicate the number of violations that went to initial review, administrative hearing, and de novo hearing, the number of notices that were dismissed at each level of review, and the number of notices that were not dismissed after each level of review.

**P11** (e) The costs associated with implementation and operation of the speed safety systems, and revenues collected by each jurisdiction.

**P12** (f) A racial and economic equity impact analysis, developed in collaboration with local racial justice and economic equity stakeholder groups.

**P13** The analysis shall include the number of
notices of violations issued to indigent individuals, the number of notices of violations issued to individuals of up to 250 percent above the poverty line, and the number of violations issued to each ZIP Code.
-/

/-!
## Choices made where the text is open

- "The fifth year in which the system has been implemented" could mean the fifth calendar year counting the implementation year as year one (header's reading, +4) or five years after implementation (+5). I followed the header (+4).
- Implementation is per system ("each system"), but the Case holds one implementation year; with several systems the due year may differ per system.
- The deadline is March 1, so a system implemented after March 1 of its first year has fewer than four full years; not modelled.
-/

/-!
## Points a checker marked as unclear or missing

- 'fifth year in which the system has been implemented' is read with the implementation year as year one, so the due year is implementationYear + 4. Another reading counts five full years after implementation (+5). The code's reading is fair.
- Only the due year is modelled. The March 1 deadline day, the recipients (governing body, legislative transportation committees), website posting, and the required contents (a)-(f) / P03-P13 are not represented. In particular, the minimum data windows (at least 3 months before, at least 6 months after) are absent.
- P03 refers to 'each system'. A jurisdiction whose systems were implemented in different years has only one implementationYear field, so which year starts the clock cannot be expressed.
-/

namespace CaliforniaLaw.VEH.S22430

/-- A jurisdiction using speed safety systems (P01). -/
structure Case where
  /-- The jurisdiction is a designated jurisdiction that uses speed safety systems (P01). -/
  usesSystem : Bool := true
  /-- Calendar year in which the system was implemented (P01). That year counts as the first year. -/
  implementationYear : Nat := 0
  deriving DecidableEq, Repr

/-- The calendar year whose March 1 is the last day to submit the evaluation: implementationYear + 4 (fifth year, counting the implementation year as year one). `none` if the jurisdiction does not use a system. Does not cover report contents. -/
/- P01: "Any designated jurisdiction that used speed safety systems shall, on or before March 1 of the fifth year in which the system has been implemented, submit ... an evaluation".
   Per header the implementation year is year one, so the fifth year is implementationYear + 4. -/
def evaluationDueYear (c : Case) : Option Nat :=
  if c.usesSystem then some (c.implementationYear + 4) else none

#guard evaluationDueYear ({ implementationYear := 2025 } : Case) == some 2029
#guard evaluationDueYear ({ implementationYear := 2024 } : Case) == some 2028
#guard evaluationDueYear ({ usesSystem := false, implementationYear := 2025 } : Case) == none
#guard evaluationDueYear ({ implementationYear := 0 } : Case) == some 4
#guard evaluationDueYear ({ implementationYear := 2000 } : Case) == some 2004
#guard evaluationDueYear ({ implementationYear := 2026 } : Case) == some 2030
#guard evaluationDueYear ({ implementationYear := 2026 } : Case) != some 2031
#guard evaluationDueYear ({ usesSystem := false } : Case) == none

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no system (P01): only jurisdictions that used systems report
#guard (evaluationDueYear {usesSystem := false} == (none : Option Nat))

-- no system, 2025 (P01): only jurisdictions that used systems report
#guard (evaluationDueYear {usesSystem := false, implementationYear := 2025} == (none : Option Nat))

-- implemented 2025 (P01): 2025,26,27,28,29: fifth year is 2029
#guard (evaluationDueYear {implementationYear := 2025} == some 2029)

-- implemented 2024 (P01): 2024+4
#guard (evaluationDueYear {implementationYear := 2024} == some 2028)

-- implemented 2023 (P01): 2023+4
#guard (evaluationDueYear {implementationYear := 2023} == some 2027)

-- implemented 2026 (P01): 2026+4
#guard (evaluationDueYear {usesSystem := true, implementationYear := 2026} == some 2030)

-- implemented 2030 (P01): 2030+4
#guard (evaluationDueYear {implementationYear := 2030} == some 2034)

-- implemented 2000 (P01): 2000+4
#guard (evaluationDueYear {implementationYear := 2000} == some 2004)

-- implemented 1999 (P01): 1999+4
#guard (evaluationDueYear {implementationYear := 1999} == some 2003)

-- implemented 2100 (P01): 2100+4
#guard (evaluationDueYear {implementationYear := 2100} == some 2104)

-- year 1 (P01): 1+4
#guard (evaluationDueYear {implementationYear := 1} == some 5)

-- year 0 (P01): 0+4
#guard (evaluationDueYear {implementationYear := 0} == some 4)

end CaliforniaLaw.VEH.S22430
