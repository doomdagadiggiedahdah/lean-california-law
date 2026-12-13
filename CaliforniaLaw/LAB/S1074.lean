/-!
# Labor Code § 1074

Status: **passed**

## The law

Stats. 2003, Ch. 103, Sec. 1 (SB 158, 2003-04 session). In force from 2004-01-01.

**P01** (a) Upon its own motion or upon the request of any member of the public, an awarding authority may terminate any service contract made pursuant to Section 1072 if both of the following occur:

**P02** (1) The contractor or subcontractor has substantially breached the contract.

**P03** (2) The awarding authority holds a public hearing within 30 days of the receipt of the request or its announcement of its intention to terminate.

**P04** (b) A contractor or subcontractor terminated pursuant to subdivision (a) shall be ineligible to bid on or be awarded a service contract or subcontract with that awarding authority for a period of not less than one year and not more than three years, to be determined by the awarding authority.
-/

/-!
## Choices made where the text is open

- Is day 30 still "within 30 days"? I assumed yes.
- Must the hearing come before the termination, or may it follow it? The header has no timing field; I only checked that a hearing was held within 30 days.
- Is the hearing deadline counted from receipt of the request or from the announcement, whichever is earlier? The header gives one number, so I used it as given.
- Does "terminated pursuant to subdivision (a)" require that all conditions were met? I assumed yes.
- Section 1072 is not in the text; I only use the flag from the header.
-/

/-!
## Points a checker marked as unclear or missing

- day 30 is treated as 'within 30 days'. That is a fair reading.
-/

namespace CaliforniaLaw.LAB.S1074

/-- Facts about one service contract and an awarding authority. -/
structure Case where
  /-- The service contract was made pursuant to Section 1072 (P01). -/
  contractUnderSection1072 : Bool := true
  /-- The contractor or subcontractor has substantially breached the contract (P02). -/
  substantialBreach : Bool := false
  /-- Days between the authority's receipt of the request (or its announcement of intent to terminate) and its public hearing; none if no hearing held (P03). -/
  hearingDaysAfter : Option Nat := none
  /-- The awarding authority actually terminated the contract (P01 says it "may" terminate; it is discretionary). False if it chose to keep the contract (P04). -/
  terminated : Bool := false
  deriving DecidableEq, Repr

-- "(2) The awarding authority holds a public hearing within 30 days of the receipt of the
-- request or its announcement of its intention to terminate."
-- Reading: day 30 is still "within 30 days"; no hearing means not satisfied.
def hearingWithin30 (c : Case) : Bool :=
  match c.hearingDaysAfter with
  | some d => decide (d ≤ 30)
  | none => false

/-- Whether the awarding authority may terminate the contract (P01-P03): contract under Section 1072, substantial breach, and a public hearing within 30 days. Says nothing about whether it did terminate. -/
-- "an awarding authority may terminate any service contract made pursuant to Section 1072
-- if both of the following occur: (1) The contractor or subcontractor has substantially
-- breached the contract. (2) The awarding authority holds a public hearing within 30 days..."
def mayTerminate (c : Case) : Bool :=
  c.contractUnderSection1072 && c.substantialBreach && hearingWithin30 c

/-- Minimum years of ineligibility to bid on or be awarded contracts or subcontracts with that authority (P04). 1 if the contractor was actually terminated pursuant to subdivision (a) (terminated and the conditions of P01-P03 met), else 0. The exact length within the range is set by the authority. -/
-- "(b) A contractor or subcontractor terminated pursuant to subdivision (a) shall be
-- ineligible ... for a period of not less than one year and not more than three years"
def ineligibleMinYears (c : Case) : Nat :=
  if c.terminated && mayTerminate c then 1 else 0

/-- Maximum years of ineligibility (P04). 3 if the contractor was actually terminated pursuant to subdivision (a) (terminated and the conditions of P01-P03 met), else 0. -/
def ineligibleMaxYears (c : Case) : Nat :=
  if c.terminated && mayTerminate c then 3 else 0

def testOk : Case :=
  { substantialBreach := true, hearingDaysAfter := some 10 }

#guard mayTerminate testOk = true
#guard mayTerminate { testOk with hearingDaysAfter := some 30 } = true
#guard mayTerminate { testOk with hearingDaysAfter := some 31 } = false
#guard mayTerminate { testOk with hearingDaysAfter := some 0 } = true
#guard mayTerminate { testOk with hearingDaysAfter := none } = false
#guard mayTerminate { testOk with substantialBreach := false } = false
#guard mayTerminate { testOk with contractUnderSection1072 := false } = false
#guard ineligibleMinYears { testOk with terminated := true } = 1
#guard ineligibleMaxYears { testOk with terminated := true } = 3
#guard ineligibleMinYears testOk = 0
#guard ineligibleMaxYears testOk = 0
#guard ineligibleMinYears { testOk with terminated := true, hearingDaysAfter := some 31 } = 0
#guard ineligibleMaxYears { testOk with terminated := true, substantialBreach := false } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- breach, hearing at day 30 (P01 P02 P03): within 30 days
#guard (mayTerminate {substantialBreach := true, hearingDaysAfter := some 30} == true)

-- breach, hearing at day 29 (P01 P02 P03): within 30 days
#guard (mayTerminate {substantialBreach := true, hearingDaysAfter := some 29} == true)

-- breach, hearing at day 31 (P01 P02 P03): beyond 30 days
#guard (mayTerminate {substantialBreach := true, hearingDaysAfter := some 31} == false)

-- breach, no hearing (P01 P03): hearing required
#guard (mayTerminate {substantialBreach := true, hearingDaysAfter := none} == false)

-- no breach, timely hearing (P01 P02): substantial breach required
#guard (mayTerminate {substantialBreach := false, hearingDaysAfter := some 10} == false)

-- not a 1072 contract (P01): must be made pursuant to Section 1072
#guard (mayTerminate {contractUnderSection1072 := false, substantialBreach := true, hearingDaysAfter := some 10} == false)

-- terminated properly: min 1 (P04): not less than one year
#guard (ineligibleMinYears {substantialBreach := true, hearingDaysAfter := some 30, terminated := true} == 1)

-- terminated properly: max 3 (P04): not more than three years
#guard (ineligibleMaxYears {substantialBreach := true, hearingDaysAfter := some 30, terminated := true} == 3)

-- may terminate but did not: min 0 (P04): not terminated
#guard (ineligibleMinYears {substantialBreach := true, hearingDaysAfter := some 5, terminated := false} == 0)

-- may terminate but did not: max 0 (P04): not terminated
#guard (ineligibleMaxYears {substantialBreach := true, hearingDaysAfter := some 5, terminated := false} == 0)

-- terminated after late hearing: min 0 (P03 P04): not pursuant to (a)
#guard (ineligibleMinYears {substantialBreach := true, hearingDaysAfter := some 31, terminated := true} == 0)

-- terminated after late hearing: max 0 (P03 P04): not pursuant to (a)
#guard (ineligibleMaxYears {substantialBreach := true, hearingDaysAfter := some 31, terminated := true} == 0)

-- terminated without breach (P02 P04): not pursuant to (a)
#guard (ineligibleMaxYears {substantialBreach := false, hearingDaysAfter := some 1, terminated := true} == 0)

-- terminated with no hearing (P03 P04): not pursuant to (a)
#guard (ineligibleMinYears {substantialBreach := true, hearingDaysAfter := none, terminated := true} == 0)

-- hearing day 0 (P03): within 30 days
#guard (mayTerminate {substantialBreach := true, hearingDaysAfter := some 0} == true)

end CaliforniaLaw.LAB.S1074
