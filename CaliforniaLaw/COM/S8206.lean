/-!
# Commercial Code § 8206

Status: **passed**

## The law

Stats. 1996, Ch. 497, Sec. 9 (SB 1591, 1995-96 session). In force from 1997-01-01.

**P01** (a) If a security certificate contains the signatures necessary to its issue or transfer but is incomplete in any other respect, the following apply:

**P02** (1) Any person may complete it by filling in the blanks as authorized.

**P03** (2) Even if the blanks are incorrectly filled in, the security certificate as completed is enforceable by a purchaser who took it for value and without notice of the incorrectness.

**P04** (b) A complete security certificate that has been improperly altered, even if fraudulently, remains enforceable, but only according to its original terms.
-/

/-!
## Choices made where the text is open

- P02: any person may complete blanks as authorized, but the section does not say how the completed certificate is enforced. Read as: no result from this section (notByThisSection). Other law (not in this section) probably makes it enforceable as completed.
- P03: a purchaser who is not for value or had notice gets no result from this section, not a denial of enforcement.
- P04: "complete" is read as not incomplete; the original terms apply regardless of who enforces, including a purchaser without notice.
- Header gap: P03 says "purchaser", but the header has no separate fact for being a purchaser beyond "purchaserForValue".
- Blanks filled in correctly as authorized: P02 lets anyone complete it, but the section does not expressly say the completed certificate is enforceable as completed or by whom.
- Incomplete certificate with blanks never filled in, held by a purchaser: not addressed.
- A certificate that both had blanks incorrectly filled and was later altered: which rule governs is not stated.
-/

/-!
## Points a checker marked as unclear or missing

- For a correctly completed certificate held by someone who is not a purchaser for value without notice, the section does not clearly say it is enforceable as completed. In that case notByThisSection is a fair answer.
- P02/P03 - the section does not expressly say who may enforce a certificate completed as authorized; the code gives asCompleted only to a purchaser for value without notice and notByThisSection otherwise, a defensible reading.
- P01-P04 - a certificate that was completed from blanks and later improperly altered cannot be expressed distinctly (incomplete and completeButAltered interact only via !incomplete).
-/

namespace CaliforniaLaw.COM.S8206

/-- How a certificate may be enforced. -/
inductive Enforce where
  /-- Enforceable as completed (P03). -/
  | asCompleted
  /-- Enforceable only according to its original terms (P04). -/
  | originalTerms
  /-- This section makes it enforceable in no such way. -/
  | notByThisSection
  deriving DecidableEq, Repr

/-- Facts about a security certificate and a person trying to enforce it. -/
structure Case where
  /-- The certificate has the signatures necessary to issue or transfer it (P01). -/
  hasNecessarySignatures : Bool := false
  /-- It is incomplete in some other respect, i.e. has blanks (P01). -/
  incomplete : Bool := false
  /-- The blanks were filled in as authorized (P02). -/
  filledAsAuthorized : Bool := false
  /-- The blanks were filled in incorrectly (P03). -/
  filledIncorrectly : Bool := false
  /-- The enforcer is a purchaser who took it for value (P03). -/
  purchaserForValue : Bool := false
  /-- The purchaser took without notice of the incorrectness (P03). -/
  withoutNotice : Bool := false
  /-- The certificate was complete and has been improperly altered, even fraudulently (P04). -/
  completeButAltered : Bool := false
  deriving DecidableEq, Repr

/-- How the certificate may be enforced by the person in the case. Covers only the
completion and alteration rules of this section; not other defenses. -/
-- (a)(1) "Any person may complete it by filling in the blanks as authorized."
-- (a)(2) "Even if the blanks are incorrectly filled in, the security certificate as completed is enforceable
-- by a purchaser who took it for value and without notice of the incorrectness."
-- (b) "A complete security certificate that has been improperly altered, even if fraudulently, remains
-- enforceable, but only according to its original terms."
-- Reading: "even if" means (a)(2) covers both correct (authorized) and incorrect filling, so a purchaser
-- for value without notice gets asCompleted either way. The blanks must actually have been filled in.
-- Whether others (non-purchasers) may enforce an authorized completion is not said: notByThisSection.
def enforceability (c : Case) : Enforce :=
  if c.hasNecessarySignatures && c.incomplete then
    if (c.filledAsAuthorized || c.filledIncorrectly) && c.purchaserForValue && c.withoutNotice then .asCompleted
    else .notByThisSection
  else if c.completeButAltered && !c.incomplete then .originalTerms
  else .notByThisSection

#guard enforceability { hasNecessarySignatures := true, incomplete := true, filledIncorrectly := true, purchaserForValue := true, withoutNotice := true } = .asCompleted
#guard enforceability { hasNecessarySignatures := true, incomplete := true, filledAsAuthorized := true, purchaserForValue := true, withoutNotice := true } = .asCompleted
#guard enforceability { hasNecessarySignatures := true, incomplete := true, filledIncorrectly := true, purchaserForValue := true, withoutNotice := false } = .notByThisSection
#guard enforceability { hasNecessarySignatures := true, incomplete := true, filledIncorrectly := true, purchaserForValue := false, withoutNotice := true } = .notByThisSection
#guard enforceability { hasNecessarySignatures := false, incomplete := true, filledIncorrectly := true, purchaserForValue := true, withoutNotice := true } = .notByThisSection
#guard enforceability { hasNecessarySignatures := true, incomplete := true, filledAsAuthorized := true } = .notByThisSection
#guard enforceability { hasNecessarySignatures := true, incomplete := true, purchaserForValue := true, withoutNotice := true } = .notByThisSection
#guard enforceability { completeButAltered := true } = .originalTerms
#guard enforceability { completeButAltered := true, purchaserForValue := true, withoutNotice := true } = .originalTerms
#guard enforceability {} = .notByThisSection

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- incorrect blanks, BFP for value (P01 P03): purchaser for value without notice enforces as completed
#guard (enforceability {hasNecessarySignatures := true, incomplete := true, filledIncorrectly := true, purchaserForValue := true, withoutNotice := true} == Enforce.asCompleted)

-- incorrect blanks, purchaser with notice (P03): notice of incorrectness defeats P03
#guard (enforceability {hasNecessarySignatures := true, incomplete := true, filledIncorrectly := true, purchaserForValue := true, withoutNotice := false} == Enforce.notByThisSection)

-- incorrect blanks, not for value (P03): must take for value
#guard (enforceability {hasNecessarySignatures := true, incomplete := true, filledIncorrectly := true, purchaserForValue := false, withoutNotice := true} == Enforce.notByThisSection)

-- incorrect blanks, neither value nor no-notice (P03): not a protected purchaser
#guard (enforceability {hasNecessarySignatures := true, incomplete := true, filledIncorrectly := true} == Enforce.notByThisSection)

-- missing signatures (P01 P03): P01 requires necessary signatures
#guard (enforceability {hasNecessarySignatures := false, incomplete := true, filledIncorrectly := true, purchaserForValue := true, withoutNotice := true} == Enforce.notByThisSection)

-- complete altered, BFP (P04): altered certificate enforceable only by original terms
#guard (enforceability {hasNecessarySignatures := true, completeButAltered := true, purchaserForValue := true, withoutNotice := true} == Enforce.originalTerms)

-- complete altered, non-purchaser (P04): remains enforceable per original terms
#guard (enforceability {hasNecessarySignatures := true, completeButAltered := true} == Enforce.originalTerms)

-- complete altered, holder with notice (P04): P04 has no notice requirement
#guard (enforceability {hasNecessarySignatures := true, completeButAltered := true, purchaserForValue := true, withoutNotice := false} == Enforce.originalTerms)

-- complete altered fraudulently, not for value (P04): even if fraudulently, original terms
#guard (enforceability {hasNecessarySignatures := true, completeButAltered := true, purchaserForValue := false, withoutNotice := true} == Enforce.originalTerms)

-- nothing (P01 P04): no completion or alteration facts
#guard (enforceability {} == Enforce.notByThisSection)

-- incomplete without signatures, no fill (P01): P01 conditions not met
#guard (enforceability {incomplete := true} == Enforce.notByThisSection)

-- no signatures, incorrect, with notice (P01 P03): neither signatures nor without notice
#guard (enforceability {incomplete := true, filledIncorrectly := true, purchaserForValue := true} == Enforce.notByThisSection)

-- audit 1 case 0 (whole section): "Even if" means the rule covers both correct and incorrect filling. So a purchaser for value without notice can enforce a properly authorized completion as completed. The other reading is that the section only rules on incorrect filling and is silent otherwise, but that ignores the words "even if", so the point is not fairly open.
#guard (enforceability { hasNecessarySignatures := true, incomplete := true, filledAsAuthorized := true, purchaserForValue := true, withoutNotice := true } == Enforce.asCompleted)

end CaliforniaLaw.COM.S8206
