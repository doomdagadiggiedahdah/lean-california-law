/-!
# Civil Code § 1947.3

Status: **passed**

## The law

Stats. 2024, Ch. 287, Sec. 3 (SB 611, 2023-24 session). In force from 2025-01-01.

**P01** (a) (1) Except as provided in paragraph (2), a landlord or a landlord’s agent shall allow a tenant to pay rent and deposit of security by at least one form of payment that is neither cash nor electronic funds transfer.

**P02** (2) A landlord or a landlord’s agent may demand or require cash as the exclusive form of payment of rent or deposit of security if the tenant has previously attempted to pay the landlord or landlord’s agent with a check drawn on insufficient funds or the tenant has instructed the drawee to stop payment on a check, draft, or order for the payment of money.

**P03** The landlord may demand or require cash as the exclusive form of payment only for a period not
exceeding three months following an attempt to pay with a check on insufficient funds or following a tenant’s instruction to stop payment.

**P04** If the landlord chooses to demand or require cash payment under these circumstances, the landlord shall give the tenant a written notice stating that the payment instrument was dishonored and informing the tenant that the tenant shall pay in cash for a period determined by the landlord, not to exceed three months, and attach a copy of the dishonored instrument to the notice.

**P05** The notice shall comply with Section 827 if demanding or requiring payment in cash constitutes a change in the terms of the lease.

**P06** (3) Subject to the limitations below, a landlord or a landlord’s agent shall allow a tenant to pay rent through a third party.

**P07** (A) A landlord
or landlord’s agent is not required to accept the rent payment tendered by a third party unless the third party has provided to the landlord or landlord’s agent a signed
acknowledgment stating that they are not currently a tenant of the premises for which the rent payment is being made and that acceptance of the rent payment does not create a new tenancy with the third party.

**P08** (B) Failure by a third party to provide the signed acknowledgment to the landlord or landlord’s agent shall void the obligation of a landlord or landlord’s agent to accept a tenant’s rent tendered by a third party.

**P09** (C) The landlord or landlord’s agent may, but is not required to, provide a form acknowledgment to be used by third parties, as provided for in subparagraph (A), provided however that a landlord shall accept as sufficient for compliance with subparagraph (A) an acknowledgment in substantially the following form:

**P10** I, [insert name of third party], state as follows:

**P11** I am not currently a tenant of the premises located at [insert address of premises].

**P12** I acknowledge that acceptance of the rent payment I am offering for the premises does not create a new tenancy.
(signature of third party)
| (date)
|

**P13** (D) A
landlord or landlord’s agent may require a signed acknowledgment for each rent payment made by the third party.

**P14** A landlord or landlord’s agent and the third party may agree that one acknowledgment shall be sufficient for when the third party makes more than one rent payment during a period of time.

**P15** (E) Nothing in this paragraph shall be construed to require a landlord or landlord’s agent to enter into a contract in connection with a federal, state, or local housing assistance program, including, but not limited to, the federal housing assistance voucher programs under Section 8 of the United States Housing Act of 1937 (42 U.S.C.

**P16** Sec. 1437f).
(4) Paragraphs (2) and (3) do not enlarge or diminish a landlord’s or landlord’s agent’s legal right to terminate a tenancy.

**P17** Nothing in
paragraph (3) is intended to extend the due date for any rent payment or require a landlord or landlord’s agent to accept tender of rent beyond the expiration of the period stated in paragraph (2) of Section 1161 of the Code of Civil Procedure.

**P18** (b) A landlord or its agent shall not charge a tenant any fee for payment by check for rent or security deposit as described in this section.

**P19** (c) For the purposes of this section, the issuance of a money order or a cashier’s check is direct evidence only that the instrument was issued.

**P20** (d) For purposes of this section, “electronic funds transfer” means any transfer of funds, other than a transaction originated by check, draft, or similar paper instrument, that is initiated through an
electronic terminal, telephonic instrument, computer, or magnetic tape so as to order, instruct, or authorize a financial institution to debit or credit an account. “Electronic funds transfer” includes, but is not limited to, point-of-sale transfers, direct deposits or withdrawals of funds, transfers initiated by telephone, transfers via an automated clearinghouse, transfers initiated electronically that deliver a paper instrument, and transfers authorized in advance to recur at substantially regular intervals.

**P21** (e) Nothing in this section shall be construed to prohibit the tenant and landlord or agent to mutually agree that rent payments may be made in cash or by electronic funds transfer, so long as another form of payment is also authorized, subject to the requirements of subdivision (a).

**P22** (f) A waiver of the provisions of this section is contrary to public policy, and is void and unenforceable.
-/

/-!
## Choices made where the text is open

- P03 says the cash-only period may not "exceed" three months. I treated elapsed whole months equal to the limit as still inside it. Should exactly three whole months elapsed count as outside?
- If the notice states a period longer than three months, I capped it at three months instead of treating the notice as defective. Which is right?
- An acknowledgment given with an earlier payment: I let it cover this payment if the parties agreed one is enough, or if the landlord does not require one per payment. Is the agreement needed in every case?
- P15 only says the landlord need not enter a housing-assistance contract. I read that as: no duty to accept the tender when accepting it would require such a contract. Confirm.
- The header has no fact for the landlord's general duty to offer a non-cash, non-EFT payment form (P01), or for fees on checks (P18). Both are left out.
- Exactly 3 whole months elapsed since the dishonor event (with a 3-month notice): whether still "not exceeding three months".
- Whole months elapsed equal to the stated period (e.g. 2 of 2): whether still in the period.
- A notice stating a period longer than 3 months: whether cash-only is allowed within the first 3 months.
- Earlier acknowledgment, no agreement that it covers several payments, and landlord does not require one each payment.
- Earlier acknowledgment with both an agreement that one suffices and a landlord demand for one per payment.
-/

/-!
## Points a checker marked as unclear or missing

- An earlier acknowledgment covers a later payment when the landlord does not require one for each payment (P13/P14). That is a fair reading of 'may require'.
- statedCashPeriodMonths = 0 with monthsSinceDishonorEvent = 0 allows cash-only. That is a degenerate edge.
- monthsSinceDishonorEvent counts whole months. A payment 3 months and 20 days after the dishonor shows as 3 and is treated as inside the cash-only period, but P03 limits the period to 'not exceeding three months'. The facts cannot express the partial month.
- The baseline rule in P01 (allow at least one non-cash, non-EFT form), the no-check-fee rule in P18, the EFT definition in P20, mutual agreement in P21 and the waiver ban in P22 are not modeled.
-/

namespace CaliforniaLaw.CIV.S1947_3

/-- A prior failed payment by the tenant (P02). -/
inductive DishonorEvent where
  /-- Neither of the two events below happened. -/
  | none
  /-- The tenant tried to pay with a check drawn on insufficient funds. -/
  | insufficientFundsCheck
  /-- The tenant instructed the drawee to stop payment on a check, draft or order. -/
  | stopPayment
  deriving DecidableEq, Repr

/-- One rent or security-deposit payment situation. -/
structure Case where
  /-- Prior failed payment by the tenant to this landlord or agent (P02). -/
  dishonorEvent : DishonorEvent := DishonorEvent.none
  /-- Whole months elapsed between that prior event and the payment now due (P03). -/
  monthsSinceDishonorEvent : Nat := 0
  /-- The landlord gave the tenant a written notice stating that the payment instrument was
      dishonored and that the tenant must pay in cash for a landlord-determined period (P04).
      True whatever length of period the notice states. -/
  cashNoticeGivenInWriting : Bool := false
  /-- A copy of the dishonored instrument was attached to that notice (P04). -/
  dishonoredInstrumentCopyAttached : Bool := false
  /-- The cash-only period, in months, stated in the notice (P03, P04). -/
  statedCashPeriodMonths : Nat := 0
  /-- Requiring cash changes the terms of the lease (P05). -/
  cashRequirementChangesLeaseTerms : Bool := false
  /-- The notice complies with Civil Code Section 827 (decided by that section) (P05). Only
      matters if cashRequirementChangesLeaseTerms is true. -/
  noticeComplies827 : Bool := false
  /-- The rent is being tendered by a third party rather than the tenant (P06). -/
  tenderedByThirdParty : Bool := false
  /-- With THIS payment the third party gave the landlord a signed acknowledgment (P07). -/
  thirdPartyAckGivenForThisPayment : Bool := false
  /-- A signed acknowledgment was given earlier with a previous payment (P14). -/
  thirdPartyAckGivenEarlier : Bool := false
  /-- That acknowledgment states the third party is not currently a tenant of the premises (P07). -/
  ackStatesNotATenant : Bool := true
  /-- That acknowledgment states that accepting the payment creates no new tenancy with the third
      party (P07). -/
  ackStatesNoNewTenancy : Bool := true
  /-- The landlord requires an acknowledgment for each rent payment (P13). -/
  landlordRequiresAckEachPayment : Bool := false
  /-- Landlord and third party agreed one acknowledgment suffices for several payments (P14). -/
  agreedOneAckCoversMultiplePayments : Bool := false
  /-- The tender comes after the period stated in Code of Civil Procedure 1161(2) (pay-or-quit
      notice period) has expired (P17). -/
  tenderAfterPayOrQuitPeriodExpired : Bool := false
  /-- Accepting the tender would require the landlord to enter a contract in connection with a
      federal, state or local housing assistance program (P15). -/
  requiresHousingAssistanceContract : Bool := false
  deriving DecidableEq, Repr

/-- True if the landlord or agent may demand or require cash as the exclusive form of payment for
    this payment: the tenant had a dishonor event, the cash-only period (at most 3 months after the
    event, and no longer than the stated period) still runs, the written notice with the attached
    instrument copy was given, and, if the cash rule changes the lease, Section 827 is satisfied
    (P02-P05). It does NOT cover mutual agreements (P21) or fees. -/
/- P02: "if the tenant has previously attempted to pay ... with a check drawn on insufficient funds
   or the tenant has instructed the drawee to stop payment" (either event is enough).
   P03: "only for a period not exceeding three months following an attempt to pay ..."
   Reading: the period is min(stated period, 3) months; "not exceeding" is inclusive, so a payment
   with elapsed whole months <= that period is still inside it. A stated period above 3 is capped at 3.
   P04: "the landlord shall give the tenant a written notice ... and attach a copy of the dishonored
   instrument to the notice."
   P05: "The notice shall comply with Section 827 if demanding or requiring payment in cash
   constitutes a change in the terms of the lease." -/
def cashOnlyAllowed (c : Case) : Bool :=
  let hadEvent : Bool := c.dishonorEvent != DishonorEvent.none
  let allowedMonths : Nat := min c.statedCashPeriodMonths 3
  let periodRuns : Bool := decide (c.monthsSinceDishonorEvent ≤ allowedMonths)
  let noticeOk : Bool := c.cashNoticeGivenInWriting && c.dishonoredInstrumentCopyAttached
  let leaseOk : Bool := !c.cashRequirementChangesLeaseTerms || c.noticeComplies827
  hadEvent && periodRuns && noticeOk && leaseOk

/-- True if the landlord or agent is required to accept rent tendered by a third party: there is a
    third-party tender, a signed acknowledgment (with both statements) covers this payment, the tender
    is not after the CCP 1161(2) period, and no housing-assistance contract is required (P06-P17).
    It does NOT cover due dates or the landlord's right to terminate a tenancy. -/
/- P06: "a landlord ... shall allow a tenant to pay rent through a third party."
   P07: "not required to accept the rent payment tendered by a third party unless the third party has
   provided ... a signed acknowledgment stating that they are not currently a tenant of the premises
   ... and that acceptance of the rent payment does not create a new tenancy with the third party."
   P08: failure to provide it "shall void the obligation ... to accept".
   P13: "may require a signed acknowledgment for each rent payment made by the third party."
   P14: "the third party may agree that one acknowledgment shall be sufficient for ... more than one
   rent payment".
   Reading: an earlier acknowledgment covers this payment if they agreed so, or if the landlord does
   not require one for each payment.
   P15: "Nothing in this paragraph shall be construed to require a landlord ... to enter into a
   contract in connection with a ... housing assistance program".
   P17: "...require a landlord ... to accept tender of rent beyond the expiration of the period stated
   in paragraph (2) of Section 1161". -/
def mustAcceptThirdPartyRent (c : Case) : Bool :=
  let bothStatements : Bool := c.ackStatesNotATenant && c.ackStatesNoNewTenancy
  let earlierCovers : Bool :=
    c.thirdPartyAckGivenEarlier &&
      (c.agreedOneAckCoversMultiplePayments || !c.landlordRequiresAckEachPayment)
  let ackCovers : Bool := c.thirdPartyAckGivenForThisPayment || earlierCovers
  c.tenderedByThirdParty && ackCovers && bothStatements &&
    !c.tenderAfterPayOrQuitPeriodExpired && !c.requiresHousingAssistanceContract

def baseCash : Case :=
  { dishonorEvent := DishonorEvent.insufficientFundsCheck
    monthsSinceDishonorEvent := 1
    cashNoticeGivenInWriting := true
    dishonoredInstrumentCopyAttached := true
    statedCashPeriodMonths := 3 }

def baseThird : Case :=
  { tenderedByThirdParty := true, thirdPartyAckGivenForThisPayment := true }

#guard cashOnlyAllowed baseCash = true
#guard cashOnlyAllowed { baseCash with monthsSinceDishonorEvent := 3 } = true
#guard cashOnlyAllowed { baseCash with monthsSinceDishonorEvent := 4 } = false
#guard cashOnlyAllowed { baseCash with statedCashPeriodMonths := 6, monthsSinceDishonorEvent := 3 } = true
#guard cashOnlyAllowed { baseCash with statedCashPeriodMonths := 6, monthsSinceDishonorEvent := 4 } = false
#guard cashOnlyAllowed { baseCash with statedCashPeriodMonths := 1, monthsSinceDishonorEvent := 2 } = false
#guard cashOnlyAllowed { baseCash with dishonorEvent := DishonorEvent.stopPayment } = true
#guard cashOnlyAllowed { baseCash with dishonorEvent := DishonorEvent.none } = false
#guard cashOnlyAllowed { baseCash with dishonoredInstrumentCopyAttached := false } = false
#guard cashOnlyAllowed { baseCash with cashNoticeGivenInWriting := false } = false
#guard cashOnlyAllowed { baseCash with cashRequirementChangesLeaseTerms := true } = false
#guard cashOnlyAllowed { baseCash with cashRequirementChangesLeaseTerms := true, noticeComplies827 := true } = true
#guard mustAcceptThirdPartyRent baseThird = true
#guard mustAcceptThirdPartyRent { baseThird with thirdPartyAckGivenForThisPayment := false } = false
#guard mustAcceptThirdPartyRent { baseThird with ackStatesNotATenant := false } = false
#guard mustAcceptThirdPartyRent { baseThird with ackStatesNoNewTenancy := false } = false
#guard mustAcceptThirdPartyRent { baseThird with tenderAfterPayOrQuitPeriodExpired := true } = false
#guard mustAcceptThirdPartyRent { baseThird with requiresHousingAssistanceContract := true } = false
#guard mustAcceptThirdPartyRent { baseThird with tenderedByThirdParty := false } = false
#guard mustAcceptThirdPartyRent { baseThird with thirdPartyAckGivenForThisPayment := false, thirdPartyAckGivenEarlier := true, landlordRequiresAckEachPayment := true } = false
#guard mustAcceptThirdPartyRent { baseThird with thirdPartyAckGivenForThisPayment := false, thirdPartyAckGivenEarlier := true, landlordRequiresAckEachPayment := true, agreedOneAckCoversMultiplePayments := true } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- NSF check, 1 month in, 3-month notice (P02 P03 P04): all conditions met within period
#guard (cashOnlyAllowed {dishonorEvent := DishonorEvent.insufficientFundsCheck, monthsSinceDishonorEvent := 1, cashNoticeGivenInWriting := true, dishonoredInstrumentCopyAttached := true, statedCashPeriodMonths := 3} == true)

-- stop payment, 1 month in (P02 P03 P04): stop payment also triggers
#guard (cashOnlyAllowed {dishonorEvent := DishonorEvent.stopPayment, monthsSinceDishonorEvent := 1, cashNoticeGivenInWriting := true, dishonoredInstrumentCopyAttached := true, statedCashPeriodMonths := 3} == true)

-- no dishonor event (P01 P02): no trigger
#guard (cashOnlyAllowed {dishonorEvent := DishonorEvent.none, monthsSinceDishonorEvent := 1, cashNoticeGivenInWriting := true, dishonoredInstrumentCopyAttached := true, statedCashPeriodMonths := 3} == false)

-- no written notice (P04): notice required
#guard (cashOnlyAllowed {dishonorEvent := DishonorEvent.insufficientFundsCheck, monthsSinceDishonorEvent := 1, cashNoticeGivenInWriting := false, dishonoredInstrumentCopyAttached := true, statedCashPeriodMonths := 3} == false)

-- copy not attached (P04): copy must be attached
#guard (cashOnlyAllowed {dishonorEvent := DishonorEvent.insufficientFundsCheck, monthsSinceDishonorEvent := 1, cashNoticeGivenInWriting := true, dishonoredInstrumentCopyAttached := false, statedCashPeriodMonths := 3} == false)

-- lease change without 827 (P05): must comply with 827
#guard (cashOnlyAllowed {dishonorEvent := DishonorEvent.insufficientFundsCheck, monthsSinceDishonorEvent := 1, cashNoticeGivenInWriting := true, dishonoredInstrumentCopyAttached := true, statedCashPeriodMonths := 3, cashRequirementChangesLeaseTerms := true, noticeComplies827 := false} == false)

-- lease change with 827 (P05): 827 satisfied
#guard (cashOnlyAllowed {dishonorEvent := DishonorEvent.insufficientFundsCheck, monthsSinceDishonorEvent := 1, cashNoticeGivenInWriting := true, dishonoredInstrumentCopyAttached := true, statedCashPeriodMonths := 3, cashRequirementChangesLeaseTerms := true, noticeComplies827 := true} == true)

-- 4 months after event (P03): beyond three months
#guard (cashOnlyAllowed {dishonorEvent := DishonorEvent.insufficientFundsCheck, monthsSinceDishonorEvent := 4, cashNoticeGivenInWriting := true, dishonoredInstrumentCopyAttached := true, statedCashPeriodMonths := 3} == false)

-- past the stated period (P04): landlord's stated 1-month period has run
#guard (cashOnlyAllowed {dishonorEvent := DishonorEvent.insufficientFundsCheck, monthsSinceDishonorEvent := 2, cashNoticeGivenInWriting := true, dishonoredInstrumentCopyAttached := true, statedCashPeriodMonths := 1} == false)

-- 0 months in, 1-month notice (P03 P04): within stated period
#guard (cashOnlyAllowed {dishonorEvent := DishonorEvent.stopPayment, monthsSinceDishonorEvent := 0, cashNoticeGivenInWriting := true, dishonoredInstrumentCopyAttached := true, statedCashPeriodMonths := 1} == true)

-- third party with ack for this payment (P06 P07): signed ack with both statements
#guard (mustAcceptThirdPartyRent {tenderedByThirdParty := true, thirdPartyAckGivenForThisPayment := true} == true)

-- third party, no ack (P07 P08): no ack voids duty
#guard (mustAcceptThirdPartyRent {tenderedByThirdParty := true} == false)

-- ack lacks not-a-tenant statement (P07): both statements required
#guard (mustAcceptThirdPartyRent {tenderedByThirdParty := true, thirdPartyAckGivenForThisPayment := true, ackStatesNotATenant := false} == false)

-- ack lacks no-new-tenancy statement (P07): both statements required
#guard (mustAcceptThirdPartyRent {tenderedByThirdParty := true, thirdPartyAckGivenForThisPayment := true, ackStatesNoNewTenancy := false} == false)

-- after pay-or-quit period (P17): no duty to accept after CCP 1161(2) period
#guard (mustAcceptThirdPartyRent {tenderedByThirdParty := true, thirdPartyAckGivenForThisPayment := true, tenderAfterPayOrQuitPeriodExpired := true} == false)

-- would require housing-assistance contract (P15): no duty to enter such a contract
#guard (mustAcceptThirdPartyRent {tenderedByThirdParty := true, thirdPartyAckGivenForThisPayment := true, requiresHousingAssistanceContract := true} == false)

-- tenant pays, not third party (P06): no third-party tender
#guard (mustAcceptThirdPartyRent {tenderedByThirdParty := false, thirdPartyAckGivenForThisPayment := true} == false)

-- earlier ack, agreed to cover many payments (P14): agreed one ack suffices
#guard (mustAcceptThirdPartyRent {tenderedByThirdParty := true, thirdPartyAckGivenEarlier := true, agreedOneAckCoversMultiplePayments := true} == true)

-- earlier ack, landlord requires one each payment (P13): no ack for this payment
#guard (mustAcceptThirdPartyRent {tenderedByThirdParty := true, thirdPartyAckGivenEarlier := true, landlordRequiresAckEachPayment := true} == false)

end CaliforniaLaw.CIV.S1947_3
