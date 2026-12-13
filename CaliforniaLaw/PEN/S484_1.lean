/-!
# Penal Code § 484.1

Status: **passed**

## The law

Stats. 1996, Ch. 1077, Sec. 18.5 (AB 2898, 1995-96 session). In force from 1997-01-01.

**P01** (a) Any person who knowingly gives false information or provides false verification as to the person’s true identity or as to the person’s ownership interest in property or the person’s authority to sell property in order to receive money or other valuable consideration from a pawnbroker or secondhand dealer and who receives money or other valuable consideration from the pawnbroker or secondhand dealer is guilty of theft.

**P02** (b) Upon conviction of the offense described in
subdivision (a), the court may require, in addition to any sentence or fine imposed, that the defendant make restitution to the pawnbroker or secondhand dealer in an amount not exceeding the actual losses sustained pursuant to the provisions of subdivision (c) of Section 13967 of the Government Code, as operative on or before September 28, 1994, if the defendant is denied probation, or Section 1203.04, as operative on or before August 2, 1995, if the defendant is granted probation or Section 1202.4.

**P03** (c) Upon the setting of a court hearing date for sentencing of any person convicted under this section, the probation officer, if one is assigned, shall notify the pawnbroker or secondhand dealer or coin dealer of the time and place of the hearing.
-/

/-!
## Choices made where the text is open

- P02: The text caps restitution at "actual losses sustained" and names Gov. Code 13967(c) (probation denied), Section 1203.04 (probation granted) and Section 1202.4. I applied the same cap in every case, including when probation is undecided. Those other sections may allow or limit different amounts. Please confirm.
- P02: I used `convicted` alone to allow restitution. I did not also check the counterparty, because the conviction is for the P01 offense.
- P03: Coin dealers are named in the notice rule but not in the P01 offense. I read the rule as requiring notice when the counterparty is a pawnbroker, secondhand dealer or coin dealer. A conviction under P01 with a coin dealer counterparty should not happen, so this may never apply. Please confirm.
- P03: I read "if one is assigned" as the `probationOfficerAssigned` flag and "upon the setting of a hearing date" as `sentencingHearingSet`. Notice is required only when both are true and the defendant is convicted.
- P01: "knowingly" is applied to every false statement or false verification, not only the first. The text could be read as applying it only to "gives false information".
- P01: The text says "in order to receive" and "who receives". I required both `intendedToReceiveValue` and `receivedValue`.
- P01: Received value is not checked against the counterparty separately. Only the counterparty type (pawnbroker or secondhand dealer) is checked.
- The list of facts: No fact appears to be missing.
- maxRestitutionCents when convicted but probation is `undecided`: P02 ties the cited restitution statutes to probation being denied or granted, but also says "or Section 1202.4" with no condition, so it is unclear whether restitution is available before a probation decision.
- maxRestitutionCents when convicted but the counterparty is a coin dealer or other: a conviction under (a) requires a pawnbroker or secondhand dealer, so these facts are inconsistent, and P02 only provides restitution "to the pawnbroker or secondhand dealer".
- mustNotifyOfHearing when the counterparty is `other`: P03 names only pawnbroker, secondhand dealer or coin dealer to be notified, and a conviction under this section with some other counterparty is inconsistent with P01.
- Whether maxRestitutionCents or mustNotifyOfHearing should also require the P01 elements (guiltyOfTheft) on top of the `convicted` input; avoided by giving full P01 facts in the restitution cases.
-/

/-!
## Points a checker marked as unclear or missing

- P02 'or Section 1202.4' could be a third alternative that applies whatever the probation status. The code keeps the actual-loss cap for denied, granted and undecided probation. The cap is the same in every branch, so this is a fair reading.
- P03 includes coin dealers in the notice duty, although a conviction 'under this section' needs a pawnbroker or secondhand dealer under P01. The code follows the text literally and includes coinDealer.
- P01 'knowingly' is one Bool across all six kinds of false statement. A case with one knowingly false statement and another innocent one is represented only by the case-level flag. The answer is the same as long as the user sets knowing=true when at least one false statement was knowing, but the facts cannot record which statement was knowing.
- P02/P03 take 'convicted' as an input that does not depend on guiltyOfTheft or the counterparty. Inconsistent inputs such as convicted=true with counterparty=other give restitution some loss for P02 even though there is no pawnbroker/secondhand dealer to repay. The model does not rule out these combinations.
-/

namespace CaliforniaLaw.PEN.S484_1

/-- Who the defendant dealt with (P01, P03). -/
inductive Counterparty where
  /-- A pawnbroker (P01). -/
  | pawnbroker
  /-- A secondhand dealer (P01). -/
  | secondhandDealer
  /-- A coin dealer. Named only in the notice rule of P03, not in the offense of P01. -/
  | coinDealer
  /-- Anyone else. -/
  | other
  deriving DecidableEq, Repr

/-- Whether the defendant was granted or denied probation (P02). -/
inductive ProbationStatus where
  /-- Probation was granted (P02). -/
  | granted
  /-- Probation was denied (P02). -/
  | denied
  /-- No probation decision has been made. -/
  | undecided
  deriving DecidableEq, Repr

/-- The facts of one case: one transaction by one defendant. -/
structure Case where
  /-- Who the defendant dealt with in the transaction (P01, P03). -/
  counterparty : Counterparty := Counterparty.pawnbroker
  /-- The defendant gave false information about the defendant's true identity (P01). -/
  falseIdentityInfo : Bool := false
  /-- The defendant gave false verification (proof) of the defendant's true identity (P01). -/
  falseIdentityVerification : Bool := false
  /-- The defendant gave false information about the defendant's ownership interest in property (P01). -/
  falseOwnershipInfo : Bool := false
  /-- The defendant gave false verification of the defendant's ownership interest in property (P01). -/
  falseOwnershipVerification : Bool := false
  /-- The defendant gave false information about the defendant's authority to sell property (P01). -/
  falseAuthorityInfo : Bool := false
  /-- The defendant gave false verification of the defendant's authority to sell property (P01). -/
  falseAuthorityVerification : Bool := false
  /-- The defendant knew the information or verification was false (P01). -/
  knowing : Bool := false
  /-- The false information or verification was given in order to receive money or other valuable consideration from the counterparty (P01). -/
  intendedToReceiveValue : Bool := false
  /-- The defendant actually received money or other valuable consideration from the counterparty (P01). -/
  receivedValue : Bool := false
  /-- The defendant has been convicted of the P01 offense (P02, P03). A court decides this; it is an input here. -/
  convicted : Bool := false
  /-- Probation decision for the defendant (P02). -/
  probation : ProbationStatus := ProbationStatus.undecided
  /-- The pawnbroker's or dealer's actual losses sustained, in cents (P02). -/
  actualLossCents : Nat := 0
  /-- A court hearing date for sentencing has been set (P03). -/
  sentencingHearingSet : Bool := false
  /-- A probation officer is assigned to the defendant (P03). -/
  probationOfficerAssigned : Bool := false
  deriving DecidableEq, Repr

/-- Helper: the counterparty is a pawnbroker or secondhand dealer (the only
counterparties named in the P01 offense; coin dealers are not). -/
def isPawnOrSecondhand (c : Case) : Bool :=
  c.counterparty == Counterparty.pawnbroker || c.counterparty == Counterparty.secondhandDealer

/-- Helper: some false information or false verification about identity,
ownership interest, or authority to sell. -/
def falseStatement (c : Case) : Bool :=
  c.falseIdentityInfo || c.falseIdentityVerification ||
  c.falseOwnershipInfo || c.falseOwnershipVerification ||
  c.falseAuthorityInfo || c.falseAuthorityVerification

/-- Whether the defendant is guilty of theft under P01(a): true if the defendant knowingly gave false information or verification about identity, ownership interest, or authority to sell, in order to receive value from a pawnbroker or secondhand dealer, and received it. Does NOT cover penalties, restitution, notice, or other theft offenses. -/
-- P01: "Any person who knowingly gives false information or provides false
-- verification as to the person's true identity or as to the person's ownership
-- interest in property or the person's authority to sell property in order to
-- receive money or other valuable consideration from a pawnbroker or secondhand
-- dealer and who receives money or other valuable consideration from the
-- pawnbroker or secondhand dealer is guilty of theft."
-- Plainest reading: "knowingly" covers every false statement; any one of the six
-- kinds of falsehood is enough; the purpose and the actual receipt are both needed.
def guiltyOfTheft (c : Case) : Bool :=
  isPawnOrSecondhand c && falseStatement c && c.knowing &&
  c.intendedToReceiveValue && c.receivedValue

/-- The most restitution, in cents, a court may order the defendant to pay the pawnbroker or secondhand dealer under P02 (the actual losses sustained); `none` if no restitution may be ordered under P02 (no conviction). It is a cap, not a requirement: the court "may" order it. Does NOT cover fines, sentence, or the restitution rules in the other sections named in P02. -/
-- P02: "Upon conviction of the offense described in subdivision (a), the court
-- may require, in addition to any sentence or fine imposed, that the defendant
-- make restitution to the pawnbroker or secondhand dealer in an amount not
-- exceeding the actual losses sustained ..."
-- Plainest reading: the cap is the actual loss whatever the probation status
-- (denied, granted or undecided); the cross-referenced sections are not modelled.
def maxRestitutionCents (c : Case) : Option Nat :=
  if c.convicted then some c.actualLossCents else none

/-- Whether P03 requires the probation officer to notify the pawnbroker, secondhand dealer or coin dealer of the time and place of the sentencing hearing. Does NOT cover how or when notice is given. -/
-- P03: "Upon the setting of a court hearing date for sentencing of any person
-- convicted under this section, the probation officer, if one is assigned, shall
-- notify the pawnbroker or secondhand dealer or coin dealer of the time and place
-- of the hearing."
-- Plainest reading: all of conviction, hearing date set and officer assigned are
-- needed, and the counterparty is a pawnbroker, secondhand dealer or coin dealer.
def mustNotifyOfHearing (c : Case) : Bool :=
  c.convicted && c.sentencingHearingSet && c.probationOfficerAssigned &&
  (isPawnOrSecondhand c || c.counterparty == Counterparty.coinDealer)

-- Tests
#guard guiltyOfTheft ({ falseIdentityInfo := true, knowing := true, intendedToReceiveValue := true, receivedValue := true } : Case) == true
#guard guiltyOfTheft ({ falseAuthorityVerification := true, counterparty := Counterparty.secondhandDealer, knowing := true, intendedToReceiveValue := true, receivedValue := true } : Case) == true
#guard guiltyOfTheft ({ falseIdentityInfo := true, knowing := true, intendedToReceiveValue := true, receivedValue := false } : Case) == false
#guard guiltyOfTheft ({ falseIdentityInfo := true, knowing := false, intendedToReceiveValue := true, receivedValue := true } : Case) == false
#guard guiltyOfTheft ({ knowing := true, intendedToReceiveValue := true, receivedValue := true } : Case) == false
#guard guiltyOfTheft ({ falseOwnershipInfo := true, counterparty := Counterparty.coinDealer, knowing := true, intendedToReceiveValue := true, receivedValue := true } : Case) == false
#guard maxRestitutionCents ({ convicted := true, actualLossCents := 10000 } : Case) == some 10000
#guard maxRestitutionCents ({ convicted := true, actualLossCents := 0, probation := ProbationStatus.denied } : Case) == some 0
#guard maxRestitutionCents ({ convicted := false, actualLossCents := 10000 } : Case) == none
#guard mustNotifyOfHearing ({ convicted := true, sentencingHearingSet := true, probationOfficerAssigned := true } : Case) == true
#guard mustNotifyOfHearing ({ convicted := true, sentencingHearingSet := true, probationOfficerAssigned := true, counterparty := Counterparty.coinDealer } : Case) == true
#guard mustNotifyOfHearing ({ convicted := true, sentencingHearingSet := true, probationOfficerAssigned := false } : Case) == false
#guard mustNotifyOfHearing ({ convicted := true, sentencingHearingSet := false, probationOfficerAssigned := true } : Case) == false
#guard mustNotifyOfHearing ({ convicted := true, sentencingHearingSet := true, probationOfficerAssigned := true, counterparty := Counterparty.other } : Case) == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- false identity info to pawnbroker, knowing, intended, received (P01): all elements of (a) met
#guard (guiltyOfTheft {counterparty := Counterparty.pawnbroker, falseIdentityInfo := true, knowing := true, intendedToReceiveValue := true, receivedValue := true} == true)

-- false ownership verification to secondhand dealer (P01): provides false verification as to ownership interest, secondhand dealer
#guard (guiltyOfTheft {counterparty := Counterparty.secondhandDealer, falseOwnershipVerification := true, knowing := true, intendedToReceiveValue := true, receivedValue := true} == true)

-- false authority info to pawnbroker (P01): false information as to authority to sell
#guard (guiltyOfTheft {counterparty := Counterparty.pawnbroker, falseAuthorityInfo := true, knowing := true, intendedToReceiveValue := true, receivedValue := true} == true)

-- false identity verification to secondhand dealer (P01): false verification as to true identity
#guard (guiltyOfTheft {counterparty := Counterparty.secondhandDealer, falseIdentityVerification := true, knowing := true, intendedToReceiveValue := true, receivedValue := true} == true)

-- false ownership info to pawnbroker (P01): false information as to ownership interest
#guard (guiltyOfTheft {counterparty := Counterparty.pawnbroker, falseOwnershipInfo := true, knowing := true, intendedToReceiveValue := true, receivedValue := true} == true)

-- false authority verification to pawnbroker (P01): false verification as to authority to sell
#guard (guiltyOfTheft {counterparty := Counterparty.pawnbroker, falseAuthorityVerification := true, knowing := true, intendedToReceiveValue := true, receivedValue := true} == true)

-- nothing false given (P01): no false information or verification
#guard (guiltyOfTheft {counterparty := Counterparty.pawnbroker, knowing := true, intendedToReceiveValue := true, receivedValue := true} == false)

-- not knowing (P01): must knowingly give false information
#guard (guiltyOfTheft {counterparty := Counterparty.pawnbroker, falseIdentityInfo := true, knowing := false, intendedToReceiveValue := true, receivedValue := true} == false)

-- not in order to receive value (P01): must be in order to receive money or consideration
#guard (guiltyOfTheft {counterparty := Counterparty.pawnbroker, falseIdentityInfo := true, knowing := true, intendedToReceiveValue := false, receivedValue := true} == false)

-- value not received (P01): must also receive money or consideration
#guard (guiltyOfTheft {counterparty := Counterparty.pawnbroker, falseIdentityInfo := true, knowing := true, intendedToReceiveValue := true, receivedValue := false} == false)

-- coin dealer not covered by offense (P01): (a) names only pawnbroker or secondhand dealer
#guard (guiltyOfTheft {counterparty := Counterparty.coinDealer, falseIdentityInfo := true, knowing := true, intendedToReceiveValue := true, receivedValue := true} == false)

-- other counterparty not covered (P01): (a) names only pawnbroker or secondhand dealer
#guard (guiltyOfTheft {counterparty := Counterparty.other, falseIdentityInfo := true, knowing := true, intendedToReceiveValue := true, receivedValue := true} == false)

-- restitution cap, convicted, probation denied (P01 P02): not exceeding the actual losses sustained
#guard (maxRestitutionCents {counterparty := Counterparty.pawnbroker, falseIdentityInfo := true, knowing := true, intendedToReceiveValue := true, receivedValue := true, convicted := true, probation := ProbationStatus.denied, actualLossCents := 12345} == (some 12345 : Option Nat))

-- restitution cap, convicted, probation granted (P01 P02): granted probation also allows restitution up to actual losses
#guard (maxRestitutionCents {counterparty := Counterparty.secondhandDealer, falseOwnershipInfo := true, knowing := true, intendedToReceiveValue := true, receivedValue := true, convicted := true, probation := ProbationStatus.granted, actualLossCents := 50000} == (some 50000 : Option Nat))

-- restitution cap, zero loss (P02): cap equals actual losses, which are 0
#guard (maxRestitutionCents {counterparty := Counterparty.pawnbroker, falseIdentityInfo := true, knowing := true, intendedToReceiveValue := true, receivedValue := true, convicted := true, probation := ProbationStatus.denied, actualLossCents := 0} == (some 0 : Option Nat))

-- no conviction, no restitution (P02): restitution only upon conviction
#guard (maxRestitutionCents {counterparty := Counterparty.pawnbroker, falseIdentityInfo := true, knowing := true, intendedToReceiveValue := true, receivedValue := true, convicted := false, probation := ProbationStatus.denied, actualLossCents := 500} == (none : Option Nat))

-- notify pawnbroker (P03): convicted, hearing set, officer assigned
#guard (mustNotifyOfHearing {counterparty := Counterparty.pawnbroker, convicted := true, sentencingHearingSet := true, probationOfficerAssigned := true} == true)

-- notify secondhand dealer (P03): notice to secondhand dealer; probation decision irrelevant
#guard (mustNotifyOfHearing {counterparty := Counterparty.secondhandDealer, convicted := true, sentencingHearingSet := true, probationOfficerAssigned := true, probation := ProbationStatus.denied} == true)

-- notify coin dealer (P03): (c) names coin dealer
#guard (mustNotifyOfHearing {counterparty := Counterparty.coinDealer, convicted := true, sentencingHearingSet := true, probationOfficerAssigned := true} == true)

-- no probation officer assigned (P03): only if one is assigned
#guard (mustNotifyOfHearing {counterparty := Counterparty.pawnbroker, convicted := true, sentencingHearingSet := true, probationOfficerAssigned := false} == false)

-- no hearing date set (P03): duty arises upon setting of a hearing date
#guard (mustNotifyOfHearing {counterparty := Counterparty.pawnbroker, convicted := true, sentencingHearingSet := false, probationOfficerAssigned := true} == false)

-- not convicted (P03): sentencing of any person convicted under this section
#guard (mustNotifyOfHearing {counterparty := Counterparty.pawnbroker, convicted := false, sentencingHearingSet := true, probationOfficerAssigned := true} == false)

end CaliforniaLaw.PEN.S484_1
