/-!
# Civil Code § 1714.46

Status: **passed**

## The law

Stats. 2025, Ch. 672, Sec. 1 (AB 316, 2025-26 session). In force from 2026-01-01.

**P01** (a) “Artificial intelligence” means an engineered or machine-based system that varies in its level of autonomy and that can, for explicit or implicit objectives, infer from the input it receives how to generate outputs that can influence physical or virtual environments.

**P02** (b) In an action against a defendant who developed, modified, or used artificial intelligence that is alleged to have caused a harm to the plaintiff, it shall not be a defense, and the defendant may not assert, that the artificial intelligence autonomously caused the harm to the plaintiff.

**P03** (c) This section does not limit or preclude a defendant from presenting either of the following:

**P04** (1) Any other affirmative defense, including evidence relevant to causation or foreseeability.

**P05** (2) Other evidence relevant to the comparative fault of any other person or entity.
-/

/-!
## Choices made where the text is open

- Where the AI-autonomy bar does not apply (not AI, defendant not a developer/modifier/user, no harm alleged), the function returns true, meaning only that this section does not bar the defence. Whether the defence is otherwise allowed is for other law.
- What it means for AI to have "autonomously caused" harm, versus other causation evidence (P04), is left to a court. A defence that mixes both is not modelled.
- "Developed, modified, or used" is read as any one of the three being enough (one header field).
- This section's date: in force from 2026-01-01; whether it applies to actions based on earlier harms is not stated and not modelled.
-/

namespace CaliforniaLaw.CIV.S1714_46

/-- A defense or evidence the defendant wants to present (P02, P04, P05). -/
inductive Defense where
  /-- That the artificial intelligence autonomously caused the harm (P02). -/
  | autonomousCausation
  /-- Any other affirmative defense, including evidence relevant to causation or
  foreseeability (P04). -/
  | otherAffirmativeOrCausation
  /-- Other evidence relevant to the comparative fault of any other person or entity (P05). -/
  | comparativeFault
  deriving DecidableEq, Repr

/-- An action alleging harm from artificial intelligence. -/
structure Case where
  /-- The system is an engineered or machine-based system, of varying autonomy, that can,
  for explicit or implicit objectives, infer from input how to generate outputs that can
  influence physical or virtual environments (P01). -/
  isArtificialIntelligence : Bool := true
  /-- The defendant developed, modified, or used the system (P02). -/
  defendantDevelopedModifiedOrUsed : Bool := true
  /-- The system is alleged to have caused harm to the plaintiff (P02). -/
  harmAlleged : Bool := true
  /-- The defense or evidence the defendant seeks to present (P02, P04, P05). -/
  defense : Defense := Defense.autonomousCausation
  deriving DecidableEq, Repr

/-- True when the defendant may present the given defense or evidence. The autonomous-
causation defense is barred when the AI, defendant and alleged-harm conditions all hold;
the other listed defenses and evidence are never limited by this section. Does NOT cover
whether any defense succeeds, or defenses outside the three kinds listed. -/
-- (a) "'Artificial intelligence' means an engineered or machine-based system ..."
-- (b) "In an action against a defendant who developed, modified, or used artificial
-- intelligence that is alleged to have caused a harm to the plaintiff, it shall not be a
-- defense, and the defendant may not assert, that the artificial intelligence autonomously
-- caused the harm to the plaintiff."
-- (c) "This section does not limit or preclude a defendant from presenting either of the
-- following: (1) Any other affirmative defense, including evidence relevant to causation or
-- foreseeability. (2) Other evidence relevant to the comparative fault of any other person or entity."
def mayPresent (c : Case) : Bool :=
  match c.defense with
  | Defense.autonomousCausation =>
      !(c.isArtificialIntelligence && c.defendantDevelopedModifiedOrUsed && c.harmAlleged)
  | Defense.otherAffirmativeOrCausation => true
  | Defense.comparativeFault => true

#guard mayPresent {} = false
#guard mayPresent { isArtificialIntelligence := false } = true
#guard mayPresent { defendantDevelopedModifiedOrUsed := false } = true
#guard mayPresent { harmAlleged := false } = true
#guard mayPresent { defense := Defense.otherAffirmativeOrCausation } = true
#guard mayPresent { defense := Defense.comparativeFault } = true
#guard mayPresent { defense := Defense.otherAffirmativeOrCausation, isArtificialIntelligence := false, harmAlleged := false } = true
#guard mayPresent { defense := Defense.comparativeFault, defendantDevelopedModifiedOrUsed := false } = true
#guard mayPresent { isArtificialIntelligence := true, defendantDevelopedModifiedOrUsed := true, harmAlleged := true, defense := Defense.autonomousCausation } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- autonomous causation, all conditions: barred (P02): not a defense
#guard (mayPresent {} == false)

-- autonomous causation, all explicit (P01 P02): barred
#guard (mayPresent {isArtificialIntelligence := true, defendantDevelopedModifiedOrUsed := true, harmAlleged := true, defense := Defense.autonomousCausation} == false)

-- not AI (P01 P02): bar only for AI
#guard (mayPresent {isArtificialIntelligence := false} == true)

-- defendant did not develop/modify/use (P02): bar needs such defendant
#guard (mayPresent {defendantDevelopedModifiedOrUsed := false} == true)

-- no harm alleged (P02): bar needs alleged harm by AI
#guard (mayPresent {harmAlleged := false} == true)

-- none of the conditions (P02): no bar
#guard (mayPresent {isArtificialIntelligence := false, defendantDevelopedModifiedOrUsed := false, harmAlleged := false} == true)

-- other affirmative defense (P03 P04): (c)(1)
#guard (mayPresent {defense := Defense.otherAffirmativeOrCausation} == true)

-- comparative fault evidence (P03 P05): (c)(2)
#guard (mayPresent {defense := Defense.comparativeFault} == true)

-- causation evidence, not AI (P04): never limited
#guard (mayPresent {isArtificialIntelligence := false, defense := Defense.otherAffirmativeOrCausation} == true)

-- comparative fault, no harm alleged (P05): never limited
#guard (mayPresent {harmAlleged := false, defense := Defense.comparativeFault} == true)

-- autonomous, AI false and defendant false (P02): conditions fail
#guard (mayPresent {isArtificialIntelligence := false, defendantDevelopedModifiedOrUsed := false} == true)

-- comparative fault, all conditions explicit (P05): not limited
#guard (mayPresent {isArtificialIntelligence := true, defendantDevelopedModifiedOrUsed := true, harmAlleged := true, defense := Defense.comparativeFault} == true)

end CaliforniaLaw.CIV.S1714_46
