/-!
# Commercial Code § 8203

Status: **passed**

## The law

Stats. 1996, Ch. 497, Sec. 9 (SB 1591, 1995-96 session). In force from 1997-01-01.

**P01** After an act or event, other than a call that has been revoked, creating a right to immediate performance of the principal obligation represented by a certificated security or setting a date on or after which the security is to be presented or surrendered for redemption or exchange, a purchaser is charged with notice of any defect in its issue or defense of the issuer, if the act or event either:

**P02** (1) Requires the payment of money, the delivery of a certificated security, the registration of transfer of an uncertificated security, or any of them on presentation or surrender of the security certificate, the money or security is available on the date set for payment or exchange, and the purchaser takes the security more than one year after that date.

**P03** (2) Is not covered by paragraph (1) and the purchaser takes the security more than two years after the date set for surrender or presentation or the date on which performance became due.
-/

/-!
## Choices made where the text is open

- Paragraph (2) applies to an event "not covered by paragraph (1)". Is an event covered by (1) when it only has the payment and availability features, or only when the purchaser also took the security more than a year later? I chose the first: a purchase within one year of an event that requires payment and has money available is never charged, even if it is more than two years after.
- "More than one year after that date" is read as strictly after the same month and day one year later. A date of Feb 29 is compared field by field (year, month, day) with no special handling.
- The header has no fact for whether the purchaser had actual notice, took for value, or whether a defect exists. Those are not modelled.
- Event requires payment on surrender but the money/security was not available on the date, and purchase is more than two years later: "not covered by paragraph (1)" may mean the event is of a different type (so (2) does not apply, no notice) or that (1)'s conditions are not all met (so (2) applies, notice).
- Anniversaries starting on February 29 (what "one year after" means in a non-leap year).
-/

/-!
## Points a checker marked as unclear or missing

- P02/P03 — when an event requires payment on surrender but the money is NOT available on the date, the code treats it as 'not covered by paragraph (1)' and applies the two-year test. That is a fair reading of 'covered by paragraph (1)'.
- P02/P03 'more than one/two years after' is checked by adding years to the calendar date. A Feb 29 event date becomes Feb 29 of a non-leap year, which still compares correctly.
-/

namespace CaliforniaLaw.COM.S8203

/-- A calendar date. -/
structure CalDate where
  /-- Year. -/
  year : Nat := 2000
  /-- Month 1 to 12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about a purchase of a security after an act or event. -/
structure Case where
  /-- The security is certificated (P01). -/
  certificated : Bool := true
  /-- An act or event creates a right to immediate performance of the principal obligation or sets a date on or after which the security is to be presented or surrendered for redemption or exchange (P01). -/
  eventOccurred : Bool := false
  /-- The event is a call that has been revoked (P01). -/
  callRevoked : Bool := false
  /-- The event requires payment of money, delivery of a certificated security, or registration of transfer of an uncertificated security, or any of them, on presentation or surrender of the certificate (P02). -/
  requiresPaymentOnSurrender : Bool := false
  /-- The money or security is available on the date set for payment or exchange (P02). -/
  moneyAvailableOnDate : Bool := false
  /-- Date set for payment, exchange, surrender or presentation, or date on which performance became due (P02, P03). -/
  eventDate : CalDate := {}
  /-- Date on which the purchaser takes the security (P02, P03). -/
  purchaseDate : CalDate := {}
  deriving DecidableEq, Repr

/-- a is strictly later than b. -/
def gtDate (a b : CalDate) : Bool :=
  decide (a.year > b.year) ||
  (decide (a.year = b.year) &&
    (decide (a.month > b.month) ||
      (decide (a.month = b.month) && decide (a.day > b.day))))

/-- The purchase is more than n years after the event date. -/
def afterYears (purchase event : CalDate) (n : Nat) : Bool :=
  gtDate purchase { event with year := event.year + n }

/-- Whether the purchaser is charged with notice of any defect in the security's issue or defense of the issuer: true if paragraph (1) (more than one year after the date) or paragraph (2) (more than two years) applies. Does not say whether the defect or defense exists. -/
/- P01: "After an act or event, other than a call that has been revoked, creating a right to immediate performance ...
   a purchaser is charged with notice of any defect in its issue or defense of the issuer, if the act or event either:"
   P02: "(1) Requires the payment of money ... the money or security is available on the date set for payment or exchange,
   and the purchaser takes the security more than one year after that date."
   P03: "(2) Is not covered by paragraph (1) and the purchaser takes the security more than two years after ..."
   Reading: an event is "covered by (1)" when it requires payment on surrender and the money is available; then only the
   one-year test applies. Otherwise the two-year test applies. -/
def purchaserChargedWithNotice (c : Case) : Bool :=
  if c.certificated && c.eventOccurred && !c.callRevoked then
    if c.requiresPaymentOnSurrender && c.moneyAvailableOnDate then
      afterYears c.purchaseDate c.eventDate 1
    else
      afterYears c.purchaseDate c.eventDate 2
  else false

def goodEvent : Case :=
  { eventOccurred := true, requiresPaymentOnSurrender := true, moneyAvailableOnDate := true,
    eventDate := { year := 2000 } }

#guard purchaserChargedWithNotice { goodEvent with purchaseDate := { year := 2001 } } == false
#guard purchaserChargedWithNotice { goodEvent with purchaseDate := { year := 2001, day := 2 } } == true
#guard purchaserChargedWithNotice { goodEvent with purchaseDate := { year := 2000, month := 12, day := 31 } } == false
#guard purchaserChargedWithNotice { goodEvent with moneyAvailableOnDate := false, purchaseDate := { year := 2001, day := 2 } } == false
#guard purchaserChargedWithNotice { goodEvent with moneyAvailableOnDate := false, purchaseDate := { year := 2002 } } == false
#guard purchaserChargedWithNotice { goodEvent with moneyAvailableOnDate := false, purchaseDate := { year := 2002, day := 2 } } == true
#guard purchaserChargedWithNotice { goodEvent with requiresPaymentOnSurrender := false, purchaseDate := { year := 2002, month := 2 } } == true
#guard purchaserChargedWithNotice { goodEvent with callRevoked := true, purchaseDate := { year := 2010 } } == false
#guard purchaserChargedWithNotice { goodEvent with eventOccurred := false, purchaseDate := { year := 2010 } } == false
#guard purchaserChargedWithNotice { goodEvent with certificated := false, purchaseDate := { year := 2010 } } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- p1 exactly one year (P01 P02): must be more than one year
#guard (purchaserChargedWithNotice {eventOccurred := true, requiresPaymentOnSurrender := true, moneyAvailableOnDate := true, eventDate := {year := 2000, month := 3, day := 15}, purchaseDate := {year := 2001, month := 3, day := 15}} == false)

-- p1 one year and a day (P01 P02): more than one year after
#guard (purchaserChargedWithNotice {eventOccurred := true, requiresPaymentOnSurrender := true, moneyAvailableOnDate := true, eventDate := {year := 2000, month := 3, day := 15}, purchaseDate := {year := 2001, month := 3, day := 16}} == true)

-- p1 one day short (P02): less than one year
#guard (purchaserChargedWithNotice {eventOccurred := true, requiresPaymentOnSurrender := true, moneyAvailableOnDate := true, eventDate := {year := 2000, month := 3, day := 15}, purchaseDate := {year := 2001, month := 3, day := 14}} == false)

-- p1 18 months (P02 P03): more than one year after
#guard (purchaserChargedWithNotice {eventOccurred := true, requiresPaymentOnSurrender := true, moneyAvailableOnDate := true, eventDate := {year := 2000, month := 3, day := 15}, purchaseDate := {year := 2001, month := 9, day := 15}} == true)

-- p1 three years (P02): more than one year
#guard (purchaserChargedWithNotice {eventOccurred := true, requiresPaymentOnSurrender := true, moneyAvailableOnDate := true, eventDate := {year := 2000, month := 3, day := 15}, purchaseDate := {year := 2003, month := 3, day := 15}} == true)

-- revoked call (P01): revoked call excluded
#guard (purchaserChargedWithNotice {eventOccurred := true, callRevoked := true, requiresPaymentOnSurrender := true, moneyAvailableOnDate := true, eventDate := {year := 2000, month := 3, day := 15}, purchaseDate := {year := 2003, month := 3, day := 15}} == false)

-- no event (P01): requires an act or event
#guard (purchaserChargedWithNotice {eventOccurred := false, eventDate := {year := 2000, month := 3, day := 15}, purchaseDate := {year := 2005, month := 3, day := 15}} == false)

-- uncertificated (P01): section covers certificated securities
#guard (purchaserChargedWithNotice {certificated := false, eventOccurred := true, requiresPaymentOnSurrender := true, moneyAvailableOnDate := true, eventDate := {year := 2000, month := 3, day := 15}, purchaseDate := {year := 2003, month := 3, day := 15}} == false)

-- p2 exactly two years (P03): must be more than two years
#guard (purchaserChargedWithNotice {eventOccurred := true, requiresPaymentOnSurrender := false, eventDate := {year := 2000, month := 3, day := 15}, purchaseDate := {year := 2002, month := 3, day := 15}} == false)

-- p2 two years and a day (P03): more than two years
#guard (purchaserChargedWithNotice {eventOccurred := true, requiresPaymentOnSurrender := false, eventDate := {year := 2000, month := 3, day := 15}, purchaseDate := {year := 2002, month := 3, day := 16}} == true)

-- p2 one day short (P03): under two years
#guard (purchaserChargedWithNotice {eventOccurred := true, requiresPaymentOnSurrender := false, eventDate := {year := 2000, month := 3, day := 15}, purchaseDate := {year := 2002, month := 3, day := 14}} == false)

-- p2 18 months (P03): one-year rule does not apply to (2)
#guard (purchaserChargedWithNotice {eventOccurred := true, requiresPaymentOnSurrender := false, eventDate := {year := 2000, month := 3, day := 15}, purchaseDate := {year := 2001, month := 9, day := 15}} == false)

-- p2 revoked call (P01 P03): revoked call excluded
#guard (purchaserChargedWithNotice {eventOccurred := true, callRevoked := true, requiresPaymentOnSurrender := false, eventDate := {year := 2000, month := 3, day := 15}, purchaseDate := {year := 2004, month := 3, day := 15}} == false)

-- money not available, 18 months (P02 P03): (1) fails for availability; (2) needs more than two years
#guard (purchaserChargedWithNotice {eventOccurred := true, requiresPaymentOnSurrender := true, moneyAvailableOnDate := false, eventDate := {year := 2000, month := 3, day := 15}, purchaseDate := {year := 2001, month := 9, day := 15}} == false)

-- purchase before event date (P02): not after the date
#guard (purchaserChargedWithNotice {eventOccurred := true, requiresPaymentOnSurrender := true, moneyAvailableOnDate := true, eventDate := {year := 2000, month := 3, day := 15}, purchaseDate := {year := 1999, month := 3, day := 15}} == false)

-- year boundary p1 (P02): more than one year after
#guard (purchaserChargedWithNotice {eventOccurred := true, requiresPaymentOnSurrender := true, moneyAvailableOnDate := true, eventDate := {year := 2000, month := 12, day := 31}, purchaseDate := {year := 2002, month := 1, day := 1}} == true)

end CaliforniaLaw.COM.S8203
