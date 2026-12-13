/-!
# Code of Civil Procedure § 484.090

Status: **passed**

## The law

Stats. 1997, Ch. 222, Sec. 8 (AB 1258, 1997-98 session). In force from 1998-01-01.

**P01** (a) At the hearing, the court shall consider the showing made by the parties appearing and shall issue a right to attach order, which shall state the amount to be secured by the attachment determined by the court in accordance with Section 483.015 or 483.020, if it finds all of the following:

**P02** (1) The claim upon which the attachment is based is one upon which an attachment may be issued.

**P03** (2) The plaintiff has
established the probable validity of the claim upon which the attachment is based.

**P04** (3) The attachment is not sought for a purpose other than the recovery on the claim upon which the attachment is based.

**P05** (4) The amount to be secured by the attachment is greater than zero.

**P06** (b) If, in addition to the findings required by subdivision (a), the court finds that the defendant has failed to prove that all the property sought to be attached is exempt from attachment, it shall order a writ of attachment to be issued upon the filing of an undertaking as provided by Sections 489.210 and 489.220.

**P07** (c) If the court determines that property of the defendant is exempt from attachment, in whole or in part, the right to attach order shall describe the exempt property and
prohibit attachment of the property.

**P08** (d) The court’s determinations shall be made upon the basis of the pleadings and other papers in the record; but, upon good cause shown, the court may receive and consider at the hearing additional evidence, oral or documentary, and additional points and authorities, or it may continue the hearing for the production of the additional evidence or points and authorities.
-/

/-!
## Choices made where the text is open

- When the court finds some property exempt but the defendant still failed to prove that all of it is exempt, a writ is ordered. The exempt part is then excluded by the order's description (P07), which is not modelled. Please confirm.
- Section 489.210 and 489.220 (undertaking) and Sections 483.015 and 483.020 (amount) are outside this section, so they are not modelled.
-/

/-!
## Points a checker marked as unclear or missing

- orderAndWrit means a writ is ordered to issue upon the filing of an undertaking. The undertaking is a condition on the writ actually issuing, not on the order, so it is reasonable that the code has no undertaking fact.
- P07 (the order must describe exempt property and prohibit attaching it) and P08 (what the determinations are based on, and additional evidence on good cause) are not modeled. someExemptProperty does not affect any output.
-/

namespace CaliforniaLaw.CCP.S484_090

/-- Facts for a right to attach order hearing (CCP 484.090). Money in cents. -/
structure Case where
  /-- P02: the claim is one upon which an attachment may be issued. -/
  claimAttachable : Bool := false
  /-- P03: the plaintiff established the probable validity of the claim. -/
  probableValidity : Bool := false
  /-- P04: the attachment is sought for a purpose other than recovery on the claim. -/
  improperPurpose : Bool := false
  /-- P05: the amount to be secured, as determined under Section 483.015 or 483.020, in cents. -/
  amountToSecureCents : Nat := 0
  /-- P06: the defendant failed to prove that all the property sought to be attached is exempt. -/
  defendantFailedToProveAllExempt : Bool := false
  /-- P07: the court determined that some of the defendant's property is exempt in whole or part. -/
  someExemptProperty : Bool := false
  deriving DecidableEq, Repr

/-- Result of the hearing. -/
inductive Outcome where
  /-- P01: no right to attach order issues. -/
  | noOrder
  /-- P01: the right to attach order issues but no writ is ordered (P06 not met). -/
  | orderOnly
  /-- P06: the right to attach order issues and a writ of attachment shall be ordered upon the filing of an undertaking. -/
  | orderAndWrit
  deriving DecidableEq, Repr

-- Helper. "shall issue a right to attach order ... if it finds all of the following:
-- (1) The claim ... is one upon which an attachment may be issued. (2) The plaintiff has
-- established the probable validity of the claim ... (3) The attachment is not sought for
-- a purpose other than the recovery on the claim ... (4) The amount to be secured by the
-- attachment is greater than zero."
def orderIssues (c : Case) : Bool :=
  c.claimAttachable && c.probableValidity && !c.improperPurpose && decide (0 < c.amountToSecureCents)

/-- P01-P06: the outcome at the hearing. Does NOT cover the undertaking amount, or whether exempt property is described (P07, which does not change the outcome). -/
-- "If, in addition to the findings required by subdivision (a), the court finds that the
-- defendant has failed to prove that all the property sought to be attached is exempt ...
-- it shall order a writ of attachment to be issued upon the filing of an undertaking"
def outcome (c : Case) : Outcome :=
  if orderIssues c then
    (if c.defendantFailedToProveAllExempt then Outcome.orderAndWrit else Outcome.orderOnly)
  else Outcome.noOrder

/-- P01/P05: the amount in cents the right to attach order must state as secured; 0 if no order issues. -/
-- "shall issue a right to attach order, which shall state the amount to be secured"
def securedAmountCents (c : Case) : Nat :=
  if orderIssues c then c.amountToSecureCents else 0

#guard outcome { claimAttachable := true, probableValidity := true, amountToSecureCents := 1 } = Outcome.orderOnly
#guard outcome { claimAttachable := true, probableValidity := true, amountToSecureCents := 0 } = Outcome.noOrder
#guard outcome { claimAttachable := true, probableValidity := true, amountToSecureCents := 100, defendantFailedToProveAllExempt := true } = Outcome.orderAndWrit
#guard outcome { claimAttachable := false, probableValidity := true, amountToSecureCents := 100, defendantFailedToProveAllExempt := true } = Outcome.noOrder
#guard outcome { claimAttachable := true, probableValidity := false, amountToSecureCents := 100 } = Outcome.noOrder
#guard outcome { claimAttachable := true, probableValidity := true, improperPurpose := true, amountToSecureCents := 100 } = Outcome.noOrder
#guard outcome { claimAttachable := true, probableValidity := true, amountToSecureCents := 100, someExemptProperty := true } = Outcome.orderOnly
#guard outcome { defendantFailedToProveAllExempt := true } = Outcome.noOrder
#guard securedAmountCents { claimAttachable := true, probableValidity := true, amountToSecureCents := 5000 } == 5000
#guard securedAmountCents { claimAttachable := true, probableValidity := true, amountToSecureCents := 0 } == 0
#guard securedAmountCents { claimAttachable := false, probableValidity := true, amountToSecureCents := 5000 } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all findings plus failed exemption proof (P01 P02 P03 P04 P05 P06): all (a) findings and (b) finding
#guard (outcome {claimAttachable := true, probableValidity := true, improperPurpose := false, amountToSecureCents := 1, defendantFailedToProveAllExempt := true} == Outcome.orderAndWrit)

-- all findings, defendant proved all exempt (P01 P06): order issues; (b) not met so no writ
#guard (outcome {claimAttachable := true, probableValidity := true, improperPurpose := false, amountToSecureCents := 100, defendantFailedToProveAllExempt := false} == Outcome.orderOnly)

-- amount zero (P05): amount must be greater than zero
#guard (outcome {claimAttachable := true, probableValidity := true, improperPurpose := false, amountToSecureCents := 0, defendantFailedToProveAllExempt := true} == Outcome.noOrder)

-- claim not attachable (P02): finding (1) missing
#guard (outcome {claimAttachable := false, probableValidity := true, improperPurpose := false, amountToSecureCents := 100, defendantFailedToProveAllExempt := true} == Outcome.noOrder)

-- no probable validity (P03): finding (2) missing
#guard (outcome {claimAttachable := true, probableValidity := false, improperPurpose := false, amountToSecureCents := 100, defendantFailedToProveAllExempt := true} == Outcome.noOrder)

-- improper purpose (P04): finding (3) missing
#guard (outcome {claimAttachable := true, probableValidity := true, improperPurpose := true, amountToSecureCents := 100, defendantFailedToProveAllExempt := true} == Outcome.noOrder)

-- some exempt property does not change writ (P06 P07): P07 only describes exempt property
#guard (outcome {claimAttachable := true, probableValidity := true, improperPurpose := false, amountToSecureCents := 100, defendantFailedToProveAllExempt := true, someExemptProperty := true} == Outcome.orderAndWrit)

-- some exempt property, order only (P01 P07): order still issues
#guard (outcome {claimAttachable := true, probableValidity := true, improperPurpose := false, amountToSecureCents := 100, defendantFailedToProveAllExempt := false, someExemptProperty := true} == Outcome.orderOnly)

-- default case (P01): no findings
#guard (outcome {} == Outcome.noOrder)

-- secured amount stated (P01 P05): order states amount determined
#guard (securedAmountCents {claimAttachable := true, probableValidity := true, improperPurpose := false, amountToSecureCents := 50000, defendantFailedToProveAllExempt := true} == 50000)

-- secured amount, order only (P01): order issues without writ
#guard (securedAmountCents {claimAttachable := true, probableValidity := true, improperPurpose := false, amountToSecureCents := 100, defendantFailedToProveAllExempt := false} == 100)

-- secured amount zero when improper purpose (P01 P04): no order
#guard (securedAmountCents {claimAttachable := true, probableValidity := true, improperPurpose := true, amountToSecureCents := 50000, defendantFailedToProveAllExempt := true} == 0)

-- secured amount zero when amount zero (P05): no order
#guard (securedAmountCents {claimAttachable := true, probableValidity := true, improperPurpose := false, amountToSecureCents := 0} == 0)

-- secured amount zero when not attachable (P02): no order
#guard (securedAmountCents {claimAttachable := false, probableValidity := true, improperPurpose := false, amountToSecureCents := 700} == 0)

end CaliforniaLaw.CCP.S484_090
