/-!
# Commercial Code § 3303

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 6 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** (a) An instrument is issued or transferred for value if any of the following apply:

**P02** (1) The instrument is issued or transferred for a promise of performance, to the extent the promise has been performed.

**P03** (2) The transferee acquires a security interest or other lien in the instrument other than a lien obtained by judicial proceeding.

**P04** (3) The instrument
is issued or transferred as payment of, or as security for, an antecedent claim against any person, whether or not the claim is due.

**P05** (4) The instrument is issued or transferred in exchange for a negotiable instrument.

**P06** (5) The instrument is issued or transferred in exchange for the incurring of an irrevocable obligation to a third party by the person taking the instrument.

**P07** (b) “Consideration” means any consideration sufficient to support a simple contract.

**P08** The drawer or maker of an instrument has a defense if the instrument is issued without consideration.

**P09** If an instrument is issued for a promise of performance, the issuer has a defense to the extent performance of the promise is due and the promise has not been performed.

**P10** If an instrument is issued for value as stated in subdivision (a), the instrument is also issued
for consideration.
-/

/-!
## Choices made where the text is open

- (a)(1) "to the extent the promise has been performed": I treat any performance above zero as making the instrument "for value" as a whole (yes or no). The text may mean only the performed portion is for value.
- Where the promise is partly performed and the issuer also has sufficient consideration, I give the defense only for the due, unperformed part, capped at the face amount.
- The partial defense in P09 is applied only when the issuance was for a promise of performance; I ignore due-unperformed amounts if the flag is off.
- Whether "consideration sufficient to support a simple contract" exists is taken from the header fact, not decided from the text.
- Instrument issued for an entirely unperformed promise with hasSufficientConsideration false: whether the defense is the full face (no consideration) or only the due unperformed part (P09), since a promise is ordinarily consideration for a simple contract.
-/

/-!
## Points a checker marked as unclear or missing

- P02 gives value only 'to the extent' performed, but isIssuedForValue is a Bool that is true on any performance. The amount of value is not modeled, though the defense amount still tracks the due, unperformed part.
- whether a bare unperformed promise is itself 'consideration sufficient to support a simple contract' is left to the hasSufficientConsideration fact. If it is left false, the code grants a full-amount defense even when performance is not yet due.
-/

namespace CaliforniaLaw.COM.S3303

/-- Facts about one event, an issuance or a transfer of the instrument (P01-P10). -/
structure Event where
  /-- Made for a promise of performance (P02, P09). -/
  forPromiseOfPerformance : Bool := false
  /-- Portion of that promise, in cents, that has been performed (P02). -/
  promisePerformedCents : Nat := 0
  /-- Portion of that promise, in cents, whose performance is due and not performed (P09). -/
  promiseDueUnperformedCents : Nat := 0
  /-- The transferee or taker acquires a security interest or other lien in the instrument, other than a lien obtained by judicial proceeding (P03). -/
  nonJudicialLienAcquired : Bool := false
  /-- Made as payment of, or security for, an antecedent claim against any person, due or not (P04). -/
  forAntecedentClaim : Bool := false
  /-- Made in exchange for a negotiable instrument (P05). -/
  inExchangeForNegotiableInstrument : Bool := false
  /-- Made in exchange for the taker incurring an irrevocable obligation to a third party (P06). -/
  inExchangeForIrrevocableObligationToThirdParty : Bool := false
  /-- There was consideration sufficient to support a simple contract for this event (P07), regardless of whether value was given. -/
  hasSufficientConsideration : Bool := false
  deriving DecidableEq, Repr

/-- Facts about an instrument, its original issuance, and a possible later transfer (P01-P10). -/
structure Case where
  /-- Face amount of the instrument in cents (P08). -/
  instrumentAmountCents : Nat := 0
  /-- The original issuance of the instrument by its drawer or maker. Only this event matters to the drawer's or maker's defense (P08, P09). -/
  issuance : Event := {}
  /-- A later transfer of the instrument by a holder, if any; none if there was none. Does not affect the drawer's or maker's defense (P01). -/
  transfer : Option Event := none
  deriving DecidableEq, Repr

-- (a) "An instrument is issued or transferred for value if any of the following apply:
-- (1) ... for a promise of performance, to the extent the promise has been performed.
-- (2) The transferee acquires a security interest or other lien ... other than a lien
-- obtained by judicial proceeding. (3) ... as payment of, or as security for, an antecedent
-- claim against any person, whether or not the claim is due. (4) ... in exchange for a
-- negotiable instrument. (5) ... in exchange for the incurring of an irrevocable obligation
-- to a third party by the person taking the instrument."
-- "To the extent performed" is read as: some performance (> 0) makes the promise basis apply.
def eventForValue (e : Event) : Bool :=
  (e.forPromiseOfPerformance && decide (e.promisePerformedCents > 0)) ||
  e.nonJudicialLienAcquired || e.forAntecedentClaim ||
  e.inExchangeForNegotiableInstrument || e.inExchangeForIrrevocableObligationToThirdParty

/-- True if the original issuance was for value (P01-P06): any of the five bases applies; the promise basis counts only to the extent performed, so some performance must have occurred.
Does NOT cover how much value or any transfer. -/
def isIssuedForValue (c : Case) : Bool := eventForValue c.issuance

/-- True if there is a later transfer and it was for value (P01-P06), by the same five bases; false if there was no transfer.
Does NOT cover issuance. -/
def isTransferredForValue (c : Case) : Bool :=
  match c.transfer with
  | none => false
  | some e => eventForValue e

/-- Amount in cents of the instrument as to which the drawer or maker has a defense (P08, P09), looking only at the issuance: the full face amount if issued without consideration (consideration exists if issued for value, P10, or sufficient consideration was present); otherwise the due, unperformed part of the promise, capped at the face amount; zero if neither.
Does NOT cover other defenses or a transfer's consideration. -/
-- "The drawer or maker of an instrument has a defense if the instrument is issued without
-- consideration. If an instrument is issued for a promise of performance, the issuer has a
-- defense to the extent performance of the promise is due and the promise has not been
-- performed. If an instrument is issued for value as stated in subdivision (a), the
-- instrument is also issued for consideration."
def defenseAmountCents (c : Case) : Nat :=
  let hasConsideration := eventForValue c.issuance || c.issuance.hasSufficientConsideration
  if !hasConsideration then c.instrumentAmountCents
  else if c.issuance.forPromiseOfPerformance then
    min c.issuance.promiseDueUnperformedCents c.instrumentAmountCents
  else 0

-- value: each of five bases alone
#guard isIssuedForValue { issuance := { forPromiseOfPerformance := true, promisePerformedCents := 1 } }
#guard !(isIssuedForValue { issuance := { forPromiseOfPerformance := true, promisePerformedCents := 0 } })
#guard isIssuedForValue { issuance := { nonJudicialLienAcquired := true } }
#guard isIssuedForValue { issuance := { forAntecedentClaim := true } }
#guard isIssuedForValue { issuance := { inExchangeForNegotiableInstrument := true } }
#guard isIssuedForValue { issuance := { inExchangeForIrrevocableObligationToThirdParty := true } }
#guard !(isIssuedForValue {})
#guard !(isIssuedForValue { issuance := { promisePerformedCents := 5 } })
-- transfer
#guard !(isTransferredForValue {})
#guard isTransferredForValue { transfer := some { forAntecedentClaim := true } }
#guard !(isTransferredForValue { transfer := some {} })
#guard !(isTransferredForValue { issuance := { forAntecedentClaim := true } })
#guard !(isIssuedForValue { transfer := some { forAntecedentClaim := true } })
-- defense amount
#guard defenseAmountCents { instrumentAmountCents := 10000 } = 10000
#guard defenseAmountCents { instrumentAmountCents := 10000, issuance := { hasSufficientConsideration := true } } = 0
#guard defenseAmountCents { instrumentAmountCents := 10000, issuance := { forAntecedentClaim := true } } = 0
#guard defenseAmountCents { instrumentAmountCents := 10000, issuance := { forPromiseOfPerformance := true, promisePerformedCents := 6000, promiseDueUnperformedCents := 4000 } } = 4000
#guard defenseAmountCents { instrumentAmountCents := 10000, issuance := { forPromiseOfPerformance := true, promisePerformedCents := 1, promiseDueUnperformedCents := 10000 } } = 10000
#guard defenseAmountCents { instrumentAmountCents := 10000, issuance := { forPromiseOfPerformance := true, promisePerformedCents := 1, promiseDueUnperformedCents := 10001 } } = 10000
#guard defenseAmountCents { instrumentAmountCents := 10000, issuance := { forPromiseOfPerformance := true, hasSufficientConsideration := true, promiseDueUnperformedCents := 3000 } } = 3000
#guard defenseAmountCents { instrumentAmountCents := 10000, issuance := { promiseDueUnperformedCents := 3000, hasSufficientConsideration := true } } = 0
#guard defenseAmountCents { instrumentAmountCents := 10000, transfer := some { forAntecedentClaim := true } } = 10000

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nothing given: not for value (P01): no basis applies
#guard (isIssuedForValue {instrumentAmountCents := 100000} == false)

-- nothing given: full defense (P08): issued without consideration
#guard (defenseAmountCents {instrumentAmountCents := 100000} == 100000)

-- sufficient consideration only: no defense (P07 P08): consideration present, no promise
#guard (defenseAmountCents {instrumentAmountCents := 100000, issuance := {hasSufficientConsideration := true}} == 0)

-- sufficient consideration only: not value (P01 P07): consideration is not one of the value bases
#guard (isIssuedForValue {instrumentAmountCents := 100000, issuance := {hasSufficientConsideration := true}} == false)

-- antecedent claim: value (P04): (a)(3)
#guard (isIssuedForValue {instrumentAmountCents := 100000, issuance := {forAntecedentClaim := true}} == true)

-- antecedent claim: no defense (P10 P08): issued for value so also for consideration
#guard (defenseAmountCents {instrumentAmountCents := 100000, issuance := {forAntecedentClaim := true}} == 0)

-- partly performed promise: value (P02): value to extent performed
#guard (isIssuedForValue {instrumentAmountCents := 100000, issuance := {forPromiseOfPerformance := true, promisePerformedCents := 30000, promiseDueUnperformedCents := 20000, hasSufficientConsideration := true}} == true)

-- partly performed promise: defense due part (P09): defense to extent due and unperformed
#guard (defenseAmountCents {instrumentAmountCents := 100000, issuance := {forPromiseOfPerformance := true, promisePerformedCents := 30000, promiseDueUnperformedCents := 20000, hasSufficientConsideration := true}} == 20000)

-- partly performed promise, no consideration flag (P02 P09 P10): for value so for consideration; defense only for due unperformed part
#guard (defenseAmountCents {instrumentAmountCents := 100000, issuance := {forPromiseOfPerformance := true, promisePerformedCents := 30000, promiseDueUnperformedCents := 20000, hasSufficientConsideration := false}} == 20000)

-- unperformed promise: not value (P02): nothing performed
#guard (isIssuedForValue {instrumentAmountCents := 100000, issuance := {forPromiseOfPerformance := true, promisePerformedCents := 0, promiseDueUnperformedCents := 50000, hasSufficientConsideration := true}} == false)

-- unperformed promise with consideration: defense (P09): due unperformed 50000
#guard (defenseAmountCents {instrumentAmountCents := 100000, issuance := {forPromiseOfPerformance := true, promisePerformedCents := 0, promiseDueUnperformedCents := 50000, hasSufficientConsideration := true}} == 50000)

-- due unperformed exceeds face (P09): capped at face amount
#guard (defenseAmountCents {instrumentAmountCents := 100000, issuance := {forPromiseOfPerformance := true, promisePerformedCents := 0, promiseDueUnperformedCents := 150000, hasSufficientConsideration := true}} == 100000)

-- fully performed promise (P09): nothing due and unperformed
#guard (defenseAmountCents {instrumentAmountCents := 100000, issuance := {forPromiseOfPerformance := true, promisePerformedCents := 100000, promiseDueUnperformedCents := 0, hasSufficientConsideration := true}} == 0)

-- one cent performed (P02): some performance occurred
#guard (isIssuedForValue {instrumentAmountCents := 100000, issuance := {forPromiseOfPerformance := true, promisePerformedCents := 1}} == true)

-- non-judicial lien (P03): (a)(2)
#guard (isIssuedForValue {instrumentAmountCents := 100000, issuance := {nonJudicialLienAcquired := true}} == true)

-- negotiable instrument exchange (P05): (a)(4)
#guard (isIssuedForValue {instrumentAmountCents := 100000, issuance := {inExchangeForNegotiableInstrument := true}} == true)

-- irrevocable obligation to third party (P06): (a)(5)
#guard (isIssuedForValue {instrumentAmountCents := 100000, issuance := {inExchangeForIrrevocableObligationToThirdParty := true}} == true)

-- no transfer (P01): no transfer
#guard (isTransferredForValue {instrumentAmountCents := 100000, transfer := none} == false)

-- transfer for antecedent claim (P04): (a)(3)
#guard (isTransferredForValue {instrumentAmountCents := 100000, transfer := some {forAntecedentClaim := true}} == true)

-- transfer with nothing (P01): no basis
#guard (isTransferredForValue {instrumentAmountCents := 100000, transfer := some {}} == false)

-- transfer for partly performed promise (P02): performed in part
#guard (isTransferredForValue {instrumentAmountCents := 100000, transfer := some {forPromiseOfPerformance := true, promisePerformedCents := 5000}} == true)

-- transfer for value does not cure issuance defense (P08): only issuance matters to drawer's defense
#guard (defenseAmountCents {instrumentAmountCents := 100000, transfer := some {forAntecedentClaim := true}} == 100000)

end CaliforniaLaw.COM.S3303
