/-!
# Commercial Code § 3402

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 6 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** (a) If a person acting, or purporting to act, as a representative signs an instrument by signing either the name of the represented person or the name of the signer, the represented person is bound by the signature to the same extent the represented person would be bound if the signature were on a simple contract.

**P02** If the represented person is bound, the signature of the representative is the “authorized signature of the represented person” and the represented person is liable on the instrument, whether or not identified in the instrument.

**P03** (b) If a representative signs the name of the representative to an instrument and the signature is an authorized signature of the represented person, the following rules apply:

**P04** (1) If the form of the signature shows unambiguously that the signature is made on behalf of the represented person who is identified in the instrument, the representative is not liable on the instrument.

**P05** (2) Subject to subdivision (c), if (A) the form of the signature does not show unambiguously that the signature is made in a representative capacity or (B) the represented person is not identified in the instrument, the representative is liable on the instrument to a holder in due course that took the instrument without notice that the representative was not intended to be liable on the instrument.

**P06** With respect to any other person, the
representative is liable on the instrument unless the representative proves that the original parties did not intend the representative to be liable on the instrument.

**P07** (c) If a representative signs the name of the representative as drawer of a check without indication of the representative status and the check is payable from an account of the represented person who is identified on the check, the signer is not liable on the check if the signature is an authorized signature of the represented person.
-/

/-!
## Choices made where the text is open

- In (b)(2), "any other person" is read as any claimant other than a holder in due course without notice. A court may read it differently, for example to exclude a holder in due course who had notice.
- In (b)(2), is the "unless the representative proves" defence open only to claimants other than holders in due course without notice? I assumed yes.
- (b)(1) and (b)(2) are read together as exhaustive: either the form shows capacity unambiguously AND the person is identified, or not. I assumed the header's fields cover both.
- Does (c) override (b)(1)/(b)(2) even where the check form is otherwise ambiguous? I assumed yes ((c) is checked first).
- The `representedLiable` rule ignores which name was signed, since (a) covers both. The header has no field for whether the signer actually lacked authority beyond `representedBoundAsSimpleContract`.
- A holder in due course who took the instrument WITH notice that the representative was not intended to be liable: whether that holder counts as "any other person" under P06 (liable unless proof) is not stated outright; left out.
- Whether (b) and (c) apply when the signer did not act or purport to act as a representative; left out.
-/

/-!
## Points a checker marked as unclear or missing

- 'any other person' in P06 is read as any claimant other than a holder in due course without notice, including an HDC who had notice. That is a fair reading.
- an unauthorized signature, or the represented person's name being signed, gives representativeLiable = 0 because (b) does not apply. The docstring limits the function's scope to (b)/(c), which is acceptable.
-/

namespace CaliforniaLaw.COM.S3402

/-- Whose name the representative wrote as the signature (P01, P03). -/
inductive SignedName where
  /-- The name of the represented person (P01). -/
  | representedName
  /-- The name of the representative (P01, P03). -/
  | representativeName
  deriving DecidableEq, Repr

/-- Facts about a signature on an instrument by a representative. -/
structure Case where
  /-- The signer acted or purported to act as a representative (P01). -/
  actsAsRepresentative : Bool := false
  /-- Which name was signed (P01, P03). -/
  signedName : SignedName := SignedName.representativeName
  /-- The represented person would be bound if the signature were on a simple contract (i.e. the signature is authorized) (P01). -/
  representedBoundAsSimpleContract : Bool := false
  /-- The represented person is identified in the instrument (P04, P05). -/
  representedIdentified : Bool := false
  /-- The form of the signature shows unambiguously that it is made in a representative capacity (P04, P05). -/
  formShowsRepresentativeCapacity : Bool := false
  /-- The party claiming against the representative is a holder in due course (P05). -/
  claimantIsHolderInDueCourse : Bool := false
  /-- That holder took the instrument without notice that the representative was not intended to be liable (P05). -/
  holderWithoutNotice : Bool := false
  /-- The representative proves the original parties did not intend the representative to be liable (P06). -/
  repProvesNoIntentToBeLiable : Bool := false
  /-- The instrument is a check and the representative signed as drawer (P07). -/
  signedAsDrawerOfCheck : Bool := false
  /-- The signature has no indication of representative status (P07). -/
  noIndicationOfStatus : Bool := false
  /-- The check is payable from an account of the represented person who is identified on the check (P07). -/
  payableFromRepresentedAccountIdentified : Bool := false
  deriving DecidableEq, Repr

/-- 1 if the represented person is liable on the instrument under (a) (bound by the signature), else 0. Covers only this section. -/
-- "(a) If a person acting, or purporting to act, as a representative signs an instrument by
-- signing either the name of the represented person or the name of the signer, the
-- represented person is bound by the signature to the same extent the represented person
-- would be bound if the signature were on a simple contract. If the represented person is
-- bound, ... the represented person is liable on the instrument, whether or not identified
-- in the instrument."
def representedLiable (c : Case) : Nat :=
  if c.actsAsRepresentative && c.representedBoundAsSimpleContract then 1 else 0

/-- 1 if the representative is liable on the instrument under (b) and (c), else 0. Applies only when the representative signed their own name with an authorized signature; otherwise 0. Does not cover other grounds for liability. -/
-- (b) "If a representative signs the name of the representative to an instrument and the
-- signature is an authorized signature of the represented person, ...
-- (1) If the form of the signature shows unambiguously that the signature is made on
-- behalf of the represented person who is identified in the instrument, the representative
-- is not liable on the instrument.
-- (2) Subject to subdivision (c), if (A) the form of the signature does not show
-- unambiguously that the signature is made in a representative capacity or (B) the
-- represented person is not identified in the instrument, the representative is liable on
-- the instrument to a holder in due course that took the instrument without notice that the
-- representative was not intended to be liable on the instrument. With respect to any other
-- person, the representative is liable on the instrument unless the representative proves
-- that the original parties did not intend the representative to be liable on the instrument.
-- (c) If a representative signs the name of the representative as drawer of a check without
-- indication of the representative status and the check is payable from an account of the
-- represented person who is identified on the check, the signer is not liable on the check
-- if the signature is an authorized signature of the represented person."
-- Reading: "any other person" = any claimant who is not a holder in due course without notice.
-- Reading: (c) is checked first and beats (b)(2); if neither (b)(1) nor (b)(2) fits
-- (cannot happen: they are exhaustive), result would be 0.
def representativeLiable (c : Case) : Nat :=
  if !(c.actsAsRepresentative && c.signedName == SignedName.representativeName
       && c.representedBoundAsSimpleContract) then 0
  else if c.signedAsDrawerOfCheck && c.noIndicationOfStatus
       && c.payableFromRepresentedAccountIdentified then 0
  else if c.formShowsRepresentativeCapacity && c.representedIdentified then 0
  else if c.claimantIsHolderInDueCourse && c.holderWithoutNotice then 1
  else if c.repProvesNoIntentToBeLiable then 0
  else 1

def testRep : Case :=
  { actsAsRepresentative := true, representedBoundAsSimpleContract := true }

#guard representedLiable testRep = 1
#guard representedLiable { testRep with signedName := SignedName.representedName } = 1
#guard representedLiable { testRep with representedBoundAsSimpleContract := false } = 0
#guard representedLiable { testRep with actsAsRepresentative := false } = 0
#guard representativeLiable testRep = 1
#guard representativeLiable { testRep with formShowsRepresentativeCapacity := true, representedIdentified := true } = 0
#guard representativeLiable { testRep with formShowsRepresentativeCapacity := true } = 1
#guard representativeLiable { testRep with representedIdentified := true } = 1
#guard representativeLiable { testRep with repProvesNoIntentToBeLiable := true } = 0
#guard representativeLiable { testRep with claimantIsHolderInDueCourse := true, holderWithoutNotice := true, repProvesNoIntentToBeLiable := true } = 1
#guard representativeLiable { testRep with claimantIsHolderInDueCourse := true, holderWithoutNotice := false, repProvesNoIntentToBeLiable := true } = 0
#guard representativeLiable { testRep with signedAsDrawerOfCheck := true, noIndicationOfStatus := true, payableFromRepresentedAccountIdentified := true } = 0
#guard representativeLiable { testRep with signedAsDrawerOfCheck := true, noIndicationOfStatus := true } = 1
#guard representativeLiable { testRep with representedBoundAsSimpleContract := false } = 0
#guard representativeLiable { testRep with signedName := SignedName.representedName } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- represented bound, represented name signed (P01 P02): bound as on simple contract
#guard (representedLiable {actsAsRepresentative := true, signedName := SignedName.representedName, representedBoundAsSimpleContract := true, representedIdentified := true} == 1)

-- represented bound, not identified (P01 P02): whether or not identified
#guard (representedLiable {actsAsRepresentative := true, signedName := SignedName.representativeName, representedBoundAsSimpleContract := true, representedIdentified := false} == 1)

-- represented not bound (P01 P02): not bound
#guard (representedLiable {actsAsRepresentative := true, signedName := SignedName.representedName, representedBoundAsSimpleContract := false, representedIdentified := true} == 0)

-- signer not acting as representative (P01): (a) does not apply
#guard (representedLiable {actsAsRepresentative := false, signedName := SignedName.representativeName, representedBoundAsSimpleContract := false} == 0)

-- unambiguous form, identified: representative not liable (P03 P04): (b)(1)
#guard (representativeLiable {actsAsRepresentative := true, signedName := SignedName.representativeName, representedBoundAsSimpleContract := true, representedIdentified := true, formShowsRepresentativeCapacity := true, claimantIsHolderInDueCourse := true, holderWithoutNotice := true} == 0)

-- ambiguous form, HDC without notice (P03 P05): (b)(2)(A)
#guard (representativeLiable {actsAsRepresentative := true, signedName := SignedName.representativeName, representedBoundAsSimpleContract := true, representedIdentified := true, formShowsRepresentativeCapacity := false, claimantIsHolderInDueCourse := true, holderWithoutNotice := true} == 1)

-- unambiguous form but represented not identified, HDC without notice (P03 P05): (b)(2)(B)
#guard (representativeLiable {actsAsRepresentative := true, signedName := SignedName.representativeName, representedBoundAsSimpleContract := true, representedIdentified := false, formShowsRepresentativeCapacity := true, claimantIsHolderInDueCourse := true, holderWithoutNotice := true} == 1)

-- HDC without notice, rep proves no intent (P05 P06): proof defense only against other persons
#guard (representativeLiable {actsAsRepresentative := true, signedName := SignedName.representativeName, representedBoundAsSimpleContract := true, representedIdentified := true, formShowsRepresentativeCapacity := false, claimantIsHolderInDueCourse := true, holderWithoutNotice := true, repProvesNoIntentToBeLiable := true} == 1)

-- non-HDC, no proof (P05 P06): liable unless proves
#guard (representativeLiable {actsAsRepresentative := true, signedName := SignedName.representativeName, representedBoundAsSimpleContract := true, representedIdentified := true, formShowsRepresentativeCapacity := false, claimantIsHolderInDueCourse := false, repProvesNoIntentToBeLiable := false} == 1)

-- non-HDC, proves no intent (P05 P06): proof defeats liability
#guard (representativeLiable {actsAsRepresentative := true, signedName := SignedName.representativeName, representedBoundAsSimpleContract := true, representedIdentified := false, formShowsRepresentativeCapacity := false, claimantIsHolderInDueCourse := false, repProvesNoIntentToBeLiable := true} == 0)

-- check exception applies (P05 P07): (c) overrides (b)(2)
#guard (representativeLiable {actsAsRepresentative := true, signedName := SignedName.representativeName, representedBoundAsSimpleContract := true, representedIdentified := true, formShowsRepresentativeCapacity := false, claimantIsHolderInDueCourse := true, holderWithoutNotice := true, signedAsDrawerOfCheck := true, noIndicationOfStatus := true, payableFromRepresentedAccountIdentified := true} == 0)

-- check not from represented's identified account (P05 P07): (c) not met, (b)(2) applies
#guard (representativeLiable {actsAsRepresentative := true, signedName := SignedName.representativeName, representedBoundAsSimpleContract := true, representedIdentified := true, formShowsRepresentativeCapacity := false, claimantIsHolderInDueCourse := true, holderWithoutNotice := true, signedAsDrawerOfCheck := true, noIndicationOfStatus := true, payableFromRepresentedAccountIdentified := false} == 1)

-- check exception, non-HDC no proof (P06 P07): (c) not liable on the check
#guard (representativeLiable {actsAsRepresentative := true, signedName := SignedName.representativeName, representedBoundAsSimpleContract := true, representedIdentified := true, formShowsRepresentativeCapacity := false, signedAsDrawerOfCheck := true, noIndicationOfStatus := true, payableFromRepresentedAccountIdentified := true} == 0)

-- unauthorized signature: rule (b) does not apply (P03): only authorized signatures; header says 0
#guard (representativeLiable {actsAsRepresentative := true, signedName := SignedName.representativeName, representedBoundAsSimpleContract := false, representedIdentified := true, formShowsRepresentativeCapacity := false, claimantIsHolderInDueCourse := true, holderWithoutNotice := true} == 0)

-- signed represented name: rule (b) does not apply (P03): (b) covers signing own name only
#guard (representativeLiable {actsAsRepresentative := true, signedName := SignedName.representedName, representedBoundAsSimpleContract := true, representedIdentified := true, formShowsRepresentativeCapacity := false, claimantIsHolderInDueCourse := true, holderWithoutNotice := true} == 0)

-- unambiguous identified, non-HDC no proof (P04): (b)(1) not liable
#guard (representativeLiable {actsAsRepresentative := true, signedName := SignedName.representativeName, representedBoundAsSimpleContract := true, representedIdentified := true, formShowsRepresentativeCapacity := true} == 0)

end CaliforniaLaw.COM.S3402
