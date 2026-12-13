/-!
# Civil Code § 3335

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** For willfully holding over real property, by a person who entered upon the same, as guardian or trustee for an infant, or by right of an estate terminable with any life or lives, after the termination of the trust or particular estate, without the consent of the party immediately entitled after such termination, the measure of damages is the value of the profits received during such holding over.
-/

/-!
## Choices made where the text is open

- "guardian or trustee for an infant": I read it as either guardian for an infant or trustee for an infant (both give the same entry basis in the header).
- "Value of the profits received" is given as a fact; whether it means gross or net profits is not decided here.
- Consent is read as consent of the party immediately entitled; the header has one flag for it.
-/

namespace CaliforniaLaw.CIV.S3335

/-- How the person entered the property (P01). -/
inductive EntryBasis where
  /-- Entered as guardian or trustee for an infant. -/
  | guardianOrTrusteeForInfant
  /-- Entered by right of an estate terminable with a life or lives. -/
  | terminableLifeEstate
  /-- Any other basis. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about one holding over of real property (P01). -/
structure Case where
  /-- Basis of entry (P01). -/
  entry : EntryBasis := .other
  /-- The holding over was willful (P01). -/
  willful : Bool := false
  /-- The trust or particular estate has terminated (P01). -/
  trustOrEstateTerminated : Bool := false
  /-- The party immediately entitled after termination consented to the holding over (P01). -/
  consentGiven : Bool := false
  /-- Value of profits received during the holding over, in cents (P01). -/
  profitsReceivedCents : Nat := 0
  deriving DecidableEq, Repr

/-- Damages, in cents, for willfully holding over under this section: the value of profits received during the holding over; 0 if the section does not apply. Does NOT cover other remedies or other damages. -/
-- "For willfully holding over real property, by a person who entered upon the same, as guardian or trustee for an infant, or by right of an estate
-- terminable with any life or lives, after the termination of the trust or particular estate, without the consent of the party immediately entitled
-- after such termination, the measure of damages is the value of the profits received during such holding over."
-- All of: qualifying entry, willful, terminated, no consent.
def damagesCents (c : Case) : Nat :=
  let entryOk :=
    match c.entry with
    | .guardianOrTrusteeForInfant => true
    | .terminableLifeEstate => true
    | .other => false
  if entryOk && c.willful && c.trustOrEstateTerminated && !c.consentGiven then c.profitsReceivedCents else 0

-- Tests
def okCase : Case :=
  { entry := .guardianOrTrusteeForInfant, willful := true, trustOrEstateTerminated := true,
    consentGiven := false, profitsReceivedCents := 500 }

#guard damagesCents okCase = 500
#guard damagesCents { okCase with entry := .terminableLifeEstate } = 500
#guard damagesCents { okCase with entry := .other } = 0
#guard damagesCents { okCase with willful := false } = 0
#guard damagesCents { okCase with trustOrEstateTerminated := false } = 0
#guard damagesCents { okCase with consentGiven := true } = 0
#guard damagesCents { okCase with profitsReceivedCents := 0 } = 0
#guard damagesCents { okCase with profitsReceivedCents := 1 } = 1
#guard damagesCents {} = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- guardian holds over (P01): measure is value of profits received
#guard (damagesCents {entry := .guardianOrTrusteeForInfant, willful := true, trustOrEstateTerminated := true, consentGiven := false, profitsReceivedCents := 500000} == 500000)

-- life estate holds over (P01): estate terminable with lives
#guard (damagesCents {entry := .terminableLifeEstate, willful := true, trustOrEstateTerminated := true, consentGiven := false, profitsReceivedCents := 500000} == 500000)

-- life estate other amount (P01): profits received
#guard (damagesCents {entry := .terminableLifeEstate, willful := true, trustOrEstateTerminated := true, profitsReceivedCents := 123456} == 123456)

-- other entry (P01): section only covers guardian/trustee or life estate
#guard (damagesCents {entry := .other, willful := true, trustOrEstateTerminated := true, consentGiven := false, profitsReceivedCents := 500000} == 0)

-- not willful (P01): must be willful
#guard (damagesCents {entry := .guardianOrTrusteeForInfant, willful := false, trustOrEstateTerminated := true, consentGiven := false, profitsReceivedCents := 500000} == 0)

-- not terminated (P01): holding over is after termination
#guard (damagesCents {entry := .guardianOrTrusteeForInfant, willful := true, trustOrEstateTerminated := false, consentGiven := false, profitsReceivedCents := 500000} == 0)

-- life estate not terminated (P01): after termination only
#guard (damagesCents {entry := .terminableLifeEstate, willful := true, trustOrEstateTerminated := false, profitsReceivedCents := 500000} == 0)

-- consent given (P01): without consent required
#guard (damagesCents {entry := .guardianOrTrusteeForInfant, willful := true, trustOrEstateTerminated := true, consentGiven := true, profitsReceivedCents := 500000} == 0)

-- life estate with consent (P01): without consent required
#guard (damagesCents {entry := .terminableLifeEstate, willful := true, trustOrEstateTerminated := true, consentGiven := true, profitsReceivedCents := 500000} == 0)

-- zero profits (P01): profits are zero
#guard (damagesCents {entry := .guardianOrTrusteeForInfant, willful := true, trustOrEstateTerminated := true, profitsReceivedCents := 0} == 0)

-- one cent profits (P01): profits received
#guard (damagesCents {entry := .guardianOrTrusteeForInfant, willful := true, trustOrEstateTerminated := true, profitsReceivedCents := 1} == 1)

-- guardian, neither willful nor terminated (P01): two conditions missing
#guard (damagesCents {entry := .guardianOrTrusteeForInfant, willful := false, trustOrEstateTerminated := false, profitsReceivedCents := 500000} == 0)

-- defaults (P01): other entry, not willful
#guard (damagesCents {} == 0)

end CaliforniaLaw.CIV.S3335
