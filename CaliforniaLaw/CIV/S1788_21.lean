/-!
# Civil Code § 1788.21

Status: **passed**

## The law

Stats. 2024, Ch. 522, Sec. 14 (SB 1286, 2023-24 session). In force from 2025-01-01.

**P01** (a) In connection with any covered credit existing or requested to be extended to a person, that person shall within a reasonable time notify the creditor or prospective creditor of any change in that person’s name, address, or employment.

**P02** (b) Each responsibility set forth in subdivision (a) shall apply only if and after the creditor clearly and conspicuously in writing discloses that responsibility to that person.
-/

/-!
## Choices made where the text is open

- "within a reasonable time" is not defined; it is left to a court and the rules do not compute a deadline.
- "only if and after the creditor ... discloses": read as the disclosure must come before the change (per the header fact). A change that happened before disclosure is not counted; confirm whether a pre-disclosure change must be reported once disclosure is made.
- "covered credit" is defined elsewhere and is taken as one yes/no fact.
-/

/-!
## Points a checker marked as unclear or missing

- A change is counted only if the disclosure came before the change. Another reading of 'only if and after' would also make the duty apply, from the time of disclosure, to an earlier change that is still unreported. The model's reading is fair.
- 'Clearly and conspicuously' and 'in writing' are folded into one Bool. Whether a change actually happened in name, address or employment rather than something else is assumed by the ChangeKind type.
-/

namespace CaliforniaLaw.CIV.S1788_21

/-- Kind of change in a person's circumstances (P01). -/
inductive ChangeKind where
  | name
  | address
  | employment
  deriving DecidableEq, Repr

/-- One change in the person's circumstances. -/
structure Change where
  /-- Which kind of change it is (P01). -/
  kind : ChangeKind := ChangeKind.address
  /-- The creditor clearly and conspicuously disclosed in writing, to this person, the
      responsibility to report this kind of change, before the change happened (P02). -/
  disclosedInWritingBefore : Bool := false
  deriving DecidableEq, Repr

/-- Facts about one person with credit. -/
structure Case where
  /-- The credit is "covered credit" and is existing or requested to be extended to the
      person. Defined elsewhere, so one yes/no (P01). -/
  isCoveredCredit : Bool := true
  /-- The changes the person had in name, address, or employment (P01). -/
  changes : List Change := []
  deriving DecidableEq, Repr

/-- Number of the listed changes that the person has a duty to notify the creditor of
    (within a reasonable time) (P01, P02). It does NOT say when the notice is due,
    since "reasonable time" is left open. -/
-- (a) "In connection with any covered credit existing or requested to be extended to a
-- person, that person shall within a reasonable time notify the creditor or prospective
-- creditor of any change in that person's name, address, or employment."
-- (b) "Each responsibility set forth in subdivision (a) shall apply only if and after
-- the creditor clearly and conspicuously in writing discloses that responsibility to
-- that person."
-- All three kinds of change are treated alike; a change counts only if the written
-- disclosure came first.
def changesRequiringNotice (c : Case) : Nat :=
  if c.isCoveredCredit then
    (c.changes.filter (fun ch => ch.disclosedInWritingBefore)).length
  else 0

#guard changesRequiringNotice {} = 0
#guard changesRequiringNotice { changes := [{ disclosedInWritingBefore := true }] } = 1
#guard changesRequiringNotice { changes := [{ disclosedInWritingBefore := false }] } = 0
#guard changesRequiringNotice { isCoveredCredit := false, changes := [{ disclosedInWritingBefore := true }] } = 0
#guard changesRequiringNotice { changes := [{ kind := ChangeKind.name, disclosedInWritingBefore := true }, { kind := ChangeKind.employment, disclosedInWritingBefore := true }, { kind := ChangeKind.address }] } = 2
#guard changesRequiringNotice { changes := [{ kind := ChangeKind.employment, disclosedInWritingBefore := true }] } = 1
#guard changesRequiringNotice { changes := [{ kind := ChangeKind.name }, { kind := ChangeKind.address }] } = 0
#guard changesRequiringNotice { changes := [{ disclosedInWritingBefore := true }, { disclosedInWritingBefore := true }, { disclosedInWritingBefore := true }] } = 3

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no changes (P01): nothing to report
#guard (changesRequiringNotice {changes := []} == 0)

-- address change disclosed (P01 P02): duty applies after disclosure
#guard (changesRequiringNotice {changes := [{kind := ChangeKind.address, disclosedInWritingBefore := true}]} == 1)

-- address change not disclosed (P02): applies only if and after disclosure
#guard (changesRequiringNotice {changes := [{kind := ChangeKind.address, disclosedInWritingBefore := false}]} == 0)

-- name change disclosed (P01 P02): change in name
#guard (changesRequiringNotice {changes := [{kind := ChangeKind.name, disclosedInWritingBefore := true}]} == 1)

-- employment change disclosed (P01 P02): change in employment
#guard (changesRequiringNotice {changes := [{kind := ChangeKind.employment, disclosedInWritingBefore := true}]} == 1)

-- employment change not disclosed (P02): not disclosed
#guard (changesRequiringNotice {changes := [{kind := ChangeKind.employment, disclosedInWritingBefore := false}]} == 0)

-- all three kinds disclosed (P01 P02): each is a change
#guard (changesRequiringNotice {changes := [{kind := ChangeKind.name, disclosedInWritingBefore := true}, {kind := ChangeKind.address, disclosedInWritingBefore := true}, {kind := ChangeKind.employment, disclosedInWritingBefore := true}]} == 3)

-- two of three disclosed (P01 P02): undisclosed address change excluded
#guard (changesRequiringNotice {changes := [{kind := ChangeKind.name, disclosedInWritingBefore := true}, {kind := ChangeKind.address, disclosedInWritingBefore := false}, {kind := ChangeKind.employment, disclosedInWritingBefore := true}]} == 2)

-- two address changes disclosed (P01 P02): any change
#guard (changesRequiringNotice {changes := [{kind := ChangeKind.address, disclosedInWritingBefore := true}, {kind := ChangeKind.address, disclosedInWritingBefore := true}]} == 2)

-- not covered credit (P01): only in connection with covered credit
#guard (changesRequiringNotice {isCoveredCredit := false, changes := [{kind := ChangeKind.name, disclosedInWritingBefore := true}, {kind := ChangeKind.address, disclosedInWritingBefore := true}]} == 0)

-- not covered credit, single change (P01): only covered credit
#guard (changesRequiringNotice {isCoveredCredit := false, changes := [{kind := ChangeKind.employment, disclosedInWritingBefore := true}]} == 0)

-- none disclosed, covered credit (P02): no disclosure
#guard (changesRequiringNotice {isCoveredCredit := true, changes := [{kind := ChangeKind.name}, {kind := ChangeKind.address}, {kind := ChangeKind.employment}]} == 0)

end CaliforniaLaw.CIV.S1788_21
