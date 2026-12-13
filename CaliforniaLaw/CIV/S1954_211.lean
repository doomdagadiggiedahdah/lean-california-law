/-!
# Civil Code § 1954.211

Status: **passed**

## The law

Stats. 2016, Ch. 623, Sec. 2 (SB 7, 2015-16 session). In force from 2018-01-01.

**P01** The landlord may enter a dwelling unit as follows:

**P02** (a) For the purpose of installing, repairing, or replacing a submeter, or for the purpose of investigating or rectifying a condition causing constant or abnormally high water usage, as required by subdivision (a) of Section 1954.210, if the requirements of Section 1954 are met.

**P03** (b) To read a submeter,
if the requirements of this chapter and Section 1954 are met.

**P04** Notwithstanding paragraph (3) of subdivision (d) of Section 1954, notice shall be given only in writing.
-/

/-!
## Choices made where the text is open

- The sentence "notice shall be given only in writing" follows subdivision (b). I applied it to submeter reading only, not to installation or investigation entries under (a). Should it apply to (a) as well?
- Section 1954 requirements are taken as met by the section1954Met fact excluding the form of notice; for (a) I did not require the chapter requirements, only Section 1954.
- Whether the written-notice-only rule (P04) applies to entries under (a) (submeter work, investigating high usage) or only to reading a submeter under (b); entries under (a) with non-written notice are left out.
-/

/-!
## Points a checker marked as unclear or missing

- P04 ('notice shall be given only in writing') comes right after (b). It could cover only entries to read a submeter (the code's choice) or all entries under the section, including (a). The text supports either reading.
-/

namespace CaliforniaLaw.CIV.S1954_211

/-- The purpose of a landlord's entry into a dwelling unit. -/
inductive Purpose where
  /-- Installing, repairing, or replacing a submeter (P02). -/
  | submeterWork
  /-- Investigating or rectifying a condition causing constant or abnormally high water usage as required by Section 1954.210(a) (P02). -/
  | investigateHighUsage
  /-- Reading a submeter (P03). -/
  | readSubmeter
  /-- Any other purpose (not covered by this section). -/
  | other
  deriving DecidableEq, Repr

/-- Facts about one proposed landlord entry. -/
structure Case where
  /-- Purpose of the entry (P02, P03). -/
  purpose : Purpose := Purpose.other
  /-- Whether the requirements of Section 1954 are met, other than the form of notice (P02, P03). -/
  section1954Met : Bool := false
  /-- Whether the requirements of this chapter are met (P03). -/
  chapterRequirementsMet : Bool := false
  /-- Whether notice was given in writing (P04). -/
  noticeInWriting : Bool := false
  deriving DecidableEq, Repr

/-- Whether this section lets the landlord enter the unit for the stated purpose. Does NOT cover entry under Section 1954 for other purposes or emergencies. -/
/- "The landlord may enter a dwelling unit as follows:
   (a) For the purpose of installing, repairing, or replacing a submeter, or for the purpose of investigating or
   rectifying a condition causing constant or abnormally high water usage, as required by subdivision (a) of Section
   1954.210, if the requirements of Section 1954 are met.
   (b) To read a submeter, if the requirements of this chapter and Section 1954 are met.
   Notwithstanding paragraph (3) of subdivision (d) of Section 1954, notice shall be given only in writing."
   Reading chosen: the writing-only sentence follows (b), so it is applied to reading entries only (see the open points above). -/
def mayEnter (c : Case) : Bool :=
  match c.purpose with
  | Purpose.submeterWork => c.section1954Met
  | Purpose.investigateHighUsage => c.section1954Met
  | Purpose.readSubmeter => c.section1954Met && c.chapterRequirementsMet && c.noticeInWriting
  | Purpose.other => false

/- Tests -/
#guard mayEnter { purpose := Purpose.submeterWork, section1954Met := true }
#guard !mayEnter { purpose := Purpose.submeterWork, section1954Met := false }
#guard mayEnter { purpose := Purpose.investigateHighUsage, section1954Met := true }
#guard !mayEnter { purpose := Purpose.investigateHighUsage }
#guard mayEnter { purpose := Purpose.readSubmeter, section1954Met := true, chapterRequirementsMet := true, noticeInWriting := true }
#guard !mayEnter { purpose := Purpose.readSubmeter, section1954Met := true, chapterRequirementsMet := true, noticeInWriting := false }
#guard !mayEnter { purpose := Purpose.readSubmeter, section1954Met := true, chapterRequirementsMet := false, noticeInWriting := true }
#guard !mayEnter { purpose := Purpose.readSubmeter, section1954Met := false, chapterRequirementsMet := true, noticeInWriting := true }
#guard !mayEnter { purpose := Purpose.other, section1954Met := true, chapterRequirementsMet := true, noticeInWriting := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- submeter work, 1954 met, written, chapter not met (P02): (a) only needs Section 1954
#guard (mayEnter {purpose := Purpose.submeterWork, section1954Met := true, noticeInWriting := true, chapterRequirementsMet := false} == true)

-- submeter work, 1954 not met (P02): 1954 required
#guard (mayEnter {purpose := Purpose.submeterWork, section1954Met := false, noticeInWriting := true, chapterRequirementsMet := true} == false)

-- investigate high usage, 1954 met, written (P02): (a)
#guard (mayEnter {purpose := Purpose.investigateHighUsage, section1954Met := true, noticeInWriting := true} == true)

-- investigate high usage, 1954 not met (P02): 1954 required
#guard (mayEnter {purpose := Purpose.investigateHighUsage, section1954Met := false, noticeInWriting := true, chapterRequirementsMet := true} == false)

-- read submeter, all met (P03 P04): (b)
#guard (mayEnter {purpose := Purpose.readSubmeter, section1954Met := true, chapterRequirementsMet := true, noticeInWriting := true} == true)

-- read submeter, chapter not met (P03): chapter required
#guard (mayEnter {purpose := Purpose.readSubmeter, section1954Met := true, chapterRequirementsMet := false, noticeInWriting := true} == false)

-- read submeter, 1954 not met (P03): 1954 required
#guard (mayEnter {purpose := Purpose.readSubmeter, section1954Met := false, chapterRequirementsMet := true, noticeInWriting := true} == false)

-- read submeter, oral notice (P03 P04): notice only in writing
#guard (mayEnter {purpose := Purpose.readSubmeter, section1954Met := true, chapterRequirementsMet := true, noticeInWriting := false} == false)

-- other purpose, all met (P01): not a listed purpose
#guard (mayEnter {purpose := Purpose.other, section1954Met := true, chapterRequirementsMet := true, noticeInWriting := true} == false)

-- other purpose, default (P01): not a listed purpose
#guard (mayEnter {} == false)

-- read submeter, nothing met (P03): requirements unmet
#guard (mayEnter {purpose := Purpose.readSubmeter} == false)

-- submeter work, all met (P02): (a)
#guard (mayEnter {purpose := Purpose.submeterWork, section1954Met := true, chapterRequirementsMet := true, noticeInWriting := true} == true)

-- investigate, all met (P02): (a)
#guard (mayEnter {purpose := Purpose.investigateHighUsage, section1954Met := true, chapterRequirementsMet := true, noticeInWriting := true} == true)

end CaliforniaLaw.CIV.S1954_211
