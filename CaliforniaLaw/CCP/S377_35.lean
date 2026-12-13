/-!
# Code of Civil Procedure § 377.35

Status: **passed**

## The law

Stats. 1992, Ch. 178, Sec. 20 (SB 1496, 1991-92 session). In force from 1993-01-01.

**P01** On or after January 1, 1993, this article applies to the commencement of an action or proceeding the decedent was entitled to commence, and to the continuation of an action or proceeding commenced by the decedent, regardless of whether the decedent died before, on, or after January 1, 1993.
-/

/-!
## Choices made where the text is open

- Death date after the asOf date for an action being commenced after death: this is factually incoherent and the section does not address it.
-/

namespace CaliforniaLaw.CCP.S377_35

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 1993
  /-- Month, 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Kind of proceeding. -/
inductive ActionKind where
  /-- An action or proceeding the decedent was entitled to commence (being commenced after death). P01 -/
  | commenceAfterDeath
  /-- An action or proceeding the decedent had already commenced, being continued. P01 -/
  | continueDecedentsAction
  /-- Anything else. -/
  | other
  deriving DecidableEq, Repr

/-- Facts for the question. -/
structure Case where
  /-- Kind of action or proceeding. P01 -/
  kind : ActionKind := ActionKind.other
  /-- The date as of which the question is asked (the date the article would be applied). P01 -/
  asOf : Date := {}
  /-- The decedent's date of death. Irrelevant by P01's terms (before, on, or after Jan 1, 1993). P01 -/
  deathDate : Date := {}
  deriving DecidableEq, Repr

/-- Whether the article (Article containing section 377.35) applies to the action or proceeding as of asOf. Does NOT cover whether the claim survives or any limitation period. -/
/- "On or after January 1, 1993, this article applies to the commencement of an action or
   proceeding the decedent was entitled to commence, and to the continuation of an action or
   proceeding commenced by the decedent, regardless of whether the decedent died before, on,
   or after January 1, 1993." Death date is ignored. -/
def articleApplies (c : Case) : Bool :=
  c.asOf.year >= 1993 &&
    (match c.kind with
     | ActionKind.commenceAfterDeath => true
     | ActionKind.continueDecedentsAction => true
     | ActionKind.other => false)

#guard articleApplies { kind := .commenceAfterDeath, asOf := { year := 1993, month := 1, day := 1 } } == true
#guard articleApplies { kind := .commenceAfterDeath, asOf := { year := 1992, month := 12, day := 31 } } == false
#guard articleApplies { kind := .continueDecedentsAction, asOf := { year := 2020, month := 6, day := 1 } } == true
#guard articleApplies { kind := .continueDecedentsAction, asOf := { year := 1992, month := 12, day := 31 } } == false
#guard articleApplies { kind := .other, asOf := { year := 2020, month := 6, day := 1 } } == false
#guard articleApplies { kind := .commenceAfterDeath, asOf := { year := 2000 }, deathDate := { year := 1980 } } == true
#guard articleApplies { kind := .commenceAfterDeath, asOf := { year := 2000 }, deathDate := { year := 1993 } } == true
#guard articleApplies { kind := .commenceAfterDeath, asOf := { year := 2000 }, deathDate := { year := 1999 } } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- commence, on 1993-01-01, death 1990 (P01): on Jan 1 1993, death before
#guard (articleApplies {kind := ActionKind.commenceAfterDeath, asOf := ⟨1993, 1, 1⟩, deathDate := ⟨1990, 6, 1⟩} == true)

-- continue, on 1993-01-01, death same day (P01): death on Jan 1 1993 is covered
#guard (articleApplies {kind := ActionKind.continueDecedentsAction, asOf := ⟨1993, 1, 1⟩, deathDate := ⟨1993, 1, 1⟩} == true)

-- commence, 1992-12-31 (P01): one day before Jan 1 1993
#guard (articleApplies {kind := ActionKind.commenceAfterDeath, asOf := ⟨1992, 12, 31⟩, deathDate := ⟨1992, 1, 1⟩} == false)

-- continue, 1992-12-31 (P01): one day before Jan 1 1993
#guard (articleApplies {kind := ActionKind.continueDecedentsAction, asOf := ⟨1992, 12, 31⟩, deathDate := ⟨1992, 1, 1⟩} == false)

-- continue, 2001-01-02, death 2000 (P01): death after Jan 1 1993 covered
#guard (articleApplies {kind := ActionKind.continueDecedentsAction, asOf := ⟨2001, 1, 2⟩, deathDate := ⟨2000, 5, 5⟩} == true)

-- commence, 1993-01-02 (P01): one day after; death before
#guard (articleApplies {kind := ActionKind.commenceAfterDeath, asOf := ⟨1993, 1, 2⟩, deathDate := ⟨1992, 12, 31⟩} == true)

-- other kind, 2000 (P01): not a covered kind
#guard (articleApplies {kind := ActionKind.other, asOf := ⟨2000, 1, 1⟩, deathDate := ⟨1999, 1, 1⟩} == false)

-- other kind, 1992 (P01): neither kind nor date
#guard (articleApplies {kind := ActionKind.other, asOf := ⟨1992, 6, 1⟩, deathDate := ⟨1992, 1, 1⟩} == false)

-- commence 2025, death 1950 (P01): death long before is irrelevant
#guard (articleApplies {kind := ActionKind.commenceAfterDeath, asOf := ⟨2025, 7, 15⟩, deathDate := ⟨1950, 3, 3⟩} == true)

-- continue 1993-02-01, death 1992-12-31 (P01): death before Jan 1 1993 covered
#guard (articleApplies {kind := ActionKind.continueDecedentsAction, asOf := ⟨1993, 2, 1⟩, deathDate := ⟨1992, 12, 31⟩} == true)

-- commence 1992-01-01 (P01): before Jan 1 1993
#guard (articleApplies {kind := ActionKind.commenceAfterDeath, asOf := ⟨1992, 1, 1⟩, deathDate := ⟨1991, 1, 1⟩} == false)

-- commence 1993-12-31, death 1993-06-01 (P01): after Jan 1 1993
#guard (articleApplies {kind := ActionKind.commenceAfterDeath, asOf := ⟨1993, 12, 31⟩, deathDate := ⟨1993, 6, 1⟩} == true)

end CaliforniaLaw.CCP.S377_35
