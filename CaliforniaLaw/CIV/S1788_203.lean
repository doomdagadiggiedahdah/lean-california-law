/-!
# Civil Code § 1788.203

Status: **passed**

## The law

Stats. 2021, Ch. 559, Sec. 1 (AB 424, 2021-22 session). In force from 2022-07-01.

**P01** (a) All settlement agreements between a private education lender or private education loan collector and a debtor shall be documented in open court or otherwise reduced to writing.

**P02** The private education lender or private education loan collector shall ensure that a copy of the written agreement is provided to the debtor.

**P03** (b) A private education lender or private education loan collector that accepts a payment as payment in full, or as a full and final compromise of a private education loan, shall provide, within 30 calendar days, a final statement that shall clearly and conspicuously show the amount and date paid, the name of the entity paid, the current
account number, the name of the private education lender or private education loan collector, the account number issued by the private education lender or private education loan collector, the name of the owner of the private education loan, and that a zero balance is owing.

**P04** The statement may be provided electronically if the parties agree.
-/

/-!
## Choices made where the text is open

- P03: "within 30 calendar days" is read as counting from acceptance of the payment, with day 30 still on time. The text does not say the start point.
- P03: the header has one flag for all required content; the statement lists "current account number" and "account number issued by" the lender separately, which may be distinct items.
- P02 says "copy of the written agreement": if a settlement is documented only in open court (not reduced to writing), it is unclear whether a copy must still be provided; the header requires it regardless, so this situation is not separately tested.
- P03 does not say when the 30 days start (acceptance vs. receipt of payment); the tests assume statementDays already measures the right interval.
-/

/-!
## Points a checker marked as unclear or missing

- P02 speaks of 'a copy of the written agreement'. settlementDocumentationMet requires copyProvided even when the agreement was documented only in open court. That is a fair reading of P01-P02 together, but the text could also be read to require a copy only when the agreement was reduced to writing.
-/

namespace CaliforniaLaw.CIV.S1788_203

/-- Facts about a settlement or payment in full on a private education loan. -/
structure Case where
  /-- P01: a settlement agreement was made between the lender/collector and the debtor. -/
  settlementMade : Bool := false
  /-- P01: the agreement was documented in open court or otherwise reduced to writing. -/
  documented : Bool := false
  /-- P02: a copy of the written agreement was provided to the debtor. -/
  copyProvided : Bool := false
  /-- P03: the lender/collector accepted a payment as payment in full or as full and final compromise. -/
  acceptedAsFullPayment : Bool := false
  /-- P03: days after acceptance until the final statement was provided; none if not provided. -/
  statementDays : Option Nat := none
  /-- P03: the statement clearly and conspicuously shows amount and date paid, name of entity paid, current account number,
  lender/collector name, its account number, owner of the loan, and zero balance owing. -/
  statementHasAllContent : Bool := false
  /-- P04: the statement was provided electronically. -/
  statementElectronic : Bool := false
  /-- P04: the parties agreed to electronic delivery. -/
  partiesAgreedElectronic : Bool := false
  deriving DecidableEq, Repr

/-- Whether subdivision (a) is satisfied: true if no settlement was made; otherwise it was documented and a copy was provided. -/
-- P01: "All settlement agreements ... shall be documented in open court or otherwise reduced to writing."
-- P02: "shall ensure that a copy of the written agreement is provided to the debtor."
def settlementDocumentationMet (c : Case) : Bool :=
  !c.settlementMade || (c.documented && c.copyProvided)

/-- Whether subdivision (b) is satisfied: true if no full payment was accepted; otherwise the final statement came within 30 calendar days,
has all required content, and if electronic the parties agreed. -/
-- P03: "shall provide, within 30 calendar days, a final statement that shall clearly and conspicuously show ..."
-- P04: "The statement may be provided electronically if the parties agree."
def finalStatementMet (c : Case) : Bool :=
  !c.acceptedAsFullPayment ||
    (match c.statementDays with
     | none => false
     | some d => decide (d ≤ 30)) &&
    c.statementHasAllContent &&
    (!c.statementElectronic || c.partiesAgreedElectronic)

#guard settlementDocumentationMet {} == true
#guard settlementDocumentationMet { settlementMade := true } == false
#guard settlementDocumentationMet { settlementMade := true, documented := true } == false
#guard settlementDocumentationMet { settlementMade := true, documented := true, copyProvided := true } == true
#guard finalStatementMet {} == true
#guard finalStatementMet { acceptedAsFullPayment := true, statementHasAllContent := true } == false
#guard finalStatementMet { acceptedAsFullPayment := true, statementHasAllContent := true, statementDays := some 30 } == true
#guard finalStatementMet { acceptedAsFullPayment := true, statementHasAllContent := true, statementDays := some 31 } == false
#guard finalStatementMet { acceptedAsFullPayment := true, statementHasAllContent := true, statementDays := some 0 } == true
#guard finalStatementMet { acceptedAsFullPayment := true, statementDays := some 5 } == false
#guard finalStatementMet { acceptedAsFullPayment := true, statementHasAllContent := true, statementDays := some 5, statementElectronic := true } == false
#guard finalStatementMet { acceptedAsFullPayment := true, statementHasAllContent := true, statementDays := some 5, statementElectronic := true, partiesAgreedElectronic := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no settlement made (P01 P02): duties in (a) apply only to settlement agreements
#guard (settlementDocumentationMet {} == true)

-- settlement documented and copy provided (P01 P02): both duties met
#guard (settlementDocumentationMet {settlementMade := true, documented := true, copyProvided := true} == true)

-- settlement not documented (P01): must be documented in open court or reduced to writing
#guard (settlementDocumentationMet {settlementMade := true, documented := false, copyProvided := true} == false)

-- settlement documented but no copy (P02): copy must be provided to debtor
#guard (settlementDocumentationMet {settlementMade := true, documented := true, copyProvided := false} == false)

-- settlement neither documented nor copy (P01 P02): neither duty met
#guard (settlementDocumentationMet {settlementMade := true} == false)

-- no full payment accepted (P03): statement duty arises only on acceptance as payment in full
#guard (finalStatementMet {} == true)

-- statement on day 30 (P03): within 30 calendar days includes day 30
#guard (finalStatementMet {acceptedAsFullPayment := true, statementDays := some 30, statementHasAllContent := true} == true)

-- statement on day 29 (P03): under 30 days
#guard (finalStatementMet {acceptedAsFullPayment := true, statementDays := some 29, statementHasAllContent := true} == true)

-- statement on day 31 (P03): beyond 30 calendar days
#guard (finalStatementMet {acceptedAsFullPayment := true, statementDays := some 31, statementHasAllContent := true} == false)

-- statement same day (P03): immediately is within 30 days
#guard (finalStatementMet {acceptedAsFullPayment := true, statementDays := some 0, statementHasAllContent := true} == true)

-- no statement provided (P03): statement required
#guard (finalStatementMet {acceptedAsFullPayment := true, statementDays := none, statementHasAllContent := true} == false)

-- statement missing content (P03): must show all listed items including zero balance
#guard (finalStatementMet {acceptedAsFullPayment := true, statementDays := some 10, statementHasAllContent := false} == false)

-- late and missing content (P03): both failures
#guard (finalStatementMet {acceptedAsFullPayment := true, statementDays := some 31, statementHasAllContent := false} == false)

-- electronic with agreement (P03 P04): electronic allowed if parties agree
#guard (finalStatementMet {acceptedAsFullPayment := true, statementDays := some 30, statementHasAllContent := true, statementElectronic := true, partiesAgreedElectronic := true} == true)

-- electronic without agreement (P03 P04): electronic only if parties agree
#guard (finalStatementMet {acceptedAsFullPayment := true, statementDays := some 5, statementHasAllContent := true, statementElectronic := true, partiesAgreedElectronic := false} == false)

-- paper with agreement unused (P03 P04): agreement permits but does not require electronic
#guard (finalStatementMet {acceptedAsFullPayment := true, statementDays := some 5, statementHasAllContent := true, statementElectronic := false, partiesAgreedElectronic := true} == true)

-- electronic with agreement but day 31 (P03 P04): electronic delivery does not extend the 30 days
#guard (finalStatementMet {acceptedAsFullPayment := true, statementDays := some 31, statementHasAllContent := true, statementElectronic := true, partiesAgreedElectronic := true} == false)

-- settlement fine does not affect (b) (P01 P02 P03): (b) late regardless of (a)
#guard (finalStatementMet {settlementMade := true, documented := true, copyProvided := true, acceptedAsFullPayment := true, statementDays := some 31, statementHasAllContent := true} == false)

-- (a) not affected by statement facts (P01 P02 P03): (a) met independently
#guard (settlementDocumentationMet {settlementMade := true, documented := true, copyProvided := true, acceptedAsFullPayment := true, statementDays := none} == true)

end CaliforniaLaw.CIV.S1788_203
