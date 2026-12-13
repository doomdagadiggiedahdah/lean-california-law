/-!
# Commercial Code § 3413

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 6 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** (a) The acceptor of a draft is obliged to pay the draft (1) according to its terms at the time it was accepted, even though the acceptance states that the draft is payable “as originally drawn” or equivalent terms, (2) if the acceptance varies the terms of the draft, according to the terms of the draft as varied, or (3) if the acceptance is of a draft that is an incomplete instrument, according to its terms when completed, to the extent stated in Sections 3115 and 3407.

**P02** The obligation is owed to a person entitled to enforce the draft or to the
drawer or an indorser who paid the draft under Section 3414 or 3415.

**P03** (b) If the certification of a check or other acceptance of a draft states the amount certified or accepted, the obligation of the acceptor is that amount.

**P04** If (1) the certification or acceptance does not state an amount, (2) the amount of the instrument is subsequently raised, and (3) the instrument is then negotiated to a holder in due course, the obligation of the acceptor is the amount of the instrument at the time it was taken by the holder in due course.
-/

/-!
## Choices made where the text is open

- If an acceptance both varies the terms and is on an incomplete instrument, the text does not say which paragraph of (a) wins. I check the variation first.
- If the acceptance states an amount, (b) says the obligation is that amount. I let that override (a)(1) to (a)(3) and the holder-in-due-course rule.
- Paragraph (a)(3) binds the acceptor "to the extent stated in Sections 3115 and 3407". I take that as the single header yes/no field, and use the original terms when it is false.
- The amount owed to a drawer or indorser who paid is taken to be the same amount as for a person entitled to enforce. The text does not say otherwise.
- Acceptance both varies the terms and is of an incomplete instrument: the section does not say whether P01(2) or P01(3) controls.
- Incomplete instrument where completion is not binding under 3115/3407: whether the obligation falls back to terms at acceptance or something else is not stated.
- Raised amount negotiated to a holder in due course where the acceptance also varied terms: P04 vs P01(2) interplay is only implied.
-/

/-!
## Points a checker marked as unclear or missing

- If an acceptance both varies the terms and is of an incomplete instrument, the code applies the varied terms first. The section does not say how the two interact.
- If the draft was incomplete but the completed terms do not bind under 3115/3407, the code falls back to the terms at acceptance. 'To the extent stated' in those sections is left to a single yes/no flag, which is a fair simplification.
- The obligation is treated as one amount in cents. Terms other than amount, such as date or place, which also follow from 'according to its terms' in P01, are not modeled.
-/

namespace CaliforniaLaw.COM.S3413

/-- Who is claiming against the acceptor (P02). -/
inductive Claimant where
  /-- A person entitled to enforce the draft (P02). -/
  | entitledToEnforce
  /-- The drawer or an indorser who paid the draft under Section 3414 or 3415 (P02). -/
  | drawerOrIndorserWhoPaid
  /-- Anyone else. -/
  | other
  deriving DecidableEq, Repr

/-- An accepted draft or certified check (COM 3413). Money in cents. -/
structure Case where
  /-- Amount in cents the draft calls for under its terms at the time it was accepted. Applies even if the acceptance says "payable as originally drawn" or similar (P01(1)). -/
  termsAmountAtAcceptanceCents : Nat := 0
  /-- The acceptance varies the terms of the draft (P01(2)). -/
  acceptanceVariesTerms : Bool := false
  /-- Amount in cents the draft calls for under its terms as varied by the acceptance (P01(2)). Used only if acceptanceVariesTerms. -/
  variedAmountCents : Nat := 0
  /-- The draft was an incomplete instrument when accepted (P01(3)). -/
  draftIncompleteWhenAccepted : Bool := false
  /-- Amount in cents the draft calls for when completed (P01(3)). -/
  completedAmountCents : Nat := 0
  /-- The completed terms bind the acceptor "to the extent stated in Sections 3115 and 3407". Decided by those sections; one yes/no (P01(3)). -/
  completionBindingUnder3115And3407 : Bool := false
  /-- The certification or acceptance states an amount certified or accepted (P03). -/
  acceptanceStatesAmount : Bool := false
  /-- The amount in cents stated in the certification or acceptance (P03). -/
  statedAmountCents : Nat := 0
  /-- The amount of the instrument was raised after acceptance (P04(2)). -/
  amountRaisedAfterAcceptance : Bool := false
  /-- The instrument was then negotiated to a holder in due course (P04(3)). -/
  negotiatedToHolderInDueCourse : Bool := false
  /-- Amount in cents of the instrument at the time the holder in due course took it (P04). -/
  amountWhenTakenByHdcCents : Nat := 0
  /-- Who is claiming payment from the acceptor (P02). -/
  claimant : Claimant := Claimant.entitledToEnforce
  deriving DecidableEq, Repr

/-- Amount in cents the acceptor is obliged to pay. If the acceptance states an amount, that amount (P03). Otherwise, if the amount was raised and the instrument negotiated to a holder in due course, the amount when taken by the holder in due course (P04). Otherwise per P01: varied terms if varied; completed terms if incomplete and binding under 3115/3407; else terms at acceptance. Does NOT say who is owed (see obligationOwedToClaimant). -/
-- "(b) If the certification of a check or other acceptance of a draft states the amount certified or accepted, the
-- obligation of the acceptor is that amount. If (1) the certification or acceptance does not state an amount, (2) the
-- amount of the instrument is subsequently raised, and (3) the instrument is then negotiated to a holder in due course,
-- the obligation of the acceptor is the amount of the instrument at the time it was taken by the holder in due course."
-- "(a) The acceptor of a draft is obliged to pay the draft (1) according to its terms at the time it was accepted ...,
-- (2) if the acceptance varies the terms of the draft, according to the terms of the draft as varied, or (3) if the
-- acceptance is of a draft that is an incomplete instrument, according to its terms when completed, to the extent stated
-- in Sections 3115 and 3407."
-- Reading: if both varied and incomplete apply, the variation is checked first (see the open points above).
def acceptorObligationCents (c : Case) : Nat :=
  if c.acceptanceStatesAmount then c.statedAmountCents
  else if c.amountRaisedAfterAcceptance && c.negotiatedToHolderInDueCourse then c.amountWhenTakenByHdcCents
  else if c.acceptanceVariesTerms then c.variedAmountCents
  else if c.draftIncompleteWhenAccepted && c.completionBindingUnder3115And3407 then c.completedAmountCents
  else c.termsAmountAtAcceptanceCents

/-- Whether the acceptor's obligation is owed to this claimant (true = owed): a person entitled to enforce, or a drawer or indorser who paid under Section 3414 or 3415 (P02). Does NOT cover the amount. -/
-- "The obligation is owed to a person entitled to enforce the draft or to the drawer or an indorser who paid the draft
-- under Section 3414 or 3415."
def obligationOwedToClaimant (c : Case) : Bool :=
  match c.claimant with
  | Claimant.entitledToEnforce => true
  | Claimant.drawerOrIndorserWhoPaid => true
  | Claimant.other => false

#guard acceptorObligationCents {} == 0
#guard acceptorObligationCents { termsAmountAtAcceptanceCents := 5000 } == 5000
#guard acceptorObligationCents { termsAmountAtAcceptanceCents := 5000, acceptanceVariesTerms := true, variedAmountCents := 6000 } == 6000
#guard acceptorObligationCents { termsAmountAtAcceptanceCents := 5000, variedAmountCents := 6000 } == 5000
#guard acceptorObligationCents { termsAmountAtAcceptanceCents := 5000, draftIncompleteWhenAccepted := true, completedAmountCents := 7000, completionBindingUnder3115And3407 := true } == 7000
#guard acceptorObligationCents { termsAmountAtAcceptanceCents := 5000, draftIncompleteWhenAccepted := true, completedAmountCents := 7000 } == 5000
#guard acceptorObligationCents { termsAmountAtAcceptanceCents := 5000, completedAmountCents := 7000, completionBindingUnder3115And3407 := true } == 5000
#guard acceptorObligationCents { acceptanceStatesAmount := true, statedAmountCents := 4000, termsAmountAtAcceptanceCents := 5000, amountRaisedAfterAcceptance := true, negotiatedToHolderInDueCourse := true, amountWhenTakenByHdcCents := 9000 } == 4000
#guard acceptorObligationCents { termsAmountAtAcceptanceCents := 5000, amountRaisedAfterAcceptance := true, negotiatedToHolderInDueCourse := true, amountWhenTakenByHdcCents := 9000 } == 9000
#guard acceptorObligationCents { termsAmountAtAcceptanceCents := 5000, amountRaisedAfterAcceptance := true, amountWhenTakenByHdcCents := 9000 } == 5000
#guard acceptorObligationCents { termsAmountAtAcceptanceCents := 5000, negotiatedToHolderInDueCourse := true, amountWhenTakenByHdcCents := 9000 } == 5000
#guard acceptorObligationCents { acceptanceStatesAmount := true, statedAmountCents := 0, termsAmountAtAcceptanceCents := 5000 } == 0
#guard obligationOwedToClaimant {} == true
#guard obligationOwedToClaimant { claimant := Claimant.drawerOrIndorserWhoPaid } == true
#guard obligationOwedToClaimant { claimant := Claimant.other } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- plain acceptance pays terms at acceptance (P01): P01(1): pay according to terms at the time accepted
#guard (acceptorObligationCents {termsAmountAtAcceptanceCents := 10000} == 10000)

-- varied acceptance pays varied terms (P01): P01(2): terms as varied
#guard (acceptorObligationCents {termsAmountAtAcceptanceCents := 10000, acceptanceVariesTerms := true, variedAmountCents := 8000} == 8000)

-- varied amount ignored when not varied (P01): P01(2) only applies if acceptance varies terms
#guard (acceptorObligationCents {termsAmountAtAcceptanceCents := 10000, acceptanceVariesTerms := false, variedAmountCents := 8000} == 10000)

-- incomplete draft completed, binding (P01): P01(3): terms when completed
#guard (acceptorObligationCents {termsAmountAtAcceptanceCents := 10000, draftIncompleteWhenAccepted := true, completedAmountCents := 50000, completionBindingUnder3115And3407 := true} == 50000)

-- stated amount controls over raise to HDC (P03 P04): P03: if acceptance states amount, obligation is that amount; P04 needs no stated amount
#guard (acceptorObligationCents {termsAmountAtAcceptanceCents := 10000, acceptanceStatesAmount := true, statedAmountCents := 10000, amountRaisedAfterAcceptance := true, negotiatedToHolderInDueCourse := true, amountWhenTakenByHdcCents := 90000} == 10000)

-- no stated amount, raised, HDC (P04): P04: all three conditions met, amount when taken by HDC
#guard (acceptorObligationCents {termsAmountAtAcceptanceCents := 10000, amountRaisedAfterAcceptance := true, negotiatedToHolderInDueCourse := true, amountWhenTakenByHdcCents := 90000} == 90000)

-- raised but not to HDC (P01 P04): P04 condition (3) missing; P01(1) terms at acceptance
#guard (acceptorObligationCents {termsAmountAtAcceptanceCents := 10000, amountRaisedAfterAcceptance := true, negotiatedToHolderInDueCourse := false, amountWhenTakenByHdcCents := 90000} == 10000)

-- stated amount controls over varied terms (P01 P03): P03: obligation is the stated amount
#guard (acceptorObligationCents {termsAmountAtAcceptanceCents := 10000, acceptanceVariesTerms := true, variedAmountCents := 8000, acceptanceStatesAmount := true, statedAmountCents := 7000} == 7000)

-- certified check states amount (P03): P03
#guard (acceptorObligationCents {termsAmountAtAcceptanceCents := 25000, acceptanceStatesAmount := true, statedAmountCents := 25000} == 25000)

-- amount independent of claimant (P02 P03): amount rule does not depend on who claims
#guard (acceptorObligationCents {acceptanceStatesAmount := true, statedAmountCents := 7000, claimant := Claimant.other} == 7000)

-- owed to person entitled to enforce (P02): P02
#guard (obligationOwedToClaimant {claimant := Claimant.entitledToEnforce} == true)

-- owed to drawer/indorser who paid (P02): P02
#guard (obligationOwedToClaimant {claimant := Claimant.drawerOrIndorserWhoPaid} == true)

-- not owed to other (P02): P02 lists only the two kinds
#guard (obligationOwedToClaimant {claimant := Claimant.other} == false)

-- owed regardless of amount facts (P02): P02
#guard (obligationOwedToClaimant {claimant := Claimant.drawerOrIndorserWhoPaid, acceptanceStatesAmount := true, statedAmountCents := 500} == true)

end CaliforniaLaw.COM.S3413
