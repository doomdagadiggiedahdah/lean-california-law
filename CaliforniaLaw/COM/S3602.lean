/-!
# Commercial Code § 3602

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 6 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** (a) Subject to subdivision (b), an instrument is paid to the extent payment is made (1) by or on behalf of a party obliged to pay the instrument, and (2) to a person entitled to enforce the instrument.

**P02** To the extent of the payment, the obligation of the party obliged to pay the instrument is discharged even though payment is made with knowledge of a claim to the instrument under Section 3306 by another person.

**P03** (b) The obligation of a party to pay the instrument is not discharged
under subdivision (a) if either of the following applies:

**P04** (1) A claim to the instrument under Section 3306 is enforceable against the party receiving payment and (A) payment is made with knowledge by the payor that payment is prohibited by injunction or similar process of a court of competent jurisdiction, or (B) in the case of an instrument other than a cashier’s check, teller’s check, or certified check, the party making payment accepted, from the person having a claim to the instrument, indemnity against loss resulting from refusal to pay the person entitled to enforce the instrument.

**P05** (2) The person making payment knows that the instrument is a stolen instrument and pays a person it knows is in wrongful possession of the instrument.
-/

/-!
## Choices made where the text is open

- P04(B) says "the party making payment" accepted indemnity; the header field is the payor. I treated them as the same person.
- "To the extent payment is made" is read as discharge equal to the amount paid, capped at the amount due. Is overpayment handled elsewhere?
- P04's "(A) ... or (B)" is read as: claim enforceable AND (A OR B). Should the "claim enforceable" condition apply to (B) only?
- The header has no fact for the payor knowing the claim is enforceable; P02 knowledge of a claim alone does not block discharge.
- Payment larger than the amount due: whether the discharge equals the full payment or is capped at the amount owed is not stated.
-/

/-!
## Points a checker marked as unclear or missing

- The code caps discharge at amountDueCents. The section says discharge is 'to the extent of the payment' and does not mention a cap, but an obligation cannot be discharged beyond what is owed, so the cap is a fair reading.
- 'by or on behalf of' and 'from the person having a claim' (indemnity source) are each collapsed into one Bool, so the model cannot show indemnity that came from someone other than the claimant.
-/

namespace CaliforniaLaw.COM.S3602

/-- Kind of instrument (P04). -/
inductive InstrumentKind where
  /-- Cashier's check, teller's check, or certified check. -/
  | cashiersTellersCertified
  /-- Any other instrument. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about a payment on an instrument (P01-P05). -/
structure Case where
  /-- Amount owed on the instrument, in cents. -/
  amountDueCents : Nat := 0
  /-- Amount actually paid, in cents (P01). -/
  amountPaidCents : Nat := 0
  /-- Payment made by or on behalf of a party obliged to pay (P01). -/
  paidByObligedParty : Bool := true
  /-- Payment made to a person entitled to enforce the instrument (P01). -/
  paidToPersonEntitledToEnforce : Bool := true
  /-- Payor knew of a claim to the instrument under Section 3306 (P02). -/
  payorKnewOfClaim : Bool := false
  /-- A claim under Section 3306 is enforceable against the party receiving payment (P04). -/
  claimEnforceableAgainstRecipient : Bool := false
  /-- Payor knew payment was prohibited by an injunction or similar court process (P04 A). -/
  payorKnewInjunction : Bool := false
  /-- Kind of instrument (P04 B). -/
  kind : InstrumentKind := .other
  /-- The payor accepted indemnity against loss from refusing to pay, from the person having the claim (P04 B). -/
  indemnityAccepted : Bool := false
  /-- The payor knows the instrument is stolen (P05). -/
  payorKnowsStolen : Bool := false
  /-- The payor pays a person it knows is in wrongful possession (P05). -/
  paidPersonKnownWrongfulPossessor : Bool := false
  deriving DecidableEq, Repr

/-- Amount in cents by which the paying party's obligation is discharged (P01-P05); 0 if not discharged. Does NOT cover other parties' obligations. -/
-- (a) "an instrument is paid to the extent payment is made (1) by or on behalf of a
-- party obliged to pay the instrument, and (2) to a person entitled to enforce the
-- instrument. To the extent of the payment, the obligation ... is discharged even
-- though payment is made with knowledge of a claim to the instrument under Section
-- 3306 by another person." (so payorKnewOfClaim alone changes nothing)
-- (b) "not discharged ... if either: (1) A claim ... is enforceable against the party
-- receiving payment and (A) payment is made with knowledge ... that payment is
-- prohibited by injunction ..., or (B) in the case of an instrument other than a
-- cashier's check, teller's check, or certified check, the party making payment
-- accepted ... indemnity ...; (2) The person making payment knows that the instrument
-- is a stolen instrument and pays a person it knows is in wrongful possession".
-- Reading: "and (A) or (B)" means claim enforceable AND (A OR B). Discharge is the
-- amount paid, capped at the amount due (cannot discharge more than is owed).
def dischargedCents (c : Case) : Nat :=
  let blockedB1 := c.claimEnforceableAgainstRecipient
    && (c.payorKnewInjunction || (c.kind == InstrumentKind.other && c.indemnityAccepted))
  let blockedB2 := c.payorKnowsStolen && c.paidPersonKnownWrongfulPossessor
  if c.paidByObligedParty && c.paidToPersonEntitledToEnforce && !blockedB1 && !blockedB2 then
    Nat.min c.amountPaidCents c.amountDueCents
  else
    0

#guard dischargedCents { amountDueCents := 1000, amountPaidCents := 1000 } == 1000
#guard dischargedCents { amountDueCents := 1000, amountPaidCents := 400 } == 400
#guard dischargedCents { amountDueCents := 1000, amountPaidCents := 1001 } == 1000
#guard dischargedCents { amountDueCents := 1000, amountPaidCents := 0 } == 0
#guard dischargedCents { amountDueCents := 1000, amountPaidCents := 1000, paidByObligedParty := false } == 0
#guard dischargedCents { amountDueCents := 1000, amountPaidCents := 1000, paidToPersonEntitledToEnforce := false } == 0
#guard dischargedCents { amountDueCents := 1000, amountPaidCents := 1000, payorKnewOfClaim := true } == 1000
#guard dischargedCents { amountDueCents := 1000, amountPaidCents := 1000, claimEnforceableAgainstRecipient := true } == 1000
#guard dischargedCents { amountDueCents := 1000, amountPaidCents := 1000, claimEnforceableAgainstRecipient := true, payorKnewInjunction := true } == 0
#guard dischargedCents { amountDueCents := 1000, amountPaidCents := 1000, payorKnewInjunction := true } == 1000
#guard dischargedCents { amountDueCents := 1000, amountPaidCents := 1000, claimEnforceableAgainstRecipient := true, indemnityAccepted := true } == 0
#guard dischargedCents { amountDueCents := 1000, amountPaidCents := 1000, claimEnforceableAgainstRecipient := true, indemnityAccepted := true, kind := .cashiersTellersCertified } == 1000
#guard dischargedCents { amountDueCents := 1000, amountPaidCents := 1000, payorKnowsStolen := true, paidPersonKnownWrongfulPossessor := true } == 0
#guard dischargedCents { amountDueCents := 1000, amountPaidCents := 1000, payorKnowsStolen := true } == 1000
#guard dischargedCents { amountDueCents := 1000, amountPaidCents := 1000, paidPersonKnownWrongfulPossessor := true } == 1000

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- full payment by obliged party to holder (P01 P02): paid by obliged party to person entitled to enforce; discharged to extent of payment
#guard (dischargedCents {amountDueCents := 10000, amountPaidCents := 10000} == 10000)

-- partial payment (P01 P02): discharge only to the extent of the payment
#guard (dischargedCents {amountDueCents := 10000, amountPaidCents := 4000} == 4000)

-- zero payment (P01 P02): nothing paid, nothing discharged
#guard (dischargedCents {amountDueCents := 10000, amountPaidCents := 0} == 0)

-- knowledge of claim does not stop discharge (P02): discharged even though payment made with knowledge of a claim
#guard (dischargedCents {amountDueCents := 10000, amountPaidCents := 4000, payorKnewOfClaim := true} == 4000)

-- not paid by obliged party (P01): P01(1) not met
#guard (dischargedCents {amountDueCents := 10000, amountPaidCents := 10000, paidByObligedParty := false} == 0)

-- not paid to person entitled to enforce (P01): P01(2) not met
#guard (dischargedCents {amountDueCents := 10000, amountPaidCents := 10000, paidToPersonEntitledToEnforce := false} == 0)

-- enforceable claim plus known injunction (P03 P04): exception (b)(1)(A)
#guard (dischargedCents {amountDueCents := 10000, amountPaidCents := 10000, claimEnforceableAgainstRecipient := true, payorKnewInjunction := true} == 0)

-- known injunction but claim not enforceable (P04): (b)(1) requires the claim to be enforceable against recipient
#guard (dischargedCents {amountDueCents := 10000, amountPaidCents := 10000, payorKnewInjunction := true} == 10000)

-- enforceable claim alone (P02 P04): (b)(1) also needs (A) or (B)
#guard (dischargedCents {amountDueCents := 10000, amountPaidCents := 10000, payorKnewOfClaim := true, claimEnforceableAgainstRecipient := true} == 10000)

-- enforceable claim plus indemnity, ordinary instrument (P03 P04): exception (b)(1)(B)
#guard (dischargedCents {amountDueCents := 10000, amountPaidCents := 10000, claimEnforceableAgainstRecipient := true, indemnityAccepted := true, kind := InstrumentKind.other} == 0)

-- enforceable claim plus indemnity, cashier's check (P04): (B) does not apply to cashier's, teller's, or certified checks
#guard (dischargedCents {amountDueCents := 10000, amountPaidCents := 10000, claimEnforceableAgainstRecipient := true, indemnityAccepted := true, kind := InstrumentKind.cashiersTellersCertified} == 10000)

-- cashier's check with enforceable claim and known injunction (P04): (A) applies regardless of kind of instrument
#guard (dischargedCents {amountDueCents := 10000, amountPaidCents := 10000, claimEnforceableAgainstRecipient := true, payorKnewInjunction := true, kind := InstrumentKind.cashiersTellersCertified} == 0)

-- indemnity without enforceable claim (P04): (b)(1) requires enforceable claim
#guard (dischargedCents {amountDueCents := 10000, amountPaidCents := 10000, indemnityAccepted := true} == 10000)

-- known stolen, paid known wrongful possessor (P05): exception (b)(2)
#guard (dischargedCents {amountDueCents := 10000, amountPaidCents := 10000, payorKnowsStolen := true, paidPersonKnownWrongfulPossessor := true} == 0)

-- known stolen only (P05): (b)(2) also needs knowing payment to wrongful possessor
#guard (dischargedCents {amountDueCents := 10000, amountPaidCents := 10000, payorKnowsStolen := true} == 10000)

-- known wrongful possessor only (P05): (b)(2) also needs knowledge instrument stolen
#guard (dischargedCents {amountDueCents := 10000, amountPaidCents := 10000, paidPersonKnownWrongfulPossessor := true} == 10000)

-- partial payment with exception (P04): exception blocks discharge entirely
#guard (dischargedCents {amountDueCents := 10000, amountPaidCents := 4000, claimEnforceableAgainstRecipient := true, payorKnewInjunction := true} == 0)

end CaliforniaLaw.COM.S3602
