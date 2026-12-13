/-!
# Code of Civil Procedure § 345

Status: **passed**

## The law

Stats. 1984, Ch. 797, Sec. 1. In force from between 1984-01-01 and 1986-01-01 (exact day not in files).

**P01** The limitations prescribed in this chapter apply to actions brought in the name of the state or county or for the benefit of the state or county, in the same manner as to actions by private parties.

**P02** Accounts for the support of patients at state or county hospitals are book accounts as defined in Section 337a, and actions on them may be commenced at any time within four years after the last date of service or the last date of payment.
-/

/-!
## Choices made where the text is open

- P02: "the last date of service or the last date of payment": I take the later of the two as the start of the four years (as the header says). The text could also mean either date gives a separate chance, or the earlier date starts the clock.
- P02: should the patient-support rule need the action to be brought by or for the state or county (P01 field byOrForStateOrCounty)? I did not require it; the account field alone decides.
- P02: four years from 29 February: I use 28 February when the target year is not a leap year; 1 March is also possible.
- P02: "within four years after" is read as allowing commencement on the same calendar day four years later.
- P02: whether the account is a "book account as defined in Section 337a" is taken as the given yes/no field.
- P01: the other limitation periods in the chapter are not in this section and are not modelled.
- Whether the action must be brought by or for the state or county for P02 to apply (byOrForStateOrCounty = false); left out.
-/

/-!
## Points a checker marked as unclear or missing

- 'Within four years after the last date of service or the last date of payment' is coded as four years from the later of the two dates. That is the most natural reading: an action within 4 years of either date satisfies the words.
- For a start date of 29 February, four years later in a non-leap year is taken as 28 February. Some might choose 1 March. The section does not say.
- P02 does not require the plaintiff to be the state or a county, and the code does not require it either.
- P01 (state and county actions are subject to the chapter's limits) is not tied to any answer, because the other limitation periods are outside this section. byOrForStateOrCounty is unused.
-/

namespace CaliforniaLaw.CCP.S345

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month 1-31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about an action by or for the state or a county. -/
structure Case where
  /-- P01: the action is brought in the name of, or for the benefit of, the state or a county. -/
  byOrForStateOrCounty : Bool := true
  /-- P02: the claim is an account for the support of a patient at a state or county hospital (a book account as defined in Section 337a). -/
  patientSupportAccountAtStateOrCountyHospital : Bool := false
  /-- P02: date of the last service on the account, if any. -/
  lastServiceDate : Option Date := none
  /-- P02: date of the last payment on the account, if any. -/
  lastPaymentDate : Option Date := none
  /-- P02: date the action was commenced. -/
  commencedDate : Date := {}
  deriving DecidableEq, Repr

-- Helper: Gregorian leap year.
def isLeap (y : Nat) : Bool := (y % 4 == 0 && y % 100 != 0) || y % 400 == 0

-- Helper: the same calendar day four years later (29 February moves to 28 February if the
-- target year is not a leap year).
def addFourYears (d : Date) : Date :=
  if d.month == 2 && d.day == 29 && !isLeap (d.year + 4)
  then { year := d.year + 4, month := 2, day := 28 }
  else { year := d.year + 4, month := d.month, day := d.day }

-- Helper: a is on or before b.
def dateLe (a b : Date) : Bool :=
  decide (a.year < b.year) ||
    (a.year == b.year && (decide (a.month < b.month) || (a.month == b.month && decide (a.day ≤ b.day))))

-- Helper: the later of two dates.
def laterDate (a b : Date) : Date := if dateLe a b then b else a

/-- The last day on which an action on a patient-support account may be commenced under P02: four years after the later of the last service date and last payment date (whichever exist). none if the claim is not such an account or neither date exists. Does NOT cover other limitation periods in the chapter. -/
-- "actions on them may be commenced at any time within four years after the last date of service
-- or the last date of payment."
-- Reading: "or" means the later of the two dates starts the four years (as the header says).
-- Whether the action must also be by the state or county (P01) is not required here.
def filingDeadline (c : Case) : Option Date :=
  if c.patientSupportAccountAtStateOrCountyHospital then
    match c.lastServiceDate, c.lastPaymentDate with
    | some a, some b => some (addFourYears (laterDate a b))
    | some a, none => some (addFourYears a)
    | none, some b => some (addFourYears b)
    | none, none => none
  else none

/-- True if the action on a patient-support account was commenced on or before that deadline. False if the claim is not such an account or no deadline exists. Does NOT say whether other limitation periods bar an ordinary claim. -/
-- "may be commenced at any time within four years after ..." : commencing on the deadline day is in time.
def commencedInTime (c : Case) : Bool :=
  match filingDeadline c with
  | some d => dateLe c.commencedDate d
  | none => false

-- Tests
#guard filingDeadline ({ patientSupportAccountAtStateOrCountyHospital := true, lastServiceDate := some { year := 2020, month := 3, day := 15 } } : Case) = some { year := 2024, month := 3, day := 15 }
#guard filingDeadline ({ patientSupportAccountAtStateOrCountyHospital := true, lastPaymentDate := some { year := 2021, month := 6, day := 1 } } : Case) = some { year := 2025, month := 6, day := 1 }
#guard filingDeadline ({ patientSupportAccountAtStateOrCountyHospital := true, lastServiceDate := some { year := 2020, month := 3, day := 15 }, lastPaymentDate := some { year := 2021, month := 6, day := 1 } } : Case) = some { year := 2025, month := 6, day := 1 }
#guard filingDeadline ({ patientSupportAccountAtStateOrCountyHospital := true, lastServiceDate := some { year := 2022, month := 3, day := 15 }, lastPaymentDate := some { year := 2021, month := 6, day := 1 } } : Case) = some { year := 2026, month := 3, day := 15 }
#guard filingDeadline ({ patientSupportAccountAtStateOrCountyHospital := true } : Case) = none
#guard filingDeadline ({ lastServiceDate := some { year := 2020, month := 3, day := 15 } } : Case) = none
#guard filingDeadline ({ patientSupportAccountAtStateOrCountyHospital := true, lastServiceDate := some { year := 2096, month := 2, day := 29 } } : Case) = some { year := 2100, month := 2, day := 28 }
#guard filingDeadline ({ patientSupportAccountAtStateOrCountyHospital := true, lastServiceDate := some { year := 2020, month := 2, day := 29 } } : Case) = some { year := 2024, month := 2, day := 29 }
#guard commencedInTime ({ patientSupportAccountAtStateOrCountyHospital := true, lastServiceDate := some { year := 2020, month := 3, day := 15 }, commencedDate := { year := 2024, month := 3, day := 15 } } : Case) = true
#guard commencedInTime ({ patientSupportAccountAtStateOrCountyHospital := true, lastServiceDate := some { year := 2020, month := 3, day := 15 }, commencedDate := { year := 2024, month := 3, day := 16 } } : Case) = false
#guard commencedInTime ({ patientSupportAccountAtStateOrCountyHospital := true, lastServiceDate := some { year := 2020, month := 3, day := 15 }, commencedDate := { year := 2024, month := 3, day := 14 } } : Case) = true
#guard commencedInTime ({ patientSupportAccountAtStateOrCountyHospital := true, lastServiceDate := some { year := 2020, month := 3, day := 15 }, commencedDate := { year := 2025, month := 1, day := 1 } } : Case) = false
#guard commencedInTime ({ lastServiceDate := some { year := 2020, month := 3, day := 15 }, commencedDate := { year := 2021, month := 1, day := 1 } } : Case) = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- service only (P02): four years after last service
#guard (filingDeadline {patientSupportAccountAtStateOrCountyHospital := true, lastServiceDate := some ⟨2018, 3, 15⟩} == (some ⟨2022, 3, 15⟩ : Option Date))

-- payment only (P02): four years after last payment
#guard (filingDeadline {patientSupportAccountAtStateOrCountyHospital := true, lastPaymentDate := some ⟨2019, 6, 1⟩} == (some ⟨2023, 6, 1⟩ : Option Date))

-- payment later than service (P02): action may be commenced within four years after either date, so the later governs
#guard (filingDeadline {patientSupportAccountAtStateOrCountyHospital := true, lastServiceDate := some ⟨2018, 3, 15⟩, lastPaymentDate := some ⟨2019, 6, 1⟩} == (some ⟨2023, 6, 1⟩ : Option Date))

-- service later than payment (P02): later date governs
#guard (filingDeadline {patientSupportAccountAtStateOrCountyHospital := true, lastServiceDate := some ⟨2020, 5, 5⟩, lastPaymentDate := some ⟨2019, 1, 1⟩} == (some ⟨2024, 5, 5⟩ : Option Date))

-- leap day payment (P02): four years later is also Feb 29
#guard (filingDeadline {patientSupportAccountAtStateOrCountyHospital := true, lastPaymentDate := some ⟨2020, 2, 29⟩} == (some ⟨2024, 2, 29⟩ : Option Date))

-- not a patient account (P02): P02 only for patient support accounts
#guard (filingDeadline {patientSupportAccountAtStateOrCountyHospital := false, lastServiceDate := some ⟨2018, 3, 15⟩} == (none : Option Date))

-- no dates (P02): no date to count from
#guard (filingDeadline {patientSupportAccountAtStateOrCountyHospital := true} == (none : Option Date))

-- commenced on deadline (P02): within four years
#guard (commencedInTime {patientSupportAccountAtStateOrCountyHospital := true, lastServiceDate := some ⟨2018, 3, 15⟩, commencedDate := ⟨2022, 3, 15⟩} == true)

-- commenced day before deadline (P02): within four years
#guard (commencedInTime {patientSupportAccountAtStateOrCountyHospital := true, lastServiceDate := some ⟨2018, 3, 15⟩, commencedDate := ⟨2022, 3, 14⟩} == true)

-- commenced day after deadline (P02): over four years
#guard (commencedInTime {patientSupportAccountAtStateOrCountyHospital := true, lastServiceDate := some ⟨2018, 3, 15⟩, commencedDate := ⟨2022, 3, 16⟩} == false)

-- late after service but in time after payment (P02): within four years after last payment
#guard (commencedInTime {patientSupportAccountAtStateOrCountyHospital := true, lastServiceDate := some ⟨2018, 3, 15⟩, lastPaymentDate := some ⟨2019, 6, 1⟩, commencedDate := ⟨2023, 1, 1⟩} == true)

-- late after both dates (P02): over four years after both
#guard (commencedInTime {patientSupportAccountAtStateOrCountyHospital := true, lastServiceDate := some ⟨2018, 3, 15⟩, lastPaymentDate := some ⟨2019, 6, 1⟩, commencedDate := ⟨2023, 6, 2⟩} == false)

-- not a patient account, commenced (P02): header: false if not such an account
#guard (commencedInTime {patientSupportAccountAtStateOrCountyHospital := false, lastServiceDate := some ⟨2018, 3, 15⟩, commencedDate := ⟨2019, 1, 1⟩} == false)

-- no dates, commenced (P02): no deadline exists
#guard (commencedInTime {patientSupportAccountAtStateOrCountyHospital := true, commencedDate := ⟨2019, 1, 1⟩} == false)

end CaliforniaLaw.CCP.S345
