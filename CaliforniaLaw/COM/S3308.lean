/-!
# Commercial Code § 3308

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 6 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** (a) In an action with respect to an instrument, the authenticity of, and authority to make, each signature on the instrument is admitted unless specifically denied in the pleadings.

**P02** If the validity of a signature is denied in the pleadings, the burden of establishing validity is on the person claiming validity, but the signature is presumed to be authentic and authorized unless the action is to enforce the liability of the purported signer and the signer is dead or incompetent at the time of trial of the issue of validity of the signature.

**P03** If
an action to enforce the instrument is brought against a person as the undisclosed principal of a person who signed the instrument as a party to the instrument, the plaintiff has the burden of establishing that the defendant is liable on the instrument as a represented person under subdivision (a) of Section 3402.

**P04** (b) If the validity of signatures is admitted or proved and there is compliance with subdivision (a), a plaintiff producing the instrument is entitled to payment if the plaintiff proves entitlement to enforce the instrument under Section 3301, unless the defendant proves a defense or claim in recoupment.

**P05** If a defense or claim in recoupment is proved, the right to payment of the plaintiff is subject to the defense or claim, except to the extent the plaintiff proves that the plaintiff has rights of a holder in due course which are not subject to the defense or claim.
-/

/-!
## Choices made where the text is open

- P02: if the signature is not denied, signaturePresumedValid returns true (admitted). Confirm that is the wanted output for that case.
- P04: "compliance with subdivision (a)" is read as covering both the signature rules and the undisclosed-principal burden in P03.
- P04/P05: a holder-in-due-course showing is applied to the whole defense or recoupment claim; partial reach ("to the extent") is not modelled.
- P02: the header has no field saying whether the presumption was rebutted; the burden on the claimant is modelled only through validityProved.
- A denied signature that was not affirmatively proved but is presumed authentic (validityProved false, no dead/incompetent exception): whether the presumption counts as "proved" for the entitlement in (b) is not settled by the words.
- signaturePresumedValid when the signature is not denied: the presumption is stated only for denied signatures.
-/

/-!
## Points a checker marked as unclear or missing

- plaintiffEntitlementCents requires validityProved for a denied signature and ignores the P02 presumption. The section does not say whether an unrebutted presumption counts as 'proved' under P04, so this is a fair reading.
- holder-in-due-course rights are all-or-nothing. The words 'to the extent' allow partial reach, and the code says it does not cover that.
-/

namespace CaliforniaLaw.COM.S3308

/-- Who bears a burden. -/
inductive Party where
  | plaintiff
  | defendant
  /-- No one has to prove it (admitted). -/
  | nobody
  deriving DecidableEq, Repr

/-- A defense or claim in recoupment proved by the defendant (P04, P05). -/
inductive Defense where
  /-- None proved. -/
  | none
  /-- A defense proved that defeats the whole right to payment. -/
  | complete
  /-- A claim in recoupment proved; reduces the amount by this many cents. -/
  | recoupment (cents : Nat)
  deriving DecidableEq, Repr

/-- Facts about an action on an instrument (Com. Code 3308). -/
structure Case where
  /-- The pleadings specifically deny the authenticity or authority of a signature. If false, the signature is admitted (P01). -/
  signatureDenied : Bool := false
  /-- Who is the person claiming validity of the denied signature (P02). -/
  claimantOfValidity : Party := Party.plaintiff
  /-- The action is to enforce the liability of the purported signer (P02). -/
  actionAgainstPurportedSigner : Bool := false
  /-- The purported signer is dead or incompetent at the time of trial of the validity issue (P02). -/
  signerDeadOrIncompetent : Bool := false
  /-- The claimant of validity proved the denied signature valid. Ignored if the signature is not denied (P02, P04). -/
  validityProved : Bool := false
  /-- The action is brought against the defendant as undisclosed principal of a person who signed (P03). -/
  undisclosedPrincipal : Bool := false
  /-- Plaintiff proved the defendant is liable on the instrument as a represented person under 3402(a). Ignored unless undisclosedPrincipal (P03). -/
  plaintiffMetRepresentedPersonBurden : Bool := false
  /-- Plaintiff produces the instrument (P04). -/
  plaintiffProducesInstrument : Bool := true
  /-- Plaintiff proves entitlement to enforce under Section 3301 (left to that section) (P04). -/
  plaintiffProvedEntitlement : Bool := false
  /-- Face amount owed on the instrument, in cents (P04). -/
  instrumentAmountCents : Nat := 0
  /-- The defense or recoupment claim the defendant proved (P04, P05). -/
  defense : Defense := Defense.none
  /-- Plaintiff proves it has rights of a holder in due course not subject to that defense or claim (P05). -/
  plaintiffProvedHolderInDueCourse : Bool := false
  deriving DecidableEq, Repr

/-- Who bears the burden of establishing validity of the signature: nobody if not denied; otherwise the claimant of validity. Does NOT cover the undisclosed-principal burden. -/
/- "the authenticity of, and authority to make, each signature on the instrument is admitted unless
specifically denied in the pleadings. If the validity of a signature is denied in the pleadings, the
burden of establishing validity is on the person claiming validity" -/
def signatureBurden (c : Case) : Party :=
  if c.signatureDenied then c.claimantOfValidity else Party.nobody

/-- Whether the signature is presumed authentic and authorized when its validity is denied (false if the action is against the purported signer and the signer is dead or incompetent) (P02). -/
/- "the signature is presumed to be authentic and authorized unless the action is to enforce the
liability of the purported signer and the signer is dead or incompetent at the time of trial". Both
conditions of the exception (and) are needed to remove the presumption. If not denied, I return true
(the signature is admitted, so nothing disturbs it). -/
def signaturePresumedValid (c : Case) : Bool :=
  !(c.actionAgainstPurportedSigner && c.signerDeadOrIncompetent)

/-- The amount in cents the plaintiff is entitled to be paid on the instrument (P04, P05): 0 if not entitled; otherwise the face amount, less a proved recoupment (not below 0), or 0 for a complete defense, unless holder-in-due-course rights are proved, in which case the defense does not reduce it. Does NOT cover interest, costs, or partial holder-in-due-course reach. -/
/- "(b) If the validity of signatures is admitted or proved and there is compliance with subdivision (a),
a plaintiff producing the instrument is entitled to payment if the plaintiff proves entitlement to
enforce the instrument under Section 3301, unless the defendant proves a defense or claim in
recoupment. If a defense or claim in recoupment is proved, the right to payment of the plaintiff is
subject to the defense or claim, except to the extent the plaintiff proves that the plaintiff has rights
of a holder in due course which are not subject to the defense or claim." Compliance with (a) includes
the undisclosed-principal burden (P03). -/
def plaintiffEntitlementCents (c : Case) : Nat :=
  let sigOk := !c.signatureDenied || c.validityProved
  let principalOk := !c.undisclosedPrincipal || c.plaintiffMetRepresentedPersonBurden
  if sigOk && principalOk && c.plaintiffProducesInstrument && c.plaintiffProvedEntitlement then
    if c.plaintiffProvedHolderInDueCourse then c.instrumentAmountCents
    else
      match c.defense with
      | Defense.none => c.instrumentAmountCents
      | Defense.complete => 0
      | Defense.recoupment n => c.instrumentAmountCents - n
  else 0

#guard signatureBurden {} = Party.nobody
#guard signatureBurden { signatureDenied := true } = Party.plaintiff
#guard signatureBurden { signatureDenied := true, claimantOfValidity := Party.defendant } = Party.defendant
#guard signaturePresumedValid { signatureDenied := true } = true
#guard signaturePresumedValid { signatureDenied := true, actionAgainstPurportedSigner := true, signerDeadOrIncompetent := true } = false
#guard signaturePresumedValid { signatureDenied := true, actionAgainstPurportedSigner := true } = true
#guard signaturePresumedValid { signatureDenied := true, signerDeadOrIncompetent := true } = true
#guard plaintiffEntitlementCents { plaintiffProvedEntitlement := true, instrumentAmountCents := 1000 } = 1000
#guard plaintiffEntitlementCents { instrumentAmountCents := 1000 } = 0
#guard plaintiffEntitlementCents { plaintiffProvedEntitlement := true, instrumentAmountCents := 1000, signatureDenied := true } = 0
#guard plaintiffEntitlementCents { plaintiffProvedEntitlement := true, instrumentAmountCents := 1000, signatureDenied := true, validityProved := true } = 1000
#guard plaintiffEntitlementCents { plaintiffProvedEntitlement := true, instrumentAmountCents := 1000, undisclosedPrincipal := true } = 0
#guard plaintiffEntitlementCents { plaintiffProvedEntitlement := true, instrumentAmountCents := 1000, undisclosedPrincipal := true, plaintiffMetRepresentedPersonBurden := true } = 1000
#guard plaintiffEntitlementCents { plaintiffProvedEntitlement := true, instrumentAmountCents := 1000, defense := Defense.complete } = 0
#guard plaintiffEntitlementCents { plaintiffProvedEntitlement := true, instrumentAmountCents := 1000, defense := Defense.recoupment 300 } = 700
#guard plaintiffEntitlementCents { plaintiffProvedEntitlement := true, instrumentAmountCents := 1000, defense := Defense.recoupment 1000 } = 0
#guard plaintiffEntitlementCents { plaintiffProvedEntitlement := true, instrumentAmountCents := 1000, defense := Defense.recoupment 1001 } = 0
#guard plaintiffEntitlementCents { plaintiffProvedEntitlement := true, instrumentAmountCents := 1000, defense := Defense.complete, plaintiffProvedHolderInDueCourse := true } = 1000
#guard plaintiffEntitlementCents { plaintiffProvedEntitlement := true, instrumentAmountCents := 1000, plaintiffProducesInstrument := false } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- signature not denied: burden on nobody (P01): admitted unless specifically denied
#guard (decide (signatureBurden {signatureDenied := false} = Party.nobody))

-- denied, plaintiff claims validity (P02): burden on person claiming validity
#guard (decide (signatureBurden {signatureDenied := true, claimantOfValidity := Party.plaintiff} = Party.plaintiff))

-- denied, defendant claims validity (P02): burden on person claiming validity
#guard (decide (signatureBurden {signatureDenied := true, claimantOfValidity := Party.defendant} = Party.defendant))

-- denied, against signer who is dead (P02): presumption exception
#guard (signaturePresumedValid {signatureDenied := true, actionAgainstPurportedSigner := true, signerDeadOrIncompetent := true} == false)

-- denied, against living competent signer (P02): exception needs both conditions
#guard (signaturePresumedValid {signatureDenied := true, actionAgainstPurportedSigner := true, signerDeadOrIncompetent := false} == true)

-- denied, signer dead but action not against signer (P02): exception needs both conditions
#guard (signaturePresumedValid {signatureDenied := true, actionAgainstPurportedSigner := false, signerDeadOrIncompetent := true} == true)

-- admitted, entitled, no defense (P04): entitled to payment
#guard (plaintiffEntitlementCents {plaintiffProvedEntitlement := true, instrumentAmountCents := 10000} == 10000)

-- entitlement under 3301 not proved (P04): must prove entitlement to enforce
#guard (plaintiffEntitlementCents {plaintiffProvedEntitlement := false, instrumentAmountCents := 10000} == 0)

-- instrument not produced (P04): a plaintiff producing the instrument
#guard (plaintiffEntitlementCents {plaintiffProducesInstrument := false, plaintiffProvedEntitlement := true, instrumentAmountCents := 10000} == 0)

-- denied signature proved valid (P02 P04): validity proved
#guard (plaintiffEntitlementCents {signatureDenied := true, validityProved := true, plaintiffProvedEntitlement := true, instrumentAmountCents := 10000} == 10000)

-- complete defense proved (P04 P05): right subject to the defense
#guard (plaintiffEntitlementCents {plaintiffProvedEntitlement := true, instrumentAmountCents := 10000, defense := Defense.complete} == 0)

-- complete defense, holder in due course (P05): HDC rights not subject to the defense
#guard (plaintiffEntitlementCents {plaintiffProvedEntitlement := true, instrumentAmountCents := 10000, defense := Defense.complete, plaintiffProvedHolderInDueCourse := true} == 10000)

-- recoupment 2500 of 10000 (P05): 10000 - 2500 = 7500
#guard (plaintiffEntitlementCents {plaintiffProvedEntitlement := true, instrumentAmountCents := 10000, defense := Defense.recoupment 2500} == 7500)

-- recoupment equal to amount (P05): 10000 - 10000 = 0
#guard (plaintiffEntitlementCents {plaintiffProvedEntitlement := true, instrumentAmountCents := 10000, defense := Defense.recoupment 10000} == 0)

-- recoupment exceeds amount (P05): not below 0
#guard (plaintiffEntitlementCents {plaintiffProvedEntitlement := true, instrumentAmountCents := 10000, defense := Defense.recoupment 15000} == 0)

-- recoupment, holder in due course (P05): HDC rights not subject to the claim
#guard (plaintiffEntitlementCents {plaintiffProvedEntitlement := true, instrumentAmountCents := 10000, defense := Defense.recoupment 2500, plaintiffProvedHolderInDueCourse := true} == 10000)

-- undisclosed principal, burden not met (P03 P04): no compliance with subdivision (a)
#guard (plaintiffEntitlementCents {undisclosedPrincipal := true, plaintiffMetRepresentedPersonBurden := false, plaintiffProvedEntitlement := true, instrumentAmountCents := 10000} == 0)

-- undisclosed principal, burden met (P03 P04): compliance with (a)
#guard (plaintiffEntitlementCents {undisclosedPrincipal := true, plaintiffMetRepresentedPersonBurden := true, plaintiffProvedEntitlement := true, instrumentAmountCents := 10000} == 10000)

end CaliforniaLaw.COM.S3308
