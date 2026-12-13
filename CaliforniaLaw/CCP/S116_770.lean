/-!
# Code of Civil Procedure § 116.770

Status: **passed**

## The law

Stats. 2004, Ch. 182, Sec. 8 (AB 3081, 2003-04 session). In force from 2005-07-01.

**P01** (a) The appeal to the superior court shall consist of a new hearing before a judicial officer other than the judicial officer who heard the action in the small claims division.

**P02** (b) The hearing on an appeal to the superior court shall be conducted informally.

**P03** The pretrial discovery procedures described in Section 2019.010 are not permitted, no party has a right to a trial by jury, and no tentative decision or statement of decision is
required.

**P04** (c) Article 5 (commencing with Section 116.510) on hearings in the small claims court applies in hearings on appeal in the superior court, except that attorneys may participate.

**P05** (d) The scope of the hearing shall include the claims of all parties who were parties to the small claims action at the time the notice of appeal was filed.

**P06** The hearing shall include the claim of a defendant that was heard in the small claims court.

**P07** (e) The clerk of the superior court shall schedule the hearing for the earliest available time and shall mail written notice of the hearing to the parties at least 14 days prior to the time set for the hearing.

**P08** (f) The Judicial Council may prescribe by rule the practice and procedure on appeal and the time and manner in
which the record on appeal shall be prepared and filed.
-/

/-!
## Choices made where the text is open

- P07: "at least 14 days prior": I count whole days between mailing and hearing, with exactly 14 enough. The text does not say whether the mailing day itself counts.
- P05/P06: scope is read as either condition being enough (party at notice of appeal, or a defendant's claim heard in small claims).
-/

/-!
## Points a checker marked as unclear or missing

- The earliest-available-time scheduling duty, the informality, the bans on discovery and jury trial, attorney participation (P02-P04) and Judicial Council rules (P08) are not modeled.
- noticeMailedDaysBeforeHearing counts whole days. How to count partial days relative to 'the time set for the hearing' cannot be expressed.
-/

namespace CaliforniaLaw.CCP.S116_770

/-- Facts about a superior court hearing on appeal from small claims (CCP 116.770). -/
structure Case where
  /-- The judicial officer hearing the appeal is the same one who heard the action in the small claims division (P01). -/
  sameJudicialOfficerAsSmallClaims : Bool := false
  /-- Whole days between the clerk mailing written notice of the hearing to the parties and the time set for the hearing (P07). -/
  noticeMailedDaysBeforeHearing : Nat := 0
  /-- The claimant was a party to the small claims action at the time the notice of appeal was filed (P05). -/
  wasPartyWhenNoticeOfAppealFiled : Bool := false
  /-- The claim in question is a defendant's claim that was heard in the small claims court (P06). -/
  isDefendantClaimHeardInSmallClaims : Bool := false
  deriving DecidableEq, Repr

/-- 1 if the hearing officer satisfies the requirement of a new hearing before a judicial officer other than the one who heard the small claims action, else 0 (P01). -/
/- "The appeal to the superior court shall consist of a new hearing before a judicial officer other than the judicial officer who heard the action in the small claims division." -/
def hearing_officer_valid (c : Case) : Nat :=
  if c.sameJudicialOfficerAsSmallClaims then 0 else 1

/-- 1 if the mailed notice gave at least 14 days before the hearing, else 0 (P07).
Does NOT cover whether the hearing was set at the earliest available time. -/
/- "shall mail written notice of the hearing to the parties at least 14 days prior to the time set for the hearing." Exactly 14 is enough. -/
def notice_sufficient (c : Case) : Nat :=
  if c.noticeMailedDaysBeforeHearing ≥ 14 then 1 else 0

/-- 1 if the claim falls within the scope of the appeal hearing (the claimant was a party when the notice of appeal was filed, or it is a defendant's claim heard in small claims), else 0 (P05-P06). -/
/- "The scope of the hearing shall include the claims of all parties who were parties to the small claims action at the time the notice of appeal was filed. The hearing shall include the claim of a defendant that was heard in the small claims court." -/
def claim_in_scope (c : Case) : Nat :=
  if c.wasPartyWhenNoticeOfAppealFiled ∨ c.isDefendantClaimHeardInSmallClaims then 1 else 0

#guard hearing_officer_valid ({} : Case) = 1
#guard hearing_officer_valid ({ sameJudicialOfficerAsSmallClaims := true } : Case) = 0
#guard notice_sufficient ({ noticeMailedDaysBeforeHearing := 14 } : Case) = 1
#guard notice_sufficient ({ noticeMailedDaysBeforeHearing := 13 } : Case) = 0
#guard notice_sufficient ({ noticeMailedDaysBeforeHearing := 15 } : Case) = 1
#guard notice_sufficient ({} : Case) = 0
#guard claim_in_scope ({} : Case) = 0
#guard claim_in_scope ({ wasPartyWhenNoticeOfAppealFiled := true } : Case) = 1
#guard claim_in_scope ({ isDefendantClaimHeardInSmallClaims := true } : Case) = 1
#guard claim_in_scope ({ wasPartyWhenNoticeOfAppealFiled := true, isDefendantClaimHeardInSmallClaims := true } : Case) = 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- different officer (P01): other than the small claims officer
#guard (hearing_officer_valid {} == 1)

-- same officer (P01): must be a different officer
#guard (hearing_officer_valid {sameJudicialOfficerAsSmallClaims := true} == 0)

-- same officer, other facts fine (P01): must be a different officer
#guard (hearing_officer_valid {sameJudicialOfficerAsSmallClaims := true, noticeMailedDaysBeforeHearing := 30, wasPartyWhenNoticeOfAppealFiled := true} == 0)

-- notice exactly 14 days (P07): at least 14 days
#guard (notice_sufficient {noticeMailedDaysBeforeHearing := 14} == 1)

-- notice 13 days (P07): under 14
#guard (notice_sufficient {noticeMailedDaysBeforeHearing := 13} == 0)

-- notice 15 days (P07): over 14
#guard (notice_sufficient {noticeMailedDaysBeforeHearing := 15} == 1)

-- notice 0 days (P07): under 14
#guard (notice_sufficient {} == 0)

-- notice 60 days (P07): over 14
#guard (notice_sufficient {noticeMailedDaysBeforeHearing := 60} == 1)

-- party claim in scope (P05): claims of all parties
#guard (claim_in_scope {wasPartyWhenNoticeOfAppealFiled := true} == 1)

-- defendant claim heard (P06): hearing shall include defendant claim heard
#guard (claim_in_scope {isDefendantClaimHeardInSmallClaims := true} == 1)

-- both (P05 P06): either suffices
#guard (claim_in_scope {wasPartyWhenNoticeOfAppealFiled := true, isDefendantClaimHeardInSmallClaims := true} == 1)

-- neither (P05 P06): not within scope
#guard (claim_in_scope {} == 0)

-- neither, same officer (P05 P06): scope does not depend on other facts
#guard (claim_in_scope {sameJudicialOfficerAsSmallClaims := true, noticeMailedDaysBeforeHearing := 20} == 0)

end CaliforniaLaw.CCP.S116_770
