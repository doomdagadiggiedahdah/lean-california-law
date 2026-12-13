/-!
# Civil Code § 1747.03

Status: **passed**

## The law

Stats. 1982, Ch. 646, Sec. 2. In force from between 1982-01-01 and 1984-01-01 (exact day not in files).

**P01** (a) Any rights or responsibilities created by this title that are based on the use of a credit card shall have no effect with respect to:

**P02** (1) Those transactions that constitute an electronic fund transfer as defined by Regulation E of the Federal Reserve Board (12 CFR, Part 205).

**P03** (2) Those transactions involving the use of any key or a card key used at an automated dispensing outlet to obtain or purchase petroleum products, as defined in subdivision (c) of Section 13401 of the Business and Professions
Code, which will be used primarily for business rather than personal or family purposes.

**P04** (b) Notwithstanding subdivision (a), a person, company, or corporation that has been issued a key or card key described in paragraph (2) of subdivision (a) shall not be liable for losses due to the loss or theft of the key or card key incurred after receipt by the issuer of the key or card key of written or oral notification of the loss or theft.
-/

/-!
## Choices made where the text is open

- Header fact possibly missing: whether the transaction uses a credit card at all. titleApplies treats every transaction not excluded as one the title applies to.
- Section (a) refers to rights "based on the use of a credit card"; whether a key or card key is a "credit card" for the title is not decided here.
- Notice and loss timing are two separate header facts; keyHolderNotLiable requires both to be true.
-/

/-!
## Points a checker marked as unclear or missing

- P04 gives protection only for losses after the issuer receives notice. For losses before notice, or with no notice, keyHolderNotLiable returns false. That means 'no protection under (b)', not a finding of liability, which is a fair reading because the section says nothing about who bears pre-notice losses.
- P03 asks whether the key 'will be used primarily for business'. The code reads this through primarilyBusinessUse, which looks at how the petroleum products are used. Either way the result is the same: business use takes the transaction out of the title.
-/

namespace CaliforniaLaw.CIV.S1747_03

/-- Facts about one transaction using a credit card or key. -/
structure Case where
  /-- The transaction is an electronic fund transfer as defined by Regulation E (12 CFR Part 205) (P02). -/
  isElectronicFundTransfer : Bool := false
  /-- The transaction used a key or card key at an automated dispensing outlet to obtain or buy petroleum products as defined in B&P Code 13401(c) (P03). -/
  isPetroleumKeyAtAutomatedOutlet : Bool := false
  /-- The petroleum products will be used primarily for business rather than personal or family purposes (P03). -/
  primarilyBusinessUse : Bool := false
  /-- The issuer received written or oral notification of the loss or theft of the key or card key (P04). -/
  issuerReceivedNotice : Bool := false
  /-- The loss in question was incurred after the issuer received that notice (P04). -/
  lossAfterNotice : Bool := false
  deriving DecidableEq, Repr

/-- Whether the rights and responsibilities in this title based on credit card use apply to the transaction (false if it is an EFT or a business petroleum key transaction; P01-P03). Does NOT cover other law. -/
-- P01: "Any rights or responsibilities created by this title that are based on the use of a credit
-- card shall have no effect with respect to:" (1) electronic fund transfers under Regulation E;
-- (2) "transactions involving the use of any key or a card key used at an automated dispensing
-- outlet to obtain or purchase petroleum products ... which will be used primarily for business".
def titleApplies (c : Case) : Bool :=
  !c.isElectronicFundTransfer && !(c.isPetroleumKeyAtAutomatedOutlet && c.primarilyBusinessUse)

/-- Whether the holder of a business petroleum key or card key described in (a)(2) is protected from liability for a loss incurred after the issuer received notice of loss or theft (P04). False if not such a key. -/
-- P04: "Notwithstanding subdivision (a), a person ... that has been issued a key or card key
-- described in paragraph (2) of subdivision (a) shall not be liable for losses due to the loss or
-- theft of the key or card key incurred after receipt by the issuer ... of written or oral
-- notification of the loss or theft."
def keyHolderNotLiable (c : Case) : Bool :=
  c.isPetroleumKeyAtAutomatedOutlet && c.primarilyBusinessUse && c.issuerReceivedNotice &&
    c.lossAfterNotice

#guard (titleApplies {}) == true
#guard (titleApplies { isElectronicFundTransfer := true }) == false
#guard (titleApplies { isPetroleumKeyAtAutomatedOutlet := true, primarilyBusinessUse := true }) == false
#guard (titleApplies { isPetroleumKeyAtAutomatedOutlet := true, primarilyBusinessUse := false }) == true
#guard (titleApplies { isPetroleumKeyAtAutomatedOutlet := false, primarilyBusinessUse := true }) == true
#guard (keyHolderNotLiable { isPetroleumKeyAtAutomatedOutlet := true, primarilyBusinessUse := true, issuerReceivedNotice := true, lossAfterNotice := true }) == true
#guard (keyHolderNotLiable { isPetroleumKeyAtAutomatedOutlet := true, primarilyBusinessUse := true, issuerReceivedNotice := true, lossAfterNotice := false }) == false
#guard (keyHolderNotLiable { isPetroleumKeyAtAutomatedOutlet := true, primarilyBusinessUse := true, issuerReceivedNotice := false, lossAfterNotice := true }) == false
#guard (keyHolderNotLiable { isPetroleumKeyAtAutomatedOutlet := true, primarilyBusinessUse := false, issuerReceivedNotice := true, lossAfterNotice := true }) == false
#guard (keyHolderNotLiable { isPetroleumKeyAtAutomatedOutlet := false, primarilyBusinessUse := true, issuerReceivedNotice := true, lossAfterNotice := true }) == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- ordinary credit card transaction (P01): no exclusion
#guard (titleApplies {} == true)

-- electronic fund transfer (P01 P02): EFT excluded
#guard (titleApplies {isElectronicFundTransfer := true} == false)

-- business petroleum key (P01 P03): business-use petroleum key excluded
#guard (titleApplies {isPetroleumKeyAtAutomatedOutlet := true, primarilyBusinessUse := true} == false)

-- personal petroleum key (P03): exclusion only for primarily business use
#guard (titleApplies {isPetroleumKeyAtAutomatedOutlet := true, primarilyBusinessUse := false} == true)

-- business use, not petroleum key (P03): not a petroleum key transaction
#guard (titleApplies {isPetroleumKeyAtAutomatedOutlet := false, primarilyBusinessUse := true} == true)

-- EFT and personal petroleum (P02 P03): EFT exclusion still applies
#guard (titleApplies {isElectronicFundTransfer := true, isPetroleumKeyAtAutomatedOutlet := true, primarilyBusinessUse := false} == false)

-- key holder: loss after notice (P04): not liable for losses after notice
#guard (keyHolderNotLiable {isPetroleumKeyAtAutomatedOutlet := true, primarilyBusinessUse := true, issuerReceivedNotice := true, lossAfterNotice := true} == true)

-- key holder: no notice (P04): protection only after notice
#guard (keyHolderNotLiable {isPetroleumKeyAtAutomatedOutlet := true, primarilyBusinessUse := true, issuerReceivedNotice := false, lossAfterNotice := false} == false)

-- key holder: loss before notice (P04): loss incurred before notice
#guard (keyHolderNotLiable {isPetroleumKeyAtAutomatedOutlet := true, primarilyBusinessUse := true, issuerReceivedNotice := true, lossAfterNotice := false} == false)

-- personal-use key holder (P03 P04): (b) covers only keys described in (a)(2)
#guard (keyHolderNotLiable {isPetroleumKeyAtAutomatedOutlet := true, primarilyBusinessUse := false, issuerReceivedNotice := true, lossAfterNotice := true} == false)

-- not a petroleum key (P04): not a key described in (a)(2)
#guard (keyHolderNotLiable {isPetroleumKeyAtAutomatedOutlet := false, primarilyBusinessUse := true, issuerReceivedNotice := true, lossAfterNotice := true} == false)

-- excluded from title yet protected (P01 P03 P04): (b) applies notwithstanding (a)
#guard (titleApplies {isPetroleumKeyAtAutomatedOutlet := true, primarilyBusinessUse := true, issuerReceivedNotice := true, lossAfterNotice := true} == false && keyHolderNotLiable {isPetroleumKeyAtAutomatedOutlet := true, primarilyBusinessUse := true, issuerReceivedNotice := true, lossAfterNotice := true} == true)

end CaliforniaLaw.CIV.S1747_03
