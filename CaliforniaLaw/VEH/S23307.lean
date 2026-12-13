/-!
# Vehicle Code § 23307

Status: **passed**

## The law

Stats. 2022, Ch. 969, Sec. 7 (AB 2594, 2021-22 session). In force from 2024-07-01.

**P01** (a) If an issuing agency offers a transponder or other electronic toll payment device, a person shall be allowed to acquire a transponder or other electronic toll payment device with cash, or with a credit or debit card, and shall be allowed to load a minimum of one hundred dollars ($100) onto the associated account with cash or with a credit or debit card.

**P02** (b) Except as otherwise provided in subdivision (b) of Section 23306, there shall be no additional transaction fee charged to acquire the transponder or other electronic toll payment device.

**P03** (c) An issuing agency shall not assess any additional transaction fee to the amount a person is charged by a cash payment network company to
load funds to an account using cash through a cash payment network.

**P04** (d) This section shall become operative on July 1, 2024.
-/

/-!
## Choices made where the text is open

- P01 and P02 are not conditioned on each other: the no-fee rule (P02) is applied even if the agency offers no device, where it has no practical effect.
- P03 is read as applying without the 23306(b) exception and without the "agency offers a device" condition, because the text states neither. Please confirm.
- The $100 minimum load in P01 is read as a floor the agency must allow, not a cap.
- The header does not say what 23306(b) covers; it is used as one yes/no fact.
- What mayAddToNetworkFee should return before July 1, 2024, or when the person isn't loading through a cash payment network: the section only says what is forbidden, not what is allowed.
- What maxAcquisitionFeeCents should return when the agency offers no device.
-/

/-!
## Points a checker marked as unclear or missing

- maxAcquisitionFeeCents returns some 0 even when the agency offers no device. That case is moot, so the answer does not change.
-/

namespace CaliforniaLaw.VEH.S23307

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 2024
  /-- Month, 1 to 12. -/
  month : Nat := 7
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- How the person pays (P01). -/
inductive Payment where
  /-- Cash. -/
  | cash
  /-- Credit or debit card. -/
  | card
  /-- Any other method. -/
  | other
  deriving DecidableEq, Repr

structure Case where
  /-- The date of the transaction; the section is operative from 2024-07-01 (P04). -/
  date : Date := {}
  /-- The issuing agency offers a transponder or other electronic toll payment device (P01). -/
  agencyOffersDevice : Bool := true
  /-- The payment method the person wants to use to acquire the device or load the account (P01). -/
  payment : Payment := Payment.cash
  /-- The exception in subdivision (b) of Section 23306 applies to the fee in question; the section does not say what it covers, so this is one yes/no field (P02). -/
  exception23306b : Bool := false
  /-- The person loads funds to an account with cash through a cash payment network company (P03). -/
  loadsViaCashPaymentNetwork : Bool := false
  deriving DecidableEq, Repr

/- P04: "This section shall become operative on July 1, 2024." -/
def isOperative (d : Date) : Bool :=
  decide (d.year > 2024) || (d.year == 2024 && (decide (d.month > 7) || (d.month == 7 && decide (d.day ≥ 1))))

/-- True if the agency must allow the person to acquire a device using the stated payment method (cash, credit or debit card). Does not cover other methods. -/
/- P01: "If an issuing agency offers a transponder or other electronic toll payment device, a person shall be allowed to acquire a transponder or other electronic toll payment device with cash, or with a credit or debit card" -/
def mustAllowAcquire (c : Case) : Bool :=
  isOperative c.date && c.agencyOffersDevice && (c.payment == Payment.cash || c.payment == Payment.card)

/-- The minimum amount in cents the agency must allow the person to load onto the account with the stated payment method; 0 if the section imposes no such duty. -/
/- P01: "... and shall be allowed to load a minimum of one hundred dollars ($100) onto the associated account with cash or with a credit or debit card." -/
def minLoadMustAllowCents (c : Case) : Nat :=
  if isOperative c.date && c.agencyOffersDevice && (c.payment == Payment.cash || c.payment == Payment.card) then 10000 else 0

/-- The maximum additional transaction fee in cents the agency may charge to acquire the device; none means this section sets no limit (the 23306(b) exception applies or the section is not operative). Does not cover the price of the device itself. -/
/- P02: "Except as otherwise provided in subdivision (b) of Section 23306, there shall be no additional transaction fee charged to acquire the transponder or other electronic toll payment device." -/
def maxAcquisitionFeeCents (c : Case) : Option Nat :=
  if isOperative c.date && !c.exception23306b then some 0 else none

/-- True if the agency may add its own fee on top of the amount a cash payment network company charges to load funds with cash through the network. -/
/- P03: "An issuing agency shall not assess any additional transaction fee to the amount a person is charged by a cash payment network company to load funds to an account using cash through a cash payment network."
   P03 has no 23306(b) exception and no "if the agency offers a device" condition; read plainly. -/
def mayAddToNetworkFee (c : Case) : Bool :=
  !(isOperative c.date && c.loadsViaCashPaymentNetwork)

#guard isOperative { year := 2024, month := 6, day := 30 } = false
#guard isOperative { year := 2024, month := 7, day := 1 } = true
#guard isOperative { year := 2023, month := 12, day := 31 } = false
#guard isOperative { year := 2025, month := 1, day := 1 } = true
#guard mustAllowAcquire {} = true
#guard mustAllowAcquire { payment := Payment.card } = true
#guard mustAllowAcquire { payment := Payment.other } = false
#guard mustAllowAcquire { agencyOffersDevice := false } = false
#guard mustAllowAcquire { date := { year := 2024, month := 6, day := 30 } } = false
#guard minLoadMustAllowCents {} = 10000
#guard minLoadMustAllowCents { payment := Payment.other } = 0
#guard minLoadMustAllowCents { date := { year := 2024, month := 6, day := 30 } } = 0
#guard maxAcquisitionFeeCents {} = some 0
#guard maxAcquisitionFeeCents { exception23306b := true } = none
#guard maxAcquisitionFeeCents { date := { year := 2024, month := 6, day := 30 } } = none
#guard mayAddToNetworkFee { loadsViaCashPaymentNetwork := true } = false
#guard mayAddToNetworkFee {} = true
#guard mayAddToNetworkFee { loadsViaCashPaymentNetwork := true, date := { year := 2024, month := 6, day := 30 } } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- acquire with cash on operative date (P01 P04): cash must be allowed, and the section is operative from July 1, 2024
#guard (mustAllowAcquire {date := {year := 2024, month := 7, day := 1}, payment := Payment.cash} == true)

-- acquire with card (P01): a credit or debit card must be allowed
#guard (mustAllowAcquire {date := {year := 2025, month := 1, day := 1}, payment := Payment.card} == true)

-- acquire day before operative (P01 P04): not operative yet
#guard (mustAllowAcquire {date := {year := 2024, month := 6, day := 30}, payment := Payment.cash} == false)

-- agency offers no device (P01): the duty applies only if the agency offers a device
#guard (mustAllowAcquire {agencyOffersDevice := false, payment := Payment.cash} == false)

-- acquire with other method (P01): only cash or card is required
#guard (mustAllowAcquire {payment := Payment.other} == false)

-- min load cash (P01): a minimum of $100
#guard (minLoadMustAllowCents {payment := Payment.cash} == 10000)

-- min load card (P01): a minimum of $100 by card
#guard (minLoadMustAllowCents {date := {year := 2026, month := 3, day := 15}, payment := Payment.card} == 10000)

-- min load other method (P01): the section doesn't require allowing other methods
#guard (minLoadMustAllowCents {payment := Payment.other} == 0)

-- min load no device offered (P01): the duty applies only if the agency offers a device
#guard (minLoadMustAllowCents {agencyOffersDevice := false, payment := Payment.cash} == 0)

-- min load before operative (P01 P04): not operative yet
#guard (minLoadMustAllowCents {date := {year := 2024, month := 6, day := 30}, payment := Payment.cash} == 0)

-- no acquisition fee (P02): no additional transaction fee
#guard (maxAcquisitionFeeCents {payment := Payment.cash} == some 0)

-- no acquisition fee by card (P02): the fee ban doesn't depend on the payment method
#guard (maxAcquisitionFeeCents {date := {year := 2025, month := 12, day := 31}, payment := Payment.card} == some 0)

-- acquisition fee with 23306(b) exception (P02): except as provided in 23306(b)
#guard (maxAcquisitionFeeCents {payment := Payment.cash, exception23306b := true} == (none : Option Nat))

-- acquisition fee before operative (P02 P04): not operative yet
#guard (maxAcquisitionFeeCents {date := {year := 2024, month := 6, day := 30}} == (none : Option Nat))

-- acquisition fee in 2023 (P04): not operative yet
#guard (maxAcquisitionFeeCents {date := {year := 2023, month := 12, day := 31}} == (none : Option Nat))

-- no add-on to network fee (P03): the agency shall not add a fee
#guard (mayAddToNetworkFee {loadsViaCashPaymentNetwork := true} == false)

-- network add-on with 23306(b) exception (P03): the 23306(b) exception is only in subdivision (b), not (c)
#guard (mayAddToNetworkFee {loadsViaCashPaymentNetwork := true, exception23306b := true} == false)

-- network add-on later date (P03 P04): operative, so the ban applies
#guard (mayAddToNetworkFee {date := {year := 2025, month := 7, day := 1}, loadsViaCashPaymentNetwork := true} == false)

end CaliforniaLaw.VEH.S23307
