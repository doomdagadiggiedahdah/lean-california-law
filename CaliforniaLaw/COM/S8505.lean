/-!
# Commercial Code § 8505

Status: **passed**

## The law

Stats. 1996, Ch. 497, Sec. 9 (SB 1591, 1995-96 session). In force from 1997-01-01.

**P01** (a) A securities intermediary shall take action to obtain a payment or distribution made by the issuer of a financial asset.

**P02** A securities intermediary satisfies the duty if it does either of the following:

**P03** (1) The securities intermediary acts with respect to the duty as agreed upon by the entitlement holder and the securities intermediary.

**P04** (2) In the absence of agreement, the securities intermediary exercises due care in accordance with reasonable commercial standards to attempt to obtain the payment or distribution.

**P05** (b) A securities intermediary is obligated to its entitlement holder for a payment or distribution made by the issuer of a financial asset if the payment or distribution is received by the securities intermediary.
-/

/-!
## Choices made where the text is open

- If an agreement exists but the intermediary did not act as agreed, does exercising due care still satisfy the duty? Read here as no, because (2) applies only "in the absence of agreement".
- Is receipt the only way the intermediary becomes obligated for a payment (P05), or just one sufficient case? Modelled as the only one.
-/

/-!
## Points a checker marked as unclear or missing

- P05 is phrased as a sufficient condition ('obligated ... if ... received'). The code also treats it as necessary. The section gives no other ground for the obligation, so this is a fair reading.
-/

namespace CaliforniaLaw.COM.S8505

/-- Facts about a securities intermediary and a payment or distribution by the issuer of a financial asset (COM 8505). -/
structure Case where
  /-- The entitlement holder and the securities intermediary have an agreement about this duty (P03, P04). -/
  hasAgreement : Bool := false
  /-- The intermediary acted with respect to the duty as agreed upon (P03). Only meaningful if there is an agreement. -/
  actedAsAgreed : Bool := false
  /-- The intermediary exercised due care in accordance with reasonable commercial standards to attempt to obtain the payment or distribution (P04). -/
  exercisedDueCare : Bool := false
  /-- The securities intermediary actually received the issuer's payment or distribution (P05). -/
  received : Bool := false
  deriving DecidableEq, Repr

/-- Whether the securities intermediary satisfied its duty under (a) to take action to obtain the issuer's payment or distribution: true if it acted as agreed (P03), or, absent agreement, exercised due care (P04). Does NOT cover whether it is obligated for a payment (see the other function). -/
-- "(1) The securities intermediary acts with respect to the duty as agreed upon by the entitlement
-- holder and the securities intermediary. (2) In the absence of agreement, the securities
-- intermediary exercises due care ..."
-- Plainest reading: with an agreement only (1) counts; without one only (2) counts.
def satisfiesDuty (c : Case) : Bool :=
  if c.hasAgreement then c.actedAsAgreed else c.exercisedDueCare

/-- Whether the securities intermediary is obligated to its entitlement holder for the payment or distribution (P05): true when it was received by the intermediary. Does NOT cover amounts or timing. -/
-- "A securities intermediary is obligated to its entitlement holder for a payment or distribution
-- made by the issuer of a financial asset if the payment or distribution is received by the
-- securities intermediary."
-- Read as a sufficient condition; treated as the only one here.
def obligatedForPayment (c : Case) : Bool :=
  c.received

#guard satisfiesDuty { hasAgreement := true, actedAsAgreed := true } = true
#guard satisfiesDuty { hasAgreement := true, actedAsAgreed := false, exercisedDueCare := true } = false
#guard satisfiesDuty { hasAgreement := false, exercisedDueCare := true } = true
#guard satisfiesDuty { hasAgreement := false, actedAsAgreed := true } = false
#guard satisfiesDuty { } = false
#guard satisfiesDuty { hasAgreement := true, actedAsAgreed := true, exercisedDueCare := false } = true
#guard obligatedForPayment { received := true } = true
#guard obligatedForPayment { received := false } = false
#guard obligatedForPayment { received := false, exercisedDueCare := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- agreement followed (P02 P03): acted as agreed
#guard (satisfiesDuty {hasAgreement := true, actedAsAgreed := true} == true)

-- agreement not followed (P02 P03): did not act as agreed
#guard (satisfiesDuty {hasAgreement := true} == false)

-- agreement not followed, due care (P02 P03 P04): due care route only in absence of agreement
#guard (satisfiesDuty {hasAgreement := true, exercisedDueCare := true} == false)

-- no agreement, due care (P02 P04): due care absent agreement
#guard (satisfiesDuty {exercisedDueCare := true} == true)

-- no agreement, no care (P02 P04): neither route
#guard (satisfiesDuty {} == false)

-- agreement followed and due care (P02 P03): acted as agreed
#guard (satisfiesDuty {hasAgreement := true, actedAsAgreed := true, exercisedDueCare := true} == true)

-- received does not satisfy duty alone (P01 P04): duty satisfied by agreement or due care only
#guard (satisfiesDuty {received := true} == false)

-- received (P05): obligated if received
#guard (obligatedForPayment {received := true} == true)

-- not received (P05): not received
#guard (obligatedForPayment {} == false)

-- not received despite due care (P04 P05): obligation turns on receipt
#guard (obligatedForPayment {exercisedDueCare := true} == false)

-- received without due care (P05): received
#guard (obligatedForPayment {received := true, hasAgreement := true} == true)

-- received, acted as agreed (P03 P05): received
#guard (obligatedForPayment {received := true, hasAgreement := true, actedAsAgreed := true} == true)

end CaliforniaLaw.COM.S8505
