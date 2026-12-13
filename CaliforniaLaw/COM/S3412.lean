/-!
# Commercial Code § 3412

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 6 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** The issuer of a note or cashier’s check or other draft drawn on the drawer is obliged to pay the instrument (a) according to its terms at the time it was issued or, if not issued, at the time it first came into possession of a holder, or (b) if the issuer signed an incomplete instrument, according to its terms when completed, to the extent stated in Sections 3115 and 3407.

**P02** The obligation is owed to a person entitled to enforce the instrument or to an indorser who paid the instrument under Section 3415.
-/

/-!
## Choices made where the text is open

- "To the extent stated in Sections 3115 and 3407" limits the completed-instrument amount. Those sections are not in this text, so I trust the header's amountWhenCompletedCents to already reflect that limit.
- If the claimant is both a person entitled to enforce and an indorser who paid, I return a single obligation, not two. Please confirm that is intended.
- The header has no fact for when "not issued" and first held by a holder. I assume amountAtIssueCents already measures the right moment.
-/

/-!
## Points a checker marked as unclear or missing

- P01(b) 'to the extent stated in Sections 3115 and 3407' is delegated to the input amountWhenCompletedCents; fair given the section's cross-reference.
- P01 scope (issuer of a note, cashier's check, or draft drawn on the drawer) has no fact; the code assumes every case is such an instrument.
- the 'issued' flag is unused; the issue-time vs first-holder-possession moment is left to the caller to bake into amountAtIssueCents.
-/

namespace CaliforniaLaw.COM.S3412

/-- Facts about a note, cashier's check or draft drawn on the drawer (COM 3412). -/
structure Case where
  /-- The instrument was issued (P01). -/
  issued : Bool := true
  /-- Amount in cents according to its terms when issued, or if not issued, when it first came into possession of a holder (P01(a)). -/
  amountAtIssueCents : Nat := 0
  /-- The issuer signed an incomplete instrument (P01(b)). -/
  signedIncomplete : Bool := false
  /-- Amount in cents according to its terms when completed, to the extent stated in Sections 3115 and 3407 (P01(b)). -/
  amountWhenCompletedCents : Nat := 0
  /-- The claimant is a person entitled to enforce the instrument (P02). -/
  claimantEntitledToEnforce : Bool := false
  /-- The claimant is an indorser who paid the instrument under Section 3415 (P02). -/
  claimantIndorserWhoPaid : Bool := false
  deriving DecidableEq, Repr

/-- Amount in cents the issuer is obliged to pay the claimant under this section; 0 if the claimant is not a person owed the obligation. Does NOT cover defenses or other sections. -/
/- "The issuer ... is obliged to pay the instrument (a) according to its terms at the time it was issued or,
   if not issued, at the time it first came into possession of a holder, or (b) if the issuer signed an
   incomplete instrument, according to its terms when completed ..."
   "The obligation is owed to a person entitled to enforce the instrument or to an indorser who paid the
   instrument under Section 3415."
   Reading: (b) replaces (a) when the issuer signed an incomplete instrument. The `issued` flag is already
   reflected in amountAtIssueCents (the header says which moment it measures). -/
def issuerObligationCents (c : Case) : Nat :=
  if c.claimantEntitledToEnforce || c.claimantIndorserWhoPaid then
    (if c.signedIncomplete then c.amountWhenCompletedCents else c.amountAtIssueCents)
  else 0

#guard issuerObligationCents { claimantEntitledToEnforce := true, amountAtIssueCents := 10000 } == 10000
#guard issuerObligationCents { claimantIndorserWhoPaid := true, amountAtIssueCents := 10000 } == 10000
#guard issuerObligationCents { amountAtIssueCents := 10000 } == 0
#guard issuerObligationCents { claimantEntitledToEnforce := true, signedIncomplete := true, amountAtIssueCents := 0, amountWhenCompletedCents := 7500 } == 7500
#guard issuerObligationCents { claimantEntitledToEnforce := true, signedIncomplete := true, amountAtIssueCents := 500, amountWhenCompletedCents := 7500 } == 7500
#guard issuerObligationCents { claimantEntitledToEnforce := true, issued := false, amountAtIssueCents := 300 } == 300
#guard issuerObligationCents { claimantEntitledToEnforce := true, amountAtIssueCents := 0 } == 0
#guard issuerObligationCents { claimantEntitledToEnforce := true, claimantIndorserWhoPaid := true, amountAtIssueCents := 1 } == 1
#guard issuerObligationCents { signedIncomplete := true, amountWhenCompletedCents := 99 } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- issued, person entitled to enforce (P01 P02): terms at time issued
#guard (issuerObligationCents {amountAtIssueCents := 100000, claimantEntitledToEnforce := true} == 100000)

-- issued, indorser who paid (P01 P02): owed to indorser who paid under 3415
#guard (issuerObligationCents {amountAtIssueCents := 100000, claimantIndorserWhoPaid := true} == 100000)

-- claimant not owed (P02): not entitled to enforce nor paying indorser
#guard (issuerObligationCents {amountAtIssueCents := 100000} == 0)

-- both claimant flags (P02): either suffices
#guard (issuerObligationCents {amountAtIssueCents := 250000, claimantEntitledToEnforce := true, claimantIndorserWhoPaid := true} == 250000)

-- not issued, first holder terms (P01): terms when first came into possession of a holder
#guard (issuerObligationCents {issued := false, amountAtIssueCents := 70000, claimantEntitledToEnforce := true} == 70000)

-- signed incomplete, completed amount (P01): terms when completed
#guard (issuerObligationCents {amountAtIssueCents := 10000, signedIncomplete := true, amountWhenCompletedCents := 90000, claimantEntitledToEnforce := true} == 90000)

-- signed incomplete, completed amount lower (P01): terms when completed
#guard (issuerObligationCents {amountAtIssueCents := 90000, signedIncomplete := true, amountWhenCompletedCents := 10000, claimantIndorserWhoPaid := true} == 10000)

-- signed incomplete, claimant not owed (P01 P02): obligation not owed to claimant
#guard (issuerObligationCents {signedIncomplete := true, amountWhenCompletedCents := 90000} == 0)

-- complete instrument ignores completion amount (P01): not signed incomplete, so terms at issue
#guard (issuerObligationCents {amountAtIssueCents := 50000, amountWhenCompletedCents := 80000, claimantEntitledToEnforce := true} == 50000)

-- not issued, signed incomplete (P01): completed terms govern incomplete instrument
#guard (issuerObligationCents {issued := false, amountAtIssueCents := 20000, signedIncomplete := true, amountWhenCompletedCents := 30000, claimantEntitledToEnforce := true} == 30000)

-- zero amount (P01): terms say zero
#guard (issuerObligationCents {amountAtIssueCents := 0, claimantEntitledToEnforce := true} == 0)

-- one cent (P01): terms at issue
#guard (issuerObligationCents {amountAtIssueCents := 1, claimantEntitledToEnforce := true} == 1)

end CaliforniaLaw.COM.S3412
