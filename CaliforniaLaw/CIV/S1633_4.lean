/-!
# Civil Code § 1633.4

Status: **passed**

## The law

Stats. 1999, Ch. 428, Sec. 1 (SB 820, 1999-00 session). In force from 2000-01-01.

**P01** This title applies to any electronic record or electronic signature created, generated, sent, communicated, received, or stored on or after January 1, 2000.
-/

/-!
## Choices made where the text is open

- The list "created, generated, sent, communicated, received, or stored" is read as "any one of these on or after January 1, 2000" (not all, and not the first act only). Please confirm.
- A record with no dated act at all is treated as not covered.
-/

/-!
## Points a checker marked as unclear or missing

- Whether the thing is an electronic record or signature at all is not a fact in the model; the function presupposes it.
-/

namespace CaliforniaLaw.CIV.S1633_4

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 2000
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about one electronic record or signature (P01). Each act is a separate date; `none` means that act did not happen. -/
structure Case where
  /-- Date the record or signature was created (P01). -/
  createdOn : Option Date := none
  /-- Date it was generated (P01). -/
  generatedOn : Option Date := none
  /-- Date it was sent (P01). -/
  sentOn : Option Date := none
  /-- Date it was communicated (P01). -/
  communicatedOn : Option Date := none
  /-- Date it was received (P01). -/
  receivedOn : Option Date := none
  /-- Date it was stored (P01). -/
  storedOn : Option Date := none
  deriving DecidableEq, Repr

-- Helper: an act happened on or after January 1, 2000.
def actOnOrAfterCutoff : Option Date → Bool
  | none => false
  | some d => d.year > 2000 || (d.year == 2000 && (d.month > 1 || (d.month == 1 && d.day >= 1)))

/-- 1 if the title applies to this electronic record or signature, else 0. It applies if ANY of the six acts (created, generated, sent, communicated, received, stored) happened on or after January 1, 2000, even if other acts were earlier (P01). Does not cover whether the parties agreed to electronic transactions (other sections). -/
-- "This title applies to any electronic record or electronic signature created, generated, sent,
-- communicated, received, or stored on or after January 1, 2000."
-- Reading: the list is disjunctive; any one act on or after the cutoff suffices.
def titleApplies (c : Case) : Nat :=
  if actOnOrAfterCutoff c.createdOn || actOnOrAfterCutoff c.generatedOn
      || actOnOrAfterCutoff c.sentOn || actOnOrAfterCutoff c.communicatedOn
      || actOnOrAfterCutoff c.receivedOn || actOnOrAfterCutoff c.storedOn
  then 1 else 0

#guard titleApplies { createdOn := some { year := 2000, month := 1, day := 1 } } = 1
#guard titleApplies { createdOn := some { year := 1999, month := 12, day := 31 } } = 0
#guard titleApplies { createdOn := some { year := 2000, month := 1, day := 2 } } = 1
#guard titleApplies { storedOn := some { year := 2000, month := 1, day := 1 } } = 1
#guard titleApplies { createdOn := some { year := 1999, month := 6, day := 1 }, storedOn := some { year := 2001, month := 3, day := 4 } } = 1
#guard titleApplies { sentOn := some { year := 1999, month := 12, day := 31 }, receivedOn := some { year := 1999, month := 12, day := 31 } } = 0
#guard titleApplies { receivedOn := some { year := 2024, month := 5, day := 5 } } = 1
#guard titleApplies { generatedOn := some { year := 1998, month := 12, day := 31 }, communicatedOn := some { year := 2000, month := 1, day := 1 } } = 1
#guard titleApplies {} = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- Created exactly Jan 1 2000 (P01): on or after January 1, 2000 includes the day itself
#guard (titleApplies {createdOn := some ⟨2000, 1, 1⟩} == 1)

-- Created Dec 31 1999 (P01): one day before the date; no other act
#guard (titleApplies {createdOn := some ⟨1999, 12, 31⟩} == 0)

-- Created Jan 2 2000 (P01): one day after
#guard (titleApplies {createdOn := some ⟨2000, 1, 2⟩} == 1)

-- No acts at all (P01): nothing created, generated, sent, communicated, received or stored on or after the date
#guard (titleApplies {} == 0)

-- Generated Jan 1 2000 only (P01): generated on the date
#guard (titleApplies {generatedOn := some ⟨2000, 1, 1⟩} == 1)

-- Sent Dec 31 1999 only (P01): only act before the date
#guard (titleApplies {sentOn := some ⟨1999, 12, 31⟩} == 0)

-- Communicated 2000-02-01 (P01): after the date
#guard (titleApplies {communicatedOn := some ⟨2000, 2, 1⟩} == 1)

-- Received 1999-12-01 (P01): before the date
#guard (titleApplies {receivedOn := some ⟨1999, 12, 1⟩} == 0)

-- Stored 2025-06-15 (P01): stored well after the date
#guard (titleApplies {storedOn := some ⟨2025, 6, 15⟩} == 1)

-- Created 1998, stored Jan 1 2000 (P01): any listed act on or after the date suffices
#guard (titleApplies {createdOn := some ⟨1998, 5, 10⟩, storedOn := some ⟨2000, 1, 1⟩} == 1)

-- Created 1999, sent 1999, received Jan 3 2000 (P01): receipt after the date
#guard (titleApplies {createdOn := some ⟨1999, 11, 1⟩, sentOn := some ⟨1999, 12, 31⟩, receivedOn := some ⟨2000, 1, 3⟩} == 1)

-- All six acts in 1999 (P01): every act before January 1, 2000
#guard (titleApplies {createdOn := some ⟨1999, 1, 1⟩, generatedOn := some ⟨1999, 2, 1⟩, sentOn := some ⟨1999, 3, 1⟩, communicatedOn := some ⟨1999, 12, 30⟩, receivedOn := some ⟨1999, 12, 31⟩, storedOn := some ⟨1999, 12, 31⟩} == 0)

-- Year 1999 with late month/day still before (P01): dates compared by year first; 1999-12-31 is before 2000-01-01
#guard (titleApplies {storedOn := some ⟨1999, 12, 31⟩, sentOn := some ⟨1990, 6, 6⟩} == 0)

-- 2000-12-31 after even though day/month large (P01): later in year 2000
#guard (titleApplies {sentOn := some ⟨2000, 12, 31⟩} == 1)

-- 2001-01-01 (P01): after the date
#guard (titleApplies {generatedOn := some ⟨2001, 1, 1⟩} == 1)

-- Created 2005, stored 1999 (P01): creation on or after the date suffices even with an earlier act
#guard (titleApplies {createdOn := some ⟨2005, 3, 3⟩, storedOn := some ⟨1999, 1, 1⟩} == 1)

end CaliforniaLaw.CIV.S1633_4
