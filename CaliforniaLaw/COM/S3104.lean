/-!
# Commercial Code § 3104

Status: **passed**

## The law

Stats. 2023, Ch. 210, Sec. 11 (SB 95, 2023-24 session). In force from 2024-01-01.

**P01** (a) Except as provided in subdivisions (c) and (d), “negotiable instrument” means an unconditional promise or order to pay a fixed amount of money, with or without interest or other charges described in the promise or order, if it is all of the following:

**P02** (1) Is payable to bearer or to order at the time it is issued or first comes into possession of a holder.

**P03** (2) Is payable on demand or at a definite time.

**P04** (3) Does not state any other undertaking or instruction by the person promising or ordering payment to do any act in addition
to the payment of money, but the promise or order may contain (i) an undertaking or power to give, maintain, or protect collateral to secure payment, (ii) an authorization or power to the holder to confess judgment or realize on or dispose of collateral, (iii) a waiver of the benefit of any law intended for the advantage or protection of an obligor, (iv) a term that specifies the law that governs the promise or order, or (v) an undertaking to resolve in a specified forum a dispute concerning the promise or order.

**P05** (b) “Instrument” means a negotiable instrument.

**P06** (c) An order that meets all of the requirements of subdivision (a), except paragraph (1), and otherwise falls within the definition of “check” in subdivision (f) is a negotiable instrument and a check.

**P07** (d) A promise or order other than a check is not an instrument if, at the time it is issued or first comes into possession of a holder, it contains a conspicuous statement, however expressed, to the effect that the promise or order is not negotiable or is not an instrument governed by this division.

**P08** (e) An instrument is a “note” if it is a promise and is a “draft” if it is an order.

**P09** If an instrument falls within the definition of both “note” and “draft,” a person entitled to enforce the instrument may treat it as either.

**P10** (f) “Check” means (1) a draft, other than a documentary draft, payable on demand and drawn on a bank, (2) a cashier’s check or teller’s check, or (3) a demand draft.

**P11** An instrument may be a check even
though it is described on its face by another term, such as “money order.”

**P12** (g) “Cashier’s check” means a draft with respect to which the drawer and drawee are the same bank or branches of the same bank.

**P13** (h) “Teller’s check” means a draft drawn by a bank (1) on another bank, or (2) payable at or through a bank.

**P14** (i) “Traveler’s check” means an instrument that (1) is payable on demand, (2) is drawn on or payable at or through a bank, (3) is designated by the term “traveler’s check” or by a substantially similar term, and (4) requires, as a condition to payment, a countersignature by a person whose specimen signature appears on the instrument.

**P15** (j) “Certificate of deposit” means an instrument containing an acknowledgment by a bank that a sum of money has been received by the bank and a promise by the bank to repay the sum of money.

**P16** A certificate of deposit is a note of the bank.

**P17** (k) “Demand draft” means a writing not signed by a customer that is created by a third party under the purported authority of the customer for the purpose of charging the customer’s account with a bank.

**P18** A demand draft shall contain the customer’s account number and may contain any or all of the following:

**P19** (1) The customer’s printed or typewritten name.

**P20** (2) A notation that the customer authorized the draft.

**P21** (3) The
statement “No Signature Required” or words to that effect.

**P22** A demand draft shall not include a check purportedly drawn by and bearing the signature of a fiduciary, as defined in paragraph (1) of subdivision (a) of Section 3307.
-/

/-!
## Choices made where the text is open

- Is a demand draft (a "writing") an "order" for subdivision (c)? I treat a demand draft as an order only if the header's `kind` says order. A demand draft with kind promise must therefore meet the bearer/order requirement to be negotiable.
- "A demand draft shall contain the customer's account number": I read this as a condition of being a demand draft, not a mere duty.
- Cashier's and teller's checks must also be a "draft" (an order); (f)(2) is read that way. A cashier's or teller's check that is not payable on demand or at a definite time is still not negotiable under (a)(2).
- The header's field for a teller's check "drawn by a bank and payable at or through a bank" is read as a second way to qualify; the "drawn by a bank" words in (h) govern both branches.
- A check that meets (a) in full but carries a conspicuous non-negotiable statement is still negotiable, since (d) excludes checks.
- A demand draft-type writing (P17) that is a promise rather than an order: "demand draft" is defined as "a writing", not expressly a draft.
- A demand draft-type writing lacking the customer's account number: whether "shall contain" (P18) is a definitional element or a separate requirement.
- Fiduciary-signed check that otherwise qualifies under (f)(1) or as a cashier's/teller's check: P22 excludes it only from "demand draft"; not tested.
-/

/-!
## Points a checker marked as unclear or missing

- The demand-draft route in isCheck does not require kind = order. A demand draft is by nature a draft, so a 'promise' demand draft is not a meaningful input; and in that case meetsSubdivisionA still demands bearer/order.
- Traveler's check (P14), certificate of deposit (P15–P16), and note/draft treatment (P08–P09) are not modelled.
- P11 (a writing called a 'money order' etc. can still be a check) is not expressed, but no label fact exists that could wrongly exclude such a writing.
-/

namespace CaliforniaLaw.COM.S3104

/-- Whether the writing is a promise or an order (P01, P08). -/
inductive Kind where
  | promise
  | order
  deriving DecidableEq, Repr

/-- Facts about a writing. -/
structure Case where
  /-- P01: promise or order to pay. -/
  kind : Kind := Kind.promise
  /-- P01: the promise or order is unconditional. -/
  unconditional : Bool := true
  /-- P01: it is to pay a fixed amount of money (interest or other charges allowed). -/
  fixedAmountOfMoney : Bool := true
  /-- P02: payable to bearer or to order at the time issued or first in possession of a holder. -/
  payableToBearerOrOrder : Bool := true
  /-- P03: payable on demand. -/
  payableOnDemand : Bool := true
  /-- P03: payable at a definite time. -/
  payableAtDefiniteTime : Bool := false
  /-- P04: it states some other undertaking or instruction to do an act besides paying money, NOT counting the five permitted terms (collateral, confession of judgment/disposal of collateral, waiver of law benefits, governing-law term, forum for disputes). -/
  statesOtherForbiddenUndertaking : Bool := false
  /-- P07: at issue or first possession by a holder it contains a conspicuous statement that it is not negotiable or not governed by this division. -/
  conspicuousNotNegotiableStatement : Bool := false
  /-- P10: it is a documentary draft. -/
  isDocumentaryDraft : Bool := false
  /-- P10: it is drawn on a bank. -/
  drawnOnBank : Bool := false
  /-- P12: it is a draft whose drawer and drawee are the same bank or branches of the same bank (cashier's check). -/
  drawerAndDraweeSameBank : Bool := false
  /-- P13: it is a draft drawn by a bank on another bank (teller's check). -/
  drawnByBankOnAnotherBank : Bool := false
  /-- P13: it is a draft drawn by a bank and payable at or through a bank (teller's check). -/
  drawnByBankPayableAtOrThroughBank : Bool := false
  /-- P17: it is a writing not signed by a customer, created by a third party under the customer's purported authority, to charge the customer's account with a bank. -/
  unsignedThirdPartyWritingChargingCustomerAccount : Bool := false
  /-- P18: it contains the customer's account number. -/
  containsCustomerAccountNumber : Bool := false
  /-- P22: it is a check purportedly drawn by and bearing the signature of a fiduciary as defined in Section 3307(a)(1). -/
  isFiduciarySignedCheck : Bool := false
  deriving DecidableEq, Repr

/-- Whether the writing is a "check" under P10-P13 and P17-P22: a non-documentary draft payable on demand drawn on a bank, or a cashier's or teller's check, or a demand draft. Does NOT cover whether it is also a negotiable instrument. -/
-- (f) "'Check' means (1) a draft, other than a documentary draft, payable on demand and drawn on a bank, (2) a cashier's check or teller's check, or (3) a demand draft."
-- (g) "'Cashier's check' means a draft with respect to which the drawer and drawee are the same bank or branches of the same bank."
-- (h) "'Teller's check' means a draft drawn by a bank (1) on another bank, or (2) payable at or through a bank."
-- (k) "'Demand draft' means a writing not signed by a customer that is created by a third party under the purported authority of the customer for the purpose of charging the customer's account with a bank. A demand draft shall contain the customer's account number ... shall not include a check purportedly drawn by and bearing the signature of a fiduciary"
-- Reading: a "draft" is an order; "shall contain the account number" is a requirement.
def isCheck (c : Case) : Bool :=
  let isDraft := c.kind == Kind.order
  let ordinaryCheck := isDraft && !c.isDocumentaryDraft && c.payableOnDemand && c.drawnOnBank
  let cashiers := isDraft && c.drawerAndDraweeSameBank
  let tellers := isDraft && (c.drawnByBankOnAnotherBank || c.drawnByBankPayableAtOrThroughBank)
  let demandDraft := c.unsignedThirdPartyWritingChargingCustomerAccount
    && c.containsCustomerAccountNumber && !c.isFiduciarySignedCheck
  ordinaryCheck || cashiers || tellers || demandDraft

-- (a) "...an unconditional promise or order to pay a fixed amount of money ... if it is all of the following: (1) Is payable to bearer or to order ...; (2) Is payable on demand or at a definite time; (3) Does not state any other undertaking or instruction ... to do any act in addition to the payment of money" (permitted terms are excluded from the header flag).
def meetsSubdivisionA (c : Case) (needBearerOrOrder : Bool) : Bool :=
  c.unconditional
    && c.fixedAmountOfMoney
    && (!needBearerOrOrder || c.payableToBearerOrOrder)
    && (c.payableOnDemand || c.payableAtDefiniteTime)
    && !c.statesOtherForbiddenUndertaking

/-- Whether the writing is a negotiable instrument under P01-P07: it meets all of (a) (bearer/order, demand or definite time, no forbidden undertaking), except that a check lacking only bearer/order is still one (c), and a non-check with a conspicuous non-negotiable statement is not one (d). Does NOT cover note vs. draft classification or enforcement. -/
-- (c) "An order that meets all of the requirements of subdivision (a), except paragraph (1), and otherwise falls within the definition of 'check' ... is a negotiable instrument and a check."
-- (d) "A promise or order other than a check is not an instrument if ... it contains a conspicuous statement ... that the promise or order is not negotiable or is not an instrument governed by this division."
def isNegotiableInstrument (c : Case) : Bool :=
  if isCheck c then
    meetsSubdivisionA c (!(c.kind == Kind.order))
  else
    meetsSubdivisionA c true && !c.conspicuousNotNegotiableStatement

def noteBase : Case := {}
def checkBase : Case :=
  { kind := Kind.order, payableToBearerOrOrder := false, payableOnDemand := true, drawnOnBank := true }

#guard isNegotiableInstrument noteBase
#guard !isNegotiableInstrument { noteBase with payableToBearerOrOrder := false }
#guard !isNegotiableInstrument { noteBase with payableOnDemand := false }
#guard isNegotiableInstrument { noteBase with payableOnDemand := false, payableAtDefiniteTime := true }
#guard !isNegotiableInstrument { noteBase with statesOtherForbiddenUndertaking := true }
#guard !isNegotiableInstrument { noteBase with conspicuousNotNegotiableStatement := true }
#guard !isNegotiableInstrument { noteBase with unconditional := false }
#guard isCheck checkBase
#guard isNegotiableInstrument checkBase
#guard isNegotiableInstrument { checkBase with conspicuousNotNegotiableStatement := true }
#guard !isNegotiableInstrument { checkBase with kind := Kind.promise, drawnOnBank := false }
#guard !isCheck { checkBase with isDocumentaryDraft := true }
#guard !isCheck { checkBase with payableOnDemand := false }
#guard isCheck { kind := Kind.order, drawerAndDraweeSameBank := true }
#guard isCheck { kind := Kind.order, drawnByBankOnAnotherBank := true }
#guard isCheck { kind := Kind.order, drawnByBankPayableAtOrThroughBank := true }
#guard isCheck { unsignedThirdPartyWritingChargingCustomerAccount := true, containsCustomerAccountNumber := true }
#guard !isCheck { unsignedThirdPartyWritingChargingCustomerAccount := true }
#guard !isCheck { unsignedThirdPartyWritingChargingCustomerAccount := true, containsCustomerAccountNumber := true, isFiduciarySignedCheck := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- demand draft on bank is check (P10): non-documentary draft payable on demand drawn on bank
#guard (isCheck {kind := Kind.order, drawnOnBank := true} == true)

-- documentary draft not check (P10): other than a documentary draft
#guard (isCheck {kind := Kind.order, drawnOnBank := true, isDocumentaryDraft := true} == false)

-- promise is not a check (P08 P10): a check (1) is a draft, i.e. an order
#guard (isCheck {kind := Kind.promise, drawnOnBank := true} == false)

-- time draft on bank not check (P10): must be payable on demand
#guard (isCheck {kind := Kind.order, drawnOnBank := true, payableOnDemand := false, payableAtDefiniteTime := true} == false)

-- draft not on bank not check (P10): must be drawn on a bank
#guard (isCheck {kind := Kind.order} == false)

-- cashier's check (P10 P12): cashier's check is a check
#guard (isCheck {kind := Kind.order, drawerAndDraweeSameBank := true, payableOnDemand := false, payableAtDefiniteTime := true} == true)

-- teller's check on another bank (P10 P13): teller's check is a check
#guard (isCheck {kind := Kind.order, drawnByBankOnAnotherBank := true, payableOnDemand := false, payableAtDefiniteTime := true} == true)

-- teller's check payable through bank (P10 P13): teller's check is a check
#guard (isCheck {kind := Kind.order, drawnByBankPayableAtOrThroughBank := true, payableOnDemand := false, payableAtDefiniteTime := true} == true)

-- demand draft (third party) (P10 P17 P18): demand draft is a check
#guard (isCheck {kind := Kind.order, unsignedThirdPartyWritingChargingCustomerAccount := true, containsCustomerAccountNumber := true} == true)

-- fiduciary-signed, not otherwise a check (P22): demand draft excludes fiduciary-signed checks
#guard (isCheck {kind := Kind.order, unsignedThirdPartyWritingChargingCustomerAccount := true, containsCustomerAccountNumber := true, isFiduciarySignedCheck := true} == false)

-- default promise not check (P10): no check ground
#guard (isCheck {} == false)

-- plain note negotiable (P01 P02 P03 P04): all requirements of (a) met
#guard (isNegotiableInstrument {} == true)

-- note with not-negotiable legend (P07): non-check with conspicuous statement
#guard (isNegotiableInstrument {conspicuousNotNegotiableStatement := true} == false)

-- note not to bearer or order (P02): (a)(1) fails, not a check
#guard (isNegotiableInstrument {payableToBearerOrOrder := false} == false)

-- note at definite time (P03): definite time suffices
#guard (isNegotiableInstrument {payableOnDemand := false, payableAtDefiniteTime := true} == true)

-- note neither demand nor definite time (P03): (a)(2) fails
#guard (isNegotiableInstrument {payableOnDemand := false} == false)

-- forbidden undertaking (P04): (a)(3) fails
#guard (isNegotiableInstrument {statesOtherForbiddenUndertaking := true} == false)

-- amount not fixed (P01): must be fixed amount
#guard (isNegotiableInstrument {fixedAmountOfMoney := false} == false)

-- conditional (P01): must be unconditional
#guard (isNegotiableInstrument {unconditional := false} == false)

-- check without order words (P06): (c) check lacking only (a)(1) still negotiable
#guard (isNegotiableInstrument {kind := Kind.order, drawnOnBank := true, payableToBearerOrOrder := false} == true)

-- non-check order without order words (P02 P06): (c) only for checks
#guard (isNegotiableInstrument {kind := Kind.order, payableToBearerOrOrder := false} == false)

-- check with not-negotiable legend (P07): (d) applies to promises or orders other than checks
#guard (isNegotiableInstrument {kind := Kind.order, drawnOnBank := true, conspicuousNotNegotiableStatement := true} == true)

-- check without order words and forbidden undertaking (P04 P06): (c) still needs other requirements
#guard (isNegotiableInstrument {kind := Kind.order, drawnOnBank := true, payableToBearerOrOrder := false, statesOtherForbiddenUndertaking := true} == false)

-- non-check order with legend (P07): (d)
#guard (isNegotiableInstrument {kind := Kind.order, conspicuousNotNegotiableStatement := true} == false)

end CaliforniaLaw.COM.S3104
