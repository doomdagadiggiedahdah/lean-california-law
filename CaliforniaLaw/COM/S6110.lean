/-!
# Commercial Code § 6110

Status: **passed**

## The law

Stats. 1990, Ch. 1191, Sec. 3 (AB 3653, 1989-90 session). In force from 1991-01-01.

**P01** (a) Except as provided in subdivision (b), an action under this division against a buyer, auctioneer, or liquidator shall be commenced within one year after the date of the bulk sale.

**P02** (b) If the buyer, auctioneer, or liquidator conceals the fact that the sale has occurred, the limitation is tolled and an action under this division may be commenced within the earlier of the following:

**P03** (1) One year after the person bringing the action discovers that the sale has occurred.

**P04** (2) One year after the person bringing the action should have discovered that the sale has occurred, but no later than two years after the date of the bulk sale.

**P05** Complete noncompliance with the requirements of this division does not of itself constitute concealment.
-/

/-!
## Choices made where the text is open

- "One year after" a February 29 date: the text does not say what date results when the target year has no February 29. I used February 28.
- In (b)(2) the "no later than two years after the date of the bulk sale" cap is read as attaching only to (2), not to (1). If actual discovery came late, (1) could then end after two years from the sale only if (2) did not end earlier, which it always does.
- Is a concealed sale's period "tolled" so the one-year period restarts, or does the earlier-of rule replace it? I used the earlier-of rule as written, and it can end before the plain one-year date only if discovery is before the sale; no floor at sale+1 year is applied.
- If concealed but nobody actually discovered the sale, only (2) applies.
- Whether a person "should have discovered" the sale and whether conduct is "concealment" are for a court; both are given as inputs.
- "One year after" a February 29 date: the section gives no rule for the anniversary; left out.
-/

/-!
## Points a checker marked as unclear or missing

- The section does not say what 'one year after' a February 29 is. The code uses February 28 of the following non-leap year, which is a fair choice.
- shouldHaveDiscovered defaults to year 0. With concealed := true and that field left unset, the deadline is far in the past. Only realistic inputs (constructive discovery on or after the sale) give meaningful answers.
-/

namespace CaliforniaLaw.COM.S6110

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month, 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- One action against a buyer, auctioneer, or liquidator (P01-P05). -/
structure Case where
  /-- The date of the bulk sale (P01). -/
  saleDate : Date := {}
  /-- True if the buyer, auctioneer, or liquidator concealed the fact that the sale occurred (P02). Complete noncompliance alone is not concealment (P05), so this is false in that case. -/
  concealed : Bool := false
  /-- The date the person bringing the action actually discovered the sale occurred, if they did (P03). -/
  actualDiscovery : Option Date := none
  /-- The date the person bringing the action should have discovered the sale occurred (P04). -/
  shouldHaveDiscovered : Date := {}
  deriving DecidableEq, Repr

/- Helper: leap year test. -/
def isLeap (y : Nat) : Bool := y % 4 == 0 && (y % 100 != 0 || y % 400 == 0)

/- Helper: the same calendar date n years later. A February 29 whose target year has no
   February 29 becomes February 28 (unclear in the text; see questions). -/
def addYears (d : Date) (n : Nat) : Date :=
  if d.month == 2 && d.day == 29 && !isLeap (d.year + n) then
    { d with year := d.year + n, day := 28 }
  else { d with year := d.year + n }

/- Helper: strictly earlier date. -/
def dateLt (a b : Date) : Bool :=
  decide (a.year < b.year) ||
    (a.year == b.year && (decide (a.month < b.month) || (a.month == b.month && decide (a.day < b.day))))

/- Helper: the earlier of two dates. -/
def earlier (a b : Date) : Date := if dateLt b a then b else a

/- (a) "Except as provided in subdivision (b), an action under this division against a buyer, auctioneer, or liquidator shall be commenced within one year after the date of the bulk sale."
   (b) "If the buyer, auctioneer, or liquidator conceals the fact that the sale has occurred, the
   limitation is tolled and an action ... may be commenced within the earlier of the following:
   (1) One year after the person bringing the action discovers that the sale has occurred.
   (2) One year after the person bringing the action should have discovered that the sale has
   occurred, but no later than two years after the date of the bulk sale."
   Reading: the "no later than two years" cap attaches to (2) only; if there is no actual
   discovery, (2) alone governs. Complete noncompliance alone is not concealment (P05), already
   built into the concealed input. -/
/-- The last date on which the action may be commenced: one year after the sale if no concealment (P01); if concealed, the earlier of one year after actual discovery (if any) and one year after the date it should have been discovered capped at two years after the sale (P02-P04). Does not cover which actions are under this division. -/
def lastDayToSue (c : Case) : Date :=
  if !c.concealed then addYears c.saleDate 1
  else
    let b := earlier (addYears c.shouldHaveDiscovered 1) (addYears c.saleDate 2)
    match c.actualDiscovery with
    | none => b
    | some d => earlier (addYears d 1) b

-- Tests
#guard lastDayToSue { saleDate := { year := 2020, month := 3, day := 15 } } = { year := 2021, month := 3, day := 15 }
#guard lastDayToSue { saleDate := { year := 2020, month := 12, day := 31 } } = { year := 2021, month := 12, day := 31 }
#guard lastDayToSue { saleDate := { year := 2020, month := 2, day := 29 } } = { year := 2021, month := 2, day := 28 }
#guard lastDayToSue { saleDate := { year := 2020, month := 3, day := 15 },actualDiscovery := some { year := 2020, month := 4, day := 1 } } = { year := 2021, month := 3, day := 15 }
#guard lastDayToSue { saleDate := { year := 2020, month := 3, day := 15 }, concealed := true,actualDiscovery := some { year := 2020, month := 6, day := 1 },shouldHaveDiscovered := { year := 2020, month := 9, day := 1 } } = { year := 2021, month := 6, day := 1 }
#guard lastDayToSue { saleDate := { year := 2020, month := 3, day := 15 }, concealed := true,shouldHaveDiscovered := { year := 2023, month := 1, day := 1 } } = { year := 2022, month := 3, day := 15 }
#guard lastDayToSue { saleDate := { year := 2020, month := 3, day := 15 }, concealed := true,actualDiscovery := some { year := 2021, month := 12, day := 1 },shouldHaveDiscovered := { year := 2020, month := 5, day := 1 } } = { year := 2021, month := 5, day := 1 }
#guard lastDayToSue { saleDate := { year := 2020, month := 3, day := 15 }, concealed := true,shouldHaveDiscovered := { year := 2020, month := 5, day := 1 } } = { year := 2021, month := 5, day := 1 }
#guard lastDayToSue { saleDate := { year := 2020, month := 3, day := 15 }, concealed := true,shouldHaveDiscovered := { year := 2021, month := 3, day := 15 } } = { year := 2022, month := 3, day := 15 }
#guard lastDayToSue { saleDate := { year := 2020, month := 3, day := 15 }, concealed := true,shouldHaveDiscovered := { year := 2021, month := 3, day := 16 } } = { year := 2022, month := 3, day := 15 }
#guard lastDayToSue { saleDate := { year := 2020, month := 3, day := 15 }, concealed := true,actualDiscovery := some { year := 2021, month := 3, day := 15 },shouldHaveDiscovered := { year := 2021, month := 3, day := 15 } } = { year := 2022, month := 3, day := 15 }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no concealment (P01): one year after sale
#guard (lastDayToSue {saleDate := ⟨2020, 3, 15⟩} == (⟨2021, 3, 15⟩ : Date))

-- no concealment, late discovery ignored (P01): tolling only on concealment
#guard (lastDayToSue {saleDate := ⟨2020, 3, 15⟩, actualDiscovery := some ⟨2021, 6, 1⟩, shouldHaveDiscovered := ⟨2021, 5, 1⟩} == (⟨2021, 3, 15⟩ : Date))

-- no concealment, year end (P01): one year after sale
#guard (lastDayToSue {saleDate := ⟨2020, 12, 31⟩} == (⟨2021, 12, 31⟩ : Date))

-- concealed, should-have earlier than actual (P02 P03 P04): earlier of 2021-06-01 and 2021-05-01
#guard (lastDayToSue {saleDate := ⟨2020, 3, 15⟩, concealed := true, actualDiscovery := some ⟨2020, 6, 1⟩, shouldHaveDiscovered := ⟨2020, 5, 1⟩} == (⟨2021, 5, 1⟩ : Date))

-- concealed, actual earlier (P02 P03 P04): earlier of 2021-06-01 and 2021-09-01
#guard (lastDayToSue {saleDate := ⟨2020, 3, 15⟩, concealed := true, actualDiscovery := some ⟨2020, 6, 1⟩, shouldHaveDiscovered := ⟨2020, 9, 1⟩} == (⟨2021, 6, 1⟩ : Date))

-- concealed, no actual discovery (P02 P04): one year after should-have date, under two-year cap
#guard (lastDayToSue {saleDate := ⟨2020, 3, 15⟩, concealed := true, shouldHaveDiscovered := ⟨2020, 9, 1⟩} == (⟨2021, 9, 1⟩ : Date))

-- concealed, should-have hits two-year cap (P04): 2022-09-01 capped at 2022-03-15
#guard (lastDayToSue {saleDate := ⟨2020, 3, 15⟩, concealed := true, shouldHaveDiscovered := ⟨2021, 9, 1⟩} == (⟨2022, 3, 15⟩ : Date))

-- should-have exactly one year after sale (P04): equal to cap
#guard (lastDayToSue {saleDate := ⟨2020, 3, 15⟩, concealed := true, shouldHaveDiscovered := ⟨2021, 3, 15⟩} == (⟨2022, 3, 15⟩ : Date))

-- should-have one day under (P04): under cap
#guard (lastDayToSue {saleDate := ⟨2020, 3, 15⟩, concealed := true, shouldHaveDiscovered := ⟨2021, 3, 14⟩} == (⟨2022, 3, 14⟩ : Date))

-- should-have one day over (P04): capped
#guard (lastDayToSue {saleDate := ⟨2020, 3, 15⟩, concealed := true, shouldHaveDiscovered := ⟨2021, 3, 16⟩} == (⟨2022, 3, 15⟩ : Date))

-- late actual and should-have, capped (P03 P04): earlier of 2022-12-01 and capped 2022-03-15
#guard (lastDayToSue {saleDate := ⟨2020, 3, 15⟩, concealed := true, actualDiscovery := some ⟨2021, 12, 1⟩, shouldHaveDiscovered := ⟨2021, 12, 1⟩} == (⟨2022, 3, 15⟩ : Date))

-- actual much earlier than should-have (P03 P04): earlier of 2021-04-01 and 2022-01-01
#guard (lastDayToSue {saleDate := ⟨2020, 3, 15⟩, concealed := true, actualDiscovery := some ⟨2020, 4, 1⟩, shouldHaveDiscovered := ⟨2021, 1, 1⟩} == (⟨2021, 4, 1⟩ : Date))

-- both one day before anniversary (P03 P04): one day under cap
#guard (lastDayToSue {saleDate := ⟨2020, 3, 15⟩, concealed := true, actualDiscovery := some ⟨2021, 3, 14⟩, shouldHaveDiscovered := ⟨2021, 3, 14⟩} == (⟨2022, 3, 14⟩ : Date))

end CaliforniaLaw.COM.S6110
