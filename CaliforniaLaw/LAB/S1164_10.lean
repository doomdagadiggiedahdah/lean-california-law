/-!
# Labor Code § 1164.10

Status: **passed**

## The law

Stats. 2018, Ch. 718, Sec. 3 (AB 2751, 2017-18 session). In force from 2019-01-01.

**P01** (a) At the conclusion of any review proceedings commenced under this chapter in which the board’s order is affirmed, and the terms set forth in the board’s order are not implemented or effective, the agricultural employer and the labor organization shall immediately implement the board’s order if the order has not already been implemented.

**P02** (b) If a collective bargaining agreement in a mediator’s report adopted as a final board order includes a duration provision setting a term for the agreement that has since expired during the course of any review proceedings, or other provisions that have become outdated or otherwise moot as a result of the passage of time during the course of review proceedings, either the agricultural employer or labor
organization may file a request with the board for referral to mandatory mediation and conciliation with the original mediator that decided the disputed issues for purposes of updating those specific provisions.

**P03** If that mediator is unavailable, the parties may agree to another mediator or the board shall request a list of mediators in accordance with subdivision (b) of Section 1164, and the parties shall be required to select a mediator within 48 hours of receipt of the mediator list, exclusive of weekends or holidays.

**P04** Any request for referral to mediation shall be filed within 15 days after any judicial review proceedings become final.

**P05** Any supplemental mandatory mediation and conciliation proceedings provided for in this section shall not extend to any other issues.

**P06** (c) Mandatory mediation and conciliation proceedings ordered by the board under subdivision (b) shall be in accordance with the provisions of this chapter, as applicable, except as
provided in this subdivision.

**P07** The mediation under this section shall be scheduled within seven days of the selection or reselection of the mediator.

**P08** For purposes of complying with this seven-day period, the mediation may occur by telephone if so ordered by the mediator and the parties may submit their written positions and evidence electronically to the mediator.

**P09** The mediator shall have 10 days to issue an order on the issues in dispute.

**P10** The review provisions contained in Sections 1164.3 and 1164.5 shall apply.
-/

/-!
## Choices made where the text is open

- "Within 15 days after" judicial review becomes final: I allow day 15 and apply no lower limit (a request filed before review is final is allowed). Confirm, or say early filing is not allowed.
- The 15-day and seven-day periods are read as calendar days; day 15 and day 7 are in time. Confirm.
- "Within seven days of the selection or reselection" is read as mediatorSelectedDay + 7, inclusive.
- The list of facts has no flag that the board's order was affirmed on review (P01) or that the request was made by the employer or the labor organization (P02); I assume the caller only supplies cases where that holds.
- Not modelled because the list of facts has no facts for them: the 48-hour mediator selection (P03), the 10-day order period (P09), and the telephone option (P08).
- Request filed on the same day judicial review becomes final, or before it becomes final: whether that is "within 15 days after".
-/

/-!
## Points a checker marked as unclear or missing

- 'within 15 days after any judicial review proceedings become final'. The code sets no lower bound, so a request filed before finality is allowed. That is a fair reading.
-/

namespace CaliforniaLaw.LAB.S1164_10

/-- Facts about supplemental mediation after review proceedings (LAB 1164.10). Days are counted as calendar-day numbers on one common scale. -/
structure Case where
  /-- The collective bargaining agreement is in a mediator's report adopted as a final board order (P02). -/
  agreementFromAdoptedMediatorReport : Bool := false
  /-- The agreement's duration term expired during review proceedings (P02). -/
  durationExpiredDuringReview : Bool := false
  /-- Other provisions became outdated or moot through passage of time during review (P02). -/
  provisionsOutdatedDuringReview : Bool := false
  /-- Day number on which judicial review proceedings became final (P04). -/
  judicialReviewFinalDay : Nat := 0
  /-- Day number on which the mediator was selected or reselected (P07). -/
  mediatorSelectedDay : Nat := 0
  /-- Day number on which the request for referral was filed with the board (P04). -/
  requestFiledDay : Nat := 0
  deriving DecidableEq, Repr

/-- True if either party may request referral to mandatory mediation under (b): the agreement's term expired or provisions became outdated or moot during review, and the request was filed no later than 15 days after judicial review became final. Does NOT cover the mediation itself. -/
/-
(b) "If a collective bargaining agreement in a mediator's report adopted as a final board order
includes a duration provision setting a term for the agreement that has since expired during the
course of any review proceedings, or other provisions that have become outdated or otherwise moot
as a result of the passage of time during the course of review proceedings, either the agricultural
employer or labor organization may file a request with the board for referral to mandatory
mediation ..."
"Any request for referral to mediation shall be filed within 15 days after any judicial review
proceedings become final."
Reading: day 15 after is in time; no lower limit is applied (listed in the open points above).
-/
def requestAllowed (c : Case) : Bool :=
  c.agreementFromAdoptedMediatorReport &&
  (c.durationExpiredDuringReview || c.provisionsOutdatedDuringReview) &&
  decide (c.requestFiledDay ≤ c.judicialReviewFinalDay + 15)

/-- Last day number by which the mediation must be scheduled: 7 days after the mediator is selected or reselected (P07). -/
/-
(c) "The mediation under this section shall be scheduled within seven days of the selection or
reselection of the mediator."
Reading: seven calendar days, so the last day is mediatorSelectedDay + 7.
-/
def mediationScheduleDeadlineDay (c : Case) : Nat :=
  c.mediatorSelectedDay + 7

def eligible : Case :=
  { agreementFromAdoptedMediatorReport := true, durationExpiredDuringReview := true, judicialReviewFinalDay := 100 }

#guard requestAllowed ({} : Case) == false
#guard requestAllowed { eligible with requestFiledDay := 115 } == true
#guard requestAllowed { eligible with requestFiledDay := 116 } == false
#guard requestAllowed { eligible with requestFiledDay := 114 } == true
#guard requestAllowed { eligible with requestFiledDay := 100 } == true
#guard requestAllowed { eligible with agreementFromAdoptedMediatorReport := false, requestFiledDay := 100 } == false
#guard requestAllowed { eligible with durationExpiredDuringReview := false, provisionsOutdatedDuringReview := true, requestFiledDay := 100 } == true
#guard requestAllowed { eligible with durationExpiredDuringReview := false, requestFiledDay := 100 } == false
#guard mediationScheduleDeadlineDay ({ mediatorSelectedDay := 50 } : Case) == 57
#guard mediationScheduleDeadlineDay ({} : Case) == 7

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- expired term, filed day 15 (P02 P04): within 15 days
#guard (requestAllowed {agreementFromAdoptedMediatorReport := true, durationExpiredDuringReview := true, judicialReviewFinalDay := 100, requestFiledDay := 115} == true)

-- expired term, filed day 16 (P04): more than 15 days
#guard (requestAllowed {agreementFromAdoptedMediatorReport := true, durationExpiredDuringReview := true, judicialReviewFinalDay := 100, requestFiledDay := 116} == false)

-- expired term, filed day 14 (P04): within 15 days
#guard (requestAllowed {agreementFromAdoptedMediatorReport := true, durationExpiredDuringReview := true, judicialReviewFinalDay := 100, requestFiledDay := 114} == true)

-- expired term, filed day 1 (P04): within 15 days
#guard (requestAllowed {agreementFromAdoptedMediatorReport := true, durationExpiredDuringReview := true, judicialReviewFinalDay := 100, requestFiledDay := 101} == true)

-- outdated provisions only (P02): outdated or moot provisions qualify
#guard (requestAllowed {agreementFromAdoptedMediatorReport := true, provisionsOutdatedDuringReview := true, judicialReviewFinalDay := 100, requestFiledDay := 110} == true)

-- both expired and outdated (P02): qualifies
#guard (requestAllowed {agreementFromAdoptedMediatorReport := true, durationExpiredDuringReview := true, provisionsOutdatedDuringReview := true, judicialReviewFinalDay := 100, requestFiledDay := 115} == true)

-- nothing expired or outdated (P02): no provision needs updating
#guard (requestAllowed {agreementFromAdoptedMediatorReport := true, judicialReviewFinalDay := 100, requestFiledDay := 110} == false)

-- not from adopted mediator report (P02): (b) covers agreements in a mediator's report adopted as final board order
#guard (requestAllowed {agreementFromAdoptedMediatorReport := false, durationExpiredDuringReview := true, judicialReviewFinalDay := 100, requestFiledDay := 110} == false)

-- outdated, filed day 20 (P04): late
#guard (requestAllowed {agreementFromAdoptedMediatorReport := true, provisionsOutdatedDuringReview := true, judicialReviewFinalDay := 100, requestFiledDay := 120} == false)

-- schedule 7 days after selection (P07): 20 + 7
#guard (mediationScheduleDeadlineDay {mediatorSelectedDay := 20} == 27)

-- schedule from day 0 (P07): 0 + 7
#guard (mediationScheduleDeadlineDay {mediatorSelectedDay := 0} == 7)

-- schedule ignores other dates (P07): runs from selection
#guard (mediationScheduleDeadlineDay {mediatorSelectedDay := 130, judicialReviewFinalDay := 100, requestFiledDay := 110} == 137)

end CaliforniaLaw.LAB.S1164_10
