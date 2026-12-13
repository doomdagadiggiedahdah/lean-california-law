/-!
# Civil Code § 1951.7

Status: **passed**

## The law

Stats. 2008, Ch. 179, Sec. 32 (SB 1498, 2007-08 session). In force from 2009-01-01.

**P01** (a) As used in this section, “advance payment” means moneys paid to the lessor of real property as prepayment of rent, or as a deposit to secure faithful performance of the terms of the lease, or another payment that is the substantial equivalent of either of these.

**P02** A payment that is not in excess of the amount of one month’s rent is not an advance payment for purposes of this section.

**P03** (b) The notice provided by subdivision (c) is required to be given only if all of the
following apply:

**P04** (1) The lessee has made an advance payment.

**P05** (2) The lease is terminated pursuant to Section 1951.2.

**P06** (3) The lessee has made a request, in writing, to the lessor that he or she be given notice under subdivision (c).

**P07** (c) Upon the initial reletting of the property, the lessor shall send a written notice to the lessee stating that the property has been relet, the name and address of the new lessee, and the length of the new lease and the amount of the rent.

**P08** The notice shall be delivered to the lessee personally, or be sent by regular mail to the lessee at the address shown on the request, not later than 30 days after the new lessee takes possession of the property.

**P09** Notice is not required if the amount of the rent due and unpaid at the time
of termination exceeds the amount of the advance payment.
-/

/-!
## Choices made where the text is open

- P07: the notice is due "upon the initial reletting". noticeRequired follows the header and does not test propertyRelet, so it says the notice is required once the four conditions hold. Should it also need the property to have been relet?
- P09: "exceeds" read strictly: unpaid rent equal to the advance payment still requires notice.
- P08: the 30 days are counted as new-lessee possession day plus 30, inclusive of that last day; mailing vs. delivery date is not distinguished.
- P03 "only if all of the following apply": read as necessary conditions; whether they are also sufficient (given P07, P09) is as modelled.
- Whether noticeRequired should be 0 when the property has not yet been relet (notice arises "upon the initial reletting").
-/

/-!
## Points a checker marked as unclear or missing

- noticeRequired does not check that the initial reletting has happened (P07 'upon the initial reletting'); P03 lists only the three conditions, so treating reletting as the timing trigger rather than a condition is a fair reading.
- the advance payment may consist of several payments (prepaid rent plus deposit); the model has a single paymentCents and compares it to one month's rent, so how separate payments aggregate is left to the input.
-/

namespace CaliforniaLaw.CIV.S1951_7

/-- Facts about a lease termination and reletting (CIV 1951.7). Money is in cents, days are day numbers on one running count. -/
structure Case where
  /-- Amount the lessee paid the lessor as prepayment of rent, a deposit to secure performance, or the substantial equivalent, in cents (P01). -/
  paymentCents : Nat := 0
  /-- One month's rent under the lease, in cents (P02). A payment not above this is not an advance payment. -/
  monthlyRentCents : Nat := 0
  /-- True if the lease was terminated pursuant to Section 1951.2 (P05). -/
  terminatedUnder1951_2 : Bool := false
  /-- True if the lessee made a written request to the lessor for notice under subdivision (c) (P06). -/
  lesseeRequestedInWriting : Bool := false
  /-- Rent due and unpaid at the time of termination, in cents (P09). -/
  unpaidRentAtTerminationCents : Nat := 0
  /-- True if the property has been relet (the initial reletting has occurred) (P07). -/
  propertyRelet : Bool := false
  /-- Day number on which the new lessee takes possession (P08). -/
  newLesseePossessionDay : Nat := 0
  deriving DecidableEq, Repr

/-- Whether the lessor must send the reletting notice: 1 yes, 0 no. Requires an advance payment (more than one month's rent), termination under 1951.2, a written request, and that unpaid rent at termination does not exceed the advance payment. It does NOT cover notice contents. -/
-- P01/P02: "advance payment" means moneys paid ... "A payment that is not in excess of the amount of one month's rent is not an advance payment"
-- P03-P06: notice required "only if all of the following apply": advance payment made; lease terminated under 1951.2; written request.
-- P09: "Notice is not required if the amount of the rent due and unpaid at the time of termination exceeds the amount of the advance payment."
-- Whether the property has been relet is not tested (the header lists only the four conditions).
def noticeRequired (c : Case) : Nat :=
  if decide (c.paymentCents > c.monthlyRentCents) && c.terminatedUnder1951_2
      && c.lesseeRequestedInWriting
      && !(decide (c.unpaidRentAtTerminationCents > c.paymentCents)) then 1 else 0

/-- The last day number on which the notice may be delivered or mailed, which is 30 days after the new lessee takes possession. It gives that day even if notice is not required. -/
-- P08: "not later than 30 days after the new lessee takes possession of the property."
def noticeLatestDay (c : Case) : Nat := c.newLesseePossessionDay + 30

#guard noticeRequired {} = 0
#guard noticeRequired { paymentCents := 1000, monthlyRentCents := 1000, terminatedUnder1951_2 := true, lesseeRequestedInWriting := true } = 0
#guard noticeRequired { paymentCents := 1001, monthlyRentCents := 1000, terminatedUnder1951_2 := true, lesseeRequestedInWriting := true } = 1
#guard noticeRequired { paymentCents := 1001, monthlyRentCents := 1000, terminatedUnder1951_2 := false, lesseeRequestedInWriting := true } = 0
#guard noticeRequired { paymentCents := 1001, monthlyRentCents := 1000, terminatedUnder1951_2 := true, lesseeRequestedInWriting := false } = 0
#guard noticeRequired { paymentCents := 1500, monthlyRentCents := 1000, terminatedUnder1951_2 := true, lesseeRequestedInWriting := true, unpaidRentAtTerminationCents := 1500 } = 1
#guard noticeRequired { paymentCents := 1500, monthlyRentCents := 1000, terminatedUnder1951_2 := true, lesseeRequestedInWriting := true, unpaidRentAtTerminationCents := 1501 } = 0
#guard noticeRequired { paymentCents := 1500, monthlyRentCents := 1000, terminatedUnder1951_2 := true, lesseeRequestedInWriting := true, unpaidRentAtTerminationCents := 1499 } = 1
#guard noticeLatestDay { newLesseePossessionDay := 100 } = 130
#guard noticeLatestDay {} = 30

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions met (P01 P03 P04 P05 P06): advance payment, 1951.2, written request
#guard (noticeRequired {paymentCents := 200000, monthlyRentCents := 100000, terminatedUnder1951_2 := true, lesseeRequestedInWriting := true, propertyRelet := true, newLesseePossessionDay := 100} == 1)

-- payment equals one month (P02): not in excess of one month's rent
#guard (noticeRequired {paymentCents := 100000, monthlyRentCents := 100000, terminatedUnder1951_2 := true, lesseeRequestedInWriting := true, propertyRelet := true} == 0)

-- payment one cent over a month (P02): in excess of one month
#guard (noticeRequired {paymentCents := 100001, monthlyRentCents := 100000, terminatedUnder1951_2 := true, lesseeRequestedInWriting := true, propertyRelet := true} == 1)

-- payment one cent under a month (P02): not an advance payment
#guard (noticeRequired {paymentCents := 99999, monthlyRentCents := 100000, terminatedUnder1951_2 := true, lesseeRequestedInWriting := true, propertyRelet := true} == 0)

-- not terminated under 1951.2 (P05): condition (2)
#guard (noticeRequired {paymentCents := 200000, monthlyRentCents := 100000, terminatedUnder1951_2 := false, lesseeRequestedInWriting := true, propertyRelet := true} == 0)

-- no written request (P06): condition (3)
#guard (noticeRequired {paymentCents := 200000, monthlyRentCents := 100000, terminatedUnder1951_2 := true, lesseeRequestedInWriting := false, propertyRelet := true} == 0)

-- unpaid rent equals advance (P09): does not exceed
#guard (noticeRequired {paymentCents := 200000, monthlyRentCents := 100000, terminatedUnder1951_2 := true, lesseeRequestedInWriting := true, propertyRelet := true, unpaidRentAtTerminationCents := 200000} == 1)

-- unpaid rent one cent over advance (P09): exceeds advance payment
#guard (noticeRequired {paymentCents := 200000, monthlyRentCents := 100000, terminatedUnder1951_2 := true, lesseeRequestedInWriting := true, propertyRelet := true, unpaidRentAtTerminationCents := 200001} == 0)

-- unpaid rent one cent under advance (P09): does not exceed
#guard (noticeRequired {paymentCents := 200000, monthlyRentCents := 100000, terminatedUnder1951_2 := true, lesseeRequestedInWriting := true, propertyRelet := true, unpaidRentAtTerminationCents := 199999} == 1)

-- small payment and large arrears (P02 P09): no advance payment and arrears exceed
#guard (noticeRequired {paymentCents := 100000, monthlyRentCents := 100000, terminatedUnder1951_2 := true, lesseeRequestedInWriting := true, propertyRelet := true, unpaidRentAtTerminationCents := 300000} == 0)

-- deadline day 100 (P08): 100 + 30
#guard (noticeLatestDay {paymentCents := 200000, monthlyRentCents := 100000, terminatedUnder1951_2 := true, lesseeRequestedInWriting := true, propertyRelet := true, newLesseePossessionDay := 100} == 130)

-- deadline day 0 (P08): 0 + 30
#guard (noticeLatestDay {newLesseePossessionDay := 0} == 30)

-- deadline when not required (P08): 45 + 30, given regardless
#guard (noticeLatestDay {newLesseePossessionDay := 45} == 75)

end CaliforniaLaw.CIV.S1951_7
