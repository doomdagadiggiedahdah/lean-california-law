/-!
# Business and Professions Code § 17533.10

Status: **passed**

## The law

Stats. 1998, Ch. 599, Sec. 13 (SB 597, 1997-98 session). In force from 1999-01-01.

**P01** It shall be unlawful for any person, firm, corporation, or association, in any newspaper, magazine, circular, form letter, or open publication, published, distributed, or circulated in this state, including over the Internet, or on any billboard, card, label, or other advertising medium, or by means of any other advertising device, to advertise the sale of anabolic steroids, as defined in subdivision (f) of Section 11056 of the Health and Safety Code, unless there is conspicuously displayed or stated in connection with the name and description of any of those
anabolic steroids, a direct and unequivocal statement that will clearly indicate that the possession by, or sale to, an ultimate consumer of anabolic steroids is a crime punishable by a substantial fine and imprisonment, unless upon the prescription of a physician, dentist, podiatrist, or veterinarian, licensed to practice in this state, pursuant to Sections 11377, 11378, and 11379 of the Health and Safety Code.
-/

/-!
## Choices made where the text is open

- "Conspicuously", "direct and unequivocal", "clearly indicate" and "substantial fine" are left to a court; they are inputs (yes/no facts) in the Case.
- The final "unless upon the prescription of a physician ... pursuant to Sections 11377, 11378, and 11379" could attach to the warning's content (as the header reads it) or to the whole advertising ban (prescription sales exempt). It is read as part of the warning's content, and no separate prescription exemption is modelled.
- A steroid ad without the warning that is not published in this state (e.g. a billboard or label elsewhere): "in this state" grammatically qualifies the publication list, and it is unclear whether it also limits billboards, cards, labels and other devices.
-/

/-!
## Points a checker marked as unclear or missing

- 'published, distributed, or circulated in this state' is applied to every medium, billboards and labels included. That is a fair reading.
- The prescription caveat is folded into warningClearlyStatesCrime as part of the warning's required content, which matches the reading that it is not an exception to the ban.
-/

namespace CaliforniaLaw.BPC.S17533_10

/-- Facts about one advertisement (BPC 17533.10). -/
structure Case where
  /-- The ad advertises the sale of anabolic steroids as defined in H&S 11056(f) (P01). -/
  advertisesAnabolicSteroids : Bool := false
  /-- The ad is published, distributed or circulated in California, in any medium including the Internet, billboard, card, label or other device (P01). -/
  inThisState : Bool := false
  /-- A statement is displayed or stated conspicuously in connection with the name and description of the steroids (P01). -/
  warningConspicuous : Bool := false
  /-- The statement is direct and unequivocal and clearly indicates that possession by, or sale to, an ultimate consumer is a crime punishable by a substantial fine and imprisonment, unless on prescription of a licensed physician, dentist, podiatrist or veterinarian (P01). -/
  warningClearlyStatesCrime : Bool := false
  deriving DecidableEq, Repr

/-- True if the advertisement is unlawful under this section (P01). Does NOT cover penalties or other laws. -/
-- "It shall be unlawful ... to advertise the sale of anabolic steroids ... unless there is conspicuously displayed
-- or stated in connection with the name and description of any of those anabolic steroids, a direct and unequivocal
-- statement that will clearly indicate that the possession by, or sale to, an ultimate consumer ... is a crime ..."
-- The "unless" attaches to the advertising: lawful only if the warning is both conspicuous and clear.
def isUnlawful (c : Case) : Bool :=
  c.advertisesAnabolicSteroids && c.inThisState && !(c.warningConspicuous && c.warningClearlyStatesCrime)

#guard isUnlawful { advertisesAnabolicSteroids := true, inThisState := true } == true
#guard isUnlawful { advertisesAnabolicSteroids := true, inThisState := true, warningConspicuous := true, warningClearlyStatesCrime := true } == false
#guard isUnlawful { advertisesAnabolicSteroids := true, inThisState := true, warningConspicuous := true } == true
#guard isUnlawful { advertisesAnabolicSteroids := true, inThisState := true, warningClearlyStatesCrime := true } == true
#guard isUnlawful { advertisesAnabolicSteroids := false, inThisState := true } == false
#guard isUnlawful { advertisesAnabolicSteroids := true, inThisState := false } == false
#guard isUnlawful {} == false
#guard isUnlawful { advertisesAnabolicSteroids := true, inThisState := true, warningConspicuous := false, warningClearlyStatesCrime := false } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nothing set (P01): no steroid ad at all
#guard (isUnlawful {} == false)

-- steroid ad in state, no warning (P01): advertises steroids without the required statement
#guard (isUnlawful {advertisesAnabolicSteroids := true, inThisState := true} == true)

-- conspicuous but not clear statement (P01): statement must also clearly indicate the crime
#guard (isUnlawful {advertisesAnabolicSteroids := true, inThisState := true, warningConspicuous := true} == true)

-- clear statement but not conspicuous (P01): statement must be conspicuously displayed
#guard (isUnlawful {advertisesAnabolicSteroids := true, inThisState := true, warningClearlyStatesCrime := true} == true)

-- full compliant warning (P01): unless clause satisfied
#guard (isUnlawful {advertisesAnabolicSteroids := true, inThisState := true, warningConspicuous := true, warningClearlyStatesCrime := true} == false)

-- in-state ad not for steroids (P01): only steroid ads are covered
#guard (isUnlawful {inThisState := true} == false)

-- non-steroid ad with warning (P01): not a steroid ad
#guard (isUnlawful {inThisState := true, warningConspicuous := true, warningClearlyStatesCrime := true} == false)

-- non-steroid ad conspicuous only (P01): not a steroid ad
#guard (isUnlawful {inThisState := true, warningConspicuous := true} == false)

-- non-steroid ad clear only (P01): not a steroid ad
#guard (isUnlawful {inThisState := true, warningClearlyStatesCrime := true} == false)

-- steroid ad with full warning, out of state (P01): warning present, lawful either way
#guard (isUnlawful {advertisesAnabolicSteroids := true, warningConspicuous := true, warningClearlyStatesCrime := true} == false)

-- out-of-state non-steroid (P01): not a steroid ad
#guard (isUnlawful {warningConspicuous := true} == false)

-- in-state steroid ad with clear statement only, again with different order (P01): both conditions needed
#guard (isUnlawful {warningClearlyStatesCrime := true, inThisState := true, advertisesAnabolicSteroids := true, warningConspicuous := false} == true)

end CaliforniaLaw.BPC.S17533_10
