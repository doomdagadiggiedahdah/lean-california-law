/-!
# Labor Code § 1305

Status: **passed**

## The law

Stats. 2017, Ch. 561, Sec. 155 (AB 1516, 2017-18 session). In force from 2018-01-01.

**P01** (a) All fines and penalties collected under this chapter, other than as the result of a judicial proceeding to enforce collection, shall be paid to the department in the form of remittances payable to the Department of Industrial Relations.

**P02** The department shall transmit the payments to the State Treasury and the payments shall be credited to the General Fund.

**P03** (b) Notwithstanding Section 1463 of the Penal Code, all fines and penalties collected in judicial proceedings to enforce their collection, except for the civil penalties that are assessed and collected pursuant to Sections 1287, 1288, and 1289, shall be allocated pursuant to court order.

**P04** The court shall direct that 50 percent of the fines and penalties assessed shall be
transmitted to the county treasury, if prosecuted by the district attorney or the county counsel, or to the city treasury, if prosecuted by the city attorney, 25 percent of the fines and penalties assessed shall be transmitted to the Department of Industrial Relations to be available, upon appropriation by the Legislature, for the purpose of recovering costs incurred by the department pursuant to this chapter, and 25 percent of the fines and penalties assessed be transmitted to the Treasurer for deposit in the State Treasury to the credit of the General Fund.
-/

/-!
## Choices made where the text is open

- Where does the 50 percent go when the prosecutor is someone other than the district attorney, county counsel or city attorney? The section is silent; I send nothing anywhere.
- Where do judicial civil penalties under Sections 1287, 1288 and 1289 go? The section only says they are excepted from (b); I allocate nothing.
- Each share is rounded down, so up to 2 cents of a judicial amount may be unallocated. Who gets the remainder?
- "Allocated pursuant to court order" leaves the allocation to the court; I follow the 50/25/25 split in P04.
- Judicial proceeding prosecuted by someone other than the DA, county counsel or city attorney: P04 names no recipient for the 50 percent share, so whether the local share is 0 (or goes elsewhere) is not settled by the words.
- Rounding of fractional cents is not addressed by the section (tested only per the header's round-down convention).
- Judicial collections of 1287-1289 civil penalties: the section excepts them from court-order allocation but does not say where they go.
-/

/-!
## Points a checker marked as unclear or missing

- judicially collected 1287-1289 civil penalties are excluded from (b), and (a) covers only non-judicial collections; the section names no destination, and the code returns 0 for every recipient.
- for a prosecutor other than DA, county counsel or city attorney, P04 names no recipient for the 50 percent share; the code gives 0 locally and leaves that half unallocated.
- shares are rounded down to the cent, so small amounts can leave cents unallocated; the section gives no rounding rule.
- P04 computes shares on amounts 'assessed' while P03 speaks of amounts 'collected'; a single totalCents field cannot hold both if they differ.
-/

namespace CaliforniaLaw.LAB.S1305

/-- Who prosecuted a judicial enforcement proceeding (P04). -/
inductive Prosecutor where
  /-- Prosecuted by the district attorney (P04). -/
  | districtAttorney
  /-- Prosecuted by the county counsel (P04). -/
  | countyCounsel
  /-- Prosecuted by the city attorney (P04). -/
  | cityAttorney
  /-- Any other prosecutor (P04 names no local recipient for it). -/
  | other
  deriving DecidableEq, Repr

/-- One amount of fines and penalties under the chapter (P01-P04). -/
structure Case where
  /-- The amount of fines and penalties, in cents. For a judicial proceeding this is the amount assessed (P04 computes shares on the amount assessed); for a non-judicial collection it is the amount remitted (P01). -/
  totalCents : Nat := 0
  /-- True if the amount is collected in a judicial proceeding to enforce collection (P03); false if collected otherwise (P01). -/
  judicialProceeding : Bool := false
  /-- True if the amount is civil penalties assessed and collected under Sections 1287, 1288 and 1289 (P03). -/
  civilPenalty1287to1289 : Bool := false
  /-- Who prosecuted the judicial proceeding (P04). Irrelevant if not judicial. -/
  prosecutor : Prosecutor := Prosecutor.other
  deriving DecidableEq, Repr

/-- Helper: the collection is judicial and is not a 1287-1289 civil penalty, so P04 shares apply. -/
def judicialShared (c : Case) : Bool :=
  c.judicialProceeding && !c.civilPenalty1287to1289

/-- Cents transmitted to the county treasury (DA or county counsel) or city treasury (city attorney): 50 percent of totalCents, rounded down, if the collection is judicial, is not a 1287-1289 civil penalty, and the prosecutor is the DA, county counsel or city attorney (P04). 0 in every other case. -/
/- "The court shall direct that 50 percent of the fines and penalties assessed shall be transmitted to the county treasury, if prosecuted by the district attorney or the county counsel, or to the city treasury, if prosecuted by the city attorney"
   For any other prosecutor the section names no recipient: 0 here. -/
def localTreasuryCents (c : Case) : Nat :=
  if judicialShared c then
    match c.prosecutor with
    | Prosecutor.other => 0
    | _ => c.totalCents * 50 / 100
  else 0

/-- Cents transmitted to the Department of Industrial Relations for cost recovery: 25 percent of totalCents, rounded down, if the collection is judicial and not a 1287-1289 civil penalty, whoever prosecuted (P04). 0 otherwise. Non-judicial remittances to the department are credited to the General Fund, not counted here (P01-P02). -/
/- "25 percent of the fines and penalties assessed shall be transmitted to the Department of Industrial Relations to be available, upon appropriation by the Legislature, for the purpose of recovering costs incurred by the department pursuant to this chapter" -/
def dirCostRecoveryCents (c : Case) : Nat :=
  if judicialShared c then c.totalCents * 25 / 100 else 0

/-- Cents credited to the General Fund: all of totalCents if the collection is not judicial (P01-P02), including 1287-1289 penalties; 25 percent of totalCents, rounded down, if judicial and not a 1287-1289 civil penalty, whoever prosecuted (P04). 0 for judicial 1287-1289 civil penalties, which the section leaves unallocated. -/
/- "All fines and penalties collected under this chapter, other than as the result of a judicial proceeding to enforce collection, shall be paid to the department ... The department shall transmit the payments to the State Treasury and the payments shall be credited to the General Fund."
   "25 percent of the fines and penalties assessed be transmitted to the Treasurer for deposit in the State Treasury to the credit of the General Fund."
   "except for the civil penalties that are assessed and collected pursuant to Sections 1287, 1288, and 1289": the exception attaches to the judicial allocation in (b) only. -/
def generalFundCents (c : Case) : Nat :=
  if !c.judicialProceeding then c.totalCents
  else if c.civilPenalty1287to1289 then 0
  else c.totalCents * 25 / 100

#guard localTreasuryCents { totalCents := 10000, judicialProceeding := true, prosecutor := Prosecutor.districtAttorney } = 5000
#guard localTreasuryCents { totalCents := 10000, judicialProceeding := true, prosecutor := Prosecutor.countyCounsel } = 5000
#guard localTreasuryCents { totalCents := 10000, judicialProceeding := true, prosecutor := Prosecutor.cityAttorney } = 5000
#guard localTreasuryCents { totalCents := 10000, judicialProceeding := true, prosecutor := Prosecutor.other } = 0
#guard localTreasuryCents { totalCents := 101, judicialProceeding := true, prosecutor := Prosecutor.districtAttorney } = 50
#guard localTreasuryCents { totalCents := 1, judicialProceeding := true, prosecutor := Prosecutor.districtAttorney } = 0
#guard localTreasuryCents { totalCents := 10000, prosecutor := Prosecutor.districtAttorney } = 0
#guard localTreasuryCents { totalCents := 10000, judicialProceeding := true, civilPenalty1287to1289 := true, prosecutor := Prosecutor.districtAttorney } = 0
#guard dirCostRecoveryCents { totalCents := 10000, judicialProceeding := true } = 2500
#guard dirCostRecoveryCents { totalCents := 103, judicialProceeding := true } = 25
#guard dirCostRecoveryCents { totalCents := 3, judicialProceeding := true } = 0
#guard dirCostRecoveryCents { totalCents := 10000, judicialProceeding := false } = 0
#guard dirCostRecoveryCents { totalCents := 10000, judicialProceeding := true, civilPenalty1287to1289 := true } = 0
#guard generalFundCents { totalCents := 777 } = 777
#guard generalFundCents { totalCents := 777, civilPenalty1287to1289 := true } = 777
#guard generalFundCents { totalCents := 10000, judicialProceeding := true } = 2500
#guard generalFundCents { totalCents := 10000, judicialProceeding := true, civilPenalty1287to1289 := true } = 0
#guard generalFundCents { totalCents := 0 } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- non-judicial: all to General Fund (P01 P02): non-judicial remittances go to DIR and are credited to the General Fund
#guard (generalFundCents {totalCents := 10000} == 10000)

-- non-judicial: nothing local (P01 P02): no local share outside judicial proceedings
#guard (localTreasuryCents {totalCents := 10000} == 0)

-- non-judicial: no DIR cost-recovery share (P01 P02): non-judicial payments are credited to the General Fund
#guard (dirCostRecoveryCents {totalCents := 10000} == 0)

-- non-judicial 1287 penalty still all General Fund (P01 P02 P03): P01 covers all fines and penalties not collected judicially; the 1287-1289 exception is only in (b)
#guard (generalFundCents {totalCents := 10000, civilPenalty1287to1289 := true} == 10000)

-- non-judicial with DA named: still no local share (P01 P02): prosecutor matters only in judicial proceedings
#guard (localTreasuryCents {totalCents := 10000, prosecutor := Prosecutor.districtAttorney} == 0 && generalFundCents {totalCents := 10000, prosecutor := Prosecutor.districtAttorney} == 10000)

-- judicial DA: 50 percent to county (P03 P04): 50 percent to county treasury if prosecuted by DA
#guard (localTreasuryCents {totalCents := 10000, judicialProceeding := true, prosecutor := Prosecutor.districtAttorney} == 5000)

-- judicial DA: 25 percent to DIR (P03 P04): 25 percent to DIR
#guard (dirCostRecoveryCents {totalCents := 10000, judicialProceeding := true, prosecutor := Prosecutor.districtAttorney} == 2500)

-- judicial DA: 25 percent to General Fund (P03 P04): 25 percent to the Treasurer for the General Fund
#guard (generalFundCents {totalCents := 10000, judicialProceeding := true, prosecutor := Prosecutor.districtAttorney} == 2500)

-- judicial county counsel: 50 percent local (P04): county counsel prosecution sends 50 percent to county treasury
#guard (localTreasuryCents {totalCents := 10000, judicialProceeding := true, prosecutor := Prosecutor.countyCounsel} == 5000)

-- judicial city attorney: 50 percent local (P04): city attorney prosecution sends 50 percent to city treasury
#guard (localTreasuryCents {totalCents := 10000, judicialProceeding := true, prosecutor := Prosecutor.cityAttorney} == 5000)

-- judicial city attorney: DIR and GF 25 each (P04): the 25 percent shares do not depend on the prosecutor
#guard (dirCostRecoveryCents {totalCents := 10000, judicialProceeding := true, prosecutor := Prosecutor.cityAttorney} == 2500 && generalFundCents {totalCents := 10000, judicialProceeding := true, prosecutor := Prosecutor.cityAttorney} == 2500)

-- judicial other prosecutor: DIR 25 percent (P04): DIR share is not conditioned on who prosecuted
#guard (dirCostRecoveryCents {totalCents := 10000, judicialProceeding := true, prosecutor := Prosecutor.other} == 2500)

-- judicial other prosecutor: GF 25 percent (P04): General Fund share is not conditioned on who prosecuted
#guard (generalFundCents {totalCents := 10000, judicialProceeding := true, prosecutor := Prosecutor.other} == 2500)

-- judicial 1287 penalty: no local share (P03 P04): 1287-1289 civil penalties are excepted from the court-order allocation
#guard (localTreasuryCents {totalCents := 10000, judicialProceeding := true, civilPenalty1287to1289 := true, prosecutor := Prosecutor.districtAttorney} == 0)

-- judicial 1287 penalty: no DIR share (P03 P04): excepted from P04 allocation
#guard (dirCostRecoveryCents {totalCents := 10000, judicialProceeding := true, civilPenalty1287to1289 := true, prosecutor := Prosecutor.cityAttorney} == 0)

-- judicial 1287 penalty: no GF share (P01 P03 P04): not non-judicial (P01) and excepted from P04
#guard (generalFundCents {totalCents := 10000, judicialProceeding := true, civilPenalty1287to1289 := true, prosecutor := Prosecutor.countyCounsel} == 0)

-- judicial DA odd amount rounds down (P04): 50.5 -> 50, 25.25 -> 25
#guard (localTreasuryCents {totalCents := 101, judicialProceeding := true, prosecutor := Prosecutor.districtAttorney} == 50 && dirCostRecoveryCents {totalCents := 101, judicialProceeding := true, prosecutor := Prosecutor.districtAttorney} == 25 && generalFundCents {totalCents := 101, judicialProceeding := true, prosecutor := Prosecutor.districtAttorney} == 25)

-- zero amount judicial (P04): percentages of zero
#guard (localTreasuryCents {totalCents := 0, judicialProceeding := true, prosecutor := Prosecutor.districtAttorney} == 0 && generalFundCents {totalCents := 0, judicialProceeding := true, prosecutor := Prosecutor.districtAttorney} == 0)

end CaliforniaLaw.LAB.S1305
