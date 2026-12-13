/-!
# Labor Code § 270

Status: **passed**

## The law

Stats. 1945, Ch. 628. In force from between 1945-01-01 and 1947-01-01 (exact day not in files).

**P01** No person, or agent or officer thereof, engaged in the business of extracting or of extracting and refining or reducing minerals other than petroleum, except persons having a free and unencumbered title to the fee of the property being worked and except mining partnerships in respect to the members of the partnership, shall fail or neglect, before commencing work in any period for which a single payment of wages is made, to have on hand or on deposit with a bank or trust company, in the county where such property is located or if there is no bank or trust company in the county, then in the bank or trust company nearest the property, cash or readily salable securities of a market value sufficient to pay the wages of every person employed on the mining property, or in connection therewith, for such period.

**P02** Any person, or agent or officer thereof, who violates this section is guilty of a misdemeanor.
-/

/-!
## Choices made where the text is open

- "On hand or on deposit": I added cash on hand, securities on hand and proper deposits together to meet the wages. The text could be read as needing one source alone to cover everything. Confirm.
- Partnership exception: "except mining partnerships in respect to the members of the partnership" is read as excluding only the partners' own wages from the amount required, not the whole partnership. Confirm.
- The exception for "free and unencumbered title to the fee" is applied to the person as a whole, as the header gives it as one field.
- The header has no field for whether the deposit is in the right county, beyond properDepositCents; that field is taken as already checked.
- Is the cash-on-hand figure for the whole pay period or only what is on hand at the start of work? I used the figures "before work commenced", as the header does.
- An employee flagged as a partner of the employer when the employer is not a mining partnership: the partnership exception is stated only for mining partnerships, and the facts are inconsistent.
-/

/-!
## Points a checker marked as unclear or missing

- cash on hand, securities on hand and proper deposits are added together to meet the requirement. 'on hand or on deposit' fairly permits combining them.
- whether a deposit is in a proper bank (county, or nearest if none in county) is pre-judged in the input properDepositCents, not computed.
-/

namespace CaliforniaLaw.LAB.S270

/-- One employee on the mining property (LAB 270, P01). -/
structure Employee where
  /-- Wages for the pay period for which a single payment of wages is made, in cents (P01). -/
  periodWagesCents : Nat := 0
  /-- The employee is a member of the mining partnership that is the employer (P01). Partnerships are excepted for their own members. -/
  isPartnerOfEmployer : Bool := false
  deriving DecidableEq, Repr

/-- Facts about an employer and one pay period (LAB 270). -/
structure Case where
  /-- The person (or agent or officer) is engaged in extracting, or extracting and refining or reducing, minerals other than petroleum (P01). -/
  inNonPetroleumMining : Bool := false
  /-- The person has a free and unencumbered title to the fee of the property being worked (P01). -/
  freeUnencumberedFeeTitle : Bool := false
  /-- The employer is a mining partnership (P01). -/
  isMiningPartnership : Bool := false
  /-- Employees on the mining property or in connection with it for the period (P01). -/
  employees : List Employee := []
  /-- Cash on hand, in cents, before work commenced in the period (P01). -/
  cashOnHandCents : Nat := 0
  /-- Market value in cents of readily salable securities on hand before work commenced (P01). -/
  securitiesOnHandCents : Nat := 0
  /-- Cash and market value of readily salable securities, in cents, on deposit before work commenced with a bank or trust company in the county where the property is, or if none in that county, the nearest one to the property (P01). Deposits elsewhere are not counted here. -/
  properDepositCents : Nat := 0
  deriving DecidableEq, Repr

/-- True when the person violated the section by not having enough cash or securities, before work commenced, to pay the wages of every covered employee for the period (P01), and so is guilty of a misdemeanor (P02). False when excepted. It does not cover the penalty. -/
-- "No person ... engaged in the business of extracting ... minerals other than petroleum, except
-- persons having a free and unencumbered title to the fee of the property being worked and except
-- mining partnerships in respect to the members of the partnership, shall fail or neglect, before
-- commencing work in any period for which a single payment of wages is made, to have on hand or on
-- deposit with a bank or trust company ... cash or readily salable securities of a market value
-- sufficient to pay the wages of every person employed ... for such period."
-- The partnership exception removes only the partners' own wages from the amount required.
-- Cash, securities and proper deposits are added together (plainest reading of "or").
def violatesSection (c : Case) : Bool :=
  let covered := c.inNonPetroleumMining && !c.freeUnencumberedFeeTitle
  let required := c.employees.foldl
    (fun acc e => if c.isMiningPartnership && e.isPartnerOfEmployer then acc else acc + e.periodWagesCents) 0
  let available := c.cashOnHandCents + c.securitiesOnHandCents + c.properDepositCents
  covered && decide (available < required)

#guard violatesSection { inNonPetroleumMining := false, employees := [{ periodWagesCents := 100 }] } == false
#guard violatesSection { inNonPetroleumMining := true, freeUnencumberedFeeTitle := true, employees := [{ periodWagesCents := 100 }] } == false
#guard violatesSection { inNonPetroleumMining := true, employees := [{ periodWagesCents := 100 }], cashOnHandCents := 100 } == false
#guard violatesSection { inNonPetroleumMining := true, employees := [{ periodWagesCents := 100 }], cashOnHandCents := 99 } == true
#guard violatesSection { inNonPetroleumMining := true, employees := [{ periodWagesCents := 100 }], properDepositCents := 100 } == false
#guard violatesSection { inNonPetroleumMining := true, employees := [{ periodWagesCents := 100 }], cashOnHandCents := 60, securitiesOnHandCents := 40 } == false
#guard violatesSection { inNonPetroleumMining := true, employees := [{ periodWagesCents := 100 }], cashOnHandCents := 60, securitiesOnHandCents := 39 } == true
#guard violatesSection { inNonPetroleumMining := true, isMiningPartnership := true, employees := [{ periodWagesCents := 100, isPartnerOfEmployer := true }, { periodWagesCents := 50 }], cashOnHandCents := 50 } == false
#guard violatesSection { inNonPetroleumMining := true, isMiningPartnership := true, employees := [{ periodWagesCents := 100, isPartnerOfEmployer := true }, { periodWagesCents := 50 }], cashOnHandCents := 49 } == true
#guard violatesSection { inNonPetroleumMining := true, isMiningPartnership := false, employees := [{ periodWagesCents := 100, isPartnerOfEmployer := true }] } == true
#guard violatesSection { inNonPetroleumMining := true, employees := [] } == false
#guard violatesSection { inNonPetroleumMining := true, employees := [{ periodWagesCents := 70 }, { periodWagesCents := 30 }], cashOnHandCents := 99 } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- cash exactly equals wages (P01 P02): sufficient to pay the wages
#guard (violatesSection {inNonPetroleumMining := true, employees := [{periodWagesCents := 100000}], cashOnHandCents := 100000} == false)

-- cash one cent short (P01 P02): insufficient, misdemeanor
#guard (violatesSection {inNonPetroleumMining := true, employees := [{periodWagesCents := 100000}], cashOnHandCents := 99999} == true)

-- cash one cent over (P01): sufficient
#guard (violatesSection {inNonPetroleumMining := true, employees := [{periodWagesCents := 100000}], cashOnHandCents := 100001} == false)

-- free and unencumbered fee title (P01): excepted owners
#guard (violatesSection {inNonPetroleumMining := true, freeUnencumberedFeeTitle := true, employees := [{periodWagesCents := 100000}]} == false)

-- not non-petroleum mining (P01): section only covers mining of minerals other than petroleum
#guard (violatesSection {inNonPetroleumMining := false, employees := [{periodWagesCents := 100000}]} == false)

-- partnership, all employees partners, no funds (P01): partnership excepted as to its members
#guard (violatesSection {inNonPetroleumMining := true, isMiningPartnership := true, employees := [{periodWagesCents := 100000, isPartnerOfEmployer := true}]} == false)

-- partnership, non-partner covered exactly (P01): only non-member wages 50000 count
#guard (violatesSection {inNonPetroleumMining := true, isMiningPartnership := true, employees := [{periodWagesCents := 100000, isPartnerOfEmployer := true}, {periodWagesCents := 50000}], cashOnHandCents := 50000} == false)

-- partnership, non-partner one cent short (P01 P02): non-member wages 50000 not covered
#guard (violatesSection {inNonPetroleumMining := true, isMiningPartnership := true, employees := [{periodWagesCents := 100000, isPartnerOfEmployer := true}, {periodWagesCents := 50000}], cashOnHandCents := 49999} == true)

-- cash + securities + deposit exactly (P01): 30000 + 30000 + 40000 = 100000, sufficient
#guard (violatesSection {inNonPetroleumMining := true, employees := [{periodWagesCents := 100000}], cashOnHandCents := 30000, securitiesOnHandCents := 30000, properDepositCents := 40000} == false)

-- cash + securities + deposit one short (P01 P02): 99999 < 100000
#guard (violatesSection {inNonPetroleumMining := true, employees := [{periodWagesCents := 100000}], cashOnHandCents := 30000, securitiesOnHandCents := 30000, properDepositCents := 39999} == true)

-- two employees, one short (P01 P02): every person's wages: 100000 needed
#guard (violatesSection {inNonPetroleumMining := true, employees := [{periodWagesCents := 60000}, {periodWagesCents := 40000}], properDepositCents := 99999} == true)

-- two employees, exact deposit (P01): sufficient
#guard (violatesSection {inNonPetroleumMining := true, employees := [{periodWagesCents := 60000}, {periodWagesCents := 40000}], properDepositCents := 100000} == false)

-- no employees, no funds (P01): zero wages, zero needed
#guard (violatesSection {inNonPetroleumMining := true} == false)

-- securities only, sufficient (P01): readily salable securities count
#guard (violatesSection {inNonPetroleumMining := true, employees := [{periodWagesCents := 100000}], securitiesOnHandCents := 100000} == false)

-- free title, partnership, no funds (P01): fee-title exception
#guard (violatesSection {inNonPetroleumMining := true, freeUnencumberedFeeTitle := true, isMiningPartnership := true, employees := [{periodWagesCents := 100000}]} == false)

end CaliforniaLaw.LAB.S270
