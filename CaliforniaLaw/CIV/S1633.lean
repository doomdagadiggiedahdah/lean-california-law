/-!
# Civil Code § 1633

Status: **passed**

## The law

Stats. 1999, Ch. 213, Sec. 1 (SB 1124, 1999-00 session). In force from 1999-07-28.

**P01** (a) Notwithstanding any other provision of law, an application by a prospective customer to enter into a brokerage agreement with a broker-dealer, which application is transmitted electronically and is accompanied by the prospective customer’s electronic signature or digital signature as described in subdivisions (d), (e), (f), and (g), shall be deemed, upon acceptance by the broker-dealer, to be a fully executed, valid, enforceable, and irrevocable written contract, unless grounds exist which would render any other contract invalid,
unenforceable, or revocable.

**P02** (b) Nothing in this section abrogates or limits any existing law that would otherwise apply to contracts governed by this section, or any theory of liability or any remedy otherwise available at law.

**P03** (c) “Broker-dealer,” for purposes of this section, means any broker-dealer licensed pursuant to Part 3 (commencing with Section 25200) of Division 1 of Title 4 of the Corporations Code or exempted from licensing pursuant thereto.

**P04** (d) “Electronic” means relating to technology having electrical, digital, magnetic, wireless, optical, electromagnetic, or similar capabilities.

**P05** (e) “Electronic record” means a record created, generated, sent, communicated, received, or stored electronically.

**P06** (f) “Electronic signature” means an electronic sound, symbol, or process attached to or logically associated with an electronic record and executed or adopted by a person with the intent to sign the electronic record.

**P07** (g) “Digital signature,” for the purposes of this section, means an electronic identifier, created by a computer, that is intended by the party using it to have the same force and effect as the use of a manual signature.

**P08** The use of a digital signature shall have the same force or effect as a manual signature if it embodies all of the following attributes:

**P09** (1) It is unique to the person using it.

**P10** (2) It is capable of verification.

**P11** (3) It is under the sole control of the person using
it.

**P12** (4) It is linked to data in a manner that if the data is changed, the digital signature is invalidated.

**P13** (h) The use of an electronic signature or digital signature shall have the same force or effect as a manual signature.

**P14** (i) The application that is transmitted electronically pursuant to subdivision (a) shall comply with all applicable federal and state securities laws and regulations relating to disclosures to prospective customers.

**P15** Unless those laws and regulations currently require disclosures to be displayed or printed in bold, to be of specific type or print size, and to be placed prominently at specified locations within the application, the disclosures shall be displayed prominently and printed in capital letters, in bold type and displayed or printed immediately above the signature line.

**P16** Disclosures
shall be written in plain English.

**P17** The full text of the disclosures shall be contained in the application as required by this subdivision.

**P18** (j) Whenever a disclosure to a prospective customer is required under federal or state law or regulation to be confirmed as having been made, the application that is transmitted electronically pursuant to subdivision (a) shall provide a means by which the prospective customer shall confirm that he or she has read the disclosure.
-/

/-!
## Choices made where the text is open

- P13 (h) says any electronic or digital signature has the same force as a manual signature, while P08 says a digital signature has that force "if it embodies all of the following attributes". I required all four attributes for a digital signature, as the header says. Should (h) mean no attributes are needed?
- (a) refers to a signature "as described in subdivisions (d), (e), (f), and (g)". I treated the (g) attributes as part of that description.
- (i) and (j) are written as duties of the application ("shall comply"), not expressly as conditions of the deeming in (a). I treated non-compliance as stopping the deeming. Is that right?
- Whether the disclosure rules are "currently required" to look different (P15) is folded into the single fact disclosuresCompliant.
- A signature of kind "other" (such as a manual one) on an electronic application is treated as not qualifying under (a).
- A digital signature lacking one of the four P09-P12 attributes: P01 refers to a digital signature "as described in" (g) including P08, but P13 says the use of a digital signature has the same force as a manual signature without conditions; left out.
- Whether failing the disclosure requirements of subdivision (i) or the confirmation means of (j) stops the application being deemed a contract under (a); the section imposes these as duties but does not say the consequence; left out.
-/

/-!
## Points a checker marked as unclear or missing

- P08 gives a digital signature the force of a manual signature only if it has all four attributes (P09-P12), while P13 gives any electronic or digital signature that force without conditions. P01 only requires a 'digital signature as described in' (g), and P07 defines that without the attributes. The code requires all four attributes. That is a fair way to resolve the conflict, but not the only one.
- If disclosure failures under P14 also break securities laws, those may be real invalidity grounds. They are captured separately by groundsOfInvalidity, which is why the counterexamples above rely on this section's own format and confirmation duties.
- audit 1 case 0: Reading 1 (false): subdivision (j) makes this a mandatory condition of the very application that (a) deems a contract, so an application without the means is not one that (a) deems a contract. Reading 2 (true): (a) sets out its own conditions (electronic transmission, signature, acceptance, no general grounds of invalidity) 'notwithstanding any other provision of law', and (j) imposes a duty without saying that breaking it defeats the deeming. The words support both readings.
- audit 1 case 1: Reading 1 (false): subdivision (i) makes disclosure compliance mandatory for the application that (a) treats as a contract, so a non-compliant application does not get the deeming. Reading 2 (true): (a)'s only listed exception is grounds that would make any other contract invalid, and (i) states a duty with no consequence attached, so non-compliance leads to other remedies (see (b)) rather than taking away (a)'s effect. Both readings can be defended.
-/

namespace CaliforniaLaw.CIV.S1633

/-- The kind of signature on the application (P06-P08, P13). -/
inductive SignatureKind where
  /-- No signature. -/
  | none
  /-- An electronic sound, symbol or process attached to or logically associated with the electronic record (P06). -/
  | electronic
  /-- A computer-created electronic identifier intended by its user to have the force of a manual signature (P07). -/
  | digital
  /-- Some other kind of signature, such as a manual one. -/
  | other
  deriving DecidableEq, Repr

/-- One electronically transmitted application to enter a brokerage agreement (P01). -/
structure Case where
  /-- The application is by a prospective customer to enter into a brokerage agreement with a broker-dealer (P01). -/
  isBrokerageApplication : Bool := true
  /-- The application was transmitted electronically (P01). -/
  transmittedElectronically : Bool := false
  /-- The other party is a broker-dealer licensed under Corporations Code Part 3 of Division 1 of Title 4, or exempt from licensing (P03). -/
  isLicensedOrExemptBrokerDealer : Bool := false
  /-- Kind of signature that accompanies the application (P01, P06, P07). -/
  signature : SignatureKind := SignatureKind.none
  /-- For an electronic signature: it was executed or adopted with intent to sign the record (P06). -/
  signedWithIntentToSign : Bool := false
  /-- For a digital signature: it is unique to the person using it (P09). -/
  digitalUnique : Bool := false
  /-- For a digital signature: it is capable of verification (P10). -/
  digitalVerifiable : Bool := false
  /-- For a digital signature: it is under the sole control of the person using it (P11). -/
  digitalSoleControl : Bool := false
  /-- For a digital signature: it is linked to data so that changing the data invalidates it (P12). -/
  digitalLinkedToData : Bool := false
  /-- The broker-dealer accepted the application (P01). -/
  acceptedByBrokerDealer : Bool := false
  /-- Grounds exist that would make any other contract invalid, unenforceable or revocable (P01). -/
  groundsOfInvalidity : Bool := false
  /-- The application's disclosures meet subdivision (i): comply with applicable securities laws, are prominent, in capital letters and bold type immediately above the signature line unless those laws specify otherwise, in plain English, and fully contained in the application (P14-P17). -/
  disclosuresCompliant : Bool := true
  /-- Where law requires a disclosure to be confirmed as made, the application provides a means for the customer to confirm having read it. True if no confirmation is required (P18). -/
  confirmationMeansProvided : Bool := true
  deriving DecidableEq, Repr

/-- Whether the signature is a qualifying electronic signature (with intent to sign) or a digital signature with all four attributes. -/
def signatureQualifies (c : Case) : Bool :=
  match c.signature with
  | SignatureKind.electronic => c.signedWithIntentToSign
  | SignatureKind.digital =>
      c.digitalUnique && c.digitalVerifiable && c.digitalSoleControl && c.digitalLinkedToData
  | SignatureKind.none => false
  | SignatureKind.other => false

/-- True if the application is deemed, upon acceptance, a fully executed, valid, enforceable and irrevocable written contract under subdivision (a): it is a broker-dealer brokerage application transmitted electronically with a qualifying electronic or digital signature (a digital one needs all four attributes), accepted, with no grounds of invalidity, and compliant with the disclosure (i) and confirmation (j) requirements. Does not cover other law or remedies (P02). -/
/- (a): "an application by a prospective customer to enter into a brokerage agreement with a
   broker-dealer, which application is transmitted electronically and is accompanied by the
   prospective customer's electronic signature or digital signature ... shall be deemed, upon
   acceptance by the broker-dealer, to be a fully executed, valid, enforceable, and irrevocable
   written contract, unless grounds exist which would render any other contract invalid,
   unenforceable, or revocable."
   (g): digital signature "shall have the same force or effect as a manual signature if it embodies
   all of the following attributes: (1) unique ... (2) capable of verification (3) sole control
   (4) linked to data".
   (i): "The application ... shall comply with all applicable federal and state securities laws ...
   disclosures shall be written in plain English." (j): application "shall provide a means by which
   the prospective customer shall confirm that he or she has read the disclosure."
   Readings: (i) and (j) are conditions of the deeming, as the header describes. -/
def deemedExecutedContract (c : Case) : Bool :=
  c.isBrokerageApplication && c.transmittedElectronically && c.isLicensedOrExemptBrokerDealer
    && signatureQualifies c && c.acceptedByBrokerDealer && !c.groundsOfInvalidity
    && c.disclosuresCompliant && c.confirmationMeansProvided

def goodApp : Case :=
  { transmittedElectronically := true, isLicensedOrExemptBrokerDealer := true,
    signature := SignatureKind.electronic, signedWithIntentToSign := true,
    acceptedByBrokerDealer := true }

#guard deemedExecutedContract goodApp == true
#guard deemedExecutedContract { goodApp with acceptedByBrokerDealer := false } == false
#guard deemedExecutedContract { goodApp with transmittedElectronically := false } == false
#guard deemedExecutedContract { goodApp with isLicensedOrExemptBrokerDealer := false } == false
#guard deemedExecutedContract { goodApp with signedWithIntentToSign := false } == false
#guard deemedExecutedContract { goodApp with signature := SignatureKind.other } == false
#guard deemedExecutedContract { goodApp with signature := SignatureKind.none } == false
#guard deemedExecutedContract { goodApp with groundsOfInvalidity := true } == false
#guard deemedExecutedContract { goodApp with disclosuresCompliant := false } == false
#guard deemedExecutedContract { goodApp with confirmationMeansProvided := false } == false
#guard deemedExecutedContract { goodApp with isBrokerageApplication := false } == false
#guard deemedExecutedContract { goodApp with signature := SignatureKind.digital, digitalUnique := true, digitalVerifiable := true, digitalSoleControl := true, digitalLinkedToData := true } == true
#guard deemedExecutedContract { goodApp with signature := SignatureKind.digital, digitalUnique := true, digitalVerifiable := true, digitalSoleControl := true } == false
#guard deemedExecutedContract { goodApp with signature := SignatureKind.digital, digitalVerifiable := true, digitalSoleControl := true, digitalLinkedToData := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- electronic signature all met (P01 P03 P06): electronic transmission, electronic signature, accepted, no invalidity
#guard (deemedExecutedContract {transmittedElectronically := true, isLicensedOrExemptBrokerDealer := true, signature := SignatureKind.electronic, signedWithIntentToSign := true, acceptedByBrokerDealer := true} == true)

-- digital signature all four attributes (P01 P07 P08): digital signature with all attributes
#guard (deemedExecutedContract {transmittedElectronically := true, isLicensedOrExemptBrokerDealer := true, signature := SignatureKind.digital, digitalUnique := true, digitalVerifiable := true, digitalSoleControl := true, digitalLinkedToData := true, acceptedByBrokerDealer := true} == true)

-- not accepted (P01): upon acceptance by the broker-dealer
#guard (deemedExecutedContract {transmittedElectronically := true, isLicensedOrExemptBrokerDealer := true, signature := SignatureKind.electronic, signedWithIntentToSign := true, acceptedByBrokerDealer := false} == false)

-- grounds of invalidity (P01): unless grounds exist rendering any other contract invalid
#guard (deemedExecutedContract {transmittedElectronically := true, isLicensedOrExemptBrokerDealer := true, signature := SignatureKind.electronic, signedWithIntentToSign := true, acceptedByBrokerDealer := true, groundsOfInvalidity := true} == false)

-- not transmitted electronically (P01): must be transmitted electronically
#guard (deemedExecutedContract {transmittedElectronically := false, isLicensedOrExemptBrokerDealer := true, signature := SignatureKind.electronic, signedWithIntentToSign := true, acceptedByBrokerDealer := true} == false)

-- not a broker-dealer (P01 P03): must be a licensed or exempt broker-dealer
#guard (deemedExecutedContract {transmittedElectronically := true, isLicensedOrExemptBrokerDealer := false, signature := SignatureKind.electronic, signedWithIntentToSign := true, acceptedByBrokerDealer := true} == false)

-- not a brokerage application (P01): only brokerage agreement applications
#guard (deemedExecutedContract {isBrokerageApplication := false, transmittedElectronically := true, isLicensedOrExemptBrokerDealer := true, signature := SignatureKind.electronic, signedWithIntentToSign := true, acceptedByBrokerDealer := true} == false)

-- no signature (P01): must be accompanied by electronic or digital signature
#guard (deemedExecutedContract {transmittedElectronically := true, isLicensedOrExemptBrokerDealer := true, signature := SignatureKind.none, acceptedByBrokerDealer := true} == false)

-- other signature (P01): not electronic or digital
#guard (deemedExecutedContract {transmittedElectronically := true, isLicensedOrExemptBrokerDealer := true, signature := SignatureKind.other, signedWithIntentToSign := true, acceptedByBrokerDealer := true} == false)

-- electronic without intent (P01 P06): electronic signature requires intent to sign
#guard (deemedExecutedContract {transmittedElectronically := true, isLicensedOrExemptBrokerDealer := true, signature := SignatureKind.electronic, signedWithIntentToSign := false, acceptedByBrokerDealer := true} == false)

-- digital accepted but invalidity grounds (P01 P08): grounds of invalidity
#guard (deemedExecutedContract {transmittedElectronically := true, isLicensedOrExemptBrokerDealer := true, signature := SignatureKind.digital, digitalUnique := true, digitalVerifiable := true, digitalSoleControl := true, digitalLinkedToData := true, acceptedByBrokerDealer := true, groundsOfInvalidity := true} == false)

-- digital not accepted (P01 P08): not accepted
#guard (deemedExecutedContract {transmittedElectronically := true, isLicensedOrExemptBrokerDealer := true, signature := SignatureKind.digital, digitalUnique := true, digitalVerifiable := true, digitalSoleControl := true, digitalLinkedToData := true, acceptedByBrokerDealer := false} == false)

-- default (P01): nothing met
#guard (deemedExecutedContract {} == false)

end CaliforniaLaw.CIV.S1633
