/-!
# Civil Code § 1670.10

Status: **passed**

## The law

Stats. 2017, Ch. 761, Sec. 1 (AB 1491, 2017-18 session). In force from 2018-01-01.

**P01** (a) (1) Except as provided in paragraph (2), a contract entered into on or after January 1, 2018, to transfer ownership of a dog or cat in which ownership is contingent upon the making of payments over a period of time subsequent to the transfer of possession of the dog or cat is void as against public policy.

**P02** (2) Paragraph (1) shall not apply to payments to repay an unsecured loan for the
purchase of the dog or cat.

**P03** (b) A contract entered into on or after January 1, 2018, for the lease of a dog or cat that provides for or offers the option of transferring ownership of the dog or cat at the end of the lease term is void as against public policy.

**P04** (c) In addition to any other remedies provided by law, the consumer taking possession of a dog or cat transferred under a contract described in paragraph (1) of subdivision (a) or in subdivision (b) shall be deemed the owner of the dog or cat and shall also be entitled to the return of all amounts the consumer paid under the contract.
-/

/-!
## Choices made where the text is open

- P02 exempts "payments to repay an unsecured loan" from paragraph (1). I read it as applying only to the sale contract in (a), not to the lease in (b), and not to a contract that is partly loan repayment and partly something else. The header has a single flag.
- P04 refers to a contract "described in paragraph (1) of subdivision (a)". I took that to exclude contracts excused by paragraph (2), so no refund in that case.
- A lease with an ownership option for an unsecured loan flag: I ignored the loan flag for leases.
- Lease with ownership option (subdivision (b)) where paymentsRepayUnsecuredLoan is true: P02 only qualifies paragraph (1), but whether the flag can meaningfully apply to a lease is unclear.
-/

/-!
## Points a checker marked as unclear or missing

- P04 grants the refund for a contract 'described in paragraph (1) of subdivision (a) or in subdivision (b)'. The code grants it only when the contract is void, so an installment contract repaying an unsecured loan gets nothing. Since P02 says paragraph (1) 'shall not apply', reading such a contract as not 'described' is fair.
- P04 also deems the consumer the owner. That remedy is not computed.
- P04 says 'the consumer taking possession'. Whether possession was taken is not a field.
-/

namespace CaliforniaLaw.CIV.S1670_10

/-- Kind of contract concerning a dog or cat. Source: P01, P03. -/
inductive ContractKind where
  /-- Contract to transfer ownership, where ownership depends on payments over time after possession passes (P01). -/
  | installmentSale
  /-- Lease that provides for or offers the option of transferring ownership at end of term (P03). -/
  | leaseWithOwnershipOption
  /-- Any other contract. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about one contract for a dog or cat. -/
structure Case where
  /-- Kind of contract. Source: P01, P03. -/
  kind : ContractKind := ContractKind.other
  /-- The contract was entered into on or after January 1, 2018. Source: P01, P03. -/
  enteredOnOrAfter2018 : Bool := false
  /-- The payments are only to repay an unsecured loan for purchase of the dog or cat. Source: P02. -/
  paymentsRepayUnsecuredLoan : Bool := false
  /-- Amount the consumer paid under the contract, in cents. Source: P04. -/
  amountPaidCents : Nat := 0
  deriving DecidableEq, Repr

/-- Helper. True if the contract is void as against public policy.
"(a)(1) Except as provided in paragraph (2), a contract entered into on or after January 1, 2018, to transfer ownership of a dog or cat in which ownership is contingent upon the making of payments over a period of time subsequent to the transfer of possession ... is void"
"(2) Paragraph (1) shall not apply to payments to repay an unsecured loan for the purchase of the dog or cat."
"(b) A contract entered into on or after January 1, 2018, for the lease of a dog or cat that provides for or offers the option of transferring ownership ... at the end of the lease term is void"
The loan exception attaches to paragraph (1) only, not to the lease in (b). -/
def isVoid (c : Case) : Bool :=
  c.enteredOnOrAfter2018 &&
    (match c.kind with
     | ContractKind.installmentSale => !c.paymentsRepayUnsecuredLoan
     | ContractKind.leaseWithOwnershipOption => true
     | ContractKind.other => false)

/-- Amount in cents the consumer is entitled to have returned under P04 (all amounts paid under the contract) if the contract is void under P01 or P03; 0 if the contract is not void. Does NOT cover other remedies, or who is deemed owner.
"the consumer ... shall also be entitled to the return of all amounts the consumer paid under the contract." -/
def refundCents (c : Case) : Nat := if isVoid c then c.amountPaidCents else 0

#guard refundCents { kind := ContractKind.installmentSale, enteredOnOrAfter2018 := true, amountPaidCents := 5000 } = 5000
#guard refundCents { kind := ContractKind.leaseWithOwnershipOption, enteredOnOrAfter2018 := true, amountPaidCents := 7000 } = 7000
#guard refundCents { kind := ContractKind.installmentSale, enteredOnOrAfter2018 := false, amountPaidCents := 5000 } = 0
#guard refundCents { kind := ContractKind.leaseWithOwnershipOption, enteredOnOrAfter2018 := false, amountPaidCents := 5000 } = 0
#guard refundCents { kind := ContractKind.installmentSale, enteredOnOrAfter2018 := true, paymentsRepayUnsecuredLoan := true, amountPaidCents := 5000 } = 0
#guard refundCents { kind := ContractKind.leaseWithOwnershipOption, enteredOnOrAfter2018 := true, paymentsRepayUnsecuredLoan := true, amountPaidCents := 5000 } = 5000
#guard refundCents { kind := ContractKind.other, enteredOnOrAfter2018 := true, amountPaidCents := 5000 } = 0
#guard refundCents { kind := ContractKind.installmentSale, enteredOnOrAfter2018 := true, amountPaidCents := 0 } = 0
#guard isVoid { kind := ContractKind.installmentSale, enteredOnOrAfter2018 := true } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- installment sale 2018+, paid 50000 (P01 P04): void; return all amounts paid
#guard (refundCents {kind := ContractKind.installmentSale, enteredOnOrAfter2018 := true, amountPaidCents := 50000} == 50000)

-- lease with ownership option 2018+ (P03 P04): void under (b); return all amounts paid
#guard (refundCents {kind := ContractKind.leaseWithOwnershipOption, enteredOnOrAfter2018 := true, amountPaidCents := 123456} == 123456)

-- installment sale before 2018 (P01): only contracts on or after Jan 1 2018
#guard (refundCents {kind := ContractKind.installmentSale, enteredOnOrAfter2018 := false, amountPaidCents := 50000} == 0)

-- lease before 2018 (P03): only contracts on or after Jan 1 2018
#guard (refundCents {kind := ContractKind.leaseWithOwnershipOption, enteredOnOrAfter2018 := false, amountPaidCents := 50000} == 0)

-- installment repays unsecured loan (P01 P02): P02 excludes unsecured loan repayment
#guard (refundCents {kind := ContractKind.installmentSale, enteredOnOrAfter2018 := true, paymentsRepayUnsecuredLoan := true, amountPaidCents := 50000} == 0)

-- other contract (P01 P03): not void
#guard (refundCents {kind := ContractKind.other, enteredOnOrAfter2018 := true, amountPaidCents := 50000} == 0)

-- installment, zero paid (P04): all amounts paid is zero
#guard (refundCents {kind := ContractKind.installmentSale, enteredOnOrAfter2018 := true, amountPaidCents := 0} == 0)

-- installment, 1 cent paid (P04): all amounts paid
#guard (refundCents {kind := ContractKind.installmentSale, enteredOnOrAfter2018 := true, amountPaidCents := 1} == 1)

-- defaults (P01): other contract, pre-2018
#guard (refundCents {} == 0)

-- unsecured loan, pre-2018 (P01 P02): not void
#guard (refundCents {kind := ContractKind.installmentSale, paymentsRepayUnsecuredLoan := true, amountPaidCents := 900} == 0)

-- other with loan flag 2018+ (P01): not void
#guard (refundCents {kind := ContractKind.other, enteredOnOrAfter2018 := true, paymentsRepayUnsecuredLoan := true, amountPaidCents := 900} == 0)

-- large installment refund (P04): return all amounts paid
#guard (refundCents {kind := ContractKind.installmentSale, enteredOnOrAfter2018 := true, amountPaidCents := 250000} == 250000)

end CaliforniaLaw.CIV.S1670_10
