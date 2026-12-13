/-!
# Code of Civil Procedure § 1170.5

Status: **passed**

## The law

Stats. 1982, Ch. 1620, Sec. 2. In force from between 1982-01-01 and 1984-01-01 (exact day not in files).

**P01** (a) If the defendant appears pursuant to Section 1170, trial of the proceeding shall be held not later than the 20th day following the date that the request to set the time of the trial is made.

**P02** Judgment shall be entered thereon and, if the plaintiff prevails, a writ of execution shall be issued immediately by the court upon the request of the plaintiff.

**P03** (b) The court may extend the period for trial upon the agreement of all of the parties.

**P04** No other extension of the time for trial of an action under this chapter may be
granted unless the court, upon its own motion or on motion of any party, holds a hearing and renders a decision thereon as specified in subdivision (c).

**P05** (c) If trial is not held within the time specified in this section, the court, upon finding that there is a reasonable probability that the plaintiff will prevail in the action, shall determine the amount of damages, if any, to be suffered by the plaintiff by reason of the extension, and shall issue an order requiring the defendant to pay that amount into court as the rent would have otherwise become due and payable or into an escrow designated by the court for so long as the defendant remains in possession pending the termination of the action.

**P06** The determination of the amount of the payment shall be based on the plaintiff’s verified statement of the contract rent for rental payment, any verified objection thereto filed by the defendant, and the oral
or demonstrative evidence presented at the hearing.

**P07** The court’s determination of the amount of damages shall include consideration of any evidence, presented by the parties, embracing the issue of diminution of value or any set off permitted by law.

**P08** (d) If the defendant fails to make a payment ordered by the court, trial of the action shall be held within 15 days of the date payment was due.

**P09** (e) Any cost for administration of an escrow account pursuant to this section shall be recoverable by the prevailing party as part of any recoverable cost in the action.

**P10** (f) After trial of the action, the court shall determine the distribution of the payment made into court or the escrow designated by the court.

**P11** (g) Where payments into court or the escrow designated
by the court are made pursuant to this section, the court may order that the payments be invested in an insured interest-bearing account.

**P12** Interest on the account shall be allocated to the parties in the same proportions as the original funds are allocated.

**P13** (h) If any provision of this section or the application thereof to any person or circumstances is held invalid, such invalidity shall not affect other provisions or applications of the section which can be given effect without the invalid provision or application, and to this end the provisions of this section are severable.

**P14** (i) Nothing in this section shall be construed to abrogate or interfere with the precedence given to the trial of criminal cases over the trial of civil matters by Section 1050 of the Penal Code.
-/

/-!
## Choices made where the text is open

- P08: after a missed payment the deadline is missedPaymentDueDay + 15 even if that is later than the extended P01 deadline (per the header). Should it instead be the earlier of the two, or does it only apply once the P01 period has run?
- P01 "not later than the 20th day following" is read as requestDay + 20 (the 20th day itself is allowed).
- P03/P04: agreed and court-granted extensions are added together; the text does not say whether both can apply at once or how long an extension may be.
- P08 "within 15 days of the date payment was due" is read as dueDay + 15 inclusive.
- P14 (criminal trial precedence) may delay a civil trial but no header fact exists for it; not modelled.
-/

/-!
## Points a checker marked as unclear or missing

- When the defendant misses an ordered payment, the code replaces the deadline with dueDay + 15 instead of taking the earlier of that and the existing deadline. P08 sets a new deadline, and a missed payment can only arise after the original deadline has passed, so this is a fair reading.
- The code adds the agreed and court-granted extensions together. The text does not say how they combine.
- P03 says the court MAY extend upon agreement of all parties; agreement alone does not extend the period. The Case has no fact for whether the court actually granted the agreed extension, so agreedExtensionDays is added whenever the parties agree. A case where the parties agree but the court declines would get the wrong deadline.
- P02 (writ of execution), P05-P07 (damages/payment order and the reasonable-probability finding), P09-P12 (escrow costs, distribution, interest) and P14 are not modeled; the code only claims to compute the trial deadline.
-/

namespace CaliforniaLaw.CCP.S1170_5

/-- An unlawful detainer case where the defendant appeared under Section 1170. Days are counted as day numbers on one running calendar (day 0, 1, 2, ...). -/
structure Case where
  /-- Day number on which the request to set the time of trial was made (P01). -/
  requestDay : Nat := 0
  /-- All of the parties agreed to extend the trial period (P03). -/
  allPartiesAgreedExtension : Bool := false
  /-- Length in days of the agreed extension, added to the 20-day period; only used if all parties agreed (P03). -/
  agreedExtensionDays : Nat := 0
  /-- The court, on its own motion or a party's motion, held a hearing and decided to grant a further extension under subdivision (c) (P04). -/
  courtGrantedOtherExtension : Bool := false
  /-- Length in days of that court-granted extension, added to the 20-day period; only used if the court granted one (P04). -/
  courtExtensionDays : Nat := 0
  /-- The court ordered the defendant to pay damages into court or escrow under subdivision (c) and the defendant failed to make a payment (P08). -/
  defendantFailedOrderedPayment : Bool := false
  /-- Day number on which the missed payment was due; only used if the defendant failed a payment (P08). -/
  missedPaymentDueDay : Nat := 0
  deriving DecidableEq, Repr

/-- The last day number on which trial must be held. Base is requestDay + 20 (P01), plus any agreed extension (P03) and any court-granted extension after hearing (P04). If the defendant failed an ordered payment, trial must be held within 15 days of the payment due date, so in that case the answer is missedPaymentDueDay + 15 (P08). Does NOT cover criminal-trial precedence (P14), damages, or escrow amounts. -/
-- P01: "trial of the proceeding shall be held not later than the 20th day following the date that the
-- request to set the time of the trial is made."
-- P03: "The court may extend the period for trial upon the agreement of all of the parties."
-- P04: "No other extension ... may be granted unless the court ... holds a hearing and renders a decision
-- thereon as specified in subdivision (c)."
-- P08: "If the defendant fails to make a payment ordered by the court, trial of the action shall be held
-- within 15 days of the date payment was due."
-- Reading: extensions add up; a missed payment replaces the deadline with due day + 15 (as the header states).
def trialDeadlineDay (c : Case) : Nat :=
  if c.defendantFailedOrderedPayment then
    c.missedPaymentDueDay + 15
  else
    c.requestDay + 20
      + (if c.allPartiesAgreedExtension then c.agreedExtensionDays else 0)
      + (if c.courtGrantedOtherExtension then c.courtExtensionDays else 0)

#guard trialDeadlineDay {} = 20
#guard trialDeadlineDay { requestDay := 5 } = 25
#guard trialDeadlineDay { requestDay := 5, allPartiesAgreedExtension := true, agreedExtensionDays := 10 } = 35
#guard trialDeadlineDay { requestDay := 5, allPartiesAgreedExtension := false, agreedExtensionDays := 10 } = 25
#guard trialDeadlineDay { requestDay := 5, courtGrantedOtherExtension := true, courtExtensionDays := 7 } = 32
#guard trialDeadlineDay { requestDay := 5, courtGrantedOtherExtension := false, courtExtensionDays := 7 } = 25
#guard trialDeadlineDay { requestDay := 0, allPartiesAgreedExtension := true, agreedExtensionDays := 3, courtGrantedOtherExtension := true, courtExtensionDays := 4 } = 27
#guard trialDeadlineDay { requestDay := 5, defendantFailedOrderedPayment := true, missedPaymentDueDay := 40 } = 55
#guard trialDeadlineDay { defendantFailedOrderedPayment := true, missedPaymentDueDay := 0 } = 15
#guard trialDeadlineDay { requestDay := 100, defendantFailedOrderedPayment := false, missedPaymentDueDay := 40 } = 120

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- request day 0 (P01): not later than 20th day after request
#guard (trialDeadlineDay {requestDay := 0} == 20)

-- request day 10 (P01): 10 + 20
#guard (trialDeadlineDay {requestDay := 10} == 30)

-- request day 1 (P01): 1 + 20
#guard (trialDeadlineDay {requestDay := 1} == 21)

-- agreed extension 5 days (P01 P03): 10 + 20 + 5
#guard (trialDeadlineDay {requestDay := 10, allPartiesAgreedExtension := true, agreedExtensionDays := 5} == 35)

-- extension days without agreement ignored (P01 P03): extension needs agreement of all parties
#guard (trialDeadlineDay {requestDay := 10, allPartiesAgreedExtension := false, agreedExtensionDays := 5} == 30)

-- court extension after hearing 7 days (P01 P04): 10 + 20 + 7
#guard (trialDeadlineDay {requestDay := 10, courtGrantedOtherExtension := true, courtExtensionDays := 7} == 37)

-- court extension days without grant ignored (P01 P04): no other extension unless court holds hearing and decides
#guard (trialDeadlineDay {requestDay := 10, courtGrantedOtherExtension := false, courtExtensionDays := 7} == 30)

-- both extensions (P01 P03 P04): 10 + 20 + 5 + 7
#guard (trialDeadlineDay {requestDay := 10, allPartiesAgreedExtension := true, agreedExtensionDays := 5, courtGrantedOtherExtension := true, courtExtensionDays := 7} == 42)

-- agreed extension 0 days (P01 P03): 3 + 20 + 0
#guard (trialDeadlineDay {requestDay := 3, allPartiesAgreedExtension := true, agreedExtensionDays := 0} == 23)

-- missed payment due day 50 (P08): trial within 15 days of payment due date: 50 + 15
#guard (trialDeadlineDay {requestDay := 10, courtGrantedOtherExtension := true, courtExtensionDays := 30, defendantFailedOrderedPayment := true, missedPaymentDueDay := 50} == 65)

-- missed payment with agreed extension too (P03 P08): 30 + 15
#guard (trialDeadlineDay {requestDay := 0, allPartiesAgreedExtension := true, agreedExtensionDays := 40, defendantFailedOrderedPayment := true, missedPaymentDueDay := 30} == 45)

-- payment due day given but not missed (P01 P08): due day only used if defendant failed to pay
#guard (trialDeadlineDay {requestDay := 10, missedPaymentDueDay := 50} == 30)

-- missed payment due day 0 (P08): 0 + 15
#guard (trialDeadlineDay {defendantFailedOrderedPayment := true, missedPaymentDueDay := 0} == 15)

end CaliforniaLaw.CCP.S1170_5
