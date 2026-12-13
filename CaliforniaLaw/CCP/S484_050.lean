/-!
# Code of Civil Procedure § 484.050

Status: **passed**

## The law

Stats. 1997, Ch. 222, Sec. 7 (AB 1258, 1997-98 session). In force from 1998-01-01.

**P01** The notice of application and hearing shall inform the defendant of all of the following:

**P02** (a) A hearing will be held at a place and at a time, to be specified in the notice, on plaintiff’s application for a right to attach order and a writ of attachment.

**P03** (b) The order will be issued if the court finds that the plaintiff’s claim is probably valid and the other requirements for issuing the order are established.

**P04** The hearing is not
for the purpose of determining whether the claim is actually valid.

**P05** The determination of the actual validity of the claim will be made in subsequent proceedings in the action and will not be affected by the decisions at the hearing on the application for the order.

**P06** (c) The amount to be secured by the attachment is determined pursuant to Sections 482.110, 483.010, 483.015, and 483.020, which statutes shall be summarized in the notice.

**P07** (d) If the right to attach order is issued, a writ of attachment will be issued to attach the property described in the plaintiff’s application unless the court determines that such property is exempt from attachment or that its value clearly exceeds the amount necessary to satisfy the amount to be secured by the attachment.

**P08** However, additional writs of attachment may be issued to attach other nonexempt property of the defendant on the basis of the
right to attach order.

**P09** (e) If the defendant desires to oppose the issuance of the order, the defendant shall file with the court and serve on the plaintiff a notice of opposition and supporting affidavit as required by Section 484.060 not later than five court days prior to the date set for hearing.

**P10** (f) If the defendant claims that the personal property described in the application, or a portion thereof, is exempt from attachment, the defendant shall include that claim in the notice of opposition filed and served pursuant to Section 484.060 or file and serve a separate claim of exemption with respect to the property as provided in Section 484.070.

**P11** If the defendant does not do so, the claim of exemption will be barred in the absence of a showing of a change in circumstances occurring after the expiration of the time for claiming exemptions.

**P12** (g) The defendant may obtain a determination at the hearing whether real or personal property not described in the application or real property described in the application is exempt from attachment by including the claim in the notice of opposition filed and served pursuant to Section 484.060 or by filing and serving a separate claim of exemption with respect to the property as provided in Section 484.070, but the failure to so claim that the property is exempt from attachment will not preclude the defendant from making a claim of exemption with respect to the property at a later time.

**P13** (h) Either the defendant or the defendant’s attorney or both of them may be present at the hearing.

**P14** (i) The notice shall contain the following statement: “You may seek the advice of an attorney as to any matter connected with the
plaintiff’s application.

**P15** The attorney should be consulted promptly so that the attorney may assist you before the time set for hearing.”
-/

/-!
## Choices made where the text is open

- P06: "which statutes shall be summarized": I count each of the four sections (482.110, 483.010, 483.015, 483.020) as a separate required item, giving 15 items in total, as the header describes.
- P09 "not later than five court days prior": I treat exactly five court days before the hearing as timely, and require both filing and service to meet it.
- P10-P11: "claim of exemption will be barred" is modelled as a bar only for personal property described in the application, with no timely claim and no changed circumstances shown. Whether the property is really exempt is not decided.
-/

/-!
## Points a checker marked as unclear or missing

- P11 bars the claim when the defendant 'does not do so', without separately stating a time limit. The code's exemptionClaimMadeInTime reads in the time for claiming exemptions, which P11 itself refers to. That is a fair reading.
- the model cannot express the P07 'unless' grounds (property exempt, or value clearly exceeds the amount to be secured) as an outcome on whether a writ issues. They appear only as notice content.
-/

namespace CaliforniaLaw.CCP.S484_050

/-- Facts about one notice of application and hearing for a right to attach order, and the defendant's response (CCP 484.050). -/
structure Case where
  /-- P02 (a): the notice says a hearing will be held, and specifies the place and time, on the plaintiff's application for a right to attach order and writ of attachment. -/
  noticeStatesHearingPlaceAndTime : Bool := false
  /-- P03 (b): the notice says the order will be issued if the court finds the plaintiff's claim probably valid and the other requirements are established. -/
  noticeStatesProbableValidityStandard : Bool := false
  /-- P04 (b): the notice says the hearing is not to determine whether the claim is actually valid. -/
  noticeStatesNotActualValidity : Bool := false
  /-- P05 (b): the notice says actual validity will be decided in subsequent proceedings and not affected by the hearing decisions. -/
  noticeStatesActualValidityLater : Bool := false
  /-- P06 (c): the notice summarizes Section 482.110. -/
  noticeSummarizes482_110 : Bool := false
  /-- P06 (c): the notice summarizes Section 483.010. -/
  noticeSummarizes483_010 : Bool := false
  /-- P06 (c): the notice summarizes Section 483.015. -/
  noticeSummarizes483_015 : Bool := false
  /-- P06 (c): the notice summarizes Section 483.020. -/
  noticeSummarizes483_020 : Bool := false
  /-- P07 (d): the notice says that if the order is issued, a writ will issue on the property described in the application unless the court finds it exempt or its value clearly exceeds the amount to be secured. -/
  noticeStatesWritOnDescribedProperty : Bool := false
  /-- P08 (d): the notice says additional writs may issue on other nonexempt property on the basis of the order. -/
  noticeStatesAdditionalWrits : Bool := false
  /-- P09 (e): the notice says that to oppose, the defendant must file with the court and serve on the plaintiff a notice of opposition and supporting affidavit under Section 484.060 not later than five court days before the hearing. -/
  noticeStatesOppositionDeadline : Bool := false
  /-- P10-P11 (f): the notice says personal property described in the application claimed exempt must be claimed in the notice of opposition or a separate claim (Section 484.070), else the claim is barred absent a showing of changed circumstances. -/
  noticeStatesPersonalPropertyExemptionBar : Bool := false
  /-- P12 (g): the notice says exemption of other real or personal property, or real property described, may be determined at the hearing by claiming it, but failure to claim does not preclude a later claim. -/
  noticeStatesOtherPropertyExemption : Bool := false
  /-- P13 (h): the notice says the defendant, the defendant's attorney, or both may be present at the hearing. -/
  noticeStatesMayAttend : Bool := false
  /-- P14-P15 (i): the notice contains the attorney statement ("You may seek the advice of an attorney ... before the time set for hearing.") in the required words. -/
  noticeContainsAttorneyStatement : Bool := false
  /-- P09: court days before the hearing on which the defendant FILED the notice of opposition and affidavit with the court. -/
  oppositionFiledCourtDaysBeforeHearing : Nat := 0
  /-- P09: court days before the hearing on which the defendant SERVED the notice of opposition and affidavit on the plaintiff. -/
  oppositionServedCourtDaysBeforeHearing : Nat := 0
  /-- P10: the property claimed exempt is personal property described in the plaintiff's application (false = other property). -/
  propertyIsPersonalDescribedInApplication : Bool := false
  /-- P10: the defendant included the claim in the notice of opposition, or filed and served a separate claim of exemption, within the time allowed. -/
  exemptionClaimMadeInTime : Bool := false
  /-- P11: the defendant shows a change in circumstances occurring after the time for claiming exemptions expired. -/
  changeInCircumstancesShown : Bool := false
  deriving DecidableEq, Repr

/-- Helper: 1 if a required item is absent, 0 if present. -/
def missingOne (present : Bool) : Nat :=
  if present then 0 else 1

/-- Number of the 15 required notice contents (P02-P15: hearing place/time; probable validity; not actual validity; actual validity later; four statute summaries; writ; additional writs; opposition deadline; personal-property exemption bar; other-property exemption; right to attend; attorney statement) that the notice lacks. 0 means the notice is complete. Does not cover service or accuracy of the summaries. -/
/- "The notice of application and hearing shall inform the defendant of all of the following: (a) ... (i)" -/
def noticeMissingItemCount (c : Case) : Nat :=
  missingOne c.noticeStatesHearingPlaceAndTime +
  missingOne c.noticeStatesProbableValidityStandard +
  missingOne c.noticeStatesNotActualValidity +
  missingOne c.noticeStatesActualValidityLater +
  missingOne c.noticeSummarizes482_110 +
  missingOne c.noticeSummarizes483_010 +
  missingOne c.noticeSummarizes483_015 +
  missingOne c.noticeSummarizes483_020 +
  missingOne c.noticeStatesWritOnDescribedProperty +
  missingOne c.noticeStatesAdditionalWrits +
  missingOne c.noticeStatesOppositionDeadline +
  missingOne c.noticeStatesPersonalPropertyExemptionBar +
  missingOne c.noticeStatesOtherPropertyExemption +
  missingOne c.noticeStatesMayAttend +
  missingOne c.noticeContainsAttorneyStatement

/-- 1 if the opposition was timely (P09): BOTH filing with the court and service on the plaintiff were at least five court days before the hearing; 0 if either was later. Does not cover whether the opposition succeeds. -/
/- "the defendant shall file with the court and serve on the plaintiff a notice of opposition and
supporting affidavit ... not later than five court days prior to the date set for hearing." -/
def oppositionTimely (c : Case) : Nat :=
  if c.oppositionFiledCourtDaysBeforeHearing ≥ 5 && c.oppositionServedCourtDaysBeforeHearing ≥ 5 then 1 else 0

/-- 1 if the defendant's exemption claim for this property is barred (P10-P11): personal property described in the application, claim not made in time, and no change in circumstances shown; 0 otherwise (including other property, P12). Does not decide whether the property is actually exempt. -/
/- "If the defendant does not do so, the claim of exemption will be barred in the absence of a showing
of a change in circumstances occurring after the expiration of the time for claiming exemptions."
(g): failure to claim other property "will not preclude the defendant from making a claim ... at a later time." -/
def exemptionClaimBarred (c : Case) : Nat :=
  if c.propertyIsPersonalDescribedInApplication && !c.exemptionClaimMadeInTime && !c.changeInCircumstancesShown then 1 else 0

-- Tests
#guard noticeMissingItemCount {} = 15
#guard noticeMissingItemCount { noticeStatesHearingPlaceAndTime := true } = 14
#guard noticeMissingItemCount { noticeStatesHearingPlaceAndTime := true, noticeStatesProbableValidityStandard := true, noticeStatesNotActualValidity := true, noticeStatesActualValidityLater := true, noticeSummarizes482_110 := true, noticeSummarizes483_010 := true, noticeSummarizes483_015 := true, noticeSummarizes483_020 := true, noticeStatesWritOnDescribedProperty := true, noticeStatesAdditionalWrits := true, noticeStatesOppositionDeadline := true, noticeStatesPersonalPropertyExemptionBar := true, noticeStatesOtherPropertyExemption := true, noticeStatesMayAttend := true, noticeContainsAttorneyStatement := true } = 0
#guard noticeMissingItemCount { noticeStatesHearingPlaceAndTime := true, noticeStatesProbableValidityStandard := true, noticeStatesNotActualValidity := true, noticeStatesActualValidityLater := true, noticeSummarizes482_110 := true, noticeSummarizes483_010 := true, noticeSummarizes483_015 := true, noticeSummarizes483_020 := true, noticeStatesWritOnDescribedProperty := true, noticeStatesAdditionalWrits := true, noticeStatesOppositionDeadline := true, noticeStatesPersonalPropertyExemptionBar := true, noticeStatesOtherPropertyExemption := true, noticeStatesMayAttend := true, noticeContainsAttorneyStatement := false } = 1
#guard oppositionTimely { oppositionFiledCourtDaysBeforeHearing := 5, oppositionServedCourtDaysBeforeHearing := 5 } = 1
#guard oppositionTimely { oppositionFiledCourtDaysBeforeHearing := 4, oppositionServedCourtDaysBeforeHearing := 5 } = 0
#guard oppositionTimely { oppositionFiledCourtDaysBeforeHearing := 5, oppositionServedCourtDaysBeforeHearing := 4 } = 0
#guard oppositionTimely { oppositionFiledCourtDaysBeforeHearing := 6, oppositionServedCourtDaysBeforeHearing := 10 } = 1
#guard oppositionTimely {} = 0
#guard exemptionClaimBarred { propertyIsPersonalDescribedInApplication := true } = 1
#guard exemptionClaimBarred { propertyIsPersonalDescribedInApplication := true, exemptionClaimMadeInTime := true } = 0
#guard exemptionClaimBarred { propertyIsPersonalDescribedInApplication := true, changeInCircumstancesShown := true } = 0
#guard exemptionClaimBarred { propertyIsPersonalDescribedInApplication := false } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- complete notice (P02 P03 P04 P05 P06 P07 P08 P09 P10 P12 P13 P14): all 15 items present
#guard (noticeMissingItemCount { noticeStatesHearingPlaceAndTime := true, noticeStatesProbableValidityStandard := true, noticeStatesNotActualValidity := true, noticeStatesActualValidityLater := true, noticeSummarizes482_110 := true, noticeSummarizes483_010 := true, noticeSummarizes483_015 := true, noticeSummarizes483_020 := true, noticeStatesWritOnDescribedProperty := true, noticeStatesAdditionalWrits := true, noticeStatesOppositionDeadline := true, noticeStatesPersonalPropertyExemptionBar := true, noticeStatesOtherPropertyExemption := true, noticeStatesMayAttend := true, noticeContainsAttorneyStatement := true } == 0)

-- empty notice (P01-P15): all 15 items missing
#guard (noticeMissingItemCount { noticeStatesHearingPlaceAndTime := false } == 15)

-- missing only attorney statement (P14 P15): (i) statement missing
#guard (noticeMissingItemCount { noticeStatesHearingPlaceAndTime := true, noticeStatesProbableValidityStandard := true, noticeStatesNotActualValidity := true, noticeStatesActualValidityLater := true, noticeSummarizes482_110 := true, noticeSummarizes483_010 := true, noticeSummarizes483_015 := true, noticeSummarizes483_020 := true, noticeStatesWritOnDescribedProperty := true, noticeStatesAdditionalWrits := true, noticeStatesOppositionDeadline := true, noticeStatesPersonalPropertyExemptionBar := true, noticeStatesOtherPropertyExemption := true, noticeStatesMayAttend := true, noticeContainsAttorneyStatement := false } == 1)

-- missing four statute summaries (P06): each of the four statutes must be summarized
#guard (noticeMissingItemCount { noticeStatesHearingPlaceAndTime := true, noticeStatesProbableValidityStandard := true, noticeStatesNotActualValidity := true, noticeStatesActualValidityLater := true, noticeStatesWritOnDescribedProperty := true, noticeStatesAdditionalWrits := true, noticeStatesOppositionDeadline := true, noticeStatesPersonalPropertyExemptionBar := true, noticeStatesOtherPropertyExemption := true, noticeStatesMayAttend := true, noticeContainsAttorneyStatement := true } == 4)

-- only hearing place and time (P02): 14 of 15 missing
#guard (noticeMissingItemCount { noticeStatesHearingPlaceAndTime := true } == 14)

-- missing (b) three statements and additional writs (P03 P04 P05 P08): probable validity, not actual validity, actual validity later, additional writs missing
#guard (noticeMissingItemCount { noticeStatesHearingPlaceAndTime := true, noticeSummarizes482_110 := true, noticeSummarizes483_010 := true, noticeSummarizes483_015 := true, noticeSummarizes483_020 := true, noticeStatesWritOnDescribedProperty := true, noticeStatesOppositionDeadline := true, noticeStatesPersonalPropertyExemptionBar := true, noticeStatesOtherPropertyExemption := true, noticeStatesMayAttend := true, noticeContainsAttorneyStatement := true } == 4)

-- filed and served exactly 5 court days before (P09): not later than five court days prior
#guard (oppositionTimely { oppositionFiledCourtDaysBeforeHearing := 5, oppositionServedCourtDaysBeforeHearing := 5 } == 1)

-- filed 4, served 5 (P09): filing late
#guard (oppositionTimely { oppositionFiledCourtDaysBeforeHearing := 4, oppositionServedCourtDaysBeforeHearing := 5 } == 0)

-- filed 5, served 4 (P09): service late
#guard (oppositionTimely { oppositionFiledCourtDaysBeforeHearing := 5, oppositionServedCourtDaysBeforeHearing := 4 } == 0)

-- both 6 days before (P09): earlier than deadline
#guard (oppositionTimely { oppositionFiledCourtDaysBeforeHearing := 6, oppositionServedCourtDaysBeforeHearing := 6 } == 1)

-- both 4 days before (P09): both late
#guard (oppositionTimely { oppositionFiledCourtDaysBeforeHearing := 4, oppositionServedCourtDaysBeforeHearing := 4 } == 0)

-- filed 10, served 6 (P09): both at least five
#guard (oppositionTimely { oppositionFiledCourtDaysBeforeHearing := 10, oppositionServedCourtDaysBeforeHearing := 6 } == 1)

-- filed 6, served 0 (P09): served on hearing day
#guard (oppositionTimely { oppositionFiledCourtDaysBeforeHearing := 6, oppositionServedCourtDaysBeforeHearing := 0 } == 0)

-- described personal property, not claimed, no change (P10 P11): claim barred
#guard (exemptionClaimBarred { propertyIsPersonalDescribedInApplication := true, exemptionClaimMadeInTime := false, changeInCircumstancesShown := false } == 1)

-- described personal property, claimed in time (P10): claim made
#guard (exemptionClaimBarred { propertyIsPersonalDescribedInApplication := true, exemptionClaimMadeInTime := true } == 0)

-- described personal property, not claimed, change shown (P11): change in circumstances after deadline
#guard (exemptionClaimBarred { propertyIsPersonalDescribedInApplication := true, exemptionClaimMadeInTime := false, changeInCircumstancesShown := true } == 0)

-- other property, not claimed (P12): failure to claim does not preclude later claim
#guard (exemptionClaimBarred { propertyIsPersonalDescribedInApplication := false, exemptionClaimMadeInTime := false, changeInCircumstancesShown := false } == 0)

-- other property, claimed (P12): not barred
#guard (exemptionClaimBarred { propertyIsPersonalDescribedInApplication := false, exemptionClaimMadeInTime := true } == 0)

end CaliforniaLaw.CCP.S484_050
