/-!
# Code of Civil Procedure § 344

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** In an action brought to recover a balance due upon a mutual, open, and current account, where there have been reciprocal demands between the parties, the cause of action is deemed to have accrued from the time of the last item proved in the account on either side.
-/

/-!
## Points a checker marked as unclear or missing

- 'an action brought to recover a balance due' is not a separate input. It is assumed from the context of the case.
- the code returns none when no item is proved. The section gives no accrual date then, so this is a fair reading.
-/

namespace CaliforniaLaw.CCP.S344

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month, 1 to 12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- One item in an account between the parties (P01). -/
structure Item where
  /-- Date of the item. -/
  date : Date := {}
  /-- The item was proved in the action (P01, "last item proved"). -/
  proved : Bool := false
  /-- The item is on one side of the account (true) or the other (false). Either side counts. -/
  plaintiffSide : Bool := true
  deriving DecidableEq, Repr

/-- Facts about an action to recover a balance on an account (P01). -/
structure Case where
  /-- The account is a mutual, open, and current account (P01). -/
  mutualOpenCurrent : Bool := false
  /-- There have been reciprocal demands between the parties (P01). -/
  reciprocalDemands : Bool := false
  /-- All items in the account, in any order (P01). -/
  items : List Item := []
  deriving DecidableEq, Repr

/-- The date the cause of action is deemed to have accrued: the date of the latest proved item on either side. `none` if the section's rule does not apply (not a mutual open current account with reciprocal demands) or no item was proved. Does NOT cover the limitation period or when it expires. -/
/- P01: "In an action brought to recover a balance due upon a mutual, open, and current account, where
   there have been reciprocal demands between the parties, the cause of action is deemed to have
   accrued from the time of the last item proved in the account on either side."
   Both conditions are required. Only proved items count; the side is ignored. -/
def accrualDate (c : Case) : Option Date :=
  if c.mutualOpenCurrent && c.reciprocalDemands then
    c.items.foldl (fun (acc : Option Date) (i : Item) =>
      if i.proved then
        (match acc with
          | none => some i.date
          | some d => if accrualDate.later i.date d then some i.date else some d)
      else acc) none
  else none
where
  later (a b : Date) : Bool :=
    decide (b.year < a.year)
      || (decide (a.year = b.year) && (decide (b.month < a.month)
          || (decide (a.month = b.month) && decide (b.day < a.day))))

def mkDate (y m d : Nat) : Date := { year := y, month := m, day := d }

def mkItem (y m d : Nat) (p : Bool) (side : Bool := true) : Item :=
  { date := mkDate y m d, proved := p, plaintiffSide := side }

#guard accrualDate ({} : Case) = none
#guard accrualDate ({ mutualOpenCurrent := true, reciprocalDemands := true } : Case) = none
#guard accrualDate ({ mutualOpenCurrent := true, reciprocalDemands := false, items := [mkItem 2000 1 1 true] } : Case) = none
#guard accrualDate ({ mutualOpenCurrent := false, reciprocalDemands := true, items := [mkItem 2000 1 1 true] } : Case) = none
#guard accrualDate ({ mutualOpenCurrent := true, reciprocalDemands := true, items := [mkItem 2000 1 1 true] } : Case) = some (mkDate 2000 1 1)
#guard accrualDate ({ mutualOpenCurrent := true, reciprocalDemands := true, items := [mkItem 2000 1 1 true, mkItem 2001 1 1 true] } : Case) = some (mkDate 2001 1 1)
#guard accrualDate ({ mutualOpenCurrent := true, reciprocalDemands := true, items := [mkItem 2001 1 1 true, mkItem 2000 1 1 true] } : Case) = some (mkDate 2001 1 1)
#guard accrualDate ({ mutualOpenCurrent := true, reciprocalDemands := true, items := [mkItem 2000 1 1 true, mkItem 2001 1 1 false] } : Case) = some (mkDate 2000 1 1)
#guard accrualDate ({ mutualOpenCurrent := true, reciprocalDemands := true, items := [mkItem 2000 1 1 true true, mkItem 2000 6 1 true false] } : Case) = some (mkDate 2000 6 1)
#guard accrualDate ({ mutualOpenCurrent := true, reciprocalDemands := true, items := [mkItem 2000 6 1 true, mkItem 2000 6 2 true, mkItem 2000 5 30 true] } : Case) = some (mkDate 2000 6 2)
#guard accrualDate ({ mutualOpenCurrent := true, reciprocalDemands := true, items := [mkItem 2000 1 1 false] } : Case) = none

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- single proved item (P01): last item proved is the only one
#guard (accrualDate {mutualOpenCurrent := true, reciprocalDemands := true, items := [{date := {year := 2020, month := 3, day := 5}, proved := true}]} == some ({year := 2020, month := 3, day := 5} : Date))

-- not mutual open current (P01): rule only for mutual, open, current accounts
#guard (accrualDate {mutualOpenCurrent := false, reciprocalDemands := true, items := [{date := {year := 2020, month := 3, day := 5}, proved := true}]} == (none : Option Date))

-- no reciprocal demands (P01): requires reciprocal demands
#guard (accrualDate {mutualOpenCurrent := true, reciprocalDemands := false, items := [{date := {year := 2020, month := 3, day := 5}, proved := true}]} == (none : Option Date))

-- neither condition (P01): rule does not apply
#guard (accrualDate {items := [{date := {year := 2020, month := 3, day := 5}, proved := true}]} == (none : Option Date))

-- no items (P01): no item proved
#guard (accrualDate {mutualOpenCurrent := true, reciprocalDemands := true, items := []} == (none : Option Date))

-- only unproved items (P01): no item proved
#guard (accrualDate {mutualOpenCurrent := true, reciprocalDemands := true, items := [{date := {year := 2020, month := 3, day := 5}, proved := false}, {date := {year := 2021, month := 1, day := 1}, proved := false, plaintiffSide := false}]} == (none : Option Date))

-- later item on other side (P01): last item on either side
#guard (accrualDate {mutualOpenCurrent := true, reciprocalDemands := true, items := [{date := {year := 2020, month := 3, day := 5}, proved := true, plaintiffSide := true}, {date := {year := 2020, month := 7, day := 1}, proved := true, plaintiffSide := false}]} == some ({year := 2020, month := 7, day := 1} : Date))

-- later item on plaintiff side (P01): last item on either side
#guard (accrualDate {mutualOpenCurrent := true, reciprocalDemands := true, items := [{date := {year := 2020, month := 9, day := 5}, proved := true, plaintiffSide := true}, {date := {year := 2020, month := 7, day := 1}, proved := true, plaintiffSide := false}]} == some ({year := 2020, month := 9, day := 5} : Date))

-- later unproved item ignored (P01): only items proved count
#guard (accrualDate {mutualOpenCurrent := true, reciprocalDemands := true, items := [{date := {year := 2020, month := 3, day := 5}, proved := true}, {date := {year := 2022, month := 1, day := 1}, proved := false, plaintiffSide := false}]} == some ({year := 2020, month := 3, day := 5} : Date))

-- unordered list, year decides (P01): latest by year, regardless of list order or later month/day
#guard (accrualDate {mutualOpenCurrent := true, reciprocalDemands := true, items := [{date := {year := 2021, month := 1, day := 1}, proved := true}, {date := {year := 2019, month := 12, day := 31}, proved := true, plaintiffSide := false}, {date := {year := 2020, month := 6, day := 15}, proved := true}]} == some ({year := 2021, month := 1, day := 1} : Date))

-- same month, day decides (P01): one day later is last
#guard (accrualDate {mutualOpenCurrent := true, reciprocalDemands := true, items := [{date := {year := 2020, month := 5, day := 20}, proved := true, plaintiffSide := false}, {date := {year := 2020, month := 5, day := 21}, proved := true}]} == some ({year := 2020, month := 5, day := 21} : Date))

-- same year, month decides (P01): later month is last
#guard (accrualDate {mutualOpenCurrent := true, reciprocalDemands := true, items := [{date := {year := 2020, month := 4, day := 30}, proved := true}, {date := {year := 2020, month := 2, day := 28}, proved := true, plaintiffSide := false}]} == some ({year := 2020, month := 4, day := 30} : Date))

-- tie on both sides (P01): both last items share the date
#guard (accrualDate {mutualOpenCurrent := true, reciprocalDemands := true, items := [{date := {year := 2020, month := 5, day := 20}, proved := true, plaintiffSide := false}, {date := {year := 2020, month := 5, day := 20}, proved := true}]} == some ({year := 2020, month := 5, day := 20} : Date))

-- only other side proved (P01): last proved item, on the defendant's side
#guard (accrualDate {mutualOpenCurrent := true, reciprocalDemands := true, items := [{date := {year := 2023, month := 8, day := 9}, proved := false}, {date := {year := 2018, month := 2, day := 3}, proved := true, plaintiffSide := false}]} == some ({year := 2018, month := 2, day := 3} : Date))

end CaliforniaLaw.CCP.S344
