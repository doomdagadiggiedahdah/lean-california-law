/-!
# Civil Code § 1747.06

Status: **passed**

## The law

Stats. 1999, Ch. 423, Sec. 1 (SB 930, 1999-00 session). In force from 2000-07-01.

**P01** (a) A credit card issuer that mails an offer or solicitation to receive a credit card and, in response, receives a completed application for a credit card that lists an address that is different from the address on the offer or solicitation shall verify the change of address by contacting the person to whom the solicitation or offer was mailed.

**P02** (b) Notwithstanding any other provision of law, a person to whom an offer or solicitation to receive a
credit card is made shall not be liable for the unauthorized use of a credit card issued in response to that offer or solicitation if the credit card issuer does not verify the change of address pursuant to subdivision (a) prior to the issuance of the credit card, unless the credit card issuer proves that this person actually incurred the charge on the credit card.

**P03** (c) When a credit card issuer receives a written or oral request for a change of the cardholder’s billing address and then receives a written or oral request for an additional credit card within 10 days after the requested address change, the credit card issuer shall not mail the requested additional credit card to the new address or, alternatively, activate the requested additional credit card, unless the credit card issuer has verified the change of address.

**P04** (d) This section shall become operative on July 1,
2000.
-/

/-!
## Choices made where the text is open

- Is "within 10 days after the requested address change" inclusive of day 10 and of day 0 (same day)? I counted 0 to 10 inclusive.
- P02 says no liability if the issuer does not verify "prior to the issuance". I read it as: verification after issuance counts as not verified. I also required that the application address differs from the offer address, since the verification duty exists only then.
- P03 forbids mailing to the new address or activating, "unless the issuer has verified". I allow it if the change was verified at any time. The header does not say when verification happened relative to mailing or activation.
- "Contacting the person to whom the solicitation was mailed" is taken as the single fact addressVerifiedWithOfferee; what counts as adequate contact is for a court.
- The dates: I judge operativeness only by eventDate (on or after 2000-07-01). For P02 the relevant date could instead be when the card was issued; the header gives one date.
- Header gap: no fact says whether the additional-card request was for the same account or cardholder as the address-change request; I assume it was.
- P02 when the application address did not differ from the offer address (no change of address to verify): whether "does not verify the change of address pursuant to subdivision (a)" can apply at all.
- P02 when no card was issued or no unauthorized use occurred: the function's answer to a moot question is not fixed by the text.
- P03 when the additional card request comes on the same day as the address change (0 days): whether that is "within 10 days after".
- P03 when the address change request was received before July 1, 2000 but the additional card request after it.
-/

/-!
## Points a checker marked as unclear or missing

- P03 'shall not mail ... to the new address or, alternatively, activate' can be read as letting the issuer choose which of the two to refrain from; the code returns a single Bool that forbids 'mail to new address or activate' together when unverified. The doc limits the claim to that combined question, so this is a fair simplification.
- P03 '10 days after the requested address change' is modeled as days between the change request and the additional-card request, 0..10 inclusive.
- P02 shield is applied only where P01 applied (operative date, offer mailed, application received, address differs); this matches the 'pursuant to subdivision (a)' wording.
-/

namespace CaliforniaLaw.CIV.S1747_06

/-- A calendar date. -/
structure Date where
  /-- Year, e.g. 2000. -/
  year : Nat := 0
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month 1-31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about one credit card issuer's dealings with one person. -/
structure Case where
  /-- The date on which the events in question happen (P04: section operative July 1, 2000). -/
  eventDate : Date := {}
  /-- P01: the issuer mailed an offer or solicitation to receive a credit card. -/
  offerMailed : Bool := false
  /-- P01: the issuer received a completed application in response to that offer. -/
  completedApplicationReceived : Bool := false
  /-- P01: the application lists an address different from the address on the offer or solicitation. -/
  applicationAddressDiffers : Bool := false
  /-- P01/P02: the issuer verified the change of address by contacting the person to whom the offer was mailed. -/
  addressVerifiedWithOfferee : Bool := false
  /-- P02: the verification (if any) happened before the card was issued. -/
  verifiedBeforeIssuance : Bool := false
  /-- P02: a card was issued in response to the offer or solicitation. -/
  cardIssued : Bool := false
  /-- P02: the card was used without authorization (the question is about liability for that use). -/
  unauthorizedUse : Bool := false
  /-- P02: the issuer proves that the offeree actually incurred the charge. -/
  issuerProvesPersonIncurredCharge : Bool := false
  /-- P03: the issuer received a written or oral request to change the cardholder's billing address. -/
  billingAddressChangeRequested : Bool := false
  /-- P03: days between the billing address change request and a later request for an additional card;
  `none` if there was no additional card request. -/
  daysToAdditionalCardRequest : Option Nat := none
  /-- P03: the issuer verified the billing address change. -/
  billingChangeVerified : Bool := false
  deriving DecidableEq, Repr

-- Helpers (not part of the header).
/-- Sortable number for a date. -/
def dateKey (d : Date) : Nat := d.year * 10000 + d.month * 100 + d.day

/- P04: "This section shall become operative on July 1, 2000." On or after that date. -/
def isOperative (c : Case) : Bool := Nat.ble 20000701 (dateKey c.eventDate)

/-- Additional card requested within 10 days (0 to 10 inclusive) after the address change request. -/
def requestWithinTenDays (c : Case) : Bool :=
  match c.daysToAdditionalCardRequest with
  | some d => Nat.ble d 10
  | none => false

/-- Whether P01 obliges the issuer to verify the address change with the offeree (true = obliged).
Does not cover the consequences of failing to verify. -/
/- P01: "(a) A credit card issuer that mails an offer or solicitation to receive a credit card and, in
   response, receives a completed application for a credit card that lists an address that is different
   from the address on the offer or solicitation shall verify the change of address by contacting the
   person to whom the solicitation or offer was mailed." -/
def mustVerifyAddress (c : Case) : Bool :=
  isOperative c && c.offerMailed && c.completedApplicationReceived && c.applicationAddressDiffers

/-- Whether under P02 the offeree is NOT liable for the unauthorized use (true = not liable under this section).
Does not cover other grounds of liability or non-liability. -/
/- P02: "(b) Notwithstanding any other provision of law, a person to whom an offer or solicitation to
   receive a credit card is made shall not be liable for the unauthorized use of a credit card issued in
   response to that offer or solicitation if the credit card issuer does not verify the change of address
   pursuant to subdivision (a) prior to the issuance of the credit card, unless the credit card issuer
   proves that this person actually incurred the charge on the credit card."
   "Unless" attaches to the whole non-liability rule. Verification counts only if done before issuance.
   Subdivision (a) must apply (address differs). -/
def offereeNotLiable (c : Case) : Bool :=
  mustVerifyAddress c && c.cardIssued && c.unauthorizedUse
    && !(c.addressVerifiedWithOfferee && c.verifiedBeforeIssuance)
    && !c.issuerProvesPersonIncurredCharge

/-- Whether under P03 the issuer is allowed to mail the additional card to the new address or activate it (true = allowed).
Does not cover mailing to the old address. -/
/- P03: "(c) When a credit card issuer receives a written or oral request for a change of the cardholder's
   billing address and then receives a written or oral request for an additional credit card within 10
   days after the requested address change, the credit card issuer shall not mail the requested
   additional credit card to the new address or, alternatively, activate the requested additional credit
   card, unless the credit card issuer has verified the change of address."
   Forbidden only when: change requested, additional card requested within 10 days, and not verified. -/
def mayMailOrActivateAdditionalCard (c : Case) : Bool :=
  !(isOperative c && c.billingAddressChangeRequested && requestWithinTenDays c && !c.billingChangeVerified)

def base : Case :=
  { eventDate := { year := 2000, month := 7, day := 1 }, offerMailed := true,
    completedApplicationReceived := true, applicationAddressDiffers := true,
    cardIssued := true, unauthorizedUse := true }

#guard mustVerifyAddress base == true
#guard mustVerifyAddress { base with eventDate := { year := 2000, month := 6, day := 30 } } == false
#guard mustVerifyAddress { base with applicationAddressDiffers := false } == false
#guard mustVerifyAddress { base with offerMailed := false } == false
#guard offereeNotLiable base == true
#guard offereeNotLiable { base with addressVerifiedWithOfferee := true, verifiedBeforeIssuance := true } == false
#guard offereeNotLiable { base with addressVerifiedWithOfferee := true, verifiedBeforeIssuance := false } == true
#guard offereeNotLiable { base with issuerProvesPersonIncurredCharge := true } == false
#guard offereeNotLiable { base with unauthorizedUse := false } == false
#guard offereeNotLiable { base with eventDate := { year := 2000, month := 6, day := 30 } } == false
#guard mayMailOrActivateAdditionalCard { base with billingAddressChangeRequested := true, daysToAdditionalCardRequest := some 10 } == false
#guard mayMailOrActivateAdditionalCard { base with billingAddressChangeRequested := true, daysToAdditionalCardRequest := some 11 } == true
#guard mayMailOrActivateAdditionalCard { base with billingAddressChangeRequested := true, daysToAdditionalCardRequest := some 10, billingChangeVerified := true } == true
#guard mayMailOrActivateAdditionalCard { base with billingAddressChangeRequested := true, daysToAdditionalCardRequest := none } == true
#guard mayMailOrActivateAdditionalCard { base with billingAddressChangeRequested := false, daysToAdditionalCardRequest := some 3 } == true
#guard mayMailOrActivateAdditionalCard { base with billingAddressChangeRequested := true, daysToAdditionalCardRequest := some 0 } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- must verify changed address (P01): mailed offer, completed application with different address
#guard (mustVerifyAddress {eventDate := ⟨2005, 1, 1⟩, offerMailed := true, completedApplicationReceived := true, applicationAddressDiffers := true} == true)

-- no mailed offer (P01): duty only when issuer mails offer
#guard (mustVerifyAddress {eventDate := ⟨2005, 1, 1⟩, offerMailed := false, completedApplicationReceived := true, applicationAddressDiffers := true} == false)

-- same address (P01): duty only when address differs
#guard (mustVerifyAddress {eventDate := ⟨2005, 1, 1⟩, offerMailed := true, completedApplicationReceived := true, applicationAddressDiffers := false} == false)

-- no completed application (P01): duty arises on receipt of completed application
#guard (mustVerifyAddress {eventDate := ⟨2005, 1, 1⟩, offerMailed := true, completedApplicationReceived := false, applicationAddressDiffers := true} == false)

-- day before operative (P01 P04): section operative July 1, 2000
#guard (mustVerifyAddress {eventDate := ⟨2000, 6, 30⟩, offerMailed := true, completedApplicationReceived := true, applicationAddressDiffers := true} == false)

-- operative day (P01 P04): section operative on July 1, 2000
#guard (mustVerifyAddress {eventDate := ⟨2000, 7, 1⟩, offerMailed := true, completedApplicationReceived := true, applicationAddressDiffers := true} == true)

-- day after operative (P01 P04): after operative date
#guard (mustVerifyAddress {eventDate := ⟨2000, 7, 2⟩, offerMailed := true, completedApplicationReceived := true, applicationAddressDiffers := true} == true)

-- unverified offeree not liable (P01 P02): issuer did not verify change of address before issuance
#guard (offereeNotLiable {eventDate := ⟨2005, 1, 1⟩, offerMailed := true, completedApplicationReceived := true, applicationAddressDiffers := true, cardIssued := true, unauthorizedUse := true} == true)

-- verified before issuance (P02): verification done prior to issuance, P02 protection does not arise
#guard (offereeNotLiable {eventDate := ⟨2005, 1, 1⟩, offerMailed := true, completedApplicationReceived := true, applicationAddressDiffers := true, cardIssued := true, unauthorizedUse := true, addressVerifiedWithOfferee := true, verifiedBeforeIssuance := true} == false)

-- verified only after issuance (P02): must verify prior to issuance
#guard (offereeNotLiable {eventDate := ⟨2005, 1, 1⟩, offerMailed := true, completedApplicationReceived := true, applicationAddressDiffers := true, cardIssued := true, unauthorizedUse := true, addressVerifiedWithOfferee := true, verifiedBeforeIssuance := false} == true)

-- issuer proves offeree incurred (P02): unless issuer proves person actually incurred the charge
#guard (offereeNotLiable {eventDate := ⟨2005, 1, 1⟩, offerMailed := true, completedApplicationReceived := true, applicationAddressDiffers := true, cardIssued := true, unauthorizedUse := true, issuerProvesPersonIncurredCharge := true} == false)

-- not liable before operative date (P02 P04): section not yet operative
#guard (offereeNotLiable {eventDate := ⟨2000, 6, 30⟩, offerMailed := true, completedApplicationReceived := true, applicationAddressDiffers := true, cardIssued := true, unauthorizedUse := true} == false)

-- not liable on operative date (P02 P04): section operative July 1, 2000
#guard (offereeNotLiable {eventDate := ⟨2000, 7, 1⟩, offerMailed := true, completedApplicationReceived := true, applicationAddressDiffers := true, cardIssued := true, unauthorizedUse := true} == true)

-- extra card 9 days unverified (P03): request within 10 days, change not verified
#guard (mayMailOrActivateAdditionalCard {eventDate := ⟨2005, 1, 1⟩, billingAddressChangeRequested := true, daysToAdditionalCardRequest := some 9} == false)

-- extra card 10 days unverified (P03): 10 days is within 10 days
#guard (mayMailOrActivateAdditionalCard {eventDate := ⟨2005, 1, 1⟩, billingAddressChangeRequested := true, daysToAdditionalCardRequest := some 10} == false)

-- extra card 11 days unverified (P03): outside 10-day window
#guard (mayMailOrActivateAdditionalCard {eventDate := ⟨2005, 1, 1⟩, billingAddressChangeRequested := true, daysToAdditionalCardRequest := some 11} == true)

-- extra card 5 days verified (P03): unless issuer has verified change
#guard (mayMailOrActivateAdditionalCard {eventDate := ⟨2005, 1, 1⟩, billingAddressChangeRequested := true, daysToAdditionalCardRequest := some 5, billingChangeVerified := true} == true)

-- no address change request (P03): restriction triggered only by an address change request
#guard (mayMailOrActivateAdditionalCard {eventDate := ⟨2005, 1, 1⟩, billingAddressChangeRequested := false, daysToAdditionalCardRequest := some 5} == true)

-- no additional card request (P03): no additional card request, no restriction
#guard (mayMailOrActivateAdditionalCard {eventDate := ⟨2005, 1, 1⟩, billingAddressChangeRequested := true, daysToAdditionalCardRequest := (none : Option Nat)} == true)

-- extra card before operative date (P03 P04): section not yet operative
#guard (mayMailOrActivateAdditionalCard {eventDate := ⟨2000, 6, 30⟩, billingAddressChangeRequested := true, daysToAdditionalCardRequest := some 5} == true)

-- extra card on operative date (P03 P04): operative July 1, 2000, unverified within 10 days
#guard (mayMailOrActivateAdditionalCard {eventDate := ⟨2000, 7, 1⟩, billingAddressChangeRequested := true, daysToAdditionalCardRequest := some 5} == false)

end CaliforniaLaw.CIV.S1747_06
