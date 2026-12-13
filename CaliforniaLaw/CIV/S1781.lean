/-!
# Civil Code § 1781

Status: **passed**

## The law

Stats. 1970, Ch. 1550. In force from between 1970-01-01 and 1972-01-01 (exact day not in files).

**P01** (a) Any consumer entitled to bring an action under Section 1780 may, if the unlawful method, act, or practice has caused damage to other consumers similarly situated, bring an action on behalf of himself and such other consumers to recover damages or obtain other relief as provided for in Section 1780.

**P02** (b) The court shall permit the suit to be maintained on behalf of all members of the represented class if all of the following conditions exist:

**P03** (1) It is impracticable to bring all members of the class before the court.

**P04** (2) The questions of law or fact common to the class are substantially similar and predominate over the questions affecting the individual members.

**P05** (3) The claims or defenses of the representative plaintiffs are typical of the claims or defenses of the class.

**P06** (4) The representative plaintiffs will fairly and adequately protect the interests of the class.

**P07** (c) If notice of the time and place of the hearing is served upon the other parties at least 10 days prior thereto, the court shall hold a hearing, upon motion of any party to the action which is supported by affidavit of any person or persons having knowledge of the facts, to determine if any of the following apply to the action:

**P08** (1) A class
action pursuant to subdivision (b) is proper.

**P09** (2) Published notice pursuant to subdivision (d) is necessary to adjudicate the claims of the class.

**P10** (3) The action is without merit or there is no defense to the action.

**P11** A motion based upon Section 437c of the Code of Civil Procedure shall not be granted in any action commenced as a class action pursuant to subdivision (a).

**P12** (d) If the action is permitted as a class action, the court may direct either party to notify each member of the class of the action.

**P13** The party required to serve notice may, with the consent of the court, if personal notification is unreasonably expensive or it appears that all members of the class cannot be notified personally, give notice as prescribed herein by publication in accordance with Section 6064
of the Government Code in a newspaper of general circulation in the county in which the transaction occurred.

**P14** (e) The notice required by subdivision (d) shall include the following:

**P15** (1) The court will exclude the member notified from the class if he so requests by a specified date.

**P16** (2) The judgment, whether favorable or not, will include all members who do not request exclusion.

**P17** (3) Any member who does not request exclusion, may, if he desires, enter an appearance through counsel.

**P18** (f) A class action shall not be dismissed, settled, or compromised without the approval of the court, and notice of the proposed dismissal, settlement, or compromise shall be given in such manner as the court
directs to each member who was given notice pursuant to subdivision (d) and did not request exclusion.

**P19** (g) The judgment in a class action shall describe those to whom the notice was directed and who have not requested exclusion and those the court finds to be members of the class.

**P20** The best possible notice of the judgment shall be given in such manner as the court directs to each member who was personally served with notice pursuant to subdivision (d) and did not request exclusion.
-/

/-!
## Choices made where the text is open

- Header gap: publication notice (P13) must be in a newspaper of general circulation in the county where the transaction occurred, per Gov. Code 6064. There is no field for this, so it is not modelled.
- mayGrant437cMotion returns false for any action commenced as a class action, whatever the motion type, as the header says. The text only bars Section 437c motions. Is that intended?
- Does "commenced as a class action pursuant to subdivision (a)" require the (a) conditions to be met, or only that it was filed as a class action? I used the latter (the header field).
- I read "at least 10 days" as 10 or more.
-/

/-!
## Points a checker marked as unclear or missing

- P11 - mayGrant437cMotion ignores motionIsSection437c and returns false for any action commenced as a class action. Because the function concerns 437c motions only, this matches P11 for those motions. For a motion that is not a 437c motion the question is moot rather than wrong.
- P01/P02 - courtMustPermitClassAction also requires the (a) preconditions (the plaintiff is entitled under 1780 and others were damaged). That is a fair reading, since (b) refers to the suit brought under (a).
-/

namespace CaliforniaLaw.CIV.S1781

/-- Facts about a proposed consumer class action. -/
structure Case where
  /-- P01: the plaintiff is a consumer entitled to bring an action under Section 1780. -/
  plaintiffEntitledUnder1780 : Bool := true
  /-- P01: the unlawful method, act or practice caused damage to other similarly situated consumers. -/
  damagedOtherSimilarConsumers : Bool := true
  /-- P03: it is impracticable to bring all class members before the court. -/
  impracticableToJoinAll : Bool := false
  /-- P04: common questions of law or fact are substantially similar and predominate over individual questions. -/
  commonQuestionsPredominate : Bool := false
  /-- P05: the representative plaintiffs' claims or defenses are typical of the class. -/
  claimsTypical : Bool := false
  /-- P06: the representative plaintiffs will fairly and adequately protect the class's interests. -/
  representativesAdequate : Bool := false
  /-- P07: days before the hearing that notice of its time and place was served on the other parties. -/
  noticeServedDaysBeforeHearing : Nat := 0
  /-- P07: a party has moved for a hearing on the (c)(1)-(3) questions. -/
  partyMovedForHearing : Bool := false
  /-- P07: the motion is supported by an affidavit of a person having knowledge of the facts. -/
  motionSupportedByAffidavit : Bool := false
  /-- P11: the motion before the court is based on Code of Civil Procedure Section 437c. -/
  motionIsSection437c : Bool := false
  /-- P11: the action was commenced as a class action under subdivision (a). -/
  commencedAsClassAction : Bool := false
  /-- P13: personal notification of class members is unreasonably expensive. -/
  personalNoticeUnreasonablyExpensive : Bool := false
  /-- P13: it appears that all class members cannot be notified personally. -/
  allMembersCannotBeNotifiedPersonally : Bool := false
  /-- P13: the court consents to notice by publication. -/
  courtConsentsToPublication : Bool := false
  deriving DecidableEq, Repr

/-- True if the court must permit the suit to be maintained for the whole class: (a) is satisfied and all four conditions of (b) exist (P01-P06). -/
-- (a) "Any consumer entitled to bring an action under Section 1780 may, if the unlawful method,
-- act, or practice has caused damage to other consumers similarly situated, bring an action on
-- behalf of himself and such other consumers"
-- (b) "The court shall permit the suit to be maintained on behalf of all members of the
-- represented class if all of the following conditions exist: (1) impracticable ... (2) common
-- questions ... predominate ... (3) typical ... (4) fairly and adequately protect"
def courtMustPermitClassAction (c : Case) : Bool :=
  c.plaintiffEntitledUnder1780 && c.damagedOtherSimilarConsumers
    && c.impracticableToJoinAll && c.commonQuestionsPredominate
    && c.claimsTypical && c.representativesAdequate

/-- True if the court must hold the hearing described in (c): notice served at least 10 days before and a party's motion supported by affidavit (P07). Does NOT cover the hearing's outcome. -/
-- "If notice of the time and place of the hearing is served upon the other parties at least 10
-- days prior thereto, the court shall hold a hearing, upon motion of any party to the action which
-- is supported by affidavit of any person or persons having knowledge of the facts"
-- "At least 10 days" means 10 counts.
def courtMustHoldHearing (c : Case) : Bool :=
  c.partyMovedForHearing && c.motionSupportedByAffidavit && decide (10 ≤ c.noticeServedDaysBeforeHearing)

/-- True if the court may grant a Section 437c motion (P11): false for an action commenced as a class action under (a). Does NOT cover the merits. -/
-- "A motion based upon Section 437c of the Code of Civil Procedure shall not be granted in any
-- action commenced as a class action pursuant to subdivision (a)."
-- Following the signature note, this is false whenever the action was commenced as a class action.
def mayGrant437cMotion (c : Case) : Bool :=
  !c.commencedAsClassAction

/-- True if notice to class members may be given by publication (P13): court consent plus either unreasonable expense or inability to notify all personally. -/
-- "The party required to serve notice may, with the consent of the court, if personal notification
-- is unreasonably expensive or it appears that all members of the class cannot be notified
-- personally, give notice ... by publication"
def mayNotifyByPublication (c : Case) : Bool :=
  c.courtConsentsToPublication
    && (c.personalNoticeUnreasonablyExpensive || c.allMembersCannotBeNotifiedPersonally)

def allConditions : Case :=
  { impracticableToJoinAll := true, commonQuestionsPredominate := true,
    claimsTypical := true, representativesAdequate := true }

#guard courtMustPermitClassAction allConditions = true
#guard courtMustPermitClassAction { allConditions with impracticableToJoinAll := false } = false
#guard courtMustPermitClassAction { allConditions with commonQuestionsPredominate := false } = false
#guard courtMustPermitClassAction { allConditions with claimsTypical := false } = false
#guard courtMustPermitClassAction { allConditions with representativesAdequate := false } = false
#guard courtMustPermitClassAction { allConditions with plaintiffEntitledUnder1780 := false } = false
#guard courtMustPermitClassAction { allConditions with damagedOtherSimilarConsumers := false } = false
#guard courtMustHoldHearing { partyMovedForHearing := true, motionSupportedByAffidavit := true, noticeServedDaysBeforeHearing := 10 } = true
#guard courtMustHoldHearing { partyMovedForHearing := true, motionSupportedByAffidavit := true, noticeServedDaysBeforeHearing := 9 } = false
#guard courtMustHoldHearing { partyMovedForHearing := true, motionSupportedByAffidavit := true, noticeServedDaysBeforeHearing := 11 } = true
#guard courtMustHoldHearing { partyMovedForHearing := true, noticeServedDaysBeforeHearing := 10 } = false
#guard courtMustHoldHearing { motionSupportedByAffidavit := true, noticeServedDaysBeforeHearing := 10 } = false
#guard mayGrant437cMotion { motionIsSection437c := true, commencedAsClassAction := true } = false
#guard mayGrant437cMotion { motionIsSection437c := true } = true
#guard mayNotifyByPublication { courtConsentsToPublication := true, personalNoticeUnreasonablyExpensive := true } = true
#guard mayNotifyByPublication { courtConsentsToPublication := true, allMembersCannotBeNotifiedPersonally := true } = true
#guard mayNotifyByPublication { courtConsentsToPublication := true } = false
#guard mayNotifyByPublication { personalNoticeUnreasonablyExpensive := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all four (b) conditions met (P01 P02 P03 P04 P05 P06): (a) satisfied and all of (b)(1)-(4) exist
#guard (courtMustPermitClassAction {impracticableToJoinAll := true, commonQuestionsPredominate := true, claimsTypical := true, representativesAdequate := true} == true)

-- joinder practicable (P02 P03): (b)(1) missing; all conditions required
#guard (courtMustPermitClassAction {impracticableToJoinAll := false, commonQuestionsPredominate := true, claimsTypical := true, representativesAdequate := true} == false)

-- common questions do not predominate (P02 P04): (b)(2) missing
#guard (courtMustPermitClassAction {impracticableToJoinAll := true, commonQuestionsPredominate := false, claimsTypical := true, representativesAdequate := true} == false)

-- claims not typical (P02 P05): (b)(3) missing
#guard (courtMustPermitClassAction {impracticableToJoinAll := true, commonQuestionsPredominate := true, claimsTypical := false, representativesAdequate := true} == false)

-- representatives inadequate (P02 P06): (b)(4) missing
#guard (courtMustPermitClassAction {impracticableToJoinAll := true, commonQuestionsPredominate := true, claimsTypical := true, representativesAdequate := false} == false)

-- plaintiff not entitled under 1780 (P01 P02): (a) requires a consumer entitled under 1780
#guard (courtMustPermitClassAction {plaintiffEntitledUnder1780 := false, impracticableToJoinAll := true, commonQuestionsPredominate := true, claimsTypical := true, representativesAdequate := true} == false)

-- no damage to other consumers (P01 P02): (a) requires damage to other similarly situated consumers
#guard (courtMustPermitClassAction {damagedOtherSimilarConsumers := false, impracticableToJoinAll := true, commonQuestionsPredominate := true, claimsTypical := true, representativesAdequate := true} == false)

-- hearing: notice exactly 10 days (P07): at least 10 days includes 10
#guard (courtMustHoldHearing {noticeServedDaysBeforeHearing := 10, partyMovedForHearing := true, motionSupportedByAffidavit := true} == true)

-- hearing: notice 9 days (P07): under 10 days
#guard (courtMustHoldHearing {noticeServedDaysBeforeHearing := 9, partyMovedForHearing := true, motionSupportedByAffidavit := true} == false)

-- hearing: notice 11 days (P07): over 10 days
#guard (courtMustHoldHearing {noticeServedDaysBeforeHearing := 11, partyMovedForHearing := true, motionSupportedByAffidavit := true} == true)

-- hearing: no affidavit (P07): motion must be supported by affidavit
#guard (courtMustHoldHearing {noticeServedDaysBeforeHearing := 15, partyMovedForHearing := true, motionSupportedByAffidavit := false} == false)

-- hearing: no motion (P07): hearing is upon motion of a party
#guard (courtMustHoldHearing {noticeServedDaysBeforeHearing := 15, partyMovedForHearing := false, motionSupportedByAffidavit := true} == false)

-- 437c in class action (P11): 437c motion shall not be granted in an action commenced as class action
#guard (mayGrant437cMotion {motionIsSection437c := true, commencedAsClassAction := true} == false)

-- 437c not class action (P11): bar applies only to actions commenced as class actions
#guard (mayGrant437cMotion {motionIsSection437c := true, commencedAsClassAction := false} == true)

-- publication: consent and expense (P13): court consent plus unreasonable expense
#guard (mayNotifyByPublication {courtConsentsToPublication := true, personalNoticeUnreasonablyExpensive := true} == true)

-- publication: consent and cannot notify all (P13): court consent plus inability to notify all personally
#guard (mayNotifyByPublication {courtConsentsToPublication := true, allMembersCannotBeNotifiedPersonally := true} == true)

-- publication: consent and both grounds (P13): either ground suffices
#guard (mayNotifyByPublication {courtConsentsToPublication := true, personalNoticeUnreasonablyExpensive := true, allMembersCannotBeNotifiedPersonally := true} == true)

-- publication: consent only (P13): needs expense or inability
#guard (mayNotifyByPublication {courtConsentsToPublication := true} == false)

-- publication: grounds but no consent (P13): needs consent of the court
#guard (mayNotifyByPublication {personalNoticeUnreasonablyExpensive := true, allMembersCannotBeNotifiedPersonally := true} == false)

end CaliforniaLaw.CIV.S1781
