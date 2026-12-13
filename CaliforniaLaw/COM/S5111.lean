/-!
# Commercial Code § 5111

Status: **passed**

## The law

Stats. 1996, Ch. 176, Sec. 7 (SB 1599, 1995-96 session). In force from 1997-01-01.

**P01** (a) If an issuer wrongfully dishonors or repudiates its obligation to pay money under a letter of credit before presentation, the beneficiary, successor, or nominated person presenting on its own behalf may recover from the issuer the amount that is the subject of the dishonor or repudiation.

**P02** If the issuer’s obligation under the letter of credit is not for the payment of money, the claimant may obtain specific performance or, at the claimant’s election, recover an amount equal to the value of performance from the issuer.

**P03** In either case, the claimant may also recover incidental but not consequential damages.

**P04** The claimant is not obligated to take action to avoid damages that might be due from the issuer under this subdivision.

**P05** If, although not obligated to do so, the claimant avoids damages, the claimant’s recovery from the issuer must be reduced by the amount of damages avoided.

**P06** The issuer has the burden of proving the amount of damages avoided.

**P07** In the case of repudiation
the claimant need not present any document.

**P08** (b) If an issuer wrongfully dishonors a draft or demand presented under a letter of credit or honors a draft or demand in breach of its obligation to the applicant, the applicant may recover damages resulting from the breach, including incidental but not consequential damages, less any amount saved as a result of the breach.

**P09** (c) If an adviser or nominated person other than a confirmer breaches an obligation under this article or an issuer breaches an obligation not covered in subdivision (a) or (b), a person to whom the obligation is owed may recover damages resulting from the breach, including incidental but not consequential damages, less any amount saved as a result of the breach.

**P10** To the extent of the confirmation, a confirmer has the liability of an issuer specified in this subdivision and subdivisions (a) and (b).

**P11** (d) An issuer, nominated person, or adviser who is found
liable under subdivision (a), (b), or (c) shall pay interest on the amount owed thereunder from the date of wrongful dishonor or other appropriate date.

**P12** (e) Reasonable attorney’s fees and other expenses of litigation must be awarded to the prevailing party in an action in which a remedy is sought under this article.

**P13** (f) Damages that would otherwise be payable by a party for breach of an obligation under this article may be liquidated by agreement or undertaking, but only in an amount or by a formula that is reasonable in light of the harm anticipated.
-/

/-!
## Choices made where the text is open

- Does a reasonable liquidated amount replace the whole recovery (including incidental damages), or only the principal damages? I let it replace the whole computed amount.
- Is the confirmer's cap (P10) applied to every claim and to liquidated amounts? I applied the confirmation extent as a cap on the final amount.
- If both sides claim to have prevailed (or neither), who gets fees under (e)? The text says "the prevailing party"; I returned nobody.
- Should the amount avoided be subtracted from incidental damages too (P05 says the "recovery")? I subtracted it from the total.
- When the claimant elects specific performance, is the incidental damages award still payable in money? I allowed it.
- Interest (P11, "or other appropriate date") is not modelled: the list of facts has no facts for it.
- A confirmer with a reasonable liquidated amount above the confirmation extent: whether the liquidated amount or the confirmation cap controls is not stated; left out.
- Whether a liquidated amount replaces incidental damages as well, or is added to them, is not stated; left out.
- Whether a confirmer's cap applies to claims under (b) and (c) the same way as (a), when the obligation was not confirmed, is not clear; left out.
-/

/-!
## Points a checker marked as unclear or missing

- P12 requires fees for 'the prevailing party'. When both sides or neither side are marked as prevailing, the code awards fees to nobody. The text does not settle this case.
- When the liquidated amount is reasonable (P13), the code uses it in place of the computed damages and does not reduce it by damages avoided or saved, or add incidental damages. This is a fair reading of liquidation.
- P10's 'to the extent of the confirmation' is modeled as a cap on the whole recovery, including incidental damages.
- P06 puts the burden of proving damages avoided on the issuer. The code assumes avoidedOrSavedCents is the proven amount, so an unproven claim of avoided damages has to be entered as 0.
- The code does not model interest (P11), the requirement that the claimant be the beneficiary, a successor, or a nominated person presenting on its own behalf (P01), or document presentation on repudiation (P07).
-/

namespace CaliforniaLaw.COM.S5111

/-- Which claim is made (P01, P08, P09). -/
inductive ClaimKind where
  /-- Beneficiary, successor or nominated person presenting on its own behalf sues the issuer for wrongful dishonor or repudiation of its obligation before presentation (P01). -/
  | beneficiaryAgainstIssuer
  /-- Applicant sues the issuer for wrongful dishonor of a draft or demand, or honor in breach of its obligation to the applicant (P08). -/
  | applicantAgainstIssuer
  /-- Anyone else owed an obligation sues an adviser, nominated person, or issuer for another breach (P09). -/
  | otherBreach
  deriving DecidableEq, Repr

/-- Facts about a letter of credit remedy claim (COM 5111). All money in cents. -/
structure Case where
  /-- Which claim is made (P01, P08, P09). -/
  claimKind : ClaimKind := ClaimKind.beneficiaryAgainstIssuer
  /-- The issuer's obligation is for the payment of money (P01, P02). Only relevant to the beneficiary claim. -/
  obligationIsPaymentOfMoney : Bool := true
  /-- Amount that is the subject of the dishonor or repudiation (P01). -/
  amountDishonoredCents : Nat := 0
  /-- Value of performance, if the obligation is not for money (P02). -/
  valueOfPerformanceCents : Nat := 0
  /-- If the obligation is not for money, the claimant elects specific performance rather than the value of performance, so no money for the performance itself (P02). -/
  electsSpecificPerformance : Bool := false
  /-- Damages resulting from the breach for the applicant or other claimant, excluding consequential damages and incidental damages (P08, P09). -/
  damagesResultingCents : Nat := 0
  /-- Incidental damages (P03, P08, P09). Consequential damages are never recoverable and must not be included. -/
  incidentalCents : Nat := 0
  /-- Damages the claimant actually avoided (P05) in a beneficiary claim, or amount saved as a result of the breach (P08, P09). -/
  avoidedOrSavedCents : Nat := 0
  /-- The defendant is a confirmer; it has the issuer's liability only to the extent of the confirmation (P10). -/
  defendantIsConfirmer : Bool := false
  /-- Extent of the confirmation in cents, if the defendant is a confirmer (P10). -/
  confirmationExtentCents : Nat := 0
  /-- Damages were liquidated by agreement or undertaking: the amount in cents, if any (P13). -/
  liquidatedAmountCents : Option Nat := none
  /-- The liquidated amount or formula is reasonable in light of the harm anticipated (P13). -/
  liquidationReasonable : Bool := false
  /-- A remedy is sought under this article in an action (P12). -/
  remedySoughtUnderArticle : Bool := true
  /-- The claimant is the prevailing party (P12). -/
  claimantPrevailed : Bool := false
  /-- The defendant is the prevailing party (P12). -/
  defendantPrevailed : Bool := false
  deriving DecidableEq, Repr

/-
(a) "... the beneficiary ... may recover from the issuer the amount that is the subject of the
dishonor or repudiation. If the issuer's obligation under the letter of credit is not for the
payment of money, the claimant may obtain specific performance or, at the claimant's election,
recover an amount equal to the value of performance from the issuer."
(b), (c) "... the applicant may recover damages resulting from the breach ..."
-/
def baseAmount (c : Case) : Nat :=
  match c.claimKind with
  | ClaimKind.beneficiaryAgainstIssuer =>
    if c.obligationIsPaymentOfMoney then c.amountDishonoredCents
    else if c.electsSpecificPerformance then 0
    else c.valueOfPerformanceCents
  | ClaimKind.applicantAgainstIssuer => c.damagesResultingCents
  | ClaimKind.otherBreach => c.damagesResultingCents

/-
(a) "In either case, the claimant may also recover incidental but not consequential damages."
"If, although not obligated to do so, the claimant avoids damages, the claimant's recovery from the
issuer must be reduced by the amount of damages avoided."
(b), (c) "... including incidental but not consequential damages, less any amount saved ..."
(c) "To the extent of the confirmation, a confirmer has the liability of an issuer ..."
(f) "Damages ... may be liquidated by agreement or undertaking, but only in an amount or by a
formula that is reasonable in light of the harm anticipated."
Reading: a reasonable liquidated amount replaces the computed damages; the confirmation extent caps the result.
-/
/-- Damages in cents the claimant may recover from the defendant, before interest and fees (P01-P10, P13): money claim amount (or value of performance, or 0 for specific performance) or resulting damages, plus incidental damages, less amounts avoided or saved (not below 0); replaced by a reasonable liquidated amount if there is one; capped at the confirmation extent for a confirmer. Does NOT cover interest (P11) or attorney's fees (P12). -/
def damagesCents (c : Case) : Nat :=
  let computed := (baseAmount c + c.incidentalCents) - c.avoidedOrSavedCents
  let afterLiquidation :=
    match c.liquidatedAmountCents with
    | some x => if c.liquidationReasonable then x else computed
    | none => computed
  if c.defendantIsConfirmer then min afterLiquidation c.confirmationExtentCents else afterLiquidation

/-
(e) "Reasonable attorney's fees and other expenses of litigation must be awarded to the prevailing
party in an action in which a remedy is sought under this article."
If both or neither side prevailed, nobody must be awarded fees (0).
-/
/-- Who must be awarded reasonable attorney's fees and litigation expenses (P12): 0 = nobody, 1 = the claimant, 2 = the defendant. -/
def feesAwardedTo (c : Case) : Nat :=
  if !c.remedySoughtUnderArticle then 0
  else if c.claimantPrevailed && !c.defendantPrevailed then 1
  else if c.defendantPrevailed && !c.claimantPrevailed then 2
  else 0

#guard damagesCents { amountDishonoredCents := 100000, incidentalCents := 500, avoidedOrSavedCents := 200 } == 100300
#guard damagesCents { amountDishonoredCents := 100, avoidedOrSavedCents := 100 } == 0
#guard damagesCents { amountDishonoredCents := 100, avoidedOrSavedCents := 101 } == 0
#guard damagesCents { amountDishonoredCents := 100, avoidedOrSavedCents := 99 } == 1
#guard damagesCents { obligationIsPaymentOfMoney := false, valueOfPerformanceCents := 5000, incidentalCents := 10 } == 5010
#guard damagesCents { obligationIsPaymentOfMoney := false, valueOfPerformanceCents := 5000, electsSpecificPerformance := true, incidentalCents := 10 } == 10
#guard damagesCents { claimKind := ClaimKind.applicantAgainstIssuer, damagesResultingCents := 700, incidentalCents := 100, avoidedOrSavedCents := 300 } == 500
#guard damagesCents { claimKind := ClaimKind.otherBreach, damagesResultingCents := 700, incidentalCents := 100, avoidedOrSavedCents := 800 } == 0
#guard damagesCents { amountDishonoredCents := 100, liquidatedAmountCents := some 900, liquidationReasonable := true } == 900
#guard damagesCents { amountDishonoredCents := 100, liquidatedAmountCents := some 900, liquidationReasonable := false } == 100
#guard damagesCents { amountDishonoredCents := 1000, defendantIsConfirmer := true, confirmationExtentCents := 400 } == 400
#guard damagesCents { amountDishonoredCents := 300, defendantIsConfirmer := true, confirmationExtentCents := 400 } == 300
#guard feesAwardedTo { claimantPrevailed := true } == 1
#guard feesAwardedTo { defendantPrevailed := true } == 2
#guard feesAwardedTo {} == 0
#guard feesAwardedTo { claimantPrevailed := true, defendantPrevailed := true } == 0
#guard feesAwardedTo { claimantPrevailed := true, remedySoughtUnderArticle := false } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- beneficiary money plus incidental (P01 P03): 100000 + 5000
#guard (damagesCents {amountDishonoredCents := 100000, incidentalCents := 5000} == 105000)

-- beneficiary avoided damages (P01 P03 P05): 105000 - 20000
#guard (damagesCents {amountDishonoredCents := 100000, incidentalCents := 5000, avoidedOrSavedCents := 20000} == 85000)

-- avoided exceeds amount (P05): not below zero
#guard (damagesCents {amountDishonoredCents := 1000, avoidedOrSavedCents := 5000} == 0)

-- beneficiary ignores applicant damages field (P01): beneficiary recovers amount dishonored
#guard (damagesCents {amountDishonoredCents := 100000, damagesResultingCents := 999} == 100000)

-- non-money value of performance (P02 P03): value plus incidental
#guard (damagesCents {obligationIsPaymentOfMoney := false, valueOfPerformanceCents := 50000, incidentalCents := 1000} == 51000)

-- non-money specific performance (P02 P03): only incidental in money
#guard (damagesCents {obligationIsPaymentOfMoney := false, valueOfPerformanceCents := 50000, electsSpecificPerformance := true, incidentalCents := 1000} == 1000)

-- applicant claim less saved (P08): 30000 + 2000 - 5000
#guard (damagesCents {claimKind := ClaimKind.applicantAgainstIssuer, damagesResultingCents := 30000, incidentalCents := 2000, avoidedOrSavedCents := 5000} == 27000)

-- applicant ignores amount dishonored (P08): applicant recovers resulting damages
#guard (damagesCents {claimKind := ClaimKind.applicantAgainstIssuer, damagesResultingCents := 30000, amountDishonoredCents := 90000} == 30000)

-- other breach (P09): 10000 + 500
#guard (damagesCents {claimKind := ClaimKind.otherBreach, damagesResultingCents := 10000, incidentalCents := 500} == 10500)

-- other breach saved exceeds (P09): not below zero
#guard (damagesCents {claimKind := ClaimKind.otherBreach, damagesResultingCents := 10000, avoidedOrSavedCents := 12000} == 0)

-- reasonable liquidated amount (P13): liquidated replaces
#guard (damagesCents {amountDishonoredCents := 100000, liquidatedAmountCents := some 40000, liquidationReasonable := true} == 40000)

-- unreasonable liquidated amount (P13): only reasonable liquidation allowed
#guard (damagesCents {amountDishonoredCents := 100000, liquidatedAmountCents := some 40000, liquidationReasonable := false} == 100000)

-- confirmer below amount (P10): to the extent of confirmation
#guard (damagesCents {amountDishonoredCents := 100000, defendantIsConfirmer := true, confirmationExtentCents := 60000} == 60000)

-- confirmer exactly amount (P10): cap equals amount
#guard (damagesCents {amountDishonoredCents := 100000, defendantIsConfirmer := true, confirmationExtentCents := 100000} == 100000)

-- confirmer above amount (P10): cap not reached
#guard (damagesCents {amountDishonoredCents := 100000, defendantIsConfirmer := true, confirmationExtentCents := 200000} == 100000)

-- fees to prevailing claimant (P12): prevailing party
#guard (feesAwardedTo {claimantPrevailed := true} == 1)

-- fees to prevailing defendant (P12): prevailing party
#guard (feesAwardedTo {defendantPrevailed := true} == 2)

-- no prevailing party (P12): nobody prevailed
#guard (feesAwardedTo {} == 0)

-- remedy not under article (P12): only actions seeking remedy under this article
#guard (feesAwardedTo {remedySoughtUnderArticle := false, claimantPrevailed := true} == 0)

end CaliforniaLaw.COM.S5111
