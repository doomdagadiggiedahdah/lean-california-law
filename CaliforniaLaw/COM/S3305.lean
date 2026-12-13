/-!
# Commercial Code § 3305

Status: **passed with doubts**

## The law

Stats. 1992, Ch. 914, Sec. 6 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** (a) Except as stated in subdivision (b), the right to enforce the obligation of a party to pay an instrument is subject to all of the following:

**P02** (1) A defense of the obligor based on (A) infancy of the obligor to the extent it is a defense to a simple contract, (B) duress, lack of legal capacity, or illegality of the transaction which, under other law, nullifies the obligation of the obligor, (C) fraud that induced the obligor to sign the instrument with neither knowledge nor
reasonable opportunity to learn of its character or its essential terms, or (D) discharge of the obligor in insolvency proceedings.

**P03** (2) A defense of the obligor stated in another section of this division or a defense of the obligor that would be available if the person entitled to enforce the instrument were enforcing a right to payment under a simple contract.

**P04** (3) A claim in recoupment of the obligor against the original payee of the instrument if the claim arose from the transaction that gave rise to the instrument; but the claim of the obligor may be asserted against a transferee of the instrument only to reduce the amount owing on the instrument at the time the action is brought.

**P05** (b) The right of a holder in due course to enforce the obligation of a party to pay the instrument is subject to defenses of the
obligor stated in paragraph (1) of subdivision (a), but is not subject to defenses of the obligor stated in paragraph (2) of subdivision (a) or claims in recoupment stated in paragraph (3) of subdivision (a) against a person other than the holder.

**P06** (c) Except as stated in subdivision (d), in an action to enforce the obligation of a party to pay the instrument, the obligor may not assert against the person entitled to enforce the instrument a defense, claim in recoupment, or claim to the instrument (Section 3306) of another person, but the other person’s claim to the instrument may be asserted by the obligor if the other person is joined in the action and personally asserts the claim against the person entitled to enforce the instrument.

**P07** An obligor is not obliged to pay the instrument if the person seeking enforcement of the instrument does not have rights of a holder in due course and the obligor proves that the instrument is a lost or stolen
instrument.

**P08** (d) In an action to enforce the obligation of an accommodation party to pay an instrument, the accommodation party may assert against the person entitled to enforce the instrument any defense or claim in recoupment under subdivision (a) that the accommodated party could assert against the person entitled to enforce the instrument, except the defenses of discharge in insolvency proceedings, infancy, and lack of legal capacity.
-/

/-!
## Doubts

- The doc comments say that lack of capacity which only makes the obligation voidable must be coded as `simpleContractDefense`. P08 shuts out the accommodated party's 'lack of legal capacity' of any kind, not only the nullifying kind. Once that defense is coded `simpleContractDefense`, the excluded defense looks like an ordinary contract defense, and the accommodation party is wrongly allowed to raise it. For example: An accommodation party co-signs for an accommodated party whose incapacity makes the obligation voidable, not void. The accommodation party is sued by a person entitled to enforce who is not a holder in due course. Under P08 the accommodation party may not assert the accommodated party's lack of capacity. The facts must code it as `owner = accommodatedParty, defense = simpleContractDefense`, which comes out as 1 (may assert).
-/

/-!
## Choices made where the text is open

- Does the holder-in-due-course limit in (b) also cut down the defenses an accommodation party may assert from the accommodated party under (d)? I assumed yes.
- The header has both duressIncapacityIllegality and lackOfCapacity. I treat the obligor's own lackOfCapacity as a (a)(1)(B) defense. For the accommodated party I ignore duressIncapacityIllegality when lackOfCapacity is set, because capacity is excluded by (d). Please confirm what the flags mean together.
- For an accommodation party with both its own and the accommodated party's recoupment claims, I use the larger, not the sum.
- Against the original payee the recoupment reduction is not capped at the amount owing (the cap is stated only for transferees).
- Whether the lost-or-stolen rule and the third-party claim rule (c) apply when the obligor is an accommodation party is not stated; I applied them.
- Whether a third party's claim to the instrument, joined and personally asserted (P06), amounts to a complete defense: the words say it "may be asserted", not that it succeeds.
- Whether the accommodated party's `duressIncapacityIllegality` defense is usable by an accommodation party (P08), since that flag may rest on lack of legal capacity, which is excepted.
- Whether the obligor's own `lackOfCapacity` flag alone is a complete defense: P02(B) requires that it nullify the obligation under other law.
- Recoupment against the original payee when the claim exceeds the amount owing: P04 caps only claims against a transferee.
- Recoupment when the holder in due course is itself the original payee: P05 bars only claims "against a person other than the holder".
- How the obligor's own recoupment and the accommodated party's recoupment combine when both are present.
-/

/-!
## Points a checker marked as unclear or missing

- for an accommodation party with both its own recoupment claim and the accommodated party's, the code uses the larger one, not the sum. The section does not say.
- whether a joined third party's claim to the instrument makes the obligor's liability disappear entirely (complete defense) is not stated. The code treats it as complete.
- P08 lets an accommodation party raise the accommodated party's (a) defenses. The code still applies the holder-in-due-course limits of (b) to those defenses. That is a fair reading.
- P06 — the words say only that a joined person's claim to the instrument 'may be asserted'. They don't say that it defeats payment. The code treats proper assertion as a complete defense, which is one fair reading of a model with yes/no outcomes.
- P02(B) — the obligor's own lackOfCapacity flag, set alone without duressIncapacityIllegality, gives no defense. The field docs make lackOfCapacity a refinement of the (B) flag, and (B) also requires that the incapacity nullify the obligation under other law, so this is a fair modelling choice.
- P04/P05 — an enforcer who is both the original payee and a holder in due course gets the full recoupment, uncapped. This fits P05 ('against a person other than the holder') and P04, whose cap applies only to transferees.
- P08 — an accommodation party's recoupment adds the obligor's own recoupment to the accommodated party's. The section doesn't say how they combine, and adding them is reasonable.
- P06 — the single flag assertsThirdPartyClaim covers 'a defense or claim of another person', but the joinder exception covers only another person's claim TO THE INSTRUMENT (Section 3306). Another person's defense or claim in recoupment can never be asserted, even if that person is joined. The facts can't tell these apart, so {assertsThirdPartyClaim := true, thirdPartyJoinedAndAsserts := true} returns a complete defense even when what is asserted is a third party's defense, which the words bar.
- P08 — lackOfCapacity is a sub-flag of the combined duressIncapacityIllegality flag. If the accommodated party has both lack of capacity AND duress or illegality, the accommodation party should still be able to assert the duress/illegality defense. The code drops the whole (B) defense whenever lackOfCapacity is true, and the facts can't express 'both'.
-/

namespace CaliforniaLaw.COM.S3305

/-- Defenses and claims one obligor (or the accommodated party) could assert (COM 3305). -/
structure Defenses where
  /-- Infancy, to the extent it is a defense to a simple contract (P02 A). -/
  infancy : Bool := false
  /-- Duress, lack of legal capacity, or illegality that under other law nullifies the obligation (P02 B). -/
  duressIncapacityIllegality : Bool := false
  /-- Fraud that induced signing with neither knowledge nor reasonable opportunity to learn the instrument's character or essential terms (P02 C). -/
  fraudInTheFactum : Bool := false
  /-- Discharge in insolvency proceedings (P02 D). -/
  insolvencyDischarge : Bool := false
  /-- Lack of legal capacity specifically (relevant to the accommodation party exception, P08). -/
  lackOfCapacity : Bool := false
  /-- A defense stated in another section of the division, or one available against a simple-contract claim (P03). -/
  otherDefense : Bool := false
  /-- Amount in cents of a recoupment claim against the original payee arising from the transaction that gave rise to the instrument (P04). 0 if none. -/
  recoupmentCents : Nat := 0
  deriving DecidableEq, Repr

/-- Facts about an action to enforce an instrument. -/
structure Case where
  /-- The person enforcing is a holder in due course (P05). -/
  enforcerIsHolderInDueCourse : Bool := false
  /-- The person enforcing is the original payee (so recoupment applies fully, not only as reduction against a transferee) (P04). -/
  enforcerIsOriginalPayee : Bool := true
  /-- The obligor being sued is an accommodation party (P08). -/
  obligorIsAccommodationParty : Bool := false
  /-- Defenses of the obligor being sued (P02-P04). -/
  obligor : Defenses := {}
  /-- Defenses the accommodated party could assert; used only if the obligor is an accommodation party (P08). -/
  accommodated : Defenses := {}
  /-- Amount in cents owing on the instrument when the action is brought (P04). -/
  amountOwingCents : Nat := 0
  /-- The obligor proves the instrument is lost or stolen (P07). -/
  proveLostOrStolen : Bool := false
  /-- The obligor tries to assert a defense or claim of another person against the enforcer (P06). -/
  assertsThirdPartyClaim : Bool := false
  /-- That other person is joined in the action and personally asserts the claim (P06). -/
  thirdPartyJoinedAndAsserts : Bool := false
  deriving DecidableEq, Repr

/-- Helper: the obligor's own full defenses.
"(1) A defense of the obligor based on (A) infancy ..., (B) duress, lack of legal capacity, or illegality ..., (C) fraud ..., or (D) discharge of the obligor in insolvency proceedings."
"(2) A defense of the obligor stated in another section ... or ... under a simple contract."
(b): a holder in due course "is subject to defenses ... in paragraph (1) ... but is not subject to defenses ... in paragraph (2)". -/
def ownComplete (c : Case) : Bool :=
  let d := c.obligor
  d.infancy || d.duressIncapacityIllegality || d.fraudInTheFactum || d.insolvencyDischarge
    || (!c.enforcerIsHolderInDueCourse && d.otherDefense)

/-- Helper: defenses of the accommodated party an accommodation party may assert.
"(d) ... the accommodation party may assert ... any defense or claim in recoupment under subdivision (a) that the accommodated party could assert ..., except the defenses of discharge in insolvency proceedings, infancy, and lack of legal capacity."
The HDC limits of (b) still apply (reading: (d) only reaches defenses under (a)). -/
def accommodatedComplete (c : Case) : Bool :=
  c.obligorIsAccommodationParty &&
    -- If the accommodated party's (B) defense is marked as lack of legal capacity, it is excepted by (d).
    ((c.accommodated.duressIncapacityIllegality && !c.accommodated.lackOfCapacity)
      || c.accommodated.fraudInTheFactum
      || (!c.enforcerIsHolderInDueCourse && c.accommodated.otherDefense))

/- "An obligor is not obliged to pay the instrument if the person seeking enforcement of the instrument does not have rights of a holder in due course and the obligor proves that the instrument is a lost or stolen instrument."
"the other person's claim to the instrument may be asserted by the obligor if the other person is joined in the action and personally asserts the claim"
Plus the defenses of (a)(1), (a)(2), (b) and (d) above. -/
/-- True if the obligor has a complete defense, so need not pay at all: a usable full defense under (a)(1), (a)(2), the lost/stolen rule, or a third party's claim properly asserted, given holder-in-due-course limits and accommodation-party rules. Does NOT cover partial reduction by recoupment. -/
def completeDefense (c : Case) : Bool :=
  ownComplete c || accommodatedComplete c
    || (!c.enforcerIsHolderInDueCourse && c.proveLostOrStolen)
    || (c.assertsThirdPartyClaim && c.thirdPartyJoinedAndAsserts)

/- "(3) A claim in recoupment of the obligor against the original payee ...; but the claim of the obligor may be asserted against a transferee of the instrument only to reduce the amount owing on the instrument at the time the action is brought."
(b): an HDC "is not subject to ... claims in recoupment ... against a person other than the holder" (so an HDC who is the original payee is still subject).
(d): an accommodation party may also assert the accommodated party's recoupment (summed; see questions). -/
/-- Amount in cents by which recoupment reduces what is owed (0 if recoupment is unavailable, e.g. against a holder in due course; against a transferee, capped at the amount owing). Does NOT cover complete defenses. -/
def recoupmentReductionCents (c : Case) : Nat :=
  let total := c.obligor.recoupmentCents +
    (if c.obligorIsAccommodationParty then c.accommodated.recoupmentCents else 0)
  if c.enforcerIsOriginalPayee then total
  else if c.enforcerIsHolderInDueCourse then 0
  else Nat.min total c.amountOwingCents

-- Tests
#guard completeDefense {} = false
#guard completeDefense { obligor := { infancy := true } } = true
#guard completeDefense { enforcerIsHolderInDueCourse := true, obligor := { otherDefense := true } } = false
#guard completeDefense { obligor := { otherDefense := true } } = true
#guard completeDefense { enforcerIsHolderInDueCourse := true, obligor := { fraudInTheFactum := true } } = true
#guard completeDefense { proveLostOrStolen := true } = true
#guard completeDefense { enforcerIsHolderInDueCourse := true, proveLostOrStolen := true } = false
#guard completeDefense { assertsThirdPartyClaim := true } = false
#guard completeDefense { assertsThirdPartyClaim := true, thirdPartyJoinedAndAsserts := true } = true
#guard completeDefense { obligorIsAccommodationParty := true, accommodated := { infancy := true } } = false
#guard completeDefense { obligorIsAccommodationParty := true, accommodated := { duressIncapacityIllegality := true } } = true
#guard completeDefense { obligorIsAccommodationParty := true, accommodated := { insolvencyDischarge := true } } = false
#guard completeDefense { obligorIsAccommodationParty := true, accommodated := { duressIncapacityIllegality := true, lackOfCapacity := true } } = false
#guard recoupmentReductionCents { obligor := { recoupmentCents := 500 }, amountOwingCents := 100 } = 500
#guard recoupmentReductionCents { enforcerIsOriginalPayee := false, obligor := { recoupmentCents := 500 }, amountOwingCents := 100 } = 100
#guard recoupmentReductionCents { enforcerIsOriginalPayee := false, obligor := { recoupmentCents := 100 }, amountOwingCents := 100 } = 100
#guard recoupmentReductionCents { enforcerIsOriginalPayee := false, obligor := { recoupmentCents := 99 }, amountOwingCents := 100 } = 99
#guard recoupmentReductionCents { enforcerIsOriginalPayee := false, enforcerIsHolderInDueCourse := true, obligor := { recoupmentCents := 50 }, amountOwingCents := 100 } = 0
#guard recoupmentReductionCents { enforcerIsHolderInDueCourse := true, obligor := { recoupmentCents := 50 }, amountOwingCents := 100 } = 50

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no defenses at all (P01): nothing to assert
#guard (completeDefense {} == false)

-- infancy vs non-HDC (P01 P02): (a)(1)(A) defense
#guard (completeDefense {obligor := {infancy := true}} == true)

-- infancy vs HDC (P02 P05): HDC is subject to (a)(1) defenses
#guard (completeDefense {enforcerIsHolderInDueCourse := true, enforcerIsOriginalPayee := false, obligor := {infancy := true}} == true)

-- duress vs HDC (P02 P05): (a)(1)(B) good against HDC
#guard (completeDefense {enforcerIsHolderInDueCourse := true, enforcerIsOriginalPayee := false, obligor := {duressIncapacityIllegality := true}} == true)

-- fraud in factum vs HDC (P02 P05): (a)(1)(C) good against HDC
#guard (completeDefense {enforcerIsHolderInDueCourse := true, enforcerIsOriginalPayee := false, obligor := {fraudInTheFactum := true}} == true)

-- insolvency discharge vs HDC (P02 P05): (a)(1)(D) good against HDC
#guard (completeDefense {enforcerIsHolderInDueCourse := true, enforcerIsOriginalPayee := false, obligor := {insolvencyDischarge := true}} == true)

-- other defense vs non-HDC (P01 P03): (a)(2) defense against ordinary enforcer
#guard (completeDefense {enforcerIsOriginalPayee := false, obligor := {otherDefense := true}} == true)

-- other defense vs HDC (P03 P05): HDC not subject to (a)(2) defenses
#guard (completeDefense {enforcerIsHolderInDueCourse := true, enforcerIsOriginalPayee := false, obligor := {otherDefense := true}} == false)

-- recoupment only is not complete defense (P04): recoupment only reduces
#guard (completeDefense {obligor := {recoupmentCents := 500}, amountOwingCents := 1000} == false)

-- lost/stolen proved vs non-HDC (P07): enforcer lacks HDC rights and obligor proves lost/stolen
#guard (completeDefense {enforcerIsOriginalPayee := false, proveLostOrStolen := true} == true)

-- lost/stolen proved vs HDC (P07): P07 only applies where enforcer lacks HDC rights
#guard (completeDefense {enforcerIsHolderInDueCourse := true, enforcerIsOriginalPayee := false, proveLostOrStolen := true} == false)

-- third party claim not joined (P06): obligor may not assert another person's claim
#guard (completeDefense {assertsThirdPartyClaim := true, thirdPartyJoinedAndAsserts := false} == false)

-- non-accommodation obligor cannot use another's fraud defense (P06): defense of another person not assertable except under (d)
#guard (completeDefense {accommodated := {fraudInTheFactum := true}} == false)

-- accommodation party uses accommodated fraud (P08): accommodation party may assert accommodated party's (a) defense
#guard (completeDefense {obligorIsAccommodationParty := true, accommodated := {fraudInTheFactum := true}} == true)

-- accommodation party uses accommodated other defense vs non-HDC (P03 P08): accommodated could assert (a)(2) against non-HDC
#guard (completeDefense {obligorIsAccommodationParty := true, enforcerIsOriginalPayee := false, accommodated := {otherDefense := true}} == true)

-- accommodation party, accommodated other defense vs HDC (P05 P08): accommodated could not assert (a)(2) against HDC
#guard (completeDefense {obligorIsAccommodationParty := true, enforcerIsHolderInDueCourse := true, enforcerIsOriginalPayee := false, accommodated := {otherDefense := true}} == false)

-- accommodation party, accommodated insolvency discharge excluded (P08): discharge in insolvency excepted
#guard (completeDefense {obligorIsAccommodationParty := true, accommodated := {insolvencyDischarge := true}} == false)

-- accommodation party, accommodated infancy excluded (P08): infancy excepted
#guard (completeDefense {obligorIsAccommodationParty := true, accommodated := {infancy := true}} == false)

-- accommodation party, own infancy (P02 P08): own (a)(1) defense still available under (a)
#guard (completeDefense {obligorIsAccommodationParty := true, obligor := {infancy := true}} == true)

-- recoupment vs original payee (P04): claim against original payee
#guard (recoupmentReductionCents {obligor := {recoupmentCents := 500}, amountOwingCents := 1000} == 500)

-- recoupment vs transferee, one under owing (P04): below cap
#guard (recoupmentReductionCents {enforcerIsOriginalPayee := false, obligor := {recoupmentCents := 999}, amountOwingCents := 1000} == 999)

-- recoupment vs transferee, exactly owing (P04): at cap
#guard (recoupmentReductionCents {enforcerIsOriginalPayee := false, obligor := {recoupmentCents := 1000}, amountOwingCents := 1000} == 1000)

-- recoupment vs transferee, one over owing (P04): only to reduce amount owing
#guard (recoupmentReductionCents {enforcerIsOriginalPayee := false, obligor := {recoupmentCents := 1001}, amountOwingCents := 1000} == 1000)

-- recoupment vs HDC transferee (P05): HDC not subject to recoupment against another person
#guard (recoupmentReductionCents {enforcerIsHolderInDueCourse := true, enforcerIsOriginalPayee := false, obligor := {recoupmentCents := 500}, amountOwingCents := 1000} == 0)

-- accommodation party uses accommodated recoupment (P04 P08): accommodated's recoupment, within amount owing
#guard (recoupmentReductionCents {obligorIsAccommodationParty := true, enforcerIsOriginalPayee := false, accommodated := {recoupmentCents := 500}, amountOwingCents := 1000} == 500)

-- audit 1 case 0 (whole section): A holder in due course is shielded only from recoupment claims against someone other than the holder. Here the holder is the original payee, so the obligor's 500-cent recoupment claim against the original payee still applies in full. It is below the 1000 owing, so the reduction is 500.
#guard (recoupmentReductionCents { enforcerIsHolderInDueCourse := true, enforcerIsOriginalPayee := true, obligor := { recoupmentCents := 500 }, amountOwingCents := 1000 } == 500)

-- audit 2 case 0 (whole section): The accommodated party's defense is marked as lack of legal capacity, and P08 expressly bars an accommodation party from asserting that defense of the accommodated party. The obligor has no defense of their own, so there is no complete defense and completeDefense is false.
#guard (completeDefense { obligorIsAccommodationParty := true, accommodated := { duressIncapacityIllegality := true, lackOfCapacity := true } } == false)

end CaliforniaLaw.COM.S3305
