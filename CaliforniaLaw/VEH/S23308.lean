/-!
# Vehicle Code § 23308

Status: **passed**

## The law

Stats. 2022, Ch. 969, Sec. 8 (AB 2594, 2021-22 session). In force from 2024-07-01.

**P01** (a) Subject to extenuating circumstances and holidays, the hours during which one of the issuing or processing agency’s offices or customer service centers are open to the public to provide customer service related to electronic toll collection shall include at least five hours per week between the hours of 6 a.m. to 8 a.m. or 5 p.m. to 7 p.m., or on a Saturday.

**P02** (b) A person shall be able to conduct all of the following transactions at either the issuing agency’s office or customer service center:

**P03** (1) Acquire the issuing agency’s transponder or other electronic toll payment device.

**P04** (2) Load money onto an account with
the issuing agency.

**P05** (3) Pay a toll notice, including fines and penalties.

**P06** (4) Register or remove a license plate to or from a transponder or other electronic toll payment device account with the issuing agency for payment of tolls.

**P07** (c) Except as otherwise provided in subdivision (b) of Section 23306, the issuing agency shall not charge persons paying cash an additional transaction fee for any transaction listed in paragraphs (1) to (3), inclusive, of subdivision (b) that are conducted at the issuing or processing agency’s office, or customer service center.

**P08** There shall be at least one issuing or processing agency’s office or customer service center within the issuing agency’s jurisdiction.

**P09** (d) The issuing agency shall have two or more physical locations
within each county in which a toll facility operated by the issuing agency is located for purposes of conducting the transactions set forth in paragraphs (2) and (3) of subdivision (b).

**P10** (e) This section shall become operative on July 1, 2024.
-/

/-!
## Choices made where the text is open

- P01: "at least five hours per week between 6-8 a.m. or 5-7 p.m., or on a Saturday" is read as five hours in total across those windows (300 minutes), not five hours in each window. Please confirm.
- P01: it is unclear whether the hours must be at each office or only at "one of" the offices; I give one weekly minimum without saying which office.
- P02: "at either the issuing agency's office or customer service center" is read as: at least one of them must offer all four transactions.
- P07: the no-fee rule is read as applying only to cash payers at the office or center, for transactions (1) to (3), and not when the 23306(b) exception applies. The header does not say what 23306(b) covers.
- P09: "two or more physical locations" is read as any physical locations (not only offices) that can do loading money and paying toll notices.
- The header has no field for the one-office-per-jurisdiction minimum (P08), so it is not modelled.
- "Subject to extenuating circumstances and holidays" may only reduce the five-hour minimum rather than remove it; the header's 0 is one reading. I left the holiday/extenuating case out.
-/

namespace CaliforniaLaw.VEH.S23308

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 2024
  /-- Month, 1 to 12. -/
  month : Nat := 7
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Transaction types in subdivision (b) (P03 to P06). -/
inductive Transaction where
  /-- Acquire the issuing agency's transponder or other device (b)(1). -/
  | acquireDevice
  /-- Load money onto an account (b)(2). -/
  | loadMoney
  /-- Pay a toll notice, including fines and penalties (b)(3). -/
  | payTollNotice
  /-- Register or remove a license plate on a device account (b)(4). -/
  | registerPlate
  deriving DecidableEq, Repr

structure Case where
  /-- The date in question; the section is operative from 2024-07-01 (P10). -/
  date : Date := {}
  /-- The transaction asked about (P02 to P06). -/
  transaction : Transaction := Transaction.acquireDevice
  /-- The person pays in cash (P07). -/
  payingCash : Bool := false
  /-- The transaction is conducted at the issuing or processing agency's office or customer service center (P07). -/
  atOfficeOrCenter : Bool := true
  /-- The exception in subdivision (b) of Section 23306 applies to the fee; one yes/no field since this section does not define it (P07). -/
  exception23306b : Bool := false
  /-- Extenuating circumstances or a holiday affect the week in question (P01). -/
  extenuatingOrHoliday : Bool := false
  /-- A toll facility operated by the issuing agency is located in the county asked about (P09). -/
  countyHasAgencyTollFacility : Bool := false
  deriving DecidableEq, Repr

/- P10: "This section shall become operative on July 1, 2024." -/
def isOperative (d : Date) : Bool :=
  decide (d.year > 2024) || (d.year == 2024 && (decide (d.month > 7) || (d.month == 7 && decide (d.day ≥ 1))))

/-- Minimum number of minutes per week the offices or customer service centers must be open to the public for electronic toll collection customer service between 6-8 a.m. or 5-7 p.m., or on a Saturday; 0 if not operative or extenuating circumstances or holidays apply. -/
/- P01: "Subject to extenuating circumstances and holidays, the hours during which one of the issuing or processing agency’s offices or customer service centers are open to the public ... shall include at least five hours per week between the hours of 6 a.m. to 8 a.m. or 5 p.m. to 7 p.m., or on a Saturday."
   Plainest reading: five hours (300 minutes) in total across those windows, not five in each. -/
def minExtendedHoursMinutesPerWeek (c : Case) : Nat :=
  if isOperative c.date && !c.extenuatingOrHoliday then 300 else 0

/-- True if the person must be able to conduct this transaction at the issuing agency's office or customer service center. -/
/- P02: "A person shall be able to conduct all of the following transactions at either the issuing agency’s office or customer service center:" (1) acquire the device, (2) load money, (3) pay a toll notice, (4) register or remove a plate. All four listed, so each is required once operative. -/
def transactionMustBeAvailable (c : Case) : Bool :=
  match c.transaction with
  | Transaction.acquireDevice => isOperative c.date
  | Transaction.loadMoney => isOperative c.date
  | Transaction.payTollNotice => isOperative c.date
  | Transaction.registerPlate => isOperative c.date

/-- Maximum additional transaction fee in cents the agency may charge a person paying cash for this transaction at the office or center; none means this section sets no limit (e.g. transaction is plate registration, not at the office, not cash, 23306(b) exception, or not operative). -/
/- P07: "Except as otherwise provided in subdivision (b) of Section 23306, the issuing agency shall not charge persons paying cash an additional transaction fee for any transaction listed in paragraphs (1) to (3), inclusive, of subdivision (b) that are conducted at the issuing or processing agency’s office, or customer service center."
   Paragraph (4), plate registration, is not covered. -/
def maxCashFeeCents (c : Case) : Option Nat :=
  let listed :=
    match c.transaction with
    | Transaction.registerPlate => false
    | _ => true
  if isOperative c.date && c.payingCash && c.atOfficeOrCenter && !c.exception23306b && listed then some 0 else none

/-- Minimum number of physical locations the issuing agency must have within the county for conducting loading-money and toll-notice-payment transactions; 0 if no agency toll facility is in the county or the section is not operative. Does not cover the one-office-per-jurisdiction minimum. -/
/- P09: "The issuing agency shall have two or more physical locations within each county in which a toll facility operated by the issuing agency is located for purposes of conducting the transactions set forth in paragraphs (2) and (3) of subdivision (b)." -/
def minLocationsInCounty (c : Case) : Nat :=
  if isOperative c.date && c.countyHasAgencyTollFacility then 2 else 0

#guard minExtendedHoursMinutesPerWeek {} = 300
#guard minExtendedHoursMinutesPerWeek { extenuatingOrHoliday := true } = 0
#guard minExtendedHoursMinutesPerWeek { date := { year := 2024, month := 6, day := 30 } } = 0
#guard minExtendedHoursMinutesPerWeek { date := { year := 2024, month := 7, day := 1 } } = 300
#guard transactionMustBeAvailable {} = true
#guard transactionMustBeAvailable { transaction := Transaction.registerPlate } = true
#guard transactionMustBeAvailable { transaction := Transaction.loadMoney, date := { year := 2024, month := 6, day := 30 } } = false
#guard maxCashFeeCents { payingCash := true } = some 0
#guard maxCashFeeCents { payingCash := true, transaction := Transaction.payTollNotice } = some 0
#guard maxCashFeeCents { payingCash := true, transaction := Transaction.registerPlate } = none
#guard maxCashFeeCents { payingCash := false } = none
#guard maxCashFeeCents { payingCash := true, atOfficeOrCenter := false } = none
#guard maxCashFeeCents { payingCash := true, exception23306b := true } = none
#guard maxCashFeeCents { payingCash := true, date := { year := 2024, month := 6, day := 30 } } = none
#guard minLocationsInCounty { countyHasAgencyTollFacility := true } = 2
#guard minLocationsInCounty {} = 0
#guard minLocationsInCounty { countyHasAgencyTollFacility := true, date := { year := 2024, month := 6, day := 30 } } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- extended hours on operative date (P01 P10): five hours = 300 minutes
#guard (minExtendedHoursMinutesPerWeek {date := {year := 2024, month := 7, day := 1}} == 300)

-- extended hours day before operative (P10): not operative yet
#guard (minExtendedHoursMinutesPerWeek {date := {year := 2024, month := 6, day := 30}} == 0)

-- extended hours later year (P01): operative
#guard (minExtendedHoursMinutesPerWeek {date := {year := 2026, month := 1, day := 5}} == 300)

-- acquire available (P02 P03): (b)(1)
#guard (transactionMustBeAvailable {transaction := Transaction.acquireDevice} == true)

-- load available (P04): (b)(2)
#guard (transactionMustBeAvailable {transaction := Transaction.loadMoney} == true)

-- pay notice available (P05): (b)(3)
#guard (transactionMustBeAvailable {transaction := Transaction.payTollNotice} == true)

-- register plate available (P06): (b)(4)
#guard (transactionMustBeAvailable {transaction := Transaction.registerPlate} == true)

-- transaction before operative (P10): not operative yet
#guard (transactionMustBeAvailable {date := {year := 2024, month := 6, day := 30}, transaction := Transaction.loadMoney} == false)

-- cash fee acquire (P07): no additional fee for (1)
#guard (maxCashFeeCents {transaction := Transaction.acquireDevice, payingCash := true} == some 0)

-- cash fee load (P07): no additional fee for (2)
#guard (maxCashFeeCents {transaction := Transaction.loadMoney, payingCash := true} == some 0)

-- cash fee toll notice (P07): no additional fee for (3)
#guard (maxCashFeeCents {transaction := Transaction.payTollNotice, payingCash := true} == some 0)

-- cash fee register plate (P07): only (1) to (3) are covered
#guard (maxCashFeeCents {transaction := Transaction.registerPlate, payingCash := true} == (none : Option Nat))

-- non-cash (P07): only people paying cash
#guard (maxCashFeeCents {transaction := Transaction.loadMoney, payingCash := false} == (none : Option Nat))

-- not at office (P07): only at the office or center
#guard (maxCashFeeCents {transaction := Transaction.loadMoney, payingCash := true, atOfficeOrCenter := false} == (none : Option Nat))

-- 23306(b) exception (P07): except as provided in 23306(b)
#guard (maxCashFeeCents {transaction := Transaction.payTollNotice, payingCash := true, exception23306b := true} == (none : Option Nat))

-- cash fee before operative (P07 P10): not operative yet
#guard (maxCashFeeCents {date := {year := 2024, month := 6, day := 30}, transaction := Transaction.acquireDevice, payingCash := true} == (none : Option Nat))

-- county with facility (P09): two or more
#guard (minLocationsInCounty {countyHasAgencyTollFacility := true} == 2)

-- county without facility (P09): only counties with a toll facility
#guard (minLocationsInCounty {countyHasAgencyTollFacility := false} == 0)

-- county before operative (P09 P10): not operative yet
#guard (minLocationsInCounty {date := {year := 2024, month := 6, day := 30}, countyHasAgencyTollFacility := true} == 0)

-- county, registering a plate (P09): the location count doesn't depend on the transaction asked about
#guard (minLocationsInCounty {countyHasAgencyTollFacility := true, transaction := Transaction.registerPlate} == 2)

end CaliforniaLaw.VEH.S23308
