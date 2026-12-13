/-!
# Labor Code § 1295.5

Status: **passed**

## The law

Stats. 1998, Ch. 485, Sec. 120 (AB 2803, 1997-98 session). In force from 1999-01-01.

**P01** (a) Notwithstanding Section 1391 of this code or Section 49116 of the Education Code, minors 14 years of age and older may be employed during the hours permitted by subdivision (b) to perform sports-attending services in professional baseball as enumerated in subsection (b) of Section 570.35 of Title 29 of the Code of Federal Regulations.

**P02** No employer may employ a minor 14 or 15 years of age to perform sports-attending services in professional baseball without the prior written approval of either the school district of the school in which the minor is enrolled or the county board of education of the county in which that school district is located.

**P03** (b) Any minor 14 or 15 years of age who performs sports-attending services in professional baseball pursuant to subdivision (a) may be employed outside of school hours until 12:30 a.m. during any evening preceding a nonschoolday and until 10 p.m. during any evening preceding a schoolday.

**P04** No employer may employ a minor 14 or 15 years of age to perform sports-attending services in professional baseball pursuant to subdivision (a) for more than five hours in any schoolday, for more than 18 hours in any week while school is in session, for more than eight hours in any nonschoolday, or for more than 40 hours in any week that school is not in session.

**P05** An employer may employ a minor 16 or 17 years of age outside of school hours to perform sports-attending services in professional baseball pursuant to subdivision (a) for up to five hours in any schoolday.

**P06** (c) The school authority issuing the permit to the minor to perform sports-attending services in professional baseball shall both (1) provide the local office of the Division of Labor Standards Enforcement with a copy of the permit within five business days after the date the permit is issued and (2) monitor the academic achievement of the minor to ensure that the educational progress of the minor is being maintained or improves during the period of employment.
-/

/-!
## Choices made where the text is open

- Ages 16 and 17: the section gives a five-hour limit only for schoolday work, with no evening cutoff and no weekly or nonschoolday limit. I return none for those. Is that the intent, or do other law limits fill the gap?
- (a) allows work "during the hours permitted by subdivision (b)", but (b) sets evening hours only for ages 14-15. I did not apply an evening cutoff to ages 16-17.
- The section never says what happens above 17 or below 14. I return 0 and none (not covered), as the header says.
- The weekly limits apply to "any week". The section does not say how a week that mixes school and non-school days is classified. I use the header fact schoolInSessionWeek.
- "Outside of school hours" is required of 16-17 year olds in P05. It is not stated in P04 as a separate condition for 14-15 year olds, but P03 says "outside of school hours" for them, so I require it for both.
- The P02 approval is described as "either" the school district or the county board of education. I took one yes/no fact to cover both.
- Age 18 or older: the section only speaks of minors, so it neither permits nor forbids adult employment; whether mayEmploy should be 0 is not forced by the words.
- Hour limits for persons under 14 or over 17: the section gives none, and nothing says what value to return.
-/

/-!
## Points a checker marked as unclear or missing

- for 16-17 on a nonschoolday, and for end times and weekly hours, the section states no limit; the code returns none. That is a fair reading.
- P06 school-authority duties (DLSE copy within five business days; monitoring academic progress) are not modeled by any function; permitCopySentBusinessDays is unused. This affects no answer the functions give.
-/

namespace CaliforniaLaw.LAB.S1295_5

/-- Facts about a minor employed in sports-attending services in professional baseball (LAB 1295.5). Time in minutes. -/
structure Case where
  /-- P01: the minor's age in years. -/
  age : Nat := 14
  /-- P02: prior written approval from the school district of the minor's school or the county board of education was obtained. Only relevant for ages 14 and 15. -/
  hasWrittenApproval : Bool := false
  /-- P04/P05: the day in question is a schoolday (true) or nonschoolday (false). -/
  isSchoolday : Bool := true
  /-- P04: the week in question is one in which school is in session. -/
  schoolInSessionWeek : Bool := true
  /-- P03: the day after the evening in question is a schoolday, i.e. the evening precedes a schoolday. -/
  nextDayIsSchoolday : Bool := true
  /-- P01/P03/P05: the work is outside school hours. -/
  outsideSchoolHours : Bool := true
  /-- P06: business days after the permit was issued that the school authority sent a copy to the local Division of Labor Standards Enforcement office; none if never sent. -/
  permitCopySentBusinessDays : Option Nat := none
  deriving DecidableEq, Repr

/-- P01-P05: 1 if employment of this minor in these services is allowed at all: age 14 or 15 needs written approval and work outside school hours; age 16 or 17 needs work outside school hours; under 14 or over 17 is not covered and gives 0. Does NOT cover hours limits. -/
/- "minors 14 years of age and older may be employed during the hours permitted by subdivision (b)"
   "No employer may employ a minor 14 or 15 years of age to perform sports-attending services in
   professional baseball without the prior written approval of either the school district ... or the
   county board of education ..."
   "An employer may employ a minor 16 or 17 years of age outside of school hours ..."
   Over 17 is not covered by this section, so 0 (as the header says). -/
def mayEmploy (c : Case) : Nat :=
  if c.age = 14 || c.age = 15 then
    (if c.hasWrittenApproval && c.outsideSchoolHours then 1 else 0)
  else if c.age = 16 || c.age = 17 then
    (if c.outsideSchoolHours then 1 else 0)
  else 0

/-- P04/P05: the maximum minutes that may be worked on this one day: for 14-15, 300 on a schoolday or 480 on a nonschoolday; for 16-17, 300 on a schoolday, and the section gives no limit otherwise, shown as `none`. -/
/- "for more than five hours in any schoolday ... for more than eight hours in any nonschoolday" (14-15);
   "for up to five hours in any schoolday" (16-17). -/
def maxDailyMinutes (c : Case) : Option Nat :=
  if c.age = 14 || c.age = 15 then
    (if c.isSchoolday then some 300 else some 480)
  else if c.age = 16 || c.age = 17 then
    (if c.isSchoolday then some 300 else none)
  else none

/-- P04: the maximum minutes in the week for a 14-15 minor (1080 while school is in session, 2400 when not); `none` if no limit stated (ages 16-17). -/
/- "for more than 18 hours in any week while school is in session ... or for more than 40 hours in any
   week that school is not in session." -/
def maxWeeklyMinutes (c : Case) : Option Nat :=
  if c.age = 14 || c.age = 15 then
    (if c.schoolInSessionWeek then some 1080 else some 2400)
  else none

/-- P03: the latest time of the evening (minutes after midnight starting that evening: 12:30 a.m. is 1470, 10 p.m. is 1320) that a 14-15 minor may work, depending on nextDayIsSchoolday; `none` if no limit stated (ages 16-17). P06 school authority duties (copy to DLSE within five business days; monitoring academic progress) are deliberately not asked. -/
/- "may be employed outside of school hours until 12:30 a.m. during any evening preceding a nonschoolday
   and until 10 p.m. during any evening preceding a schoolday." -/
def latestEndMinute (c : Case) : Option Nat :=
  if c.age = 14 || c.age = 15 then
    (if c.nextDayIsSchoolday then some 1320 else some 1470)
  else none

#guard mayEmploy { age := 14, hasWrittenApproval := true } = 1
#guard mayEmploy { age := 14, hasWrittenApproval := false } = 0
#guard mayEmploy { age := 15, hasWrittenApproval := true, outsideSchoolHours := false } = 0
#guard mayEmploy { age := 13, hasWrittenApproval := true } = 0
#guard mayEmploy { age := 16 } = 1
#guard mayEmploy { age := 17, outsideSchoolHours := false } = 0
#guard mayEmploy { age := 18 } = 0
#guard maxDailyMinutes { age := 15, isSchoolday := true } = some 300
#guard maxDailyMinutes { age := 15, isSchoolday := false } = some 480
#guard maxDailyMinutes { age := 16, isSchoolday := true } = some 300
#guard maxDailyMinutes { age := 17, isSchoolday := false } = none
#guard maxWeeklyMinutes { age := 14, schoolInSessionWeek := true } = some 1080
#guard maxWeeklyMinutes { age := 14, schoolInSessionWeek := false } = some 2400
#guard maxWeeklyMinutes { age := 16 } = none
#guard latestEndMinute { age := 14, nextDayIsSchoolday := true } = some 1320
#guard latestEndMinute { age := 15, nextDayIsSchoolday := false } = some 1470
#guard latestEndMinute { age := 16 } = none

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 14 with approval, outside hours (P01 P02): 14 and older with approval
#guard (mayEmploy {age := 14, hasWrittenApproval := true} == 1)

-- 14 without approval (P02): prior written approval required
#guard (mayEmploy {age := 14} == 0)

-- 15 with approval, during school hours (P03): outside school hours only
#guard (mayEmploy {age := 15, hasWrittenApproval := true, outsideSchoolHours := false} == 0)

-- 15 with approval (P01 P02): approval obtained
#guard (mayEmploy {age := 15, hasWrittenApproval := true} == 1)

-- 16 without approval (P05): approval requirement only for 14-15
#guard (mayEmploy {age := 16} == 1)

-- 17 during school hours (P05): outside school hours
#guard (mayEmploy {age := 17, outsideSchoolHours := false} == 0)

-- 13 with approval (P01): only 14 and older
#guard (mayEmploy {age := 13, hasWrittenApproval := true} == 0)

-- daily 14 schoolday (P04): five hours
#guard (maxDailyMinutes {age := 14, isSchoolday := true} == some 300)

-- daily 15 nonschoolday (P04): eight hours
#guard (maxDailyMinutes {age := 15, isSchoolday := false} == some 480)

-- daily 16 schoolday (P05): up to five hours
#guard (maxDailyMinutes {age := 16, isSchoolday := true} == some 300)

-- daily 17 nonschoolday (P05): no limit stated
#guard (maxDailyMinutes {age := 17, isSchoolday := false} == (none : Option Nat))

-- weekly 14 in session (P04): 18 hours
#guard (maxWeeklyMinutes {age := 14, schoolInSessionWeek := true} == some 1080)

-- weekly 15 not in session (P04): 40 hours
#guard (maxWeeklyMinutes {age := 15, schoolInSessionWeek := false} == some 2400)

-- weekly 16 (P05): no weekly limit stated
#guard (maxWeeklyMinutes {age := 16} == (none : Option Nat))

-- weekly 17 not in session (P05): no weekly limit stated
#guard (maxWeeklyMinutes {age := 17, schoolInSessionWeek := false} == (none : Option Nat))

-- latest 14 before schoolday (P03): 10 p.m.
#guard (latestEndMinute {age := 14, nextDayIsSchoolday := true} == some 1320)

-- latest 15 before nonschoolday (P03): 12:30 a.m.
#guard (latestEndMinute {age := 15, nextDayIsSchoolday := false} == some 1470)

-- latest 14 nonschoolday before schoolday (P03 P04): evening preceding a schoolday
#guard (latestEndMinute {age := 14, isSchoolday := false, nextDayIsSchoolday := true} == some 1320)

-- latest 16 (P05): no limit stated
#guard (latestEndMinute {age := 16, nextDayIsSchoolday := false} == (none : Option Nat))

end CaliforniaLaw.LAB.S1295_5
