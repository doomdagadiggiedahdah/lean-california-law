/-!
# Labor Code § 201.6

Status: **passed**

## The law

Stats. 2019, Ch. 253, Sec. 2 (SB 671, 2019-20 session). In force from 2019-09-05.

**P01** (a) As used in this section:

**P02** (1) “Print shoot employee” means an individual hired for a period of limited duration to render services relating to or supporting a still image shoot, including film or digital photography, for use in print, digital, or internet media.

**P03** (2) “Next regular payday” means the day designated by the employer, pursuant to Section 204, for payment of wages earned during the payroll period in which the termination occurs.

**P04** (3) “Time of termination” is when the employment relationship ends, whether by discharge, layoff, resignation,
completion of employment for a specified term, or otherwise.

**P05** (b) A print shoot employee is entitled to receive payment of the wages earned and unpaid at the time of termination by the next regular payday.

**P06** (c) The payment of wages to employees covered by this section may be mailed to the employee or made available to the employee at a location specified by the employer in the county where the employee was hired or performed labor.

**P07** The payment shall be deemed to have been made on the date that the employee’s wages are mailed to the employee or made available to the employee at the location specified by the employer, whichever is earlier.

**P08** (d) Nothing in this section prohibits the parties to a valid collective
bargaining agreement from establishing alternative provisions for final payment of wages to employees covered by this section if those provisions do not exceed the time limitation established in Section 204.
-/

/-!
## Choices made where the text is open

- A valid collective bargaining agreement's alternative day is used when it is within the Section 204 limit, even if it is later than the next regular payday (within the limit). Confirm.
- The section does not say whether a CBA alternative applies to someone who is not a print shoot employee; rules return none for non-print-shoot employees.
-/

/-!
## Points a checker marked as unclear or missing

- P08 only says a CBA alternative is 'not prohibited'. The code lets a CBA day within the §204 limit replace the next regular payday, even if it is later. That is a fair reading.
- The requirement that the pickup location be in the county where the employee was hired or worked (P06) is folded into the availableDay field. Making pay available at a location outside that county cannot be expressed.
- The code does not compute whether a payment was late. It only gives the due day and the day payment is deemed made, so the comparison is left to the reader.
-/

namespace CaliforniaLaw.LAB.S201_6

/-- Facts about wages owed to a print shoot employee at termination (LAB 201.6). Days are day numbers on a single calendar count. -/
structure Case where
  /-- Hired for a limited duration to render services relating to or supporting a still image shoot for print, digital or internet media (P02). -/
  isPrintShootEmployee : Bool := false
  /-- Day the employment relationship ended, by any means (P04). -/
  terminationDay : Nat := 0
  /-- Next regular payday: the employer's designated payday under Section 204 for the payroll period in which termination occurs (P03). -/
  nextRegularPayday : Nat := 0
  /-- Wages earned and unpaid at termination, in cents (P05). -/
  unpaidWagesCents : Nat := 0
  /-- Day the wages were mailed to the employee, if mailed (P06, P07). -/
  mailedDay : Option Nat := none
  /-- Day the wages were made available at the employer's specified location in the county where the employee was hired or worked, if so (P06, P07). -/
  availableDay : Option Nat := none
  /-- A valid collective bargaining agreement sets an alternative final-payment day (P08). -/
  cbaAlternativeDay : Option Nat := none
  /-- That alternative does not exceed the Section 204 time limit (P08); one yes/no from another section. -/
  cbaWithinSection204Limit : Bool := false
  deriving DecidableEq, Repr

/-- Last day by which wages must be paid: none if not a print shoot employee; the CBA alternative day if valid and within the Section 204 limit; otherwise the next regular payday (P05, P08). -/
-- "(b) A print shoot employee is entitled to receive payment of the wages earned and unpaid at the
-- time of termination by the next regular payday."
-- "(d) Nothing in this section prohibits the parties to a valid collective bargaining agreement
-- from establishing alternative provisions for final payment of wages ... if those provisions do
-- not exceed the time limitation established in Section 204."
def wagesDueByDay (c : Case) : Option Nat :=
  if !c.isPrintShootEmployee then none
  else
    match c.cbaAlternativeDay with
    | some d => if c.cbaWithinSection204Limit then some d else some c.nextRegularPayday
    | none => some c.nextRegularPayday

/-- Day payment is deemed made: the earlier of the mailed day and available day if both exist, else whichever exists; none if neither (P07). -/
-- "The payment shall be deemed to have been made on the date that the employee's wages are mailed
-- to the employee or made available to the employee at the location specified by the employer,
-- whichever is earlier."
def paymentDeemedMadeDay (c : Case) : Option Nat :=
  match c.mailedDay, c.availableDay with
  | some m, some a => some (Nat.min m a)
  | some m, none => some m
  | none, some a => some a
  | none, none => none

#guard wagesDueByDay {} = none
#guard wagesDueByDay { isPrintShootEmployee := true, nextRegularPayday := 10 } = some 10
#guard wagesDueByDay { isPrintShootEmployee := true, nextRegularPayday := 10, cbaAlternativeDay := some 5, cbaWithinSection204Limit := true } = some 5
#guard wagesDueByDay { isPrintShootEmployee := true, nextRegularPayday := 10, cbaAlternativeDay := some 20, cbaWithinSection204Limit := false } = some 10
#guard wagesDueByDay { isPrintShootEmployee := true, nextRegularPayday := 10, cbaWithinSection204Limit := true } = some 10
#guard wagesDueByDay { isPrintShootEmployee := false, nextRegularPayday := 10, cbaAlternativeDay := some 5, cbaWithinSection204Limit := true } = none
#guard paymentDeemedMadeDay {} = none
#guard paymentDeemedMadeDay { mailedDay := some 7 } = some 7
#guard paymentDeemedMadeDay { availableDay := some 9 } = some 9
#guard paymentDeemedMadeDay { mailedDay := some 7, availableDay := some 9 } = some 7
#guard paymentDeemedMadeDay { mailedDay := some 9, availableDay := some 7 } = some 7
#guard paymentDeemedMadeDay { mailedDay := some 8, availableDay := some 8 } = some 8

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- not a print shoot employee (P02 P05): section covers print shoot employees only
#guard (wagesDueByDay {isPrintShootEmployee := false, terminationDay := 5, nextRegularPayday := 20} == (none : Option Nat))

-- print shoot employee, no CBA (P05): by next regular payday
#guard (wagesDueByDay {isPrintShootEmployee := true, terminationDay := 5, nextRegularPayday := 20} == some 20)

-- valid CBA earlier day within limit (P08): CBA alternative within 204 limit
#guard (wagesDueByDay {isPrintShootEmployee := true, terminationDay := 5, nextRegularPayday := 20, cbaAlternativeDay := some 15, cbaWithinSection204Limit := true} == some 15)

-- CBA day exceeds 204 limit (P08): CBA alternative not permitted
#guard (wagesDueByDay {isPrintShootEmployee := true, terminationDay := 5, nextRegularPayday := 20, cbaAlternativeDay := some 15, cbaWithinSection204Limit := false} == some 20)

-- within-limit flag without CBA (P05 P08): no alternative established
#guard (wagesDueByDay {isPrintShootEmployee := true, terminationDay := 5, nextRegularPayday := 20, cbaWithinSection204Limit := true} == some 20)

-- not employee with CBA (P02 P08): not covered
#guard (wagesDueByDay {isPrintShootEmployee := false, nextRegularPayday := 20, cbaAlternativeDay := some 15, cbaWithinSection204Limit := true} == (none : Option Nat))

-- CBA later day within limit (P08): alternative allowed if within 204 limit
#guard (wagesDueByDay {isPrintShootEmployee := true, terminationDay := 5, nextRegularPayday := 20, cbaAlternativeDay := some 25, cbaWithinSection204Limit := true} == some 25)

-- termination on payday (P05): next regular payday
#guard (wagesDueByDay {isPrintShootEmployee := true, terminationDay := 5, nextRegularPayday := 5} == some 5)

-- neither mailed nor available (P07): no payment
#guard (paymentDeemedMadeDay {} == (none : Option Nat))

-- mailed only (P07): mailing date
#guard (paymentDeemedMadeDay {mailedDay := some 10} == some 10)

-- available only (P07): made available date
#guard (paymentDeemedMadeDay {availableDay := some 12} == some 12)

-- mailed earlier (P07): whichever is earlier
#guard (paymentDeemedMadeDay {mailedDay := some 10, availableDay := some 12} == some 10)

-- available earlier (P07): whichever is earlier
#guard (paymentDeemedMadeDay {mailedDay := some 12, availableDay := some 10} == some 10)

-- same day (P07): both same day
#guard (paymentDeemedMadeDay {mailedDay := some 7, availableDay := some 7} == some 7)

-- mailed day 0 (P07): earlier
#guard (paymentDeemedMadeDay {mailedDay := some 0, availableDay := some 5} == some 0)

-- available one day earlier (P07): earlier by one
#guard (paymentDeemedMadeDay {mailedDay := some 11, availableDay := some 10} == some 10)

end CaliforniaLaw.LAB.S201_6
