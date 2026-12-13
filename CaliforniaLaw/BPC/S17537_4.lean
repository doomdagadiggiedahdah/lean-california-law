/-!
# Business and Professions Code § 17537.4

Status: **passed**

## The law

Stats. 1990, Ch. 1529, Sec. 2 (SB 2203, 1989-90 session). In force from 1991-01-01.

**P01** If the person making an offer subject to Section 17537 or to subdivision (a) of Section 17537.1, or any employee, agent, or independent contractor employed or authorized by that person, violates any provision of Section 17537, 17537.1, or 17537.2, the recipient of the offer who is damaged by the violation may bring a civil action against the person making the offer for, and may be awarded, treble damages.

**P02** The court may award reasonable attorneys’ fees to the prevailing party.
-/

/-!
## Choices made where the text is open

- "Treble damages" is read as a cap of three times actual damages in total (not actual plus three times). Please confirm.
- Attorneys' fees (P02) are discretionary for the prevailing party and not modelled; the header has no output for them.
- Whether "the offer" must itself be subject to the statute for violations of 17537.2 (the text names only 17537 and 17537.1(a) for the offer) is left to the asker's flags.
-/

/-!
## Points a checker marked as unclear or missing

- 'may be awarded, treble damages' is modeled as a cap of 3 x actual damages, which is a fair reading.
- P02 discretionary attorneys' fees to the prevailing party (either side) is not modeled.
- The 'violated' flag merges the offeror's own violation with violations by an employee, agent, or independent contractor that the offeror employed or authorized; the asker must apply the 'employed or authorized' limit.
-/

namespace CaliforniaLaw.BPC.S17537_4

/-- Facts for a civil action under Section 17537.4. Money in cents. -/
structure Case where
  /-- The defendant made an offer subject to Section 17537 or 17537.1(a) (P01). -/
  offerSubjectToStatute : Bool := false
  /-- The defendant, or an employee, agent or independent contractor employed or authorized
  by the defendant, violated Section 17537, 17537.1 or 17537.2 (P01). -/
  violated : Bool := false
  /-- Plaintiff is the recipient of the offer (P01). -/
  plaintiffIsRecipient : Bool := false
  /-- Plaintiff was damaged by the violation (P01). -/
  plaintiffDamaged : Bool := false
  /-- Plaintiff's actual damages in cents (P01). -/
  actualDamagesCents : Nat := 0
  deriving DecidableEq, Repr

/- "If the person making an offer subject to Section 17537 or to subdivision (a) of Section
17537.1, or any employee, agent, or independent contractor ..., violates any provision of
Section 17537, 17537.1, or 17537.2, the recipient of the offer who is damaged by the violation
may bring a civil action against the person making the offer" -/
def actionLies (c : Case) : Bool :=
  c.offerSubjectToStatute && c.violated && c.plaintiffIsRecipient && c.plaintiffDamaged

/-- The most the court may award as damages, in cents: three times actual damages (P01) if
the action lies, else 0. Does NOT cover attorneys' fees (P02, discretionary to the prevailing
party) and does not say the court must award it. -/
/- "... and may be awarded, treble damages." Read as a cap of 3 x actual damages. -/
def maxDamagesCents (c : Case) : Nat :=
  if actionLies c then 3 * c.actualDamagesCents else 0

#guard maxDamagesCents { offerSubjectToStatute := true, violated := true, plaintiffIsRecipient := true, plaintiffDamaged := true, actualDamagesCents := 10000 } == 30000
#guard maxDamagesCents { offerSubjectToStatute := true, violated := true, plaintiffIsRecipient := true, plaintiffDamaged := true, actualDamagesCents := 0 } == 0
#guard maxDamagesCents { offerSubjectToStatute := true, violated := true, plaintiffIsRecipient := true, plaintiffDamaged := true, actualDamagesCents := 1 } == 3
#guard maxDamagesCents { violated := true, plaintiffIsRecipient := true, plaintiffDamaged := true, actualDamagesCents := 100 } == 0
#guard maxDamagesCents { offerSubjectToStatute := true, plaintiffIsRecipient := true, plaintiffDamaged := true, actualDamagesCents := 100 } == 0
#guard maxDamagesCents { offerSubjectToStatute := true, violated := true, plaintiffDamaged := true, actualDamagesCents := 100 } == 0
#guard maxDamagesCents { offerSubjectToStatute := true, violated := true, plaintiffIsRecipient := true, actualDamagesCents := 100 } == 0
#guard maxDamagesCents { actualDamagesCents := 100 } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all met, $100 (P01): treble damages
#guard (maxDamagesCents {offerSubjectToStatute := true, violated := true, plaintiffIsRecipient := true, plaintiffDamaged := true, actualDamagesCents := 10000} == 30000)

-- all met, 1 cent (P01): 3 x 1
#guard (maxDamagesCents {offerSubjectToStatute := true, violated := true, plaintiffIsRecipient := true, plaintiffDamaged := true, actualDamagesCents := 1} == 3)

-- all met, 33333 (P01): 3 x 33333
#guard (maxDamagesCents {offerSubjectToStatute := true, violated := true, plaintiffIsRecipient := true, plaintiffDamaged := true, actualDamagesCents := 33333} == 99999)

-- all met, $1000 (P01): treble
#guard (maxDamagesCents {offerSubjectToStatute := true, violated := true, plaintiffIsRecipient := true, plaintiffDamaged := true, actualDamagesCents := 100000} == 300000)

-- all met, 123457 (P01): 3 x 123457
#guard (maxDamagesCents {offerSubjectToStatute := true, violated := true, plaintiffIsRecipient := true, plaintiffDamaged := true, actualDamagesCents := 123457} == 370371)

-- zero actual damages (P01): three times zero
#guard (maxDamagesCents {offerSubjectToStatute := true, violated := true, plaintiffIsRecipient := true, plaintiffDamaged := true, actualDamagesCents := 0} == 0)

-- offer not subject to statute (P01): offer must be subject to 17537 or 17537.1(a)
#guard (maxDamagesCents {offerSubjectToStatute := false, violated := true, plaintiffIsRecipient := true, plaintiffDamaged := true, actualDamagesCents := 10000} == 0)

-- no violation (P01): requires a violation
#guard (maxDamagesCents {offerSubjectToStatute := true, violated := false, plaintiffIsRecipient := true, plaintiffDamaged := true, actualDamagesCents := 10000} == 0)

-- not recipient (P01): only the recipient may sue
#guard (maxDamagesCents {offerSubjectToStatute := true, violated := true, plaintiffIsRecipient := false, plaintiffDamaged := true, actualDamagesCents := 10000} == 0)

-- not damaged (P01): recipient must be damaged by the violation
#guard (maxDamagesCents {offerSubjectToStatute := true, violated := true, plaintiffIsRecipient := true, plaintiffDamaged := false, actualDamagesCents := 10000} == 0)

-- nothing met (P01): no action lies
#guard (maxDamagesCents {actualDamagesCents := 5000} == 0)

-- no offer and no violation (P01): two conditions missing
#guard (maxDamagesCents {offerSubjectToStatute := false, violated := false, plaintiffIsRecipient := true, plaintiffDamaged := true, actualDamagesCents := 5000} == 0)

end CaliforniaLaw.BPC.S17537_4
