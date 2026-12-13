/-!
# Commercial Code § 3114

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 6 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** If an instrument contains contradictory terms, typewritten terms prevail over printed terms, handwritten terms prevail over both, and words prevail over numbers.
-/

/-!
## Choices made where the text is open

- The section gives two orders (medium; words over numbers) but not which comes first. Is a handwritten number better than typewritten words? I applied medium first, then words over numbers.
- "contradictory terms" and "words prevail over numbers" may apply only to the same term stated twice (words and figures), not to any two terms. Modelled as any amount terms.
- Equal-rank conflicts are not decided by the section; the first listed term is used.
- Where a term of higher medium is in numbers and a lower-medium term is in words (e.g. handwritten numbers vs typewritten words), the section does not say which rule controls.
- Where two contradictory terms have identical medium and form, the section does not say which prevails.
-/

/-!
## Points a checker marked as unclear or missing

- P01 does not rank the medium hierarchy (handwritten > typewritten > printed) against words over numbers when they conflict. For example, the code makes handwritten numbers beat typewritten words. Medium-first is one fair reading; words-first is another.
- The model handles only amount terms. Other kinds of contradictory terms (dates, payees) cannot be expressed.
-/

namespace CaliforniaLaw.COM.S3114

/-- How a term is written (P01). Priority: handwritten over typewritten over printed. -/
inductive Medium where
  /-- Printed term. -/
  | printed
  /-- Typewritten term. -/
  | typewritten
  /-- Handwritten term. -/
  | handwritten
  deriving DecidableEq, Repr

/-- Whether a term states an amount in words or in numbers (P01). -/
inductive Form where
  /-- Stated in words. -/
  | words
  /-- Stated in numbers. -/
  | numbers
  deriving DecidableEq, Repr

/-- One term of the instrument stating an amount. -/
structure Term where
  /-- How the term is written (P01). -/
  medium : Medium := Medium.printed
  /-- Whether the amount is in words or numbers (P01). -/
  form : Form := Form.words
  /-- The amount the term states, in cents. -/
  amount : Nat := 0
  deriving DecidableEq, Repr

/-- Facts about one instrument. -/
structure Case where
  /-- All amount terms on the instrument that contradict one another, in any order (P01). -/
  terms : List Term := []
  deriving DecidableEq, Repr

-- Helpers: rank of medium (handwritten > typewritten > printed) and form (words > numbers).
def mediumRank (m : Medium) : Nat :=
  match m with
  | Medium.printed => 0
  | Medium.typewritten => 1
  | Medium.handwritten => 2

def formRank (f : Form) : Nat :=
  match f with
  | Form.numbers => 0
  | Form.words => 1

-- Medium is compared first (weight 2), then words over numbers.
def termScore (t : Term) : Nat :=
  mediumRank t.medium * 2 + formRank t.form

-- Keep the better term; on a tie keep the earlier one.
def betterTerm (acc : Option Term) (t : Term) : Option Term :=
  match acc with
  | none => some t
  | some a => if termScore t > termScore a then some t else some a

/-- The amount in cents that prevails among the contradictory terms (P01): handwritten beats typewritten beats printed, and words beat numbers. `none` if there are no terms. Where the rules do not decide between terms (e.g. identical rank), the answer is the first such term in list order. Does NOT cover how a handwritten number ranks against typewritten words if the section is read as unclear; apply the stated order of medium first, then words over numbers. -/
-- "typewritten terms prevail over printed terms, handwritten terms prevail over both, and words prevail over numbers."
-- Reading: medium decides first; words over numbers only breaks ties within the same medium. Unclear; see the open points above.
def prevailingAmount (c : Case) : Option Nat :=
  (c.terms.foldl betterTerm (none : Option Term)).map (fun t => t.amount)

#guard prevailingAmount {} = none
#guard prevailingAmount { terms := [{ medium := Medium.printed, amount := 1 }, { medium := Medium.typewritten, amount := 2 }] } = some 2
#guard prevailingAmount { terms := [{ medium := Medium.typewritten, amount := 2 }, { medium := Medium.handwritten, amount := 3 }] } = some 3
#guard prevailingAmount { terms := [{ medium := Medium.handwritten, amount := 3 }, { medium := Medium.printed, amount := 1 }] } = some 3
#guard prevailingAmount { terms := [{ medium := Medium.printed, form := Form.numbers, amount := 1 }, { medium := Medium.printed, form := Form.words, amount := 2 }] } = some 2
#guard prevailingAmount { terms := [{ medium := Medium.printed, form := Form.words, amount := 2 }, { medium := Medium.printed, form := Form.numbers, amount := 1 }] } = some 2
#guard prevailingAmount { terms := [{ medium := Medium.handwritten, form := Form.numbers, amount := 5 }, { medium := Medium.typewritten, form := Form.words, amount := 6 }] } = some 5
#guard prevailingAmount { terms := [{ medium := Medium.printed, amount := 7 }, { medium := Medium.printed, amount := 8 }] } = some 7
#guard prevailingAmount { terms := [{ amount := 9 }] } = some 9

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no terms (P01): nothing
#guard (prevailingAmount {terms := []} == (none : Option Nat))

-- single term (P01): only term
#guard (prevailingAmount {terms := [{medium := Medium.printed, form := Form.numbers, amount := 100}]} == some 100)

-- typewritten over printed (P01): typewritten prevails over printed
#guard (prevailingAmount {terms := [{medium := Medium.printed, form := Form.words, amount := 100}, {medium := Medium.typewritten, form := Form.words, amount := 200}]} == some 200)

-- handwritten over typewritten (P01): handwritten prevails
#guard (prevailingAmount {terms := [{medium := Medium.typewritten, form := Form.words, amount := 200}, {medium := Medium.handwritten, form := Form.words, amount := 300}]} == some 300)

-- handwritten over printed, handwritten first (P01): handwritten prevails over both
#guard (prevailingAmount {terms := [{medium := Medium.handwritten, form := Form.numbers, amount := 300}, {medium := Medium.printed, form := Form.numbers, amount := 100}]} == some 300)

-- words over numbers same medium (P01): words prevail over numbers
#guard (prevailingAmount {terms := [{medium := Medium.printed, form := Form.numbers, amount := 100}, {medium := Medium.printed, form := Form.words, amount := 200}]} == some 200)

-- words over numbers handwritten (P01): words prevail over numbers
#guard (prevailingAmount {terms := [{medium := Medium.handwritten, form := Form.words, amount := 700}, {medium := Medium.handwritten, form := Form.numbers, amount := 900}]} == some 700)

-- three terms all printed (P01): only words term
#guard (prevailingAmount {terms := [{medium := Medium.printed, form := Form.numbers, amount := 1}, {medium := Medium.printed, form := Form.words, amount := 2}, {medium := Medium.printed, form := Form.numbers, amount := 3}]} == some 2)

-- three all handwritten (P01): words prevail
#guard (prevailingAmount {terms := [{medium := Medium.handwritten, form := Form.numbers, amount := 10}, {medium := Medium.handwritten, form := Form.numbers, amount := 20}, {medium := Medium.handwritten, form := Form.words, amount := 30}]} == some 30)

-- all three media in words (P01): handwritten prevails over both
#guard (prevailingAmount {terms := [{medium := Medium.typewritten, form := Form.words, amount := 2}, {medium := Medium.handwritten, form := Form.words, amount := 3}, {medium := Medium.printed, form := Form.words, amount := 1}]} == some 3)

-- handwritten words beat printed numbers (P01): both rules favor the handwritten words
#guard (prevailingAmount {terms := [{medium := Medium.printed, form := Form.numbers, amount := 40}, {medium := Medium.handwritten, form := Form.words, amount := 50}]} == some 50)

-- typewritten words beat printed numbers (P01): both rules favor the typewritten words
#guard (prevailingAmount {terms := [{medium := Medium.typewritten, form := Form.words, amount := 80}, {medium := Medium.printed, form := Form.numbers, amount := 90}]} == some 80)

-- typewritten numbers beat printed numbers (P01): typewritten prevails over printed
#guard (prevailingAmount {terms := [{medium := Medium.printed, form := Form.numbers, amount := 5}, {medium := Medium.typewritten, form := Form.numbers, amount := 6}]} == some 6)

end CaliforniaLaw.COM.S3114
