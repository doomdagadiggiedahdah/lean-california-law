/-!
# Business and Professions Code § 17500.6

Status: **passed**

## The law

Stats. 2024, Ch. 513, Sec. 1 (AB 2426, 2023-24 session). In force from 2025-01-01.

**P01** (a) For purposes of this section, the following definitions apply:

**P02** (1) “Clear and conspicuous” means in a manner that clearly calls attention to the language, such as in larger type than the surrounding text, or in contrasting type, font, or color to the surrounding text of the same size, or set off from the surrounding text of the same size by symbols or other marks.

**P03** (2) “Digital application or game” means any application or game that a person accesses and manipulates using a specialized electronic gaming device, computer, mobile device, tablet, or other device with a display screen, including any add-ons or
additional content for that application or game.

**P04** (3) “Digital audio work” means a work that results from the fixation of a series of musical, spoken, or other sounds that are transferred electronically, including prerecorded or live songs, music, readings of books or other written materials, speeches, ringtones, or other sound recording.

**P05** (4) “Digital audiovisual work” means a series of related images that, when shown in succession, impart an impression of motion, together with accompanying sounds. “Digital audiovisual work” includes motion pictures, musicals, videos, news and entertainment programs, and live events.

**P06** (5) “Digital book” means a work that is generally recognized in the ordinary and usual sense as a
book that is transferred electronically, including a work of fiction or nonfiction.

**P07** (6) “Digital code” means a code that provides the person that holds the code a right to obtain an additional digital good, a digital audiovisual work, digital audio work, or digital book that may be obtained by any means, including tangible forms and electronic mail, regardless of whether the code is designated as song code, video code, or book code. “Digital code” includes codes used to access or obtain any specified digital goods, or any additional digital goods that have been previously purchased, and promotion cards or codes that are purchased by a retailer or other business entity for use by the retailer’s or entity’s customers.

**P08** (7) “Digital good” means a digital audiovisual work, digital audio
work, digital book, digital code, or digital application or game, whether electronically or digitally delivered or accessed. “Digital good” does not include a cable television service, satellite relay television service, or any other distribution of television, video, or radio service.

**P09** (b) (1) It shall be unlawful for a seller of a digital good to advertise or offer for sale a digital good to a purchaser with the terms “buy,” “purchase,” or any other term which a reasonable person would understand to confer an unrestricted ownership interest in the digital good, or alongside an option for a time-limited rental, unless either of the following occur:

**P10** (A) The seller receives at the time of each transaction an affirmative acknowledgment from the purchaser indicating
all of the following:

**P11** (i) That the purchaser is receiving a license to access the digital good.

**P12** (ii) A complete list of restrictions and conditions of the license.

**P13** (iii) That access to the digital good may be unilaterally revoked by the seller if they no longer hold a right to the digital good, if applicable.

**P14** (B) The seller provides to the consumer before executing each transaction a clear and conspicuous statement that does both of the following:

**P15** (i) States in plain language that “buying” or “purchasing” the digital good is a license.

**P16** (ii) Includes a hyperlink, QR code, or similar method to access the terms and conditions that provide full details on the license.

**P17** (2) Any affirmative acknowledgment from the purchaser or clear and conspicuous statement pursuant to paragraph (1) shall be distinct and separate from any other terms and conditions of the transaction that the purchaser acknowledges or agrees to.

**P18** (3) This section does not require a person to download a digital good, or prohibit a person from storing a digital good on a server for access through the internet.

**P19** (4) This section does not apply to any of the following:

**P20** (A) Any subscription-based service that advertises or offers for sale
access to any digital good solely for the duration of the subscription.

**P21** (B) Any digital good that is advertised or offered to a person for no monetary consideration.

**P22** (C) Any digital good that is advertised or offered to a person that the seller cannot revoke access to after the transaction, which includes making the digital good available at the time of purchase for permanent offline download to an external storage source to be used without a connection to the internet.
-/

/-!
## Choices made where the text is open

- The "unless either of the following occur" is read as attaching to the whole trigger, including the rental-alongside case, not only to the "buy"/"purchase" term.
- P17's "distinct and separate" requirement is applied to whichever route (acknowledgment or statement) the seller relies on.
- "If applicable" in P13 is taken from the revocationApplicable fact: when not applicable the revocation statement is not required.
- "Clear and conspicuous" (P02) is not computed; the header provides it only as conspicuousStatementGiven. Please confirm that is intended.
- Whether the exceptions in P19-P22 apply to the whole offer, or only to the digital good named, is read as the whole offer.
- The header has no fact for whether the seller is a "seller" or whether the acknowledgment was received "at the time of each transaction" separately from ackLicense; we take the header facts as already covering them.
-/

/-!
## Points a checker marked as unclear or missing

- In P13, 'if applicable' is read so that element (iii) is only needed when revocation for loss of rights could actually happen (`revocationApplicable`). That is a fair reading.
- P17 is modelled by one shared flag `distinctAndSeparate` for both the acknowledgment and the statement. You cannot say that the acknowledgment is separate but the statement is not, or the other way round. If one route meets P17 and the other does not, the result depends on how the user sets that one flag.
- Whether the statement is 'clear and conspicuous' (P02) is one input flag. The facts that make it so (larger type, contrasting font or color, set off by symbols) are not modelled.
-/

namespace CaliforniaLaw.BPC.S17500_6

/-- What kind of thing is being sold (P03-P08). -/
inductive GoodKind where
  /-- Application or game, including add-ons (P03). -/
  | applicationOrGame
  /-- Digital audio work (P04). -/
  | audioWork
  /-- Digital audiovisual work (P05). -/
  | audiovisualWork
  /-- Digital book (P06). -/
  | book
  /-- Digital code for a digital good (P07). -/
  | code
  /-- Cable, satellite relay, or other television, video, or radio distribution service; not a digital good (P08). -/
  | televisionOrRadioService
  /-- Anything else; not a digital good. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about one advertisement or offer for sale of a digital good, and one transaction. -/
structure Case where
  /-- Kind of thing offered (P03-P08). -/
  kind : GoodKind := GoodKind.other
  /-- The seller advertises or offers it using "buy," "purchase," or another term a reasonable person would understand to confer unrestricted ownership (P09). -/
  usesOwnershipTerm : Bool := false
  /-- The offer is made alongside an option for a time-limited rental (P09). -/
  offeredAlongsideRental : Bool := false
  /-- The seller receives, at the time of each transaction, an affirmative acknowledgment from the purchaser that the purchaser is receiving a license to access the digital good (P10, P11). -/
  ackLicense : Bool := false
  /-- That acknowledgment includes a complete list of restrictions and conditions of the license (P12). -/
  ackRestrictionsList : Bool := false
  /-- Revoking access if the seller no longer holds rights to the good applies to this good (P13, "if applicable"). -/
  revocationApplicable : Bool := false
  /-- That acknowledgment says access may be unilaterally revoked by the seller if it no longer holds a right to the good (P13). -/
  ackRevocation : Bool := false
  /-- The seller gives the consumer, before executing each transaction, a clear and conspicuous statement (P14). -/
  conspicuousStatementGiven : Bool := false
  /-- That statement says in plain language that "buying" or "purchasing" the good is a license (P15). -/
  statementSaysLicense : Bool := false
  /-- That statement includes a hyperlink, QR code, or similar method to the full license terms (P16). -/
  statementHasLink : Bool := false
  /-- The acknowledgment or statement is distinct and separate from other terms and conditions of the transaction (P17). -/
  distinctAndSeparate : Bool := false
  /-- The offer is for a subscription-based service giving access solely for the duration of the subscription (P20). -/
  isSubscriptionOnly : Bool := false
  /-- The good is offered for no monetary consideration (P21). -/
  noMonetaryConsideration : Bool := false
  /-- The seller cannot revoke access after the transaction, for example because the good is available for permanent offline download to external storage (P22). -/
  sellerCannotRevokeAccess : Bool := false
  deriving DecidableEq, Repr

/- Helper. "'Digital good' means a digital audiovisual work, digital audio work, digital book, digital code, or digital application or game ... 'Digital good' does not include a cable television service, satellite relay television service, or any other distribution of television, video, or radio service." -/
def isDigitalGood (c : Case) : Bool :=
  match c.kind with
  | GoodKind.applicationOrGame => true
  | GoodKind.audioWork => true
  | GoodKind.audiovisualWork => true
  | GoodKind.book => true
  | GoodKind.code => true
  | GoodKind.televisionOrRadioService => false
  | GoodKind.other => false

/- Helper. "(A) The seller receives at the time of each transaction an affirmative acknowledgment from the purchaser indicating all of the following: (i) license; (ii) complete list of restrictions and conditions; (iii) that access ... may be unilaterally revoked ..., if applicable." plus "(2) ... shall be distinct and separate from any other terms and conditions". -/
def acknowledgmentRoute (c : Case) : Bool :=
  c.ackLicense && c.ackRestrictionsList
    && (!c.revocationApplicable || c.ackRevocation)
    && c.distinctAndSeparate

/- Helper. "(B) The seller provides to the consumer before executing each transaction a clear and conspicuous statement that does both of the following: (i) States in plain language that 'buying' or 'purchasing' the digital good is a license. (ii) Includes a hyperlink, QR code, or similar method ..." plus the distinct-and-separate rule of (2). -/
def statementRoute (c : Case) : Bool :=
  c.conspicuousStatementGiven && c.statementSaysLicense && c.statementHasLink
    && c.distinctAndSeparate

/-- True if the seller's advertisement or offer is unlawful under this section: the good is a digital good, the ownership-term or rental condition is met, no exception in P19-P22 applies, and neither the acknowledgment route (P10-P13) nor the statement route (P14-P16) is satisfied together with the separateness requirement (P17). Does not cover remedies or penalties. -/
/- "It shall be unlawful for a seller of a digital good to advertise or offer for sale a digital good to a purchaser with the terms 'buy,' 'purchase,' or any other term which a reasonable person would understand to confer an unrestricted ownership interest in the digital good, or alongside an option for a time-limited rental, unless either of the following occur: (A) ... (B) ...
   This section does not apply to any of the following: (A) subscription-based service ...; (B) no monetary consideration; (C) the seller cannot revoke access after the transaction."
   The "unless" attaches to the whole trigger (ownership term OR rental). -/
def isUnlawfulOffer (c : Case) : Bool :=
  isDigitalGood c
    && (c.usesOwnershipTerm || c.offeredAlongsideRental)
    && !c.isSubscriptionOnly
    && !c.noMonetaryConsideration
    && !c.sellerCannotRevokeAccess
    && !(acknowledgmentRoute c || statementRoute c)

#guard isUnlawfulOffer { kind := GoodKind.book, usesOwnershipTerm := true } == true
#guard isUnlawfulOffer { kind := GoodKind.book } == false
#guard isUnlawfulOffer { kind := GoodKind.book, offeredAlongsideRental := true } == true
#guard isUnlawfulOffer { kind := GoodKind.televisionOrRadioService, usesOwnershipTerm := true } == false
#guard isUnlawfulOffer { kind := GoodKind.other, usesOwnershipTerm := true } == false
#guard isUnlawfulOffer { kind := GoodKind.code, usesOwnershipTerm := true, ackLicense := true, ackRestrictionsList := true, distinctAndSeparate := true } == false
#guard isUnlawfulOffer { kind := GoodKind.code, usesOwnershipTerm := true, ackLicense := true, ackRestrictionsList := true } == true
#guard isUnlawfulOffer { kind := GoodKind.code, usesOwnershipTerm := true, ackLicense := true, ackRestrictionsList := true, revocationApplicable := true, distinctAndSeparate := true } == true
#guard isUnlawfulOffer { kind := GoodKind.code, usesOwnershipTerm := true, ackLicense := true, ackRestrictionsList := true, revocationApplicable := true, ackRevocation := true, distinctAndSeparate := true } == false
#guard isUnlawfulOffer { kind := GoodKind.audioWork, usesOwnershipTerm := true, conspicuousStatementGiven := true, statementSaysLicense := true, statementHasLink := true, distinctAndSeparate := true } == false
#guard isUnlawfulOffer { kind := GoodKind.audioWork, usesOwnershipTerm := true, conspicuousStatementGiven := true, statementSaysLicense := true, statementHasLink := false, distinctAndSeparate := true } == true
#guard isUnlawfulOffer { kind := GoodKind.audiovisualWork, usesOwnershipTerm := true, isSubscriptionOnly := true } == false
#guard isUnlawfulOffer { kind := GoodKind.applicationOrGame, usesOwnershipTerm := true, noMonetaryConsideration := true } == false
#guard isUnlawfulOffer { kind := GoodKind.applicationOrGame, usesOwnershipTerm := true, sellerCannotRevokeAccess := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- book with buy, nothing given (P09): ownership term with no acknowledgment or statement
#guard (isUnlawfulOffer {kind := GoodKind.book, usesOwnershipTerm := true} == true)

-- app with buy (P03 P09): digital good
#guard (isUnlawfulOffer {kind := GoodKind.applicationOrGame, usesOwnershipTerm := true} == true)

-- code with buy (P07 P09): digital code is digital good
#guard (isUnlawfulOffer {kind := GoodKind.code, usesOwnershipTerm := true} == true)

-- audio with rental option (P04 P09): offered alongside time-limited rental
#guard (isUnlawfulOffer {kind := GoodKind.audioWork, offeredAlongsideRental := true} == true)

-- not digital good (P08): not a digital good
#guard (isUnlawfulOffer {kind := GoodKind.other, usesOwnershipTerm := true} == false)

-- TV service (P08): excluded from digital good
#guard (isUnlawfulOffer {kind := GoodKind.televisionOrRadioService, usesOwnershipTerm := true} == false)

-- no ownership term or rental (P09): trigger not met
#guard (isUnlawfulOffer {kind := GoodKind.book} == false)

-- acknowledgment route complete (P10 P11 P12 P13 P17): acknowledgment given; revocation not applicable
#guard (isUnlawfulOffer {kind := GoodKind.audiovisualWork, usesOwnershipTerm := true, ackLicense := true, ackRestrictionsList := true, distinctAndSeparate := true} == false)

-- acknowledgment not distinct (P10 P17): must be distinct and separate
#guard (isUnlawfulOffer {kind := GoodKind.audiovisualWork, usesOwnershipTerm := true, ackLicense := true, ackRestrictionsList := true, distinctAndSeparate := false} == true)

-- acknowledgment missing restrictions (P12): must include complete restrictions list
#guard (isUnlawfulOffer {kind := GoodKind.book, usesOwnershipTerm := true, ackLicense := true, distinctAndSeparate := true} == true)

-- revocation applicable not acknowledged (P13): revocation statement required when applicable
#guard (isUnlawfulOffer {kind := GoodKind.book, usesOwnershipTerm := true, ackLicense := true, ackRestrictionsList := true, revocationApplicable := true, distinctAndSeparate := true} == true)

-- revocation applicable and acknowledged (P13): all three items
#guard (isUnlawfulOffer {kind := GoodKind.book, usesOwnershipTerm := true, ackLicense := true, ackRestrictionsList := true, revocationApplicable := true, ackRevocation := true, distinctAndSeparate := true} == false)

-- statement route complete (P14 P15 P16 P17): statement route satisfied
#guard (isUnlawfulOffer {kind := GoodKind.book, usesOwnershipTerm := true, conspicuousStatementGiven := true, statementSaysLicense := true, statementHasLink := true, distinctAndSeparate := true} == false)

-- statement missing link (P16): link required
#guard (isUnlawfulOffer {kind := GoodKind.book, usesOwnershipTerm := true, conspicuousStatementGiven := true, statementSaysLicense := true, distinctAndSeparate := true} == true)

-- statement missing license wording (P15): must say buying is a license
#guard (isUnlawfulOffer {kind := GoodKind.book, usesOwnershipTerm := true, conspicuousStatementGiven := true, statementHasLink := true, distinctAndSeparate := true} == true)

-- statement not given/conspicuous (P14): clear and conspicuous statement required
#guard (isUnlawfulOffer {kind := GoodKind.book, usesOwnershipTerm := true, statementSaysLicense := true, statementHasLink := true, distinctAndSeparate := true} == true)

-- partial both routes (P10 P14): neither route complete
#guard (isUnlawfulOffer {kind := GoodKind.book, usesOwnershipTerm := true, ackLicense := true, conspicuousStatementGiven := true, statementSaysLicense := true, distinctAndSeparate := true} == true)

-- statement route rental option (P09 P14): statement route satisfied
#guard (isUnlawfulOffer {kind := GoodKind.audioWork, offeredAlongsideRental := true, conspicuousStatementGiven := true, statementSaysLicense := true, statementHasLink := true, distinctAndSeparate := true} == false)

-- subscription (P20): exception
#guard (isUnlawfulOffer {kind := GoodKind.audiovisualWork, usesOwnershipTerm := true, isSubscriptionOnly := true} == false)

-- free (P21): exception
#guard (isUnlawfulOffer {kind := GoodKind.applicationOrGame, usesOwnershipTerm := true, noMonetaryConsideration := true} == false)

-- cannot revoke (P22): exception
#guard (isUnlawfulOffer {kind := GoodKind.book, usesOwnershipTerm := true, sellerCannotRevokeAccess := true} == false)

end CaliforniaLaw.BPC.S17500_6
