/-!
# Code of Civil Procedure § 486.020

Status: **passed**

## The law

Stats. 1982, Ch. 1198, Sec. 42.5. In force from 1983-07-01.

**P01** The court shall examine the application, supporting affidavit, and other papers on record and shall issue a temporary protective order, which shall state the amount sought to be secured by the attachment under the application for the right to attach order, upon the filing of an undertaking as provided by Sections 489.210 and 489.220, if it finds all of the following:

**P02** (a) The claim upon which the application for attachment is based is one upon which an attachment may be issued.

**P03** (b) The plaintiff has established the
probable validity of the claim upon which the application for the attachment is based.

**P04** (c) The order is not sought for a purpose other than the recovery upon the claim upon which the application for the attachment is based.

**P05** (d) The plaintiff will suffer great or irreparable injury (within the meaning of Section 485.010) if the temporary protective order is not issued.
-/

/-!
## Choices made where the text is open

- "Shall issue ... upon the filing of an undertaking, if it finds all of the following": read as requiring the undertaking and all four findings together. The text could be read as issuing on findings and requiring the undertaking only for effect; I used the plainer reading that both are needed.
- Finding (c) is negative ("not sought for a purpose other than recovery"); mapped to soughtForOtherPurpose being false.
- The stated amount when a TPO issues is the amount sought under the application; if the court may state a lower amount, that is not modelled.
-/

/-!
## Points a checker marked as unclear or missing

- When a condition is missing, the code returns false / 0. Here that means 'not required by this section', which matches the conditional wording ('upon ... if').
-/

namespace CaliforniaLaw.CCP.S486_020

/-- Facts for a court deciding whether to issue a temporary protective order (TPO). -/
structure Case where
  /-- An undertaking as provided by Sections 489.210 and 489.220 has been filed (P01). -/
  undertakingFiled : Bool := false
  /-- The claim on which the attachment application is based is one on which an attachment may be issued (P02). -/
  claimAttachable : Bool := false
  /-- The plaintiff has established the probable validity of the claim (P03). -/
  probableValidityEstablished : Bool := false
  /-- The order is sought for a purpose other than recovery on the claim (P04). True is bad for the plaintiff. -/
  soughtForOtherPurpose : Bool := false
  /-- The plaintiff will suffer great or irreparable injury (within Section 485.010) if no TPO issues (P05). -/
  greatOrIrreparableInjury : Bool := false
  /-- Amount sought to be secured by the attachment under the application, in cents (P01). -/
  amountSoughtCents : Nat := 0
  deriving DecidableEq, Repr

/-- True if the court must issue a TPO under this section (P01-P05): undertaking filed and all four
findings made. Does NOT cover whether the right to attach order itself is granted. -/
-- P01: "...shall issue a temporary protective order ... upon the filing of an undertaking ..., if it
-- finds all of the following: (a) The claim ... is one upon which an attachment may be issued. (b)
-- The plaintiff has established the probable validity of the claim ... (c) The order is not sought
-- for a purpose other than the recovery upon the claim ... (d) The plaintiff will suffer great or
-- irreparable injury ... if the temporary protective order is not issued."
-- Finding (c) is negative: it holds when soughtForOtherPurpose is false.
def mustIssueTpo (c : Case) : Bool :=
  c.undertakingFiled && c.claimAttachable && c.probableValidityEstablished
  && !c.soughtForOtherPurpose && c.greatOrIrreparableInjury

/-- The amount, in cents, the TPO must state as sought to be secured (P01); 0 if no TPO must issue. -/
-- P01: "...a temporary protective order, which shall state the amount sought to be secured by the
-- attachment under the application for the right to attach order"
def tpoStatedAmountCents (c : Case) : Nat :=
  if mustIssueTpo c then c.amountSoughtCents else 0

#guard mustIssueTpo {} = false
#guard mustIssueTpo { undertakingFiled := true, claimAttachable := true,probableValidityEstablished := true, greatOrIrreparableInjury := true } = true
#guard mustIssueTpo { claimAttachable := true,probableValidityEstablished := true, greatOrIrreparableInjury := true } = false
#guard mustIssueTpo { undertakingFiled := true,probableValidityEstablished := true, greatOrIrreparableInjury := true } = false
#guard mustIssueTpo { undertakingFiled := true, claimAttachable := true,greatOrIrreparableInjury := true } = false
#guard mustIssueTpo { undertakingFiled := true, claimAttachable := true,probableValidityEstablished := true } = false
#guard mustIssueTpo { undertakingFiled := true, claimAttachable := true,probableValidityEstablished := true, greatOrIrreparableInjury := true,soughtForOtherPurpose := true } = false
#guard tpoStatedAmountCents { undertakingFiled := true, claimAttachable := true,probableValidityEstablished := true, greatOrIrreparableInjury := true,amountSoughtCents := 123456 } = 123456
#guard tpoStatedAmountCents { claimAttachable := true,probableValidityEstablished := true, greatOrIrreparableInjury := true,amountSoughtCents := 123456 } = 0
#guard tpoStatedAmountCents { undertakingFiled := true, claimAttachable := true,probableValidityEstablished := true, greatOrIrreparableInjury := true } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all findings and undertaking (P01 P02 P03 P04 P05): all conditions met
#guard (mustIssueTpo { undertakingFiled := true, claimAttachable := true, probableValidityEstablished := true, soughtForOtherPurpose := false, greatOrIrreparableInjury := true, amountSoughtCents := 500000 } == true)

-- amount stated (P01): order states the amount sought
#guard (tpoStatedAmountCents { undertakingFiled := true, claimAttachable := true, probableValidityEstablished := true, soughtForOtherPurpose := false, greatOrIrreparableInjury := true, amountSoughtCents := 500000 } == 500000)

-- no undertaking (P01): issues upon filing of undertaking
#guard (mustIssueTpo { undertakingFiled := false, claimAttachable := true, probableValidityEstablished := true, greatOrIrreparableInjury := true, amountSoughtCents := 500000 } == false)

-- no undertaking, amount (P01): no TPO
#guard (tpoStatedAmountCents { undertakingFiled := false, claimAttachable := true, probableValidityEstablished := true, greatOrIrreparableInjury := true, amountSoughtCents := 500000 } == 0)

-- claim not attachable (P02): (a) required
#guard (mustIssueTpo { undertakingFiled := true, claimAttachable := false, probableValidityEstablished := true, greatOrIrreparableInjury := true, amountSoughtCents := 500000 } == false)

-- no probable validity (P03): (b) required
#guard (mustIssueTpo { undertakingFiled := true, claimAttachable := true, probableValidityEstablished := false, greatOrIrreparableInjury := true, amountSoughtCents := 500000 } == false)

-- no probable validity, amount (P03): no TPO
#guard (tpoStatedAmountCents { undertakingFiled := true, claimAttachable := true, probableValidityEstablished := false, greatOrIrreparableInjury := true, amountSoughtCents := 500000 } == 0)

-- sought for other purpose (P04): (c) required
#guard (mustIssueTpo { undertakingFiled := true, claimAttachable := true, probableValidityEstablished := true, soughtForOtherPurpose := true, greatOrIrreparableInjury := true, amountSoughtCents := 500000 } == false)

-- sought for other purpose, amount (P04): no TPO
#guard (tpoStatedAmountCents { undertakingFiled := true, claimAttachable := true, probableValidityEstablished := true, soughtForOtherPurpose := true, greatOrIrreparableInjury := true, amountSoughtCents := 500000 } == 0)

-- no great or irreparable injury (P05): (d) required
#guard (mustIssueTpo { undertakingFiled := true, claimAttachable := true, probableValidityEstablished := true, greatOrIrreparableInjury := false, amountSoughtCents := 500000 } == false)

-- no injury, amount (P05): no TPO
#guard (tpoStatedAmountCents { undertakingFiled := true, claimAttachable := true, probableValidityEstablished := true, greatOrIrreparableInjury := false, amountSoughtCents := 500000 } == 0)

-- all met, different amount (P01): states amount sought
#guard (tpoStatedAmountCents { undertakingFiled := true, claimAttachable := true, probableValidityEstablished := true, greatOrIrreparableInjury := true, amountSoughtCents := 1234567 } == 1234567)

-- nothing shown (P01): no findings
#guard (mustIssueTpo {} == false)

end CaliforniaLaw.CCP.S486_020
