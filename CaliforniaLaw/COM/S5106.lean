/-!
# Commercial Code § 5106

Status: **passed**

## The law

Stats. 1996, Ch. 176, Sec. 7 (SB 1599, 1995-96 session). In force from 1997-01-01.

**P01** (a) A letter of credit is issued and becomes enforceable according to its terms against the issuer when the issuer sends or otherwise transmits it to the person requested to advise or to the beneficiary.

**P02** A letter of credit is revocable only if it so provides.

**P03** (b) After a letter of credit is issued, rights and obligations of a beneficiary, applicant, confirmer, and issuer are not affected by an amendment or cancellation to which that person has not consented except to the extent the letter of credit provides that it is revocable or that the issuer may amend or cancel the letter of credit without that consent.

**P04** (c) If there is no stated expiration date or other provision that determines its duration, a letter of credit expires one year after its stated date of issuance or, if none is stated, after the date on which it is issued.

**P05** (d) A letter of credit that states that it is perpetual
expires five years after its stated date of issuance, or if none is stated, after the date on which it is issued.
-/

/-!
## Choices made where the text is open

- If a letter states an expiration date and also says it is perpetual, which governs? I let the stated date win (no default term), since P04 applies only without a duration provision.
- Does P03 treat a person who has not consented but where the letter says it is revocable as "affected"? I read yes (the exception applies), and only when an amendment or cancellation actually occurred.
- A letter that states it is perpetual and also has a stated expiration date or other duration provision: whether P05 (five years) or the stated provision governs is not settled by the words.
-/

/-!
## Points a checker marked as unclear or missing

- P03 gives no answer for an amendment made before issuance. The code says rights are not affected, which is a fair reading.
- for a letter that states it is perpetual and also has a stated expiration date or other duration provision, the code gives 5 years. P05 is unconditional on its face, so this is a fair reading, though such a letter is self-contradictory.
- the model returns a number of years rather than a date, so whether the base is the stated or the actual issuance date is not represented.
-/

namespace CaliforniaLaw.COM.S5106

/-- A letter of credit and what has happened to it (COM 5106). -/
structure Case where
  /-- The issuer has sent or otherwise transmitted the letter of credit to the person requested to advise or to the beneficiary (P01). -/
  issuerTransmitted : Bool := false
  /-- The letter of credit itself says it is revocable (P02, P03). -/
  providesRevocable : Bool := false
  /-- The letter of credit itself says the issuer may amend or cancel it without the consent of the affected person (P03). -/
  providesIssuerMayAmendOrCancelWithoutConsent : Bool := false
  /-- The beneficiary, applicant, confirmer or issuer whose rights are asked about consented to the amendment or cancellation (P03). -/
  personConsentedToAmendment : Bool := false
  /-- An amendment or cancellation was made after the letter of credit was issued (P03). -/
  amendedOrCancelledAfterIssue : Bool := false
  /-- The letter states an expiration date or has another provision that determines its duration (P04). -/
  hasExpirationOrDurationProvision : Bool := false
  /-- The letter states that it is perpetual (P05). -/
  statesPerpetual : Bool := false
  deriving DecidableEq, Repr

/-- Whether the letter of credit is issued and enforceable against the issuer under its terms (P01). True only once the issuer has transmitted it. Does NOT cover whether the beneficiary's presentation is honored. -/
/- (a) "A letter of credit is issued and becomes enforceable according to its terms against the issuer when
   the issuer sends or otherwise transmits it to the person requested to advise or to the beneficiary." -/
def enforceableAgainstIssuer (c : Case) : Bool := c.issuerTransmitted

/-- Whether the rights and obligations of the person asked about ARE affected by the amendment or cancellation (P03): true only if it was amended or cancelled and the person consented, or the letter provides it is revocable or that the issuer may amend or cancel without consent. Does NOT cover the validity of the amendment itself. -/
/- (a) "A letter of credit is revocable only if it so provides."
   (b) "After a letter of credit is issued, rights and obligations of a beneficiary, applicant, confirmer,
   and issuer are not affected by an amendment or cancellation to which that person has not consented
   except to the extent the letter of credit provides that it is revocable or that the issuer may amend or
   cancel the letter of credit without that consent." -/
def rightsAffectedByAmendment (c : Case) : Bool :=
  c.amendedOrCancelledAfterIssue &&
    (c.personConsentedToAmendment || c.providesRevocable ||
      c.providesIssuerMayAmendOrCancelWithoutConsent)

/-- Number of YEARS after the stated issuance date (or, if none stated, the actual issue date) that the letter expires by default: 1 (P04) or 5 if perpetual (P05). None if an expiration date or other duration provision applies, since the section then does not fix the term. Does NOT give calendar dates. -/
/- (c) "If there is no stated expiration date or other provision that determines its duration, a letter of
   credit expires one year after its stated date of issuance or, if none is stated, after the date on which
   it is issued."
   (d) "A letter of credit that states that it is perpetual expires five years after its stated date of
   issuance, or if none is stated, after the date on which it is issued."
   Reading: (d) is not limited by the condition in (c); a letter that states it is perpetual expires after
   five years whatever else it says. Otherwise an expiration/duration provision means no default. -/
def defaultExpiryYears (c : Case) : Option Nat :=
  if c.statesPerpetual then some 5
  else if c.hasExpirationOrDurationProvision then none
  else some 1

#guard enforceableAgainstIssuer {} == false
#guard enforceableAgainstIssuer { issuerTransmitted := true } == true
#guard rightsAffectedByAmendment {} == false
#guard rightsAffectedByAmendment { amendedOrCancelledAfterIssue := true } == false
#guard rightsAffectedByAmendment { amendedOrCancelledAfterIssue := true, personConsentedToAmendment := true } == true
#guard rightsAffectedByAmendment { amendedOrCancelledAfterIssue := true, providesRevocable := true } == true
#guard rightsAffectedByAmendment { amendedOrCancelledAfterIssue := true, providesIssuerMayAmendOrCancelWithoutConsent := true } == true
#guard rightsAffectedByAmendment { providesRevocable := true, personConsentedToAmendment := true } == false
#guard defaultExpiryYears {} == some 1
#guard defaultExpiryYears { statesPerpetual := true } == some 5
#guard defaultExpiryYears { hasExpirationOrDurationProvision := true } == none
#guard defaultExpiryYears { hasExpirationOrDurationProvision := true, statesPerpetual := true } == some 5

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- transmitted to beneficiary (P01): issued and enforceable when the issuer sends or transmits it
#guard (enforceableAgainstIssuer {issuerTransmitted := true} == true)

-- not transmitted (P01): not yet sent or transmitted, so not issued
#guard (enforceableAgainstIssuer {} == false)

-- transmitted revocable letter still enforceable (P01 P02): enforceable according to its terms once transmitted; revocability does not change issuance
#guard (enforceableAgainstIssuer {issuerTransmitted := true, providesRevocable := true} == true)

-- amendment without consent, no provisions (P03): rights not affected by amendment the person did not consent to
#guard (rightsAffectedByAmendment {issuerTransmitted := true, amendedOrCancelledAfterIssue := true} == false)

-- amendment with consent (P03): person consented
#guard (rightsAffectedByAmendment {amendedOrCancelledAfterIssue := true, personConsentedToAmendment := true} == true)

-- amendment, letter revocable (P02 P03): except to the extent the letter provides it is revocable
#guard (rightsAffectedByAmendment {amendedOrCancelledAfterIssue := true, providesRevocable := true} == true)

-- amendment, issuer may amend without consent (P03): letter provides issuer may amend or cancel without consent
#guard (rightsAffectedByAmendment {amendedOrCancelledAfterIssue := true, providesIssuerMayAmendOrCancelWithoutConsent := true} == true)

-- consent and revocable together (P03): both grounds present
#guard (rightsAffectedByAmendment {amendedOrCancelledAfterIssue := true, personConsentedToAmendment := true, providesRevocable := true} == true)

-- no amendment, revocable letter (P03): no amendment or cancellation was made, so nothing affects rights
#guard (rightsAffectedByAmendment {providesRevocable := true, personConsentedToAmendment := true} == false)

-- no amendment, nothing else (P03): no amendment
#guard (rightsAffectedByAmendment {} == false)

-- no duration provision default one year (P04): no stated expiration or duration provision: expires one year after issuance
#guard (defaultExpiryYears {} == some 1)

-- perpetual five years (P05): states it is perpetual: five years
#guard (defaultExpiryYears {statesPerpetual := true} == some 5)

-- stated expiration date (P04): an expiration date exists, so the one-year default does not apply
#guard (defaultExpiryYears {hasExpirationOrDurationProvision := true} == (none : Option Nat))

-- transmitted, no duration provision (P01 P04): transmission and revocability do not change the default term
#guard (defaultExpiryYears {issuerTransmitted := true, providesRevocable := true} == some 1)

-- audit 1 case 0 (whole section): Subdivision (d) is not limited by the 'no stated expiration date or other provision' condition, which governs only (c). A letter stating it is perpetual expires after five years whatever else it says. In any case the perpetual statement is itself the provision that sets its duration.
#guard (defaultExpiryYears { hasExpirationOrDurationProvision := true, statesPerpetual := true } == some 5)

end CaliforniaLaw.COM.S5106
