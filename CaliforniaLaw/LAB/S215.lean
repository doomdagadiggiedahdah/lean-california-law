/-!
# Labor Code § 215

Status: **passed**

## The law

Stats. 2008, Ch. 169, Sec. 6 (SB 940, 2007-08 session). In force from 2009-01-01.

**P01** Any person, or the agent, manager, superintendent or officer thereof, who violates any provision of Section 201.3, 204, 204b, 205, 207, 208, 209, or 212 is guilty of a misdemeanor.

**P02** Any failure to keep posted any notice required by Section 207 is prima facie evidence of a violation of these sections.
-/

/-!
## Choices made where the text is open

- Is an unposted notice only evidence a court may weigh (as I modelled), or does it make the person guilty? I modelled it as evidence only.
- Whether failing to keep the Section 207 notice posted is itself a violation of Section 207 (and so a misdemeanor), rather than only prima facie evidence; the tests treat it only as evidence, following the header's field split.
-/

/-!
## Points a checker marked as unclear or missing

- P02 makes an unposted notice prima facie evidence of a violation, and that evidence could support a misdemeanor finding unless it is rebutted. The code gives primaFacieEvidenceOnly and leaves the finding of a violation to the violatedListedSection input. That is a fair way to model it.
-/

namespace CaliforniaLaw.LAB.S215

/-- A person charged under Labor Code 215. -/
structure Case where
  /-- The person, or an agent, manager, superintendent or officer of the person, violated a provision of Section 201.3, 204, 204b, 205, 207, 208, 209, or 212 (P01). -/
  violatedListedSection : Bool := false
  /-- Section 207 requires a notice to be kept posted for this employer (P02). -/
  notice207Required : Bool := false
  /-- The required Section 207 notice was not kept posted (P02). -/
  notice207NotPosted : Bool := false
  deriving DecidableEq, Repr

/-- Result of the question. -/
inductive Liability where
  /-- Guilty of a misdemeanor (P01). -/
  | misdemeanor
  /-- No violation shown, but the unposted notice is prima facie evidence of a violation (P02). -/
  | primaFacieEvidenceOnly
  /-- No misdemeanor and no prima facie evidence. -/
  | none
  deriving DecidableEq, Repr

/-- Whether the person is guilty of a misdemeanor because of a violation, or only faces prima facie evidence from an unposted Section 207 notice. Does NOT cover penalties or what counts as a violation of the listed sections. -/
-- "Any person, or the agent, manager, superintendent or officer thereof, who violates any provision of Section
-- 201.3, 204, ... or 212 is guilty of a misdemeanor." "Any failure to keep posted any notice required by Section 207
-- is prima facie evidence of a violation of these sections."
-- Reading: a violation gives a misdemeanor; otherwise a required-but-unposted notice gives evidence only.
def liability (c : Case) : Liability :=
  if c.violatedListedSection then Liability.misdemeanor
  else if c.notice207Required && c.notice207NotPosted then Liability.primaFacieEvidenceOnly
  else Liability.none

#guard liability { violatedListedSection := true } = Liability.misdemeanor
#guard liability { violatedListedSection := true, notice207Required := true, notice207NotPosted := true } = Liability.misdemeanor
#guard liability { notice207Required := true, notice207NotPosted := true } = Liability.primaFacieEvidenceOnly
#guard liability { notice207Required := true, notice207NotPosted := false } = Liability.none
#guard liability { notice207Required := false, notice207NotPosted := true } = Liability.none
#guard liability {} = Liability.none
#guard liability { violatedListedSection := true, notice207Required := true } = Liability.misdemeanor
#guard liability { notice207NotPosted := false } = Liability.none

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- violation only (P01): violating a listed section is a misdemeanor
#guard (liability {violatedListedSection := true} == Liability.misdemeanor)

-- nothing (P01 P02): no violation and no unposted notice
#guard (liability {} == Liability.none)

-- required notice not posted, no violation (P02): failure to keep posted a required notice is prima facie evidence
#guard (liability {notice207Required := true, notice207NotPosted := true} == Liability.primaFacieEvidenceOnly)

-- required notice posted (P02): notice kept posted, no violation
#guard (liability {notice207Required := true} == Liability.none)

-- unposted notice not required (P02): P02 only covers notices required by Section 207
#guard (liability {notice207NotPosted := true} == Liability.none)

-- violation and unposted required notice (P01 P02): an actual violation is a misdemeanor
#guard (liability {violatedListedSection := true, notice207Required := true, notice207NotPosted := true} == Liability.misdemeanor)

-- violation, required notice posted (P01): violation is a misdemeanor regardless of notice
#guard (liability {violatedListedSection := true, notice207Required := true} == Liability.misdemeanor)

-- violation, unposted unrequired notice (P01): violation is a misdemeanor
#guard (liability {violatedListedSection := true, notice207NotPosted := true} == Liability.misdemeanor)

-- violation is not just evidence (P01): an actual violation gives guilt, not only evidence
#guard (liability {violatedListedSection := true, notice207Required := true, notice207NotPosted := true} != Liability.primaFacieEvidenceOnly)

-- unposted notice is not itself guilt (P02): P02 makes it only prima facie evidence
#guard (liability {notice207Required := true, notice207NotPosted := true} != Liability.misdemeanor)

-- unposted required notice is not nothing (P02): prima facie evidence arises
#guard (liability {notice207Required := true, notice207NotPosted := true} != Liability.none)

-- unrequired notice gives no evidence (P02): notice was not required by Section 207
#guard (liability {notice207NotPosted := true} != Liability.primaFacieEvidenceOnly)

end CaliforniaLaw.LAB.S215
