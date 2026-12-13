/-!
# Labor Code § 1433

Status: **passed**

## The law

Stats. 2017, Ch. 561, Sec. 172 (AB 1516, 2017-18 session). In force from 2018-01-01.

**P01** (a) All registration fees collected pursuant to Section 1427, all civil fines collected pursuant to Section 1432, and any other moneys as are designated by statute or order shall be deposited in the Labor Enforcement and Compliance Fund.

**P02** (b) Moneys deposited in the fund pursuant to Sections 1427 and 1432 shall be used only for the following purposes:

**P03** (1) The reasonable costs of administering the registration of janitorial contractors pursuant to this part by the Division of Labor Standards and Enforcement.

**P04** (2) The costs and obligations associated with the administration and enforcement of this part by the Division of Labor Standards and
Enforcement.

**P05** (c) The annual employer registration renewal fee specified in of Section 1427, and any adjusted application renewal fee, shall be set in amounts that are sufficient to support the direct costs and a reasonable percentage attributable to the indirect costs of the division for administering this part.
-/

/-!
## Choices made where the text is open

- P03: "reasonable costs" is not tested; any registration-administration use is allowed. Whether a cost is reasonable is for a person to decide.
- P02: Money designated by statute or order under "other moneys" is not restricted by P02 (only 1427/1432 money is), as the header states.
-/

/-!
## Points a checker marked as unclear or missing

- P02 'pursuant to Sections 1427 and 1432' is read as money deposited under either section. That is the sensible reading.
-/

namespace CaliforniaLaw.LAB.S1433

/-- Where a sum of money came from (P01, P02). -/
inductive MoneySource where
  /-- Registration fee collected under Section 1427 (P01). -/
  | registrationFee
  /-- Civil fine collected under Section 1432 (P01). -/
  | civilFine
  /-- Any other money, not a 1427 fee or 1432 fine (P01). -/
  | other
  deriving DecidableEq, Repr

/-- A proposed use of money held in the Labor Enforcement and Compliance Fund (P03, P04). -/
inductive FundUse where
  /-- Reasonable costs of the Division of Labor Standards and Enforcement administering registration of janitorial contractors under this part (P03). -/
  | registrationAdminCosts
  /-- Costs and obligations of the Division administering and enforcing this part (P04). -/
  | adminEnforcementCosts
  /-- Any other use (P02). -/
  | anyOtherUse
  deriving DecidableEq, Repr

/-- One sum of money and a proposed use. -/
structure Case where
  /-- Source of the money (P01). -/
  source : MoneySource := MoneySource.other
  /-- True if a statute or an order designates this money for deposit in the fund (P01). Only matters when source is `other`. -/
  designatedByStatuteOrOrder : Bool := false
  /-- True if the money was actually deposited in the fund pursuant to Section 1427 or 1432 (P02). -/
  depositedPursuantTo1427Or1432 : Bool := false
  /-- The proposed use of the money (P02-P04). -/
  use : FundUse := FundUse.anyOtherUse
  deriving DecidableEq, Repr

/-- Whether the money must be deposited in the Labor Enforcement and Compliance Fund (P01). Does NOT cover fee amounts (P05). -/
/- "All registration fees collected pursuant to Section 1427, all civil fines collected pursuant to
Section 1432, and any other moneys as are designated by statute or order shall be deposited in the
Labor Enforcement and Compliance Fund." -/
def mustDeposit (c : Case) : Bool :=
  match c.source with
  | MoneySource.registrationFee => true
  | MoneySource.civilFine => true
  | MoneySource.other => c.designatedByStatuteOrOrder

/-- Whether the proposed use is permitted for this money (P02-P04). Money not deposited under 1427/1432 is not restricted by P02. Does NOT cover how fees are set. -/
/- "Moneys deposited in the fund pursuant to Sections 1427 and 1432 shall be used only for the
following purposes: (1) The reasonable costs of administering the registration of janitorial
contractors ... (2) The costs and obligations associated with the administration and enforcement of
this part". -/
def useAllowed (c : Case) : Bool :=
  if c.depositedPursuantTo1427Or1432 then
    match c.use with
    | FundUse.registrationAdminCosts => true
    | FundUse.adminEnforcementCosts => true
    | FundUse.anyOtherUse => false
  else true

#guard mustDeposit { source := MoneySource.registrationFee } = true
#guard mustDeposit { source := MoneySource.civilFine } = true
#guard mustDeposit { source := MoneySource.other } = false
#guard mustDeposit { source := MoneySource.other, designatedByStatuteOrOrder := true } = true
#guard useAllowed { depositedPursuantTo1427Or1432 := true, use := FundUse.registrationAdminCosts } = true
#guard useAllowed { depositedPursuantTo1427Or1432 := true, use := FundUse.adminEnforcementCosts } = true
#guard useAllowed { depositedPursuantTo1427Or1432 := true, use := FundUse.anyOtherUse } = false
#guard useAllowed { depositedPursuantTo1427Or1432 := false, use := FundUse.anyOtherUse } = true
#guard useAllowed { depositedPursuantTo1427Or1432 := false, use := FundUse.registrationAdminCosts } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- registration fee deposited (P01): 1427 fees go to fund
#guard (mustDeposit {source := MoneySource.registrationFee} == true)

-- civil fine deposited (P01): 1432 fines go to fund
#guard (mustDeposit {source := MoneySource.civilFine} == true)

-- other money designated (P01): designated by statute or order
#guard (mustDeposit {source := MoneySource.other, designatedByStatuteOrOrder := true} == true)

-- other money not designated (P01): not covered by P01
#guard (mustDeposit {source := MoneySource.other, designatedByStatuteOrOrder := false} == false)

-- civil fine, designation flag false (P01): fines deposited regardless of designation
#guard (mustDeposit {source := MoneySource.civilFine, designatedByStatuteOrOrder := false} == true)

-- fee used for registration admin (P02 P03): purpose (1)
#guard (useAllowed {source := MoneySource.registrationFee, depositedPursuantTo1427Or1432 := true, use := FundUse.registrationAdminCosts} == true)

-- fee used for enforcement (P02 P04): purpose (2)
#guard (useAllowed {source := MoneySource.registrationFee, depositedPursuantTo1427Or1432 := true, use := FundUse.adminEnforcementCosts} == true)

-- fee used otherwise (P02): used only for listed purposes
#guard (useAllowed {source := MoneySource.registrationFee, depositedPursuantTo1427Or1432 := true, use := FundUse.anyOtherUse} == false)

-- fine used otherwise (P02): used only for listed purposes
#guard (useAllowed {source := MoneySource.civilFine, depositedPursuantTo1427Or1432 := true, use := FundUse.anyOtherUse} == false)

-- fine used for enforcement (P02 P04): purpose (2)
#guard (useAllowed {source := MoneySource.civilFine, depositedPursuantTo1427Or1432 := true, use := FundUse.adminEnforcementCosts} == true)

-- fine used for registration admin (P02 P03): purpose (1)
#guard (useAllowed {source := MoneySource.civilFine, depositedPursuantTo1427Or1432 := true, use := FundUse.registrationAdminCosts} == true)

-- other money, other use (P02): P02 restricts only 1427/1432 money
#guard (useAllowed {source := MoneySource.other, designatedByStatuteOrOrder := true, depositedPursuantTo1427Or1432 := false, use := FundUse.anyOtherUse} == true)

end CaliforniaLaw.LAB.S1433
