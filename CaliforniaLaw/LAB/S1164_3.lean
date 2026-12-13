/-!
# Labor Code § 1164.3

Status: **passed**

## The law

Stats. 2023, Ch. 7, Sec. 17 (AB 113, 2023-24 session). In force from 2023-05-15.

**P01** (a) Either party, within seven days of the filing of the report by the mediator, may petition the board for review of the report.

**P02** The petitioning party shall, in the petition, specify the particular provisions of the mediator’s report for which it is seeking review by the board and shall specify the specific grounds authorizing review by the board.

**P03** The board, within 10 days of receipt of a petition, may accept for review those portions of the petition for which a prima facie case has been established that (1) a provision of the collective bargaining agreement set forth in the mediator’s report is unrelated to wages, hours, or other conditions of employment within the meaning of Section 1155.2, (2) a provision of the collective bargaining agreement set forth in the mediator’s report is based on clearly erroneous findings of
material fact, or (3) a provision of the collective bargaining agreement set forth in the mediator’s report is arbitrary or capricious in light of the mediator’s findings of fact.

**P04** (b) If it finds grounds exist to grant review within the meaning of subdivision (a), the board shall order the provisions of the report that are not the subject of the petition for review into effect as a final order of the board.

**P05** If the board does not accept a petition for review or no petition for review is filed, then the mediator’s report shall become a final order of the board.

**P06** (c) The board shall issue a decision concerning the petition and if it determines that a provision of the collective bargaining agreement contained in the mediator’s report violates the provisions of subdivision (a), it shall, within 21 days, issue an order requiring the mediator to modify the terms of the collective
bargaining agreement.

**P07** The mediator shall meet with the parties for additional mediation for a period not to exceed 30 days.

**P08** At the expiration of this mediation period, the mediator shall prepare a second report resolving any outstanding issues and that includes a statement of the entire economic value of the collective bargaining agreement as determined by stipulation of the parties or by the mediator.

**P09** The second report shall be filed with the board.

**P10** (d) Either party, within seven days of the filing of the mediator’s second report, may petition the board for a review of the mediator’s second report pursuant to the procedures specified in subdivision (a).

**P11** If no petition is filed, the mediator’s report shall take immediate effect as a final order of the board.

**P12** If a petition is filed, the board shall issue an order confirming the mediator’s report and order it into immediate effect, unless it finds that the report is subject to review for any of the grounds specified in subdivision (a), in which case the board
shall determine the issues and shall issue a final order of the board.

**P13** (e) Either party, within seven days of the filing of the report by the mediator, may petition the board to set aside the report if a prima facie case is established that any of the following have occurred: (1) the mediator’s report was procured by corruption, fraud, or other undue means, (2) there was corruption in the mediator, or (3) the rights of the petitioning party were substantially prejudiced by the misconduct of the mediator.

**P14** For the sole purpose of interpreting the terms of paragraphs (1), (2), and (3), case law that interprets similar terms used in Section 1286.2 of the Code of Civil Procedure shall apply.

**P15** If the board finds that any of these grounds exist, the board shall within 10 days vacate the report of the mediator and shall order the selection and appointment of a new mediator, and an additional mediation period of 30 days, pursuant to Section 1164.

**P16** (f) (1) Notwithstanding Section 1164.9, within 60 days after the order of the board takes effect, even if a party seeks to challenge, appeal, overturn, modify, or stay in any manner any order of the board under these provisions, either party or the board may file an action to enforce the order of the board, in the superior court for the County of Sacramento or in the county where either party’s principal place of business is located.

**P17** (2) To the extent that the board’s decision in Ace Tomato Co., Inc. (2012) 38 ALRB No. 8, states that a party cannot enforce a board order while an appeal or challenge to the board order in any form is pending, this section abrogates that decision.

**P18** During the pendency of any challenge, appeal, writ of review, or other action seeking to modify or overturn a board order, the parties shall be required to implement the terms of the
board’s order immediately upon issuance of the order.

**P19** (3) No final order of the board shall be stayed during any review under this chapter unless the court finds and states in its findings that (1) the appellant or petitioner has demonstrated, by clear and convincing evidence, that they will be irreparably harmed by the implementation of the board’s order, and (2) the appellant or petitioner has demonstrated, by clear and convincing evidence, a likelihood of success on appeal.

**P20** For purposes of this section, the court deciding the stay shall provide written findings and analysis supporting the decision to grant a stay.
-/

/-!
## Choices made where the text is open

- "Within 10 days of receipt ... may accept": if the board decides after 10 days, may it still accept? I read the 10 days as a limit on acceptance, per the header.
- Counting "within seven days of the filing": I read day 7 as in time (<= 7); the same for 10 days and 60 days (<= 60).
- Prima facie grounds are given as one set of three facts for the whole petition, though the text works "portion by portion" of the petition. The function says whether at least one ground exists.
- (c) refers to "violates the provisions of subdivision (a)", which is unclear as (a) lists grounds for review rather than rules; not modelled.
- The 60-day enforcement period runs from when the order "takes effect"; this may differ from the date the order is issued. The header gives days since effect.
- In (f)(3) the stay rule is a necessary condition only ("unless"); courtMayStay returns true when those conditions are met, though the court may still refuse. A person may check whether the function should be read as "may" only.
- (a) and (e) petitions for the first report and (d) for the second share the 7-day limit; the header uses a single daysReportToPetition field for both.
-/

/-!
## Points a checker marked as unclear or missing

- The code makes specifying provisions and grounds (P02) a precondition for the board to accept review. P02 is phrased as 'shall', so this is a fair reading.
- In courtMayStay, written findings (P20) are a condition for granting a stay. P19 requires the court to 'find and state in its findings', so this is fair.
- P04-P15 are not modeled: partial final orders, the report becoming final when no petition is filed or a petition is rejected, the 21-day modification order, the 30-day second mediation, review of the second report, and the set-aside grounds. Venue under P16 and the duty under P18 to implement immediately are also not modeled.
-/

namespace CaliforniaLaw.LAB.S1164_3

/-- Facts about a mediator's report under the board review process (LAB 1164.3). -/
structure Case where
  /-- Days from the filing of the mediator's report (or second report) to the filing of the party's petition for review (P01, P10) or petition to set aside (P13). -/
  daysReportToPetition : Nat := 0
  /-- A petition for review was actually filed (P01). -/
  petitionFiled : Bool := false
  /-- The petition specifies the particular provisions of the report for which review is sought (P02). -/
  specifiesProvisions : Bool := false
  /-- The petition specifies the specific grounds authorizing review (P02). -/
  specifiesGrounds : Bool := false
  /-- Days from the board's receipt of the petition to the board's decision whether to accept it (P03). -/
  daysBoardReceiptToDecision : Nat := 0
  /-- Prima facie case: a provision is unrelated to wages, hours, or other conditions of employment under Section 1155.2 (P03(1)). -/
  primaFacieUnrelated : Bool := false
  /-- Prima facie case: a provision is based on clearly erroneous findings of material fact (P03(2)). -/
  primaFacieClearlyErroneous : Bool := false
  /-- Prima facie case: a provision is arbitrary or capricious in light of the mediator's findings of fact (P03(3)). -/
  primaFacieArbitrary : Bool := false
  /-- Days elapsed since the board's order took effect, for an action to enforce it (P16). -/
  daysSinceOrderEffective : Nat := 0
  /-- The party seeking a stay has shown by clear and convincing evidence it will be irreparably harmed by implementation (P19(1)). -/
  irreparableHarmShown : Bool := false
  /-- The party seeking a stay has shown by clear and convincing evidence a likelihood of success on appeal (P19(2)). -/
  likelihoodOfSuccessShown : Bool := false
  /-- The court stated its findings in writing with supporting analysis (P19, P20). -/
  courtGaveWrittenFindings : Bool := false
  deriving DecidableEq, Repr

/-- Whether the board may accept the petition for review (P01-P03): petition timely (within 7 days of report filing), specifies provisions and grounds, board acts within 10 days of receipt, and at least one prima facie ground is shown. Does NOT cover set-aside petitions (P13) or the later outcome. -/
/- (a) "Either party, within seven days of the filing of the report by the mediator, may petition the
   board for review of the report. The petitioning party shall, in the petition, specify the
   particular provisions of the mediator's report for which it is seeking review ... and shall specify
   the specific grounds authorizing review by the board. The board, within 10 days of receipt of a
   petition, may accept for review those portions of the petition for which a prima facie case has
   been established that (1) a provision ... is unrelated to wages, hours, or other conditions of
   employment ..., (2) ... clearly erroneous findings of material fact, or (3) ... arbitrary or
   capricious in light of the mediator's findings of fact."
   Grounds (1) to (3) are alternatives ("or"); the timing, specification and 10-day conditions are all
   required. (d) applies the same procedure to a second report. -/
def boardMayAcceptReview (c : Case) : Bool :=
  decide (c.daysReportToPetition ≤ 7) && c.petitionFiled && c.specifiesProvisions &&
  c.specifiesGrounds && decide (c.daysBoardReceiptToDecision ≤ 10) &&
  (c.primaFacieUnrelated || c.primaFacieClearlyErroneous || c.primaFacieArbitrary)

/-- Whether an action to enforce the board's order is filed in time: within 60 days after the order takes effect (P16). Does NOT cover venue. -/
/- (f)(1) "within 60 days after the order of the board takes effect ... either party or the board may
   file an action to enforce the order of the board" -/
def enforcementTimely (c : Case) : Bool :=
  decide (c.daysSinceOrderEffective ≤ 60)

/-- Whether a court may stay a final board order (P19, P20): both clear-and-convincing showings made and written findings given. Does NOT cover whether the stay is wise otherwise. -/
/- (f)(3) "No final order of the board shall be stayed during any review under this chapter unless the
   court finds and states in its findings that (1) the appellant or petitioner has demonstrated, by
   clear and convincing evidence, that they will be irreparably harmed by the implementation of the
   board's order, and (2) the appellant or petitioner has demonstrated, by clear and convincing
   evidence, a likelihood of success on appeal."
   (f)(3) "the court deciding the stay shall provide written findings and analysis supporting the
   decision to grant a stay." Both (1) AND (2) are needed, plus written findings. -/
def courtMayStay (c : Case) : Bool :=
  c.irreparableHarmShown && c.likelihoodOfSuccessShown && c.courtGaveWrittenFindings

/- Tests -/
def reviewC : Case :=
  { daysReportToPetition := 7, petitionFiled := true, specifiesProvisions := true,
    specifiesGrounds := true, daysBoardReceiptToDecision := 10, primaFacieUnrelated := true }

#guard boardMayAcceptReview reviewC = true
#guard boardMayAcceptReview { reviewC with daysReportToPetition := 8 } = false
#guard boardMayAcceptReview { reviewC with daysReportToPetition := 6 } = true
#guard boardMayAcceptReview { reviewC with daysBoardReceiptToDecision := 11 } = false
#guard boardMayAcceptReview { reviewC with petitionFiled := false } = false
#guard boardMayAcceptReview { reviewC with specifiesProvisions := false } = false
#guard boardMayAcceptReview { reviewC with specifiesGrounds := false } = false
#guard boardMayAcceptReview { reviewC with primaFacieUnrelated := false } = false
#guard boardMayAcceptReview { reviewC with primaFacieUnrelated := false, primaFacieArbitrary := true } = true
#guard boardMayAcceptReview { reviewC with primaFacieUnrelated := false, primaFacieClearlyErroneous := true } = true
#guard enforcementTimely { daysSinceOrderEffective := 60 } = true
#guard enforcementTimely { daysSinceOrderEffective := 61 } = false
#guard enforcementTimely { daysSinceOrderEffective := 59 } = true
#guard enforcementTimely {} = true
#guard courtMayStay { irreparableHarmShown := true, likelihoodOfSuccessShown := true, courtGaveWrittenFindings := true } = true
#guard courtMayStay { irreparableHarmShown := true, likelihoodOfSuccessShown := true } = false
#guard courtMayStay { irreparableHarmShown := true, courtGaveWrittenFindings := true } = false
#guard courtMayStay { likelihoodOfSuccessShown := true, courtGaveWrittenFindings := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- petition on day 7, board day 10, unrelated ground (P01 P02 P03): within seven days and within 10 days, ground shown
#guard (boardMayAcceptReview {petitionFiled := true, daysReportToPetition := 7, specifiesProvisions := true, specifiesGrounds := true, daysBoardReceiptToDecision := 10, primaFacieUnrelated := true} == true)

-- petition on day 8 (P01): past seven days
#guard (boardMayAcceptReview {petitionFiled := true, daysReportToPetition := 8, specifiesProvisions := true, specifiesGrounds := true, daysBoardReceiptToDecision := 10, primaFacieUnrelated := true} == false)

-- petition on day 6 (P01 P03): within seven days
#guard (boardMayAcceptReview {petitionFiled := true, daysReportToPetition := 6, specifiesProvisions := true, specifiesGrounds := true, daysBoardReceiptToDecision := 5, primaFacieUnrelated := true} == true)

-- board acts on day 11 (P03): board must act within 10 days of receipt
#guard (boardMayAcceptReview {petitionFiled := true, daysReportToPetition := 3, specifiesProvisions := true, specifiesGrounds := true, daysBoardReceiptToDecision := 11, primaFacieUnrelated := true} == false)

-- board acts on day 9 (P03): within 10 days
#guard (boardMayAcceptReview {petitionFiled := true, daysReportToPetition := 3, specifiesProvisions := true, specifiesGrounds := true, daysBoardReceiptToDecision := 9, primaFacieUnrelated := true} == true)

-- no provisions specified (P02): petition shall specify provisions
#guard (boardMayAcceptReview {petitionFiled := true, daysReportToPetition := 3, specifiesProvisions := false, specifiesGrounds := true, daysBoardReceiptToDecision := 5, primaFacieUnrelated := true} == false)

-- no grounds specified (P02): petition shall specify grounds
#guard (boardMayAcceptReview {petitionFiled := true, daysReportToPetition := 3, specifiesProvisions := true, specifiesGrounds := false, daysBoardReceiptToDecision := 5, primaFacieUnrelated := true} == false)

-- no prima facie ground (P03): acceptance requires a prima facie case on one of three grounds
#guard (boardMayAcceptReview {petitionFiled := true, daysReportToPetition := 3, specifiesProvisions := true, specifiesGrounds := true, daysBoardReceiptToDecision := 5} == false)

-- clearly erroneous only (P03): ground (2)
#guard (boardMayAcceptReview {petitionFiled := true, daysReportToPetition := 0, specifiesProvisions := true, specifiesGrounds := true, daysBoardReceiptToDecision := 0, primaFacieClearlyErroneous := true} == true)

-- arbitrary only (P03): ground (3)
#guard (boardMayAcceptReview {petitionFiled := true, daysReportToPetition := 7, specifiesProvisions := true, specifiesGrounds := true, daysBoardReceiptToDecision := 10, primaFacieArbitrary := true} == true)

-- no petition filed (P01 P05): nothing to accept
#guard (boardMayAcceptReview {petitionFiled := false, daysReportToPetition := 3, specifiesProvisions := true, specifiesGrounds := true, daysBoardReceiptToDecision := 5, primaFacieUnrelated := true} == false)

-- late petition and late board (P01 P03): both limits missed
#guard (boardMayAcceptReview {petitionFiled := true, daysReportToPetition := 8, specifiesProvisions := true, specifiesGrounds := true, daysBoardReceiptToDecision := 11, primaFacieArbitrary := true} == false)

-- enforce on day 60 (P16): within 60 days
#guard (enforcementTimely {daysSinceOrderEffective := 60} == true)

-- enforce on day 61 (P16): past 60 days
#guard (enforcementTimely {daysSinceOrderEffective := 61} == false)

-- enforce on day 59 (P16): within 60 days
#guard (enforcementTimely {daysSinceOrderEffective := 59} == true)

-- stay with all showings (P19 P20): both showings and written findings
#guard (courtMayStay {irreparableHarmShown := true, likelihoodOfSuccessShown := true, courtGaveWrittenFindings := true} == true)

-- stay without harm showing (P19): needs irreparable harm
#guard (courtMayStay {irreparableHarmShown := false, likelihoodOfSuccessShown := true, courtGaveWrittenFindings := true} == false)

-- stay without likelihood showing (P19): needs likelihood of success
#guard (courtMayStay {irreparableHarmShown := true, likelihoodOfSuccessShown := false, courtGaveWrittenFindings := true} == false)

-- stay without written findings (P19 P20): court must find and state findings in writing
#guard (courtMayStay {irreparableHarmShown := true, likelihoodOfSuccessShown := true, courtGaveWrittenFindings := false} == false)

end CaliforniaLaw.LAB.S1164_3
