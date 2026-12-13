/-!
# Business and Professions Code § 17523

Status: **passed**

## The law

Stats. 1957, Ch. 766. In force from between 1957-01-01 and 1959-01-01 (exact day not in files).

**P01** Any blind workman, who is a citizen or resident of this State, or any institution, public or private, corporation, partnership, and association engaged within this State in the manufacture, sale, or distribution of articles or merchandise, made, manufactured, or fabricated by blind workmen is authorized to imprint or stamp upon such articles or merchandise or affix thereto, labels containing the words “made by a blind workman,” or “made by the blind,” or “blind-made,” if not less than 75 percent of the total hours of direct labor of producing said products have been performed by a blind workman.

**P02** Such labels, shall also have the place of manufacture on them and, if desired,
the name of the particular workman who made, manufactured, or fabricated the article.
-/

/-!
## Choices made where the text is open

- If total direct labor hours are 0, is the 75 percent test met? I require total hours greater than 0, so the answer is no.
- The text does not say that the blind workman's hours must not exceed the total hours. I did not add such a check.
- The label may include the workman's name "if desired". I treat the name as optional and not modelled.
- Does the place-of-manufacture requirement in P02 limit the authorization in P01, or is it a separate duty? I treat it as a condition of being authorized, as the header describes.
- Products with zero total direct labor hours (0 of 0): whether "not less than 75 percent" is met.
-/

/-!
## Points a checker marked as unclear or missing

- with zero total direct labor hours the code denies authorization (requires total > 0). The words don't address the zero case.
- P02 place-of-manufacture is treated as a condition of authorization; fair reading of 'such labels shall also have'.
-/

namespace CaliforniaLaw.BPC.S17523

/-- Words on the proposed label. -/
inductive LabelWords where
  /-- "made by a blind workman" (P01). -/
  | madeByABlindWorkman
  /-- "made by the blind" (P01). -/
  | madeByTheBlind
  /-- "blind-made" (P01). -/
  | blindMade
  /-- Any other wording. -/
  | other
  deriving DecidableEq, Repr

/-- A person or entity wanting to label goods as blind-made. -/
structure Case where
  /-- A blind workman who is a citizen or resident of this State (P01). -/
  isBlindWorkmanCitizenOrResident : Bool := false
  /-- An institution, corporation, partnership or association engaged within this State in making,
  selling or distributing the goods (P01). -/
  isEntityEngagedInState : Bool := false
  /-- Words on the label or imprint (P01). -/
  labelWords : LabelWords := .other
  /-- Total hours of direct labor of producing the products (P01). -/
  totalDirectLaborHours : Nat := 0
  /-- Hours of that direct labor performed by a blind workman (P01). -/
  blindDirectLaborHours : Nat := 0
  /-- The label shows the place of manufacture (P02). -/
  labelShowsPlaceOfManufacture : Bool := false
  deriving DecidableEq, Repr

/-- Accepted wording. -/
def acceptedWords (w : LabelWords) : Bool :=
  match w with
  | LabelWords.other => false
  | _ => true

/-- Whether the person is authorized to imprint, stamp or affix the label: eligible person, accepted
wording, at least 75 percent of direct labor hours by a blind workman (P01), and the label
shows the place of manufacture (P02). Does not cover penalties under other sections. -/
-- P01: "Any blind workman, who is a citizen or resident of this State, or any institution, ...
-- engaged within this State in the manufacture, sale, or distribution of articles ... is authorized
-- to imprint or stamp ... labels containing the words 'made by a blind workman,' or 'made by the
-- blind,' or 'blind-made,' if not less than 75 percent of the total hours of direct labor ...
-- have been performed by a blind workman."
-- P02: "Such labels, shall also have the place of manufacture on them"
-- Reading: with zero total hours there is no labor to measure, so I require total hours > 0
-- (listed in the open points above). 75 percent: blind*100 >= 75*total.
def mayUseLabel (c : Case) : Bool :=
  (c.isBlindWorkmanCitizenOrResident || c.isEntityEngagedInState)
  && acceptedWords c.labelWords
  && decide (0 < c.totalDirectLaborHours)
  && decide (75 * c.totalDirectLaborHours ≤ 100 * c.blindDirectLaborHours)
  && c.labelShowsPlaceOfManufacture

def okCase : Case :=
  { isBlindWorkmanCitizenOrResident := true, labelWords := LabelWords.blindMade,
    totalDirectLaborHours := 100, blindDirectLaborHours := 75,
    labelShowsPlaceOfManufacture := true }

#guard mayUseLabel okCase = true
#guard mayUseLabel { okCase with blindDirectLaborHours := 74 } = false
#guard mayUseLabel { okCase with blindDirectLaborHours := 76 } = true
#guard mayUseLabel { okCase with blindDirectLaborHours := 100 } = true
#guard mayUseLabel { okCase with labelWords := LabelWords.other } = false
#guard mayUseLabel { okCase with labelWords := LabelWords.madeByTheBlind } = true
#guard mayUseLabel { okCase with labelShowsPlaceOfManufacture := false } = false
#guard mayUseLabel { okCase with isBlindWorkmanCitizenOrResident := false } = false
#guard mayUseLabel { okCase with isBlindWorkmanCitizenOrResident := false, isEntityEngagedInState := true } = true
#guard mayUseLabel { okCase with totalDirectLaborHours := 0, blindDirectLaborHours := 0 } = false
#guard mayUseLabel { okCase with totalDirectLaborHours := 4, blindDirectLaborHours := 3 } = true
#guard mayUseLabel { okCase with totalDirectLaborHours := 3, blindDirectLaborHours := 2 } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- blind workman, 75 of 100, place shown (P01 P02): not less than 75 percent
#guard (mayUseLabel {isBlindWorkmanCitizenOrResident := true, labelWords := LabelWords.madeByTheBlind, totalDirectLaborHours := 100, blindDirectLaborHours := 75, labelShowsPlaceOfManufacture := true} == true)

-- 74 of 100 (P01): less than 75 percent
#guard (mayUseLabel {isBlindWorkmanCitizenOrResident := true, labelWords := LabelWords.madeByTheBlind, totalDirectLaborHours := 100, blindDirectLaborHours := 74, labelShowsPlaceOfManufacture := true} == false)

-- 76 of 100 (P01): over 75 percent
#guard (mayUseLabel {isBlindWorkmanCitizenOrResident := true, labelWords := LabelWords.madeByTheBlind, totalDirectLaborHours := 100, blindDirectLaborHours := 76, labelShowsPlaceOfManufacture := true} == true)

-- 3 of 4 (P01): exactly 75 percent
#guard (mayUseLabel {isBlindWorkmanCitizenOrResident := true, labelWords := LabelWords.madeByTheBlind, totalDirectLaborHours := 4, blindDirectLaborHours := 3, labelShowsPlaceOfManufacture := true} == true)

-- 2 of 3 (P01): 66.7 percent
#guard (mayUseLabel {isBlindWorkmanCitizenOrResident := true, labelWords := LabelWords.madeByTheBlind, totalDirectLaborHours := 3, blindDirectLaborHours := 2, labelShowsPlaceOfManufacture := true} == false)

-- 149 of 200 (P01): 74.5 percent
#guard (mayUseLabel {isBlindWorkmanCitizenOrResident := true, labelWords := LabelWords.madeByTheBlind, totalDirectLaborHours := 200, blindDirectLaborHours := 149, labelShowsPlaceOfManufacture := true} == false)

-- 150 of 200 (P01): exactly 75 percent
#guard (mayUseLabel {isBlindWorkmanCitizenOrResident := true, labelWords := LabelWords.madeByTheBlind, totalDirectLaborHours := 200, blindDirectLaborHours := 150, labelShowsPlaceOfManufacture := true} == true)

-- 100 of 100 (P01): all blind labor
#guard (mayUseLabel {isBlindWorkmanCitizenOrResident := true, labelWords := LabelWords.madeByTheBlind, totalDirectLaborHours := 100, blindDirectLaborHours := 100, labelShowsPlaceOfManufacture := true} == true)

-- wording 'made by a blind workman' (P01): listed wording
#guard (mayUseLabel {isBlindWorkmanCitizenOrResident := true, labelWords := LabelWords.madeByABlindWorkman, totalDirectLaborHours := 100, blindDirectLaborHours := 75, labelShowsPlaceOfManufacture := true} == true)

-- wording 'blind-made' (P01): listed wording
#guard (mayUseLabel {isBlindWorkmanCitizenOrResident := true, labelWords := LabelWords.blindMade, totalDirectLaborHours := 100, blindDirectLaborHours := 75, labelShowsPlaceOfManufacture := true} == true)

-- other wording (P01): only the three listed wordings are authorized
#guard (mayUseLabel {isBlindWorkmanCitizenOrResident := true, labelWords := LabelWords.other, totalDirectLaborHours := 100, blindDirectLaborHours := 75, labelShowsPlaceOfManufacture := true} == false)

-- no place of manufacture (P02): labels shall also have the place of manufacture
#guard (mayUseLabel {isBlindWorkmanCitizenOrResident := true, labelWords := LabelWords.madeByTheBlind, totalDirectLaborHours := 100, blindDirectLaborHours := 75, labelShowsPlaceOfManufacture := false} == false)

-- entity engaged in state (P01 P02): institutions and entities are authorized
#guard (mayUseLabel {isEntityEngagedInState := true, labelWords := LabelWords.blindMade, totalDirectLaborHours := 100, blindDirectLaborHours := 80, labelShowsPlaceOfManufacture := true} == true)

-- neither eligible person (P01): not an authorized person
#guard (mayUseLabel {labelWords := LabelWords.madeByTheBlind, totalDirectLaborHours := 100, blindDirectLaborHours := 100, labelShowsPlaceOfManufacture := true} == false)

-- entity, 74 of 100 (P01): less than 75 percent
#guard (mayUseLabel {isEntityEngagedInState := true, labelWords := LabelWords.blindMade, totalDirectLaborHours := 100, blindDirectLaborHours := 74, labelShowsPlaceOfManufacture := true} == false)

end CaliforniaLaw.BPC.S17523
