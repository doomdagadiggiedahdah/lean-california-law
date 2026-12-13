/-!
# Commercial Code § 3202

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 6 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** (a) Negotiation is effective even if obtained (1) from an infant, a corporation exceeding its powers, or a person without capacity, (2) by fraud, duress, or mistake, or (3) in breach of duty or as part of an illegal transaction.

**P02** (b) To the extent permitted by other law, negotiation may be rescinded or may be subject to other remedies, but those remedies may not be asserted against a subsequent holder in due course or a person paying the instrument in good faith and without
knowledge of facts that are a basis for rescission or other remedy.
-/

/-!
## Choices made where the text is open

- "in good faith and without knowledge" is read as both applying to the paying person (both needed to be shielded); confirm.
- The header has no field for whether the paying party is a person "paying the instrument" versus another kind of party; it is assumed the good-faith fields are only set for payers.
- negotiationEffective when none of the P01 defects is present: the section only says negotiation is effective "even if" defective; it says nothing about a clean negotiation, and the function is defined "despite the defects".
-/

/-!
## Points a checker marked as unclear or missing

- The payer flags do not show that the party actually paid the instrument. Setting payerGoodFaith/payerWithoutKnowledge implies it.
-/

namespace CaliforniaLaw.COM.S3202

/-- Facts about a negotiation of an instrument (COM 3202). -/
structure Case where
  /-- Obtained from an infant, a corporation exceeding its powers, or a person without capacity (P01(a)(1)). -/
  fromIncapablePerson : Bool := false
  /-- Obtained by fraud, duress, or mistake (P01(a)(2)). -/
  byFraudDuressOrMistake : Bool := false
  /-- Obtained in breach of duty or as part of an illegal transaction (P01(a)(3)). -/
  breachOrIllegal : Bool := false
  /-- Other law permits rescission or another remedy for the negotiation (P02). -/
  otherLawPermitsRemedy : Bool := false
  /-- The party against whom the remedy is asserted is a subsequent holder in due course (P02). -/
  againstHolderInDueCourse : Bool := false
  /-- The party against whom the remedy is asserted paid the instrument in good faith (P02). -/
  payerGoodFaith : Bool := false
  /-- That paying party had no knowledge of facts that are a basis for rescission or other remedy (P02). -/
  payerWithoutKnowledge : Bool := false
  deriving DecidableEq, Repr

/-- True if the negotiation is effective despite the defects listed in P01(a). Does NOT cover whether the negotiation otherwise qualifies as a negotiation. -/
-- "Negotiation is effective even if obtained (1) from an infant, a corporation exceeding its powers,
-- or a person without capacity, (2) by fraud, duress, or mistake, or (3) in breach of duty or as part
-- of an illegal transaction." None of the listed defects prevents effectiveness.
def negotiationEffective (c : Case) : Bool :=
  let _ := c
  true

/-- True if rescission or another remedy may be asserted against the party described in the case (P02): other law permits it and the party is neither a subsequent holder in due course nor a good-faith, no-knowledge payer. Does NOT cover whether the remedy succeeds. -/
-- "To the extent permitted by other law, negotiation may be rescinded or may be subject to other
-- remedies, but those remedies may not be asserted against a subsequent holder in due course or a
-- person paying the instrument in good faith and without knowledge of facts that are a basis for
-- rescission or other remedy." "in good faith and without knowledge" both attach to the payer.
def remedyAssertable (c : Case) : Bool :=
  c.otherLawPermitsRemedy && !c.againstHolderInDueCourse && !(c.payerGoodFaith && c.payerWithoutKnowledge)

#guard negotiationEffective {} = true
#guard negotiationEffective { fromIncapablePerson := true } = true
#guard negotiationEffective { byFraudDuressOrMistake := true, breachOrIllegal := true } = true
#guard remedyAssertable {} = false
#guard remedyAssertable { otherLawPermitsRemedy := true } = true
#guard remedyAssertable { otherLawPermitsRemedy := true, againstHolderInDueCourse := true } = false
#guard remedyAssertable { otherLawPermitsRemedy := true, payerGoodFaith := true } = true
#guard remedyAssertable { otherLawPermitsRemedy := true, payerWithoutKnowledge := true } = true
#guard remedyAssertable { otherLawPermitsRemedy := true, payerGoodFaith := true, payerWithoutKnowledge := true } = false
#guard remedyAssertable { otherLawPermitsRemedy := false, payerGoodFaith := false } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- from infant (P01): effective even if from an infant or person without capacity
#guard (negotiationEffective {fromIncapablePerson := true} == true)

-- by fraud (P01): effective even if by fraud, duress, or mistake
#guard (negotiationEffective {byFraudDuressOrMistake := true} == true)

-- illegal transaction (P01): effective even if in breach of duty or illegal
#guard (negotiationEffective {breachOrIllegal := true} == true)

-- all defects (P01): still effective
#guard (negotiationEffective {fromIncapablePerson := true, byFraudDuressOrMistake := true, breachOrIllegal := true} == true)

-- fraud with remedy available (P01 P02): rescission possibility does not make negotiation ineffective
#guard (negotiationEffective {byFraudDuressOrMistake := true, otherLawPermitsRemedy := true} == true)

-- remedy permitted, ordinary party (P02): permitted by other law, not a protected party
#guard (remedyAssertable {byFraudDuressOrMistake := true, otherLawPermitsRemedy := true} == true)

-- remedy not permitted (P02): only to the extent permitted by other law
#guard (remedyAssertable {byFraudDuressOrMistake := true, otherLawPermitsRemedy := false} == false)

-- against holder in due course (P02): may not be asserted against subsequent holder in due course
#guard (remedyAssertable {byFraudDuressOrMistake := true, otherLawPermitsRemedy := true, againstHolderInDueCourse := true} == false)

-- good-faith payer without knowledge (P02): protected payer
#guard (remedyAssertable {otherLawPermitsRemedy := true, payerGoodFaith := true, payerWithoutKnowledge := true} == false)

-- good-faith payer with knowledge (P02): payer must also lack knowledge
#guard (remedyAssertable {otherLawPermitsRemedy := true, payerGoodFaith := true, payerWithoutKnowledge := false} == true)

-- bad-faith payer without knowledge (P02): payer must also be in good faith
#guard (remedyAssertable {otherLawPermitsRemedy := true, payerGoodFaith := false, payerWithoutKnowledge := true} == true)

-- HDC but not permitted (P02): both bars
#guard (remedyAssertable {otherLawPermitsRemedy := false, againstHolderInDueCourse := true} == false)

-- HDC and protected payer (P02): protected
#guard (remedyAssertable {otherLawPermitsRemedy := true, againstHolderInDueCourse := true, payerGoodFaith := true, payerWithoutKnowledge := true} == false)

-- HDC with knowledge-payer flags false (P02): holder in due course alone bars
#guard (remedyAssertable {otherLawPermitsRemedy := true, againstHolderInDueCourse := true, payerGoodFaith := false, payerWithoutKnowledge := false} == false)

end CaliforniaLaw.COM.S3202
