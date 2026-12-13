/-!
# Code of Civil Procedure § 1174.25

Status: **passed**

## The law

Stats. 2014, Ch. 913, Sec. 8 (AB 2747, 2013-14 session). In force from 2015-01-01.

**P01** (a) (1) Except as provided in paragraph (2), an occupant who is served with a prejudgment claim of right to possession in accordance with Section 415.46 may file a claim as prescribed in Section 415.46, with the court within 10 days of the date of service of the prejudgment claim of right to possession as shown on the return of service, which period shall include Saturday and Sunday but exclude all other judicial holidays.

**P02** If the last day
for filing the claim falls on a Saturday or Sunday, the filing period shall be extended to and including the next court day.

**P03** Filing the prejudgment claim of right to possession shall constitute a general appearance for which a fee shall be collected as provided in Section 70614 of the Government Code.

**P04** Section 68511.3 of the Government Code applies to the prejudgment claim of right to possession.

**P05** (2) In an action as described in paragraph (2) of subdivision (e) of Section 415.46, an occupant may file a prejudgment claim of right to possession at any time before judgment is entered.

**P06** (b) At the time of filing, the claimant shall be added as a defendant in the action for unlawful detainer and the clerk shall notify the plaintiff that the claimant has been added as a defendant in the action by mailing a copy of the claim filed with the court to the plaintiff with a notation so
indicating.

**P07** The claimant shall answer or otherwise respond to the summons and complaint within five days, including Saturdays and Sundays, but excluding all other judicial holidays, after filing the prejudgment claim of possession.

**P08** Thereafter, the name of the claimant shall be added to any pleading, filing or form filed in the action for unlawful detainer.
-/

/-!
## Choices made where the text is open

- The 5-day response period (P07) says nothing about extension when it ends on a Saturday or Sunday; I did not extend it (as the header says). Please confirm.
- P02 extends a weekend last day to the next court day; I treated a weekday judicial holiday after the weekend as also not a court day, so the extension continues past it. The text does not say this expressly.
- The 10-day count starts the day after service (service day = 0), as the header states; "within 10 days of the date of service" could be read otherwise.
- Days listed as holidays that are before or on the service day are ignored for the response period; only days after the filing day matter.
-/

/-!
## Points a checker marked as unclear or missing

- P07 has no weekend-roll rule. The code does not extend an answer due date that falls on a Saturday or Sunday, which is the literal reading.
- holidays falling on a Saturday or Sunday cannot be entered (weekdayHolidays holds weekdays only). Because the period counts weekends anyway, treating those days as counted is a fair reading.
- for a 415.46(e)(2) action (P05), the limit is 'any time before judgment is entered', but there is no field for the judgment date. claimFilingDeadline returns none, so a claim filed after judgment cannot be shown to be late.
-/

namespace CaliforniaLaw.CCP.S1174_25

/-- Day of week, used for counting days. -/
inductive Weekday where
  | sunday | monday | tuesday | wednesday | thursday | friday | saturday
  deriving DecidableEq, Repr

/-- Which kind of eviction action the occupant's claim is in (P01, P05). -/
inductive ActionKind where
  /-- An ordinary action: the 10-day filing period of P01 applies. -/
  | ordinary
  /-- An action described in paragraph (2) of subdivision (e) of Section 415.46: the claim may be filed any time before judgment is entered (P05). -/
  | section415_46_e2
  deriving DecidableEq, Repr

/-- Facts about an occupant's prejudgment claim of right to possession. All day numbers
are counted as "days after the date of service" shown on the return of service (service day = 0). -/
structure Case where
  /-- Kind of action (P01, P05). -/
  actionKind : ActionKind := ActionKind.ordinary
  /-- Weekday on which service is shown on the return of service (P01). -/
  serviceWeekday : Weekday := Weekday.monday
  /-- Days after the service day (1, 2, ...) that are judicial holidays and are NOT a Saturday or Sunday. Saturdays and Sundays are not listed (P01, P07). -/
  weekdayHolidays : List Nat := []
  /-- Day, counted as days after the service day, on which the occupant actually files the claim (P06, P07). -/
  filingDay : Nat := 0
  deriving DecidableEq, Repr

/-- Helper: weekday as a number, Sunday = 0 ... Saturday = 6. -/
def wdIdx : Weekday → Nat
  | Weekday.sunday => 0
  | Weekday.monday => 1
  | Weekday.tuesday => 2
  | Weekday.wednesday => 3
  | Weekday.thursday => 4
  | Weekday.friday => 5
  | Weekday.saturday => 6

/-- Helper: is day n (days after service) a Saturday or Sunday. -/
def isWeekendDay (c : Case) (n : Nat) : Bool :=
  let w := (wdIdx c.serviceWeekday + n) % 7
  w == 0 || w == 6

/-- Helper: starting after day `day`, walk forward until `rem` counted days have passed;
days in `hol` are not counted (Saturdays and Sundays are counted). Returns the day reached. -/
def countDays (hol : List Nat) : Nat → Nat → Nat → Nat
  | 0, day, _ => day
  | fuel + 1, day, rem =>
    if rem == 0 then day
    else if hol.contains (day + 1) then countDays hol fuel (day + 1) rem
    else countDays hol fuel (day + 1) (rem - 1)

/-- Helper: first court day (not Saturday, Sunday or listed holiday) at or after d. -/
def nextCourtDay (c : Case) : Nat → Nat → Nat
  | 0, d => d
  | f + 1, d =>
    if isWeekendDay c d || c.weekdayHolidays.contains d then nextCourtDay c f (d + 1) else d

/-- Last day on which the occupant may file the claim, as days after the service day:
the 10-day period counts Saturdays and Sundays but excludes other judicial holidays (each such holiday adds a day),
and if the last day is a Saturday or Sunday it moves to the next court day (P01, P02).
`none` when the action is one under Section 415.46(e)(2) (no day count; any time before judgment, P05).
Does NOT cover the fee (P03) or whether the claim is otherwise valid. -/
/- P01: "within 10 days of the date of service ... which period shall include Saturday and Sunday but exclude all other judicial holidays."
   P02: "If the last day for filing the claim falls on a Saturday or Sunday, the filing period shall be extended to and including the next court day."
   P05: "an occupant may file a prejudgment claim of right to possession at any time before judgment is entered." -/
def claimFilingDeadline (c : Case) : Option Nat :=
  match c.actionKind with
  | ActionKind.section415_46_e2 => none
  | ActionKind.ordinary =>
    let last := countDays c.weekdayHolidays (10 + c.weekdayHolidays.length + 2) 0 10
    some (nextCourtDay c (3 * c.weekdayHolidays.length + 5) last)

/-- Last day, as days after the service day, on which the claimant must answer or respond to the summons and complaint:
five days after `filingDay`, counting Saturdays and Sundays but excluding other judicial holidays (listed in `weekdayHolidays`) (P07).
If the fifth day is a Saturday or Sunday it is NOT extended by this section. Does NOT cover the content of the response. -/
/- P07: "within five days, including Saturdays and Sundays, but excluding all other judicial holidays, after filing".
   Plainest reading: no weekend extension (see the open points above). -/
def answerDueDay (c : Case) : Nat :=
  countDays c.weekdayHolidays (5 + c.weekdayHolidays.length + 2) c.filingDay 5

#guard claimFilingDeadline {} = some 10
#guard claimFilingDeadline { serviceWeekday := Weekday.thursday } = some 11
#guard claimFilingDeadline { serviceWeekday := Weekday.wednesday } = some 12
#guard claimFilingDeadline { serviceWeekday := Weekday.tuesday } = some 10
#guard claimFilingDeadline { weekdayHolidays := [3] } = some 11
#guard claimFilingDeadline { serviceWeekday := Weekday.thursday, weekdayHolidays := [11] } = some 12
#guard claimFilingDeadline { actionKind := ActionKind.section415_46_e2 } = none
#guard answerDueDay {} = 5
#guard answerDueDay { filingDay := 4 } = 9
#guard answerDueDay { weekdayHolidays := [2] } = 6
#guard answerDueDay { filingDay := 3, weekdayHolidays := [2] } = 8

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- served Monday, no holidays (P01): day 10 is Thursday
#guard (claimFilingDeadline {serviceWeekday := Weekday.monday} == some 10)

-- served Friday (P01): day 10 is Monday
#guard (claimFilingDeadline {serviceWeekday := Weekday.friday} == some 10)

-- served Saturday (P01): day 10 is Tuesday
#guard (claimFilingDeadline {serviceWeekday := Weekday.saturday} == some 10)

-- served Wednesday: ends Saturday (P01 P02): day 10 is Saturday, extended to Monday day 12
#guard (claimFilingDeadline {serviceWeekday := Weekday.wednesday} == some 12)

-- served Thursday: ends Sunday (P01 P02): day 10 is Sunday, extended to Monday day 11
#guard (claimFilingDeadline {serviceWeekday := Weekday.thursday} == some 11)

-- holiday inside period (P01): holiday excluded; 10th counted day is day 11, a Friday
#guard (claimFilingDeadline {serviceWeekday := Weekday.monday, weekdayHolidays := [3]} == some 11)

-- holiday on day 10 (P01): holiday on Thursday day 10 excluded; Friday day 11
#guard (claimFilingDeadline {serviceWeekday := Weekday.monday, weekdayHolidays := [10]} == some 11)

-- holiday after period (P01): holiday after the period does not matter
#guard (claimFilingDeadline {serviceWeekday := Weekday.monday, weekdayHolidays := [12]} == some 10)

-- holiday pushes onto Saturday (P01 P02): Friday day 3 excluded, 10th counted day is Saturday day 11, extended to Monday day 13
#guard (claimFilingDeadline {serviceWeekday := Weekday.tuesday, weekdayHolidays := [3]} == some 13)

-- extension lands on holiday Monday (P01 P02): Saturday day 11; Monday day 13 is a holiday, next court day Tuesday day 14
#guard (claimFilingDeadline {serviceWeekday := Weekday.tuesday, weekdayHolidays := [3, 13]} == some 14)

-- Saturday end, Monday holiday (P01 P02): day 10 Saturday; Monday day 12 holiday; next court day Tuesday 13
#guard (claimFilingDeadline {serviceWeekday := Weekday.wednesday, weekdayHolidays := [12]} == some 13)

-- 415.46(e)(2) action (P05): any time before judgment
#guard (claimFilingDeadline {actionKind := ActionKind.section415_46_e2, serviceWeekday := Weekday.monday} == (none : Option Nat))

-- answer: no holidays (P07): 5 days after day 3
#guard (answerDueDay {filingDay := 3} == 8)

-- answer: holiday inside (P07): holiday excluded adds a day
#guard (answerDueDay {filingDay := 3, weekdayHolidays := [5]} == 9)

-- answer: holiday on fifth day (P07): holiday on day 8 excluded
#guard (answerDueDay {filingDay := 3, weekdayHolidays := [8]} == 9)

-- answer: holiday after (P07): holiday after period irrelevant
#guard (answerDueDay {filingDay := 3, weekdayHolidays := [9]} == 8)

-- answer: holiday before filing (P07): count starts after filing
#guard (answerDueDay {filingDay := 3, weekdayHolidays := [2]} == 8)

-- answer: two holidays (P07): count days 3, 6, 7, 8, 9
#guard (answerDueDay {filingDay := 2, weekdayHolidays := [4, 5]} == 9)

-- answer: ends on Saturday, no extension (P07): day 5 is Saturday; Saturdays included and no extension in P07
#guard (answerDueDay {serviceWeekday := Weekday.monday, filingDay := 0} == 5)

-- answer: in 415.46(e)(2) action (P05 P07): five days after filing applies to any claimant
#guard (answerDueDay {actionKind := ActionKind.section415_46_e2, filingDay := 20} == 25)

end CaliforniaLaw.CCP.S1174_25
