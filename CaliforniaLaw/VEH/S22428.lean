/-!
# Vehicle Code § 22428

Status: **passed**

## The law

Stats. 2023, Ch. 808, Sec. 4 (AB 645, 2023-24 session). In force from 2024-01-01.

**P01** (a) Within 30 days after personal delivery or mailing of the final decision described in subdivision (c) of Section 22427, the contestant may seek review by filing an appeal to the superior court, where the case shall be heard de novo, except that the contents of the processing agency’s file in the case on appeal shall be lodged by the designated agency at the designated agency’s expense and be received into evidence.

**P02** A copy of the notice of violation shall be admitted into evidence as prima facie evidence of the facts stated in the notice.

**P03** A copy of the
notice of appeal shall be served in person or by certified first-class mail with return receipt upon the processing agency by the appellant.

**P04** For purposes of computing the 30-day period, Section 1013 of the Code of Civil Procedure shall be applicable.

**P05** A proceeding under this subdivision is a limited civil case.

**P06** (b) The fee for filing the notice of appeal shall be as provided in Section 70615 of the Government Code.

**P07** Upon receipt of the notice of appeal, the designated jurisdiction shall lodge its administrative record for the case with the court within 15 calendar days.

**P08** The court shall notify the appellant of the appearance date by mail or personal delivery.

**P09** The court shall retain the fee under Section 70615 of the Government Code regardless of the outcome of the appeal.

**P10** If the appellant prevails, this fee and any payment of the civil penalty shall be promptly refunded by the issuing agency in accordance with the judgment of the court.

**P11** (c) The conduct of the hearing on appeal under this section is a subordinate judicial duty that may be performed by
a commissioner or other subordinate judicial officer at the direction of the presiding judge of the court.

**P12** (d) If a notice of appeal of the examiner’s decision is not filed within the period set forth in subdivision (a), the decision shall be deemed final.

**P13** (e) If the civil penalty has not been paid and the final decision is adverse to the appellant, the processing agency may, promptly after the decision becomes final, proceed to collect the civil penalty under Section 22426.
-/

/-!
## Choices made where the text is open

- P01/P12: I treat the 30-day period as still open on day 30 (plus extension) and closed on day 31. Confirm how the last day is counted.
- decisionFinal relies on appealStatus only. If appealFiledAfterDays is later than the deadline but appealStatus says filed, the header says that cannot happen; a late appeal is not handled.
- P13: "promptly after" the decision becomes final is not given a time limit.
- P01: the header has no field for when the court decides, so a decided appeal makes the decision final whatever daysElapsed is.
- Whether a superior court decision on a timely appeal (filedAndDecided) is "final" for P13 at once: the section does not say when the court's decision becomes final.
-/

/-!
## Points a checker marked as unclear or missing

- a decided appeal is treated as immediately final. The section does not address finality of the court's judgment.
- appealFiledAfterDays is never read. Timeliness depends on the caller setting appealStatus consistently. A late-filed appeal must be entered as notFiled for P12 to work.
- P06-P11 (fees, refund on prevailing, lodging the record within 15 days, notice of appearance date, subordinate judicial officer) are not modeled.
-/

namespace CaliforniaLaw.VEH.S22428

/-- State of any appeal filed to superior court. -/
inductive AppealStatus where
  /-- No appeal was filed. -/
  | notFiled
  /-- An appeal was filed within the period and the court has not yet decided it. -/
  | filedNotDecided
  /-- An appeal was filed within the period and the court has decided it. -/
  | filedAndDecided
  deriving DecidableEq, Repr

/-- Facts about an appeal of a parking-penalty administrative decision to superior court (Veh. Code 22428). -/
structure Case where
  /-- Extra calendar days added by Code of Civil Procedure 1013 for the way the decision was delivered (0 if personally delivered or none applies). Unit: days. The caller supplies this; it is the only source of mailing extension (P04). -/
  extensionDays : Nat := 0
  /-- Days from personal delivery or mailing of the final decision until the notice of appeal was filed; none if never filed. Unit: days (P01). -/
  appealFiledAfterDays : Option Nat := none
  /-- Status of the appeal; filedNotDecided/filedAndDecided apply only to an appeal filed within the period (P01, P12). -/
  appealStatus : AppealStatus := AppealStatus.notFiled
  /-- Days elapsed since delivery or mailing as of the moment asked about. Unit: days (P12). -/
  daysElapsed : Nat := 0
  /-- The civil penalty has been paid (P13). -/
  penaltyPaid : Bool := false
  /-- The decision is adverse to the contestant/appellant: the examiner's decision if it lapsed, or the court's decision if appealed (P13). -/
  decisionAdverse : Bool := false
  deriving DecidableEq, Repr

/-- Last day (counted from delivery or mailing) on which the notice of appeal may be filed: 30 plus extensionDays. Unit: days (P01, P04). -/
/- "Within 30 days after personal delivery or mailing ... For purposes of computing the 30-day period,
Section 1013 of the Code of Civil Procedure shall be applicable." -/
def appealDeadlineDays (c : Case) : Nat :=
  30 + c.extensionDays

/-- Whether the decision is now final: either no notice of appeal was filed within the period and the period has run out (daysElapsed beyond the deadline) (P12), or a timely appeal was filed and has been decided. False while a timely appeal is undecided or the period is still open. -/
/- "If a notice of appeal of the examiner's decision is not filed within the period set forth in
subdivision (a), the decision shall be deemed final." Taken together with a decided appeal. The last
day of the period (daysElapsed = deadline) is still open. -/
def decisionFinal (c : Case) : Bool :=
  match c.appealStatus with
  | AppealStatus.filedAndDecided => true
  | AppealStatus.filedNotDecided => false
  | AppealStatus.notFiled => decide (c.daysElapsed > appealDeadlineDays c)

/-- Whether the processing agency may now proceed to collect the civil penalty under Section 22426: penalty unpaid, decision final, and adverse to the appellant (P13). Does NOT cover how collection is done. -/
/- "If the civil penalty has not been paid and the final decision is adverse to the appellant, the
processing agency may, promptly after the decision becomes final, proceed to collect the civil penalty" -/
def mayCollectPenalty (c : Case) : Bool :=
  !c.penaltyPaid && decisionFinal c && c.decisionAdverse

#guard appealDeadlineDays {} = 30
#guard appealDeadlineDays { extensionDays := 5 } = 35
#guard decisionFinal { daysElapsed := 30 } = false
#guard decisionFinal { daysElapsed := 31 } = true
#guard decisionFinal { daysElapsed := 29 } = false
#guard decisionFinal { daysElapsed := 35, extensionDays := 5 } = false
#guard decisionFinal { daysElapsed := 36, extensionDays := 5 } = true
#guard decisionFinal { appealStatus := AppealStatus.filedNotDecided, daysElapsed := 100 } = false
#guard decisionFinal { appealStatus := AppealStatus.filedAndDecided, daysElapsed := 10 } = true
#guard mayCollectPenalty { daysElapsed := 31, decisionAdverse := true } = true
#guard mayCollectPenalty { daysElapsed := 30, decisionAdverse := true } = false
#guard mayCollectPenalty { daysElapsed := 31, decisionAdverse := true, penaltyPaid := true } = false
#guard mayCollectPenalty { daysElapsed := 31, decisionAdverse := false } = false
#guard mayCollectPenalty { appealStatus := AppealStatus.filedAndDecided, decisionAdverse := true } = true
#guard mayCollectPenalty { appealStatus := AppealStatus.filedNotDecided, decisionAdverse := true, daysElapsed := 90 } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- deadline, no extension (P01 P04): 30 days
#guard (appealDeadlineDays {extensionDays := 0} == 30)

-- deadline, 5-day extension (P01 P04): 30 + 5
#guard (appealDeadlineDays {extensionDays := 5} == 35)

-- deadline, 10-day extension (P01 P04): 30 + 10
#guard (appealDeadlineDays {extensionDays := 10} == 40)

-- no appeal, day 29 (P12): period still open
#guard (decisionFinal {appealStatus := AppealStatus.notFiled, daysElapsed := 29} == false)

-- no appeal, day 30 (P12): day 30 is within 30 days
#guard (decisionFinal {appealStatus := AppealStatus.notFiled, daysElapsed := 30} == false)

-- no appeal, day 31 (P12): not filed within period
#guard (decisionFinal {appealStatus := AppealStatus.notFiled, daysElapsed := 31} == true)

-- 5-day extension, day 31 (P04 P12): deadline 35
#guard (decisionFinal {extensionDays := 5, appealStatus := AppealStatus.notFiled, daysElapsed := 31} == false)

-- 5-day extension, day 35 (P04 P12): at deadline
#guard (decisionFinal {extensionDays := 5, appealStatus := AppealStatus.notFiled, daysElapsed := 35} == false)

-- 5-day extension, day 36 (P04 P12): past deadline 35
#guard (decisionFinal {extensionDays := 5, appealStatus := AppealStatus.notFiled, daysElapsed := 36} == true)

-- late appeal on day 31 (P01 P12): not filed within the period
#guard (decisionFinal {appealFiledAfterDays := some 31, appealStatus := AppealStatus.notFiled, daysElapsed := 45} == true)

-- timely appeal pending (P01 P12): appeal filed within period, undecided
#guard (decisionFinal {appealFiledAfterDays := some 10, appealStatus := AppealStatus.filedNotDecided, daysElapsed := 100} == false)

-- collect: unpaid, lapsed, adverse (P12 P13): all P13 conditions
#guard (mayCollectPenalty {appealStatus := AppealStatus.notFiled, daysElapsed := 31, penaltyPaid := false, decisionAdverse := true} == true)

-- collect: penalty paid (P13): penalty paid
#guard (mayCollectPenalty {appealStatus := AppealStatus.notFiled, daysElapsed := 31, penaltyPaid := true, decisionAdverse := true} == false)

-- collect: decision not adverse (P13): must be adverse
#guard (mayCollectPenalty {appealStatus := AppealStatus.notFiled, daysElapsed := 31, penaltyPaid := false, decisionAdverse := false} == false)

-- collect: day 30, not yet final (P12 P13): not yet final
#guard (mayCollectPenalty {appealStatus := AppealStatus.notFiled, daysElapsed := 30, penaltyPaid := false, decisionAdverse := true} == false)

-- collect: extension, day 36 (P04 P12 P13): final after 35
#guard (mayCollectPenalty {extensionDays := 5, appealStatus := AppealStatus.notFiled, daysElapsed := 36, penaltyPaid := false, decisionAdverse := true} == true)

-- collect: timely appeal pending (P13): not final while appeal pending
#guard (mayCollectPenalty {appealFiledAfterDays := some 10, appealStatus := AppealStatus.filedNotDecided, daysElapsed := 100, penaltyPaid := false, decisionAdverse := true} == false)

end CaliforniaLaw.VEH.S22428
