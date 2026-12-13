/-!
# Code of Civil Procedure § 330

Status: **passed**

## The law

Stats. 1945, Ch. 360. In force from between 1945-01-01 and 1947-01-01 (exact day not in files).

**P01** In all cases in which there is now vested or there shall hereafter be vested in a treasurer, street superintendent, or other public official the power to sell at public auction, after demand upon him by the holder of any public improvement bond, any lot or parcel of land upon which exists or which shall hereafter exist a lien to secure the payment of a public improvement assessment represented by said bond, and the act or law establishing such power fails to prescribe the time within which such official may act, said official may sell at any time prior to the expiration of four years after the due date of said bond or of the last installment thereof or of the last principal
coupon attached thereto, or prior to January 1, 1947, whichever is later, but not thereafter.

**P02** This section is not intended to extend, enlarge or revive any power of sale which has heretofore been lost by reason of lapse of time or otherwise.
-/

/-!
## Choices made where the text is open

- Four years run "after the due date of said bond or of the last installment thereof or of the last principal coupon". I used the latest of those dates present. Is that right?
- Is a sale on the fourth anniversary (or on 1947-01-01) allowed? I assumed not: "prior to the expiration" means strictly before.
- The law does not say how a sale is treated when the official lacks power or no demand was made; I return false.
- Header fact possibly missing: the section's effective date, which matters for what counts as a power "heretofore lost"; I rely on the powerAlreadyLost flag.
- Whether a sale on the exact anniversary four years after the due date (e.g. due 1950-06-15, sale 1954-06-15) is "prior to the expiration of four years".
- Which date governs when the bond due date, last installment date and last principal coupon date differ ("of said bond or of the last installment thereof or of the last principal coupon").
- Whether the section permits a sale when no demand has been made by the bond holder (the demand describes the power, the section governs only time).
-/

/-!
## Points a checker marked as unclear or missing

- The fourth anniversary of the last due date is treated as already past the 'expiration of four years', so a sale must be strictly before that day. Whether the anniversary day itself is still within the period is not settled by the text.
- The 'whichever is later' is applied across the bond, last-installment and last-coupon due dates, and then against 1947-01-01. That is a fair reading.
-/

namespace CaliforniaLaw.CCP.S330

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- A proposed public-auction sale of land liened for a public improvement bond (CCP 330). -/
structure Case where
  /-- The official (treasurer, street superintendent, etc.) holds power to sell the land at public auction (P01). -/
  officialHasSalePower : Bool := true
  /-- The holder of the bond has made demand on the official to sell (P01). -/
  demandMade : Bool := true
  /-- The act or law creating the power prescribes a time within which the official may act (P01). -/
  lawPrescribesTime : Bool := false
  /-- Due date of the bond (P01). -/
  bondDueDate : Date := {}
  /-- Due date of the last installment of the bond, if it has installments (P01). -/
  lastInstallmentDueDate : Option Date := none
  /-- Due date of the last principal coupon attached to the bond, if any (P01). -/
  lastCouponDueDate : Option Date := none
  /-- The power of sale was already lost by lapse of time or otherwise before this section took effect (P02). -/
  powerAlreadyLost : Bool := false
  /-- The date on which the sale would take place (P01). -/
  saleDate : Date := {}
  deriving DecidableEq, Repr

/-- True if this section permits the official to sell on `saleDate` (P01, P02). Does not cover whether the sale is otherwise valid or powers granted by other laws that do prescribe a time. -/
/-
  P01 "said official may sell at any time prior to the expiration of four years after the due date of said
  bond or of the last installment thereof or of the last principal coupon attached thereto, or prior to
  January 1, 1947, whichever is later, but not thereafter."
  READING: the four years run from the latest of the bond due date, last installment and last coupon dates;
  the sale must be strictly before the fourth anniversary, or strictly before 1947-01-01, whichever deadline
  is later. The section only applies where the law "fails to prescribe the time".
  P02 "not intended to extend, enlarge or revive any power of sale which has heretofore been lost".
-/
def maySellOnDate (c : Case) : Bool :=
  let before : Date → Date → Bool := fun a b =>
    decide (a.year < b.year) ||
      (a.year == b.year && (decide (a.month < b.month) || (a.month == b.month && decide (a.day < b.day))))
  let later : Date → Date → Date := fun a b => if before a b then b else a
  let lastDue : Date :=
    later (later c.bondDueDate (c.lastInstallmentDueDate.getD c.bondDueDate))
      (c.lastCouponDueDate.getD c.bondDueDate)
  let fourYears : Date := { lastDue with year := lastDue.year + 4 }
  c.officialHasSalePower && c.demandMade && !c.lawPrescribesTime && !c.powerAlreadyLost &&
    (before c.saleDate fourYears ||
      before c.saleDate ({ year := 1947, month := 1, day := 1 } : Date))

-- Tests
#guard maySellOnDate { bondDueDate := { year := 1950, month := 6, day := 15 }, saleDate := { year := 1954, month := 6, day := 14 } } == true
#guard maySellOnDate { bondDueDate := { year := 1950, month := 6, day := 15 }, saleDate := { year := 1954, month := 6, day := 15 } } == false
#guard maySellOnDate { bondDueDate := { year := 1930, month := 6, day := 15 }, saleDate := { year := 1946, month := 12, day := 31 } } == true
#guard maySellOnDate { bondDueDate := { year := 1930, month := 6, day := 15 }, saleDate := { year := 1947, month := 1, day := 1 } } == false
#guard maySellOnDate { bondDueDate := { year := 1950, month := 6, day := 15 }, saleDate := { year := 1951, month := 1, day := 1 }, lawPrescribesTime := true } == false
#guard maySellOnDate { bondDueDate := { year := 1950, month := 6, day := 15 }, saleDate := { year := 1951, month := 1, day := 1 }, powerAlreadyLost := true } == false
#guard maySellOnDate { bondDueDate := { year := 1950, month := 6, day := 15 }, saleDate := { year := 1951, month := 1, day := 1 }, demandMade := false } == false
#guard maySellOnDate { bondDueDate := { year := 1950, month := 1, day := 1 }, lastInstallmentDueDate := some { year := 1955, month := 1, day := 1 }, saleDate := { year := 1958, month := 12, day := 31 } } == true
#guard maySellOnDate { bondDueDate := { year := 1950, month := 1, day := 1 }, lastInstallmentDueDate := some { year := 1955, month := 1, day := 1 }, saleDate := { year := 1959, month := 1, day := 1 } } == false
#guard maySellOnDate { bondDueDate := { year := 1950, month := 1, day := 1 }, lastCouponDueDate := some { year := 1956, month := 3, day := 1 }, saleDate := { year := 1960, month := 2, day := 28 } } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- well inside four years after bond due date (P01): sale before four years after the 1950-06-15 due date expire, and that is later than 1947-01-01
#guard (maySellOnDate {bondDueDate := {year := 1950, month := 6, day := 15}, saleDate := {year := 1954, month := 6, day := 13}} == true)

-- just past four years after bond due date (P01): four years after 1950-06-15 have expired; 'but not thereafter'
#guard (maySellOnDate {bondDueDate := {year := 1950, month := 6, day := 15}, saleDate := {year := 1954, month := 6, day := 16}} == false)

-- next year after four-year deadline (P01): past the later deadline
#guard (maySellOnDate {bondDueDate := {year := 1950, month := 6, day := 15}, saleDate := {year := 1955, month := 1, day := 1}} == false)

-- early bond, sale day before 1947 (P01): four years ran out in 1944, but January 1, 1947 is later and the sale is prior to it
#guard (maySellOnDate {bondDueDate := {year := 1940, month := 1, day := 1}, saleDate := {year := 1946, month := 12, day := 31}} == true)

-- early bond, sale on Jan 1 1947 (P01): must be prior to January 1, 1947; that day is not prior
#guard (maySellOnDate {bondDueDate := {year := 1940, month := 1, day := 1}, saleDate := {year := 1947, month := 1, day := 1}} == false)

-- early bond, sale Jan 2 1947 (P01): after both deadlines
#guard (maySellOnDate {bondDueDate := {year := 1940, month := 1, day := 1}, saleDate := {year := 1947, month := 1, day := 2}} == false)

-- four years ends after 1947, sale in between (P01): four years end 1947-06-01, later than 1947-01-01, so that governs; sale is before it
#guard (maySellOnDate {bondDueDate := {year := 1943, month := 6, day := 1}, saleDate := {year := 1947, month := 3, day := 1}} == true)

-- four years ended 1946, sale before 1947 (P01): four years expired 1946-06-01 but Jan 1 1947 is later and governs
#guard (maySellOnDate {bondDueDate := {year := 1942, month := 6, day := 1}, saleDate := {year := 1946, month := 9, day := 1}} == true)

-- no power of sale (P01): section applies only where an official is vested with the power to sell
#guard (maySellOnDate {officialHasSalePower := false, bondDueDate := {year := 1950, month := 6, day := 15}, saleDate := {year := 1952, month := 1, day := 1}} == false)

-- law prescribes time (P01): section applies only where the act fails to prescribe the time
#guard (maySellOnDate {lawPrescribesTime := true, bondDueDate := {year := 1950, month := 6, day := 15}, saleDate := {year := 1952, month := 1, day := 1}} == false)

-- power already lost (P02): section does not revive a power already lost
#guard (maySellOnDate {powerAlreadyLost := true, bondDueDate := {year := 1950, month := 6, day := 15}, saleDate := {year := 1952, month := 1, day := 1}} == false)

-- power already lost, early bond before 1947 (P01 P02): would be within the 1947 limit, but lost power is not revived
#guard (maySellOnDate {powerAlreadyLost := true, bondDueDate := {year := 1940, month := 1, day := 1}, saleDate := {year := 1946, month := 6, day := 1}} == false)

end CaliforniaLaw.CCP.S330
