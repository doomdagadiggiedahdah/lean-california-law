/-!
# Civil Code § 1917.006

Status: **passed**

## The law

Stats. 1990, Ch. 1606, Sec. 1 (SB 2716, 1989-90 session). In force from 1991-01-01.

**P01** For purposes of this chapter:

**P02** (a) “Shared appreciation loan” means, in addition to the meaning defined in Section 1917, a loan that obligates the borrower to pay to the lender contingent deferred interest pursuant to the loan documentation and that is made upon the security of an interest in real property that is an owner-occupied residence in compliance with all of the following conditions:

**P03** (1) The loan is made by, and all contingent deferred interest paid with respect to the loan is used by, a local public entity to
provide financial assistance in the acquisition of housing that is affordable to persons and families of low or moderate income, as defined in Section 50093 of the Health and Safety Code.

**P04** (2) The loan is made or acquired with assets of the local public entity other than the proceeds of a bond meeting the requirements of Section 143 of the United States Internal Revenue Code of 1986.

**P05** (3) The loan documentation assures that the obligation to pay contingent deferred interest is subject to a superior right of the borrower, upon termination of the loan, to receive repayment of money paid by the borrower for purchase of the security property (including downpayment, installment payments of mortgage principal, escrow fees, transfer taxes, recording fees, brokerage commissions and similar costs of acquisition actually paid by the borrower) and money paid by the borrower for capital
improvements to the security property, plus not less than the legal rate of interest on those cash payments.

**P06** (4) The loan documentation assures that the amount of contingent deferred interest shall not exceed that percentage of the appreciation in appraised fair market value of the security property that equals the local public entity’s proportionate share of the total initial equity in the security property.

**P07** The amount of the total initial equity and of the local public entity’s share of the initial equity shall be agreed upon by the borrower and the local public entity at the time of executing the shared appreciation loan and shall include the local public entity’s cash investment, the difference between the price of land provided by the local public entity and the fair market value of the land, the amount of fees waived by the local public entity, and the value of in-kind contributions made by or on behalf of the local public entity.

**P08** Funds
borrowed by the borrower, the repayment of which are secured by the security property, shall not be included in the calculation of total initial equity of the borrower.

**P09** (5) At least 30 days in advance of executing the loan documentation, the borrower receives full disclosure of the terms and conditions of the loan, including the economic consequences to the borrower of the obligation to pay contingent deferred interest.

**P10** (b) “Local public entity” means a city and county, or a housing authority or redevelopment agency of a city and county.

**P11** (c) “Owner-occupied residence” means real property containing one to four residential units at least one of which at the time the loan is made is, or is to be, occupied by the borrower.
-/

/-!
## Choices made where the text is open

- "In addition to the meaning defined in Section 1917" is read as an alternative: a loan meeting Section 1917 qualifies, or a loan meeting every condition here qualifies. Section 1917 is not in the files. A person should confirm it is not instead a cumulative requirement.
- Whether the loan must be "made by" a local public entity in all cases (condition (a)(1)) or only the contingent interest use is tied to it: the model requires a local public entity lender in the second prong.
- "At least 30 days in advance" is read as 30 days or more.
- "One to four residential units" is read as 1 to 4 inclusive.
- Whether the amount of contingent deferred interest or the equity calculation is correct is not computed; the header has single yes/no facts for them (P06-P08).
- "Not less than the legal rate of interest" and "full disclosure" are left to the header facts; a court decides whether they are met.
- The reference to Health and Safety Code 50093 and Internal Revenue Code 143 is taken as already applied in the header facts.
- Whether the initial-equity agreement in P07-P08 is itself a condition of the definition or only a rule for computing the cap in (4).
-/

/-!
## Points a checker marked as unclear or missing

- 'in addition to the meaning defined in Section 1917' is modeled as a separate alternative prong. That is a fair reading.
- The Lender enum puts the P10 classification in the input. A plain city or county, which is not a 'city and county', must be coded as other. The facts cannot check this themselves. The P06 interest cap and the P07/P08 equity computation are booleans, not arithmetic.
-/

namespace CaliforniaLaw.CIV.S1917_006

/-- Kind of lender (P03, P10). -/
inductive Lender where
  /-- A city and county, or a housing authority or redevelopment agency of a city and county (P10). -/
  | localPublicEntity
  /-- Any other lender. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about a loan for Civil Code 1917.006 "shared appreciation loan". -/
structure Case where
  /-- Loan already meets the meaning in Section 1917 (the "in addition to" clause, P02). -/
  meetsSection1917Meaning : Bool := false
  /-- The loan obligates the borrower to pay contingent deferred interest per the loan documents (P02). -/
  obligatesContingentDeferredInterest : Bool := false
  /-- Loan is secured by an interest in real property (P02). -/
  securedByRealProperty : Bool := false
  /-- Who made the loan (P03, P10). -/
  lender : Lender := Lender.other
  /-- All contingent deferred interest is used by the lender to provide financial assistance in acquiring housing affordable to low or moderate income persons as defined in Health and Safety Code 50093 (P03). -/
  interestUsedForAffordableHousing : Bool := false
  /-- Loan made or acquired with assets other than proceeds of a bond meeting Internal Revenue Code section 143 (P04). -/
  notFromSection143BondProceeds : Bool := false
  /-- Loan documents assure the borrower's superior right on termination to get back purchase money and capital improvement money, plus at least the legal rate of interest (P05). -/
  documentsAssureBorrowerSuperiorRepayment : Bool := false
  /-- Loan documents assure contingent deferred interest does not exceed the percent of appraised appreciation equal to the entity's proportionate share of total initial equity (P06). -/
  documentsAssureInterestCap : Bool := false
  /-- Total initial equity and the entity's share were agreed at execution, including cash, land price difference, fees waived and in-kind contributions, and excluding funds borrowed by the borrower and secured by the property (P07, P08). -/
  initialEquityAgreedProperly : Bool := false
  /-- Days before executing the loan documents that the borrower got full disclosure of terms and economic consequences (P09). -/
  disclosureDaysBeforeExecution : Nat := 0
  /-- Number of residential units on the real property (P11). -/
  residentialUnits : Nat := 1
  /-- At the time the loan is made at least one unit is, or is to be, occupied by the borrower (P11). -/
  borrowerOccupiesOrWillOccupy : Bool := false
  deriving DecidableEq, Repr

/-- True if the loan is a "shared appreciation loan" under this section: either it meets the Section 1917 meaning, or it meets the contingent deferred interest, owner-occupied residence (one to four units), local public entity lender, and all five conditions in (a)(1)-(5). -/
-- "'Shared appreciation loan' means, in addition to the meaning defined in Section 1917, a
-- loan that obligates the borrower to pay ... contingent deferred interest ... and that is
-- made upon the security of an interest in real property that is an owner-occupied residence
-- in compliance with all of the following conditions: (1) ... local public entity ... (2) ...
-- (3) ... (4) ... (5) At least 30 days in advance of executing the loan documentation ..."
-- "Owner-occupied residence" means "real property containing one to four residential units at
-- least one of which at the time the loan is made is, or is to be, occupied by the borrower."
-- "Local public entity" means a city and county, or a housing authority or redevelopment
-- agency of a city and county.
-- The Section 1917 prong is alternative ("in addition to"), the second prong needs all parts.
def isSharedAppreciationLoan (c : Case) : Bool :=
  c.meetsSection1917Meaning
  || (c.obligatesContingentDeferredInterest
      && c.securedByRealProperty
      && decide (1 ≤ c.residentialUnits ∧ c.residentialUnits ≤ 4)
      && c.borrowerOccupiesOrWillOccupy
      && decide (c.lender = Lender.localPublicEntity)
      && c.interestUsedForAffordableHousing
      && c.notFromSection143BondProceeds
      && c.documentsAssureBorrowerSuperiorRepayment
      && c.documentsAssureInterestCap
      && c.initialEquityAgreedProperly
      && decide (c.disclosureDaysBeforeExecution ≥ 30))

/-- Helper for tests: a loan meeting every condition. -/
def fullLoan : Case :=
  { obligatesContingentDeferredInterest := true
    securedByRealProperty := true
    lender := Lender.localPublicEntity
    interestUsedForAffordableHousing := true
    notFromSection143BondProceeds := true
    documentsAssureBorrowerSuperiorRepayment := true
    documentsAssureInterestCap := true
    initialEquityAgreedProperly := true
    disclosureDaysBeforeExecution := 30
    residentialUnits := 1
    borrowerOccupiesOrWillOccupy := true }

#guard isSharedAppreciationLoan fullLoan
#guard !isSharedAppreciationLoan ({} : Case)
#guard isSharedAppreciationLoan ({ meetsSection1917Meaning := true } : Case)
#guard !isSharedAppreciationLoan ({ fullLoan with disclosureDaysBeforeExecution := 29 })
#guard isSharedAppreciationLoan ({ fullLoan with disclosureDaysBeforeExecution := 31 })
#guard isSharedAppreciationLoan ({ fullLoan with residentialUnits := 4 })
#guard !isSharedAppreciationLoan ({ fullLoan with residentialUnits := 5 })
#guard !isSharedAppreciationLoan ({ fullLoan with residentialUnits := 0 })
#guard !isSharedAppreciationLoan ({ fullLoan with lender := Lender.other })
#guard !isSharedAppreciationLoan ({ fullLoan with borrowerOccupiesOrWillOccupy := false })
#guard !isSharedAppreciationLoan ({ fullLoan with notFromSection143BondProceeds := false })
#guard !isSharedAppreciationLoan ({ fullLoan with documentsAssureInterestCap := false })
#guard !isSharedAppreciationLoan ({ fullLoan with obligatesContingentDeferredInterest := false })
#guard isSharedAppreciationLoan ({ fullLoan with obligatesContingentDeferredInterest := false, meetsSection1917Meaning := true })

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions, 30 days (P02 P03 P04 P05 P06 P07 P09 P10 P11): every condition met; at least 30 days
#guard (isSharedAppreciationLoan {obligatesContingentDeferredInterest := true, securedByRealProperty := true, lender := Lender.localPublicEntity, interestUsedForAffordableHousing := true, notFromSection143BondProceeds := true, documentsAssureBorrowerSuperiorRepayment := true, documentsAssureInterestCap := true, initialEquityAgreedProperly := true, disclosureDaysBeforeExecution := 30, residentialUnits := 1, borrowerOccupiesOrWillOccupy := true} == true)

-- 29 days disclosure (P09): less than 30 days
#guard (isSharedAppreciationLoan {obligatesContingentDeferredInterest := true, securedByRealProperty := true, lender := Lender.localPublicEntity, interestUsedForAffordableHousing := true, notFromSection143BondProceeds := true, documentsAssureBorrowerSuperiorRepayment := true, documentsAssureInterestCap := true, initialEquityAgreedProperly := true, disclosureDaysBeforeExecution := 29, residentialUnits := 1, borrowerOccupiesOrWillOccupy := true} == false)

-- 31 days disclosure (P09): at least 30 days
#guard (isSharedAppreciationLoan {obligatesContingentDeferredInterest := true, securedByRealProperty := true, lender := Lender.localPublicEntity, interestUsedForAffordableHousing := true, notFromSection143BondProceeds := true, documentsAssureBorrowerSuperiorRepayment := true, documentsAssureInterestCap := true, initialEquityAgreedProperly := true, disclosureDaysBeforeExecution := 31, residentialUnits := 1, borrowerOccupiesOrWillOccupy := true} == true)

-- four units (P11): one to four units
#guard (isSharedAppreciationLoan {obligatesContingentDeferredInterest := true, securedByRealProperty := true, lender := Lender.localPublicEntity, interestUsedForAffordableHousing := true, notFromSection143BondProceeds := true, documentsAssureBorrowerSuperiorRepayment := true, documentsAssureInterestCap := true, initialEquityAgreedProperly := true, disclosureDaysBeforeExecution := 30, residentialUnits := 4, borrowerOccupiesOrWillOccupy := true} == true)

-- three units (P11): one to four units
#guard (isSharedAppreciationLoan {obligatesContingentDeferredInterest := true, securedByRealProperty := true, lender := Lender.localPublicEntity, interestUsedForAffordableHousing := true, notFromSection143BondProceeds := true, documentsAssureBorrowerSuperiorRepayment := true, documentsAssureInterestCap := true, initialEquityAgreedProperly := true, disclosureDaysBeforeExecution := 30, residentialUnits := 3, borrowerOccupiesOrWillOccupy := true} == true)

-- five units (P11): more than four units
#guard (isSharedAppreciationLoan {obligatesContingentDeferredInterest := true, securedByRealProperty := true, lender := Lender.localPublicEntity, interestUsedForAffordableHousing := true, notFromSection143BondProceeds := true, documentsAssureBorrowerSuperiorRepayment := true, documentsAssureInterestCap := true, initialEquityAgreedProperly := true, disclosureDaysBeforeExecution := 30, residentialUnits := 5, borrowerOccupiesOrWillOccupy := true} == false)

-- zero units (P11): fewer than one unit
#guard (isSharedAppreciationLoan {obligatesContingentDeferredInterest := true, securedByRealProperty := true, lender := Lender.localPublicEntity, interestUsedForAffordableHousing := true, notFromSection143BondProceeds := true, documentsAssureBorrowerSuperiorRepayment := true, documentsAssureInterestCap := true, initialEquityAgreedProperly := true, disclosureDaysBeforeExecution := 30, residentialUnits := 0, borrowerOccupiesOrWillOccupy := true} == false)

-- other lender (P03 P10): must be made by local public entity
#guard (isSharedAppreciationLoan {obligatesContingentDeferredInterest := true, securedByRealProperty := true, lender := Lender.other, interestUsedForAffordableHousing := true, notFromSection143BondProceeds := true, documentsAssureBorrowerSuperiorRepayment := true, documentsAssureInterestCap := true, initialEquityAgreedProperly := true, disclosureDaysBeforeExecution := 30, residentialUnits := 1, borrowerOccupiesOrWillOccupy := true} == false)

-- borrower not occupying (P11): not owner-occupied
#guard (isSharedAppreciationLoan {obligatesContingentDeferredInterest := true, securedByRealProperty := true, lender := Lender.localPublicEntity, interestUsedForAffordableHousing := true, notFromSection143BondProceeds := true, documentsAssureBorrowerSuperiorRepayment := true, documentsAssureInterestCap := true, initialEquityAgreedProperly := true, disclosureDaysBeforeExecution := 30, residentialUnits := 1, borrowerOccupiesOrWillOccupy := false} == false)

-- bond proceeds (P04): made with section 143 bond proceeds
#guard (isSharedAppreciationLoan {obligatesContingentDeferredInterest := true, securedByRealProperty := true, lender := Lender.localPublicEntity, interestUsedForAffordableHousing := true, notFromSection143BondProceeds := false, documentsAssureBorrowerSuperiorRepayment := true, documentsAssureInterestCap := true, initialEquityAgreedProperly := true, disclosureDaysBeforeExecution := 30, residentialUnits := 1, borrowerOccupiesOrWillOccupy := true} == false)

-- no interest cap (P06): condition (4) fails
#guard (isSharedAppreciationLoan {obligatesContingentDeferredInterest := true, securedByRealProperty := true, lender := Lender.localPublicEntity, interestUsedForAffordableHousing := true, notFromSection143BondProceeds := true, documentsAssureBorrowerSuperiorRepayment := true, documentsAssureInterestCap := false, initialEquityAgreedProperly := true, disclosureDaysBeforeExecution := 30, residentialUnits := 1, borrowerOccupiesOrWillOccupy := true} == false)

-- no superior repayment right (P05): condition (3) fails
#guard (isSharedAppreciationLoan {obligatesContingentDeferredInterest := true, securedByRealProperty := true, lender := Lender.localPublicEntity, interestUsedForAffordableHousing := true, notFromSection143BondProceeds := true, documentsAssureBorrowerSuperiorRepayment := false, documentsAssureInterestCap := true, initialEquityAgreedProperly := true, disclosureDaysBeforeExecution := 30, residentialUnits := 1, borrowerOccupiesOrWillOccupy := true} == false)

-- interest not used for affordable housing (P03): condition (1) fails
#guard (isSharedAppreciationLoan {obligatesContingentDeferredInterest := true, securedByRealProperty := true, lender := Lender.localPublicEntity, interestUsedForAffordableHousing := false, notFromSection143BondProceeds := true, documentsAssureBorrowerSuperiorRepayment := true, documentsAssureInterestCap := true, initialEquityAgreedProperly := true, disclosureDaysBeforeExecution := 30, residentialUnits := 1, borrowerOccupiesOrWillOccupy := true} == false)

-- not secured by real property (P02): must be secured by real property
#guard (isSharedAppreciationLoan {obligatesContingentDeferredInterest := true, securedByRealProperty := false, lender := Lender.localPublicEntity, interestUsedForAffordableHousing := true, notFromSection143BondProceeds := true, documentsAssureBorrowerSuperiorRepayment := true, documentsAssureInterestCap := true, initialEquityAgreedProperly := true, disclosureDaysBeforeExecution := 30, residentialUnits := 1, borrowerOccupiesOrWillOccupy := true} == false)

-- no contingent deferred interest (P02): must obligate contingent deferred interest
#guard (isSharedAppreciationLoan {obligatesContingentDeferredInterest := false, securedByRealProperty := true, lender := Lender.localPublicEntity, interestUsedForAffordableHousing := true, notFromSection143BondProceeds := true, documentsAssureBorrowerSuperiorRepayment := true, documentsAssureInterestCap := true, initialEquityAgreedProperly := true, disclosureDaysBeforeExecution := 30, residentialUnits := 1, borrowerOccupiesOrWillOccupy := true} == false)

-- meets section 1917 meaning only (P02): in addition to the meaning in Section 1917
#guard (isSharedAppreciationLoan {meetsSection1917Meaning := true} == true)

-- defaults (P02): nothing met
#guard (isSharedAppreciationLoan {} == false)

end CaliforniaLaw.CIV.S1917_006
