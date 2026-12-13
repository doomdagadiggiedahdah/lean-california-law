/-!
# Commercial Code § 3420

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 6 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** (a) The law applicable to conversion of personal property applies to instruments.

**P02** An instrument is also converted if it is taken by transfer, other than a negotiation, from a person not entitled to enforce the instrument or a bank makes or obtains payment with respect to the instrument for a person not entitled to enforce the instrument or receive payment.

**P03** An action for conversion of an instrument may not be brought by (1) the issuer or acceptor of the instrument or (2) a payee or indorsee who did not receive delivery of the instrument either
directly or through delivery to an agent or a copayee.

**P04** (b) In an action under subdivision (a), the measure of liability is presumed to be the amount payable on the instrument, but recovery may not exceed the amount of the plaintiff’s interest in the instrument.

**P05** (c) A representative, other than a depositary bank, who has in good faith dealt with an instrument or its proceeds on behalf of one who was not the person entitled to enforce the instrument is not liable in conversion to that person beyond the amount of any proceeds that it has not paid out.
-/

/-!
## Choices made where the text is open

- The measure of liability is only "presumed" to be the amount payable; the presumption may be rebutted. The function returns the maximum as min(amount payable, plaintiff's interest) and does not model rebuttal.
- Does the (c) protection apply when the representative is not otherwise liable at all, or only reduces liability to unpaid proceeds? I capped at unpaid proceeds.
- Whether a person is "not entitled to enforce" and whether payment was in "good faith" are single yes/no facts in the header; a person may want to check them.
- The measure is only "presumed" to be the amount payable; a case where the presumption is rebutted is not modeled.
-/

/-!
## Points a checker marked as unclear or missing

- P04 says the measure of liability is only 'presumed' to be the amount payable; the code treats it as fixed (min of amount payable and plaintiff's interest). Rebutting the presumption cannot be expressed, but the model is a fair reading of the default rule.
- P05 caps liability 'to that person' (the person entitled to enforce). The code applies the cap to any plaintiff whenever defendantIsGoodFaithRepresentative is true. Because the flag's definition already covers acting for someone not entitled, this is a fair reading.
- The depositary-bank exclusion and the good-faith requirement in P05 are folded into the single flag defendantIsGoodFaithRepresentative, so they cannot be tested separately.
-/

namespace CaliforniaLaw.COM.S3420

/-- Facts about a conversion action over an instrument (COM 3420). -/
structure Case where
  /-- The instrument was converted under ordinary personal-property conversion law (P01). -/
  convertedUnderGeneralLaw : Bool := false
  /-- The defendant took the instrument by transfer, other than a negotiation, from a person not entitled to enforce it (P02). -/
  takenByNonNegotiationTransfer : Bool := false
  /-- The defendant is a bank that made or obtained payment for a person not entitled to enforce the instrument or receive payment (P02). -/
  bankPaidForNonEntitledPerson : Bool := false
  /-- The plaintiff is the issuer or acceptor of the instrument (P03). -/
  plaintiffIsIssuerOrAcceptor : Bool := false
  /-- The plaintiff is a payee or indorsee who did not receive delivery, directly or through an agent or copayee (P03). -/
  plaintiffPayeeWithoutDelivery : Bool := false
  /-- Amount payable on the instrument, in cents (P04). -/
  amountPayableCents : Nat := 0
  /-- The plaintiff's interest in the instrument, in cents (P04). -/
  plaintiffInterestCents : Nat := 0
  /-- The defendant is a representative other than a depositary bank who dealt with the instrument or proceeds in good faith for one not entitled to enforce it (P05). -/
  defendantIsGoodFaithRepresentative : Bool := false
  /-- Proceeds in cents the representative has not yet paid out (P05). -/
  unpaidProceedsCents : Nat := 0
  deriving DecidableEq, Repr

/-- True if the plaintiff may bring a conversion action: the instrument was converted (P01, P02) and the plaintiff is not barred by P03. Does NOT cover amounts. -/
/- (a) "The law applicable to conversion of personal property applies to instruments. An instrument
   is also converted if it is taken by transfer, other than a negotiation, from a person not entitled
   to enforce the instrument or a bank makes or obtains payment with respect to the instrument for a
   person not entitled to enforce the instrument or receive payment. An action for conversion of an
   instrument may not be brought by (1) the issuer or acceptor of the instrument or (2) a payee or
   indorsee who did not receive delivery of the instrument either directly or through delivery to an
   agent or a copayee." -/
def mayBringConversion (c : Case) : Bool :=
  (c.convertedUnderGeneralLaw || c.takenByNonNegotiationTransfer || c.bankPaidForNonEntitledPerson) &&
  !(c.plaintiffIsIssuerOrAcceptor || c.plaintiffPayeeWithoutDelivery)

/-- Maximum recovery in cents against the defendant if the action succeeds: the presumed measure (amount payable) capped at the plaintiff's interest, and for a good-faith representative also capped at unpaid proceeds. 0 if no action may be brought. -/
/- (b) "the measure of liability is presumed to be the amount payable on the instrument, but recovery
   may not exceed the amount of the plaintiff's interest in the instrument."
   (c) "A representative, other than a depositary bank, who has in good faith dealt with an instrument
   or its proceeds on behalf of one who was not the person entitled to enforce the instrument is not
   liable in conversion to that person beyond the amount of any proceeds that it has not paid out." -/
def maxRecoveryCents (c : Case) : Nat :=
  if mayBringConversion c then
    let base := Nat.min c.amountPayableCents c.plaintiffInterestCents
    if c.defendantIsGoodFaithRepresentative then Nat.min base c.unpaidProceedsCents else base
  else 0

/- Tests -/
def convC : Case :=
  { convertedUnderGeneralLaw := true, amountPayableCents := 10000, plaintiffInterestCents := 6000 }

#guard mayBringConversion convC = true
#guard mayBringConversion {} = false
#guard mayBringConversion { takenByNonNegotiationTransfer := true } = true
#guard mayBringConversion { bankPaidForNonEntitledPerson := true } = true
#guard mayBringConversion { convC with plaintiffIsIssuerOrAcceptor := true } = false
#guard mayBringConversion { convC with plaintiffPayeeWithoutDelivery := true } = false
#guard maxRecoveryCents convC = 6000
#guard maxRecoveryCents { convC with plaintiffInterestCents := 10000 } = 10000
#guard maxRecoveryCents { convC with plaintiffInterestCents := 12000 } = 10000
#guard maxRecoveryCents { convC with defendantIsGoodFaithRepresentative := true, unpaidProceedsCents := 4000 } = 4000
#guard maxRecoveryCents { convC with defendantIsGoodFaithRepresentative := true, unpaidProceedsCents := 7000 } = 6000
#guard maxRecoveryCents { convC with plaintiffIsIssuerOrAcceptor := true } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- general conversion, ordinary plaintiff (P01 P03): converted, not barred
#guard (mayBringConversion {convertedUnderGeneralLaw := true} == true)

-- non-negotiation transfer (P02): also converted
#guard (mayBringConversion {takenByNonNegotiationTransfer := true} == true)

-- bank paid for non-entitled (P02): also converted
#guard (mayBringConversion {bankPaidForNonEntitledPerson := true} == true)

-- no conversion (P01 P02): nothing converted
#guard (mayBringConversion {} == false)

-- issuer plaintiff (P03): issuer/acceptor barred
#guard (mayBringConversion {convertedUnderGeneralLaw := true, plaintiffIsIssuerOrAcceptor := true} == false)

-- payee without delivery (P03): payee without delivery barred
#guard (mayBringConversion {takenByNonNegotiationTransfer := true, plaintiffPayeeWithoutDelivery := true} == false)

-- interest less than amount (P04): capped at interest
#guard (maxRecoveryCents {convertedUnderGeneralLaw := true, amountPayableCents := 100000, plaintiffInterestCents := 50000} == 50000)

-- interest more than amount (P04): presumed amount payable
#guard (maxRecoveryCents {convertedUnderGeneralLaw := true, amountPayableCents := 50000, plaintiffInterestCents := 100000} == 50000)

-- interest equals amount (P04): equal
#guard (maxRecoveryCents {convertedUnderGeneralLaw := true, amountPayableCents := 70000, plaintiffInterestCents := 70000} == 70000)

-- good-faith rep, unpaid proceeds lower (P04 P05): not liable beyond unpaid proceeds
#guard (maxRecoveryCents {convertedUnderGeneralLaw := true, amountPayableCents := 100000, plaintiffInterestCents := 80000, defendantIsGoodFaithRepresentative := true, unpaidProceedsCents := 20000} == 20000)

-- good-faith rep, all paid out (P05): no unpaid proceeds
#guard (maxRecoveryCents {convertedUnderGeneralLaw := true, amountPayableCents := 100000, plaintiffInterestCents := 100000, defendantIsGoodFaithRepresentative := true, unpaidProceedsCents := 0} == 0)

-- good-faith rep, unpaid proceeds higher (P04 P05): interest cap is lower
#guard (maxRecoveryCents {convertedUnderGeneralLaw := true, amountPayableCents := 100000, plaintiffInterestCents := 60000, defendantIsGoodFaithRepresentative := true, unpaidProceedsCents := 90000} == 60000)

-- barred plaintiff recovers 0 (P03): no action
#guard (maxRecoveryCents {convertedUnderGeneralLaw := true, plaintiffIsIssuerOrAcceptor := true, amountPayableCents := 100000, plaintiffInterestCents := 100000} == 0)

-- not converted recovers 0 (P01): no action
#guard (maxRecoveryCents {amountPayableCents := 100000, plaintiffInterestCents := 100000} == 0)

-- non-rep ignores unpaid proceeds (P04 P05): P05 cap only for good-faith representative
#guard (maxRecoveryCents {bankPaidForNonEntitledPerson := true, amountPayableCents := 100000, plaintiffInterestCents := 100000, unpaidProceedsCents := 10} == 100000)

end CaliforniaLaw.COM.S3420
