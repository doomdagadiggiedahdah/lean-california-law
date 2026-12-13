/-!
# Labor Code § 1102.8

Status: **passed**

## The law

Stats. 2024, Ch. 105, Sec. 2 (AB 2299, 2023-24 session). In force from 2025-01-01.

**P01** (a) An employer shall prominently display in lettering larger than size 14 point type a list of employees’ rights and responsibilities under the whistleblower laws, including the telephone number of the whistleblower hotline described in Section 1102.7.

**P02** (b) An employer shall be deemed in compliance with the posting requirement set forth in subdivision (a) if the employer posts the model list described in Section 98.11.

**P03** (c) A state agency required to post a notice pursuant to Section 8548.2 of the Government Code or subdivision (b) of Section 6128 of the Penal Code shall be deemed in compliance with the posting requirement set forth in subdivision (a) if the notice posted pursuant to Section 8548.2 of the Government Code or subdivision (b) of Section 6128 of the Penal Code also contains the whistleblower hotline number described in Section 1102.7.
-/

/-!
## Choices made where the text is open

- "larger than size 14 point type" is read as strictly more than 14 points.
- Whether the model list in Section 98.11 must itself be prominently displayed or meet the size rule is not stated; the rule treats posting it as full compliance.
- The text of Sections 98.11 and 1102.7 is not in the file, so what makes a list the "model list" is taken as a given fact.
-/

/-!
## Points a checker marked as unclear or missing

- P03 refers to the notice 'posted'. The code assumes an agency under the duty posted it; requiredNoticeHasHotlineNumber implies that the notice was posted.
-/

namespace CaliforniaLaw.LAB.S1102_8

/-- Facts about a whistleblower-rights posting (LAB 1102.8). -/
structure Case where
  /-- The poster is a state agency required to post a notice under Gov. Code 8548.2 or Penal Code 6128(b) (P03). -/
  isStateAgencyWithRequiredNotice : Bool := false
  /-- The list of employees' rights and responsibilities under whistleblower laws is prominently displayed (P01). -/
  prominentlyDisplayed : Bool := false
  /-- Lettering size in points of the displayed list (P01); must be larger than 14. -/
  letteringPoints : Nat := 0
  /-- The displayed list includes employees' rights and responsibilities under the whistleblower laws (P01). -/
  listsRightsAndResponsibilities : Bool := false
  /-- The displayed list includes the whistleblower hotline telephone number from Section 1102.7 (P01). -/
  includesHotlineNumber : Bool := false
  /-- The employer posts the model list described in Section 98.11 (P02). -/
  postsModelList98_11 : Bool := false
  /-- The notice posted under Gov. Code 8548.2 or Penal Code 6128(b) also contains the hotline number (P03). -/
  requiredNoticeHasHotlineNumber : Bool := false
  deriving DecidableEq, Repr

/-- True if the poster is in compliance with the posting requirement of subdivision (a): by meeting (a) directly, by posting the model list (b), or, for a state agency, by a required notice also containing the hotline number (c). Does NOT cover penalties. -/
-- (a) "An employer shall prominently display in lettering larger than size 14 point type a list of
-- employees' rights and responsibilities under the whistleblower laws, including the telephone number
-- of the whistleblower hotline"
-- (b) "deemed in compliance ... if the employer posts the model list described in Section 98.11."
-- (c) "A state agency required to post a notice ... shall be deemed in compliance ... if the notice
-- posted ... also contains the whistleblower hotline number"
-- "larger than 14" is read as strictly greater than 14 points.
def postingCompliant (c : Case) : Bool :=
  let direct := c.prominentlyDisplayed && decide (c.letteringPoints > 14) &&
    c.listsRightsAndResponsibilities && c.includesHotlineNumber
  let viaModel := c.postsModelList98_11
  let viaAgency := c.isStateAgencyWithRequiredNotice && c.requiredNoticeHasHotlineNumber
  direct || viaModel || viaAgency

#guard postingCompliant {} = false
#guard postingCompliant { prominentlyDisplayed := true, letteringPoints := 15, listsRightsAndResponsibilities := true, includesHotlineNumber := true } = true
#guard postingCompliant { prominentlyDisplayed := true, letteringPoints := 14, listsRightsAndResponsibilities := true, includesHotlineNumber := true } = false
#guard postingCompliant { prominentlyDisplayed := true, letteringPoints := 13, listsRightsAndResponsibilities := true, includesHotlineNumber := true } = false
#guard postingCompliant { prominentlyDisplayed := true, letteringPoints := 20, listsRightsAndResponsibilities := true, includesHotlineNumber := false } = false
#guard postingCompliant { prominentlyDisplayed := false, letteringPoints := 20, listsRightsAndResponsibilities := true, includesHotlineNumber := true } = false
#guard postingCompliant { postsModelList98_11 := true } = true
#guard postingCompliant { isStateAgencyWithRequiredNotice := true, requiredNoticeHasHotlineNumber := true } = true
#guard postingCompliant { isStateAgencyWithRequiredNotice := true } = false
#guard postingCompliant { requiredNoticeHasHotlineNumber := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- direct 15 point (P01): larger than 14 point, all contents
#guard (postingCompliant {prominentlyDisplayed := true, letteringPoints := 15, listsRightsAndResponsibilities := true, includesHotlineNumber := true} == true)

-- direct exactly 14 point (P01): must be larger than 14
#guard (postingCompliant {prominentlyDisplayed := true, letteringPoints := 14, listsRightsAndResponsibilities := true, includesHotlineNumber := true} == false)

-- direct 13 point (P01): too small
#guard (postingCompliant {prominentlyDisplayed := true, letteringPoints := 13, listsRightsAndResponsibilities := true, includesHotlineNumber := true} == false)

-- direct 24 point (P01): larger than 14
#guard (postingCompliant {prominentlyDisplayed := true, letteringPoints := 24, listsRightsAndResponsibilities := true, includesHotlineNumber := true} == true)

-- not prominent (P01): must be prominently displayed
#guard (postingCompliant {prominentlyDisplayed := false, letteringPoints := 15, listsRightsAndResponsibilities := true, includesHotlineNumber := true} == false)

-- no hotline (P01): must include hotline number
#guard (postingCompliant {prominentlyDisplayed := true, letteringPoints := 15, listsRightsAndResponsibilities := true, includesHotlineNumber := false} == false)

-- no rights list (P01): must list rights and responsibilities
#guard (postingCompliant {prominentlyDisplayed := true, letteringPoints := 15, listsRightsAndResponsibilities := false, includesHotlineNumber := true} == false)

-- model list alone (P02): deemed in compliance
#guard (postingCompliant {postsModelList98_11 := true} == true)

-- model list with 14 point direct (P01 P02): model list suffices
#guard (postingCompliant {postsModelList98_11 := true, prominentlyDisplayed := true, letteringPoints := 14, listsRightsAndResponsibilities := true, includesHotlineNumber := true} == true)

-- state agency notice with hotline (P03): deemed in compliance
#guard (postingCompliant {isStateAgencyWithRequiredNotice := true, requiredNoticeHasHotlineNumber := true} == true)

-- state agency notice without hotline (P03): notice must also contain hotline number
#guard (postingCompliant {isStateAgencyWithRequiredNotice := true, requiredNoticeHasHotlineNumber := false} == false)

-- non-agency notice with hotline (P03): (c) only for such state agencies
#guard (postingCompliant {isStateAgencyWithRequiredNotice := false, requiredNoticeHasHotlineNumber := true} == false)

-- state agency meets (a) directly (P01): (a) met
#guard (postingCompliant {isStateAgencyWithRequiredNotice := true, prominentlyDisplayed := true, letteringPoints := 16, listsRightsAndResponsibilities := true, includesHotlineNumber := true} == true)

-- nothing (P01): nothing posted
#guard (postingCompliant {} == false)

end CaliforniaLaw.LAB.S1102_8
