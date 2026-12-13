/-!
# Commercial Code § 8209

Status: **passed**

## The law

Stats. 1996, Ch. 497, Sec. 9 (SB 1591, 1995-96 session). In force from 1997-01-01.

**P01** A lien in favor of an issuer upon a certificated security is valid against a purchaser only if the right of the issuer to the lien is noted conspicuously on the security certificate.
-/

/-!
## Choices made where the text is open

- Whether a notation is "conspicuous" is a question for a court; I take it from the notationConspicuous fact.
- "Only if" makes the notation a necessary condition. The function returns true when it is met, but the lien may still be invalid for other reasons not in this section.
-/

/-!
## Points a checker marked as unclear or missing

- 'only if' states a necessary condition. The code also treats it as sufficient: it returns true whenever the lien is noted conspicuously. That is the natural reading, given the function only tests the P01 condition.
- The section does not cover liens on uncertificated securities, but the code returns false for them. Its documentation says this means 'condition not met' and is not a finding that the lien is invalid.
-/

namespace CaliforniaLaw.COM.S8209

/-- Facts about an issuer's lien on a security and a purchaser (P01). -/
structure Case where
  /-- P01: the security is a certificated security (has a security certificate). -/
  isCertificated : Bool := true
  /-- P01: the issuer's right to the lien is noted on the security certificate. -/
  lienNotedOnCertificate : Bool := false
  /-- P01: if noted, the notation is conspicuous (whether it is conspicuous is one yes/no, left to the court). -/
  notationConspicuous : Bool := false
  deriving DecidableEq, Repr

/-- True when the issuer's lien on the certificated security meets the P01 condition for being valid against a purchaser (noted conspicuously on the certificate). Does NOT cover whether the lien is valid for other reasons, nor liens on uncertificated securities (returns false then). -/
/- P01: "A lien in favor of an issuer upon a certificated security is valid against a purchaser only if the right of
   the issuer to the lien is noted conspicuously on the security certificate."
   "Only if" gives a necessary condition: certificated, noted on the certificate, and conspicuous. -/
def lienValidAgainstPurchaser (c : Case) : Bool :=
  c.isCertificated && c.lienNotedOnCertificate && c.notationConspicuous

#guard lienValidAgainstPurchaser { lienNotedOnCertificate := true, notationConspicuous := true } == true
#guard lienValidAgainstPurchaser { lienNotedOnCertificate := true, notationConspicuous := false } == false
#guard lienValidAgainstPurchaser { lienNotedOnCertificate := false, notationConspicuous := true } == false
#guard lienValidAgainstPurchaser { lienNotedOnCertificate := false, notationConspicuous := false } == false
#guard lienValidAgainstPurchaser { isCertificated := false, lienNotedOnCertificate := true, notationConspicuous := true } == false
#guard lienValidAgainstPurchaser {} == false
#guard lienValidAgainstPurchaser { isCertificated := true, lienNotedOnCertificate := true, notationConspicuous := true } != false
#guard lienValidAgainstPurchaser { isCertificated := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- noted conspicuously (P01): right to lien noted conspicuously on certificate
#guard (lienValidAgainstPurchaser {isCertificated := true, lienNotedOnCertificate := true, notationConspicuous := true} == true)

-- noted but not conspicuous (P01): notation must be conspicuous
#guard (lienValidAgainstPurchaser {isCertificated := true, lienNotedOnCertificate := true, notationConspicuous := false} == false)

-- not noted (P01): valid only if noted
#guard (lienValidAgainstPurchaser {isCertificated := true, lienNotedOnCertificate := false, notationConspicuous := false} == false)

-- not noted, conspicuous flag set (P01): no notation on certificate
#guard (lienValidAgainstPurchaser {isCertificated := true, lienNotedOnCertificate := false, notationConspicuous := true} == false)

-- uncertificated, noted conspicuously (P01): function covers only certificated securities; returns false otherwise
#guard (lienValidAgainstPurchaser {isCertificated := false, lienNotedOnCertificate := true, notationConspicuous := true} == false)

-- uncertificated, noted not conspicuous (P01): not certificated and not conspicuous
#guard (lienValidAgainstPurchaser {isCertificated := false, lienNotedOnCertificate := true, notationConspicuous := false} == false)

-- uncertificated, not noted (P01): nothing noted
#guard (lienValidAgainstPurchaser {isCertificated := false, lienNotedOnCertificate := false, notationConspicuous := false} == false)

-- uncertificated, conspicuous flag only (P01): nothing noted
#guard (lienValidAgainstPurchaser {isCertificated := false, lienNotedOnCertificate := false, notationConspicuous := true} == false)

-- defaults (P01): default: certificated but not noted
#guard (lienValidAgainstPurchaser {} == false)

-- default certificated, noted conspicuously (P01): default isCertificated true; condition met
#guard (lienValidAgainstPurchaser {lienNotedOnCertificate := true, notationConspicuous := true} == true)

-- conspicuousness decides when noted (P01): only the conspicuous notation satisfies the condition
#guard (lienValidAgainstPurchaser {lienNotedOnCertificate := true, notationConspicuous := true} != lienValidAgainstPurchaser {lienNotedOnCertificate := true, notationConspicuous := false})

-- notation decides when conspicuous (P01): must actually be noted on the certificate
#guard (lienValidAgainstPurchaser {lienNotedOnCertificate := true, notationConspicuous := true} != lienValidAgainstPurchaser {lienNotedOnCertificate := false, notationConspicuous := true})

end CaliforniaLaw.COM.S8209
