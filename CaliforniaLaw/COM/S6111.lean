/-!
# Commercial Code § 6111

Status: **passed**

## The law

Stats. 1990, Ch. 1191, Sec. 3 (AB 3653, 1989-90 session). In force from 1991-01-01.

**P01** (a) Except to the extent provided in subdivision (b), this division shall apply to a bulk sale if the date of the bulk sale is on or after January 1, 1991.

**P02** (b) If the date of a bulk sale is on or after January 1, 1991, and the date of the bulk-sale agreement is before January 1, 1991, all of the following shall apply:

**P03** (1) Paragraph (2) of subdivision (a) of Section 6103 and subdivision (b) of Section 6103 shall not apply and this division shall apply only if the goods are located in this state.

**P04** (2) Subdivision (a) of Section 6104 shall not apply.

**P05** (3) The buyer is required under subdivision (b) of Section 6104 to give notice in accordance with Section 6107, as in effect on December 31, 1990, rather than Section 6105.

**P06** (4) The buyer is required under subdivision (c) of Section 6104 to comply with Section 6106, as in effect on
December 31, 1990, if the bulk sale is within the scope of that section, rather than Section 6106.2.

**P07** (5) Section 6105 shall not apply, and Section 6107, as in effect on December 31, 1990, shall apply.

**P08** (6) Sections 6106.2 and 6106.4 shall not apply, and Sections 6106 and 6106.1, as in effect on December 31, 1990, shall apply.

**P09** (7) No action may be brought under this division, as in effect either before or on or after January 1, 1991, if the provisions of this division, as in effect on December 31, 1990, have been complied with.
-/

/-!
## Choices made where the text is open

- P09 (b)(7) is read as limited by the lead-in of (b): a sale on or after 1991-01-01 with an agreement before it. Does the bar also apply to other sales? actionBarred is false outside that case.
- P03 says the division applies "only if" goods are in California for old agreements. I return applies when the goods are in California, as the header says, though other sections (such as 6103) might still exclude the sale.
- P01 and P03 do not say what happens for a sale before 1991; the answer is decidedElsewhere.
- Does the P09 compliance fact (complied1990Provisions) cover compliance with every old provision, or only the ones relevant to the claimant? Taken as one given fact.
- actionBarred for a sale dated before January 1, 1991 where the 1990 provisions were complied with: P09 sits in (b) which needs a sale on or after 1991, but its words reach actions under the division "as in effect before"; left out.
-/

/-!
## Points a checker marked as unclear or missing

- actionBarred limits P09 to the transitional case (sale on/after 1991-01-01, agreement before), since (7) sits under the lead-in of (b). A fair reading.
- a sale before 1991-01-01 returns decidedElsewhere rather than doesNotApply; (a) only states when the division applies, so this is a fair reading.
- the rules of P04-P08 (which notice and statutes apply: old 6106/6106.1/6107 instead of 6105/6106.2/6106.4, and 6104(a) not applying) are not modeled.
-/

namespace CaliforniaLaw.COM.S6111

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month, 1 to 12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Whether the division applies. -/
inductive Applicability where
  /-- The division applies (P01, P03). -/
  | applies
  /-- The division does not apply (P03). -/
  | doesNotApply
  /-- This section does not decide it; other sections of the division (such as Section 6103) govern. -/
  | decidedElsewhere
  deriving DecidableEq, Repr

/-- Facts about a bulk sale (P01-P09). -/
structure Case where
  /-- The date of the bulk sale (P01, P02). -/
  bulkSaleDate : Date := {}
  /-- The date of the bulk-sale agreement (P02). -/
  agreementDate : Date := {}
  /-- The goods are located in California (P03). -/
  goodsInCalifornia : Bool := false
  /-- The provisions of the division as in effect on December 31, 1990 have been complied with (P09). -/
  complied1990Provisions : Bool := false
  deriving DecidableEq, Repr

/- Helper: the date is before January 1, 1991. January 1 is the first day of 1991, so only the
   year matters. -/
def beforeJan1991 (d : Date) : Bool := decide (d.year < 1991)

/- (a) "Except to the extent provided in subdivision (b), this division shall apply to a bulk sale
   if the date of the bulk sale is on or after January 1, 1991."
   (b) "If the date of a bulk sale is on or after January 1, 1991, and the date of the bulk-sale
   agreement is before January 1, 1991, all of the following shall apply: (1) ... this division
   shall apply only if the goods are located in this state."
   Reading: sale before 1991 is decided elsewhere; old agreement plus goods outside California
   means it does not apply; otherwise applies (as the header states). -/
/-- Whether the division applies to the bulk sale (P01, P03). For a sale before January 1, 1991 the answer is decidedElsewhere. For a sale on or after it with an agreement before it, the division applies only if the goods are in California. For other sales on or after it, this section does not say whether the division applies, and the answer is applies. It does NOT cover which notice rules apply. -/
def divisionApplies (c : Case) : Applicability :=
  if beforeJan1991 c.bulkSaleDate then Applicability.decidedElsewhere
  else if beforeJan1991 c.agreementDate then
    (if c.goodsInCalifornia then Applicability.applies else Applicability.doesNotApply)
  else Applicability.applies

/- (b)(7) "No action may be brought under this division, as in effect either before or on or after
   January 1, 1991, if the provisions of this division, as in effect on December 31, 1990, have
   been complied with."
   Reading: (7) sits under the lead-in of (b), so it is limited to a sale on or after 1991 with an
   agreement before 1991. -/
/-- True if no action may be brought under the division because the December 31, 1990 provisions were complied with (P09). It does NOT cover any other bar. -/
def actionBarred (c : Case) : Bool :=
  !beforeJan1991 c.bulkSaleDate && beforeJan1991 c.agreementDate && c.complied1990Provisions

-- Tests
#guard divisionApplies { bulkSaleDate := { year := 1990, month := 12, day := 31 } } = Applicability.decidedElsewhere
#guard divisionApplies { bulkSaleDate := { year := 1991, month := 1, day := 1 },agreementDate := { year := 1991, month := 1, day := 1 } } = Applicability.applies
#guard divisionApplies { bulkSaleDate := { year := 1991, month := 1, day := 1 },agreementDate := { year := 1990, month := 12, day := 31 }, goodsInCalifornia := true } = Applicability.applies
#guard divisionApplies { bulkSaleDate := { year := 1991, month := 1, day := 1 },agreementDate := { year := 1990, month := 12, day := 31 }, goodsInCalifornia := false } = Applicability.doesNotApply
#guard divisionApplies { bulkSaleDate := { year := 1995, month := 6, day := 1 },agreementDate := { year := 1995, month := 5, day := 1 }, goodsInCalifornia := false } = Applicability.applies
#guard divisionApplies { bulkSaleDate := { year := 1992, month := 3, day := 1 },agreementDate := { year := 1989, month := 5, day := 1 }, goodsInCalifornia := false } = Applicability.doesNotApply
#guard actionBarred { bulkSaleDate := { year := 1991, month := 1, day := 1 },agreementDate := { year := 1990, month := 12, day := 31 }, complied1990Provisions := true } = true
#guard actionBarred { bulkSaleDate := { year := 1991, month := 1, day := 1 },agreementDate := { year := 1990, month := 12, day := 31 }, complied1990Provisions := false } = false
#guard actionBarred { bulkSaleDate := { year := 1991, month := 1, day := 1 },agreementDate := { year := 1991, month := 1, day := 1 }, complied1990Provisions := true } = false
#guard actionBarred { bulkSaleDate := { year := 1990, month := 12, day := 31 },agreementDate := { year := 1990, month := 6, day := 1 }, complied1990Provisions := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- sale 1990-12-31 (P01): sale before 1991
#guard (divisionApplies {bulkSaleDate := ⟨1990, 12, 31⟩, agreementDate := ⟨1990, 6, 1⟩, goodsInCalifornia := true} == Applicability.decidedElsewhere)

-- sale 1991-01-01, agreement 1991-01-01 (P01 P02): both on or after; (b) not triggered
#guard (divisionApplies {bulkSaleDate := ⟨1991, 1, 1⟩, agreementDate := ⟨1991, 1, 1⟩} == Applicability.applies)

-- sale 1991-01-01, agreement 1990-12-31, goods outside (P02 P03): applies only if goods in state
#guard (divisionApplies {bulkSaleDate := ⟨1991, 1, 1⟩, agreementDate := ⟨1990, 12, 31⟩, goodsInCalifornia := false} == Applicability.doesNotApply)

-- sale 1991-01-01, agreement 1990-12-31, goods in CA (P01 P02 P03): goods in state
#guard (divisionApplies {bulkSaleDate := ⟨1991, 1, 1⟩, agreementDate := ⟨1990, 12, 31⟩, goodsInCalifornia := true} == Applicability.applies)

-- sale 1991-01-02, agreement 1991-01-02, goods outside (P01): goods-location limit only in (b)
#guard (divisionApplies {bulkSaleDate := ⟨1991, 1, 2⟩, agreementDate := ⟨1991, 1, 2⟩, goodsInCalifornia := false} == Applicability.applies)

-- sale 1995, agreement 1989, goods outside (P02 P03): (b) case, goods outside
#guard (divisionApplies {bulkSaleDate := ⟨1995, 3, 1⟩, agreementDate := ⟨1989, 7, 15⟩, goodsInCalifornia := false} == Applicability.doesNotApply)

-- sale 1991-01-01, agreement 1991-01-01, goods in CA (P01): (b) not triggered; division applies
#guard (divisionApplies {bulkSaleDate := ⟨1991, 1, 1⟩, agreementDate := ⟨1991, 1, 1⟩, goodsInCalifornia := true} == Applicability.applies)

-- sale 2000, agreement 1990-12-31, goods in CA (P02 P03): (b) case with goods in state
#guard (divisionApplies {bulkSaleDate := ⟨2000, 6, 30⟩, agreementDate := ⟨1990, 12, 31⟩, goodsInCalifornia := true} == Applicability.applies)

-- (b) case, goods outside, complied (P02 P09): P09 bar does not depend on goods location
#guard (actionBarred {bulkSaleDate := ⟨1991, 1, 1⟩, agreementDate := ⟨1990, 12, 31⟩, goodsInCalifornia := false, complied1990Provisions := true} == true)

-- sale 1990-01-01 (P01): sale before 1991
#guard (divisionApplies {bulkSaleDate := ⟨1990, 1, 1⟩, agreementDate := ⟨1989, 1, 1⟩} == Applicability.decidedElsewhere)

-- (b) case, complied with 1990 law (P02 P09): no action if 1990 provisions complied with
#guard (actionBarred {bulkSaleDate := ⟨1991, 1, 1⟩, agreementDate := ⟨1990, 12, 31⟩, goodsInCalifornia := true, complied1990Provisions := true} == true)

-- (b) case, not complied (P02 P09): no compliance, no bar
#guard (actionBarred {bulkSaleDate := ⟨1991, 1, 1⟩, agreementDate := ⟨1990, 12, 31⟩, goodsInCalifornia := true, complied1990Provisions := false} == false)

-- (b) case, later dates, complied (P02 P09): bar applies in (b) case
#guard (actionBarred {bulkSaleDate := ⟨1992, 5, 10⟩, agreementDate := ⟨1990, 11, 1⟩, complied1990Provisions := true} == true)

-- agreement 1991, complied with 1990 law (P02 P09): P09 is a paragraph of (b), which applies only to pre-1991 agreements
#guard (actionBarred {bulkSaleDate := ⟨1991, 6, 1⟩, agreementDate := ⟨1991, 2, 1⟩, complied1990Provisions := true} == false)

end CaliforniaLaw.COM.S6111
