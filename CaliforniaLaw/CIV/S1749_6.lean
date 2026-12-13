/-!
# Civil Code § 1749.6

Status: **passed**

## The law

Stats. 2002, Ch. 997, Sec. 1 (AB 2473, 2001-02 session). In force from 2003-01-01.

**P01** (a) A gift certificate constitutes value held in trust by the issuer of the gift certificate on behalf of the beneficiary of the gift certificate.

**P02** The value represented by the gift certificate belongs to the beneficiary, or to the legal representative of the beneficiary to the extent provided by law, and not to the issuer.

**P03** (b) An issuer of a gift certificate who is in bankruptcy shall continue to honor a gift certificate issued prior to the date of the bankruptcy filing on the
grounds that the value of the gift certificate constitutes trust property of the beneficiary.

**P04** (c) (1) This section does not alter the terms of a gift certificate.

**P05** The terms of a gift certificate may not make its redemption or other use invalid in the event of a bankruptcy.

**P06** (2) This section does not require, unless otherwise required by law, the issuer of a gift certificate to:

**P07** (A) Redeem a gift certificate for cash.

**P08** (B) Replace a gift certificate that has been lost or stolen.

**P09** (C) Maintain a separate account for the funds used to purchase the gift certificate.

**P10** (d) (1) This section
does not create an interest in favor of the beneficiary of the gift certificate in any specific property of the issuer.

**P11** (2) This section does not create a fiduciary or quasi-fiduciary relationship between the beneficiary of the gift certificates and the issuer, unless otherwise provided by law.

**P12** (3) The issuer of a gift certificate has no obligation to pay interest on the value of the gift certificate held in trust under this section, unless otherwise provided by law.
-/

/-!
## Choices made where the text is open

- "Unless otherwise required by law" in (c)(2) is read as: this section adds no duty to redeem for cash or replace, but the duty exists if other law requires it (and the holder asks). Please confirm that "unless" attaches to the whole list (A)-(C).
- "Issued prior to the date of the bankruptcy filing" is read as strictly before; the header only has a flag.
- P01, P02, P04 and P09-P12 are not modelled; the header has no outputs for ownership, trust, or fiduciary questions.
- `mustHonorCertificate` when the issuer is not in bankruptcy: P03 is limited to bankruptcy, but P01-P02 make the value trust property of the beneficiary in all cases.
- `mustHonorCertificate` for a certificate issued after the bankruptcy filing.
- `mustRedeemForCash` / `mustReplaceLost` when another law requires it: "does not require, unless otherwise required by law" could be read as the section passing that duty through, or as the section itself imposing nothing.
-/

/-!
## Points a checker marked as unclear or missing

- mustRedeemForCash / mustReplaceLost return true when other law requires it. Strictly, this section itself never requires it (P06 'does not require, unless otherwise required by law'); treating the 'unless' as passing the other law's duty through is a fair reading.
- issuedBeforeFiling is a bool; a certificate issued on the filing date must be reported as false ('prior to').
- P09 separate account, P10 no interest in specific property, P11 no fiduciary relationship, and P12 no interest obligation (each 'unless otherwise provided by law') are not modeled.
-/

namespace CaliforniaLaw.CIV.S1749_6

/-- Facts about a gift certificate issuer (Civ. Code 1749.6). -/
structure Case where
  /-- The issuer is in bankruptcy (P03). -/
  issuerInBankruptcy : Bool := false
  /-- The certificate was issued before the date of the bankruptcy filing (P03). -/
  issuedBeforeFiling : Bool := false
  /-- The holder asks to redeem the certificate for cash (P07). -/
  seeksCashRedemption : Bool := false
  /-- Another law requires cash redemption (P06). -/
  otherLawRequiresCash : Bool := false
  /-- The holder asks for replacement of a lost or stolen certificate (P08). -/
  seeksReplacement : Bool := false
  /-- Another law requires replacement (P06). -/
  otherLawRequiresReplacement : Bool := false
  /-- The certificate's terms purport to make redemption invalid on bankruptcy (P05). -/
  termsInvalidateOnBankruptcy : Bool := false
  deriving DecidableEq, Repr

/-- Whether the issuer must honor the certificate because of this section (P03, P05). Does not cover other duties under other law. -/
/- (b) "An issuer of a gift certificate who is in bankruptcy shall continue to honor a gift
certificate issued prior to the date of the bankruptcy filing" and (c)(1) "The terms of a gift
certificate may not make its redemption or other use invalid in the event of a bankruptcy."
So terms purporting to invalidate on bankruptcy do not change the answer. -/
def mustHonorCertificate (c : Case) : Bool :=
  c.issuerInBankruptcy && c.issuedBeforeFiling

/-- Whether this section requires the issuer to redeem the certificate for cash (P06-P07). -/
/- (c)(2) "This section does not require, unless otherwise required by law, the issuer of a gift
certificate to: (A) Redeem a gift certificate for cash." Required only where other law requires
it and the holder asks. -/
def mustRedeemForCash (c : Case) : Bool :=
  c.seeksCashRedemption && c.otherLawRequiresCash

/-- Whether this section requires the issuer to replace a lost or stolen certificate (P06, P08). -/
/- (c)(2)(B) "Replace a gift certificate that has been lost or stolen." Required only where
other law requires it and the holder asks. -/
def mustReplaceLost (c : Case) : Bool :=
  c.seeksReplacement && c.otherLawRequiresReplacement

#guard mustHonorCertificate { issuerInBankruptcy := true, issuedBeforeFiling := true } == true
#guard mustHonorCertificate { issuerInBankruptcy := true, issuedBeforeFiling := false } == false
#guard mustHonorCertificate { issuerInBankruptcy := false, issuedBeforeFiling := true } == false
#guard mustHonorCertificate { issuerInBankruptcy := true, issuedBeforeFiling := true, termsInvalidateOnBankruptcy := true } == true
#guard mustHonorCertificate {} == false
#guard mustRedeemForCash { seeksCashRedemption := true } == false
#guard mustRedeemForCash { seeksCashRedemption := true, otherLawRequiresCash := true } == true
#guard mustRedeemForCash { otherLawRequiresCash := true } == false
#guard mustReplaceLost { seeksReplacement := true } == false
#guard mustReplaceLost { seeksReplacement := true, otherLawRequiresReplacement := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- bankrupt, issued before filing (P03): shall continue to honor
#guard (mustHonorCertificate {issuerInBankruptcy := true, issuedBeforeFiling := true} == true)

-- bankrupt, terms invalidate on bankruptcy (P03 P05): terms may not make redemption invalid on bankruptcy
#guard (mustHonorCertificate {issuerInBankruptcy := true, issuedBeforeFiling := true, termsInvalidateOnBankruptcy := true} == true)

-- bankrupt, holder seeks cash (P03): still must honor the certificate
#guard (mustHonorCertificate {issuerInBankruptcy := true, issuedBeforeFiling := true, seeksCashRedemption := true} == true)

-- bankrupt, holder seeks replacement (P03): duty to honor unchanged
#guard (mustHonorCertificate {issuerInBankruptcy := true, issuedBeforeFiling := true, seeksReplacement := true} == true)

-- cash, no other law (P06 P07): section does not require cash redemption
#guard (mustRedeemForCash {seeksCashRedemption := true} == false)

-- cash in bankruptcy (P03 P07): honoring is not cash redemption
#guard (mustRedeemForCash {issuerInBankruptcy := true, issuedBeforeFiling := true, seeksCashRedemption := true} == false)

-- cash default (P07): no cash duty
#guard (mustRedeemForCash {} == false)

-- cash with invalidating terms (P05 P07): no cash duty
#guard (mustRedeemForCash {issuerInBankruptcy := true, issuedBeforeFiling := true, termsInvalidateOnBankruptcy := true, seeksCashRedemption := true} == false)

-- cash, only replacement law (P06 P07): other law covers replacement, not cash
#guard (mustRedeemForCash {seeksCashRedemption := true, otherLawRequiresReplacement := true} == false)

-- lost card, no other law (P06 P08): section does not require replacement
#guard (mustReplaceLost {seeksReplacement := true} == false)

-- lost card in bankruptcy (P03 P08): no replacement duty
#guard (mustReplaceLost {issuerInBankruptcy := true, issuedBeforeFiling := true, seeksReplacement := true} == false)

-- replacement default (P08): no duty
#guard (mustReplaceLost {} == false)

-- replacement, only cash law (P06 P08): cash law does not require replacement
#guard (mustReplaceLost {seeksReplacement := true, otherLawRequiresCash := true} == false)

end CaliforniaLaw.CIV.S1749_6
