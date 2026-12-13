/-!
# Commercial Code § 3407

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 6 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** (a) “Alteration” means (1) an unauthorized change in an instrument that purports to modify in any respect the obligation of a party, or (2) an unauthorized addition of words or numbers or other change to an incomplete instrument relating to the obligation of a party.

**P02** (b) Except as provided in subdivision (c), an alteration fraudulently made discharges a party whose obligation is affected by the alteration unless that party assents or is precluded from asserting the alteration.

**P03** No
other alteration discharges a party, and the instrument may be enforced according to its original terms.

**P04** (c) A payor bank or drawee paying a fraudulently altered instrument or a person taking it for value, in good faith and without notice of the alteration, may enforce rights with respect to the instrument (1) according to its original terms, or (2) in the case of an incomplete instrument altered by unauthorized completion, according to its terms as completed.
-/

/-!
## Choices made where the text is open

- In (c), "in good faith and without notice of the alteration" is read as applying to both the payor bank/drawee and the person taking for value. A person should confirm.
- (c) is read as applying only to a fraudulently altered instrument (the text says "fraudulently altered instrument").
- Whether the enforcer's rights under (c) depend on the party's obligation being affected, or on the party's assent or preclusion, is not stated; neither is required in the rule.
- "Precluded from asserting the alteration" is a legal conclusion given by the header as a fact.
- Enforcement terms against a party who assented to, or is precluded from asserting, a fraudulent alteration: the section does not say whether original or altered terms apply.
- Enforcement terms for a non-fraudulent unauthorized completion of an incomplete instrument: P03 says original terms, but whether `asCompleted` applies by reference to completion rules is not settled within the section.
-/

/-!
## Points a checker marked as unclear or missing

- P03/P04 — when a party assented to a fraudulent alteration and a protected (c) enforcer holds an unauthorized-completion instrument, the code gives asCompleted; P03's 'enforced according to its original terms' could be read to cover any non-discharging alteration, but P04(2) expressly allows as-completed enforcement, so the code's choice is fair.
- P04 — the code lets a protected enforcer always get asCompleted when the incomplete instrument was completed, even though P04 phrases (1)/(2) as options; returning the more specific term is a fair reading.
- incompleteInstrumentCompleted is not tied to unauthorizedAdditionToIncomplete; inconsistent inputs (completion flagged but no alteration flagged) yield original rather than (c) treatment.
-/

namespace CaliforniaLaw.COM.S3407

/-- Terms on which an instrument may be enforced against the party. -/
inductive Terms where
  /-- Enforceable according to its original terms. -/
  | original
  /-- Enforceable according to its terms as completed (incomplete instrument altered by unauthorized completion). -/
  | asCompleted
  /-- Not enforceable against the party (discharged). -/
  | none
  deriving DecidableEq, Repr

/-- Facts about an altered instrument and one party whose obligation may be affected (Commercial Code 3407). -/
structure Case where
  /-- (a)(1, P01) There was an unauthorized change in an instrument that purports to modify in any respect the obligation of a party. -/
  unauthorizedChangeToInstrument : Bool := false
  /-- (a)(2, P01) There was an unauthorized addition of words, numbers or other change to an incomplete instrument relating to the obligation of a party. -/
  unauthorizedAdditionToIncomplete : Bool := false
  /-- (b, P02) The alteration was fraudulently made. -/
  fraudulent : Bool := false
  /-- (b, P02) The party's obligation is affected by the alteration. -/
  obligationAffected : Bool := false
  /-- (b, P02) The party assented to the alteration. -/
  partyAssented : Bool := false
  /-- (b, P02) The party is precluded from asserting the alteration. -/
  partyPrecluded : Bool := false
  /-- (c, P04) The person seeking enforcement is a payor bank or drawee that paid the instrument, or a person who took it for value. -/
  enforcerIsPayorOrTookForValue : Bool := false
  /-- (c, P04) The enforcer acted in good faith. -/
  goodFaith : Bool := false
  /-- (c, P04) The enforcer had notice of the alteration. -/
  hadNoticeOfAlteration : Bool := false
  /-- (c, P04) The instrument was incomplete and altered by unauthorized completion. -/
  incompleteInstrumentCompleted : Bool := false
  deriving DecidableEq, Repr

/-- Whether the party is discharged from the obligation by the alteration (under (b)). Does NOT consider the (c) rights of a good-faith taker, which are in `enforcementTerms`. -/
-- P01: "'Alteration' means (1) an unauthorized change in an instrument that purports to modify in
-- any respect the obligation of a party, or (2) an unauthorized addition of words or numbers or
-- other change to an incomplete instrument relating to the obligation of a party."
-- P02: "an alteration fraudulently made discharges a party whose obligation is affected by the
-- alteration unless that party assents or is precluded from asserting the alteration."
-- P03: "No other alteration discharges a party"
-- Reading: alteration (1 or 2) AND fraudulent AND obligation affected AND NOT (assented OR precluded).
def partyDischarged (c : Case) : Bool :=
  (c.unauthorizedChangeToInstrument || c.unauthorizedAdditionToIncomplete)
    && c.fraudulent && c.obligationAffected
    && !(c.partyAssented || c.partyPrecluded)

/-- The terms on which the instrument may be enforced against the party, considering (b) and (c). `Terms.none` if discharged and (c) does not apply. -/
-- P03: "... and the instrument may be enforced according to its original terms."
-- P04: "A payor bank or drawee paying a fraudulently altered instrument or a person taking it for
-- value, in good faith and without notice of the alteration, may enforce rights with respect to the
-- instrument (1) according to its original terms, or (2) in the case of an incomplete instrument
-- altered by unauthorized completion, according to its terms as completed."
-- Reading: (c) applies to a fraudulent alteration with an enforcer who is payor/drawee or took for
-- value, in good faith, without notice; then as-completed if completion of an incomplete instrument,
-- else original. Otherwise discharged means none; not discharged means original.
def enforcementTerms (c : Case) : Terms :=
  let altered := c.unauthorizedChangeToInstrument || c.unauthorizedAdditionToIncomplete
  let cApplies := altered && c.fraudulent && c.enforcerIsPayorOrTookForValue
    && c.goodFaith && !c.hadNoticeOfAlteration
  if cApplies then
    (if c.incompleteInstrumentCompleted then Terms.asCompleted else Terms.original)
  else if partyDischarged c then Terms.none
  else Terms.original

#guard partyDischarged { unauthorizedChangeToInstrument := true, fraudulent := true, obligationAffected := true } = true
#guard partyDischarged { unauthorizedAdditionToIncomplete := true, fraudulent := true, obligationAffected := true } = true
#guard partyDischarged { unauthorizedChangeToInstrument := true, obligationAffected := true } = false
#guard partyDischarged { unauthorizedChangeToInstrument := true, fraudulent := true } = false
#guard partyDischarged { fraudulent := true, obligationAffected := true } = false
#guard partyDischarged { unauthorizedChangeToInstrument := true, fraudulent := true, obligationAffected := true, partyAssented := true } = false
#guard partyDischarged { unauthorizedChangeToInstrument := true, fraudulent := true, obligationAffected := true, partyPrecluded := true } = false
#guard enforcementTerms { unauthorizedChangeToInstrument := true, fraudulent := true, obligationAffected := true } = Terms.none
#guard enforcementTerms { unauthorizedChangeToInstrument := true, obligationAffected := true } = Terms.original
#guard enforcementTerms { unauthorizedChangeToInstrument := true, fraudulent := true, obligationAffected := true, enforcerIsPayorOrTookForValue := true, goodFaith := true } = Terms.original
#guard enforcementTerms { unauthorizedAdditionToIncomplete := true, fraudulent := true, obligationAffected := true, enforcerIsPayorOrTookForValue := true, goodFaith := true, incompleteInstrumentCompleted := true } = Terms.asCompleted
#guard enforcementTerms { unauthorizedChangeToInstrument := true, fraudulent := true, obligationAffected := true, enforcerIsPayorOrTookForValue := true, goodFaith := true, hadNoticeOfAlteration := true } = Terms.none
#guard enforcementTerms { unauthorizedChangeToInstrument := true, fraudulent := true, obligationAffected := true, enforcerIsPayorOrTookForValue := true } = Terms.none
#guard enforcementTerms {} = Terms.original

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- fraudulent change affecting party discharges (P01 P02): fraudulent alteration discharges party whose obligation is affected
#guard (partyDischarged {unauthorizedChangeToInstrument := true, fraudulent := true, obligationAffected := true} == true)

-- fraudulent addition to incomplete instrument discharges (P01 P02): (a)(2) is also an alteration
#guard (partyDischarged {unauthorizedAdditionToIncomplete := true, fraudulent := true, obligationAffected := true} == true)

-- party assented (P02): unless that party assents
#guard (partyDischarged {unauthorizedChangeToInstrument := true, fraudulent := true, obligationAffected := true, partyAssented := true} == false)

-- party precluded (P02): unless precluded from asserting the alteration
#guard (partyDischarged {unauthorizedChangeToInstrument := true, fraudulent := true, obligationAffected := true, partyPrecluded := true} == false)

-- non-fraudulent alteration does not discharge (P02 P03): no other alteration discharges a party
#guard (partyDischarged {unauthorizedChangeToInstrument := true, obligationAffected := true} == false)

-- non-fraudulent alteration enforced on original terms (P03): instrument may be enforced according to its original terms
#guard (decide (enforcementTerms {unauthorizedChangeToInstrument := true, obligationAffected := true} = Terms.original))

-- obligation not affected (P02): discharge only for a party whose obligation is affected
#guard (partyDischarged {unauthorizedChangeToInstrument := true, fraudulent := true, obligationAffected := false} == false)

-- no alteration at all (P01 P02): no unauthorized change, so no alteration
#guard (partyDischarged {fraudulent := true, obligationAffected := true} == false)

-- discharged, no good-faith taker (P02 P04): discharged and (c) does not apply
#guard (decide (enforcementTerms {unauthorizedChangeToInstrument := true, fraudulent := true, obligationAffected := true} = Terms.none))

-- good-faith taker for value, original terms (P04): (c)(1) according to original terms
#guard (decide (enforcementTerms {unauthorizedChangeToInstrument := true, fraudulent := true, obligationAffected := true, enforcerIsPayorOrTookForValue := true, goodFaith := true} = Terms.original))

-- good-faith taker, incomplete completed (P04): (c)(2) terms as completed
#guard (decide (enforcementTerms {unauthorizedAdditionToIncomplete := true, fraudulent := true, obligationAffected := true, enforcerIsPayorOrTookForValue := true, goodFaith := true, incompleteInstrumentCompleted := true} = Terms.asCompleted))

-- taker with notice (P04): (c) requires without notice
#guard (decide (enforcementTerms {unauthorizedChangeToInstrument := true, fraudulent := true, obligationAffected := true, enforcerIsPayorOrTookForValue := true, goodFaith := true, hadNoticeOfAlteration := true} = Terms.none))

-- taker without good faith (P04): (c) requires good faith
#guard (decide (enforcementTerms {unauthorizedChangeToInstrument := true, fraudulent := true, obligationAffected := true, enforcerIsPayorOrTookForValue := true, goodFaith := false} = Terms.none))

-- good faith but not payor or for value (P04): (c) only for payor bank, drawee, or taker for value
#guard (decide (enforcementTerms {unauthorizedChangeToInstrument := true, fraudulent := true, obligationAffected := true, goodFaith := true} = Terms.none))

-- incomplete completed, taker with notice (P04): notice defeats (c) even for completion
#guard (decide (enforcementTerms {unauthorizedAdditionToIncomplete := true, fraudulent := true, obligationAffected := true, enforcerIsPayorOrTookForValue := true, goodFaith := true, hadNoticeOfAlteration := true, incompleteInstrumentCompleted := true} = Terms.none))

-- partyDischarged ignores (c) (P02): discharge under (b) is separate from (c) rights
#guard (partyDischarged {unauthorizedChangeToInstrument := true, fraudulent := true, obligationAffected := true, enforcerIsPayorOrTookForValue := true, goodFaith := true} == true)

end CaliforniaLaw.COM.S3407
