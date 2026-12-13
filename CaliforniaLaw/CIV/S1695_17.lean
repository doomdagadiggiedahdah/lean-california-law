/-!
# Civil Code § 1695.17

Status: **passed**

## The law

Stats. 1990, Ch. 1537, Sec. 3 (SB 2641, 1989-90 session). In force from 1991-01-01.

**P01** (a) Any representative, as defined in subdivision (b) of Section 1695.15, deemed to be the agent or employee, or both the agent and the employee of the equity purchaser shall be required to provide both of the following:

**P02** (1) Written proof to the equity seller that the representative has a valid current California Real Estate Sales License and that the representative is bonded by an admitted surety insurer in an amount equal to twice the fair market value of the real property which is the subject of the contract.

**P03** (2) A statement in writing, under penalty of perjury, that the representative has a valid current California Real Estate Sales License, is bonded by an admitted surety insurer in an amount equal to at least twice the value of the real property which is the subject of the contract and has complied with paragraph (1).

**P04** The written statement required by this paragraph shall be provided to all parties to the contract prior to the transfer of any interest in the real property which is the subject of the contract.

**P05** (b) The failure to comply with subdivision (a) shall at the option of the equity seller render the equity purchase contract void and the equity purchaser shall be liable to the equity seller for all damages proximately caused by the failure to comply.
-/

/-!
## Choices made where the text is open

- P02 vs P03: P02 says the bond must be "equal to twice" the fair market value; P03 says "at least twice the value". I used at least twice for both. A person should confirm.
- P02 vs P03: "fair market value" (P02) vs "value" (P03) of the property may differ; I used one figure (propertyValueCents).
- P04: The "prior to transfer" and "all parties" requirement is stated only for the P03 statement. Whether the P02 written proof must also go to all parties before transfer is unclear; I required it only to the equity seller, with no timing.
- P05: The damages the equity purchaser owes are not modelled (header says so). The seller's option to void is modelled only as "may void".
- P01: "deemed to be the agent or employee" - who decides this is left to a court; it is a given fact.
- Bond greater than twice the property value: P02 says "an amount equal to twice" while P03 says "at least twice"; whether a larger bond complies with paragraph (1) is not settled by the words.
- Sworn statement given late (after transfer) but otherwise complete, and whether "all parties" delivery is distinct from the statement being given at all.
-/

/-!
## Points a checker marked as unclear or missing

- P02 requires a bond 'equal to twice' the fair market value, while P03 says 'at least twice' the value. The code accepts any bond of at least twice the value for both, which is a fair reconciliation.
- P05's damages liability (all damages proximately caused) is not modelled; only the seller's option to void is.
-/

namespace CaliforniaLaw.CIV.S1695_17

/-- A representative of an equity purchaser and the contract (P01-P05). Amounts in cents. -/
structure Case where
  /-- The person is a representative (per Sec. 1695.15(b)) deemed an agent and/or employee of the equity purchaser (P01). -/
  isDeemedAgentOrEmployee : Bool := false
  /-- The representative has a valid current California Real Estate Sales License (P02, P03). -/
  hasValidCurrentLicense : Bool := false
  /-- The representative is bonded by an admitted surety insurer (P02, P03). -/
  bondedByAdmittedSurety : Bool := false
  /-- Bond amount in cents (P02, P03). -/
  bondAmountCents : Nat := 0
  /-- Fair market value of the real property subject to the contract, in cents (P02, P03). -/
  propertyValueCents : Nat := 0
  /-- Written proof of the license and bond was given to the equity seller (P02). -/
  writtenProofGivenToSeller : Bool := false
  /-- A written statement under penalty of perjury (license, bond of at least twice value, compliance with paragraph (1)) was given (P03). -/
  swornStatementGiven : Bool := false
  /-- That statement was given to all parties to the contract before any interest in the property was transferred (P04). -/
  statementGivenToAllPartiesBeforeTransfer : Bool := false
  deriving DecidableEq, Repr

-- Helper: (a) is complied with when all of the following hold.
-- P02: "(1) Written proof to the equity seller that the representative has a valid current
-- California Real Estate Sales License and that the representative is bonded by an admitted
-- surety insurer in an amount equal to twice the fair market value of the real property".
-- P03: "(2) A statement in writing, under penalty of perjury, that the representative has a valid
-- current California Real Estate Sales License, is bonded ... in an amount equal to at least
-- twice the value of the real property ... and has complied with paragraph (1)."
-- P04: "The written statement ... shall be provided to all parties to the contract prior to the
-- transfer of any interest in the real property".
-- "Equal to twice" (P02) vs "at least twice" (P03): I use "at least twice" for both.
def subdivACompliant (c : Case) : Bool :=
  c.hasValidCurrentLicense && c.bondedByAdmittedSurety
    && decide (c.bondAmountCents ≥ 2 * c.propertyValueCents)
    && c.writtenProofGivenToSeller && c.swornStatementGiven
    && c.statementGivenToAllPartiesBeforeTransfer

/-- True if the equity seller has the option to void the equity purchase contract under P05 because subdivision (a) was not complied with: the representative is deemed agent/employee and any of the following fails: valid license, admitted-surety bond of at least twice the property value, written proof to seller, sworn statement given to all parties before transfer. Does NOT say whether the seller exercises the option, nor the amount of damages. -/
-- P01: "Any representative ... deemed to be the agent or employee, or both ... of the equity
-- purchaser shall be required to provide both of the following:"
-- P05: "(b) The failure to comply with subdivision (a) shall at the option of the equity seller
-- render the equity purchase contract void and the equity purchaser shall be liable to the
-- equity seller for all damages proximately caused by the failure to comply."
def sellerMayVoid (c : Case) : Bool :=
  c.isDeemedAgentOrEmployee && !subdivACompliant c

#guard sellerMayVoid {} = false
#guard sellerMayVoid { isDeemedAgentOrEmployee := true } = true
#guard sellerMayVoid { isDeemedAgentOrEmployee := true, hasValidCurrentLicense := true, bondedByAdmittedSurety := true, bondAmountCents := 200, propertyValueCents := 100, writtenProofGivenToSeller := true, swornStatementGiven := true, statementGivenToAllPartiesBeforeTransfer := true } = false
#guard sellerMayVoid { isDeemedAgentOrEmployee := true, hasValidCurrentLicense := true, bondedByAdmittedSurety := true, bondAmountCents := 199, propertyValueCents := 100, writtenProofGivenToSeller := true, swornStatementGiven := true, statementGivenToAllPartiesBeforeTransfer := true } = true
#guard sellerMayVoid { isDeemedAgentOrEmployee := true, hasValidCurrentLicense := true, bondedByAdmittedSurety := true, bondAmountCents := 201, propertyValueCents := 100, writtenProofGivenToSeller := true, swornStatementGiven := true, statementGivenToAllPartiesBeforeTransfer := true } = false
#guard sellerMayVoid { isDeemedAgentOrEmployee := true, hasValidCurrentLicense := false, bondedByAdmittedSurety := true, bondAmountCents := 200, propertyValueCents := 100, writtenProofGivenToSeller := true, swornStatementGiven := true, statementGivenToAllPartiesBeforeTransfer := true } = true
#guard sellerMayVoid { isDeemedAgentOrEmployee := true, hasValidCurrentLicense := true, bondedByAdmittedSurety := false, bondAmountCents := 200, propertyValueCents := 100, writtenProofGivenToSeller := true, swornStatementGiven := true, statementGivenToAllPartiesBeforeTransfer := true } = true
#guard sellerMayVoid { isDeemedAgentOrEmployee := true, hasValidCurrentLicense := true, bondedByAdmittedSurety := true, bondAmountCents := 200, propertyValueCents := 100, writtenProofGivenToSeller := false, swornStatementGiven := true, statementGivenToAllPartiesBeforeTransfer := true } = true
#guard sellerMayVoid { isDeemedAgentOrEmployee := true, hasValidCurrentLicense := true, bondedByAdmittedSurety := true, bondAmountCents := 200, propertyValueCents := 100, writtenProofGivenToSeller := true, swornStatementGiven := false, statementGivenToAllPartiesBeforeTransfer := true } = true
#guard sellerMayVoid { isDeemedAgentOrEmployee := true, hasValidCurrentLicense := true, bondedByAdmittedSurety := true, bondAmountCents := 200, propertyValueCents := 100, writtenProofGivenToSeller := true, swornStatementGiven := true, statementGivenToAllPartiesBeforeTransfer := false } = true
#guard sellerMayVoid { isDeemedAgentOrEmployee := false, hasValidCurrentLicense := false } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- full compliance, bond exactly twice (P01 P02 P03 P04): all requirements met
#guard (sellerMayVoid {isDeemedAgentOrEmployee := true, hasValidCurrentLicense := true, bondedByAdmittedSurety := true, bondAmountCents := 20000000, propertyValueCents := 10000000, writtenProofGivenToSeller := true, swornStatementGiven := true, statementGivenToAllPartiesBeforeTransfer := true} == false)

-- not deemed agent (P01): duty only on deemed agent/employee
#guard (sellerMayVoid {} == false)

-- deemed agent, nothing done (P01 P05): failure to comply
#guard (sellerMayVoid {isDeemedAgentOrEmployee := true} == true)

-- no license (P02 P05): license required
#guard (sellerMayVoid {isDeemedAgentOrEmployee := true, hasValidCurrentLicense := false, bondedByAdmittedSurety := true, bondAmountCents := 20000000, propertyValueCents := 10000000, writtenProofGivenToSeller := true, swornStatementGiven := true, statementGivenToAllPartiesBeforeTransfer := true} == true)

-- not bonded by admitted surety (P02 P05): admitted surety bond required
#guard (sellerMayVoid {isDeemedAgentOrEmployee := true, hasValidCurrentLicense := true, bondedByAdmittedSurety := false, bondAmountCents := 20000000, propertyValueCents := 10000000, writtenProofGivenToSeller := true, swornStatementGiven := true, statementGivenToAllPartiesBeforeTransfer := true} == true)

-- bond one cent under twice (P02 P03 P05): below twice the value
#guard (sellerMayVoid {isDeemedAgentOrEmployee := true, hasValidCurrentLicense := true, bondedByAdmittedSurety := true, bondAmountCents := 19999999, propertyValueCents := 10000000, writtenProofGivenToSeller := true, swornStatementGiven := true, statementGivenToAllPartiesBeforeTransfer := true} == true)

-- bond half of twice (P02 P05): bond equal to value only, not twice
#guard (sellerMayVoid {isDeemedAgentOrEmployee := true, hasValidCurrentLicense := true, bondedByAdmittedSurety := true, bondAmountCents := 10000000, propertyValueCents := 10000000, writtenProofGivenToSeller := true, swornStatementGiven := true, statementGivenToAllPartiesBeforeTransfer := true} == true)

-- no written proof to seller (P02 P05): (1) required
#guard (sellerMayVoid {isDeemedAgentOrEmployee := true, hasValidCurrentLicense := true, bondedByAdmittedSurety := true, bondAmountCents := 20000000, propertyValueCents := 10000000, writtenProofGivenToSeller := false, swornStatementGiven := true, statementGivenToAllPartiesBeforeTransfer := true} == true)

-- no sworn statement (P03 P05): (2) required
#guard (sellerMayVoid {isDeemedAgentOrEmployee := true, hasValidCurrentLicense := true, bondedByAdmittedSurety := true, bondAmountCents := 20000000, propertyValueCents := 10000000, writtenProofGivenToSeller := true, swornStatementGiven := false, statementGivenToAllPartiesBeforeTransfer := false} == true)

-- statement not before transfer (P04 P05): must be given to all parties before transfer
#guard (sellerMayVoid {isDeemedAgentOrEmployee := true, hasValidCurrentLicense := true, bondedByAdmittedSurety := true, bondAmountCents := 20000000, propertyValueCents := 10000000, writtenProofGivenToSeller := true, swornStatementGiven := true, statementGivenToAllPartiesBeforeTransfer := false} == true)

-- not deemed, all failing (P01): not a deemed agent/employee
#guard (sellerMayVoid {isDeemedAgentOrEmployee := false, bondAmountCents := 0, propertyValueCents := 10000000} == false)

-- full compliance, other values (P02 P03 P04): bond exactly 2 x 5000000
#guard (sellerMayVoid {isDeemedAgentOrEmployee := true, hasValidCurrentLicense := true, bondedByAdmittedSurety := true, bondAmountCents := 10000000, propertyValueCents := 5000000, writtenProofGivenToSeller := true, swornStatementGiven := true, statementGivenToAllPartiesBeforeTransfer := true} == false)

end CaliforniaLaw.CIV.S1695_17
