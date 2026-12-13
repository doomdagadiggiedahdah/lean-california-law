/-!
# Commercial Code § 4403

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 42 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** (a) A customer or any person authorized to draw on the account if there is more than one person may stop payment of any item drawn on the customer’s account or close the account by an order to the bank describing the item or account with reasonable certainty received at a time and in a manner that affords the bank a reasonable opportunity to act on it before any action by the bank with respect to the item described in Section 4303.

**P02** If the signature of more than one person is required to draw on an account, any of these persons may stop payment or close the account.

**P03** (b) A stop-payment order is effective for six months, but it lapses after 14 calendar days if the original order was oral and was not confirmed in writing within that period.

**P04** A stop-payment order may be renewed for additional six-month periods by a writing given to the bank within a period during which the stop-payment order is effective.

**P05** (c) The
burden of establishing the fact and amount of loss resulting from the payment of an item contrary to a stop-payment order or order to close an account is on the customer.

**P06** The loss from payment of an item contrary to a stop-payment order may include damages for dishonor of subsequent items under Section 4402.
-/

/-!
## Choices made where the text is open

- Is the six-month period's last day the day before the same date six months later (my reading, end exclusive), or that same date itself?
- Does a renewal add six months after the end of the current period (my reading) or run six months from the renewal date?
- A renewal on the final day of the effective period (exclusive end) is read as too late.
- "Confirmed in writing within that period": confirmation on day 14 is read as in time.
- An oral, unconfirmed order that is renewed within the first 14 days is still treated as lapsed.
- P05 (burden of proof) and P06 (damages for dishonor) are not modelled; the header has no output for them.
- Whether the customer's order date is the date given or the date the bank received it is left to the asker's `orderDate`.
- The exact last day of the six-month period (e.g. order on Jan 10; is July 10 included?), and month-end cases such as Aug 31 + six months.
- Whether an oral order is still effective on exactly day 14, and whether confirmation on day 14 counts as "within that period".
- Whether a renewal's new six-month period runs from the renewal date or from the end of the current period (only matters for dates between the two ends).
- An oral order that was never confirmed but was renewed in writing within 14 days.
-/

/-!
## Points a checker marked as unclear or missing

- Day counting is mixed. The 14-day oral period runs through orderDate+14 (the order day is excluded), but the six-month period ends before the same day-of-month six months later (the order day is included). Each is a defensible reading of P03; the inconsistency affects only the boundary day.
- Several written renewals given within the same effective period each add six months, and each renewal period runs from the end of the current period. P04 'additional six-month periods' does not settle either point.
- For an oral order never confirmed in writing, renewalDates are ignored. A written renewal given within the 14-day window could arguably renew the order under P04 (or count as confirmation); the model keeps confirmation and renewal as separate facts.
- P05-P06 burden of proof and damages for dishonor of subsequent items are not modeled; order to close an account is not modeled separately.
-/

namespace CaliforniaLaw.COM.S4403

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month, 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about one stop-payment order (Com. Code 4403). -/
structure Case where
  /-- The person giving the order is a customer or a person authorized to draw on the account (P01-P02). -/
  giverAuthorized : Bool := false
  /-- The order describes the item or account with reasonable certainty (P01). -/
  describesWithCertainty : Bool := false
  /-- The order was received in time and manner giving the bank reasonable opportunity to act before any action under Section 4303 (P01). -/
  receivedInTime : Bool := false
  /-- Date the order was given to the bank (P03). -/
  orderDate : Date := {}
  /-- The original order was oral (P03). -/
  originalOral : Bool := false
  /-- Date the oral order was confirmed in writing, if ever (P03). -/
  confirmedInWritingOn : Option Date := none
  /-- Dates on which written renewals were given to the bank (P04). -/
  renewalDates : List Date := []
  /-- The date on which effectiveness is asked about. -/
  asOf : Date := {}
  deriving DecidableEq, Repr

/- Date helpers (calendar arithmetic). -/
def isLeap (y : Nat) : Bool := (y % 4 == 0 && y % 100 != 0) || y % 400 == 0

def daysInMonth (y m : Nat) : Nat :=
  if m == 2 then (if isLeap y then 29 else 28)
  else if m == 4 || m == 6 || m == 9 || m == 11 then 30
  else 31

/- A number that orders dates chronologically. -/
def dateKey (d : Date) : Nat := d.year * 10000 + d.month * 100 + d.day

/- Add whole months, clamping the day to the length of the target month. -/
def addMonths (d : Date) (n : Nat) : Date :=
  let t := d.year * 12 + (d.month - 1) + n
  let y := t / 12
  let m := t % 12 + 1
  { year := y, month := m, day := min d.day (daysInMonth y m) }

def nextDay (d : Date) : Date :=
  if d.day < daysInMonth d.year d.month then { year := d.year, month := d.month, day := d.day + 1 }
  else if d.month < 12 then { year := d.year, month := d.month + 1, day := 1 }
  else { year := d.year + 1, month := 1, day := 1 }

def addDays : Date → Nat → Date
  | d, 0 => d
  | d, n + 1 => addDays (nextDay d) n

def insertDate (x : Date) : List Date → List Date
  | [] => [x]
  | y :: ys => if dateKey x ≤ dateKey y then x :: y :: ys else y :: insertDate x ys

def sortDates : List Date → List Date
  | [] => []
  | x :: xs => insertDate x (sortDates xs)

/- (a) "A customer or any person authorized to draw on the account ... may stop payment ... by an
order to the bank describing the item or account with reasonable certainty received at a time and
in a manner that affords the bank a reasonable opportunity to act on it before any action by the
bank with respect to the item described in Section 4303." "If the signature of more than one
person is required ..., any of these persons may stop payment." -/
def orderValid (c : Case) : Bool :=
  c.giverAuthorized && c.describesWithCertainty && c.receivedInTime

/- (b) "it lapses after 14 calendar days if the original order was oral and was not confirmed in
writing within that period." Confirmation on day 14 counts as within the period. -/
def confirmedInTime (c : Case) : Bool :=
  match c.confirmedInWritingOn with
  | none => false
  | some d => dateKey c.orderDate ≤ dateKey d && dateKey d ≤ dateKey (addDays c.orderDate 14)

/- (b) "A stop-payment order may be renewed for additional six-month periods by a writing given
to the bank within a period during which the stop-payment order is effective." Each renewal made
while the order is still effective adds six months after the end of the current period. Renewals
are taken in date order. The k-th period ends (exclusive) at orderDate + 6 * (k + 1) months. -/
def renewalCount (o : Date) : Nat → List Date → Nat
  | k, [] => k
  | k, r :: rs =>
    if dateKey o ≤ dateKey r && dateKey r < dateKey (addMonths o (6 * (k + 1)))
    then renewalCount o (k + 1) rs
    else renewalCount o k rs

def applyRenewals (c : Case) : Nat :=
  renewalCount c.orderDate 0 (sortDates c.renewalDates)

/-- Whether the stop-payment order is effective on the `asOf` date (P01-P04): effective six months from the order, lapsing after 14 calendar days if oral and unconfirmed in writing, and extended by each timely written renewal for six months. Does not cover loss or damages (P05-P06). -/
/- (b) "A stop-payment order is effective for six months, but it lapses after 14 calendar days if
the original order was oral and was not confirmed in writing within that period." The six months
run from the order date and end (exclusive) on the same day-of-month six months later. -/
def stopPaymentEffective (c : Case) : Bool :=
  orderValid c && dateKey c.orderDate ≤ dateKey c.asOf &&
    (if c.originalOral && !confirmedInTime c then
       dateKey c.asOf ≤ dateKey (addDays c.orderDate 14)
     else
       dateKey c.asOf < dateKey (addMonths c.orderDate (6 * (applyRenewals c + 1))))

def baseCase : Case :=
  { giverAuthorized := true, describesWithCertainty := true, receivedInTime := true,
    orderDate := ⟨2025, 1, 1⟩ }

#guard stopPaymentEffective { baseCase with asOf := ⟨2025, 6, 30⟩ } == true
#guard stopPaymentEffective { baseCase with asOf := ⟨2025, 7, 1⟩ } == false
#guard stopPaymentEffective { baseCase with asOf := ⟨2024, 12, 31⟩ } == false
#guard stopPaymentEffective { baseCase with asOf := ⟨2025, 1, 1⟩ } == true
#guard stopPaymentEffective { baseCase with originalOral := true, asOf := ⟨2025, 1, 15⟩ } == true
#guard stopPaymentEffective { baseCase with originalOral := true, asOf := ⟨2025, 1, 16⟩ } == false
#guard stopPaymentEffective { baseCase with originalOral := true, confirmedInWritingOn := some ⟨2025, 1, 15⟩, asOf := ⟨2025, 6, 30⟩ } == true
#guard stopPaymentEffective { baseCase with originalOral := true, confirmedInWritingOn := some ⟨2025, 1, 16⟩, asOf := ⟨2025, 2, 1⟩ } == false
#guard stopPaymentEffective { baseCase with renewalDates := [⟨2025, 6, 30⟩], asOf := ⟨2025, 12, 31⟩ } == true
#guard stopPaymentEffective { baseCase with renewalDates := [⟨2025, 6, 30⟩], asOf := ⟨2026, 1, 1⟩ } == false
#guard stopPaymentEffective { baseCase with renewalDates := [⟨2025, 7, 1⟩], asOf := ⟨2025, 12, 1⟩ } == false
#guard stopPaymentEffective { baseCase with renewalDates := [⟨2025, 12, 31⟩, ⟨2025, 6, 30⟩], asOf := ⟨2026, 6, 30⟩ } == true
#guard stopPaymentEffective { baseCase with giverAuthorized := false, asOf := ⟨2025, 2, 1⟩ } == false
#guard stopPaymentEffective { baseCase with receivedInTime := false, asOf := ⟨2025, 2, 1⟩ } == false
#guard stopPaymentEffective { baseCase with describesWithCertainty := false, asOf := ⟨2025, 2, 1⟩ } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- written order, 2 months later (P01 P03): within six months
#guard (stopPaymentEffective {giverAuthorized := true, describesWithCertainty := true, receivedInTime := true, orderDate := ⟨2025, 1, 10⟩, asOf := ⟨2025, 3, 1⟩} == true)

-- written order, about 5.7 months later (P03): before July 10
#guard (stopPaymentEffective {giverAuthorized := true, describesWithCertainty := true, receivedInTime := true, orderDate := ⟨2025, 1, 10⟩, asOf := ⟨2025, 7, 1⟩} == true)

-- written order, about 6.7 months later (P03): six months passed
#guard (stopPaymentEffective {giverAuthorized := true, describesWithCertainty := true, receivedInTime := true, orderDate := ⟨2025, 1, 10⟩, asOf := ⟨2025, 8, 1⟩} == false)

-- written order, nearly 8 months later (P03): expired
#guard (stopPaymentEffective {giverAuthorized := true, describesWithCertainty := true, receivedInTime := true, orderDate := ⟨2025, 1, 10⟩, asOf := ⟨2025, 9, 1⟩} == false)

-- across year end, inside (P03): before May 20, 2026
#guard (stopPaymentEffective {giverAuthorized := true, describesWithCertainty := true, receivedInTime := true, orderDate := ⟨2025, 11, 20⟩, asOf := ⟨2026, 4, 1⟩} == true)

-- across year end, outside (P03): after May 20, 2026
#guard (stopPaymentEffective {giverAuthorized := true, describesWithCertainty := true, receivedInTime := true, orderDate := ⟨2025, 11, 20⟩, asOf := ⟨2026, 6, 30⟩} == false)

-- before order given (P03): no order yet
#guard (stopPaymentEffective {giverAuthorized := true, describesWithCertainty := true, receivedInTime := true, orderDate := ⟨2025, 1, 10⟩, asOf := ⟨2025, 1, 5⟩} == false)

-- unauthorized giver (P01): only customer or authorized drawer may stop payment
#guard (stopPaymentEffective {giverAuthorized := false, describesWithCertainty := true, receivedInTime := true, orderDate := ⟨2025, 1, 10⟩, asOf := ⟨2025, 3, 1⟩} == false)

-- vague description (P01): must describe item with reasonable certainty
#guard (stopPaymentEffective {giverAuthorized := true, describesWithCertainty := false, receivedInTime := true, orderDate := ⟨2025, 1, 10⟩, asOf := ⟨2025, 3, 1⟩} == false)

-- received too late (P01): no reasonable opportunity to act
#guard (stopPaymentEffective {giverAuthorized := true, describesWithCertainty := true, receivedInTime := false, orderDate := ⟨2025, 1, 10⟩, asOf := ⟨2025, 3, 1⟩} == false)

-- oral unconfirmed, day 5 (P03): within 14 days
#guard (stopPaymentEffective {giverAuthorized := true, describesWithCertainty := true, receivedInTime := true, orderDate := ⟨2025, 1, 10⟩, originalOral := true, asOf := ⟨2025, 1, 15⟩} == true)

-- oral unconfirmed, a month later (P03): lapsed after 14 days
#guard (stopPaymentEffective {giverAuthorized := true, describesWithCertainty := true, receivedInTime := true, orderDate := ⟨2025, 1, 10⟩, originalOral := true, asOf := ⟨2025, 2, 10⟩} == false)

-- oral confirmed within 14 days (P03): confirmed in time; six months
#guard (stopPaymentEffective {giverAuthorized := true, describesWithCertainty := true, receivedInTime := true, orderDate := ⟨2025, 1, 10⟩, originalOral := true, confirmedInWritingOn := some ⟨2025, 1, 20⟩, asOf := ⟨2025, 3, 1⟩} == true)

-- oral confirmed too late (P03): not confirmed within 14 days; lapsed
#guard (stopPaymentEffective {giverAuthorized := true, describesWithCertainty := true, receivedInTime := true, orderDate := ⟨2025, 1, 10⟩, originalOral := true, confirmedInWritingOn := some ⟨2025, 2, 15⟩, asOf := ⟨2025, 3, 1⟩} == false)

-- oral confirmed, past six months (P03): six months passed
#guard (stopPaymentEffective {giverAuthorized := true, describesWithCertainty := true, receivedInTime := true, orderDate := ⟨2025, 1, 10⟩, originalOral := true, confirmedInWritingOn := some ⟨2025, 1, 20⟩, asOf := ⟨2025, 8, 1⟩} == false)

-- timely renewal, inside renewed period (P04): renewed for six more months
#guard (stopPaymentEffective {giverAuthorized := true, describesWithCertainty := true, receivedInTime := true, orderDate := ⟨2025, 1, 10⟩, renewalDates := [⟨2025, 6, 1⟩], asOf := ⟨2025, 9, 1⟩} == true)

-- timely renewal, past renewed period (P04): renewal period ended by Jan 2026 at the latest
#guard (stopPaymentEffective {giverAuthorized := true, describesWithCertainty := true, receivedInTime := true, orderDate := ⟨2025, 1, 10⟩, renewalDates := [⟨2025, 6, 1⟩], asOf := ⟨2026, 3, 1⟩} == false)

-- renewal after lapse (P04): renewal must be given while order effective
#guard (stopPaymentEffective {giverAuthorized := true, describesWithCertainty := true, receivedInTime := true, orderDate := ⟨2025, 1, 10⟩, renewalDates := [⟨2025, 8, 1⟩], asOf := ⟨2025, 9, 1⟩} == false)

-- two timely renewals (P04): second renewal extends into 2026
#guard (stopPaymentEffective {giverAuthorized := true, describesWithCertainty := true, receivedInTime := true, orderDate := ⟨2025, 1, 10⟩, renewalDates := [⟨2025, 6, 1⟩, ⟨2025, 11, 1⟩], asOf := ⟨2026, 3, 1⟩} == true)

end CaliforniaLaw.COM.S4403
