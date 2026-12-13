/-!
# Labor Code § 554

Status: **passed**

## The law

Stats. 2016, Ch. 313, Sec. 1 (AB 1066, 2015-16 session). In force from 2017-01-01.

**P01** (a) Sections 551 and 552 do not apply to cases of emergency or to work performed in the protection of life or property from loss or destruction, or to any common carrier engaged in or connected with the movement of trains.

**P02** Nothing in this chapter shall be construed to prevent an accumulation of days of rest when the nature of the employment reasonably requires that the employee work seven or more consecutive days, if in each calendar month the employee receives days of rest equivalent to one day’s rest in seven.

**P03** The requirement respecting the equivalent of one day’s rest in seven shall apply, notwithstanding the other provisions of this chapter relating to collective bargaining agreements, where the employer and
a labor organization representing employees of the employer have entered into a valid collective bargaining agreement respecting the hours of work of the employees, unless the agreement expressly provides otherwise.

**P04** (b) In addition to the exceptions specified in subdivision (a), the Chief of the Division of Labor Standards Enforcement may, when in his or her judgment hardship will result, exempt any employer or employees from the provisions of Sections 551 and 552.
-/

/-!
## Choices made where the text is open

- "Equivalent to one day's rest in seven" in a month: I read it as restDays * 7 >= daysInMonth (30-day month needs 5). A person should confirm the rounding.
- P03: "unless the agreement expressly provides otherwise": I read it as removing the monthly rest requirement (so accumulation is allowed whenever the nature of employment requires it). Confirm.
- Whether an emergency, protection of life or property, or hardship exists is treated as a given fact; courts or the Chief decide them.
- P01 "work performed in the protection of life or property": I treat the Case flag as given.
- Months whose length is not a multiple of seven (e.g. 4 rest days in a 30- or 31-day month): "equivalent to one day's rest in seven" may mean an exact proportion (rest*7 >= days) or a rounded-down count of days/7.
- A valid CBA that expressly provides otherwise: the one-in-seven requirement then does not apply, but the section does not say whether accumulation is then allowed regardless of rest days, or whether the nature-of-employment condition still applies.
- Whether an emergency, train carrier, or Chief's exemption affects the accumulation rule's result.
-/

/-!
## Points a checker marked as unclear or missing

- The code reads 'days of rest equivalent to one day's rest in seven' as restDays * 7 >= daysInMonth, so a 30-day month needs 5 rest days. That is a fair reading of the arithmetic.
- When a CBA expressly provides otherwise, the code drops the monthly rest condition and allows accumulation. P03 only says the requirement then does not apply. That is a fair reading.
-/

namespace CaliforniaLaw.LAB.S554

/-- Facts about an employee, employer and a month. -/
structure Case where
  /-- The situation is an emergency (P01). -/
  emergency : Bool := false
  /-- The work is performed in protection of life or property from loss or destruction (P01). -/
  protectingLifeOrProperty : Bool := false
  /-- The employer is a common carrier engaged in or connected with the movement of trains (P01). -/
  trainCommonCarrier : Bool := false
  /-- The Chief of the Division of Labor Standards Enforcement has exempted this employer or employee from Sections 551 and 552 because of hardship (P04). -/
  chiefExemptionGranted : Bool := false
  /-- The nature of the employment reasonably requires the employee to work seven or more consecutive days (P02). -/
  natureRequiresSevenOrMoreConsecutiveDays : Bool := false
  /-- Number of days in the calendar month considered (P02). -/
  daysInMonth : Nat := 30
  /-- Days of rest the employee actually receives in that calendar month (P02). -/
  restDaysReceivedInMonth : Nat := 0
  /-- A valid collective bargaining agreement on hours of work exists (P03). -/
  hasCollectiveBargainingAgreement : Bool := false
  /-- That agreement expressly provides that the one-day-rest-in-seven equivalent requirement does not apply (P03). -/
  cbaExpresslyProvidesOtherwise : Bool := false
  deriving DecidableEq, Repr

/-- True if Sections 551 and 552 (day of rest rules) are set aside for this employee by the exceptions of subdivisions (a) and (b) (emergency, protecting life/property, train common carrier, Chief's exemption). Does NOT cover the accumulation rule or what 551/552 themselves require. -/
-- "Sections 551 and 552 do not apply to cases of emergency or to work performed in the protection of
-- life or property from loss or destruction, or to any common carrier engaged in or connected with the
-- movement of trains." and "the Chief ... may, when in his or her judgment hardship will result, exempt
-- any employer or employees from the provisions of Sections 551 and 552."
-- Any one of the four suffices (all joined by "or").
def sections551And552Excused (c : Case) : Bool :=
  c.emergency || c.protectingLifeOrProperty || c.trainCommonCarrier || c.chiefExemptionGranted

/-- True if the employer may accumulate rest days (work seven or more consecutive days) lawfully under the second paragraph of (a): the nature of the employment requires it and the month's rest days are at least the equivalent of one in seven (the CBA paragraph is taken into account). Does NOT cover Sections 551/552 exemptions. -/
-- "Nothing in this chapter shall be construed to prevent an accumulation of days of rest when the nature
-- of the employment reasonably requires that the employee work seven or more consecutive days, if in each
-- calendar month the employee receives days of rest equivalent to one day's rest in seven."
-- "The requirement respecting the equivalent of one day's rest in seven shall apply, notwithstanding ...
-- collective bargaining agreements ... unless the agreement expressly provides otherwise."
-- Reading: "equivalent of one in seven" = restDays * 7 >= daysInMonth. "Unless" attaches to the
-- requirement applying; if a CBA expressly provides otherwise, the monthly rest condition is dropped.
def accumulationOfRestDaysAllowed (c : Case) : Bool :=
  c.natureRequiresSevenOrMoreConsecutiveDays &&
    ((c.hasCollectiveBargainingAgreement && c.cbaExpresslyProvidesOtherwise)
      || c.restDaysReceivedInMonth * 7 >= c.daysInMonth)

#guard sections551And552Excused {} = false
#guard sections551And552Excused { emergency := true } = true
#guard sections551And552Excused { protectingLifeOrProperty := true } = true
#guard sections551And552Excused { trainCommonCarrier := true } = true
#guard sections551And552Excused { chiefExemptionGranted := true } = true
#guard accumulationOfRestDaysAllowed { natureRequiresSevenOrMoreConsecutiveDays := true, restDaysReceivedInMonth := 5 } = true
#guard accumulationOfRestDaysAllowed { natureRequiresSevenOrMoreConsecutiveDays := true, restDaysReceivedInMonth := 4 } = false
#guard accumulationOfRestDaysAllowed { natureRequiresSevenOrMoreConsecutiveDays := true, daysInMonth := 28, restDaysReceivedInMonth := 4 } = true
#guard accumulationOfRestDaysAllowed { natureRequiresSevenOrMoreConsecutiveDays := true, daysInMonth := 28, restDaysReceivedInMonth := 3 } = false
#guard accumulationOfRestDaysAllowed { restDaysReceivedInMonth := 10 } = false
#guard accumulationOfRestDaysAllowed { natureRequiresSevenOrMoreConsecutiveDays := true, hasCollectiveBargainingAgreement := true, cbaExpresslyProvidesOtherwise := true } = true
#guard accumulationOfRestDaysAllowed { natureRequiresSevenOrMoreConsecutiveDays := true, hasCollectiveBargainingAgreement := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no exception (P01 P04): no exception applies
#guard (sections551And552Excused {} == false)

-- emergency (P01): cases of emergency
#guard (sections551And552Excused {emergency := true} == true)

-- protecting life or property (P01): protection of life or property
#guard (sections551And552Excused {protectingLifeOrProperty := true} == true)

-- train common carrier (P01): common carrier moving trains
#guard (sections551And552Excused {trainCommonCarrier := true} == true)

-- chief exemption (P04): Chief may exempt for hardship
#guard (sections551And552Excused {chiefExemptionGranted := true} == true)

-- only accumulation facts (P01 P02): accumulation is not an exception to 551/552 under (a) first sentence or (b)
#guard (sections551And552Excused {natureRequiresSevenOrMoreConsecutiveDays := true, daysInMonth := 28, restDaysReceivedInMonth := 4} == false)

-- 28-day month, 4 rest days (P02): 4 of 28 equals one in seven exactly
#guard (accumulationOfRestDaysAllowed {natureRequiresSevenOrMoreConsecutiveDays := true, daysInMonth := 28, restDaysReceivedInMonth := 4} == true)

-- 28-day month, 3 rest days (P02): 3 of 28 is less than one in seven
#guard (accumulationOfRestDaysAllowed {natureRequiresSevenOrMoreConsecutiveDays := true, daysInMonth := 28, restDaysReceivedInMonth := 3} == false)

-- 28-day month, 5 rest days (P02): more than one in seven
#guard (accumulationOfRestDaysAllowed {natureRequiresSevenOrMoreConsecutiveDays := true, daysInMonth := 28, restDaysReceivedInMonth := 5} == true)

-- nature does not require (P02): nature of employment must reasonably require it
#guard (accumulationOfRestDaysAllowed {natureRequiresSevenOrMoreConsecutiveDays := false, daysInMonth := 28, restDaysReceivedInMonth := 4} == false)

-- 30-day month, 5 rest days (P02): 5 of 30 exceeds one in seven
#guard (accumulationOfRestDaysAllowed {natureRequiresSevenOrMoreConsecutiveDays := true, daysInMonth := 30, restDaysReceivedInMonth := 5} == true)

-- 30-day month, 3 rest days (P02): 3 of 30 is below one in seven on any rounding
#guard (accumulationOfRestDaysAllowed {natureRequiresSevenOrMoreConsecutiveDays := true, daysInMonth := 30, restDaysReceivedInMonth := 3} == false)

-- CBA without express provision, 3 of 28 (P02 P03): requirement applies notwithstanding CBA
#guard (accumulationOfRestDaysAllowed {natureRequiresSevenOrMoreConsecutiveDays := true, daysInMonth := 28, restDaysReceivedInMonth := 3, hasCollectiveBargainingAgreement := true, cbaExpresslyProvidesOtherwise := false} == false)

-- CBA without express provision, 4 of 28 (P02 P03): requirement met
#guard (accumulationOfRestDaysAllowed {natureRequiresSevenOrMoreConsecutiveDays := true, daysInMonth := 28, restDaysReceivedInMonth := 4, hasCollectiveBargainingAgreement := true, cbaExpresslyProvidesOtherwise := false} == true)

-- defaults (P02): nature does not require, no rest days
#guard (accumulationOfRestDaysAllowed {} == false)

end CaliforniaLaw.LAB.S554
