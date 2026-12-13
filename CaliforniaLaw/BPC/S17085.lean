/-!
# Business and Professions Code § 17085

Status: **passed**

## The law

Stats. 1941, Ch. 526. In force from between 1941-01-01 and 1943-01-01 (exact day not in files).

**P01** If, at any time while any action for a violation of this chapter is pending, it appears to the court that an extensive examination of books, papers, records, or documents is or may become material or relevant to the issues in the action, the court may, in its discretion, upon the application of any party to the action, or upon its own motion, order a reference to be had in the manner and form provided in Part 2, Title 8, Chapter 6 of the Code of Civil Procedure.
-/

/-!
## Choices made where the text is open

- "is or may become material or relevant": whether an extensive examination meets this is for the court. The header takes it as one fact.
- "in its discretion": the function says only that the court may order a reference. The court's choice is not modelled.
- The section has no in-force day (between 1941-01-01 and 1943-01-01). Not modelled.
-/

namespace CaliforniaLaw.BPC.S17085

/-- A pending action and a possible reference (P01). -/
structure Case where
  /-- The action is for a violation of this chapter (P01). -/
  actionForViolation : Bool := true
  /-- The action is pending at the time (P01). -/
  pending : Bool := true
  /-- It appears to the court that an extensive examination of books, papers, records or documents is or may become material or relevant to the issues (P01). -/
  extensiveExaminationRelevant : Bool := false
  /-- A party to the action applied for a reference (P01). -/
  partyApplied : Bool := false
  /-- The court acts on its own motion (P01). -/
  courtOwnMotion : Bool := false
  deriving DecidableEq, Repr

/-- True if the court has power to order a reference under Code of Civil Procedure Part 2, Title 8, Chapter 6 (P01). It is discretionary: true means the court may, not must. Does NOT cover the reference procedure.
"If, at any time while any action for a violation of this chapter is pending, it appears to the court that an extensive examination of books, papers, records, or documents is or may become material or relevant to the issues in the action, the court may, in its discretion, upon the application of any party to the action, or upon its own motion, order a reference ..." -/
def mayOrderReference (c : Case) : Bool :=
  c.actionForViolation && c.pending && c.extensiveExaminationRelevant &&
    (c.partyApplied || c.courtOwnMotion)

#guard mayOrderReference { extensiveExaminationRelevant := true, partyApplied := true } = true
#guard mayOrderReference { extensiveExaminationRelevant := true, courtOwnMotion := true } = true
#guard mayOrderReference { extensiveExaminationRelevant := true, partyApplied := true, courtOwnMotion := true } = true
#guard mayOrderReference { extensiveExaminationRelevant := true } = false
#guard mayOrderReference { partyApplied := true } = false
#guard mayOrderReference { extensiveExaminationRelevant := true, partyApplied := true, pending := false } = false
#guard mayOrderReference { extensiveExaminationRelevant := true, courtOwnMotion := true, actionForViolation := false } = false
#guard mayOrderReference {} = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- party applies, examination relevant (P01): upon application of any party
#guard (mayOrderReference {extensiveExaminationRelevant := true, partyApplied := true} == true)

-- own motion, examination relevant (P01): or upon its own motion
#guard (mayOrderReference {extensiveExaminationRelevant := true, courtOwnMotion := true} == true)

-- both application and own motion (P01): either trigger suffices
#guard (mayOrderReference {extensiveExaminationRelevant := true, partyApplied := true, courtOwnMotion := true} == true)

-- no application and no own motion (P01): needs application of a party or own motion
#guard (mayOrderReference {extensiveExaminationRelevant := true} == false)

-- examination not relevant (P01): must appear an extensive examination is or may become material
#guard (mayOrderReference {extensiveExaminationRelevant := false, partyApplied := true, courtOwnMotion := true} == false)

-- action not pending (P01): while action is pending
#guard (mayOrderReference {pending := false, extensiveExaminationRelevant := true, partyApplied := true} == false)

-- not an action for violation of chapter (P01): action for a violation of this chapter
#guard (mayOrderReference {actionForViolation := false, extensiveExaminationRelevant := true, partyApplied := true} == false)

-- not pending, own motion (P01): pending required
#guard (mayOrderReference {pending := false, extensiveExaminationRelevant := true, courtOwnMotion := true} == false)

-- not for violation, own motion (P01): action must be for violation of chapter
#guard (mayOrderReference {actionForViolation := false, extensiveExaminationRelevant := true, courtOwnMotion := true} == false)

-- defaults (P01): no relevant examination, no trigger
#guard (mayOrderReference {} == false)

-- only own motion, examination not relevant (P01): examination condition not met
#guard (mayOrderReference {courtOwnMotion := true} == false)

-- nothing pending or relevant (P01): no conditions met
#guard (mayOrderReference {actionForViolation := false, pending := false, partyApplied := true} == false)

end CaliforniaLaw.BPC.S17085
