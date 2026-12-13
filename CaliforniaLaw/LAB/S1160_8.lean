/-!
# Labor Code § 1160.8

Status: **passed**

## The law

Stats. 1975, 3 Ex. Sess., Ch. 1. In force from between 1975-01-01 and 1977-01-01 (exact day not in files).

**P01** Any person aggrieved by the final order of the board granting or denying in whole or in part the relief sought may obtain a review of such order in the court of appeal having jurisdiction over the county wherein the unfair labor practice in question was alleged to have been engaged in, or wherein such person resides or transacts business, by filing in such court a written petition requesting that the order of the board be modified or set aside.

**P02** Such petition shall be filed with the court within 30 days from the date of the issuance of the board’s order.

**P03** Upon the filing of such petition, the court shall cause notice to be served upon the board and thereupon shall have jurisdiction of the proceeding.

**P04** The board shall file in the court the record of the proceeding, certified by the board within 10 days after the clerk’s notice unless such time is extended by the court for good cause shown.

**P05** The court shall have jurisdiction to grant to the board such temporary relief or restraining order it deems just and proper and in like manner to make and enter a decree enforcing, modifying and enforcing as so modified, or setting aside in whole or in part, the order of the board.

**P06** The findings of the board with respect to questions of fact if supported by substantial evidence on the record considered as a whole shall in like manner be conclusive.

**P07** An order directing an election shall not be stayed pending review, but such order may be reviewed as provided in Section 1158.

**P08** If the time for review of the board order has lapsed, and the person has not voluntarily complied with the board’s order, the board may apply to the superior court in any county in which the unfair labor practice occurred or wherein such person resides or transacts business for enforcement of its order.

**P09** If after hearing, the court determines that the order was issued pursuant to procedures established by the board and that the person refuses to comply with the order, the court shall enforce such order by writ of injunction or other proper process.

**P10** The court shall not review the merits of the order.
-/

/-!
## Choices made where the text is open

- How are the 30 days counted: is the issuance day day 0? I assumed daysSinceOrderIssued of 30 is still in time, and 31 means review time has lapsed.
- P08 does not say the order must be a final order for enforcement. I did not require it, following the header.
- P09 says "after hearing". I did not model a hearing or the board's application as a condition of courtMustEnforce.
- If the court extends the record deadline, I take the extended number as the total days allowed, even if it were below 10.
- Is the enforcement county rule on the board's application the only venue limit? I assumed so.
- An "extension" to fewer than 10 days (e.g. some 5) is not really an extension; result left out.
- Whether courtMustEnforce also depends on the board's application conditions in P08 (e.g. if days since issuance are 30 or fewer); left out.
-/

/-!
## Points a checker marked as unclear or missing

- P01/P02 - a single daysSinceOrderIssued field serves both the petition deadline (day 30 is in time) and the enforcement application (more than 30 days). This is consistent with P02/P08.
- P08 - boardMayApplyForEnforcement treats the 'time for review' as lapsed once more than 30 days have passed. No fact records whether a timely petition for review was filed and is still pending. If review is pending, it is arguable that the time for review has not 'lapsed' in the sense of review being over.
-/

namespace CaliforniaLaw.LAB.S1160_8

/-- Facts about a board order and a court proceeding concerning it. -/
structure Case where
  /-- The order is a final order of the board (P01). -/
  isFinalOrder : Bool := false
  /-- The order grants or denies, in whole or in part, the relief sought (P01). -/
  grantsOrDeniesRelief : Bool := false
  /-- The person is aggrieved by the order (P01). -/
  personAggrieved : Bool := false
  /-- The court is a court of appeal for the county where the unfair labor practice was alleged to have occurred, or where the person resides or transacts business (P01). -/
  courtInProperCountyForReview : Bool := false
  /-- A written petition asks that the order be modified or set aside (P01). -/
  petitionIsWrittenRequestToModifyOrSetAside : Bool := false
  /-- Whole days from the issuance of the board's order to the filing of the petition or the board's application, as relevant (P02, P08). -/
  daysSinceOrderIssued : Nat := 0
  /-- The person has voluntarily complied with the order (P08). -/
  voluntarilyComplied : Bool := false
  /-- The superior court is in a county where the unfair labor practice occurred or where the person resides or transacts business (P08). -/
  superiorCourtInProperCounty : Bool := false
  /-- The order was issued pursuant to procedures established by the board (P09). -/
  issuedPerBoardProcedures : Bool := false
  /-- The person refuses to comply with the order (P09). -/
  personRefusesToComply : Bool := false
  /-- If the court extended the board's time to file the record for good cause, the total number of days after the clerk's notice now allowed; none if not extended (P04). -/
  extendedRecordDays : Option Nat := none
  deriving DecidableEq, Repr

/-- True if the person may obtain review by filing the petition in the court of appeal: all of P01's conditions hold and the petition is filed within 30 days of issuance (P02). Does not cover the outcome of review. -/
-- P01: "Any person aggrieved by the final order of the board granting or denying in whole or in part
-- the relief sought may obtain a review of such order in the court of appeal having jurisdiction over
-- the county wherein the unfair labor practice ... or wherein such person resides or transacts
-- business, by filing in such court a written petition requesting that the order of the board be
-- modified or set aside."
-- P02: "Such petition shall be filed with the court within 30 days from the date of the issuance of
-- the board's order." Day 30 is in time; day 31 is not.
def mayPetitionForReview (c : Case) : Bool :=
  c.isFinalOrder && c.grantsOrDeniesRelief && c.personAggrieved
    && c.courtInProperCountyForReview && c.petitionIsWrittenRequestToModifyOrSetAside
    && decide (c.daysSinceOrderIssued ≤ 30)

/-- True if the board may apply to the superior court to enforce its order: the time for review has lapsed (over 30 days since issuance), the person has not voluntarily complied, and the county is proper (P08). -/
-- P08: "If the time for review of the board order has lapsed, and the person has not voluntarily
-- complied with the board's order, the board may apply to the superior court in any county in which
-- the unfair labor practice occurred or wherein such person resides or transacts business for
-- enforcement of its order."
def boardMayApplyForEnforcement (c : Case) : Bool :=
  decide (c.daysSinceOrderIssued > 30) && !c.voluntarilyComplied && c.superiorCourtInProperCounty

/-- True if the superior court must enforce the order by writ of injunction or other proper process: the order was issued pursuant to board procedures and the person refuses to comply (P09). The court does not review the merits (P10). -/
-- P09: "If after hearing, the court determines that the order was issued pursuant to procedures
-- established by the board and that the person refuses to comply with the order, the court shall
-- enforce such order by writ of injunction or other proper process."
-- P10: "The court shall not review the merits of the order." So no merits fact is consulted.
def courtMustEnforce (c : Case) : Bool :=
  c.issuedPerBoardProcedures && c.personRefusesToComply

/-- Number of days after the clerk's notice within which the board must file the certified record: 10, or the extended number if the court extended it for good cause (P04). -/
-- P04: "The board shall file in the court the record of the proceeding, certified by the board within
-- 10 days after the clerk's notice unless such time is extended by the court for good cause shown."
def recordFilingDays (c : Case) : Nat :=
  match c.extendedRecordDays with
  | some n => n
  | none => 10

def okReview : Case :=
  { isFinalOrder := true, grantsOrDeniesRelief := true, personAggrieved := true,
    courtInProperCountyForReview := true, petitionIsWrittenRequestToModifyOrSetAside := true }

#guard mayPetitionForReview okReview = true
#guard mayPetitionForReview { okReview with daysSinceOrderIssued := 30 } = true
#guard mayPetitionForReview { okReview with daysSinceOrderIssued := 31 } = false
#guard mayPetitionForReview { okReview with daysSinceOrderIssued := 29 } = true
#guard mayPetitionForReview { okReview with personAggrieved := false } = false
#guard mayPetitionForReview { okReview with isFinalOrder := false } = false
#guard boardMayApplyForEnforcement { daysSinceOrderIssued := 31, superiorCourtInProperCounty := true } = true
#guard boardMayApplyForEnforcement { daysSinceOrderIssued := 30, superiorCourtInProperCounty := true } = false
#guard boardMayApplyForEnforcement { daysSinceOrderIssued := 31, superiorCourtInProperCounty := true, voluntarilyComplied := true } = false
#guard boardMayApplyForEnforcement { daysSinceOrderIssued := 31, superiorCourtInProperCounty := false } = false
#guard courtMustEnforce { issuedPerBoardProcedures := true, personRefusesToComply := true } = true
#guard courtMustEnforce { issuedPerBoardProcedures := true, personRefusesToComply := false } = false
#guard courtMustEnforce { issuedPerBoardProcedures := false, personRefusesToComply := true } = false
#guard recordFilingDays {} = 10
#guard recordFilingDays { extendedRecordDays := some 25 } = 25

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- petition on day 30 (P01 P02): within 30 days includes day 30
#guard (mayPetitionForReview {isFinalOrder := true, grantsOrDeniesRelief := true, personAggrieved := true, courtInProperCountyForReview := true, petitionIsWrittenRequestToModifyOrSetAside := true, daysSinceOrderIssued := 30} == true)

-- petition on day 31 (P02): beyond 30 days
#guard (mayPetitionForReview {isFinalOrder := true, grantsOrDeniesRelief := true, personAggrieved := true, courtInProperCountyForReview := true, petitionIsWrittenRequestToModifyOrSetAside := true, daysSinceOrderIssued := 31} == false)

-- petition on day 29 (P02): within 30 days
#guard (mayPetitionForReview {isFinalOrder := true, grantsOrDeniesRelief := true, personAggrieved := true, courtInProperCountyForReview := true, petitionIsWrittenRequestToModifyOrSetAside := true, daysSinceOrderIssued := 29} == true)

-- petition same day (P02): within 30 days
#guard (mayPetitionForReview {isFinalOrder := true, grantsOrDeniesRelief := true, personAggrieved := true, courtInProperCountyForReview := true, petitionIsWrittenRequestToModifyOrSetAside := true, daysSinceOrderIssued := 0} == true)

-- order not final (P01): P01 requires a final order
#guard (mayPetitionForReview {isFinalOrder := false, grantsOrDeniesRelief := true, personAggrieved := true, courtInProperCountyForReview := true, petitionIsWrittenRequestToModifyOrSetAside := true, daysSinceOrderIssued := 10} == false)

-- order does not grant or deny relief (P01): P01 requires an order granting or denying relief
#guard (mayPetitionForReview {isFinalOrder := true, grantsOrDeniesRelief := false, personAggrieved := true, courtInProperCountyForReview := true, petitionIsWrittenRequestToModifyOrSetAside := true, daysSinceOrderIssued := 10} == false)

-- person not aggrieved (P01): P01 requires an aggrieved person
#guard (mayPetitionForReview {isFinalOrder := true, grantsOrDeniesRelief := true, personAggrieved := false, courtInProperCountyForReview := true, petitionIsWrittenRequestToModifyOrSetAside := true, daysSinceOrderIssued := 10} == false)

-- wrong court of appeal (P01): P01 requires the court of appeal for the proper county
#guard (mayPetitionForReview {isFinalOrder := true, grantsOrDeniesRelief := true, personAggrieved := true, courtInProperCountyForReview := false, petitionIsWrittenRequestToModifyOrSetAside := true, daysSinceOrderIssued := 10} == false)

-- no written petition to modify or set aside (P01): P01 requires a written petition
#guard (mayPetitionForReview {isFinalOrder := true, grantsOrDeniesRelief := true, personAggrieved := true, courtInProperCountyForReview := true, petitionIsWrittenRequestToModifyOrSetAside := false, daysSinceOrderIssued := 10} == false)

-- board applies on day 31 (P08): review time lapsed, no compliance, proper county
#guard (boardMayApplyForEnforcement {daysSinceOrderIssued := 31, voluntarilyComplied := false, superiorCourtInProperCounty := true} == true)

-- board applies on day 30 (P02 P08): review time has not yet lapsed on day 30
#guard (boardMayApplyForEnforcement {daysSinceOrderIssued := 30, voluntarilyComplied := false, superiorCourtInProperCounty := true} == false)

-- person complied (P08): P08 requires no voluntary compliance
#guard (boardMayApplyForEnforcement {daysSinceOrderIssued := 60, voluntarilyComplied := true, superiorCourtInProperCounty := true} == false)

-- wrong superior court county (P08): P08 requires a proper county
#guard (boardMayApplyForEnforcement {daysSinceOrderIssued := 60, voluntarilyComplied := false, superiorCourtInProperCounty := false} == false)

-- court must enforce (P09): issued per procedures and person refuses
#guard (courtMustEnforce {daysSinceOrderIssued := 31, voluntarilyComplied := false, superiorCourtInProperCounty := true, issuedPerBoardProcedures := true, personRefusesToComply := true} == true)

-- order not per board procedures (P09): P09 requires procedures followed
#guard (courtMustEnforce {daysSinceOrderIssued := 31, voluntarilyComplied := false, superiorCourtInProperCounty := true, issuedPerBoardProcedures := false, personRefusesToComply := true} == false)

-- person does not refuse (P09): P09 requires refusal to comply
#guard (courtMustEnforce {daysSinceOrderIssued := 31, voluntarilyComplied := false, superiorCourtInProperCounty := true, issuedPerBoardProcedures := true, personRefusesToComply := false} == false)

-- record days, no extension (P04): 10 days after the clerk's notice
#guard (recordFilingDays {} == 10)

-- record days, extended to 20 (P04): court extended for good cause
#guard (recordFilingDays {extendedRecordDays := some 20} == 20)

end CaliforniaLaw.LAB.S1160_8
