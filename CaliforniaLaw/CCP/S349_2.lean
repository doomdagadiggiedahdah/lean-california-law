/-!
# Code of Civil Procedure § 349.2

Status: **passed**

## The law

Stats. 1957, Ch. 1345. In force from between 1957-01-01 and 1959-01-01 (exact day not in files).

**P01** Where any acts or proceedings are taken under color of law by or on behalf of any city, county, city and county, special district, public corporation or other public entity for the authorization, sale or issuance of bonds:

**P02** (1) The validity of any such acts or proceedings for the authorization of bonds shall not be contested in any action unless such action shall have been brought within six months from the date of election authorizing said bonds, in cases where said bonds are required by law to be authorized at an election, or within six months from the date of adoption of a resolution or ordinance authorizing
such bonds, in cases where bonds are not required by law to be authorized at an election;

**P03** (2) The validity of any such acts or proceedings for the sale of bonds (including all acts or proceedings taken prior thereto and providing for the issuance of such bonds) shall not be contested in any action unless such action shall have been brought within six months from the date of sale of said bonds;

**P04** (3) The validity of any such acts or proceedings for the issuance and delivery of, or payment for, bonds shall not be contested in any action unless such action shall have been brought within six months from the date of issuance and delivery of, or payment for, said bonds.

**P05** Unless an action is commenced within the applicable time hereinabove specified, said acts or proceedings for the authorization, sale or issuance of bonds shall be held valid and
in every respect legal and incontestable.

**P06** This section shall not amend or repeal any existing statute prescribing a shorter period of limitation than that specified herein.

**P07** As used in this section, the term “bonds” means all instruments evidencing indebtedness incurred or to be incurred for any public purpose, all instruments evidencing the borrowing of money in anticipation of taxes, revenues or other income of a public body, all instruments payable from revenues or special funds, and all instruments funding or refunding any thereof or any indebtedness, but shall not include any special assessment bonds, special assessment refunding bonds, or bonds or other instruments issued to represent special assessments which are, directly or indirectly, secured by or payable from specific assessments levied against lands benefited, including bonds or other instruments issued under or pursuant to any statute, charter or ordinance
providing for the improvement of streets, the opening and widening of streets, the provision for off-street parking, or the refunding of any of the same.
-/

/-!
## Choices made where the text is open

- "Within six months from the date" is read as the same day-of-month six months later, inclusive. When that day does not exist (for example 31 August plus six months) the last day is taken as the end of the short month. Is that the right counting rule?
- An action filed before the starting event (for example before the sale) is treated as in time. Confirm.
- Where another statute sets a shorter period, the shorter one is used; a longer one is ignored. The header gives only its length in months, not which statute or when it starts.
- Whether an instrument counts as a "bond" (or as a special assessment bond) is a fact supplied by the header, not decided here.
- Action filed exactly on the six-month anniversary (e.g. election 2020-01-15, filed 2020-07-15): whether "within six months from" includes that day.
- Six months from a day that does not exist in the end month (e.g. August 31 to February).
- Action filed after a shorter statutory period but within six months: P06 keeps the shorter statute, but whether this section's function should then return 0 (it is the other statute that bars) is not stated.
-/

/-!
## Points a checker marked as unclear or missing

- P07 defines 'bonds' broadly (indebtedness, anticipation notes, revenue instruments, refundings). The code models only the special-assessment exclusion and treats everything else as a bond.
- A shorter limitation period in another statute (P06) can only be expressed in whole months. A shorter period stated in days (for example 60 days) cannot be entered.
- P04 runs from 'issuance and delivery of, or payment for'. There is one issuanceDate field, so the user must choose which event's date to use.
-/

namespace CaliforniaLaw.CCP.S349_2

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month, 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Which acts or proceedings are being contested (P02-P04). -/
inductive ActKind where
  /-- Authorization of bonds (P02). -/
  | authorization
  /-- Sale of bonds, including acts prior to it that provide for issuance (P03). -/
  | sale
  /-- Issuance and delivery of, or payment for, bonds (P04). -/
  | issuance
  deriving DecidableEq, Repr

/-- Facts about an action contesting the validity of bond proceedings (CCP 349.2). -/
structure Case where
  /-- Acts were taken under color of law by or for a city, county, city and county, special district, public corporation or other public entity (P01). -/
  publicEntityActs : Bool := true
  /-- The instrument is a special assessment bond or similar (special assessment refunding bond, or bond payable from specific assessments on benefited lands, including street improvement etc.), which is excluded from "bonds" (P07). -/
  specialAssessmentBond : Bool := false
  /-- Which acts are contested (P02-P04). -/
  kind : ActKind := ActKind.authorization
  /-- The bonds are required by law to be authorized at an election (P02). -/
  requiredElection : Bool := false
  /-- Date of the election authorizing the bonds (P02). -/
  electionDate : Date := {}
  /-- Date of adoption of the resolution or ordinance authorizing the bonds, when no election is required (P02). -/
  resolutionOrOrdinanceDate : Date := {}
  /-- Date of sale of the bonds (P03). -/
  saleDate : Date := {}
  /-- Date of issuance and delivery of, or payment for, the bonds (P04). -/
  issuanceDate : Date := {}
  /-- Date the action was brought (P02-P05). -/
  actionFiledDate : Date := {}
  /-- Length in months of a shorter limitation period set by another existing statute, if any (P06). -/
  shorterStatuteMonths : Option Nat := none
  deriving DecidableEq, Repr

/-- 1 if the action was brought in time so that this section does not bar contesting the validity (within six months of the relevant date, or within any shorter period set by another existing statute), or if the instrument is not a "bond" under this section; 0 if the acts are held valid and incontestable (P05). Does NOT decide the merits. -/
/- (1) "shall not be contested in any action unless such action shall have been brought within six months from the date of election authorizing said bonds ... or within six months from the date of adoption of a resolution or ordinance authorizing such bonds".
   (2) "... within six months from the date of sale of said bonds".
   (3) "... within six months from the date of issuance and delivery of, or payment for, said bonds."
   "Unless an action is commenced within the applicable time ... said acts or proceedings ... shall be held valid and in every respect legal and incontestable."
   "This section shall not amend or repeal any existing statute prescribing a shorter period of limitation".
   "bonds" excludes special assessment bonds.
   Reading: the last day is the same day-of-month six months later, inclusive (a day past the end of a short month ends the month);
   a shorter statute period replaces six months only if it is below six. Outside the section (not public entity, or special assessment bond) nothing is barred. -/
def contestAllowed (c : Case) : Nat :=
  let start : Date :=
    match c.kind with
    | ActKind.authorization => if c.requiredElection then c.electionDate else c.resolutionOrOrdinanceDate
    | ActKind.sale => c.saleDate
    | ActKind.issuance => c.issuanceDate
  let months : Nat :=
    match c.shorterStatuteMonths with
    | some n => if n < 6 then n else 6
    | none => 6
  let total := (start.month - 1) + months
  let dy := start.year + total / 12
  let dm := total % 12 + 1
  let f := c.actionFiledDate
  let inTime : Bool := decide (f.year < dy) || (f.year == dy && (decide (f.month < dm) || (f.month == dm && decide (f.day ≤ start.day))))
  if !c.publicEntityActs || c.specialAssessmentBond then 1
  else if inTime then 1 else 0

#guard contestAllowed { requiredElection := true, electionDate := { year := 2020, month := 1, day := 15 }, actionFiledDate := { year := 2020, month := 7, day := 15 } } = 1
#guard contestAllowed { requiredElection := true, electionDate := { year := 2020, month := 1, day := 15 }, actionFiledDate := { year := 2020, month := 7, day := 16 } } = 0
#guard contestAllowed { requiredElection := true, electionDate := { year := 2020, month := 1, day := 15 }, actionFiledDate := { year := 2020, month := 7, day := 14 } } = 1
#guard contestAllowed { requiredElection := false, resolutionOrOrdinanceDate := { year := 2020, month := 3, day := 1 }, electionDate := { year := 2000, month := 1, day := 1 }, actionFiledDate := { year := 2020, month := 9, day := 2 } } = 0
#guard contestAllowed { requiredElection := false, resolutionOrOrdinanceDate := { year := 2020, month := 3, day := 1 }, actionFiledDate := { year := 2020, month := 9, day := 1 } } = 1
#guard contestAllowed { kind := ActKind.sale, saleDate := { year := 2020, month := 8, day := 31 }, actionFiledDate := { year := 2021, month := 2, day := 28 } } = 1
#guard contestAllowed { kind := ActKind.sale, saleDate := { year := 2020, month := 8, day := 31 }, actionFiledDate := { year := 2021, month := 3, day := 1 } } = 0
#guard contestAllowed { kind := ActKind.issuance, issuanceDate := { year := 2020, month := 12, day := 10 }, actionFiledDate := { year := 2021, month := 6, day := 10 } } = 1
#guard contestAllowed { kind := ActKind.issuance, issuanceDate := { year := 2020, month := 12, day := 10 }, actionFiledDate := { year := 2021, month := 6, day := 11 } } = 0
#guard contestAllowed { kind := ActKind.sale, saleDate := { year := 2020, month := 1, day := 10 }, shorterStatuteMonths := some 3, actionFiledDate := { year := 2020, month := 4, day := 10 } } = 1
#guard contestAllowed { kind := ActKind.sale, saleDate := { year := 2020, month := 1, day := 10 }, shorterStatuteMonths := some 3, actionFiledDate := { year := 2020, month := 4, day := 11 } } = 0
#guard contestAllowed { kind := ActKind.sale, saleDate := { year := 2020, month := 1, day := 10 }, shorterStatuteMonths := some 9, actionFiledDate := { year := 2020, month := 7, day := 11 } } = 0
#guard contestAllowed { specialAssessmentBond := true, kind := ActKind.sale, saleDate := { year := 2020, month := 1, day := 10 }, actionFiledDate := { year := 2025, month := 1, day := 1 } } = 1
#guard contestAllowed { publicEntityActs := false, kind := ActKind.sale, saleDate := { year := 2020, month := 1, day := 10 }, actionFiledDate := { year := 2025, month := 1, day := 1 } } = 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- election auth, one day before 6 months (P02): within six months of election (ends 2020-07-15)
#guard (contestAllowed {kind := ActKind.authorization, requiredElection := true, electionDate := {year := 2020, month := 1, day := 15}, actionFiledDate := {year := 2020, month := 7, day := 14}} == 1)

-- election auth, one day after 6 months (P02 P05): beyond six months; held valid and incontestable
#guard (contestAllowed {kind := ActKind.authorization, requiredElection := true, electionDate := {year := 2020, month := 1, day := 15}, actionFiledDate := {year := 2020, month := 7, day := 16}} == 0)

-- resolution auth, inside (P02): within six months of adoption (ends 2020-09-10)
#guard (contestAllowed {kind := ActKind.authorization, requiredElection := false, resolutionOrOrdinanceDate := {year := 2020, month := 3, day := 10}, actionFiledDate := {year := 2020, month := 9, day := 9}} == 1)

-- resolution auth, outside (P02 P05): beyond six months
#guard (contestAllowed {kind := ActKind.authorization, requiredElection := false, resolutionOrOrdinanceDate := {year := 2020, month := 3, day := 10}, actionFiledDate := {year := 2020, month := 9, day := 11}} == 0)

-- election required uses election date (P02): election required: count from election, under four months
#guard (contestAllowed {kind := ActKind.authorization, requiredElection := true, electionDate := {year := 2020, month := 1, day := 15}, resolutionOrOrdinanceDate := {year := 2019, month := 1, day := 1}, actionFiledDate := {year := 2020, month := 5, day := 1}} == 1)

-- no election required uses resolution date (P02 P05): count from resolution, over 16 months
#guard (contestAllowed {kind := ActKind.authorization, requiredElection := false, electionDate := {year := 2020, month := 1, day := 15}, resolutionOrOrdinanceDate := {year := 2019, month := 1, day := 1}, actionFiledDate := {year := 2020, month := 5, day := 1}} == 0)

-- sale, across year end, inside (P03): six months ends 2022-03-01
#guard (contestAllowed {kind := ActKind.sale, saleDate := {year := 2021, month := 9, day := 1}, actionFiledDate := {year := 2022, month := 2, day := 28}} == 1)

-- sale, across year end, outside (P03 P05): beyond 2022-03-01
#guard (contestAllowed {kind := ActKind.sale, saleDate := {year := 2021, month := 9, day := 1}, actionFiledDate := {year := 2022, month := 3, day := 2}} == 0)

-- sale counted from sale date not issuance (P03 P05): sale six months ends 2021-07-10
#guard (contestAllowed {kind := ActKind.sale, saleDate := {year := 2021, month := 1, day := 10}, issuanceDate := {year := 2021, month := 6, day := 1}, actionFiledDate := {year := 2021, month := 10, day := 1}} == 0)

-- issuance, inside (P04): six months ends 2022-10-20
#guard (contestAllowed {kind := ActKind.issuance, issuanceDate := {year := 2022, month := 4, day := 20}, actionFiledDate := {year := 2022, month := 10, day := 19}} == 1)

-- issuance, outside (P04 P05): beyond six months
#guard (contestAllowed {kind := ActKind.issuance, issuanceDate := {year := 2022, month := 4, day := 20}, actionFiledDate := {year := 2022, month := 10, day := 21}} == 0)

-- issuance counted from issuance date not sale (P04): issuance six months ends 2021-12-01
#guard (contestAllowed {kind := ActKind.issuance, saleDate := {year := 2021, month := 1, day := 10}, issuanceDate := {year := 2021, month := 6, day := 1}, actionFiledDate := {year := 2021, month := 10, day := 1}} == 1)

-- filed same day as sale (P03): within six months
#guard (contestAllowed {kind := ActKind.sale, saleDate := {year := 2023, month := 5, day := 5}, actionFiledDate := {year := 2023, month := 5, day := 5}} == 1)

-- special assessment bond, late (P07): special assessment bonds are not bonds under the section
#guard (contestAllowed {specialAssessmentBond := true, kind := ActKind.sale, saleDate := {year := 2020, month := 1, day := 1}, actionFiledDate := {year := 2025, month := 1, day := 1}} == 1)

-- not public entity, late (P01): section covers only acts by public entities
#guard (contestAllowed {publicEntityActs := false, kind := ActKind.sale, saleDate := {year := 2020, month := 1, day := 1}, actionFiledDate := {year := 2025, month := 1, day := 1}} == 1)

-- years late (P03 P05): well past six months
#guard (contestAllowed {kind := ActKind.sale, saleDate := {year := 2020, month := 1, day := 1}, actionFiledDate := {year := 2025, month := 1, day := 1}} == 0)

-- within shorter 3-month statute (P03 P06): within both the 3-month and 6-month periods
#guard (contestAllowed {kind := ActKind.sale, saleDate := {year := 2021, month := 1, day := 10}, actionFiledDate := {year := 2021, month := 3, day := 5}, shorterStatuteMonths := some 3} == 1)

end CaliforniaLaw.CCP.S349_2
