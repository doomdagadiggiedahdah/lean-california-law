/-!
# Business and Professions Code § 17521

Status: **passed**

## The law

Stats. 1957, Ch. 766. In force from between 1957-01-01 and 1959-01-01 (exact day not in files).

**P01** As used in this article:
(a) “Blind” means a person having central visual acuity not to exceed 20-200 in the better eye, with corrected lenses, or visual acuity greater than 20-200, but with a limitation in the field of vision such that the widest diameter of the visual field subtends an angle not greater than 20 degrees.

**P02** (b) “Direct labor” means all work required for the preparation, processing, assembling, and packing, but not including supervision, administration, inspection, and shipping.
-/

/-!
## Choices made where the text is open

- "Not to exceed 20-200" is read as 20/200 or worse (denominator 200 or more), so exactly 20/200 counts as blind; "not greater than 20 degrees" includes exactly 20.
- The second limb ("visual acuity greater than 20-200, but with ... field") is read as an alternative: any acuity with a field of 20 degrees or less is blind. Because acuity 20/200 or worse already qualifies, the result is acuity-denominator at least 200 OR field at most 20.
- In "direct labor", "all work required for" is read as simply the listed work kinds; whether work must be "required" is left to a court and not modelled.
- Work of kind "other" (not listed): P02 says "all work required for preparation, processing, assembling, and packing"; whether some unlisted work counts depends on whether it is required for those steps, so it is left out.
-/

/-!
## Points a checker marked as unclear or missing

- the second prong ('acuity greater than 20-200, but' field <= 20 degrees) is coded as a plain OR without the acuity condition. This is logically equivalent, because the first prong already covers acuity of 20/200 or worse.
- work in no listed category ('other') is excluded from direct labor; that is a fair reading of 'all work required for the preparation, processing, assembling, and packing'.
- field of vision and acuity denominator are whole numbers, so a non-integer value (e.g. 20.5 degrees) must be rounded, which could flip the answer at the 20-degree boundary.
-/

namespace CaliforniaLaw.BPC.S17521

/-- Kind of work step (P02). -/
inductive WorkKind where
  /-- Preparation (direct labor). -/
  | preparation
  /-- Processing (direct labor). -/
  | processing
  /-- Assembling (direct labor). -/
  | assembling
  /-- Packing (direct labor). -/
  | packing
  /-- Supervision (excluded). -/
  | supervision
  /-- Administration (excluded). -/
  | administration
  /-- Inspection (excluded). -/
  | inspection
  /-- Shipping (excluded). -/
  | shipping
  /-- Any other work. -/
  | other
  deriving DecidableEq, Repr

/-- One block of work. -/
structure Work where
  /-- The kind of work (P02). -/
  kind : WorkKind := WorkKind.other
  /-- Minutes spent (P02). -/
  minutes : Nat := 0
  deriving DecidableEq, Repr

/-- Facts for the definitions of "blind" and "direct labor". -/
structure Case where
  /-- Better eye's central visual acuity with corrected lenses, as the denominator d of 20/d; 200 means 20/200, larger is worse (P01). -/
  betterEyeAcuityDenominator : Nat := 20
  /-- Widest diameter of the visual field, in degrees of angle (P01). -/
  widestFieldDegrees : Nat := 180
  /-- Work performed (P02). -/
  work : List Work := []
  deriving DecidableEq, Repr

/-- 1 if the person is "blind" (acuity 20/200 or worse in the better eye with correction, or better acuity but widest field diameter at most 20 degrees), else 0. -/
-- "'Blind' means a person having central visual acuity not to exceed 20-200 in the better eye, with
-- corrected lenses, or visual acuity greater than 20-200, but with a limitation in the field of
-- vision such that the widest diameter of the visual field subtends an angle not greater than 20
-- degrees." Acuity "not to exceed 20/200" = denominator at least 200 (exactly 20/200 counts).
-- Field "not greater than 20" = at most 20 degrees (exactly 20 counts).
def isBlind (c : Case) : Nat :=
  if Nat.ble 200 c.betterEyeAcuityDenominator || Nat.ble c.widestFieldDegrees 20 then 1 else 0

/-- Helper: the four kinds of work that are "direct labor". -/
def isDirectLabor (k : WorkKind) : Bool :=
  match k with
  | WorkKind.preparation => true
  | WorkKind.processing => true
  | WorkKind.assembling => true
  | WorkKind.packing => true
  | _ => false

/-- Total minutes of "direct labor": preparation, processing, assembling and packing, excluding supervision, administration, inspection, shipping and other work. -/
-- "'Direct labor' means all work required for the preparation, processing, assembling, and packing,
-- but not including supervision, administration, inspection, and shipping."
def directLaborMinutes (c : Case) : Nat :=
  c.work.foldl (fun acc w => if isDirectLabor w.kind then acc + w.minutes else acc) 0

#guard isBlind { betterEyeAcuityDenominator := 200 } = 1
#guard isBlind { betterEyeAcuityDenominator := 199 } = 0
#guard isBlind { betterEyeAcuityDenominator := 400 } = 1
#guard isBlind { betterEyeAcuityDenominator := 199, widestFieldDegrees := 20 } = 1
#guard isBlind { betterEyeAcuityDenominator := 199, widestFieldDegrees := 21 } = 0
#guard isBlind { betterEyeAcuityDenominator := 20, widestFieldDegrees := 0 } = 1
#guard directLaborMinutes {} = 0
#guard directLaborMinutes { work := [{ kind := WorkKind.packing, minutes := 30 }, { kind := WorkKind.assembling, minutes := 15 }] } = 45
#guard directLaborMinutes { work := [{ kind := WorkKind.supervision, minutes := 30 }, { kind := WorkKind.shipping, minutes := 15 }, { kind := WorkKind.inspection, minutes := 5 }, { kind := WorkKind.administration, minutes := 5 }, { kind := WorkKind.other, minutes := 9 }] } = 0
#guard directLaborMinutes { work := [{ kind := WorkKind.preparation, minutes := 10 }, { kind := WorkKind.inspection, minutes := 20 }, { kind := WorkKind.processing, minutes := 5 }] } = 15

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- acuity exactly 20/200 (P01): not to exceed 20/200 includes 20/200
#guard (isBlind {betterEyeAcuityDenominator := 200} == 1)

-- acuity 20/199 (P01): better than 20/200 with full field
#guard (isBlind {betterEyeAcuityDenominator := 199} == 0)

-- acuity 20/201 (P01): worse than 20/200
#guard (isBlind {betterEyeAcuityDenominator := 201} == 1)

-- normal vision default (P01): 20/20, 180 degree field
#guard (isBlind {} == 0)

-- good acuity, field exactly 20 (P01): field not greater than 20 degrees
#guard (isBlind {betterEyeAcuityDenominator := 100, widestFieldDegrees := 20} == 1)

-- good acuity, field 21 (P01): field greater than 20 degrees
#guard (isBlind {betterEyeAcuityDenominator := 100, widestFieldDegrees := 21} == 0)

-- good acuity, field 19 (P01): field limited below 20 degrees
#guard (isBlind {betterEyeAcuityDenominator := 20, widestFieldDegrees := 19} == 1)

-- acuity 20/199, field 20 (P01): acuity greater than 20/200 with field limit
#guard (isBlind {betterEyeAcuityDenominator := 199, widestFieldDegrees := 20} == 1)

-- both conditions (P01): either test suffices; result is 1
#guard (isBlind {betterEyeAcuityDenominator := 400, widestFieldDegrees := 10} == 1)

-- poor acuity, wide field (P01): acuity test alone suffices
#guard (isBlind {betterEyeAcuityDenominator := 200, widestFieldDegrees := 180} == 1)

-- no work (P02): nothing performed
#guard (directLaborMinutes {} == 0)

-- all four direct kinds (P02): 10+20+30+40 = 100
#guard (directLaborMinutes {work := [{kind := WorkKind.preparation, minutes := 10}, {kind := WorkKind.processing, minutes := 20}, {kind := WorkKind.assembling, minutes := 30}, {kind := WorkKind.packing, minutes := 40}]} == 100)

-- only excluded kinds (P02): supervision, administration, inspection and shipping are excluded
#guard (directLaborMinutes {work := [{kind := WorkKind.supervision, minutes := 10}, {kind := WorkKind.administration, minutes := 20}, {kind := WorkKind.inspection, minutes := 30}, {kind := WorkKind.shipping, minutes := 40}]} == 0)

-- mixed work (P02): 45 + 15 = 60
#guard (directLaborMinutes {work := [{kind := WorkKind.packing, minutes := 45}, {kind := WorkKind.shipping, minutes := 60}, {kind := WorkKind.assembling, minutes := 15}, {kind := WorkKind.inspection, minutes := 5}]} == 60)

-- repeated same kind (P02): 7 + 8
#guard (directLaborMinutes {work := [{kind := WorkKind.processing, minutes := 7}, {kind := WorkKind.processing, minutes := 8}]} == 15)

-- single shipping block (P02): shipping excluded
#guard (directLaborMinutes {work := [{kind := WorkKind.shipping, minutes := 120}]} == 0)

-- single preparation block (P02): preparation is direct labor
#guard (directLaborMinutes {work := [{kind := WorkKind.preparation, minutes := 1}]} == 1)

end CaliforniaLaw.BPC.S17521
