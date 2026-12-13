/-!
# Civil Code § 1788.32

Status: **passed**

## The law

Stats. 1977, Ch. 907. In force from between 1977-01-01 and 1979-01-01 (exact day not in files).

**P01** The remedies provided herein are intended to be cumulative and are in addition to any other procedures, rights, or remedies under any other provision of law.

**P02** The enactment of this title shall not supersede existing administrative regulations of the Director of Consumer Affairs except to the extent that those regulations are inconsistent with the provisions of this title.
-/

/-!
## Choices made where the text is open

- P02: "except to the extent" inconsistent means a regulation may be only partly superseded. The Bool treats any inconsistency as the regulation not surviving; a person must decide how partial supersession is handled.
- Something that is not an existing regulation of the Director of Consumer Affairs (`isExistingDirectorRegulation := false`): P02 does not address it.
- A regulation inconsistent only in part: P02 supersedes "to the extent" inconsistent, so a single true/false for the whole regulation is not forced.
-/

/-!
## Points a checker marked as unclear or missing

- P02 supersedes a regulation only 'to the extent' it is inconsistent, so supersession can be partial. The Bool treats any inconsistency as the whole regulation not surviving.
- P02 says nothing about regulations that were not 'existing'. The code returns true (survives) for them, which is harmless.
-/

namespace CaliforniaLaw.CIV.S1788_32

/-- Facts about an administrative regulation of the Director of Consumer Affairs existing when this title was enacted. -/
structure Case where
  /-- True if it is an existing administrative regulation of the Director of Consumer Affairs (P02). -/
  isExistingDirectorRegulation : Bool := true
  /-- True if the regulation is inconsistent with the provisions of this title (P02). -/
  inconsistentWithTitle : Bool := false
  deriving DecidableEq, Repr

/-- Whether the existing regulation remains in force, i.e. is not superseded by enactment of this title (P02). Does NOT cover the cumulative nature of remedies (P01), which always holds. -/
/- "The enactment of this title shall not supersede existing administrative regulations of the
Director of Consumer Affairs except to the extent that those regulations are inconsistent with the
provisions of this title." Regulations are superseded only when existing and inconsistent. Supersession
is "to the extent" inconsistent (partial); this Bool treats any inconsistency as not surviving. -/
def regulationSurvives (c : Case) : Bool :=
  !(c.isExistingDirectorRegulation && c.inconsistentWithTitle)

#guard regulationSurvives {} = true
#guard regulationSurvives { inconsistentWithTitle := true } = false
#guard regulationSurvives { inconsistentWithTitle := false } = true
#guard regulationSurvives { isExistingDirectorRegulation := false, inconsistentWithTitle := true } = true
#guard regulationSurvives { isExistingDirectorRegulation := false } = true
#guard regulationSurvives { isExistingDirectorRegulation := true, inconsistentWithTitle := true } = false
#guard regulationSurvives { isExistingDirectorRegulation := true, inconsistentWithTitle := false } = true
#guard regulationSurvives { isExistingDirectorRegulation := false, inconsistentWithTitle := false } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- existing consistent regulation (P02): not superseded
#guard (regulationSurvives {isExistingDirectorRegulation := true, inconsistentWithTitle := false} == true)

-- existing inconsistent regulation (P02): superseded to the extent inconsistent
#guard (regulationSurvives {isExistingDirectorRegulation := true, inconsistentWithTitle := true} == false)

-- default (existing, consistent) (P02): defaults: existing and consistent
#guard (regulationSurvives {} == true)

-- inconsistent only flag (P02): existing by default, inconsistent
#guard (regulationSurvives {inconsistentWithTitle := true} == false)

-- consistent (decide) (P02): not superseded
#guard (decide (regulationSurvives {isExistingDirectorRegulation := true, inconsistentWithTitle := false} = true))

-- inconsistent (negation) (P02): superseded
#guard (!regulationSurvives {isExistingDirectorRegulation := true, inconsistentWithTitle := true})

-- inconsistency decides result (P02): only inconsistent ones are superseded
#guard (regulationSurvives {inconsistentWithTitle := false} != regulationSurvives {inconsistentWithTitle := true})

-- inconsistent (decide) (P02): superseded
#guard (decide (regulationSurvives {isExistingDirectorRegulation := true, inconsistentWithTitle := true} = false))

-- consistent and remedies cumulative (P01 P02): title adds to other law; consistent regulation stands
#guard (regulationSurvives {isExistingDirectorRegulation := true} == true)

-- consistent (and form) (P02): consistent survives, inconsistent does not
#guard ((regulationSurvives {inconsistentWithTitle := false} && !regulationSurvives {inconsistentWithTitle := true}) == true)

-- consistent (negation) (P02): not superseded
#guard (!(!regulationSurvives {isExistingDirectorRegulation := true, inconsistentWithTitle := false}))

-- inconsistent existing explicit (P02): superseded
#guard ((regulationSurvives {inconsistentWithTitle := true, isExistingDirectorRegulation := true} || false) == false)

end CaliforniaLaw.CIV.S1788_32
