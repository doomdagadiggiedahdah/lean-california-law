/-!
# Code of Civil Procedure § 377.42

Status: **passed**

## The law

Stats. 1992, Ch. 178, Sec. 20 (SB 1496, 1991-92 session). In force from 1993-01-01.

**P01** In an action or proceeding against a decedent’s personal representative or, to the extent provided by statute, against the decedent’s successor in interest, on a cause of action against the decedent, all damages are recoverable that might have been recovered against the decedent had the decedent lived except damages recoverable under Section 3294 of the Civil Code or other punitive or exemplary damages.
-/

/-!
## Choices made where the text is open

- Is "to the extent provided by statute" only a limit on actions against a successor in interest (modelled), or does it also qualify the personal representative's liability?
- Whether a statute caps successor liability at a dollar amount (the header's limitedTo) is a fact from outside this section.
-/

/-!
## Points a checker marked as unclear or missing

- 'to the extent provided by statute' is modeled as none, full, or a cents cap. This is a fair way to express a statutory limit for a successor in interest.
- ordinaryDamagesCents is defined to already be the damages recoverable against the decedent had they lived. Whether a given item meets that test is left to the facts.
-/

namespace CaliforniaLaw.CCP.S377_42

/-- Who the action is brought against (P01). -/
inductive Defendant where
  /-- The decedent's personal representative (P01). -/
  | personalRep
  /-- The decedent's successor in interest (P01). -/
  | successor
  /-- Anyone else; this section does not apply. -/
  | other
  deriving DecidableEq, Repr

/-- How far a statute provides for an action against a successor in interest (P01, "to the extent provided by statute"). -/
inductive SuccessorCoverage where
  /-- No statute provides for the action against the successor. -/
  | none
  /-- A statute provides for the action without limit. -/
  | full
  /-- A statute provides for the action only up to this many cents (for example the value of property received). -/
  | limitedTo (cents : Nat)
  deriving DecidableEq, Repr

/-- Facts about an action on a cause of action against a decedent (CCP 377.42). -/
structure Case where
  /-- P01: who the action is against. -/
  defendant : Defendant := Defendant.personalRep
  /-- P01: the cause of action is one against the decedent (false if it is the representative's or successor's own liability). -/
  causeAgainstDecedent : Bool := true
  /-- P01: how far a statute covers an action against a successor in interest; only used when defendant is successor. -/
  successorCoverage : SuccessorCoverage := SuccessorCoverage.none
  /-- P01: damages (cents) that could have been recovered against the decedent had the decedent lived, excluding punitive or exemplary damages. -/
  ordinaryDamagesCents : Nat := 0
  /-- P01: damages (cents) under Civil Code 3294 or other punitive or exemplary damages. -/
  punitiveDamagesCents : Nat := 0
  deriving DecidableEq, Repr

/-- Maximum damages in cents recoverable in the action under this section (P01): ordinary damages only, never punitive or exemplary; against a successor also capped by any statutory limit, and 0 if no statute covers it. 0 also if the action is not of the covered kind (not on a cause of action against the decedent, or defendant is other). Does NOT cover whether liability is proven or whether a different rule allows recovery outside this section. -/
-- P01: "In an action or proceeding against a decedent's personal representative or, to the extent provided by statute, against the decedent's successor in interest, on a cause of action against the decedent, all damages are recoverable that might have been recovered against the decedent had the decedent lived except damages recoverable under Section 3294 of the Civil Code or other punitive or exemplary damages."
-- The "except" removes punitive damages for both kinds of defendant; "to the extent provided by statute" limits only the successor.
def recoverableDamagesCents (c : Case) : Nat :=
  if c.causeAgainstDecedent then
    match c.defendant with
    | Defendant.personalRep => c.ordinaryDamagesCents
    | Defendant.successor =>
      match c.successorCoverage with
      | SuccessorCoverage.none => 0
      | SuccessorCoverage.full => c.ordinaryDamagesCents
      | SuccessorCoverage.limitedTo n => Nat.min c.ordinaryDamagesCents n
    | Defendant.other => 0
  else 0

#guard recoverableDamagesCents { ordinaryDamagesCents := 1000 } == 1000
#guard recoverableDamagesCents { ordinaryDamagesCents := 1000, punitiveDamagesCents := 5000 } == 1000
#guard recoverableDamagesCents { ordinaryDamagesCents := 0, punitiveDamagesCents := 5000 } == 0
#guard recoverableDamagesCents { causeAgainstDecedent := false, ordinaryDamagesCents := 1000 } == 0
#guard recoverableDamagesCents { defendant := Defendant.other, ordinaryDamagesCents := 1000 } == 0
#guard recoverableDamagesCents { defendant := Defendant.successor, ordinaryDamagesCents := 1000 } == 0
#guard recoverableDamagesCents { defendant := Defendant.successor, successorCoverage := SuccessorCoverage.full, ordinaryDamagesCents := 1000 } == 1000
#guard recoverableDamagesCents { defendant := Defendant.successor, successorCoverage := SuccessorCoverage.limitedTo 600, ordinaryDamagesCents := 1000 } == 600
#guard recoverableDamagesCents { defendant := Defendant.successor, successorCoverage := SuccessorCoverage.limitedTo 1000, ordinaryDamagesCents := 1000 } == 1000
#guard recoverableDamagesCents { defendant := Defendant.successor, successorCoverage := SuccessorCoverage.limitedTo 1500, ordinaryDamagesCents := 1000 } == 1000

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- personal rep, ordinary and punitive (P01): punitive damages excluded
#guard (recoverableDamagesCents { ordinaryDamagesCents := 100000, punitiveDamagesCents := 50000 } == 100000)

-- personal rep, only punitive (P01): punitive/exemplary not recoverable
#guard (recoverableDamagesCents { punitiveDamagesCents := 50000 } == 0)

-- personal rep, cause not against decedent (P01): section covers causes of action against the decedent
#guard (recoverableDamagesCents { causeAgainstDecedent := false, ordinaryDamagesCents := 100000 } == 0)

-- other defendant (P01): section does not apply
#guard (recoverableDamagesCents { defendant := Defendant.other, ordinaryDamagesCents := 100000 } == 0)

-- successor, no statute (P01): only to the extent provided by statute
#guard (recoverableDamagesCents { defendant := Defendant.successor, ordinaryDamagesCents := 100000 } == 0)

-- successor, full coverage (P01): all ordinary damages; punitive excluded
#guard (recoverableDamagesCents { defendant := Defendant.successor, successorCoverage := SuccessorCoverage.full, ordinaryDamagesCents := 100000, punitiveDamagesCents := 70000 } == 100000)

-- successor, limit below damages (P01): capped one under
#guard (recoverableDamagesCents { defendant := Defendant.successor, successorCoverage := SuccessorCoverage.limitedTo 99999, ordinaryDamagesCents := 100000 } == 99999)

-- successor, limit equal to damages (P01): cap exactly at damages
#guard (recoverableDamagesCents { defendant := Defendant.successor, successorCoverage := SuccessorCoverage.limitedTo 100000, ordinaryDamagesCents := 100000 } == 100000)

-- successor, limit above damages (P01): damages below cap
#guard (recoverableDamagesCents { defendant := Defendant.successor, successorCoverage := SuccessorCoverage.limitedTo 100001, ordinaryDamagesCents := 100000 } == 100000)

-- successor, small limit, punitive not added (P01): punitive excluded even under cap
#guard (recoverableDamagesCents { defendant := Defendant.successor, successorCoverage := SuccessorCoverage.limitedTo 30000, ordinaryDamagesCents := 10000, punitiveDamagesCents := 50000 } == 10000)

-- personal rep ignores successor coverage (P01): limit applies only to successor
#guard (recoverableDamagesCents { successorCoverage := SuccessorCoverage.limitedTo 10, ordinaryDamagesCents := 100000 } == 100000)

-- successor, cause not against decedent (P01): not a cause of action against the decedent
#guard (recoverableDamagesCents { defendant := Defendant.successor, successorCoverage := SuccessorCoverage.full, causeAgainstDecedent := false, ordinaryDamagesCents := 100000 } == 0)

end CaliforniaLaw.CCP.S377_42
