/-!
# Commercial Code § 7302

Status: **passed**

## The law

Stats. 2006, Ch. 254, Sec. 49 (SB 1481, 2005-06 session). In force from 2007-01-01.

**P01** (a) The issuer of a through bill of lading, or other document of title embodying an undertaking to be performed in part by a person acting as its agent or by a performing carrier, is liable to any person entitled to recover on the bill or other document for any breach by the other person or the performing carrier of its obligation under the bill or other document.

**P02** However, to the extent that the bill or other document covers an undertaking to be performed overseas or in territory not contiguous to the continental United States or an undertaking including matters other than transportation, this liability for breach by the other person or the performing carrier may be varied by agreement of the parties.

**P03** (b) If goods covered by a through bill of lading or other document of title embodying an
undertaking to be performed in part by a person other than the issuer are received by that person, the person is subject, with respect to its own performance while the goods are in its possession, to the obligation of the issuer.

**P04** The person’s obligation is discharged by delivery of the goods to another person pursuant to the bill or other document and does not include liability for breach by any other person or by the issuer.

**P05** (c) The issuer of a through bill of lading or other document of title described in subdivision (a) is entitled to recover from the performing carrier, or other person in possession of the goods when the breach of the obligation under the bill or other document occurred:

**P06** (1) the amount it may be required to pay to any person entitled to recover on the bill or other document for the breach, as may be evidenced by any receipt, judgment, or transcript of judgment; and

**P07** (2) the amount of any expense reasonably
incurred by the issuer in defending any action commenced by any person entitled to recover on the bill or other document for the breach.
-/

/-!
## Choices made where the text is open

- P06 and P07 are joined by "and". I read them as both recoverable, so the amounts are added. Could it mean only one of them?
- The header has no field showing the payment is "evidenced by any receipt, judgment, or transcript of judgment" (P06). I assume the given amount already is.
- Whether the breach was by the defendant carrier and not another person is taken from `defendantInPossessionAtBreach`.
-/

/-!
## Points a checker marked as unclear or missing

- Issuer liability (P01), variation by agreement for overseas, non-contiguous or non-transportation undertakings (P02), and connecting-carrier obligations and discharge (P03–P04) are not modelled.
-/

namespace CaliforniaLaw.COM.S7302

/-- Facts for the issuer's recovery against a performing carrier (COM 7302(c)). Money in cents. -/
structure Case where
  /-- True if the document is a through bill of lading or other document of title embodying an undertaking performed in part by an agent or performing carrier (P01, P05). -/
  isThroughDocument : Bool := false
  /-- True if the defendant is the performing carrier or other person in possession of the goods when the breach occurred (P05). -/
  defendantInPossessionAtBreach : Bool := false
  /-- Amount the issuer may be required to pay persons entitled to recover on the document for the breach, as evidenced by receipt, judgment or transcript, in cents (P06). -/
  amountIssuerRequiredToPay : Nat := 0
  /-- Expense reasonably incurred by the issuer in defending actions by persons entitled to recover for the breach, in cents (P07). -/
  defenseExpensesReasonable : Nat := 0
  deriving DecidableEq, Repr

/-- Total in cents the issuer is entitled to recover from the performing carrier or person in possession (P05-P07): payment amount plus reasonable defense expenses; 0 if the conditions are not met. Does NOT cover liability to the document holder or varying by agreement. -/
-- Law (P05-P07): "The issuer of a through bill of lading ... is entitled to recover from the performing carrier, or
-- other person in possession of the goods when the breach ... occurred: (1) the amount it may be required to pay ...;
-- and (2) the amount of any expense reasonably incurred by the issuer in defending any action".
-- The "and" joins both items, so the two amounts are added.
def issuerRecoveryCents (c : Case) : Nat :=
  if c.isThroughDocument && c.defendantInPossessionAtBreach then
    c.amountIssuerRequiredToPay + c.defenseExpensesReasonable
  else 0

#guard issuerRecoveryCents {} = 0
#guard issuerRecoveryCents { isThroughDocument := true, defendantInPossessionAtBreach := true } = 0
#guard issuerRecoveryCents { isThroughDocument := true, defendantInPossessionAtBreach := true, amountIssuerRequiredToPay := 1000 } = 1000
#guard issuerRecoveryCents { isThroughDocument := true, defendantInPossessionAtBreach := true, defenseExpensesReasonable := 250 } = 250
#guard issuerRecoveryCents { isThroughDocument := true, defendantInPossessionAtBreach := true, amountIssuerRequiredToPay := 1000, defenseExpensesReasonable := 250 } = 1250
#guard issuerRecoveryCents { isThroughDocument := false, defendantInPossessionAtBreach := true, amountIssuerRequiredToPay := 1000 } = 0
#guard issuerRecoveryCents { isThroughDocument := true, defendantInPossessionAtBreach := false, amountIssuerRequiredToPay := 1000 } = 0
#guard issuerRecoveryCents { amountIssuerRequiredToPay := 1000, defenseExpensesReasonable := 250 } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- payment plus defense expenses (P05 P06 P07): 100000 + 20000
#guard (issuerRecoveryCents {isThroughDocument := true, defendantInPossessionAtBreach := true, amountIssuerRequiredToPay := 100000, defenseExpensesReasonable := 20000} == 120000)

-- payment only (P05 P06): (1) only
#guard (issuerRecoveryCents {isThroughDocument := true, defendantInPossessionAtBreach := true, amountIssuerRequiredToPay := 100000} == 100000)

-- defense expenses only (P05 P07): (2) only
#guard (issuerRecoveryCents {isThroughDocument := true, defendantInPossessionAtBreach := true, defenseExpensesReasonable := 20000} == 20000)

-- not a through document (P05): only issuer of document described in (a)
#guard (issuerRecoveryCents {isThroughDocument := false, defendantInPossessionAtBreach := true, amountIssuerRequiredToPay := 100000, defenseExpensesReasonable := 20000} == 0)

-- defendant not in possession at breach (P05): recovery only from carrier/person in possession when breach occurred
#guard (issuerRecoveryCents {isThroughDocument := true, defendantInPossessionAtBreach := false, amountIssuerRequiredToPay := 100000, defenseExpensesReasonable := 20000} == 0)

-- neither condition (P05): conditions not met
#guard (issuerRecoveryCents {amountIssuerRequiredToPay := 100000, defenseExpensesReasonable := 20000} == 0)

-- zero amounts (P05): nothing to recover
#guard (issuerRecoveryCents {isThroughDocument := true, defendantInPossessionAtBreach := true} == 0)

-- one cent each (P06 P07): 1 + 1
#guard (issuerRecoveryCents {isThroughDocument := true, defendantInPossessionAtBreach := true, amountIssuerRequiredToPay := 1, defenseExpensesReasonable := 1} == 2)

-- large amounts (P06 P07): 2500000 + 375050
#guard (issuerRecoveryCents {isThroughDocument := true, defendantInPossessionAtBreach := true, amountIssuerRequiredToPay := 2500000, defenseExpensesReasonable := 375050} == 2875050)

-- not through, expenses only (P05 P07): condition not met
#guard (issuerRecoveryCents {isThroughDocument := false, defendantInPossessionAtBreach := true, defenseExpensesReasonable := 20000} == 0)

-- not in possession, payment only (P05 P06): condition not met
#guard (issuerRecoveryCents {isThroughDocument := true, defendantInPossessionAtBreach := false, amountIssuerRequiredToPay := 50000} == 0)

-- expenses larger than payment (P06 P07): 10000 + 90000, no cap
#guard (issuerRecoveryCents {isThroughDocument := true, defendantInPossessionAtBreach := true, amountIssuerRequiredToPay := 10000, defenseExpensesReasonable := 90000} == 100000)

end CaliforniaLaw.COM.S7302
