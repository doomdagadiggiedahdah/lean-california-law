/-!
# Labor Code § 201.8

Status: **passed**

## The law

Stats. 2019, Ch. 700, Sec. 1 (SB 286, 2019-20 session). In force from 2020-01-01.

**P01** (a) As used in this section, the following terms have the following meanings:

**P02** (1) “Events employee” means an employee of an owner, operator, affiliate, licensee, vendor, concessions operator, lessee, tenant, or subtenant of a professional baseball venue or professional baseball team, or one of their respective contractors or subcontractors, who works in any capacity during any event held at a professional baseball venue, unless the employee is hired for a specified, limited, period of time, and the employee has no expectation of an ongoing employment relationship.

**P03** (2) For purposes of this section, “event” means any event, whether public or private, that is held at a professional
baseball venue, including all professional and amateur sports events, games, concerts, shows, performances, conventions, or other entertainment events.

**P04** (3) “Professional baseball venue” means any venue where professional baseball games regularly are played.

**P05** (4) “Next regular payday” means the day designated by the employer of an events employee, pursuant to Section 204, for payment of wages earned during the payroll period, except where the events employee is discharged by the employer or where the events employee quits the employment.

**P06** (b) An events employee is entitled to receive payment of the wages earned and unpaid by the next regular payday, unless an events employee is discharged by the employer or the events employee quits the employment, in which case payment of final wages is governed by Sections 201 and
202, respectively.

**P07** (c) The payment of wages to an events employee covered by this section may be mailed to the events employee, paid by direct deposit to an account designated by the events employee, or made available to the events employee at a location specified by the employer in the county where the events employee was hired or performed labor.

**P08** The payment shall be deemed to have been made on the date that the events employee’s wages are mailed to the events employee, directly deposited, or made available to the events employee at the location specified by the employer, whichever is earlier.

**P09** (d) Events employees shall be deemed to be employed continuously and without interruption until their employment is terminated either by the employer or the events employee.

**P10** The conclusion of an event or series of events (whether it is a single game, concert, or event, or a series of games
in a homestand, or the end of the season for a professional baseball team), by itself, does not constitute a discharge, termination, layoff, or any other type of break in service.

**P11** (e) Nothing in this section prohibits the parties to a valid collective bargaining agreement from establishing alternative provisions for payment of wages to events employees covered by this section if those provisions do not exceed the time limitation established in Section 204.

**P12** (f) Nothing in this section should be read to affect the interpretation or application of Article 1 (commencing with Section 1251) of Chapter 5 of Part 1 of Division 1 of the Unemployment Insurance Code, including Section 1253.8 of that article.
-/

/-!
## Choices made where the text is open

- P02: "unless the employee is hired for a specified, limited, period of time, and the employee has no expectation of an ongoing employment relationship" is read as requiring both to be true to exclude the employee (one header fact).
- P11: the CBA alternative day is used only when the CBA is valid (given) and within the Section 204 limit; if it exceeds the limit the statutory next regular payday is used. Confirm that an alternative day earlier than the payday also controls.
- P11: the CBA alternative is not applied to discharged or quit employees, since their final wages go to Sections 201 and 202.
- P07: payment methods are described with "may"; the rules do not forbid any other method of payment. Whether other methods are allowed is not stated.
- P08: "whichever is earlier" is read as the earliest of whichever of the three events occurred. Whether the "made available" location must be in the county where hired or worked is assumed already satisfied (no header fact).
- Header: no fact says whether the wage payment was actually made on time, and no field compares paymentDeemedMadeDay to the due day; only the two functions are provided.
- Whether a valid CBA alternative (P11) can govern final wages of a discharged or quitting events employee, overriding P06's reference to Sections 201 and 202.
- Whether the CBA alternative applies if its day is later than the next regular payday but still within the Section 204 limit (header flag treats it as allowed; left out).
-/

/-!
## Points a checker marked as unclear or missing

- P11 CBA alternative is applied only while still employed, not to final pay on discharge/quit; a fair reading since P06 sends those to Sections 201/202.
- the exclusion (limited-period hire AND no expectation of ongoing employment) is one Bool, so the requirement that both hold is left to the caller.
- the P07 requirement that a made-available location be in the county where the employee was hired or worked is only in the field description of availableDay; an out-of-county availability cannot be expressed as invalid.
-/

namespace CaliforniaLaw.LAB.S201_8

/-- How the employment relationship ended, if at all. -/
inductive Separation where
  /-- Still employed; end of an event, series or season alone is not a break (P09, P10). -/
  | stillEmployed
  /-- Discharged by the employer (P06). -/
  | discharged
  /-- The employee quit (P06). -/
  | quit
  deriving DecidableEq, Repr

/-- Result of the wage timing question. -/
inductive WageDue where
  /-- Not an events employee covered by this section. -/
  | notCovered
  /-- Final wages are governed by Sections 201 or 202, not this section (P06). -/
  | governedByOtherSections
  /-- Wages are due by this day number (same scale as the input days). -/
  | dueBy (day : Nat)
  deriving DecidableEq, Repr

/-- An employee and the wages owed. -/
structure Case where
  /-- True if employed by an owner, operator, affiliate, licensee, vendor, concessions operator, lessee, tenant or subtenant of a professional baseball venue or team, or their contractor or subcontractor (P02). -/
  employedByCoveredEntity : Bool := false
  /-- True if the employee works in any capacity during any event at a professional baseball venue (a venue where professional baseball games regularly are played) (P02-P04). -/
  worksEventsAtBaseballVenue : Bool := false
  /-- True if hired for a specified, limited period of time with no expectation of an ongoing employment relationship (P02 exclusion). -/
  hiredForLimitedTimeNoExpectation : Bool := false
  /-- Separation status (P06, P09, P10). -/
  separation : Separation := Separation.stillEmployed
  /-- Day number of the next regular payday designated by the employer under Section 204 (P05). -/
  nextRegularPayday : Nat := 0
  /-- True if a valid collective bargaining agreement sets alternative payment provisions (P11). -/
  hasCBAAlternative : Bool := false
  /-- Day number by which the CBA requires payment (P11). -/
  cbaAlternativeDay : Nat := 0
  /-- True if the CBA alternative does not exceed the time limit in Section 204 (P11). -/
  cbaWithinSection204Limit : Bool := false
  /-- Day number the wages were mailed, if they were (P07, P08). -/
  mailedDay : Option Nat := none
  /-- Day number the wages were directly deposited, if they were (P07, P08). -/
  depositedDay : Option Nat := none
  /-- Day number the wages were made available at the employer's specified location in the county where hired or worked, if they were (P07, P08). -/
  availableDay : Option Nat := none
  deriving DecidableEq, Repr

/-- Helper: the person is an "events employee" (P02). -/
/- "'Events employee' means an employee of an owner, operator, ... or one of their respective contractors or subcontractors, who works in any capacity during any event held at a professional baseball venue, unless the employee is hired for a specified, limited, period of time, and the employee has no expectation of an ongoing employment relationship."
   The "unless" attaches to the whole definition; the exclusion needs both limited-time hiring and no expectation (one header fact). -/
def isEventsEmployee (c : Case) : Bool :=
  c.employedByCoveredEntity && c.worksEventsAtBaseballVenue && !c.hiredForLimitedTimeNoExpectation

/-- When wages earned and unpaid are due to the employee: by the next regular payday (or the valid CBA alternative day), governedByOtherSections if discharged or quit, notCovered if not an events employee (P02, P06, P11). Does NOT cover Unemployment Insurance Code (P12). -/
/- (b) "An events employee is entitled to receive payment of the wages earned and unpaid by the next regular payday, unless an events employee is discharged by the employer or the events employee quits the employment, in which case payment of final wages is governed by Sections 201 and 202, respectively."
   (d) "Events employees shall be deemed to be employed continuously ... The conclusion of an event or series of events ... by itself, does not constitute a discharge, termination, layoff, or any other type of break in service." (so stillEmployed stays due by payday)
   (e) "Nothing in this section prohibits the parties to a valid collective bargaining agreement from establishing alternative provisions ... if those provisions do not exceed the time limitation established in Section 204." The CBA day is used only when it is within the Section 204 limit. -/
def wageDue (c : Case) : WageDue :=
  if !isEventsEmployee c then WageDue.notCovered
  else
    match c.separation with
    | Separation.stillEmployed =>
        if c.hasCBAAlternative && c.cbaWithinSection204Limit
        then WageDue.dueBy c.cbaAlternativeDay
        else WageDue.dueBy c.nextRegularPayday
    | Separation.discharged => WageDue.governedByOtherSections
    | Separation.quit => WageDue.governedByOtherSections

/-- Day number on which payment is deemed made: the earliest of the mailed, deposited and made-available days; none if none occurred (P08). -/
/- (c) "The payment shall be deemed to have been made on the date that the events employee's wages are mailed to the events employee, directly deposited, or made available to the events employee at the location specified by the employer, whichever is earlier." -/
def paymentDeemedMadeDay (c : Case) : Option Nat :=
  match [c.mailedDay, c.depositedDay, c.availableDay].filterMap id with
  | [] => none
  | x :: xs => some (xs.foldl min x)

/-- Helper for tests: a covered events employee. -/
def sample : Case :=
  { employedByCoveredEntity := true, worksEventsAtBaseballVenue := true, nextRegularPayday := 20 }

#guard wageDue sample == WageDue.dueBy 20
#guard wageDue {} == WageDue.notCovered
#guard wageDue { sample with hiredForLimitedTimeNoExpectation := true } == WageDue.notCovered
#guard wageDue { sample with employedByCoveredEntity := false } == WageDue.notCovered
#guard wageDue { sample with separation := Separation.discharged } == WageDue.governedByOtherSections
#guard wageDue { sample with separation := Separation.quit } == WageDue.governedByOtherSections
#guard wageDue { sample with hasCBAAlternative := true, cbaAlternativeDay := 15, cbaWithinSection204Limit := true } == WageDue.dueBy 15
#guard wageDue { sample with hasCBAAlternative := true, cbaAlternativeDay := 30, cbaWithinSection204Limit := false } == WageDue.dueBy 20
#guard paymentDeemedMadeDay {} == none
#guard paymentDeemedMadeDay { mailedDay := some 10 } == some 10
#guard paymentDeemedMadeDay { mailedDay := some 10, depositedDay := some 8, availableDay := some 12 } == some 8
#guard paymentDeemedMadeDay { depositedDay := some 9, availableDay := some 9 } == some 9

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- events employee, still employed (P02 P06): due by next regular payday
#guard (wageDue {employedByCoveredEntity := true, worksEventsAtBaseballVenue := true, nextRegularPayday := 10} == WageDue.dueBy 10)

-- not employed by covered entity (P02): not an events employee
#guard (wageDue {employedByCoveredEntity := false, worksEventsAtBaseballVenue := true, nextRegularPayday := 10} == WageDue.notCovered)

-- does not work events (P02): must work during events at a baseball venue
#guard (wageDue {employedByCoveredEntity := true, worksEventsAtBaseballVenue := false, nextRegularPayday := 10} == WageDue.notCovered)

-- hired for limited time, no expectation (P02): excluded from events employee definition
#guard (wageDue {employedByCoveredEntity := true, worksEventsAtBaseballVenue := true, hiredForLimitedTimeNoExpectation := true, nextRegularPayday := 10} == WageDue.notCovered)

-- discharged (P06): governed by Section 201
#guard (wageDue {employedByCoveredEntity := true, worksEventsAtBaseballVenue := true, separation := Separation.discharged, nextRegularPayday := 10} == WageDue.governedByOtherSections)

-- quit (P06): governed by Section 202
#guard (wageDue {employedByCoveredEntity := true, worksEventsAtBaseballVenue := true, separation := Separation.quit, nextRegularPayday := 10} == WageDue.governedByOtherSections)

-- not covered and discharged (P02 P06): section applies only to events employees
#guard (wageDue {employedByCoveredEntity := false, worksEventsAtBaseballVenue := true, separation := Separation.discharged} == WageDue.notCovered)

-- valid CBA within 204 limit (P11): CBA alternative permitted when within 204 limit
#guard (wageDue {employedByCoveredEntity := true, worksEventsAtBaseballVenue := true, nextRegularPayday := 10, hasCBAAlternative := true, cbaAlternativeDay := 7, cbaWithinSection204Limit := true} == WageDue.dueBy 7)

-- CBA exceeding 204 limit (P06 P11): alternative only allowed if it does not exceed 204 limit
#guard (wageDue {employedByCoveredEntity := true, worksEventsAtBaseballVenue := true, nextRegularPayday := 10, hasCBAAlternative := true, cbaAlternativeDay := 20, cbaWithinSection204Limit := false} == WageDue.dueBy 10)

-- no CBA though flags set (P06 P11): no CBA alternative exists
#guard (wageDue {employedByCoveredEntity := true, worksEventsAtBaseballVenue := true, nextRegularPayday := 10, hasCBAAlternative := false, cbaAlternativeDay := 3, cbaWithinSection204Limit := true} == WageDue.dueBy 10)

-- no payment made (P08): nothing mailed, deposited or made available
#guard (paymentDeemedMadeDay {} == (none : Option Nat))

-- mailed only (P08): date mailed
#guard (paymentDeemedMadeDay {mailedDay := some 5} == some 5)

-- deposited only (P08): date deposited
#guard (paymentDeemedMadeDay {depositedDay := some 9} == some 9)

-- available only (P08): date made available
#guard (paymentDeemedMadeDay {availableDay := some 4} == some 4)

-- all three, deposit earliest (P08): whichever is earlier
#guard (paymentDeemedMadeDay {mailedDay := some 5, depositedDay := some 3, availableDay := some 8} == some 3)

-- deposit and available, available earlier (P08): whichever is earlier
#guard (paymentDeemedMadeDay {depositedDay := some 4, availableDay := some 2} == some 2)

-- mailed and available same day (P08): tie
#guard (paymentDeemedMadeDay {mailedDay := some 6, availableDay := some 6} == some 6)

-- mailed earlier than deposit (P08): whichever is earlier
#guard (paymentDeemedMadeDay {mailedDay := some 1, depositedDay := some 2} == some 1)

end CaliforniaLaw.LAB.S201_8
