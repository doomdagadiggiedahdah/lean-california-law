/-!
# Code of Civil Procedure § 469

Status: **passed**

## The law

Stats. 2017, Ch. 561, Sec. 22 (AB 1516, 2017-18 session). In force from 2018-01-01.

**P01** Variance between the allegation in a pleading and the proof shall not be deemed material, unless it has actually misled the adverse party to his or her prejudice in maintaining his or her action or defense upon the merits.

**P02** If it appears that a party has been so misled, the court may order the pleading to be amended, upon such terms as may be just.
-/

/-!
## Choices made where the text is open

- P02 "If it appears that a party has been so misled": I treated this as the same fact as actual misleading to prejudice in P01 (not a lesser "appears" standard), and as requiring that a variance exists. Please confirm.
- P02 "may" and "such terms as may be just" are left to the court; the rule only says the power exists.
- No variance exists but the adverse-party-misled flag is true: whether a "material variance" or a P02 amendment can exist without any variance is not addressed.
-/

/-!
## Points a checker marked as unclear or missing

- courtMayOrderAmendment models only that the power exists. The court's discretion and 'such terms as may be just' are not modelled, which is fair.
- 'actually misled' and 'to his or her prejudice ... upon the merits' are one combined boolean, so being misled without prejudice cannot be represented separately. Either way the result is not material, so the answer does not change.
-/

namespace CaliforniaLaw.CCP.S469

/-- Facts about a variance between a pleading and the proof (P01-P02). -/
structure Case where
  /-- The proof varies from the allegation in the pleading (P01). -/
  varianceExists : Bool := true
  /-- The variance has actually misled the adverse party to their prejudice in maintaining their action
  or defense on the merits (P01, P02). -/
  actuallyMisledToPrejudice : Bool := false
  deriving DecidableEq, Repr

/-- True if the variance is material (P01). -/
-- "Variance between the allegation in a pleading and the proof shall not be deemed material, unless it
-- has actually misled the adverse party to his or her prejudice in maintaining his or her action or
-- defense upon the merits."
-- Reading: material only if a variance exists AND the party was actually misled to prejudice.
def varianceMaterial (c : Case) : Bool := c.varianceExists && c.actuallyMisledToPrejudice

/-- True if the court may order the pleading amended on just terms (P02). Does NOT cover what terms. -/
-- "If it appears that a party has been so misled, the court may order the pleading to be amended,
-- upon such terms as may be just."
-- Plainest reading: the power exists when a variance exists and the party was so misled. Whether the
-- court actually exercises it is discretionary and not modelled.
def courtMayOrderAmendment (c : Case) : Bool := c.varianceExists && c.actuallyMisledToPrejudice

#guard varianceMaterial {} == false
#guard varianceMaterial { actuallyMisledToPrejudice := true } == true
#guard varianceMaterial { varianceExists := false, actuallyMisledToPrejudice := true } == false
#guard varianceMaterial { varianceExists := false } == false
#guard courtMayOrderAmendment {} == false
#guard courtMayOrderAmendment { actuallyMisledToPrejudice := true } == true
#guard courtMayOrderAmendment { varianceExists := false, actuallyMisledToPrejudice := true } == false
#guard courtMayOrderAmendment { varianceExists := false } == false
#guard varianceMaterial { varianceExists := true, actuallyMisledToPrejudice := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- variance, not misled: not material (P01): variance is not material unless it actually misled the adverse party
#guard (varianceMaterial {} == false)

-- variance, misled to prejudice: material (P01): the unless-condition is met
#guard (varianceMaterial {actuallyMisledToPrejudice := true} == true)

-- explicit variance, not misled (P01): not misled, so not material
#guard (varianceMaterial {varianceExists := true, actuallyMisledToPrejudice := false} == false)

-- explicit variance, misled (P01): misled to prejudice makes it material
#guard (varianceMaterial {varianceExists := true, actuallyMisledToPrejudice := true} == true)

-- no variance, not misled: not material (P01): nothing misled anyone, so no materiality
#guard (varianceMaterial {varianceExists := false, actuallyMisledToPrejudice := false} == false)

-- amendment when misled (P02): if a party has been so misled the court may order amendment
#guard (courtMayOrderAmendment {actuallyMisledToPrejudice := true} == true)

-- no amendment power under P02 when not misled (P02): P02 power arises only if a party has been so misled
#guard (courtMayOrderAmendment {} == false)

-- amendment explicit both true (P02): misled party, court may order amendment
#guard (courtMayOrderAmendment {varianceExists := true, actuallyMisledToPrejudice := true} == true)

-- no variance, not misled: no amendment (P02): no party misled
#guard (courtMayOrderAmendment {varianceExists := false, actuallyMisledToPrejudice := false} == false)

-- misled: both material and amendable (P01 P02): misled triggers both
#guard ((varianceMaterial {actuallyMisledToPrejudice := true} && courtMayOrderAmendment {actuallyMisledToPrejudice := true}) == true)

-- not misled: neither (P01 P02): neither consequence without misleading
#guard ((varianceMaterial {actuallyMisledToPrejudice := false} || courtMayOrderAmendment {actuallyMisledToPrejudice := false}) == false)

-- material and amendment agree when misled (P01 P02): both true on the same facts
#guard (decide (varianceMaterial {actuallyMisledToPrejudice := true} = courtMayOrderAmendment {actuallyMisledToPrejudice := true}))

end CaliforniaLaw.CCP.S469
