/-!
# Code of Civil Procedure § 116.570

Status: **passed**

## The law

Stats. 2002, Ch. 806, Sec. 5 (AB 3027, 2001-02 session). In force from 2003-01-01.

**P01** (a) Any party may submit a written request to postpone a hearing date for good cause.

**P02** (1) The written request may be made either by letter or on a form adopted or approved by the Judicial Council.

**P03** (2) The request shall be filed at least 10 days before the hearing date, unless the court determines that the requesting party has good cause to file the request at a later date.

**P04** (3) On the date of making the written request, the requesting party shall mail or personally deliver a copy to each of the other parties to the action.

**P05** (4) (A) If the court finds that the interests of justice would be served by postponing the hearing, the court shall postpone the hearing, and shall notify all parties by mail of the new hearing date, time, and place.

**P06** (B) On one occasion, upon the written request of a defendant guarantor, the court shall postpone the hearing for at least 30 days, and the court shall take this action without a hearing.

**P07** This subparagraph does not limit the discretion of the court to grant additional postponements under subparagraph (A).

**P08** (5) The court shall provide a prompt response by mail to any person
making a written request for postponement of a hearing date under this subdivision.

**P09** (b) If service of the claim and order upon the defendant is not completed within the number of days before the hearing date required by subdivision (b) of Section 116.340, and the defendant has not personally appeared and has not requested a postponement, the court shall postpone the hearing for at least 15 days.

**P10** If a postponement is ordered under this subdivision, the clerk shall promptly notify all parties by mail of the new hearing date, time, and place.

**P11** (c) This section does not limit the inherent power of the court to order postponements of hearings in appropriate circumstances.

**P12** (d) A fee of ten dollars ($10) shall be charged and collected for the filing of a request for postponement and rescheduling of a hearing date after
timely service pursuant to subdivision (b) of Section 116.340 has been made upon the defendant.
-/

/-!
## Choices made where the text is open

- Does the 10-day filing deadline (P03) condition the mandatory 30-day guarantor postponement (P06)? Plainest reading used: no, it is not a condition.
- Is the guarantor postponement still mandatory if the request was filed late without court-found good cause? Not modelled (same as above).
- Should the $10 fee (P12) apply only when a request was actually filed? The header defines it by timely service alone, so requestMade is not checked.
- What counts as "good cause" for a postponement (P01, P03)? Left to the court; not modelled.
- Should the 15-day and 30-day rules be read as "at least" values only (the court may order more)? Yes, used as minimums.
- Whether a defendant guarantor's request filed fewer than 10 days before the hearing without good cause still triggers the mandatory 30-day postponement.
- Whether the $10 fee is owed when no request has actually been made (requestMade false) but service was timely.
- A guarantor request (by a defendant) together with "defendant has not requested a postponement" for (b) is a contradictory set of facts in a one-defendant case; left out.
-/

/-!
## Points a checker marked as unclear or missing

- P06 vs P03 — the code does not make the 10-day filing deadline (or good cause for late filing) a condition of the guarantor's mandatory 30-day postponement. P06 says 'shall' with no cross-reference to P03, so this is a fair reading.
- P12 — postponementFeeCents returns 1000 whenever service was timely, even if requestMade is false. The function is read as 'the fee if a request is filed', so this is acceptable. Still, a case with no request at all reports a $10 fee.
- P05 — an interests-of-justice finding makes postponement mandatory but sets no minimum length. The code returns 0 minimum days for that case, which is consistent with the text.
- P12 — the fee applies only to a request filed after timely service 'has been made'. There is no fact for whether the request came before or after service, so a request filed before service, followed by timely service, would still be charged.
- P02, P04, P08, P10 — form of the request, copies to other parties, the court's response by mail, and notice to parties are not modeled.
-/

namespace CaliforniaLaw.CCP.S116_570

/-- Facts about one hearing date and one postponement situation. -/
structure Case where
  /-- A written request for postponement was made (by letter or approved form) (P01, P02). -/
  requestMade : Bool := false
  /-- Number of days before the hearing date that the request was filed (P03). -/
  requestFiledDaysBeforeHearing : Nat := 0
  /-- The court determined the requester has good cause to file later than 10 days before (P03). -/
  goodCauseForLateFiling : Bool := false
  /-- The court finds the interests of justice would be served by postponing (P05). -/
  interestsOfJusticeServed : Bool := false
  /-- The requesting party is a defendant guarantor (P06). -/
  requesterIsDefendantGuarantor : Bool := false
  /-- A guarantor postponement under (a)(4)(B) has already been granted in this case (P06: "on one occasion"). -/
  guarantorPostponementAlreadyGranted : Bool := false
  /-- Service of the claim and order on the defendant was completed within the number of days before hearing required by Section 116.340(b) (P09, P12). -/
  serviceCompletedTimely : Bool := false
  /-- The defendant has personally appeared (P09). -/
  defendantAppeared : Bool := false
  /-- The defendant has requested a postponement (P09). -/
  defendantRequestedPostponement : Bool := false
  deriving DecidableEq, Repr

/-- Minimum number of days the court is REQUIRED to postpone the hearing: 30 for a first written guarantor request (P06), 15 if service was not timely and defendant neither appeared nor requested postponement (P09); the larger if both apply; 0 if no mandatory postponement. Not covered: discretionary postponements (P05, P07, P11). -/
-- "On one occasion, upon the written request of a defendant guarantor, the court shall postpone the hearing for at least 30 days"
-- "If service of the claim and order upon the defendant is not completed within the number of days before the hearing date required by subdivision (b) of Section 116.340, and the defendant has not personally appeared and has not requested a postponement, the court shall postpone the hearing for at least 15 days."
-- Reading: the 10-day filing deadline of P03 is NOT made a condition of the guarantor postponement (see the open points above).
-- Both apply: the larger (30) governs.
def mandatoryPostponementMinDays (c : Case) : Nat :=
  let guarantor := c.requestMade && c.requesterIsDefendantGuarantor && !c.guarantorPostponementAlreadyGranted
  let lateService := !c.serviceCompletedTimely && !c.defendantAppeared && !c.defendantRequestedPostponement
  max (if guarantor then 30 else 0) (if lateService then 15 else 0)

/-- Fee in cents charged for filing a request for postponement and rescheduling: 1000 if timely service under Section 116.340(b) has been made on the defendant, else 0 (P12). Not covered: other fees or waivers. -/
-- "A fee of ten dollars ($10) shall be charged and collected for the filing of a request for postponement and rescheduling of a hearing date after timely service pursuant to subdivision (b) of Section 116.340 has been made upon the defendant."
-- Follows the header literally: depends only on timely service (not on requestMade).
def postponementFeeCents (c : Case) : Nat :=
  if c.serviceCompletedTimely then 1000 else 0

#guard mandatoryPostponementMinDays {} = 15
#guard mandatoryPostponementMinDays { serviceCompletedTimely := true } = 0
#guard mandatoryPostponementMinDays { requestMade := true, requesterIsDefendantGuarantor := true, serviceCompletedTimely := true } = 30
#guard mandatoryPostponementMinDays { requestMade := true, requesterIsDefendantGuarantor := true, guarantorPostponementAlreadyGranted := true, serviceCompletedTimely := true } = 0
#guard mandatoryPostponementMinDays { requestMade := true, requesterIsDefendantGuarantor := true } = 30
#guard mandatoryPostponementMinDays { requesterIsDefendantGuarantor := true, serviceCompletedTimely := true } = 0
#guard mandatoryPostponementMinDays { defendantAppeared := true } = 0
#guard mandatoryPostponementMinDays { defendantRequestedPostponement := true } = 0
#guard mandatoryPostponementMinDays { requestMade := true, requesterIsDefendantGuarantor := true, guarantorPostponementAlreadyGranted := true } = 15
#guard postponementFeeCents { serviceCompletedTimely := true } = 1000
#guard postponementFeeCents {} = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- first guarantor request, 10 days (P03 P06): on one occasion the court shall postpone at least 30 days
#guard (mandatoryPostponementMinDays {requestMade := true, requestFiledDaysBeforeHearing := 10, requesterIsDefendantGuarantor := true, serviceCompletedTimely := true} == 30)

-- first guarantor request, 20 days (P06): guarantor postponement
#guard (mandatoryPostponementMinDays {requestMade := true, requestFiledDaysBeforeHearing := 20, requesterIsDefendantGuarantor := true, serviceCompletedTimely := true} == 30)

-- second guarantor request (P06 P07): mandatory only on one occasion
#guard (mandatoryPostponementMinDays {requestMade := true, requestFiledDaysBeforeHearing := 20, requesterIsDefendantGuarantor := true, guarantorPostponementAlreadyGranted := true, serviceCompletedTimely := true} == 0)

-- guarantor flag but no request (P06): requires written request
#guard (mandatoryPostponementMinDays {requestMade := false, requesterIsDefendantGuarantor := true, serviceCompletedTimely := true} == 0)

-- non-guarantor request, timely service (P01 P06): no mandatory postponement for ordinary requester
#guard (mandatoryPostponementMinDays {requestMade := true, requestFiledDaysBeforeHearing := 20, serviceCompletedTimely := true} == 0)

-- late service, no appearance, no request (P09): court shall postpone at least 15 days
#guard (mandatoryPostponementMinDays {serviceCompletedTimely := false} == 15)

-- late service, defendant appeared (P09): defendant personally appeared
#guard (mandatoryPostponementMinDays {serviceCompletedTimely := false, defendantAppeared := true} == 0)

-- late service, defendant requested postponement (P09): defendant requested postponement
#guard (mandatoryPostponementMinDays {serviceCompletedTimely := false, defendantRequestedPostponement := true} == 0)

-- timely service, nothing else (P09): no trigger
#guard (mandatoryPostponementMinDays {serviceCompletedTimely := true} == 0)

-- late service plus guarantor request (P06 P09): guarantor rule gives 30; (b) blocked by defendant's request
#guard (mandatoryPostponementMinDays {requestMade := true, requestFiledDaysBeforeHearing := 15, requesterIsDefendantGuarantor := true, serviceCompletedTimely := false, defendantRequestedPostponement := true} == 30)

-- late service, guarantor already used (P06 P09): neither mandatory rule applies
#guard (mandatoryPostponementMinDays {requestMade := true, requestFiledDaysBeforeHearing := 15, requesterIsDefendantGuarantor := true, guarantorPostponementAlreadyGranted := true, serviceCompletedTimely := false, defendantRequestedPostponement := true} == 0)

-- late service, appeared and requested (P09): (b) does not apply
#guard (mandatoryPostponementMinDays {serviceCompletedTimely := false, defendantAppeared := true, defendantRequestedPostponement := true} == 0)

-- fee after timely service (P12): $10 fee after timely service
#guard (postponementFeeCents {requestMade := true, requestFiledDaysBeforeHearing := 20, serviceCompletedTimely := true} == 1000)

-- no fee before timely service (P12): fee only after timely service
#guard (postponementFeeCents {requestMade := true, requestFiledDaysBeforeHearing := 20, serviceCompletedTimely := false} == 0)

-- fee for guarantor request after timely service (P06 P12): fee rule has no guarantor exception
#guard (postponementFeeCents {requestMade := true, requestFiledDaysBeforeHearing := 20, requesterIsDefendantGuarantor := true, serviceCompletedTimely := true} == 1000)

-- fee for late request with good cause (P03 P12): fee depends only on timely service
#guard (postponementFeeCents {requestMade := true, requestFiledDaysBeforeHearing := 3, goodCauseForLateFiling := true, serviceCompletedTimely := true} == 1000)

end CaliforniaLaw.CCP.S116_570
