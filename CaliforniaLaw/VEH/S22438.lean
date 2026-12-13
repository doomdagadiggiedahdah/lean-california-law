/-!
# Vehicle Code § 22438

Status: **passed**

## The law

Stats. 2024, Ch. 631, Sec. 3 (SB 1297, 2023-24 session). In force from 2025-01-01.

**P01** (a) Within 30 days after personal delivery or mailing of the final decision described in subdivision (c) of Section 22437, the contestant may seek review by filing an appeal to the superior court, where the case shall be heard de novo, except that the contents of the processing agency’s file in the case on appeal shall be lodged by the designated agency at the designated agency’s expense and be received into evidence.

**P02** A copy of the notice of violation shall be admitted into evidence as prima facie evidence of the facts stated in the notice.

**P03** A copy of the notice of appeal shall be served in person or by certified first-class mail with return receipt upon the processing agency by the appellant.

**P04** For purposes of computing the
30-day period, Section 1013 of the Code of Civil Procedure shall be applicable.

**P05** A proceeding under this subdivision is a limited civil case.

**P06** (b) The fee for filing the notice of appeal shall be as provided in Section 70615 of the Government Code.

**P07** Upon receipt of the notice of appeal, the designated jurisdiction shall lodge its administrative record for the case with the court within 15 calendar days.

**P08** The court shall notify the appellant of the appearance date by mail or personal delivery.

**P09** The court shall retain the fee under Section 70615 of the Government Code regardless of the outcome of the appeal.

**P10** If the appellant prevails, this fee and any payment of the civil penalty shall be promptly refunded by the issuing agency in accordance with the judgment of the court.

**P11** (c) The
conduct of the hearing on appeal under this section is a subordinate judicial duty that may be performed by a commissioner or other subordinate judicial officer at the direction of the presiding judge of the court.

**P12** (d) If a notice of appeal of the examiner’s decision is not filed within the period set forth in subdivision (a), the decision shall be deemed final.

**P13** (e) If the civil penalty has not been paid and the final decision is adverse to the appellant, the processing agency may, promptly after the decision becomes final, proceed to collect the civil penalty under Section 22436.
-/

/-!
## Choices made where the text is open

- P09 says the court retains the filing fee "regardless of the outcome", but P10 says "this fee" is refunded by the agency if the appellant prevails. I followed the header and refunded fee plus penalty paid. Which one governs?
- P13: the unappealed (or late-appealed) examiner decision is assumed to be adverse to the contestant. The header has no field saying so.
- A late appeal with outcome `Pending` is treated as final under P12 (collection allowed). A `Pending` outcome with no filing date gives false.
- P01/P04: "30 days" plus the Section 1013 extra days is a limit that includes the last day (30 days exactly is timely). Extra days are taken from the header as given.
- P07: the 15 calendar days for lodging the record are not modelled; the header has no field for it.
- An appeal filed late (after 30 days plus Sec. 1013 days) whose outcome is recorded as Pending: whether the decision is already final under (d) so the penalty may be collected.
-/

/-!
## Points a checker marked as unclear or missing

- P09 (court keeps the fee regardless of outcome) and P10 (the issuing agency refunds the fee if the appellant prevails) are reconciled by having the issuing agency refund the fee. That is a fair reading.
- P13 lets the agency collect only after the decision becomes final. With outcome NoAppeal there is no fact for how many days have passed since the decision. A case still inside the 30-day (+1013) window, with no appeal filed yet, is treated as final, and mayCollectPenalty returns true too early.
- P13 requires the final decision to be adverse to the appellant. For an unappealed examiner decision the code assumes it was adverse; there is no fact for an examiner decision in the contestant's favour.
-/

namespace CaliforniaLaw.VEH.S22438

/-- How the appeal turned out. -/
inductive Outcome where
  /-- No appeal was filed. -/
  | NoAppeal
  /-- An appeal was filed and is undecided. -/
  | Pending
  /-- The superior court decided for the appellant (P10). -/
  | AppellantPrevailed
  /-- The superior court decided against the appellant (P13). -/
  | AppellantLost
  deriving DecidableEq, Repr

/-- Facts about a contested parking-type (speed system) notice appeal. -/
structure Case where
  /-- Days between personal delivery or mailing of the final decision under Section 22437(c) and the filing of the notice of appeal; `none` if never filed (P01). -/
  daysToAppeal : Option Nat := none
  /-- Extra days added to the 30-day period under Code of Civil Procedure Section 1013 for the way the decision was sent (0 for personal delivery) (P04). Looked up from that section. -/
  extraDaysCcp1013 : Nat := 0
  /-- Result of the appeal (P10, P13). Use NoAppeal if none was filed. -/
  outcome : Outcome := .NoAppeal
  /-- Fee paid for filing the notice of appeal under Government Code 70615, in cents (P06, P10). -/
  filingFeeCents : Nat := 0
  /-- Whether the civil penalty has been paid (P10, P13). -/
  penaltyPaid : Bool := false
  /-- Civil penalty amount paid so far, in cents (P10). 0 if unpaid. -/
  penaltyPaidCents : Nat := 0
  deriving DecidableEq, Repr

/-- True if a notice of appeal was filed within 30 days plus the Section 1013 extra days after delivery or mailing of the final decision (P01, P04). If false, the decision is deemed final (P12). Does NOT cover service on the agency. -/
/- P01: "Within 30 days after personal delivery or mailing of the final decision ... the contestant
   may seek review by filing an appeal".
   P04: "For purposes of computing the 30-day period, Section 1013 of the Code of Civil Procedure
   shall be applicable." Exactly 30 (plus extra) days is in time. -/
def appealTimely (c : Case) : Bool :=
  match c.daysToAppeal with
  | none => false
  | some d => decide (d ≤ 30 + c.extraDaysCcp1013)

/-- Amount in cents that the issuing agency must promptly refund (P10): filing fee plus any penalty paid if the appellant prevailed, otherwise 0. -/
/- P10: "If the appellant prevails, this fee and any payment of the civil penalty shall be promptly
   refunded by the issuing agency in accordance with the judgment of the court."
   (P09 says the court retains the fee regardless of outcome; the header says refund it. Listed in questions.) -/
def refundDueCents (c : Case) : Nat :=
  if c.outcome == Outcome.AppellantPrevailed then c.filingFeeCents + c.penaltyPaidCents else 0

/-- True if the processing agency may proceed to collect the civil penalty under Section 22436 (P13): the penalty is unpaid and the decision is final and adverse to the appellant, either by no timely appeal (P12) or by the court deciding against the appellant. A pending appeal means false. -/
/- P12: "If a notice of appeal of the examiner's decision is not filed within the period ..., the
   decision shall be deemed final."
   P13: "If the civil penalty has not been paid and the final decision is adverse to the appellant,
   the processing agency may, promptly after the decision becomes final, proceed to collect".
   An unappealed or late-appealed examiner decision is assumed adverse. -/
def mayCollectPenalty (c : Case) : Bool :=
  !c.penaltyPaid &&
  (match c.outcome with
   | Outcome.NoAppeal => true
   | Outcome.Pending => c.daysToAppeal.isSome && !appealTimely c
   | Outcome.AppellantPrevailed => false
   | Outcome.AppellantLost => true)

#guard appealTimely { daysToAppeal := some 30 }
#guard !appealTimely { daysToAppeal := some 31 }
#guard appealTimely { daysToAppeal := some 0 }
#guard appealTimely { daysToAppeal := some 35, extraDaysCcp1013 := 5 }
#guard !appealTimely { daysToAppeal := some 36, extraDaysCcp1013 := 5 }
#guard !appealTimely { }
#guard refundDueCents { outcome := .AppellantPrevailed, filingFeeCents := 435, penaltyPaid := true, penaltyPaidCents := 5000 } = 5435
#guard refundDueCents { outcome := .AppellantPrevailed, filingFeeCents := 435 } = 435
#guard refundDueCents { outcome := .AppellantLost, filingFeeCents := 435, penaltyPaid := true, penaltyPaidCents := 5000 } = 0
#guard refundDueCents { outcome := .Pending, filingFeeCents := 435 } = 0
#guard mayCollectPenalty { }
#guard !mayCollectPenalty { penaltyPaid := true }
#guard !mayCollectPenalty { daysToAppeal := some 5, outcome := .Pending }
#guard mayCollectPenalty { daysToAppeal := some 31, outcome := .Pending }
#guard !mayCollectPenalty { daysToAppeal := some 30, outcome := .Pending }
#guard mayCollectPenalty { daysToAppeal := some 5, outcome := .AppellantLost }
#guard !mayCollectPenalty { daysToAppeal := some 5, outcome := .AppellantLost, penaltyPaid := true }
#guard !mayCollectPenalty { daysToAppeal := some 5, outcome := .AppellantPrevailed }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- filed on day 30 (P01): within 30 days
#guard (appealTimely {daysToAppeal := some 30} == true)

-- filed on day 31 (P01): past 30 days, no extension
#guard (appealTimely {daysToAppeal := some 31} == false)

-- filed on day 29 (P01): within 30 days
#guard (appealTimely {daysToAppeal := some 29} == true)

-- never filed (P01 P12): no appeal
#guard (appealTimely {daysToAppeal := (none : Option Nat)} == false)

-- mailed, 5 extra days, filed day 35 (P04): 30 + 5 = 35
#guard (appealTimely {daysToAppeal := some 35, extraDaysCcp1013 := 5} == true)

-- mailed, 5 extra days, filed day 36 (P04): 36 > 35
#guard (appealTimely {daysToAppeal := some 36, extraDaysCcp1013 := 5} == false)

-- refund when appellant prevails (P10): 2500 fee + 10000 penalty
#guard (refundDueCents {daysToAppeal := some 10, outcome := .AppellantPrevailed, filingFeeCents := 2500, penaltyPaid := true, penaltyPaidCents := 10000} == 12500)

-- refund prevailed, penalty unpaid (P10): fee only
#guard (refundDueCents {daysToAppeal := some 10, outcome := .AppellantPrevailed, filingFeeCents := 2500} == 2500)

-- no refund when appellant loses (P09 P10): court retains fee regardless; refund only if appellant prevails
#guard (refundDueCents {daysToAppeal := some 10, outcome := .AppellantLost, filingFeeCents := 2500, penaltyPaid := true, penaltyPaidCents := 10000} == 0)

-- no refund while pending (P10): not yet prevailed
#guard (refundDueCents {daysToAppeal := some 10, outcome := .Pending, filingFeeCents := 2500, penaltyPaid := true, penaltyPaidCents := 10000} == 0)

-- collect: no appeal, unpaid (P12 P13): decision final and adverse, penalty unpaid
#guard (mayCollectPenalty {daysToAppeal := (none : Option Nat), outcome := .NoAppeal, penaltyPaid := false} == true)

-- collect: no appeal, paid (P13): penalty already paid
#guard (mayCollectPenalty {daysToAppeal := (none : Option Nat), outcome := .NoAppeal, penaltyPaid := true, penaltyPaidCents := 10000} == false)

-- collect: appellant lost, unpaid (P13): final decision adverse
#guard (mayCollectPenalty {daysToAppeal := some 10, outcome := .AppellantLost, penaltyPaid := false} == true)

-- collect: appeal pending (P13): not final
#guard (mayCollectPenalty {daysToAppeal := some 10, outcome := .Pending, penaltyPaid := false} == false)

-- collect: appellant prevailed (P13): decision not adverse
#guard (mayCollectPenalty {daysToAppeal := some 10, outcome := .AppellantPrevailed, penaltyPaid := false} == false)

end CaliforniaLaw.VEH.S22438
