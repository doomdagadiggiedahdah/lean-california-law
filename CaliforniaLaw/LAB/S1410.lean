/-!
# Labor Code § 1410

Status: **passed**

## The law

Stats. 2023, Ch. 131, Sec. 136 (AB 1754, 2023-24 session). In force from 2024-01-01.

**P01** (a) A call center employer shall not order a relocation of its call center, or one or more of its facilities or operating units within a call center, unless notice of the relocation is provided in accordance with Section 1401.

**P02** If a call center employer is required to provide notice under subdivision (a) of Section 1401 and this section, the call center employer may provide a single notice.

**P03** However, a notice of the relocation of a call center shall include “This notice is for the relocation of a call center” at the top of the notice.

**P04** (b) The Employment Development Department shall compile and publish semiannually, on its internet website, a list of call center employers operating a call center that provided notice pursuant to subdivision (a).

**P05** This list shall include
elements required by the federal Worker Adjustment and Retraining Notification Act (29 U.S.C.

**P06** Sec. 2101 et seq.).
(c) The Employment Development Department and local workforce development boards shall provide workforce services to call center employers and their call center employees who are laid off as a result of the relocation of a call center, as defined in Section 1409.
-/

/-!
## Choices made where the text is open

- P03: must the header appear on every notice of a call center relocation, or only on a single combined notice? Modelled as only when a single combined notice is used.
- Separate (not combined) notice given under 1401 but without the header statement: P03 says "a notice of the relocation of a call center shall include" the header, which may apply to every relocation notice, or only to the single combined notice ("However" follows P02).
-/

/-!
## Points a checker marked as unclear or missing

- P03 says 'a notice of the relocation of a call center shall include' the header. On its own words that could reach every relocation notice. Because it opens with 'However' right after P02, it can also be read as limited to the single combined notice. The code requires the header only for a combined notice (separate notice under 1401 without header -> allowed). That is a fair reading. It is also unclear whether a missing header makes the order itself prohibited under P01, or is only a separate breach of the content rule.
-/

namespace CaliforniaLaw.LAB.S1410

/-- Facts about an ordered call center relocation. -/
structure Case where
  /-- P01: the person ordering the relocation is a call center employer. -/
  isCallCenterEmployer : Bool := true
  /-- P01: the relocation is of the call center or one or more of its facilities or operating units. -/
  isRelocation : Bool := true
  /-- P01: notice of the relocation was provided in accordance with Section 1401 (decided under that section; one yes/no). -/
  noticeGivenPer1401 : Bool := false
  /-- P02: a single notice is used for both Section 1401(a) and this section. -/
  singleCombinedNotice : Bool := false
  /-- P03: the notice has "This notice is for the relocation of a call center" at the top. -/
  noticeHasHeaderStatement : Bool := false
  deriving DecidableEq, Repr

/-- Whether the employer may order the relocation under subdivision (a): notice per Section 1401 was given, and if one combined
notice is used it carries the required header. True when it is not a covered relocation by a call center employer.
Does NOT cover the EDD duties in (b) and (c). -/
-- P01: "A call center employer shall not order a relocation of its call center, or one or more of its
-- facilities or operating units within a call center, unless notice of the relocation is provided in accordance with Section 1401."
-- P02: "the call center employer may provide a single notice."
-- P03: "However, a notice of the relocation of a call center shall include 'This notice is for the relocation of a call center' at the top of the notice."
-- Plain reading: the header is required only when a single combined notice is used (as the header doc says).
def relocationOrderAllowed (c : Case) : Bool :=
  if c.isCallCenterEmployer && c.isRelocation then
    c.noticeGivenPer1401 && (!c.singleCombinedNotice || c.noticeHasHeaderStatement)
  else true

#guard relocationOrderAllowed {} == false
#guard relocationOrderAllowed { noticeGivenPer1401 := true } == true
#guard relocationOrderAllowed { noticeGivenPer1401 := true, singleCombinedNotice := true } == false
#guard relocationOrderAllowed { noticeGivenPer1401 := true, singleCombinedNotice := true, noticeHasHeaderStatement := true } == true
#guard relocationOrderAllowed { singleCombinedNotice := true, noticeHasHeaderStatement := true } == false
#guard relocationOrderAllowed { isCallCenterEmployer := false } == true
#guard relocationOrderAllowed { isRelocation := false } == true
#guard relocationOrderAllowed { noticeHasHeaderStatement := true, noticeGivenPer1401 := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no notice (P01): notice per 1401 required
#guard (relocationOrderAllowed {} == false)

-- no notice, header present (P01 P03): notice per 1401 still required
#guard (relocationOrderAllowed {noticeHasHeaderStatement := true} == false)

-- separate notice with header (P01 P03): notice given with header
#guard (relocationOrderAllowed {noticeGivenPer1401 := true, noticeHasHeaderStatement := true} == true)

-- combined notice with header (P02 P03): single notice allowed with header
#guard (relocationOrderAllowed {noticeGivenPer1401 := true, singleCombinedNotice := true, noticeHasHeaderStatement := true} == true)

-- combined notice without header (P02 P03): header required at top
#guard (relocationOrderAllowed {noticeGivenPer1401 := true, singleCombinedNotice := true} == false)

-- not call center employer (P01): applies only to call center employers
#guard (relocationOrderAllowed {isCallCenterEmployer := false} == true)

-- not a relocation (P01): applies only to relocations
#guard (relocationOrderAllowed {isRelocation := false} == true)

-- not relocation, no notice (P01): not covered
#guard (relocationOrderAllowed {isRelocation := false, noticeHasHeaderStatement := false} == true)

-- neither employer nor relocation (P01): not covered
#guard (relocationOrderAllowed {isCallCenterEmployer := false, isRelocation := false} == true)

-- combined with header but no 1401 notice (P01 P02 P03): notice per 1401 not given
#guard (relocationOrderAllowed {singleCombinedNotice := true, noticeHasHeaderStatement := true} == false)

-- combined, no header, no notice (P01 P03): no valid notice
#guard (relocationOrderAllowed {singleCombinedNotice := true} == false)

-- not employer, combined without header (P01 P03): not covered
#guard (relocationOrderAllowed {isCallCenterEmployer := false, noticeGivenPer1401 := true, singleCombinedNotice := true} == true)

end CaliforniaLaw.LAB.S1410
