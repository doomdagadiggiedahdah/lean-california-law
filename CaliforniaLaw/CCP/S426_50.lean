/-!
# Code of Civil Procedure § 426.50

Status: **passed**

## The law

Stats. 1971, Ch. 244. In force from between 1971-01-01 and 1973-01-01 (exact day not in files).

**P01** A party who fails to plead a cause of action subject to the requirements of this article, whether through oversight, inadvertence, mistake, neglect, or other cause, may apply to the court for leave to amend his pleading, or to file a cross-complaint, to assert such cause at any time during the course of the action.

**P02** The court, after notice to the adverse party, shall grant, upon such terms as may be just to the parties, leave to amend the pleading, or to file the cross-complaint, to assert such cause if the party who failed to plead the cause acted in good faith.

**P03** This subdivision shall be liberally construed to avoid forfeiture of causes of action.
-/

/-!
## Choices made where the text is open

- P03 says the section is to be liberally construed to avoid forfeiture; it may widen when leave is granted, but this is left to the court and not modelled. Output is only the mandatory-grant case.
- Good faith is a single yes/no field decided by the court.
- Whether "at any time during the course of the action" has any limit (e.g. after judgment) is left to the court; modelled as a yes/no field.
- P03 says "this subdivision" though the text has no subdivisions; assumed to mean the whole section.
-/

/-!
## Points a checker marked as unclear or missing

- P03 says the section is liberally construed to avoid forfeiture. This may affect how a court finds good faith, which the code takes as a Bool input.
-/

namespace CaliforniaLaw.CCP.S426_50

/-- Facts about a party's application for leave to amend or file a cross-complaint (CCP 426.50). -/
structure Case where
  /-- The unpleaded cause of action is subject to the requirements of this article (P01). -/
  causeSubjectToArticle : Bool := false
  /-- The party failed to plead it, for any reason (oversight, inadvertence, mistake, neglect, other) (P01). -/
  failedToPlead : Bool := false
  /-- The party applied for leave during the course of the action (P01). -/
  appliedDuringAction : Bool := false
  /-- The adverse party was given notice of the application (P02). -/
  noticeGivenToAdverseParty : Bool := false
  /-- The party who failed to plead acted in good faith (P02). Left to the court; one yes/no field. -/
  actedInGoodFaith : Bool := false
  deriving DecidableEq, Repr

/- "The court, after notice to the adverse party, shall grant, upon such terms as may be just to the
parties, leave to amend the pleading, or to file the cross-complaint, to assert such cause if the party
who failed to plead the cause acted in good faith." (with P01: party who fails to plead a cause subject
to this article may apply at any time during the course of the action) -/
/-- Whether the court is required to grant leave to amend or to file the cross-complaint (P02). True only when all conditions hold. Does NOT cover the terms the court imposes, or whether leave may be granted when these conditions are not met. -/
def courtMustGrantLeave (c : Case) : Bool :=
  c.causeSubjectToArticle && c.failedToPlead && c.appliedDuringAction &&
    c.noticeGivenToAdverseParty && c.actedInGoodFaith

#guard courtMustGrantLeave { causeSubjectToArticle := true, failedToPlead := true, appliedDuringAction := true, noticeGivenToAdverseParty := true, actedInGoodFaith := true } == true
#guard courtMustGrantLeave { causeSubjectToArticle := true, failedToPlead := true, appliedDuringAction := true, noticeGivenToAdverseParty := true } == false
#guard courtMustGrantLeave { causeSubjectToArticle := true, failedToPlead := true, appliedDuringAction := true, actedInGoodFaith := true } == false
#guard courtMustGrantLeave { causeSubjectToArticle := true, failedToPlead := true, noticeGivenToAdverseParty := true, actedInGoodFaith := true } == false
#guard courtMustGrantLeave { causeSubjectToArticle := true, appliedDuringAction := true, noticeGivenToAdverseParty := true, actedInGoodFaith := true } == false
#guard courtMustGrantLeave { failedToPlead := true, appliedDuringAction := true, noticeGivenToAdverseParty := true, actedInGoodFaith := true } == false
#guard courtMustGrantLeave {} == false
#guard courtMustGrantLeave { actedInGoodFaith := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions (P01 P02): court shall grant
#guard (courtMustGrantLeave { causeSubjectToArticle := true, failedToPlead := true, appliedDuringAction := true, noticeGivenToAdverseParty := true, actedInGoodFaith := true } == true)

-- bad faith (P02): good faith required
#guard (courtMustGrantLeave { causeSubjectToArticle := true, failedToPlead := true, appliedDuringAction := true, noticeGivenToAdverseParty := true } == false)

-- no notice (P02): after notice to adverse party
#guard (courtMustGrantLeave { causeSubjectToArticle := true, failedToPlead := true, appliedDuringAction := true, actedInGoodFaith := true } == false)

-- not during action (P01): application during the course of the action
#guard (courtMustGrantLeave { causeSubjectToArticle := true, failedToPlead := true, noticeGivenToAdverseParty := true, actedInGoodFaith := true } == false)

-- cause not subject to article (P01): cause must be subject to article
#guard (courtMustGrantLeave { failedToPlead := true, appliedDuringAction := true, noticeGivenToAdverseParty := true, actedInGoodFaith := true } == false)

-- did not fail to plead (P01): applies to a party who failed to plead
#guard (courtMustGrantLeave { causeSubjectToArticle := true, appliedDuringAction := true, noticeGivenToAdverseParty := true, actedInGoodFaith := true } == false)

-- nothing (P01 P02): no condition
#guard (courtMustGrantLeave {} == false)

-- no notice and bad faith (P02): two missing
#guard (courtMustGrantLeave { causeSubjectToArticle := true, failedToPlead := true, appliedDuringAction := true } == false)

-- good faith only (P02): other conditions missing
#guard (courtMustGrantLeave { actedInGoodFaith := true } == false)

-- good faith and notice only (P02): P01 conditions missing
#guard (courtMustGrantLeave { noticeGivenToAdverseParty := true, actedInGoodFaith := true } == false)

-- P01 conditions only (P01): P02 conditions missing
#guard (courtMustGrantLeave { causeSubjectToArticle := true, failedToPlead := true, appliedDuringAction := true } == false)

-- late application in good faith (P01 P02): not during course of action
#guard (courtMustGrantLeave { causeSubjectToArticle := true, failedToPlead := true, noticeGivenToAdverseParty := true, actedInGoodFaith := true, appliedDuringAction := false } == false)

end CaliforniaLaw.CCP.S426_50
