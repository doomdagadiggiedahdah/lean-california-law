/-!
# Labor Code § 1391

Status: **passed**

## The law

Stats. 2017, Ch. 561, Sec. 165 (AB 1516, 2017-18 session). In force from 2018-01-01.

**P01** (a) Except as provided in Sections 1297, 1298, and 1308.7:

**P02** (1) An employer shall not employ a minor 15 years of age or younger for more than eight hours in one day of 24 hours, or more than 40 hours in one week, or before 7 a.m. or after 7 p.m., except that from June 1 through Labor Day, a minor 15 years of age or younger may be employed for the hours authorized by this section until 9 p.m. in the evening.

**P03** (2) Notwithstanding paragraph (1), while school is in session, an employer shall not employ a minor 14 or 15 years of age for more than three hours in any schoolday, nor more than 18 hours in any week, nor during school hours, except that a minor enrolled in
and employed pursuant to a school-supervised and school-administered work experience and career exploration program may be employed for no more than 23 hours, any portion of which may be during school hours.

**P04** (3) An employer shall not employ a minor 16 or 17 years of age for more than eight hours in one day of 24 hours or more than 48 hours in one week, or before 5 a.m., or after 10 p.m. on any day preceding a schoolday.

**P05** However, a minor 16 or 17 years of age may be employed for the hours authorized by this section during any evening preceding a nonschoolday until 12:30 a.m. of the nonschoolday.

**P06** (4) Notwithstanding paragraph (3), while school is in session, an employer shall not employ a minor 16 or 17 years of age for more than four hours in any schoolday, except as follows:

**P07** (A) The minor is employed in personal
attendant occupations, as defined in the Industrial Welfare Commission Minimum Wage Order No. 15 (8 Cal.

**P08** Code Regs. Sec. 11150), school-approved work experience, or cooperative vocational education programs.

**P09** (B) The minor has been issued a permit to work pursuant to subdivision (c) of Section 49112 of the Education Code and is employed in accordance with the provisions of that permit.

**P10** (b) For purposes of this section, “schoolday” means any day in which a minor is required to attend school for 240 minutes or more.

**P11** (c) Any person or the agent or officer thereof, or any parent or guardian, who directly or indirectly violates or causes or suffers the violation of this section is guilty of a misdemeanor punishable by a fine of not less than one thousand dollars ($1,000) nor more than five thousand dollars ($5,000), or
imprisonment in the county jail for not more than 60 days, or both.

**P12** Any person who willfully violates this section shall, upon conviction, be subject to a fine of not more than ten thousand dollars ($10,000) or to imprisonment in the county jail for not more than six months, or both.

**P13** No person shall be imprisoned under this section, except for an offense committed after the conviction of that person for a prior offense under this chapter.

**P14** (d) This section does not apply to any minor employed to deliver newspapers to consumers.
-/

/-!
## Choices made where the text is open

- In (a)(3), "or after 10 p.m. on any day preceding a schoolday" is read as limiting only the 10 p.m. cut-off; the 5 a.m. start limit applies every day.
- In (a)(2), the work-experience exception ("no more than 23 hours, any portion of which may be during school hours") is read as replacing only the 18-hour weekly cap and the school-hours ban; the 3-hour schoolday cap still applies.
- In (a)(2), "Notwithstanding paragraph (1)" is read as adding the school-session limits on top of paragraph (1) (8 hours, 40 hours, 7 a.m. to 7 p.m. or 9 p.m. in summer), not replacing it.
- In (a)(4)(A) and (B), the exceptions are read as either one being enough to lift the 4-hour schoolday cap; the 8-hour and 48-hour caps still apply.
- The Case has no flag for whether any work happened, so the time-of-day limits are always checked against startMinute and endMinute.
- A "minor 15 years of age or younger" is any age 0 to 15; no minimum age is stated in this section.
- Penalties: the willful penalty (up to $10,000 or 6 months) is read as replacing, not adding to, the ordinary penalty for a willful violation. Jail is 0 unless there was a prior conviction under this chapter.
- Parents and guardians who cause or suffer a violation (P11) are not modelled; the facts only describe the employment.
- Work experience and career exploration program (P03): whether "no more than 23 hours" is per week, and whether the program also lifts the three-hour schoolday cap.
- Minors 16 or 17 working between 10 p.m. and midnight before a day that is not a schoolday but outside any special rule are covered by P05; but whether the 5 a.m. start rule interacts with work that continues past midnight (end > 1440) on a later day is not settled.
- Whether "15 years of age or younger" rules for 13-year-olds are subject to the 14/15 school-session limits (they are not by the words, but other law may forbid their employment at all).
-/

/-!
## Points a checker marked as unclear or missing

- P03 - the work experience and career exploration program exception raises the weekly cap to 23 hours and allows school-hours work; the code keeps the 3-hour schoolday cap for program participants. The text does not clearly say whether the 23 hours replaces only the weekly 18-hour cap, so the code's reading is fair.
- P02/P04 - a day with zero minutes worked but default startMinute 0 (e.g. employmentAllowed {age := 15}) is reported as a violation (start before 7 a.m.). That comes from contradictory facts (a start time with no work), not a misreading of the section.
- P12 - 'six months' of jail is modeled as 180 days; the exact day count of six months depends on the calendar.
- P01 - the exceptions in Sections 1297, 1298 and 1308.7 are folded into a single yes/no that excuses everything, though they may only excuse some limits.
- P11 - the $1,000 minimum fine, and who is liable (parent/guardian, causes or suffers), are not modeled.
-/

namespace CaliforniaLaw.LAB.S1391

/-- Facts about one day/week of a minor's employment (LAB 1391). Clock times are minutes after midnight; a time after midnight the next day is 1440 plus minutes. -/
structure Case where
  /-- Age of the minor in years (P02-P04). -/
  age : Nat := 0
  /-- An exception in Section 1297, 1298 or 1308.7 applies (P01). One yes/no. -/
  otherSectionException : Bool := false
  /-- The minor is employed to deliver newspapers to consumers (P14). -/
  newspaperDelivery : Bool := false
  /-- The date of work is from June 1 through Labor Day (P02). -/
  summerPeriod : Bool := false
  /-- School is in session (P03, P06). -/
  schoolInSession : Bool := false
  /-- Minutes the minor is required to attend school on the day worked; a schoolday is 240 or more (P10). -/
  requiredSchoolMinutes : Nat := 0
  /-- The day after the day worked is a schoolday (required attendance 240 minutes or more) (P04, P05, P10). -/
  nextDayIsSchoolday : Bool := true
  /-- Minutes employed in the 24-hour day (P02-P06). -/
  minutesWorkedToday : Nat := 0
  /-- Minutes employed in the week (P02-P04). -/
  minutesWorkedWeek : Nat := 0
  /-- Earliest start of work, minutes after midnight (P02, P04). -/
  startMinute : Nat := 0
  /-- Latest end of work, minutes after midnight (P02, P04, P05). -/
  endMinute : Nat := 0
  /-- Some work is during school hours (P03). -/
  workDuringSchoolHours : Bool := false
  /-- Minor is in a school-supervised, school-administered work experience and career exploration program (P03). -/
  inSchoolWorkExperienceProgram : Bool := false
  /-- Minor 16 or 17 works in personal attendant occupations, school-approved work experience or cooperative vocational education (P07, P08). -/
  inExemptOccupationOrProgram : Bool := false
  /-- Minor 16 or 17 holds a permit under Education Code 49112(c) and is employed per that permit (P09). -/
  hasPermitAndComplies : Bool := false
  /-- The violation was willful (P12). -/
  willful : Bool := false
  /-- The person was previously convicted of an offense under this chapter (P13). -/
  priorConvictionUnderChapter : Bool := false
  deriving DecidableEq, Repr

/-- Whether the employment described is allowed (true) or violates the section (false) under (a), (b) and (d). Does not cover penalties. -/
/- "(a) Except as provided in Sections 1297, 1298, and 1308.7: (1) An employer shall not employ a minor 15 years of age or younger for more than eight hours in one day of 24 hours, or more than 40 hours in one week, or before 7 a.m. or after 7 p.m., except that from June 1 through Labor Day, a minor 15 years of age or younger may be employed for the hours authorized by this section until 9 p.m. in the evening.
   (2) Notwithstanding paragraph (1), while school is in session, an employer shall not employ a minor 14 or 15 years of age for more than three hours in any schoolday, nor more than 18 hours in any week, nor during school hours, except that a minor enrolled in and employed pursuant to a school-supervised and school-administered work experience and career exploration program may be employed for no more than 23 hours, any portion of which may be during school hours.
   (3) An employer shall not employ a minor 16 or 17 years of age for more than eight hours in one day of 24 hours or more than 48 hours in one week, or before 5 a.m., or after 10 p.m. on any day preceding a schoolday. However, a minor 16 or 17 years of age may be employed for the hours authorized by this section during any evening preceding a nonschoolday until 12:30 a.m. of the nonschoolday.
   (4) Notwithstanding paragraph (3), while school is in session, an employer shall not employ a minor 16 or 17 years of age for more than four hours in any schoolday, except as follows: (A) The minor is employed in personal attendant occupations ... school-approved work experience, or cooperative vocational education programs. (B) The minor has been issued a permit to work pursuant to subdivision (c) of Section 49112 of the Education Code and is employed in accordance with the provisions of that permit.
   (b) ... "schoolday" means any day in which a minor is required to attend school for 240 minutes or more.
   (d) This section does not apply to any minor employed to deliver newspapers to consumers."
   Minutes: 8h = 480, 40h = 2400, 48h = 2880, 3h = 180, 18h = 1080, 23h = 1380, 4h = 240; 5am = 300, 7am = 420, 7pm = 1140, 9pm = 1260, 10pm = 1320, 12:30am = 1470.
   Readings of the unclear parts are in the open points above. -/
def employmentAllowed (c : Case) : Bool :=
  if c.otherSectionException || c.newspaperDelivery then true
  else
    let schoolday := decide (240 ≤ c.requiredSchoolMinutes)
    if c.age ≤ 15 then
      let p1 := decide (c.minutesWorkedToday ≤ 480) && decide (c.minutesWorkedWeek ≤ 2400)
        && decide (420 ≤ c.startMinute)
        && decide (c.endMinute ≤ (if c.summerPeriod then 1260 else 1140))
      let p2 :=
        if c.schoolInSession && decide (14 ≤ c.age) then
          ((!schoolday) || decide (c.minutesWorkedToday ≤ 180))
            && (if c.inSchoolWorkExperienceProgram
                then decide (c.minutesWorkedWeek ≤ 1380)
                else (decide (c.minutesWorkedWeek ≤ 1080) && !c.workDuringSchoolHours))
        else true
      p1 && p2
    else if c.age ≤ 17 then
      let p3 := decide (c.minutesWorkedToday ≤ 480) && decide (c.minutesWorkedWeek ≤ 2880)
        && decide (300 ≤ c.startMinute)
        && decide (c.endMinute ≤ (if c.nextDayIsSchoolday then 1320 else 1470))
      let p4 := (!(c.schoolInSession && schoolday)) || decide (c.minutesWorkedToday ≤ 240)
        || c.inExemptOccupationOrProgram || c.hasPermitAndComplies
      p3 && p4
    else true

/-- Maximum fine in cents for a violation under (c): 500000 ordinarily, 1000000 if willful; 0 if there is no violation. -/
/- "(c) ... guilty of a misdemeanor punishable by a fine of not less than one thousand dollars ($1,000) nor more than five thousand dollars ($5,000) ... Any person who willfully violates this section shall, upon conviction, be subject to a fine of not more than ten thousand dollars ($10,000)" -/
def maxFineCents (c : Case) : Nat :=
  if employmentAllowed c then 0 else if c.willful then 1000000 else 500000

/-- Maximum days in county jail for a violation under (c): 60 ordinarily, 180 if willful (six months); 0 if no violation or if there is no prior conviction under this chapter (P13). -/
/- "imprisonment in the county jail for not more than 60 days ... or to imprisonment in the county jail for not more than six months ... No person shall be imprisoned under this section, except for an offense committed after the conviction of that person for a prior offense under this chapter." -/
def maxJailDays (c : Case) : Nat :=
  if employmentAllowed c || !c.priorConvictionUnderChapter then 0
  else if c.willful then 180 else 60

-- Tests
#guard employmentAllowed { age := 15, minutesWorkedToday := 480, minutesWorkedWeek := 2400, startMinute := 420, endMinute := 1140 } == true
#guard employmentAllowed { age := 15, minutesWorkedToday := 481, minutesWorkedWeek := 2400, startMinute := 420, endMinute := 1140 } == false
#guard employmentAllowed { age := 15, minutesWorkedToday := 480, minutesWorkedWeek := 2401, startMinute := 420, endMinute := 1140 } == false
#guard employmentAllowed { age := 15, minutesWorkedToday := 480, minutesWorkedWeek := 2400, startMinute := 419, endMinute := 1140 } == false
#guard employmentAllowed { age := 15, minutesWorkedToday := 480, minutesWorkedWeek := 2400, startMinute := 420, endMinute := 1141 } == false
#guard employmentAllowed { age := 15, summerPeriod := true, minutesWorkedToday := 480, minutesWorkedWeek := 2400, startMinute := 420, endMinute := 1260 } == true
#guard employmentAllowed { age := 15, summerPeriod := true, minutesWorkedToday := 480, minutesWorkedWeek := 2400, startMinute := 420, endMinute := 1261 } == false
#guard employmentAllowed { age := 15, schoolInSession := true, requiredSchoolMinutes := 300, minutesWorkedToday := 180, minutesWorkedWeek := 1080, startMinute := 900, endMinute := 1080 } == true
#guard employmentAllowed { age := 15, schoolInSession := true, requiredSchoolMinutes := 300, minutesWorkedToday := 181, minutesWorkedWeek := 1080, startMinute := 900, endMinute := 1080 } == false
#guard employmentAllowed { age := 15, schoolInSession := true, requiredSchoolMinutes := 300, minutesWorkedToday := 180, minutesWorkedWeek := 1081, startMinute := 900, endMinute := 1080 } == false
#guard employmentAllowed { age := 15, schoolInSession := true, requiredSchoolMinutes := 300, minutesWorkedToday := 180, minutesWorkedWeek := 1380, startMinute := 900, endMinute := 1080, inSchoolWorkExperienceProgram := true, workDuringSchoolHours := true } == true
#guard employmentAllowed { age := 15, schoolInSession := true, requiredSchoolMinutes := 300, minutesWorkedToday := 180, minutesWorkedWeek := 1381, startMinute := 900, endMinute := 1080, inSchoolWorkExperienceProgram := true } == false
#guard employmentAllowed { age := 15, schoolInSession := true, requiredSchoolMinutes := 300, minutesWorkedToday := 180, minutesWorkedWeek := 600, startMinute := 600, endMinute := 780, workDuringSchoolHours := true } == false
#guard employmentAllowed { age := 16, minutesWorkedToday := 480, minutesWorkedWeek := 2880, startMinute := 300, endMinute := 1320 } == true
#guard employmentAllowed { age := 16, minutesWorkedToday := 480, minutesWorkedWeek := 2880, startMinute := 300, endMinute := 1321 } == false
#guard employmentAllowed { age := 16, nextDayIsSchoolday := false, minutesWorkedToday := 480, minutesWorkedWeek := 2880, startMinute := 300, endMinute := 1470 } == true
#guard employmentAllowed { age := 16, nextDayIsSchoolday := false, minutesWorkedToday := 480, minutesWorkedWeek := 2880, startMinute := 300, endMinute := 1471 } == false
#guard employmentAllowed { age := 17, minutesWorkedToday := 480, minutesWorkedWeek := 2881, startMinute := 300, endMinute := 1320 } == false
#guard employmentAllowed { age := 17, minutesWorkedToday := 480, minutesWorkedWeek := 2880, startMinute := 299, endMinute := 1320 } == false
#guard employmentAllowed { age := 17, schoolInSession := true, requiredSchoolMinutes := 240, minutesWorkedToday := 240, minutesWorkedWeek := 1200, startMinute := 900, endMinute := 1140 } == true
#guard employmentAllowed { age := 17, schoolInSession := true, requiredSchoolMinutes := 240, minutesWorkedToday := 241, minutesWorkedWeek := 1200, startMinute := 900, endMinute := 1140 } == false
#guard employmentAllowed { age := 17, schoolInSession := true, requiredSchoolMinutes := 239, minutesWorkedToday := 241, minutesWorkedWeek := 1200, startMinute := 900, endMinute := 1140 } == true
#guard employmentAllowed { age := 17, schoolInSession := true, requiredSchoolMinutes := 240, minutesWorkedToday := 300, minutesWorkedWeek := 1200, startMinute := 900, endMinute := 1140, hasPermitAndComplies := true } == true
#guard employmentAllowed { age := 18, minutesWorkedToday := 900, minutesWorkedWeek := 6000, startMinute := 0, endMinute := 1500 } == true
#guard employmentAllowed { age := 15, newspaperDelivery := true, minutesWorkedToday := 900, startMinute := 0, endMinute := 1500 } == true
#guard employmentAllowed { age := 15, otherSectionException := true, minutesWorkedToday := 900, startMinute := 0, endMinute := 1500 } == true
#guard maxFineCents { age := 15, minutesWorkedToday := 481, startMinute := 420, endMinute := 1140 } == 500000
#guard maxFineCents { age := 15, willful := true, minutesWorkedToday := 481, startMinute := 420, endMinute := 1140 } == 1000000
#guard maxFineCents { age := 15, minutesWorkedToday := 480, startMinute := 420, endMinute := 1140 } == 0
#guard maxJailDays { age := 15, minutesWorkedToday := 481, startMinute := 420, endMinute := 1140 } == 0
#guard maxJailDays { age := 15, priorConvictionUnderChapter := true, minutesWorkedToday := 481, startMinute := 420, endMinute := 1140 } == 60
#guard maxJailDays { age := 15, priorConvictionUnderChapter := true, willful := true, minutesWorkedToday := 481, startMinute := 420, endMinute := 1140 } == 180

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 15-year-old at all limits (P02): 8 hours, 40 hours, 7 a.m. to 7 p.m. exactly
#guard (employmentAllowed {age := 15, startMinute := 420, endMinute := 1140, minutesWorkedToday := 480, minutesWorkedWeek := 2400} == true)

-- 15-year-old 8h01m in a day (P02): more than eight hours
#guard (employmentAllowed {age := 15, startMinute := 420, endMinute := 1140, minutesWorkedToday := 481, minutesWorkedWeek := 2400} == false)

-- 15-year-old 40h01m in a week (P02): more than 40 hours
#guard (employmentAllowed {age := 15, startMinute := 420, endMinute := 1140, minutesWorkedToday := 480, minutesWorkedWeek := 2401} == false)

-- 15-year-old starts 6:59 a.m. (P02): before 7 a.m.
#guard (employmentAllowed {age := 15, startMinute := 419, endMinute := 1140, minutesWorkedToday := 480, minutesWorkedWeek := 2400} == false)

-- 15-year-old ends 7:01 p.m. outside summer (P02): after 7 p.m.
#guard (employmentAllowed {age := 15, startMinute := 420, endMinute := 1141, minutesWorkedToday := 480, minutesWorkedWeek := 2400} == false)

-- 15-year-old summer 9 p.m. ok, 9:01 not (P02): June 1 through Labor Day until 9 p.m.
#guard (employmentAllowed {age := 15, summerPeriod := true, startMinute := 780, endMinute := 1260, minutesWorkedToday := 480, minutesWorkedWeek := 2400} && !employmentAllowed {age := 15, summerPeriod := true, startMinute := 780, endMinute := 1261, minutesWorkedToday := 480, minutesWorkedWeek := 2400})

-- 14-year-old 3 hours on schoolday (P03 P10): 3 hours and 18 hours exactly
#guard (employmentAllowed {age := 14, schoolInSession := true, requiredSchoolMinutes := 360, startMinute := 900, endMinute := 1080, minutesWorkedToday := 180, minutesWorkedWeek := 1080} == true)

-- 14-year-old 3h01m on schoolday (P03 P10): more than three hours in a schoolday
#guard (employmentAllowed {age := 14, schoolInSession := true, requiredSchoolMinutes := 360, startMinute := 900, endMinute := 1081, minutesWorkedToday := 181, minutesWorkedWeek := 1080} == false)

-- 14-year-old 18h01m in school week (P03): more than 18 hours in a week while school in session
#guard (employmentAllowed {age := 14, schoolInSession := true, requiredSchoolMinutes := 360, startMinute := 900, endMinute := 1080, minutesWorkedToday := 180, minutesWorkedWeek := 1081} == false)

-- 15-year-old during school hours (P03): not during school hours
#guard (employmentAllowed {age := 15, schoolInSession := true, requiredSchoolMinutes := 360, startMinute := 600, endMinute := 720, minutesWorkedToday := 120, minutesWorkedWeek := 600, workDuringSchoolHours := true} == false)

-- 15-year-old in work experience program during school hours (P03): program allows any portion during school hours
#guard (employmentAllowed {age := 15, schoolInSession := true, requiredSchoolMinutes := 360, startMinute := 600, endMinute := 720, minutesWorkedToday := 120, minutesWorkedWeek := 600, workDuringSchoolHours := true, inSchoolWorkExperienceProgram := true} == true)

-- 14-year-old 4 hours on day with 239 required school minutes (P03 P10): not a schoolday (under 240 minutes), so 3-hour cap does not apply
#guard (employmentAllowed {age := 14, schoolInSession := true, requiredSchoolMinutes := 239, startMinute := 840, endMinute := 1080, minutesWorkedToday := 240, minutesWorkedWeek := 600} == true)

-- 14-year-old 4 hours on day with 240 required school minutes (P03 P10): 240 minutes is a schoolday; over three hours
#guard (employmentAllowed {age := 14, schoolInSession := true, requiredSchoolMinutes := 240, startMinute := 840, endMinute := 1080, minutesWorkedToday := 240, minutesWorkedWeek := 600} == false)

-- 16-year-old at all limits before schoolday (P04): 8 hours, 48 hours, 5 a.m., 10 p.m. exactly
#guard (employmentAllowed {age := 16, startMinute := 300, endMinute := 1320, minutesWorkedToday := 480, minutesWorkedWeek := 2880} == true)

-- 16-year-old starts 4:59 a.m. (P04): before 5 a.m.
#guard (employmentAllowed {age := 16, startMinute := 299, endMinute := 1320, minutesWorkedToday := 480, minutesWorkedWeek := 2880} == false)

-- 16-year-old ends 10:01 p.m. before schoolday (P04): after 10 p.m. preceding a schoolday
#guard (employmentAllowed {age := 16, startMinute := 300, endMinute := 1321, minutesWorkedToday := 480, minutesWorkedWeek := 2880} == false)

-- 17-year-old 48h01m week (P04): more than 48 hours
#guard (employmentAllowed {age := 17, startMinute := 300, endMinute := 1320, minutesWorkedToday := 480, minutesWorkedWeek := 2881} == false)

-- 17-year-old 8h01m day (P04): more than eight hours
#guard (employmentAllowed {age := 17, startMinute := 300, endMinute := 1320, minutesWorkedToday := 481, minutesWorkedWeek := 2880} == false)

-- 16-year-old before nonschoolday until 12:30 ok, 12:31 not (P04 P05): until 12:30 a.m. of the nonschoolday
#guard (employmentAllowed {age := 16, nextDayIsSchoolday := false, startMinute := 990, endMinute := 1470, minutesWorkedToday := 480, minutesWorkedWeek := 2400} && !employmentAllowed {age := 16, nextDayIsSchoolday := false, startMinute := 990, endMinute := 1471, minutesWorkedToday := 480, minutesWorkedWeek := 2400})

-- 17-year-old 4h01m on schoolday, no exception (P06 P10): more than four hours in a schoolday
#guard (employmentAllowed {age := 17, schoolInSession := true, requiredSchoolMinutes := 360, startMinute := 900, endMinute := 1141, minutesWorkedToday := 241, minutesWorkedWeek := 1200} == false)

-- 17-year-old 4h01m on schoolday with exempt program or with permit (P06 P07 P08 P09): exceptions (A) and (B)
#guard (employmentAllowed {age := 17, schoolInSession := true, requiredSchoolMinutes := 360, startMinute := 900, endMinute := 1141, minutesWorkedToday := 241, minutesWorkedWeek := 1200, inExemptOccupationOrProgram := true} && employmentAllowed {age := 17, schoolInSession := true, requiredSchoolMinutes := 360, startMinute := 900, endMinute := 1141, minutesWorkedToday := 241, minutesWorkedWeek := 1200, hasPermitAndComplies := true})

-- newspaper delivery or other-section exception, 10 hours (P01 P14): (d) and the 1297/1298/1308.7 exception
#guard (employmentAllowed {age := 15, newspaperDelivery := true, startMinute := 420, endMinute := 1140, minutesWorkedToday := 600, minutesWorkedWeek := 2400} && employmentAllowed {age := 15, otherSectionException := true, startMinute := 420, endMinute := 1140, minutesWorkedToday := 600, minutesWorkedWeek := 2400})

-- violation, not willful, with prior: fine and jail (P11 P13): $5,000 max, 60 days
#guard (maxFineCents {age := 15, startMinute := 420, endMinute := 1140, minutesWorkedToday := 481, minutesWorkedWeek := 2400, priorConvictionUnderChapter := true} == 500000 && maxJailDays {age := 15, startMinute := 420, endMinute := 1140, minutesWorkedToday := 481, minutesWorkedWeek := 2400, priorConvictionUnderChapter := true} == 60)

-- willful violation with prior; without prior no jail; no violation zero (P11 P12 P13): $10,000 / six months if willful; no imprisonment without a prior; nothing without a violation
#guard (maxFineCents {age := 15, startMinute := 420, endMinute := 1140, minutesWorkedToday := 481, minutesWorkedWeek := 2400, willful := true, priorConvictionUnderChapter := true} == 1000000 && maxJailDays {age := 15, startMinute := 420, endMinute := 1140, minutesWorkedToday := 481, minutesWorkedWeek := 2400, willful := true, priorConvictionUnderChapter := true} == 180 && maxJailDays {age := 15, startMinute := 420, endMinute := 1140, minutesWorkedToday := 481, minutesWorkedWeek := 2400, willful := true} == 0 && maxFineCents {age := 15, startMinute := 420, endMinute := 1140, minutesWorkedToday := 480, minutesWorkedWeek := 2400, willful := true, priorConvictionUnderChapter := true} == 0)

end CaliforniaLaw.LAB.S1391
