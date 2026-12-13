/-!
# Vehicle Code § 21109.5

Status: **passed**

## The law

Stats. 1982, Ch. 1255, Sec. 5. In force from between 1982-01-01 and 1984-01-01 (exact day not in files).

**P01** (a) No restriction or prohibition shall be effective pursuant to subdivision (b) of Section 21109 or Section 34020.5 except upon notice and hearing in the manner prescribed in this section.

**P02** (b) Notice of hearing shall be published pursuant to Section 6064 of the Government Code.

**P03** The notice shall advise all interested parties that they may submit written or oral objections to the proposed action and shall designate a time and place for presentation of the objections.

**P04** The time for submission of objections shall not expire, and the hearings shall not be held, less than 60 days after the first publication of notice.

**P05** The hearing shall be conducted by the Department of Transportation and interested parties shall be accorded an adequate opportunity to be heard with respect to their objections.
-/

/-!
## Choices made where the text is open

- "Less than 60 days after the first publication": I read exactly 60 days as allowed; the section does not say how days are counted.
- "The time for submission of objections shall not expire, and the hearings shall not be held, less than 60 days" is applied to both the objection deadline and the hearing date.
- Whether the hearing "adequate opportunity to be heard" was met is a court judgment; it is one boolean input (P05).
- If the restriction is not under Section 21109(b) or 34020.5, this section sets no condition, so `isEffective` returns true; the header does not say what to return in that case.
- Whether publication complied with Government Code 6064 is one boolean from the header; that statute is not in this section.
- A restriction not under Section 21109(b) or 34020.5 (underCoveredSection = false): this section imposes no requirement, but whether `isEffective` should then return true or false is not settled by the words.
-/

/-!
## Points a checker marked as unclear or missing

- The code allows exactly 60 days ('not ... less than 60 days'), which matches the text.
-/

namespace CaliforniaLaw.VEH.S21109_5

/-- Facts about a proposed restriction or prohibition and its notice and hearing. -/
structure Case where
  /-- The restriction is pursuant to subdivision (b) of Section 21109 or Section 34020.5 (P01). -/
  underCoveredSection : Bool := true
  /-- Notice of hearing was published pursuant to Government Code 6064 (P02). -/
  noticePublished : Bool := false
  /-- The notice advises interested parties they may submit written or oral objections (P03). -/
  noticeAdvisesObjections : Bool := false
  /-- The notice designates a time and place for presenting objections (P03). -/
  noticeDesignatesTimePlace : Bool := false
  /-- Days from first publication of notice to the expiry of the objection period (P04). -/
  daysToObjectionDeadline : Nat := 0
  /-- Days from first publication of notice to the hearing (P04). -/
  daysToHearing : Nat := 0
  /-- A hearing was actually held (P05). -/
  hearingHeld : Bool := false
  /-- The hearing was conducted by the Department of Transportation (P05). -/
  conductedByDepartment : Bool := false
  /-- Interested parties were given an adequate opportunity to be heard on their objections (P05). One yes/no question left to the court. -/
  adequateOpportunity : Bool := false
  deriving DecidableEq, Repr

/-- Whether the restriction or prohibition can be effective, considering only the notice and hearing requirements of this section (all of P02-P05 satisfied). Does NOT cover the substantive requirements of Section 21109 or 34020.5. -/
/- P01: "No restriction or prohibition shall be effective pursuant to subdivision (b) of Section 21109 or Section 34020.5 except upon notice and hearing in the manner prescribed in this section."
   P02: "Notice of hearing shall be published pursuant to Section 6064 of the Government Code."
   P03: notice "shall advise all interested parties that they may submit written or oral objections ... and shall designate a time and place".
   P04: "The time for submission of objections shall not expire, and the hearings shall not be held, less than 60 days after the first publication of notice." (60 days exactly is allowed.)
   P05: "The hearing shall be conducted by the Department of Transportation and interested parties shall be accorded an adequate opportunity to be heard".
   If the restriction is not under a covered section, this section sets no condition, so true. -/
def isEffective (c : Case) : Bool :=
  if c.underCoveredSection then
    c.noticePublished && c.noticeAdvisesObjections && c.noticeDesignatesTimePlace
      && c.daysToObjectionDeadline >= 60 && c.daysToHearing >= 60
      && c.hearingHeld && c.conductedByDepartment && c.adequateOpportunity
  else true

#guard isEffective { noticePublished := true, noticeAdvisesObjections := true, noticeDesignatesTimePlace := true, daysToObjectionDeadline := 60, daysToHearing := 60, hearingHeld := true, conductedByDepartment := true, adequateOpportunity := true } == true
#guard isEffective { noticePublished := true, noticeAdvisesObjections := true, noticeDesignatesTimePlace := true, daysToObjectionDeadline := 59, daysToHearing := 60, hearingHeld := true, conductedByDepartment := true, adequateOpportunity := true } == false
#guard isEffective { noticePublished := true, noticeAdvisesObjections := true, noticeDesignatesTimePlace := true, daysToObjectionDeadline := 60, daysToHearing := 59, hearingHeld := true, conductedByDepartment := true, adequateOpportunity := true } == false
#guard isEffective { noticePublished := true, noticeAdvisesObjections := true, noticeDesignatesTimePlace := true, daysToObjectionDeadline := 61, daysToHearing := 90, hearingHeld := true, conductedByDepartment := true, adequateOpportunity := true } == true
#guard isEffective { noticePublished := false, noticeAdvisesObjections := true, noticeDesignatesTimePlace := true, daysToObjectionDeadline := 60, daysToHearing := 60, hearingHeld := true, conductedByDepartment := true, adequateOpportunity := true } == false
#guard isEffective { noticePublished := true, noticeAdvisesObjections := false, noticeDesignatesTimePlace := true, daysToObjectionDeadline := 60, daysToHearing := 60, hearingHeld := true, conductedByDepartment := true, adequateOpportunity := true } == false
#guard isEffective { noticePublished := true, noticeAdvisesObjections := true, noticeDesignatesTimePlace := false, daysToObjectionDeadline := 60, daysToHearing := 60, hearingHeld := true, conductedByDepartment := true, adequateOpportunity := true } == false
#guard isEffective { noticePublished := true, noticeAdvisesObjections := true, noticeDesignatesTimePlace := true, daysToObjectionDeadline := 60, daysToHearing := 60, hearingHeld := false, conductedByDepartment := true, adequateOpportunity := true } == false
#guard isEffective { noticePublished := true, noticeAdvisesObjections := true, noticeDesignatesTimePlace := true, daysToObjectionDeadline := 60, daysToHearing := 60, hearingHeld := true, conductedByDepartment := false, adequateOpportunity := true } == false
#guard isEffective { noticePublished := true, noticeAdvisesObjections := true, noticeDesignatesTimePlace := true, daysToObjectionDeadline := 60, daysToHearing := 60, hearingHeld := true, conductedByDepartment := true, adequateOpportunity := false } == false
#guard isEffective {} == false
#guard isEffective { underCoveredSection := false } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all met at 60 days (P02 P03 P04 P05): not less than 60 days
#guard (isEffective {noticePublished := true, noticeAdvisesObjections := true, noticeDesignatesTimePlace := true, daysToObjectionDeadline := 60, daysToHearing := 60, hearingHeld := true, conductedByDepartment := true, adequateOpportunity := true} == true)

-- all met at 61 days (P04): over 60
#guard (isEffective {noticePublished := true, noticeAdvisesObjections := true, noticeDesignatesTimePlace := true, daysToObjectionDeadline := 61, daysToHearing := 61, hearingHeld := true, conductedByDepartment := true, adequateOpportunity := true} == true)

-- hearing at 59 days (P04): hearing less than 60 days
#guard (isEffective {noticePublished := true, noticeAdvisesObjections := true, noticeDesignatesTimePlace := true, daysToObjectionDeadline := 60, daysToHearing := 59, hearingHeld := true, conductedByDepartment := true, adequateOpportunity := true} == false)

-- objections close at 59 days (P04): objection time expires too early
#guard (isEffective {noticePublished := true, noticeAdvisesObjections := true, noticeDesignatesTimePlace := true, daysToObjectionDeadline := 59, daysToHearing := 60, hearingHeld := true, conductedByDepartment := true, adequateOpportunity := true} == false)

-- both at 59 (P04): both too early
#guard (isEffective {noticePublished := true, noticeAdvisesObjections := true, noticeDesignatesTimePlace := true, daysToObjectionDeadline := 59, daysToHearing := 59, hearingHeld := true, conductedByDepartment := true, adequateOpportunity := true} == false)

-- not published (P02): publication required
#guard (isEffective {noticePublished := false, noticeAdvisesObjections := true, noticeDesignatesTimePlace := true, daysToObjectionDeadline := 60, daysToHearing := 60, hearingHeld := true, conductedByDepartment := true, adequateOpportunity := true} == false)

-- no objection advice (P03): notice must advise
#guard (isEffective {noticePublished := true, noticeAdvisesObjections := false, noticeDesignatesTimePlace := true, daysToObjectionDeadline := 60, daysToHearing := 60, hearingHeld := true, conductedByDepartment := true, adequateOpportunity := true} == false)

-- no time and place (P03): must designate time and place
#guard (isEffective {noticePublished := true, noticeAdvisesObjections := true, noticeDesignatesTimePlace := false, daysToObjectionDeadline := 60, daysToHearing := 60, hearingHeld := true, conductedByDepartment := true, adequateOpportunity := true} == false)

-- no hearing (P01 P05): hearing required
#guard (isEffective {noticePublished := true, noticeAdvisesObjections := true, noticeDesignatesTimePlace := true, daysToObjectionDeadline := 60, daysToHearing := 60, hearingHeld := false, conductedByDepartment := true, adequateOpportunity := true} == false)

-- not by Department (P05): Department of Transportation conducts
#guard (isEffective {noticePublished := true, noticeAdvisesObjections := true, noticeDesignatesTimePlace := true, daysToObjectionDeadline := 60, daysToHearing := 60, hearingHeld := true, conductedByDepartment := false, adequateOpportunity := true} == false)

-- no adequate opportunity (P05): adequate opportunity required
#guard (isEffective {noticePublished := true, noticeAdvisesObjections := true, noticeDesignatesTimePlace := true, daysToObjectionDeadline := 90, daysToHearing := 90, hearingHeld := true, conductedByDepartment := true, adequateOpportunity := false} == false)

-- nothing done (P01): no notice or hearing
#guard (isEffective {} == false)

-- late hearing and no publication (P02 P04): two failures
#guard (isEffective {noticePublished := false, noticeAdvisesObjections := true, noticeDesignatesTimePlace := true, daysToObjectionDeadline := 59, daysToHearing := 59, hearingHeld := true, conductedByDepartment := true, adequateOpportunity := true} == false)

end CaliforniaLaw.VEH.S21109_5
