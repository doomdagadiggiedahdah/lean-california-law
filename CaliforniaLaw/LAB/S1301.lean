/-!
# Labor Code § 1301

Status: **passed**

## The law

Stats. 2017, Ch. 561, Sec. 151 (AB 1516, 2017-18 session). In force from 2018-01-01.

**P01** (a) The provisions of this chapter concerning the employment of minors, and the civil penalties for violations of those provisions, are fully applicable to every person who owns or controls the real property upon which a minor is employed, whether or not that person is the minor’s employer, if the minor’s employment is for the benefit of the person, and the person has knowingly permitted the violation or continuation of violations.

**P02** (b) The posting of a notice pursuant to Section 49140 of the Education Code does not exempt any person from this chapter.
-/

/-!
## Choices made where the text is open

- Does "knowingly permitted" require actual knowledge, or can constructive knowledge suffice? The header gives a single flag.
- I read the section as applying even when the person is the employer as well as owner or controller (the "whether or not" clause); a person who is only the employer and does not own or control the property is outside this section.
- A minor's employer who does not own or control the property: the chapter may apply to them in their own right, which this section neither grants nor denies.
-/

namespace CaliforniaLaw.LAB.S1301

/-- A person who might be liable under the minor-employment chapter. -/
structure Case where
  /-- The person owns or controls the real property on which the minor is employed (P01). -/
  ownsOrControlsProperty : Bool := false
  /-- The person is the minor's employer (P01); this does not change the answer. -/
  isEmployer : Bool := false
  /-- A minor is employed on that property (P01). -/
  minorEmployedOnProperty : Bool := false
  /-- The minor's employment is for the benefit of the person (P01). -/
  employmentBenefitsPerson : Bool := false
  /-- The person knowingly permitted the violation or its continuation (P01). -/
  knowinglyPermitted : Bool := false
  /-- A notice was posted under Education Code Section 49140 (P02). -/
  noticePostedUnderEdCode49140 : Bool := false
  deriving DecidableEq, Repr

/-- Whether the chapter's minor-employment provisions and civil penalties apply to this person as owner or controller of the property. Does NOT cover whether a violation actually occurred. -/
-- P01: "fully applicable to every person who owns or controls the real property upon which a minor is employed, whether or not that person is the minor's employer, if the minor's employment is for the benefit of the person, and the person has knowingly permitted the violation or continuation of violations."
-- P02: "The posting of a notice pursuant to Section 49140 of the Education Code does not exempt any person from this chapter."
-- All four conditions are required; employer status and the posted notice make no difference.
def chapterAppliesToPerson (c : Case) : Bool :=
  c.ownsOrControlsProperty && c.minorEmployedOnProperty && c.employmentBenefitsPerson && c.knowinglyPermitted

#guard chapterAppliesToPerson { ownsOrControlsProperty := true, minorEmployedOnProperty := true, employmentBenefitsPerson := true, knowinglyPermitted := true }
#guard chapterAppliesToPerson { ownsOrControlsProperty := true, minorEmployedOnProperty := true, employmentBenefitsPerson := true, knowinglyPermitted := true, isEmployer := true }
#guard chapterAppliesToPerson { ownsOrControlsProperty := true, minorEmployedOnProperty := true, employmentBenefitsPerson := true, knowinglyPermitted := true, noticePostedUnderEdCode49140 := true }
#guard !chapterAppliesToPerson { minorEmployedOnProperty := true, employmentBenefitsPerson := true, knowinglyPermitted := true }
#guard !chapterAppliesToPerson { ownsOrControlsProperty := true, employmentBenefitsPerson := true, knowinglyPermitted := true }
#guard !chapterAppliesToPerson { ownsOrControlsProperty := true, minorEmployedOnProperty := true, knowinglyPermitted := true }
#guard !chapterAppliesToPerson { ownsOrControlsProperty := true, minorEmployedOnProperty := true, employmentBenefitsPerson := true }
#guard !chapterAppliesToPerson { isEmployer := true, minorEmployedOnProperty := true, employmentBenefitsPerson := true, knowinglyPermitted := true }
#guard !chapterAppliesToPerson {}

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions (P01): owner, benefit, knowingly permitted
#guard (chapterAppliesToPerson {ownsOrControlsProperty := true, minorEmployedOnProperty := true, employmentBenefitsPerson := true, knowinglyPermitted := true} == true)

-- all conditions, also employer (P01): whether or not employer
#guard (chapterAppliesToPerson {ownsOrControlsProperty := true, isEmployer := true, minorEmployedOnProperty := true, employmentBenefitsPerson := true, knowinglyPermitted := true} == true)

-- all conditions, notice posted (P01 P02): posting does not exempt
#guard (chapterAppliesToPerson {ownsOrControlsProperty := true, minorEmployedOnProperty := true, employmentBenefitsPerson := true, knowinglyPermitted := true, noticePostedUnderEdCode49140 := true} == true)

-- employer, notice posted (P01 P02): both irrelevant
#guard (chapterAppliesToPerson {ownsOrControlsProperty := true, isEmployer := true, minorEmployedOnProperty := true, employmentBenefitsPerson := true, knowinglyPermitted := true, noticePostedUnderEdCode49140 := true} == true)

-- does not own or control (P01): must own or control the property
#guard (chapterAppliesToPerson {ownsOrControlsProperty := false, minorEmployedOnProperty := true, employmentBenefitsPerson := true, knowinglyPermitted := true} == false)

-- no minor employed there (P01): property upon which a minor is employed
#guard (chapterAppliesToPerson {ownsOrControlsProperty := true, minorEmployedOnProperty := false, employmentBenefitsPerson := true, knowinglyPermitted := true} == false)

-- no benefit (P01): employment must be for person's benefit
#guard (chapterAppliesToPerson {ownsOrControlsProperty := true, minorEmployedOnProperty := true, employmentBenefitsPerson := false, knowinglyPermitted := true} == false)

-- not knowingly (P01): must knowingly permit
#guard (chapterAppliesToPerson {ownsOrControlsProperty := true, minorEmployedOnProperty := true, employmentBenefitsPerson := true, knowinglyPermitted := false} == false)

-- nothing (P01): no conditions
#guard (chapterAppliesToPerson {} == false)

-- notice posted, not knowingly (P01 P02): knowledge still required
#guard (chapterAppliesToPerson {ownsOrControlsProperty := true, minorEmployedOnProperty := true, employmentBenefitsPerson := true, knowinglyPermitted := false, noticePostedUnderEdCode49140 := true} == false)

-- employer, not knowingly (P01): being employer does not replace knowledge
#guard (chapterAppliesToPerson {ownsOrControlsProperty := true, isEmployer := true, minorEmployedOnProperty := true, employmentBenefitsPerson := true, knowinglyPermitted := false} == false)

-- notice posted, no benefit (P01 P02): benefit still required
#guard (chapterAppliesToPerson {ownsOrControlsProperty := true, minorEmployedOnProperty := true, employmentBenefitsPerson := false, knowinglyPermitted := true, noticePostedUnderEdCode49140 := true} == false)

end CaliforniaLaw.LAB.S1301
