/-!
# Labor Code § 1294.4

Status: **passed**

## The law

Stats. 1995, Ch. 887, Sec. 6 (SB 443, 1995-96 session). In force from 1996-01-01.

**P01** Nothing in this chapter shall be construed to prohibit a minor engaged in the delivery of newspapers to consumers from making deliveries by foot, bicycle, public transportation, or by an automobile driven by a person 16 years of age or older.
-/

/-!
## Choices made where the text is open

- P01: "driven by a person 16 years of age or older" could be read as also limiting the other methods, but I read it as attaching only to the automobile.
- P01: the chapter itself is not in the section, so whether a method outside the list is prohibited is left as notAddressed.
-/

namespace CaliforniaLaw.LAB.S1294_4

/-- How the minor makes the delivery. -/
inductive Method where
  /-- On foot (P01). -/
  | foot
  /-- By bicycle (P01). -/
  | bicycle
  /-- By public transportation (P01). -/
  | publicTransport
  /-- By automobile (P01). -/
  | automobile
  /-- Any other method; the section says nothing about it. -/
  | other
  deriving DecidableEq, Repr

/-- Result type. -/
inductive Answer where
  /-- The section says the chapter shall not be construed to prohibit it. -/
  | notProhibitedByChapter
  /-- The section does not address it. -/
  | notAddressed
  deriving DecidableEq, Repr

/-- Facts about one newspaper delivery by a minor. -/
structure Case where
  /-- The person is a minor engaged in delivering newspapers to consumers (P01). -/
  isMinorDeliveringNewspapersToConsumers : Bool := true
  /-- Method of delivery (P01). -/
  method : Method := .foot
  /-- Age in years of the automobile driver; only matters for automobile (P01). -/
  driverAge : Nat := 0
  deriving DecidableEq, Repr

/-- Whether this section confirms the chapter does not prohibit the delivery: notProhibitedByChapter for a minor newspaper deliverer by foot, bicycle, public transportation, or automobile driven by someone 16 or older; otherwise notAddressed. Does NOT say the delivery is lawful under other laws. -/
-- "Nothing in this chapter shall be construed to prohibit a minor engaged in the delivery of newspapers to consumers from making deliveries by foot, bicycle, public transportation, or by an automobile driven by a person 16 years of age or older."
-- The age condition attaches only to the automobile.
def deliveryAnswer (c : Case) : Answer :=
  if c.isMinorDeliveringNewspapersToConsumers then
    match c.method with
    | .foot => .notProhibitedByChapter
    | .bicycle => .notProhibitedByChapter
    | .publicTransport => .notProhibitedByChapter
    | .automobile => if c.driverAge ≥ 16 then .notProhibitedByChapter else .notAddressed
    | .other => .notAddressed
  else .notAddressed

#guard deliveryAnswer {} == .notProhibitedByChapter
#guard deliveryAnswer { method := .bicycle } == .notProhibitedByChapter
#guard deliveryAnswer { method := .publicTransport } == .notProhibitedByChapter
#guard deliveryAnswer { method := .automobile, driverAge := 16 } == .notProhibitedByChapter
#guard deliveryAnswer { method := .automobile, driverAge := 15 } == .notAddressed
#guard deliveryAnswer { method := .automobile, driverAge := 17 } == .notProhibitedByChapter
#guard deliveryAnswer { method := .other } == .notAddressed
#guard deliveryAnswer { isMinorDeliveringNewspapersToConsumers := false } == .notAddressed
#guard deliveryAnswer { method := .foot, driverAge := 5 } == .notProhibitedByChapter

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- foot (P01): by foot listed
#guard (deliveryAnswer {method := Method.foot} == Answer.notProhibitedByChapter)

-- bicycle (P01): bicycle listed
#guard (deliveryAnswer {method := Method.bicycle} == Answer.notProhibitedByChapter)

-- public transport (P01): public transportation listed
#guard (deliveryAnswer {method := Method.publicTransport} == Answer.notProhibitedByChapter)

-- car driver 16 (P01): 16 or older
#guard (deliveryAnswer {method := Method.automobile, driverAge := 16} == Answer.notProhibitedByChapter)

-- car driver 17 (P01): over 16
#guard (deliveryAnswer {method := Method.automobile, driverAge := 17} == Answer.notProhibitedByChapter)

-- car driver 15 (P01): under 16
#guard (deliveryAnswer {method := Method.automobile, driverAge := 15} == Answer.notAddressed)

-- car driver 0 (P01): under 16
#guard (deliveryAnswer {method := Method.automobile} == Answer.notAddressed)

-- car driver 40 (P01): adult driver
#guard (deliveryAnswer {method := Method.automobile, driverAge := 40} == Answer.notProhibitedByChapter)

-- other method (P01): not listed
#guard (deliveryAnswer {method := Method.other} == Answer.notAddressed)

-- other method older driver (P01): not listed even with adult driver
#guard (deliveryAnswer {method := Method.other, driverAge := 20} == Answer.notAddressed)

-- not newspaper minor, foot (P01): section covers minors delivering newspapers
#guard (deliveryAnswer {isMinorDeliveringNewspapersToConsumers := false} == Answer.notAddressed)

-- not newspaper minor, car 30 (P01): section covers minors delivering newspapers
#guard (deliveryAnswer {isMinorDeliveringNewspapersToConsumers := false, method := Method.automobile, driverAge := 30} == Answer.notAddressed)

-- bicycle driver age irrelevant (P01): age matters only for automobile
#guard (deliveryAnswer {method := Method.bicycle, driverAge := 5} == Answer.notProhibitedByChapter)

end CaliforniaLaw.LAB.S1294_4
