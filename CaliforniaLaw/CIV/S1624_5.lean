/-!
# Civil Code § 1624.5

Status: **passed**

## The law

Stats. 2006, Ch. 254, Sec. 1 (SB 1481, 2005-06 session). In force from 2007-01-01.

**P01** (a) Except in the cases described in subdivision (b), a contract for the sale of personal property is not enforceable by way of action or defense beyond five thousand dollars ($5,000) in amount or value of remedy unless there is some record, as defined in subdivision (m) of Section 1633.2, but solely to the extent permitted by applicable law, that indicates that a contract for sale has been made between the parties at a defined or stated price, reasonably identifies the subject matter, and is signed, including by way of electronic
signature, as defined in subdivision (h) of Section 1633.2, but solely to the extent permitted by applicable law, by the party against whom enforcement is sought or by his or her authorized agent.

**P02** (b) Subdivision (a) does not apply to contracts governed by the Commercial Code, including contracts for the sale of goods (Section 2201 of the Commercial Code), contracts for the sale of securities (Section 8113 of the Commercial Code), and security agreements (Sections 9201 and 9203 of the Commercial Code).

**P03** (c) Subdivision (a) does not apply to a qualified financial contract as that term is defined in paragraph (2) of subdivision (b) of Section 1624 if either of the following exists:

**P04** (1) There is, as provided in paragraph (3) of subdivision (b) of Section 1624, sufficient evidence to indicate that a contract has been
made.

**P05** (2) The parties thereto, by means of a prior or subsequent written contract, have agreed to be bound by the terms of the qualified financial contract from the time they reach agreement (by telephone, by exchange of electronic messages, or otherwise) on those terms.
-/

/-!
## Choices made where the text is open

- "beyond five thousand dollars": read as strictly more than 500000 cents; exactly $5,000 is not beyond.
- "but solely to the extent permitted by applicable law" (twice, for "record" and electronic signature): not modelled; the record facts are taken as given.
- Amount "or" value of remedy: taken as one number, remedyCents.
- The text says (a) is unenforceable "beyond $5,000"; the rule returns only whether the contract is unenforceable beyond that point, not the enforceable portion.
- Whether "a record" must contain all three items (price, subject, signature) or only the signature: read as all, joined by "and".
-/

/-!
## Points a checker marked as unclear or missing

- 'beyond five thousand dollars' read as remedy > 500000 cents, so exactly $5,000 stays enforceable. This is a fair reading.
- the 'solely to the extent permitted by applicable law' qualifiers on records and electronic signatures are not modelled.
-/

namespace CaliforniaLaw.CIV.S1624_5

/-- Facts about one contract for sale of personal property (Civil Code 1624.5). -/
structure Case where
  /-- The contract is for the sale of personal property (P01). -/
  saleOfPersonalProperty : Bool := true
  /-- Amount or value of the remedy sought, in cents (P01). -/
  remedyCents : Nat := 0
  /-- A record exists (as defined in Section 1633.2(m)) indicating a contract for sale was made (P01). -/
  recordExists : Bool := false
  /-- The record shows a defined or stated price (P01). -/
  recordStatesPrice : Bool := false
  /-- The record reasonably identifies the subject matter (P01). -/
  recordIdentifiesSubject : Bool := false
  /-- The record is signed, including by electronic signature, by the party against whom enforcement is sought or its authorized agent (P01). -/
  recordSignedByPartyOrAgent : Bool := false
  /-- The contract is governed by the Commercial Code (including goods sales, securities sales, security agreements) (P02). -/
  governedByCommercialCode : Bool := false
  /-- The contract is a qualified financial contract under Section 1624(b)(2) (P03). -/
  isQualifiedFinancialContract : Bool := false
  /-- There is sufficient evidence under Section 1624(b)(3) that the contract was made (P04). -/
  sufficientEvidenceUnder1624b3 : Bool := false
  /-- By a prior or subsequent written contract the parties agreed to be bound from when they reached agreement (P05). -/
  writtenAgreementToBeBound : Bool := false
  deriving DecidableEq, Repr

/-- Whether the contract is NOT enforceable by action or defense beyond $5,000 in amount or value of remedy under this section (true means unenforceable beyond that) (P01-P05). Does NOT cover enforceability under other law. -/
-- P01: "a contract for the sale of personal property is not enforceable ... beyond five thousand dollars ($5,000) in amount or value of remedy unless there is some record ... that indicates that a contract for sale has been made ... at a defined or stated price, reasonably identifies the subject matter, and is signed ... by the party against whom enforcement is sought or by his or her authorized agent."
-- P02: "Subdivision (a) does not apply to contracts governed by the Commercial Code"
-- P03: "(a) does not apply to a qualified financial contract ... if either of the following exists: (1) sufficient evidence ... (2) the parties ... have agreed to be bound"
-- Reading: all four record requirements must hold together; $5,000 exactly (500000 cents) is not beyond the limit.
def unenforceableBeyondLimit (c : Case) : Bool :=
  let qfcRelieved : Bool :=
    c.isQualifiedFinancialContract
    && (c.sufficientEvidenceUnder1624b3 || c.writtenAgreementToBeBound)
  let recordOk : Bool :=
    c.recordExists && c.recordStatesPrice && c.recordIdentifiesSubject && c.recordSignedByPartyOrAgent
  c.saleOfPersonalProperty
  && !c.governedByCommercialCode
  && !qfcRelieved
  && decide (c.remedyCents > 500000)
  && !recordOk

#guard unenforceableBeyondLimit { remedyCents := 500001 } == true
#guard unenforceableBeyondLimit { remedyCents := 500000 } == false
#guard unenforceableBeyondLimit { remedyCents := 499999 } == false
#guard unenforceableBeyondLimit {} == false
#guard unenforceableBeyondLimit { remedyCents := 600000, recordExists := true, recordStatesPrice := true, recordIdentifiesSubject := true, recordSignedByPartyOrAgent := true } == false
#guard unenforceableBeyondLimit { remedyCents := 600000, recordExists := true, recordStatesPrice := false, recordIdentifiesSubject := true, recordSignedByPartyOrAgent := true } == true
#guard unenforceableBeyondLimit { remedyCents := 600000, recordExists := true, recordStatesPrice := true, recordIdentifiesSubject := true, recordSignedByPartyOrAgent := false } == true
#guard unenforceableBeyondLimit { remedyCents := 600000, governedByCommercialCode := true } == false
#guard unenforceableBeyondLimit { remedyCents := 600000, saleOfPersonalProperty := false } == false
#guard unenforceableBeyondLimit { remedyCents := 600000, isQualifiedFinancialContract := true, sufficientEvidenceUnder1624b3 := true } == false
#guard unenforceableBeyondLimit { remedyCents := 600000, isQualifiedFinancialContract := true, writtenAgreementToBeBound := true } == false
#guard unenforceableBeyondLimit { remedyCents := 600000, isQualifiedFinancialContract := true } == true
#guard unenforceableBeyondLimit { remedyCents := 600000, sufficientEvidenceUnder1624b3 := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no record, remedy $6,000 (P01): over $5,000 with no record
#guard (unenforceableBeyondLimit {remedyCents := 600000} == true)

-- complete signed record, remedy $6,000 (P01): record meets all requirements
#guard (unenforceableBeyondLimit {remedyCents := 600000, recordExists := true, recordStatesPrice := true, recordIdentifiesSubject := true, recordSignedByPartyOrAgent := true} == false)

-- record without price (P01): record must state a defined price
#guard (unenforceableBeyondLimit {remedyCents := 600000, recordExists := true, recordIdentifiesSubject := true, recordSignedByPartyOrAgent := true} == true)

-- record without subject matter (P01): record must identify the subject matter
#guard (unenforceableBeyondLimit {remedyCents := 600000, recordExists := true, recordStatesPrice := true, recordSignedByPartyOrAgent := true} == true)

-- unsigned record (P01): record must be signed by party or agent
#guard (unenforceableBeyondLimit {remedyCents := 600000, recordExists := true, recordStatesPrice := true, recordIdentifiesSubject := true} == true)

-- remedy exactly $5,000, no record (P01): limit applies only beyond $5,000
#guard (unenforceableBeyondLimit {remedyCents := 500000} == false)

-- remedy $5,000.01, no record (P01): beyond $5,000
#guard (unenforceableBeyondLimit {remedyCents := 500001} == true)

-- remedy $4,999.99, no record (P01): under $5,000
#guard (unenforceableBeyondLimit {remedyCents := 499999} == false)

-- governed by Commercial Code (P02): subdivision (a) does not apply
#guard (unenforceableBeyondLimit {remedyCents := 600000, governedByCommercialCode := true} == false)

-- QFC with sufficient evidence (P03 P04): (c)(1)
#guard (unenforceableBeyondLimit {remedyCents := 600000, isQualifiedFinancialContract := true, sufficientEvidenceUnder1624b3 := true} == false)

-- QFC with written agreement to be bound (P03 P05): (c)(2)
#guard (unenforceableBeyondLimit {remedyCents := 600000, isQualifiedFinancialContract := true, writtenAgreementToBeBound := true} == false)

-- QFC without evidence or agreement (P03): neither (c)(1) nor (c)(2)
#guard (unenforceableBeyondLimit {remedyCents := 600000, isQualifiedFinancialContract := true} == true)

-- sufficient evidence but not a QFC (P03): (c) is only for qualified financial contracts
#guard (unenforceableBeyondLimit {remedyCents := 600000, sufficientEvidenceUnder1624b3 := true, writtenAgreementToBeBound := true} == true)

-- not a sale of personal property (P01): (a) applies only to sales of personal property
#guard (unenforceableBeyondLimit {saleOfPersonalProperty := false, remedyCents := 600000} == false)

-- record flags without a record (P01): there is no record
#guard (unenforceableBeyondLimit {remedyCents := 600000, recordStatesPrice := true, recordIdentifiesSubject := true, recordSignedByPartyOrAgent := true} == true)

-- Commercial Code at $5,000.01 (P02): exception applies at any amount
#guard (unenforceableBeyondLimit {remedyCents := 500001, governedByCommercialCode := true} == false)

-- complete record at $5,000.01 (P01): record meets requirements
#guard (unenforceableBeyondLimit {remedyCents := 500001, recordExists := true, recordStatesPrice := true, recordIdentifiesSubject := true, recordSignedByPartyOrAgent := true} == false)

end CaliforniaLaw.CIV.S1624_5
