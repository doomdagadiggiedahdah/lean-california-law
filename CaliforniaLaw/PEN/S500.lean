/-!
# Penal Code § 500

Status: **passed**

## The law

Stats. 2011, Ch. 15, Sec. 377 (AB 109, 2011-12 session). In force from 2011-10-01.

**P01** (a) Any person who receives money for the actual or purported purpose of transmitting the same or its equivalent to foreign countries as specified in Section 1800.5 of the Financial Code who fails to do at least one of the following acts unless otherwise instructed by the customer is guilty of a misdemeanor or felony as set forth in subdivision (b):

**P02** (1) Forward the money as
represented to the customer within 10 days of receipt of the funds.

**P03** (2) Give instructions within 10 days of receipt of the customer’s funds, committing equivalent funds to the person designated by the customer.

**P04** (3) Refund to the customer any money not forwarded as represented within 10 days of the customer’s written request for a refund pursuant to subdivision (a) of Section 1810.5 of the Financial Code.

**P05** (b) (1) If the total value of the funds received from the customer is less than nine hundred fifty dollars ($950), the offense set forth in subdivision (a) is punishable by imprisonment in a county jail not exceeding one year or by a fine not exceeding one thousand dollars ($1,000), or by both that imprisonment and fine.

**P06** (2) If the
total value of the money received from the customer is nine hundred fifty dollars ($950) or more, or if the total value of all moneys received by the person from different customers is nine hundred fifty dollars ($950) or more, and the receipts were part of a common scheme or plan, the offense set forth in subdivision (a) is punishable by imprisonment pursuant to subdivision (h) of Section 1170 for 16 months, two, or three years, by a fine not exceeding ten thousand dollars ($10,000), or by both that imprisonment and fine.
-/

/-!
## Choices made where the text is open

- "Fails to do at least one of the following acts" could mean failing any single act, or failing all three. The plainest sensible reading (and the header's) is that doing any one of the three avoids the offense. Please confirm.
- "Unless otherwise instructed by the customer" may attach only to the acts or to the whole offense. It is modelled as removing the offense entirely.
- "Within 10 days" is read as day 10 inclusive.
- Subdivision (a) says "misdemeanor or felony", but (b) fixes the category by amount. Only the amount is used.
- The all-customers $950 limb needs the common scheme. The customer's own $950 limb does not. Please confirm.
- Refund (3) counts only if there was a written request. When none was made, that act cannot be done.
- No written refund request and money neither forwarded nor instructed within 10 days: whether failing the refund act (never triggered) counts as failing it.
- Refund made without a written request: whether it counts as doing act (3).
- Single customer $950 or more without a common scheme: "and the receipts were part of a common scheme or plan" may attach to both clauses or only the multi-customer clause.
-/

/-!
## Points a checker marked as unclear or missing

- If no written refund request was ever made, act (3) cannot be performed, and the code still finds an offense when (1) and (2) fail. Reading 'fails to do at least one' as 'does none of the three' supports that, but it is debatable.
- A refund made without any written request (refundedAfterDays set, refundRequestedInWriting false) does not count as act (3). The text ties (3) to a written request, so the code's reading is fair, though arguably harsh.
- 'and the receipts were part of a common scheme or plan' is attached only to the all-customers limb. That is the natural reading.
-/

namespace CaliforniaLaw.PEN.S500

/-- Result of the offense analysis (P01, P05, P06). -/
inductive Punishment where
  /-- No offense under (a). -/
  | noOffense
  /-- Under $950: county jail up to one year and/or fine up to $1,000 (P05). -/
  | countyJailMisdemeanor
  /-- $950 or more: Section 1170(h) imprisonment 16 months, 2 or 3 years and/or fine up to $10,000 (P06). -/
  | felony1170h
  deriving DecidableEq, Repr

/-- Facts about one person who received money for transmission abroad. -/
structure Case where
  /-- The person received money for the actual or purported purpose of transmitting it or its equivalent to foreign countries as specified in Financial Code 1800.5 (P01). Decided by that section. -/
  receivedMoneyForForeignTransmission : Bool := false
  /-- The customer instructed otherwise (P01 "unless otherwise instructed by the customer"). -/
  customerInstructedOtherwise : Bool := false
  /-- Days after receipt of the funds when the money was forwarded as represented; none if never (P02). -/
  forwardedAfterDays : Option Nat := none
  /-- Days after receipt of the funds when instructions were given committing equivalent funds to the person the customer designated; none if never (P03). -/
  instructionsGivenAfterDays : Option Nat := none
  /-- The customer made a written request for a refund under Financial Code 1810.5(a) (P04). -/
  refundRequestedInWriting : Bool := false
  /-- Days after that written request when unforwarded money was refunded; none if never (P04). -/
  refundedAfterDays : Option Nat := none
  /-- Total value received from this customer, in cents (P05, P06). -/
  fundsFromCustomerCents : Nat := 0
  /-- Total value of all moneys received by the person from different customers, in cents, including this customer (P06). -/
  fundsFromAllCustomersCents : Nat := 0
  /-- The receipts from different customers were part of a common scheme or plan (P06). -/
  commonSchemeOrPlan : Bool := false
  deriving DecidableEq, Repr

/-- Helper: an event happened, and within `n` days (inclusive). -/
def withinDays (o : Option Nat) (n : Nat) : Bool :=
  match o with
  | some d => decide (d ≤ n)
  | none => false

/-- Helper: at least one of the three acts of (a)(1)-(3) was done in time.
"(1) Forward the money as represented to the customer within 10 days of receipt of the funds.
(2) Give instructions within 10 days of receipt of the customer's funds ...
(3) Refund to the customer any money not forwarded as represented within 10 days of the customer's written request for a refund"
"Within 10 days" is read as 10 days or fewer. A refund counts only if a written request was made. -/
def didAct (c : Case) : Bool :=
  withinDays c.forwardedAfterDays 10
  || withinDays c.instructionsGivenAfterDays 10
  || (c.refundRequestedInWriting && withinDays c.refundedAfterDays 10)

/-- The punishment category for the person under P01 to P06. `noOffense` if the person did at least one of
the three acts, or the customer instructed otherwise, or the section does not cover them. Does NOT give
the exact sentence or fine chosen by a court. -/
/- "(a) Any person who receives money for the actual or purported purpose of transmitting the same ... who fails to do at least one of the
   following acts unless otherwise instructed by the customer is guilty of a misdemeanor or felony as set forth in subdivision (b)"
   "(b)(1) If the total value of the funds received from the customer is less than ... ($950), ... county jail ..."
   "(2) If the total value of the money received from the customer is ... ($950) or more, or if the total value of all moneys received by
   the person from different customers is ... ($950) or more, and the receipts were part of a common scheme or plan, ... subdivision (h) of Section 1170"
   Reading: "fails to do at least one" = does none of the three (as the header says). "and the receipts were part of a common
   scheme" attaches only to the all-customers limb. Amounts in cents: $950 = 95000. -/
def punishment (c : Case) : Punishment :=
  if !c.receivedMoneyForForeignTransmission || c.customerInstructedOtherwise || didAct c then
    Punishment.noOffense
  else if decide (95000 ≤ c.fundsFromCustomerCents)
      || (decide (95000 ≤ c.fundsFromAllCustomersCents) && c.commonSchemeOrPlan) then
    Punishment.felony1170h
  else
    Punishment.countyJailMisdemeanor

def testBase : Case := { receivedMoneyForForeignTransmission := true }

#guard punishment { } = Punishment.noOffense
#guard punishment testBase = Punishment.countyJailMisdemeanor
#guard punishment { testBase with fundsFromCustomerCents := 94999 } = Punishment.countyJailMisdemeanor
#guard punishment { testBase with fundsFromCustomerCents := 95000 } = Punishment.felony1170h
#guard punishment { testBase with fundsFromCustomerCents := 10000, fundsFromAllCustomersCents := 95000, commonSchemeOrPlan := true } = Punishment.felony1170h
#guard punishment { testBase with fundsFromCustomerCents := 10000, fundsFromAllCustomersCents := 95000 } = Punishment.countyJailMisdemeanor
#guard punishment { testBase with fundsFromCustomerCents := 10000, fundsFromAllCustomersCents := 94999, commonSchemeOrPlan := true } = Punishment.countyJailMisdemeanor
#guard punishment { testBase with forwardedAfterDays := some 10 } = Punishment.noOffense
#guard punishment { testBase with forwardedAfterDays := some 11 } = Punishment.countyJailMisdemeanor
#guard punishment { testBase with instructionsGivenAfterDays := some 10, fundsFromCustomerCents := 200000 } = Punishment.noOffense
#guard punishment { testBase with refundedAfterDays := some 3 } = Punishment.countyJailMisdemeanor
#guard punishment { testBase with refundRequestedInWriting := true, refundedAfterDays := some 10 } = Punishment.noOffense
#guard punishment { testBase with refundRequestedInWriting := true, refundedAfterDays := some 11 } = Punishment.countyJailMisdemeanor
#guard punishment { testBase with customerInstructedOtherwise := true, fundsFromCustomerCents := 200000 } = Punishment.noOffense

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- did not receive for transmission (P01): section covers only such receivers
#guard (punishment {receivedMoneyForForeignTransmission := false, refundRequestedInWriting := true, fundsFromCustomerCents := 50000, fundsFromAllCustomersCents := 50000} == Punishment.noOffense)

-- nothing done, $500 (P01 P05): failed all acts, under $950
#guard (punishment {receivedMoneyForForeignTransmission := true, refundRequestedInWriting := true, fundsFromCustomerCents := 50000, fundsFromAllCustomersCents := 50000} == Punishment.countyJailMisdemeanor)

-- customer instructed otherwise (P01): unless otherwise instructed
#guard (punishment {receivedMoneyForForeignTransmission := true, customerInstructedOtherwise := true, refundRequestedInWriting := true, fundsFromCustomerCents := 50000, fundsFromAllCustomersCents := 50000} == Punishment.noOffense)

-- forwarded on day 10 (P02): within 10 days
#guard (punishment {receivedMoneyForForeignTransmission := true, forwardedAfterDays := some 10, refundRequestedInWriting := true, fundsFromCustomerCents := 50000, fundsFromAllCustomersCents := 50000} == Punishment.noOffense)

-- forwarded on day 11 (P02 P05): late forwarding
#guard (punishment {receivedMoneyForForeignTransmission := true, forwardedAfterDays := some 11, refundRequestedInWriting := true, fundsFromCustomerCents := 50000, fundsFromAllCustomersCents := 50000} == Punishment.countyJailMisdemeanor)

-- instructions on day 10 (P03): within 10 days
#guard (punishment {receivedMoneyForForeignTransmission := true, instructionsGivenAfterDays := some 10, refundRequestedInWriting := true, fundsFromCustomerCents := 50000, fundsFromAllCustomersCents := 50000} == Punishment.noOffense)

-- instructions on day 11 (P03 P05): late
#guard (punishment {receivedMoneyForForeignTransmission := true, instructionsGivenAfterDays := some 11, refundRequestedInWriting := true, fundsFromCustomerCents := 50000, fundsFromAllCustomersCents := 50000} == Punishment.countyJailMisdemeanor)

-- refund on day 10 after request (P04): within 10 days of request
#guard (punishment {receivedMoneyForForeignTransmission := true, refundRequestedInWriting := true, refundedAfterDays := some 10, fundsFromCustomerCents := 50000, fundsFromAllCustomersCents := 50000} == Punishment.noOffense)

-- refund on day 11 after request (P04 P05): late refund
#guard (punishment {receivedMoneyForForeignTransmission := true, refundRequestedInWriting := true, refundedAfterDays := some 11, fundsFromCustomerCents := 50000, fundsFromAllCustomersCents := 50000} == Punishment.countyJailMisdemeanor)

-- late forward but timely instructions (P02 P03): one act suffices
#guard (punishment {receivedMoneyForForeignTransmission := true, forwardedAfterDays := some 20, instructionsGivenAfterDays := some 3, refundRequestedInWriting := true, fundsFromCustomerCents := 200000, fundsFromAllCustomersCents := 200000, commonSchemeOrPlan := true} == Punishment.noOffense)

-- $949.99 single customer (P05): less than $950
#guard (punishment {receivedMoneyForForeignTransmission := true, refundRequestedInWriting := true, fundsFromCustomerCents := 94999, fundsFromAllCustomersCents := 94999} == Punishment.countyJailMisdemeanor)

-- $950 exactly, scheme (P06): $950 or more
#guard (punishment {receivedMoneyForForeignTransmission := true, refundRequestedInWriting := true, fundsFromCustomerCents := 95000, fundsFromAllCustomersCents := 95000, commonSchemeOrPlan := true} == Punishment.felony1170h)

-- $950.01, scheme (P06): over $950
#guard (punishment {receivedMoneyForForeignTransmission := true, refundRequestedInWriting := true, fundsFromCustomerCents := 95001, fundsFromAllCustomersCents := 95001, commonSchemeOrPlan := true} == Punishment.felony1170h)

-- aggregate $950 with scheme (P06): all customers $950 or more, common scheme
#guard (punishment {receivedMoneyForForeignTransmission := true, refundRequestedInWriting := true, fundsFromCustomerCents := 50000, fundsFromAllCustomersCents := 95000, commonSchemeOrPlan := true} == Punishment.felony1170h)

-- aggregate $949.99 with scheme (P05 P06): aggregate under $950
#guard (punishment {receivedMoneyForForeignTransmission := true, refundRequestedInWriting := true, fundsFromCustomerCents := 50000, fundsFromAllCustomersCents := 94999, commonSchemeOrPlan := true} == Punishment.countyJailMisdemeanor)

-- aggregate $2000 without scheme (P05 P06): no common scheme, customer under $950
#guard (punishment {receivedMoneyForForeignTransmission := true, refundRequestedInWriting := true, fundsFromCustomerCents := 50000, fundsFromAllCustomersCents := 200000, commonSchemeOrPlan := false} == Punishment.countyJailMisdemeanor)

-- large sum forwarded day 0 (P02): forwarded in time
#guard (punishment {receivedMoneyForForeignTransmission := true, forwardedAfterDays := some 0, fundsFromCustomerCents := 500000, fundsFromAllCustomersCents := 500000, commonSchemeOrPlan := true} == Punishment.noOffense)

end CaliforniaLaw.PEN.S500
