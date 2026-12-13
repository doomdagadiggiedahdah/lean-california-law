/-!
# Civil Code § 1646.5

Status: **passed**

## The law

Stats. 2006, Ch. 254, Sec. 1.5 (SB 1481, 2005-06 session). In force from 2007-01-01.

**P01** Notwithstanding Section 1646, the parties to any contract, agreement, or undertaking, contingent or otherwise, relating to a transaction involving in the aggregate not less than two hundred fifty thousand dollars ($250,000), including a transaction otherwise covered by subdivision (a) of Section 1301 of the Commercial Code, may agree that the law of this state shall govern their rights and duties in whole or in part, whether or not the contract, agreement, or undertaking or transaction bears a reasonable relation to this state.

**P02** This section does not apply to
any contract, agreement, or undertaking (a) for labor or personal services, (b) relating to any transaction primarily for personal, family, or household purposes, or (c) to the extent provided to the contrary in subdivision (c) of Section 1301 of the Commercial Code.

**P03** This section applies to contracts, agreements, and undertakings entered into before, on, or after its effective date; it shall be fully retroactive.

**P04** Contracts, agreements, and undertakings selecting California law entered into before the effective date of this section shall be valid, enforceable, and effective as if this section had been in effect on the date they were entered into; and actions and proceedings commencing in a court of this state before the effective date of this section may be maintained as if this section were in effect on the date they were commenced.
-/

/-!
## Choices made where the text is open

- "(c) to the extent provided to the contrary in subdivision (c) of Section 1301": "to the extent" could mean a partial carve-out; the header gives one yes/no, so a "yes" removes the whole agreement.
- "In the aggregate" ($250,000 or more) is taken as the single header total; how related transactions are added up is not modelled.
- The section's carve-outs (a) and (b) are read as applying to the whole contract, even where only part concerns labor or personal use.
- "In whole or in part": any agreement for California law, partial or full, counts.
-/

/-!
## Points a checker marked as unclear or missing

- P01 — '$250,000 or more' is modelled as >= 25,000,000 cents (inclusive), which matches 'not less than'.
- P03/P04 — no date test, which matches full retroactivity.
- P02(c) — the exclusion applies only 'to the extent provided to the contrary' in Com. Code 1301(c). That may be a partial exclusion, but the code models it as one yes/no that makes the whole agreement ineffective. The facts cannot express a partial carve-out.
-/

namespace CaliforniaLaw.CIV.S1646_5

/-- Facts about a contract with a California choice-of-law agreement (CIV 1646.5). -/
structure Case where
  /-- P01: aggregate value of the transaction, in cents ($250,000 = 25,000,000 cents). -/
  transactionAggregateCents : Nat := 0
  /-- P01: the parties agreed that California law governs their rights and duties in whole or in part. -/
  agreedCaliforniaLaw : Bool := false
  /-- P02(a): the contract is for labor or personal services. -/
  laborOrPersonalServices : Bool := false
  /-- P02(b): the transaction is primarily for personal, family, or household purposes. -/
  primarilyPersonalFamilyHousehold : Bool := false
  /-- P02(c): Commercial Code Section 1301(c) provides to the contrary for this contract (one yes/no, decided by that section). -/
  commercialCode1301cProvidesContrary : Bool := false
  deriving DecidableEq, Repr

/-- True if this section makes the agreement for California law effective even without a reasonable relation to California. Applies regardless of when the contract was made (P03, P04). Does not cover other requirements of other sections. -/
-- "the parties to any contract ... relating to a transaction involving in the aggregate not less than
-- two hundred fifty thousand dollars ($250,000) ... may agree that the law of this state shall govern
-- their rights and duties in whole or in part, whether or not the ... transaction bears a reasonable relation to this state."
-- "This section does not apply to any contract ... (a) for labor or personal services, (b) relating to
-- any transaction primarily for personal, family, or household purposes, or (c) to the extent provided
-- to the contrary in subdivision (c) of Section 1301 of the Commercial Code."
-- "This section applies to contracts ... entered into before, on, or after its effective date" : no date test.
def californiaLawAgreementEffective (c : Case) : Bool :=
  c.agreedCaliforniaLaw && decide (c.transactionAggregateCents ≥ 25000000) &&
    !c.laborOrPersonalServices && !c.primarilyPersonalFamilyHousehold &&
    !c.commercialCode1301cProvidesContrary

#guard californiaLawAgreementEffective { agreedCaliforniaLaw := true, transactionAggregateCents := 25000000 } = true
#guard californiaLawAgreementEffective { agreedCaliforniaLaw := true, transactionAggregateCents := 24999999 } = false
#guard californiaLawAgreementEffective { agreedCaliforniaLaw := true, transactionAggregateCents := 25000001 } = true
#guard californiaLawAgreementEffective { transactionAggregateCents := 30000000 } = false
#guard californiaLawAgreementEffective { agreedCaliforniaLaw := true, transactionAggregateCents := 30000000, laborOrPersonalServices := true } = false
#guard californiaLawAgreementEffective { agreedCaliforniaLaw := true, transactionAggregateCents := 30000000, primarilyPersonalFamilyHousehold := true } = false
#guard californiaLawAgreementEffective { agreedCaliforniaLaw := true, transactionAggregateCents := 30000000, commercialCode1301cProvidesContrary := true } = false
#guard californiaLawAgreementEffective { agreedCaliforniaLaw := true } = false
#guard californiaLawAgreementEffective {} = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- exactly $250,000 (P01): not less than $250,000
#guard (californiaLawAgreementEffective {transactionAggregateCents := 25000000, agreedCaliforniaLaw := true} == true)

-- one cent under (P01): less than $250,000
#guard (californiaLawAgreementEffective {transactionAggregateCents := 24999999, agreedCaliforniaLaw := true} == false)

-- one cent over (P01): above threshold
#guard (californiaLawAgreementEffective {transactionAggregateCents := 25000001, agreedCaliforniaLaw := true} == true)

-- $1,000,000 (P01): above threshold
#guard (californiaLawAgreementEffective {transactionAggregateCents := 100000000, agreedCaliforniaLaw := true} == true)

-- zero value (P01): below threshold
#guard (californiaLawAgreementEffective {transactionAggregateCents := 0, agreedCaliforniaLaw := true} == false)

-- no agreement (P01): parties must agree
#guard (californiaLawAgreementEffective {transactionAggregateCents := 100000000, agreedCaliforniaLaw := false} == false)

-- labor contract (P02): (a) excluded
#guard (californiaLawAgreementEffective {transactionAggregateCents := 100000000, agreedCaliforniaLaw := true, laborOrPersonalServices := true} == false)

-- consumer transaction (P02): (b) excluded
#guard (californiaLawAgreementEffective {transactionAggregateCents := 100000000, agreedCaliforniaLaw := true, primarilyPersonalFamilyHousehold := true} == false)

-- 1301(c) contrary (P02): (c) excluded
#guard (californiaLawAgreementEffective {transactionAggregateCents := 100000000, agreedCaliforniaLaw := true, commercialCode1301cProvidesContrary := true} == false)

-- labor contract at threshold (P01 P02): exclusion beats threshold
#guard (californiaLawAgreementEffective {transactionAggregateCents := 25000000, agreedCaliforniaLaw := true, laborOrPersonalServices := true} == false)

-- under threshold, no exclusions (P01): $100,000 is under $250,000
#guard (californiaLawAgreementEffective {transactionAggregateCents := 10000000, agreedCaliforniaLaw := true} == false)

-- consumer at threshold (P01 P02): exclusion
#guard (californiaLawAgreementEffective {transactionAggregateCents := 25000000, agreedCaliforniaLaw := true, primarilyPersonalFamilyHousehold := true} == false)

end CaliforniaLaw.CIV.S1646_5
