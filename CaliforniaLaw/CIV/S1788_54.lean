/-!
# Civil Code § 1788.54

Status: **passed**

## The law

Stats. 2013, Ch. 64, Sec. 2 (SB 233, 2013-14 session). In force from 2014-01-01.

**P01** (a) All settlement agreements between a debt buyer and a debtor shall be documented in open court or otherwise reduced to writing.

**P02** The debt buyer shall ensure that a copy of the written agreement is provided to the debtor.

**P03** (b) A debt buyer that receives payment on a debt shall provide, within 30 calendar days, a receipt or monthly statement, to the debtor.

**P04** The receipt or statement shall clearly and
conspicuously show the amount and date paid, the name of the entity paid, the current account number, the name of the charge-off creditor, the account number issued by the charge-off creditor, and the remaining balance owing, if any.

**P05** The receipt or statement may be provided electronically if the parties agree.

**P06** (c) A debt buyer that accepts a payment as payment in full, or as a full and final compromise of the debt, shall provide, within 30 calendar days, a final statement that complies with subdivision (b).

**P07** A debt buyer shall not sell an interest in a resolved debt, or any personal or financial information related to the resolved debt.
-/

/-!
## Choices made where the text is open

- "Resolved debt" is not defined in this section. I used the header's flag debtResolved (paid in full or finally compromised). Does a debt accepted as final in P06 always count as resolved?
- Do the 30 calendar days run from receipt of the payment or from acceptance as final? I used receipt of payment, as the header says.
- Does "monthly statement" mean one statement per month for each month with a payment, or does it only offer a different form of receipt? I treated it as one statement or receipt within 30 days.
- P01-P02 (written settlement agreements and giving the debtor a copy) are not modelled, because the header has no facts for them.
-/

/-!
## Points a checker marked as unclear or missing

- P03 does not say when the 30 days start. The code counts from receipt of the payment, which is a fair reading.
- P01-P02 (settlement agreements documented in open court or in writing, and a copy given to the debtor) are not modeled.
- P06 — when a payment is accepted as payment in full, the statement must be a 'final statement'. No fact says whether the document is final rather than an ordinary receipt or monthly statement, so a non-final monthly statement still passes when acceptedAsFinal is true.
-/

namespace CaliforniaLaw.CIV.S1788_54

/-- Facts about a debt buyer's handling of one payment and one debt. -/
structure Case where
  /-- Whether the debt buyer received a payment on the debt (P03). -/
  paymentReceived : Bool := false
  /-- Whether the debt buyer accepted the payment as payment in full or a full and final compromise (P06). -/
  acceptedAsFinal : Bool := false
  /-- Calendar days from receipt of payment until a receipt/statement was provided to the debtor; use a large number if never provided (P03, P06). -/
  daysToProvideStatement : Nat := 0
  /-- Whether a receipt or statement was provided at all (P03). -/
  statementProvided : Bool := false
  /-- Whether it clearly and conspicuously shows all of: amount and date paid, name of entity paid, current account number, charge-off creditor name, charge-off creditor account number, and remaining balance owing if any (P04). -/
  statementHasAllContents : Bool := true
  /-- Whether the statement was provided electronically (P05). -/
  providedElectronically : Bool := false
  /-- Whether the parties agreed to electronic provision (P05). -/
  electronicAgreed : Bool := false
  /-- Whether the debt is a resolved debt (paid in full or finally compromised) (P07). -/
  debtResolved : Bool := false
  deriving DecidableEq, Repr

/-- Whether the debt buyer met the receipt/statement duty for the payment (P03-P06): provided within 30 calendar days, with all required contents, electronic only if agreed. True if no payment was received. Does NOT cover settlement-agreement documentation (P01-P02). -/
-- P03: "A debt buyer that receives payment on a debt shall provide, within 30 calendar days, a
--   receipt or monthly statement, to the debtor."
-- P04: "The receipt or statement shall clearly and conspicuously show the amount and date paid, ..."
-- P05: "The receipt or statement may be provided electronically if the parties agree."
-- P06: "A debt buyer that accepts a payment as payment in full ... shall provide, within 30
--   calendar days, a final statement that complies with subdivision (b)."
-- The final-statement duty has the same conditions as the ordinary one, so one test serves both.
-- Reading chosen: the 30 days run from receipt of the payment; exactly 30 days is in time.
def statementDutyMet (c : Case) : Bool :=
  if c.paymentReceived then
    c.statementProvided
      && decide (c.daysToProvideStatement ≤ 30)
      && c.statementHasAllContents
      && (!c.providedElectronically || c.electronicAgreed)
  else
    true

/-- Whether the debt buyer is allowed to sell an interest in the debt, or personal or financial information related to it (P07): not allowed if the debt is resolved. Does NOT cover other limits on sales. -/
-- P07: "A debt buyer shall not sell an interest in a resolved debt, or any personal or financial
--   information related to the resolved debt."
def maySellInterest (c : Case) : Bool :=
  !c.debtResolved

#guard statementDutyMet { paymentReceived := false } == true
#guard statementDutyMet { paymentReceived := true, statementProvided := true, daysToProvideStatement := 30 } == true
#guard statementDutyMet { paymentReceived := true, statementProvided := true, daysToProvideStatement := 31 } == false
#guard statementDutyMet { paymentReceived := true, statementProvided := true, daysToProvideStatement := 29 } == true
#guard statementDutyMet { paymentReceived := true, statementProvided := false } == false
#guard statementDutyMet { paymentReceived := true, statementProvided := true, statementHasAllContents := false } == false
#guard statementDutyMet { paymentReceived := true, statementProvided := true, providedElectronically := true, electronicAgreed := false } == false
#guard statementDutyMet { paymentReceived := true, statementProvided := true, providedElectronically := true, electronicAgreed := true } == true
#guard statementDutyMet { paymentReceived := true, acceptedAsFinal := true, statementProvided := true, daysToProvideStatement := 31 } == false
#guard statementDutyMet { paymentReceived := true, acceptedAsFinal := true, statementProvided := true, daysToProvideStatement := 30 } == true
#guard maySellInterest { debtResolved := true } == false
#guard maySellInterest { debtResolved := false } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no payment received (P03): duty arises only on receiving payment
#guard (statementDutyMet {} == true)

-- statement on day 30 (P03 P04): within 30 calendar days
#guard (statementDutyMet {paymentReceived := true, statementProvided := true, daysToProvideStatement := 30} == true)

-- statement on day 29 (P03): within 30 days
#guard (statementDutyMet {paymentReceived := true, statementProvided := true, daysToProvideStatement := 29} == true)

-- statement on day 31 (P03): late
#guard (statementDutyMet {paymentReceived := true, statementProvided := true, daysToProvideStatement := 31} == false)

-- statement same day (P03): within 30 days
#guard (statementDutyMet {paymentReceived := true, statementProvided := true, daysToProvideStatement := 0} == true)

-- never provided (P03): must provide receipt or statement
#guard (statementDutyMet {paymentReceived := true, statementProvided := false, daysToProvideStatement := 100000} == false)

-- missing contents (P04): must show all listed items
#guard (statementDutyMet {paymentReceived := true, statementProvided := true, daysToProvideStatement := 10, statementHasAllContents := false} == false)

-- electronic with agreement (P05): electronic permitted if parties agree
#guard (statementDutyMet {paymentReceived := true, statementProvided := true, daysToProvideStatement := 10, providedElectronically := true, electronicAgreed := true} == true)

-- electronic without agreement (P05): electronic only if parties agree
#guard (statementDutyMet {paymentReceived := true, statementProvided := true, daysToProvideStatement := 10, providedElectronically := true, electronicAgreed := false} == false)

-- paper, agreement irrelevant (P05): agreement only needed for electronic
#guard (statementDutyMet {paymentReceived := true, statementProvided := true, daysToProvideStatement := 10, providedElectronically := false, electronicAgreed := false} == true)

-- final payment, day 30 (P06): final statement within 30 days
#guard (statementDutyMet {paymentReceived := true, acceptedAsFinal := true, statementProvided := true, daysToProvideStatement := 30} == true)

-- final payment, day 31 (P06): final statement late
#guard (statementDutyMet {paymentReceived := true, acceptedAsFinal := true, statementProvided := true, daysToProvideStatement := 31} == false)

-- final payment, missing contents (P06 P04): final statement must comply with (b)
#guard (statementDutyMet {paymentReceived := true, acceptedAsFinal := true, statementProvided := true, daysToProvideStatement := 5, statementHasAllContents := false} == false)

-- sell resolved debt (P07): shall not sell resolved debt
#guard (maySellInterest {debtResolved := true} == false)

-- sell unresolved debt (P07): prohibition is only for resolved debt
#guard (maySellInterest {debtResolved := false} == true)

-- resolved after final payment (P06 P07): resolved debt cannot be sold regardless of statement
#guard (maySellInterest {debtResolved := true, paymentReceived := true, acceptedAsFinal := true, statementProvided := true, daysToProvideStatement := 3} == false)

end CaliforniaLaw.CIV.S1788_54
