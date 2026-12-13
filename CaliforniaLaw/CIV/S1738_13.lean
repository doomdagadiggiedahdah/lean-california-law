/-!
# Civil Code § 1738.13

Status: **passed**

## The law

Stats. 1990, Ch. 964, Sec. 1 (AB 3456, 1989-90 session). In force from 1991-01-01.

**P01** (a) Whenever a manufacturer, jobber, or distributor is engaged in business within this state and uses the services of a wholesale sales representative, who is not an employee of the manufacturer, jobber, or distributor, to solicit wholesale orders at least partially within this state, and the contemplated method of payment involves commissions, the manufacturer, jobber, or distributor shall enter into a written contract with the sales representative.

**P02** (b) The written contract shall include all of the following:

**P03** (1) The rate and method by which the commission is computed.

**P04** (2) The time when commissions will be paid.

**P05** (3) The territory assigned to the sales representative.

**P06** (4) All exceptions to the assigned territory and customers therein.

**P07** (5) What chargebacks will be made against the commissions, if any.

**P08** (c) The sales representative and the manufacturer, jobber, or distributor shall each be provided with a signed copy of the written contract and the sales representative shall sign a receipt acknowledging receipt of the signed contract.

**P09** (d) The sales representative shall be provided with the following written information
and documentation with payment of the commission:

**P10** (1) An accounting of the orders for which payment is made, including the customer’s name and invoice number.

**P11** (2) The rate of commission on each order.

**P12** (3) Information relating to any chargebacks included in the accounting.

**P13** (e) No contract shall contain any provision which waives any rights established pursuant to this chapter.

**P14** Any such waiver is deemed contrary to public policy and void.
-/

/-!
## Choices made where the text is open

- P01: whether "wholesale sales representative" and "engaged in business within this state" are met is taken from the header flags.
- P06 "All exceptions to the assigned territory and customers therein": I treat it as satisfied by one flag; a contract with no exceptions may still need a statement that there are none.
- P07 "chargebacks ... if any": I require the contract to state chargebacks (flag true); whether a contract with no chargebacks must say so is unclear.
- P08 does not say when the signed copies and receipt must be given; timing is not modelled.
- P13 "rights established pursuant to this chapter": I treat any waiver flagged in the header as covered; whether a given provision really waives rights under this chapter is for a person or court.
- P09 "with payment of the commission": timing "with" payment is taken as given by the header flags.
- Contract lacks a chargeback term: P07 says "what chargebacks will be made against the commissions, if any" — unclear whether a contract with no chargebacks must still say so, so contractHasChargebacks = false is not tested.
- Payment without chargeback information: P12 asks for information on "any chargebacks included"; if none are included it is unclear whether a missing item counts as non-compliance.
- Whether subdivisions (b)-(e) (contract terms, payment information, waiver voidness) apply when the P01 conditions are not met (e.g. the rep is an employee); only tested with the P01 conditions met.
- Whether contractCompliant can be true when no written contract exists; only tested with a written contract.
-/

/-!
## Points a checker marked as unclear or missing

- P12 asks for information on 'any chargebacks included in the accounting'. When no chargebacks are included, the code still requires chargebackInfoProvided to be true. The facts cannot express 'no chargebacks', so this is not testable as a counterexample.
- waiverVoid voids only the waiver provision, not the whole contract. This matches P14's 'such waiver ... void'.
- isWholesaleSalesRep does not separately capture whether the principal is a manufacturer, jobber, or distributor. principalEngagedInStateBusiness bundles that in.
-/

namespace CaliforniaLaw.CIV.S1738_13

/-- Facts about a wholesale sales representative arrangement (CIV 1738.13). -/
structure Case where
  /-- The principal is a manufacturer, jobber, or distributor engaged in business in California (P01). -/
  principalEngagedInStateBusiness : Bool := false
  /-- The person is a wholesale sales representative used to solicit wholesale orders (P01). -/
  isWholesaleSalesRep : Bool := false
  /-- The representative is an employee of the principal (P01). -/
  isEmployee : Bool := false
  /-- Orders are solicited at least partially within California (P01). -/
  solicitsPartiallyInState : Bool := false
  /-- The contemplated method of payment involves commissions (P01). -/
  paidByCommission : Bool := false
  /-- A written contract exists (P01). -/
  writtenContractExists : Bool := false
  /-- Contract states the rate and method of computing commission (P03). -/
  contractHasRateAndMethod : Bool := false
  /-- Contract states when commissions will be paid (P04). -/
  contractHasPaymentTime : Bool := false
  /-- Contract states the assigned territory (P05). -/
  contractHasTerritory : Bool := false
  /-- Contract states all exceptions to the territory and customers therein (P06). -/
  contractHasExceptions : Bool := false
  /-- Contract states what chargebacks will be made, if any (P07). -/
  contractHasChargebacks : Bool := false
  /-- Each party was provided a signed copy of the contract (P08). -/
  signedCopiesProvided : Bool := false
  /-- The representative signed a receipt acknowledging receipt of the signed contract (P08). -/
  repSignedReceipt : Bool := false
  /-- A commission payment is being made (P09). -/
  commissionPaid : Bool := false
  /-- With payment, the representative was given an accounting of the orders paid, including customer name and invoice number (P10). -/
  accountingProvided : Bool := false
  /-- With payment, the rate of commission on each order was given (P11). -/
  ratePerOrderProvided : Bool := false
  /-- With payment, information on any chargebacks included was given (P12). -/
  chargebackInfoProvided : Bool := false
  /-- The contract contains a provision waiving rights under this chapter (P13). -/
  contractHasWaiver : Bool := false
  deriving DecidableEq, Repr

/-- True when the principal must enter a written contract with the representative (P01). -/
-- P01: "Whenever a manufacturer, jobber, or distributor is engaged in business within this state and
-- uses the services of a wholesale sales representative, who is not an employee ..., to solicit
-- wholesale orders at least partially within this state, and the contemplated method of payment
-- involves commissions, the manufacturer, jobber, or distributor shall enter into a written contract".
-- All conditions must hold together.
def contractRequired (c : Case) : Bool :=
  c.principalEngagedInStateBusiness && c.isWholesaleSalesRep && !c.isEmployee
    && c.solicitsPartiallyInState && c.paidByCommission

/-- True when the contract meets subdivisions (b) and (c): all five required terms, signed copies for both, and a signed receipt. Only meaningful if a contract is required. -/
-- P02-P07: "The written contract shall include all of the following: (1) rate and method ... (2) time
-- when commissions will be paid (3) territory (4) All exceptions ... (5) What chargebacks will be made".
-- P08: "each be provided with a signed copy ... and the sales representative shall sign a receipt".
def contractCompliant (c : Case) : Bool :=
  c.writtenContractExists && c.contractHasRateAndMethod && c.contractHasPaymentTime
    && c.contractHasTerritory && c.contractHasExceptions && c.contractHasChargebacks
    && c.signedCopiesProvided && c.repSignedReceipt

/-- True when the commission payment came with all the written information required by subdivision (d). True if no commission payment is being made. -/
-- P09-P12: "The sales representative shall be provided with the following written information and
-- documentation with payment of the commission: (1) accounting ... (2) rate ... (3) chargebacks".
def paymentInfoCompliant (c : Case) : Bool :=
  !c.commissionPaid || (c.accountingProvided && c.ratePerOrderProvided && c.chargebackInfoProvided)

/-- True when a waiver provision in the contract is void as contrary to public policy (P13-P14). -/
-- P13-P14: "No contract shall contain any provision which waives any rights established pursuant to
-- this chapter. Any such waiver is deemed contrary to public policy and void."
def waiverVoid (c : Case) : Bool := c.contractHasWaiver

def fullCase : Case :=
  { principalEngagedInStateBusiness := true, isWholesaleSalesRep := true, solicitsPartiallyInState := true,
    paidByCommission := true, writtenContractExists := true, contractHasRateAndMethod := true,
    contractHasPaymentTime := true, contractHasTerritory := true, contractHasExceptions := true,
    contractHasChargebacks := true, signedCopiesProvided := true, repSignedReceipt := true }

#guard contractRequired fullCase = true
#guard contractRequired { fullCase with isEmployee := true } = false
#guard contractRequired { fullCase with paidByCommission := false } = false
#guard contractRequired { fullCase with solicitsPartiallyInState := false } = false
#guard contractCompliant fullCase = true
#guard contractCompliant { fullCase with contractHasExceptions := false } = false
#guard contractCompliant { fullCase with repSignedReceipt := false } = false
#guard contractCompliant { fullCase with signedCopiesProvided := false } = false
#guard paymentInfoCompliant fullCase = true
#guard paymentInfoCompliant { fullCase with commissionPaid := true } = false
#guard paymentInfoCompliant { fullCase with commissionPaid := true, accountingProvided := true, ratePerOrderProvided := true, chargebackInfoProvided := true } = true
#guard paymentInfoCompliant { fullCase with commissionPaid := true, accountingProvided := true, ratePerOrderProvided := true } = false
#guard waiverVoid fullCase = false
#guard waiverVoid { fullCase with contractHasWaiver := true } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions for contract (P01): all P01 elements met
#guard (contractRequired {principalEngagedInStateBusiness := true, isWholesaleSalesRep := true, isEmployee := false, solicitsPartiallyInState := true, paidByCommission := true} == true)

-- rep is employee (P01): must not be an employee
#guard (contractRequired {principalEngagedInStateBusiness := true, isWholesaleSalesRep := true, isEmployee := true, solicitsPartiallyInState := true, paidByCommission := true} == false)

-- principal not in state business (P01): must be engaged in business within this state
#guard (contractRequired {principalEngagedInStateBusiness := false, isWholesaleSalesRep := true, solicitsPartiallyInState := true, paidByCommission := true} == false)

-- not a wholesale sales rep (P01): must use a wholesale sales representative
#guard (contractRequired {principalEngagedInStateBusiness := true, isWholesaleSalesRep := false, solicitsPartiallyInState := true, paidByCommission := true} == false)

-- solicits wholly outside state (P01): must solicit at least partially within state
#guard (contractRequired {principalEngagedInStateBusiness := true, isWholesaleSalesRep := true, solicitsPartiallyInState := false, paidByCommission := true} == false)

-- not paid by commission (P01): payment must involve commissions
#guard (contractRequired {principalEngagedInStateBusiness := true, isWholesaleSalesRep := true, solicitsPartiallyInState := true, paidByCommission := false} == false)

-- fully compliant contract (P02 P03 P04 P05 P06 P07 P08): all five terms, signed copies, receipt
#guard (contractCompliant {principalEngagedInStateBusiness := true, isWholesaleSalesRep := true, solicitsPartiallyInState := true, paidByCommission := true, writtenContractExists := true, contractHasRateAndMethod := true, contractHasPaymentTime := true, contractHasTerritory := true, contractHasExceptions := true, contractHasChargebacks := true, signedCopiesProvided := true, repSignedReceipt := true} == true)

-- missing rate and method (P03): rate and method required
#guard (contractCompliant {principalEngagedInStateBusiness := true, isWholesaleSalesRep := true, solicitsPartiallyInState := true, paidByCommission := true, writtenContractExists := true, contractHasRateAndMethod := false, contractHasPaymentTime := true, contractHasTerritory := true, contractHasExceptions := true, contractHasChargebacks := true, signedCopiesProvided := true, repSignedReceipt := true} == false)

-- missing payment time (P04): time of payment required
#guard (contractCompliant {principalEngagedInStateBusiness := true, isWholesaleSalesRep := true, solicitsPartiallyInState := true, paidByCommission := true, writtenContractExists := true, contractHasRateAndMethod := true, contractHasPaymentTime := false, contractHasTerritory := true, contractHasExceptions := true, contractHasChargebacks := true, signedCopiesProvided := true, repSignedReceipt := true} == false)

-- missing territory (P05): territory required
#guard (contractCompliant {principalEngagedInStateBusiness := true, isWholesaleSalesRep := true, solicitsPartiallyInState := true, paidByCommission := true, writtenContractExists := true, contractHasRateAndMethod := true, contractHasPaymentTime := true, contractHasTerritory := false, contractHasExceptions := true, contractHasChargebacks := true, signedCopiesProvided := true, repSignedReceipt := true} == false)

-- missing territory exceptions (P06): exceptions required
#guard (contractCompliant {principalEngagedInStateBusiness := true, isWholesaleSalesRep := true, solicitsPartiallyInState := true, paidByCommission := true, writtenContractExists := true, contractHasRateAndMethod := true, contractHasPaymentTime := true, contractHasTerritory := true, contractHasExceptions := false, contractHasChargebacks := true, signedCopiesProvided := true, repSignedReceipt := true} == false)

-- no signed copies (P08): each must get a signed copy
#guard (contractCompliant {principalEngagedInStateBusiness := true, isWholesaleSalesRep := true, solicitsPartiallyInState := true, paidByCommission := true, writtenContractExists := true, contractHasRateAndMethod := true, contractHasPaymentTime := true, contractHasTerritory := true, contractHasExceptions := true, contractHasChargebacks := true, signedCopiesProvided := false, repSignedReceipt := true} == false)

-- no signed receipt (P08): rep must sign receipt
#guard (contractCompliant {principalEngagedInStateBusiness := true, isWholesaleSalesRep := true, solicitsPartiallyInState := true, paidByCommission := true, writtenContractExists := true, contractHasRateAndMethod := true, contractHasPaymentTime := true, contractHasTerritory := true, contractHasExceptions := true, contractHasChargebacks := true, signedCopiesProvided := true, repSignedReceipt := false} == false)

-- no commission paid (P09): duty arises with payment only
#guard (paymentInfoCompliant {principalEngagedInStateBusiness := true, isWholesaleSalesRep := true, solicitsPartiallyInState := true, paidByCommission := true, commissionPaid := false} == true)

-- payment with all info (P09 P10 P11 P12): all three items given
#guard (paymentInfoCompliant {principalEngagedInStateBusiness := true, isWholesaleSalesRep := true, solicitsPartiallyInState := true, paidByCommission := true, commissionPaid := true, accountingProvided := true, ratePerOrderProvided := true, chargebackInfoProvided := true} == true)

-- payment without accounting (P10): accounting required
#guard (paymentInfoCompliant {principalEngagedInStateBusiness := true, isWholesaleSalesRep := true, solicitsPartiallyInState := true, paidByCommission := true, commissionPaid := true, accountingProvided := false, ratePerOrderProvided := true, chargebackInfoProvided := true} == false)

-- payment without rate per order (P11): rate on each order required
#guard (paymentInfoCompliant {principalEngagedInStateBusiness := true, isWholesaleSalesRep := true, solicitsPartiallyInState := true, paidByCommission := true, commissionPaid := true, accountingProvided := true, ratePerOrderProvided := false, chargebackInfoProvided := true} == false)

-- waiver in contract (P13 P14): waiver void
#guard (waiverVoid {principalEngagedInStateBusiness := true, isWholesaleSalesRep := true, solicitsPartiallyInState := true, paidByCommission := true, writtenContractExists := true, contractHasWaiver := true} == true)

-- no waiver in contract (P13 P14): nothing to void
#guard (waiverVoid {principalEngagedInStateBusiness := true, isWholesaleSalesRep := true, solicitsPartiallyInState := true, paidByCommission := true, writtenContractExists := true, contractHasWaiver := false} == false)

end CaliforniaLaw.CIV.S1738_13
