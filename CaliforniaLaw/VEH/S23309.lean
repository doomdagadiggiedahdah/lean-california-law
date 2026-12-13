/-!
# Vehicle Code § 23309

Status: **passed with doubts**

## The law

Stats. 2022, Ch. 969, Sec. 9 (AB 2594, 2021-22 session). In force from 2024-07-01.

**P01** (a) Subject to extenuating circumstances and holidays, the issuing agency, directly or through a third-party vendor, shall maintain a customer service telephone line that shall be operated by a live person for at least 35 hours per week between the hours of 8 a.m. to 5 p.m. and an additional 5 hours per week between the hours of 6 a.m. to 8 a.m., from 5 p.m. to 7 p.m., or on a Saturday.

**P02** The customer service telephone line shall be available to address questions related to acquiring a transponder or other electronic toll payment device, paying toll notices, disputing tolls and penalties, setting up payment plans, and registering the license plate of a vehicle to a transponder or other electronic toll payment device account.

**P03** (b) The customer
service telephone line shall provide language interpreter services and assistance for deaf or hard-of-hearing individuals.

**P04** (c) This section shall become operative on July 1, 2024.
-/

/-!
## Doubts

- liveMinutesCore ('between 8 a.m. and 5 p.m.') and liveMinutesExtra ('6-8 a.m., 5-7 p.m., or on a Saturday') overlap for Saturday hours between 8 and 5. Two careful readers would file those minutes differently, or count them twice, and that changes the shortfall. For example: An agency staffs the line 8-5 on weekdays for 35 hours and 9 a.m.-2 p.m. on Saturday for its extra 5 hours. One reader puts the Saturday minutes in liveMinutesExtra, which is compliant. Another puts them in liveMinutesCore because they fall between 8 and 5, which leaves a 300-minute extra shortfall.
-/

/-!
## Choices made where the text is open

- Does "Subject to extenuating circumstances and holidays" excuse only the hours requirement, or also the topics, interpreter and deaf-assistance requirements? The rule excuses the hours only (the opening words sit in subdivision (a)'s hours sentence).
- Is the "additional 5 hours" required on top of the 35 core hours (so extra hours cannot make up a core shortfall, nor core surplus count as extra)? The rule requires both separately.
- How an excused week is shown (for example fewer required hours on a holiday week) is not given; the rule treats the whole hours requirement as excused.
- The header has no field for whether the line is operated by a live person during the required hours beyond the minute counts; taken as given.
- Extenuating circumstances or holiday week where interpreter or deaf assistance (subdivision (b)) is missing: "subject to extenuating circumstances" appears only in subdivision (a).
- Extenuating circumstances where the topics in P02 are not covered.
-/

/-!
## Points a checker marked as unclear or missing

- Saturday hours between 8 a.m. and 5 p.m. fit both the core window and the 'on a Saturday' extra window. The model leaves it to the caller to split the minutes, and does not stop the same minute being counted twice.
- 'Subject to extenuating circumstances and holidays' is read as fully excusing the hours requirement that week. It could instead be read as reducing the hours in proportion. Either way, it is treated as not excusing topics or accessibility. That is a fair reading.
- the operative date is a Bool input, not a date, so the July 1, 2024 boundary is left to the caller.
-/

namespace CaliforniaLaw.VEH.S23309

/-- Facts about one issuing agency's customer service telephone line for one week. -/
structure Case where
  /-- Whether the date in question is on or after July 1, 2024, when the section became operative (P04). -/
  operative : Bool := true
  /-- Minutes per week the line was operated by a live person between 8 a.m. and 5 p.m. (P01). -/
  liveMinutesCoreHours : Nat := 0
  /-- Minutes per week the line was operated by a live person between 6-8 a.m., 5-7 p.m., or on Saturday (P01). -/
  liveMinutesExtraHours : Nat := 0
  /-- Whether extenuating circumstances or holidays excuse the shortfall this week (P01). -/
  extenuatingOrHoliday : Bool := false
  /-- Whether the line can address all of: acquiring a transponder/device, paying toll notices, disputing tolls and penalties, payment plans, and registering a license plate to an account (P02). -/
  coversAllTopics : Bool := true
  /-- Whether the line provides language interpreter services (P03). -/
  hasInterpreter : Bool := true
  /-- Whether the line provides assistance for deaf or hard-of-hearing individuals (P03). -/
  hasDeafAssistance : Bool := true
  deriving DecidableEq, Repr

/-- Helper: the weekly hours are met, or excused. -/
/- (a) "Subject to extenuating circumstances and holidays, the issuing agency ... shall maintain a customer service
   telephone line that shall be operated by a live person for at least 35 hours per week between the hours of
   8 a.m. to 5 p.m. and an additional 5 hours per week between the hours of 6 a.m. to 8 a.m., from 5 p.m. to
   7 p.m., or on a Saturday."
   Reading: 35 hours = 2100 minutes core and an additional 5 hours = 300 minutes extra, both needed. "Subject to
   extenuating circumstances and holidays" is read as excusing the hours requirement only. -/
def hoursMet (c : Case) : Bool :=
  c.extenuatingOrHoliday
    || (decide (c.liveMinutesCoreHours ≥ 2100) && decide (c.liveMinutesExtraHours ≥ 300))

/-- Whether the telephone line meets the requirements of this section for the week (P01-P04): at least 35 hours (2100 minutes) core, at least 5 hours (300 minutes) extra, topics, interpreter and deaf assistance; excused if extenuating circumstances/holidays; trivially true before operative date. Does NOT cover whether a third-party vendor is used. -/
/- P02 "The customer service telephone line shall be available to address questions related to ..." all five topics.
   (b) "shall provide language interpreter services and assistance for deaf or hard-of-hearing individuals."
   Both are required ("and").
   (c) "This section shall become operative on July 1, 2024." Before that, nothing is required. -/
def lineCompliant (c : Case) : Bool :=
  !c.operative
    || (hoursMet c && c.coversAllTopics && c.hasInterpreter && c.hasDeafAssistance)

def goodLine : Case := { liveMinutesCoreHours := 2100, liveMinutesExtraHours := 300 }

#guard lineCompliant goodLine = true
#guard lineCompliant { goodLine with liveMinutesCoreHours := 2099 } = false
#guard lineCompliant { goodLine with liveMinutesCoreHours := 2101 } = true
#guard lineCompliant { goodLine with liveMinutesExtraHours := 299 } = false
#guard lineCompliant { goodLine with liveMinutesExtraHours := 301 } = true
#guard lineCompliant { goodLine with coversAllTopics := false } = false
#guard lineCompliant { goodLine with hasInterpreter := false } = false
#guard lineCompliant { goodLine with hasDeafAssistance := false } = false
#guard lineCompliant {} = false
#guard lineCompliant { extenuatingOrHoliday := true } = true
#guard lineCompliant { extenuatingOrHoliday := true, hasInterpreter := false } = false
#guard lineCompliant { operative := false } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- exactly 35 core and 5 extra hours (P01 P02 P03): at least 35 and 5 hours
#guard (lineCompliant {liveMinutesCoreHours := 2100, liveMinutesExtraHours := 300} == true)

-- core one minute short (P01): under 35 hours
#guard (lineCompliant {liveMinutesCoreHours := 2099, liveMinutesExtraHours := 300} == false)

-- core and extra one minute over (P01): over both minimums
#guard (lineCompliant {liveMinutesCoreHours := 2101, liveMinutesExtraHours := 301} == true)

-- extra one minute short (P01): under 5 additional hours
#guard (lineCompliant {liveMinutesCoreHours := 2100, liveMinutesExtraHours := 299} == false)

-- 40 core hours, no extra (P01): additional 5 hours must be in extra windows
#guard (lineCompliant {liveMinutesCoreHours := 2400, liveMinutesExtraHours := 0} == false)

-- no hours at all (P01): no live operation
#guard (lineCompliant {liveMinutesCoreHours := 0, liveMinutesExtraHours := 0} == false)

-- missing topics (P02): must address listed questions
#guard (lineCompliant {liveMinutesCoreHours := 2100, liveMinutesExtraHours := 300, coversAllTopics := false} == false)

-- no interpreter (P03): must provide interpreter services
#guard (lineCompliant {liveMinutesCoreHours := 2100, liveMinutesExtraHours := 300, hasInterpreter := false} == false)

-- no deaf assistance (P03): must assist deaf or hard-of-hearing
#guard (lineCompliant {liveMinutesCoreHours := 2100, liveMinutesExtraHours := 300, hasDeafAssistance := false} == false)

-- before operative date (P04): not yet operative
#guard (lineCompliant {operative := false, liveMinutesCoreHours := 0, liveMinutesExtraHours := 0} == true)

-- before operative date, no interpreter (P04): not yet operative
#guard (lineCompliant {operative := false, hasInterpreter := false} == true)

-- holiday week hours shortfall (P01): subject to extenuating circumstances and holidays
#guard (lineCompliant {liveMinutesCoreHours := 1800, liveMinutesExtraHours := 0, extenuatingOrHoliday := true} == true)

end CaliforniaLaw.VEH.S23309
