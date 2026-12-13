/-!
# Code of Civil Procedure § 484.340

Status: **passed**

## The law

Stats. 1982, Ch. 1198, Sec. 37. In force from 1983-07-01.

**P01** The notice of application and hearing shall inform the defendant of all of the following:

**P02** (a) The plaintiff has applied for a writ of attachment to attach the property described in the application.

**P03** (b) A hearing will be held at a place and at a time, to be specified in the notice, to determine whether the plaintiff is entitled to the writ.

**P04** (c) A writ of attachment will be issued to attach the property described in the plaintiff’s application unless the
court determines that the property is exempt from attachment or that its value clearly exceeds the amount necessary to satisfy the amount to be secured by the attachment.

**P05** (d) If the defendant claims that the property described in the application, or a portion thereof, is exempt from attachment, the defendant may file with the court and serve on the plaintiff a claim of exemption with respect to the property as provided in Section 484.350 not later than five days prior to the date set for hearing.

**P06** If the defendant fails to make such a claim with respect to personal property, the defendant may not later claim the exemption in the absence of a showing of a change in circumstances occurring after the expiration of the time for claiming exemptions.

**P07** (e) Either the defendant or the defendant’s attorney or both of them may be present at the hearing.

**P08** (f) The notice shall contain the following statement: “You may seek the advice of an attorney as to any matter connected with the plaintiff’s application.

**P09** The attorney should be consulted promptly so that the attorney may assist you before the time set for hearing.”
-/

/-!
## Choices made where the text is open

- Must the notice use the exact words of the statement in (f), or is a close paraphrase enough? The header gives one flag and I use it as is.
- Does the P06 late-claim warning have to appear in the notice? I read it as part of what (d) requires the notice to say.
- For a late claim on property that is not personal property, does anything else limit it? The section is silent, so I allow it.
- Whether a notice lacking only the P06 late-claim warning (noticeSaysLateBar false) is incomplete: P06 may be read as a substantive rule rather than notice content.
- Whether a never-made claim on non-personal property (exemptionClaimDaysBeforeHearing none, propertyIsPersonal false) is "allowed": the section only says personal-property claims are barred, and does not otherwise address later claims.
-/

/-!
## Points a checker marked as unclear or missing

- noticeComplete requires the P06 late-claim bar to be stated in the notice as part of (d); the text lists it in (d), so this is fair.
- exemptionClaimAllowed allows late claims on non-personal property because this section bars only personal property; whether some other provision bars them is outside the section.
- whether the claim was both filed with the court and served on the plaintiff is one combined day value; separate dates for each cannot be expressed. The timing of the change in circumstances (it must occur after the deadline) is folded into a boolean.
-/

namespace CaliforniaLaw.CCP.S484_340

/-- A notice of application and hearing for a writ of attachment, and a defendant's exemption claim. -/
structure Case where
  /-- The notice says the plaintiff has applied for a writ to attach the property described in the application (P02 a). -/
  noticeSaysApplied : Bool := false
  /-- The notice says a hearing will be held and specifies place and time (P03 b). -/
  noticeSpecifiesPlaceAndTime : Bool := false
  /-- The notice says the writ will issue unless the court finds the property exempt or its value clearly exceeds the amount to be secured (P04 c). -/
  noticeSaysWritWillIssue : Bool := false
  /-- The notice says the defendant may file and serve a claim of exemption under Section 484.350 not later than five days before the hearing (P05 d). -/
  noticeSaysExemptionClaim : Bool := false
  /-- The notice says that failing to claim exemption for personal property bars a later claim absent a change in circumstances (P06). -/
  noticeSaysLateBar : Bool := false
  /-- The notice says the defendant or attorney or both may be present at the hearing (P07 e). -/
  noticeSaysMayAttend : Bool := false
  /-- The notice contains the attorney-advice statement of P08 and P09, both sentences (f). -/
  noticeHasAttorneyStatement : Bool := false
  /-- Days before the hearing on which the defendant filed and served a claim of exemption; none if never (P05). -/
  exemptionClaimDaysBeforeHearing : Option Nat := none
  /-- The property claimed as exempt is personal property (P06). -/
  propertyIsPersonal : Bool := true
  /-- There was a showing of a change in circumstances occurring after the time for claiming exemptions expired (P06). -/
  changeInCircumstancesShown : Bool := false
  deriving DecidableEq, Repr

/-- Whether the notice contains everything required by this section (all of (a) to (f)). -/
-- P01: "The notice ... shall inform the defendant of all of the following:" (a) to (f), each required; (d) includes its second sentence (P06); (f) includes both sentences of the statement (P08, P09).
def noticeComplete (c : Case) : Bool :=
  c.noticeSaysApplied && c.noticeSpecifiesPlaceAndTime && c.noticeSaysWritWillIssue
    && c.noticeSaysExemptionClaim && c.noticeSaysLateBar && c.noticeSaysMayAttend
    && c.noticeHasAttorneyStatement

/-- Whether the defendant may (now) claim the exemption: true if the claim was made at least five days before the hearing, or, for personal property not timely claimed, a change in circumstances is shown. Does NOT cover whether the property is in fact exempt. For late claims on non-personal property this section does not bar them. -/
-- P05: "not later than five days prior to the date set for hearing" (so exactly five days before is in time).
-- P06: "If the defendant fails to make such a claim with respect to personal property, the defendant may not later claim the exemption in the absence of a showing of a change in circumstances occurring after the expiration of the time for claiming exemptions."
def exemptionClaimAllowed (c : Case) : Bool :=
  let timely :=
    match c.exemptionClaimDaysBeforeHearing with
    | some d => decide (5 ≤ d)
    | none => false
  timely || (!c.propertyIsPersonal) || c.changeInCircumstancesShown

#guard noticeComplete { noticeSaysApplied := true, noticeSpecifiesPlaceAndTime := true, noticeSaysWritWillIssue := true, noticeSaysExemptionClaim := true, noticeSaysLateBar := true, noticeSaysMayAttend := true, noticeHasAttorneyStatement := true }
#guard !noticeComplete {}
#guard !noticeComplete { noticeSpecifiesPlaceAndTime := true, noticeSaysWritWillIssue := true, noticeSaysExemptionClaim := true, noticeSaysLateBar := true, noticeSaysMayAttend := true, noticeHasAttorneyStatement := true }
#guard !noticeComplete { noticeSaysApplied := true, noticeSpecifiesPlaceAndTime := true, noticeSaysWritWillIssue := true, noticeSaysExemptionClaim := true, noticeSaysMayAttend := true, noticeHasAttorneyStatement := true }
#guard !noticeComplete { noticeSaysApplied := true, noticeSpecifiesPlaceAndTime := true, noticeSaysWritWillIssue := true, noticeSaysExemptionClaim := true, noticeSaysLateBar := true, noticeSaysMayAttend := true }
#guard exemptionClaimAllowed { exemptionClaimDaysBeforeHearing := some 5 }
#guard exemptionClaimAllowed { exemptionClaimDaysBeforeHearing := some 10 }
#guard !exemptionClaimAllowed { exemptionClaimDaysBeforeHearing := some 4 }
#guard !exemptionClaimAllowed {}
#guard exemptionClaimAllowed { changeInCircumstancesShown := true }
#guard exemptionClaimAllowed { exemptionClaimDaysBeforeHearing := some 4, changeInCircumstancesShown := true }
#guard exemptionClaimAllowed { propertyIsPersonal := false }
#guard exemptionClaimAllowed { exemptionClaimDaysBeforeHearing := some 0, propertyIsPersonal := false }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- notice has everything (P01 P02 P03 P04 P05 P06 P07 P08 P09): all of (a)-(f)
#guard (noticeComplete {noticeSaysApplied := true, noticeSpecifiesPlaceAndTime := true, noticeSaysWritWillIssue := true, noticeSaysExemptionClaim := true, noticeSaysLateBar := true, noticeSaysMayAttend := true, noticeHasAttorneyStatement := true} == true)

-- missing (a) (P01 P02): all of the following
#guard (noticeComplete {noticeSaysApplied := false, noticeSpecifiesPlaceAndTime := true, noticeSaysWritWillIssue := true, noticeSaysExemptionClaim := true, noticeSaysLateBar := true, noticeSaysMayAttend := true, noticeHasAttorneyStatement := true} == false)

-- missing place and time (P01 P03): (b) required
#guard (noticeComplete {noticeSaysApplied := true, noticeSpecifiesPlaceAndTime := false, noticeSaysWritWillIssue := true, noticeSaysExemptionClaim := true, noticeSaysLateBar := true, noticeSaysMayAttend := true, noticeHasAttorneyStatement := true} == false)

-- missing writ-will-issue statement (P01 P04): (c) required
#guard (noticeComplete {noticeSaysApplied := true, noticeSpecifiesPlaceAndTime := true, noticeSaysWritWillIssue := false, noticeSaysExemptionClaim := true, noticeSaysLateBar := true, noticeSaysMayAttend := true, noticeHasAttorneyStatement := true} == false)

-- missing exemption claim info (P01 P05): (d) required
#guard (noticeComplete {noticeSaysApplied := true, noticeSpecifiesPlaceAndTime := true, noticeSaysWritWillIssue := true, noticeSaysExemptionClaim := false, noticeSaysLateBar := true, noticeSaysMayAttend := true, noticeHasAttorneyStatement := true} == false)

-- missing may-attend (P01 P07): (e) required
#guard (noticeComplete {noticeSaysApplied := true, noticeSpecifiesPlaceAndTime := true, noticeSaysWritWillIssue := true, noticeSaysExemptionClaim := true, noticeSaysLateBar := true, noticeSaysMayAttend := false, noticeHasAttorneyStatement := true} == false)

-- missing attorney statement (P01 P08 P09): (f) required
#guard (noticeComplete {noticeSaysApplied := true, noticeSpecifiesPlaceAndTime := true, noticeSaysWritWillIssue := true, noticeSaysExemptionClaim := true, noticeSaysLateBar := true, noticeSaysMayAttend := true, noticeHasAttorneyStatement := false} == false)

-- empty notice (P01): nothing included
#guard (noticeComplete {} == false)

-- claim exactly 5 days before (P05): not later than five days prior
#guard (exemptionClaimAllowed {exemptionClaimDaysBeforeHearing := some 5} == true)

-- claim 6 days before (P05): earlier than deadline
#guard (exemptionClaimAllowed {exemptionClaimDaysBeforeHearing := some 6} == true)

-- claim 4 days before, personal, no change (P05 P06): late claim on personal property barred
#guard (exemptionClaimAllowed {exemptionClaimDaysBeforeHearing := some 4, propertyIsPersonal := true, changeInCircumstancesShown := false} == false)

-- never claimed, personal, no change (P06): failed to claim; barred
#guard (exemptionClaimAllowed {exemptionClaimDaysBeforeHearing := none, propertyIsPersonal := true, changeInCircumstancesShown := false} == false)

-- never claimed, personal, change shown (P06): change in circumstances exception
#guard (exemptionClaimAllowed {exemptionClaimDaysBeforeHearing := none, propertyIsPersonal := true, changeInCircumstancesShown := true} == true)

-- claim 4 days before, personal, change shown (P05 P06): change in circumstances exception
#guard (exemptionClaimAllowed {exemptionClaimDaysBeforeHearing := some 4, propertyIsPersonal := true, changeInCircumstancesShown := true} == true)

-- claim 4 days before, not personal (P06): bar only applies to personal property
#guard (exemptionClaimAllowed {exemptionClaimDaysBeforeHearing := some 4, propertyIsPersonal := false} == true)

-- claim 0 days before, personal (P05 P06): late, personal, no change
#guard (exemptionClaimAllowed {exemptionClaimDaysBeforeHearing := some 0, propertyIsPersonal := true} == false)

-- timely claim 10 days, not personal (P05): timely
#guard (exemptionClaimAllowed {exemptionClaimDaysBeforeHearing := some 10, propertyIsPersonal := false} == true)

end CaliforniaLaw.CCP.S484_340
