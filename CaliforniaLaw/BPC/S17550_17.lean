/-!
# Business and Professions Code § 17550.17

Status: **passed**

## The law

Stats. 2006, Ch. 628, Sec. 4 (SB 263, 2005-06 session). In force from 2007-01-01.

**P01** (a) This section does not apply to sellers of travel who are exempt from the requirements of Section 17550.15 pursuant to Section 17550.16.

**P02** (b) Upon payment in full by the passenger for air or sea transportation and any related services with a credit card or with cash, the seller of travel shall issue and deliver the ticket or voucher to the passenger or his or her designated agent within 72 hours.

**P03** (c) Upon
payment in full by the passenger for air or sea transportation and any related services with a check, the seller of travel shall issue and deliver the ticket or voucher to the passenger or his or her designated agent within 72 hours of the earlier of the following:

**P04** (1) The time the passenger’s payment is credited to the seller of travel’s account.

**P05** (2) The expiration of the maximum hold period specified in Section 10.190405 of Title 10 of the California Code of Regulations.

**P06** (d) Tickets, vouchers, or receipts shall be deemed to have been delivered if they have been turned over to an independent third-party delivery service or the United States Postal Service for regular delivery.

**P07** (e) If the seller of travel is unable to issue tickets or vouchers upon
payment as set forth in subdivisions (b) and (c), the seller of travel may comply with this section by taking either of the following actions:

**P08** (1) Timely forwarding to the air or sea carrier or provider of travel services, the portion of the sum paid by the passenger that is required by the air or sea carrier or provider of travel services from the seller of travel in order to provide the transportation or services purchased by that passenger and sending to the passenger within five business days of the date of the purchase or before the date of the passenger’s departure, whichever occurs first, a receipt describing the transportation and services that were purchased.

**P09** The seller of travel may not offset or reduce the amount forwarded by any amounts due or claimed in connection with any other transaction.

**P10** (2) Complying with Sections 17550.13, 17550.14, and 17550.15.

**P11** (f) There is no violation of this section if compliance with this section was rendered impossible as a direct result of an unforeseen condition beyond the control of the seller of travel, and the seller of travel complied with this section or made restitution to the passenger within 30 days after the transportation or travel services purchased by the passenger were not provided.

**P12** (g) For purposes of this section, “72 hours” means three business days as defined in Section 9 of the Civil Code.
-/

/-!
## Choices made where the text is open

- "72 hours means three business days": I count the payment day as day 0 and allow delivery up to and including day 3. Whether the count starts the next business day is a person's call.
- For a check, the "earlier of" credit time and hold-expiry: if the check has not been credited I use the hold-expiry day. Then three business days are added.
- (e)(1) receipt time: "within five business days ... or before the date of departure, whichever occurs first". I require receipt day at most 5 and strictly before the departure day.
- (e) applies only if the seller was "unable to issue"; I do not accept the alternatives otherwise.
- (e)(1) "timely forwarding" is one given yes/no fact; the section does not say what is timely.
- (f): I read the 30 days as counted from the day the services were not provided, and require both the unforeseen-condition fact and compliance or restitution within 30 days (inclusive). Whether (f) also excuses a seller that never complied with (b)-(c) at all is unclear; I treat "none" as no defence.
- (f): whether the 30 days start from when services were not provided or when the delivery was due is unclear; I follow the header field.
- Header gap: no field for the date of payment relative to a non-business day or for whether a hold period applies to non-check payments; none is needed on the plain reading.
- (d): the header's delivery day already includes turnover to a carrier or the Postal Service; I do not separately check "regular delivery".
- Receipt sent on the departure day itself (before day 5): whether "before the date of the passenger's departure" is met.
- Unable to issue and forwarded on time, but receipt never sent while ticket later delivered: whether late ticket delivery alone can satisfy the section.
-/

/-!
## Points a checker marked as unclear or missing

- P11 'within 30 days' is read as calendar days, with day 30 on time; fair.
- The departure date is a business-day index; a departure on a non-business day cannot be placed exactly, which can matter for P08 'before the date of the passenger's departure'.
- P08 counts five business days from 'the date of the purchase'; the model counts from the payment day, and these may differ.
-/

namespace CaliforniaLaw.BPC.S17550_17

/-- How the passenger paid in full (P02, P03). -/
inductive PaymentMethod where
  /-- Paid by credit card (P02). -/
  | creditCard
  /-- Paid in cash (P02). -/
  | cash
  /-- Paid by check (P03). -/
  | check
  deriving DecidableEq, Repr

/-- One sale of air or sea transportation by a seller of travel. All "business day" counts are business days (as defined in Civil Code section 9) counted from the day of payment, where 0 is the payment day itself (P12). -/
structure Case where
  /-- The seller of travel is exempt from Section 17550.15 under Section 17550.16, so this section does not apply (P01). -/
  exemptUnder17550_16 : Bool := false
  /-- The passenger has paid in full for air or sea transportation and any related services (P02, P03). -/
  paidInFull : Bool := true
  /-- Method of the payment in full (P02, P03). -/
  paymentMethod : PaymentMethod := PaymentMethod.creditCard
  /-- For a check payment: business day on which the payment was credited to the seller's account; none if not yet credited (P04). -/
  checkCreditedBusinessDay : Option Nat := none
  /-- For a check payment: business day on which the maximum hold period in 10 CCR 10.190405 expires (P05). Its length is not given in this section; take it as a fact. -/
  holdPeriodExpiryBusinessDay : Nat := 0
  /-- Business day on which the ticket or voucher was delivered to the passenger or designated agent, or turned over to an independent third-party delivery service or the U.S. Postal Service for regular delivery (P06); none if never. -/
  ticketDeliveredBusinessDay : Option Nat := none
  /-- The seller was unable to issue tickets or vouchers upon payment (P07). -/
  unableToIssue : Bool := false
  /-- The seller timely forwarded to the carrier or provider the portion of the sum it requires from the seller to provide the transportation or services (P08). -/
  forwardedRequiredPortionTimely : Bool := false
  /-- The seller reduced the amount forwarded by amounts due or claimed on any other transaction (P09). -/
  forwardedAmountOffsetForOtherTransactions : Bool := false
  /-- Business day on which a receipt describing the transportation and services was sent to the passenger; none if never sent (P08). -/
  receiptSentBusinessDay : Option Nat := none
  /-- Business day of the passenger's departure, counted from the payment day (P08). -/
  departureBusinessDay : Nat := 1000
  /-- The seller complied with Sections 17550.13, 17550.14 and 17550.15. Decided by those sections; one yes/no field (P10). -/
  compliedWith17550_13_14_15 : Bool := false
  /-- Compliance was rendered impossible as a direct result of an unforeseen condition beyond the seller's control (P11). -/
  impossibleDueToUnforeseenCondition : Bool := false
  /-- Calendar days after the transportation or travel services were not provided until the seller complied with this section or made restitution to the passenger; none if it never did (P11). -/
  daysFromNonprovisionToComplianceOrRestitution : Option Nat := none
  deriving DecidableEq, Repr

-- Helper: last business day for delivery.
-- (b) cash or card: "within 72 hours" = three business days (g) of payment.
-- (c) check: "within 72 hours of the earlier of" the day the payment is credited (1) and the day
--     the maximum hold period expires (2). If not yet credited, only (2) can be the earlier one.
def deliveryDeadlineDay (c : Case) : Nat :=
  match c.paymentMethod with
  | PaymentMethod.check =>
      (match c.checkCreditedBusinessDay with
       | some d => Nat.min d c.holdPeriodExpiryBusinessDay
       | none => c.holdPeriodExpiryBusinessDay) + 3
  | PaymentMethod.creditCard => 3
  | PaymentMethod.cash => 3

-- Helper: ticket or voucher delivered on or before the deadline ((d) deems turnover to a
-- carrier service or the Postal Service to be delivery; the header fact already includes it).
def deliveredInTime (c : Case) : Bool :=
  match c.ticketDeliveredBusinessDay with
  | some d => decide (d ≤ deliveryDeadlineDay c)
  | none => false

-- Helper for (e)(1): forwarding is timely, no offset (P09), and a receipt was sent "within five
-- business days of the date of the purchase or before the date of the passenger's departure,
-- whichever occurs first".
def receiptRouteOk (c : Case) : Bool :=
  c.forwardedRequiredPortionTimely && !c.forwardedAmountOffsetForOtherTransactions
  && (match c.receiptSentBusinessDay with
      | some r => decide (r ≤ 5) && decide (r < c.departureBusinessDay)
      | none => false)

-- Helper for (e): "If the seller of travel is unable to issue tickets or vouchers ..., the seller
-- of travel may comply with this section by taking either of the following actions: (1) ... (2)".
def alternativeOk (c : Case) : Bool :=
  c.unableToIssue && (receiptRouteOk c || c.compliedWith17550_13_14_15)

-- Helper for (f): "no violation ... if compliance ... was rendered impossible as a direct result
-- of an unforeseen condition beyond the control of the seller of travel, and the seller of
-- travel complied with this section or made restitution ... within 30 days".
def impossibilityDefence (c : Case) : Bool :=
  c.impossibleDueToUnforeseenCondition
  && (match c.daysFromNonprovisionToComplianceOrRestitution with
      | some n => decide (n ≤ 30)
      | none => false)

/-- True if the seller of travel violates this section on these facts. Does NOT cover penalties, other sections' duties, or whether the other sections cited were complied with beyond the one yes/no field. -/
-- (a) "This section does not apply to sellers of travel who are exempt ..."
-- (b), (c) duty arises "upon payment in full"; deliver "within 72 hours".
-- A violation is a failure of timely delivery that is not excused by (e) or (f).
def violatesSection (c : Case) : Bool :=
  !c.exemptUnder17550_16 && c.paidInFull
  && !(deliveredInTime c) && !(alternativeOk c) && !(impossibilityDefence c)

#guard violatesSection { ticketDeliveredBusinessDay := some 3 } == false
#guard violatesSection { ticketDeliveredBusinessDay := some 4 } == true
#guard violatesSection { ticketDeliveredBusinessDay := some 0, paymentMethod := PaymentMethod.cash } == false
#guard violatesSection { paymentMethod := PaymentMethod.cash, ticketDeliveredBusinessDay := some 4 } == true
#guard violatesSection {} == true
#guard violatesSection { exemptUnder17550_16 := true } == false
#guard violatesSection { paidInFull := false } == false
#guard violatesSection { paymentMethod := PaymentMethod.check, checkCreditedBusinessDay := some 2, holdPeriodExpiryBusinessDay := 5, ticketDeliveredBusinessDay := some 5 } == false
#guard violatesSection { paymentMethod := PaymentMethod.check, checkCreditedBusinessDay := some 2, holdPeriodExpiryBusinessDay := 5, ticketDeliveredBusinessDay := some 6 } == true
#guard violatesSection { paymentMethod := PaymentMethod.check, checkCreditedBusinessDay := some 6, holdPeriodExpiryBusinessDay := 4, ticketDeliveredBusinessDay := some 7 } == false
#guard violatesSection { paymentMethod := PaymentMethod.check, checkCreditedBusinessDay := some 6, holdPeriodExpiryBusinessDay := 4, ticketDeliveredBusinessDay := some 8 } == true
#guard violatesSection { paymentMethod := PaymentMethod.check, holdPeriodExpiryBusinessDay := 4, ticketDeliveredBusinessDay := some 7 } == false
#guard violatesSection { unableToIssue := true, forwardedRequiredPortionTimely := true, receiptSentBusinessDay := some 5 } == false
#guard violatesSection { unableToIssue := true, forwardedRequiredPortionTimely := true, receiptSentBusinessDay := some 6 } == true
#guard violatesSection { unableToIssue := true, forwardedRequiredPortionTimely := true, receiptSentBusinessDay := some 3, departureBusinessDay := 3 } == true
#guard violatesSection { unableToIssue := true, forwardedRequiredPortionTimely := true, receiptSentBusinessDay := some 2, departureBusinessDay := 3 } == false
#guard violatesSection { unableToIssue := true, forwardedRequiredPortionTimely := true, forwardedAmountOffsetForOtherTransactions := true, receiptSentBusinessDay := some 2 } == true
#guard violatesSection { unableToIssue := true, compliedWith17550_13_14_15 := true } == false
#guard violatesSection { unableToIssue := false, compliedWith17550_13_14_15 := true } == true
#guard violatesSection { impossibleDueToUnforeseenCondition := true, daysFromNonprovisionToComplianceOrRestitution := some 30 } == false
#guard violatesSection { impossibleDueToUnforeseenCondition := true, daysFromNonprovisionToComplianceOrRestitution := some 31 } == true
#guard violatesSection { impossibleDueToUnforeseenCondition := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- credit card, delivered business day 3 (P02 P12): within three business days
#guard (violatesSection {paymentMethod := PaymentMethod.creditCard, ticketDeliveredBusinessDay := some 3} == false)

-- credit card, delivered business day 4 (P02 P12): past three business days
#guard (violatesSection {paymentMethod := PaymentMethod.creditCard, ticketDeliveredBusinessDay := some 4} == true)

-- credit card, never delivered (P02): no delivery
#guard (violatesSection {paymentMethod := PaymentMethod.creditCard, ticketDeliveredBusinessDay := (none : Option Nat)} == true)

-- cash, delivered same day (P02): within 72 hours
#guard (violatesSection {paymentMethod := PaymentMethod.cash, ticketDeliveredBusinessDay := some 0} == false)

-- cash, delivered day 2 (P02): within 72 hours
#guard (violatesSection {paymentMethod := PaymentMethod.cash, ticketDeliveredBusinessDay := some 2} == false)

-- exempt seller, never delivered (P01): section does not apply
#guard (violatesSection {exemptUnder17550_16 := true, ticketDeliveredBusinessDay := (none : Option Nat)} == false)

-- not paid in full (P02 P03): duty arises on payment in full
#guard (violatesSection {paidInFull := false, ticketDeliveredBusinessDay := (none : Option Nat)} == false)

-- check credited day 2, hold expires 5, delivered 5 (P03 P04 P05): earlier is day 2; 2+3=5
#guard (violatesSection {paymentMethod := PaymentMethod.check, checkCreditedBusinessDay := some 2, holdPeriodExpiryBusinessDay := 5, ticketDeliveredBusinessDay := some 5} == false)

-- check credited day 2, hold expires 5, delivered 6 (P03 P04 P05): deadline day 5
#guard (violatesSection {paymentMethod := PaymentMethod.check, checkCreditedBusinessDay := some 2, holdPeriodExpiryBusinessDay := 5, ticketDeliveredBusinessDay := some 6} == true)

-- check not credited, hold expires 4, delivered 7 (P03 P05): 4+3=7
#guard (violatesSection {paymentMethod := PaymentMethod.check, checkCreditedBusinessDay := (none : Option Nat), holdPeriodExpiryBusinessDay := 4, ticketDeliveredBusinessDay := some 7} == false)

-- check not credited, hold expires 4, delivered 8 (P03 P05): deadline day 7
#guard (violatesSection {paymentMethod := PaymentMethod.check, checkCreditedBusinessDay := (none : Option Nat), holdPeriodExpiryBusinessDay := 4, ticketDeliveredBusinessDay := some 8} == true)

-- check credited day 6 after hold expiry 4, delivered 8 (P03 P04 P05): earlier is 4; deadline 7
#guard (violatesSection {paymentMethod := PaymentMethod.check, checkCreditedBusinessDay := some 6, holdPeriodExpiryBusinessDay := 4, ticketDeliveredBusinessDay := some 8} == true)

-- check credited day 6 after hold expiry 4, delivered 7 (P03 P04 P05): deadline 7
#guard (violatesSection {paymentMethod := PaymentMethod.check, checkCreditedBusinessDay := some 6, holdPeriodExpiryBusinessDay := 4, ticketDeliveredBusinessDay := some 7} == false)

-- unable to issue, forwarded, receipt day 5 (P07 P08): within five business days
#guard (violatesSection {unableToIssue := true, forwardedRequiredPortionTimely := true, receiptSentBusinessDay := some 5} == false)

-- unable to issue, forwarded, receipt day 6 (P07 P08): past five business days
#guard (violatesSection {unableToIssue := true, forwardedRequiredPortionTimely := true, receiptSentBusinessDay := some 6} == true)

-- unable to issue, forwarded, receipt before departure on day 3 (P08): before departure, within five days
#guard (violatesSection {unableToIssue := true, forwardedRequiredPortionTimely := true, receiptSentBusinessDay := some 2, departureBusinessDay := 3} == false)

-- unable to issue, receipt day 4 but departure day 3 (P08): departure occurs first
#guard (violatesSection {unableToIssue := true, forwardedRequiredPortionTimely := true, receiptSentBusinessDay := some 4, departureBusinessDay := 3} == true)

-- unable to issue, forwarded amount offset (P08 P09): offset not allowed
#guard (violatesSection {unableToIssue := true, forwardedRequiredPortionTimely := true, forwardedAmountOffsetForOtherTransactions := true, receiptSentBusinessDay := some 2} == true)

-- unable to issue, not forwarded (P08): forwarding required
#guard (violatesSection {unableToIssue := true, forwardedRequiredPortionTimely := false, receiptSentBusinessDay := some 2} == true)

-- unable to issue, complied with 17550.13-.15 (P07 P10): (e)(2)
#guard (violatesSection {unableToIssue := true, compliedWith17550_13_14_15 := true} == false)

-- able to issue, relies on 17550.13-.15 only (P02 P07 P10): (e) only when unable to issue
#guard (violatesSection {unableToIssue := false, compliedWith17550_13_14_15 := true, ticketDeliveredBusinessDay := (none : Option Nat)} == true)

-- impossible, restitution day 30 (P11): within 30 days
#guard (violatesSection {impossibleDueToUnforeseenCondition := true, daysFromNonprovisionToComplianceOrRestitution := some 30} == false)

-- impossible, restitution day 31 (P11): over 30 days
#guard (violatesSection {impossibleDueToUnforeseenCondition := true, daysFromNonprovisionToComplianceOrRestitution := some 31} == true)

-- impossible, never restituted (P11): both conditions needed
#guard (violatesSection {impossibleDueToUnforeseenCondition := true, daysFromNonprovisionToComplianceOrRestitution := (none : Option Nat)} == true)

end CaliforniaLaw.BPC.S17550_17
