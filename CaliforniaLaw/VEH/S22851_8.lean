/-!
# Vehicle Code § 22851.8

Status: **passed**

## The law

Stats. 2004, Ch. 650, Sec. 15 (AB 3047, 2003-04 session). In force from 2005-01-01.

**P01** (a) The lienholder shall, within 15 working days following the date of possession of the vehicle, make a request to the Department of Motor Vehicles for the names and addresses of all persons having an interest in the vehicle.

**P02** A storage charge may not accrue beyond the 15-day period unless the lienholder has made a request to the Department of Motor Vehicles as provided for in this section.

**P03** (b) By certified mail with return receipt requested or by United States Postal Service Certificate of Mailing, the lienholder shall immediately, upon receipt of this information, send the following prescribed forms and enclosures to the registered owner and legal owner at their addresses of record with the Department of Motor Vehicles, and to any other person known to have an interest in the vehicle:

**P04** (1) A completed form entitled “Notice of Intent to Dispose of a Vehicle Valued at $500 or Less.”

**P05** (2) A blank form entitled “Declaration of Opposition.”

**P06** (3) A return envelope preaddressed to the lienholder.

**P07** (c) All notices to persons having an interest in the vehicle shall be signed under penalty of perjury and shall include all of the following:

**P08** (1) A description of the vehicle, including make, year, model, identification number, license number, and state of registration.

**P09** For motorcycles, the engine number shall also be included.

**P10** (2) The names and addresses of the registered and legal owners of the vehicle and any other person known to have an interest in the vehicle.

**P11** (3) The following statements and information:

**P12** (A) The amount of the lien.

**P13** (B) The facts concerning the claim that gives rise to the lien.

**P14** (C) The person has a right to a hearing in court.

**P15** (D) If a hearing in court is desired, a Declaration of Opposition form shall be signed under penalty of perjury and returned to the lienholder within 10 days of the date the notice form specified in paragraph (1) of subdivision (b) was mailed.

**P16** (E) If the Declaration of Opposition form is signed and mailed, the lienholder shall be allowed to dispose of the vehicle only if the lienholder obtains a court judgment or a subsequent release from the declarant or if the declarant cannot be served as described in subdivision (e).

**P17** (F) If a court action is filed, the declarant shall be notified of the lawsuit at the address shown on the Declaration of Opposition form, and the declarant may appear to contest the claim.

**P18** (G) The declarant may be liable for court costs if a judgment is entered in favor of the lienholder.

**P19** (4) A statement that the lienholder may dispose of the vehicle to a licensed dismantler or scrap iron processor if it is not redeemed or if a Declaration of Opposition form is not signed and mailed to the lienholder within 10 days of the date the notice form specified in paragraph (1) of subdivision (b) was mailed.

**P20** (d) If the lienholder receives a completed Declaration of Opposition form within the time prescribed, the vehicle shall not be disposed of unless the lienholder files an action in court within 20 days of the date the notice form specified in paragraph (1) of subdivision (b) was mailed and a judgment is subsequently entered in favor of the lienholder or unless the declarant subsequently releases his or her interest in the vehicle.

**P21** If a money judgment is entered in favor of the lienholder and the judgment is not paid within five days after becoming final, then the lienholder may dispose of the vehicle through a dismantler or scrap iron processor.

**P22** (e) (1) Service on the declarant in person or by certified mail, return receipt requested, signed by the addressee at the address shown on the Declaration of Opposition form, shall be effective for the serving of process.

**P23** (2) If the lienholder has served the declarant by certified mail, return receipt requested, at the address shown on the Declaration of Opposition form and the mail has been returned unclaimed, or if the lienholder has attempted to effect service on the declarant in person with a marshal, sheriff, or licensed process server and the marshal, sheriff, or licensed process server has been unable to effect service on the declarant, the lienholder may proceed with the judicial proceeding or proceed with the lien sale without a judicial proceeding.

**P24** The lienholder shall notify the Department of Motor Vehicles of the inability to effect service on the declarant and shall provide the Department of Motor Vehicles with a copy of the documents with which service on the declarant was attempted.

**P25** Upon receipt of the notification of unsuccessful service, the Department of Motor Vehicles shall send authorization of the sale to the lienholder and send notification of the authorization to the declarant.

**P26** If service is effected on the declarant, the proof of service shall be submitted to the Department of Motor Vehicles with the documents specified in Section 22851.10.
-/

/-!
## Choices made where the text is open

- P19 says disposal is allowed "if it is not redeemed or if a Declaration of Opposition form is not signed and mailed" within 10 days. I read this as both conditions required (not redeemed AND no timely declaration). Is that right?
- P21: "not paid within five days after becoming final" - I treat disposal as allowed only when MORE than 5 days have passed and the judgment is unpaid (day 5 exactly is not enough). Confirm.
- P21 vs P20: for a money judgment I apply the P21 five-day/unpaid test instead of letting any judgment suffice. If the judgment was paid I return false. Confirm.
- P15/P19 say the declaration is "signed and mailed" within 10 days; P20 says "receives ... within the time prescribed". The header gives the day it was received, so I use receipt within 10 days (day 10 counts as timely).
- P01 requires the DMV request within 15 working days; P02 only asks whether a request was made. I let any request allow storage charges beyond the period (as the header says); the 15-working-day deadline is not applied anywhere.
- When a timely declaration was received, I let the failed-service plus DMV-authorization route (P23-P25) allow disposal. Does it also apply when no declaration was received? I assumed not needed.
- Header: no field says whether the lienholder actually served the declarant or whether the court action was filed in the right court; the failed-service route also does not check that the DMV was sent the documents separately from the authorization (one field covers both).
- DMV request made after the 15th working day (e.g. day 16): P02 "as provided for in this section" may or may not require the request to be timely for storage to accrue.
- Disposal on exactly day 10 after mailing with no declaration: the 10-day window arguably still open on day 10.
- P19 says "if it is not redeemed or if a Declaration ... is not signed and mailed"; the literal "or" could allow disposal of an unredeemed vehicle before the 10 days pass.
- Declaration received after day 10: P15/P19 measure by signing and mailing within 10 days, P20 by receipt "within the time prescribed"; a late-received but timely-mailed form is unclear.
- Money judgment unpaid exactly 5 days after becoming final: whether "within five days" has ended.
- Service failed but DMV has not yet authorized the sale: P23 lets the lienholder "proceed with the lien sale" while P24-P25 describe DMV authorization; unclear which controls.
-/

/-!
## Points a checker marked as unclear or missing

- P02 lets storage accrue beyond the 15-day period if the lienholder 'has made a request ... as provided for in this section'. The code accepts a request made on any day, including after 15 working days. 'As provided' could instead require the P01 deadline. Also, a late request cannot cover the days before it was made, and a single Bool cannot express that.
- P02 says '15-day period' while P01 says 15 working days. The code does not model when the period ends.
- P19 says the lienholder may dispose 'if it is not redeemed or if' no timely declaration. The code requires both. A literal 'or' would allow disposing of a redeemed vehicle, so the code's 'and' is a fair reading.
- P23 lets the lienholder proceed with the lien sale once service fails. The code also requires the DMV authorization from P24-P25. Since P25 makes DMV send that authorization, requiring it is a fair reading.
- P15/P19 key timeliness to the declaration being 'signed and mailed'/'returned' within 10 days of the notice mailing, but the code only records the day the lienholder received it (P20 'receives ... within the time prescribed'). A declaration mailed on day 9 and received on day 12 is treated as untimely, so disposal is allowed. The mailing date cannot be expressed.
-/

namespace CaliforniaLaw.VEH.S22851_8

/-- Facts about a lien sale of a vehicle valued at $500 or less (VEH 22851.8). -/
structure Case where
  /-- P01: working days after the date of possession on which the lienholder requested the names and addresses of interested persons from the DMV; `none` if no request was ever made. -/
  dmvRequestWorkingDaysAfterPossession : Option Nat := none
  /-- P03-P10, P07: true if the lienholder sent the required notice package (completed notice form, blank Declaration of Opposition, return envelope) by certified mail with return receipt or certificate of mailing to the registered owner, legal owner and other known interested persons, with a signed notice containing all required contents. -/
  noticeSentCompliantly : Bool := false
  /-- P19: true if the vehicle was redeemed. -/
  vehicleRedeemed : Bool := false
  /-- P19: days elapsed since the notice form was mailed (today's count). -/
  daysSinceNoticeMailed : Nat := 0
  /-- P15, P20: days after the notice was mailed on which the lienholder received a completed (signed) Declaration of Opposition; `none` if none received. -/
  declarationReceivedDaysAfterMailing : Option Nat := none
  /-- P20: days after the notice was mailed on which the lienholder filed a court action; `none` if no action filed. -/
  courtActionFiledDaysAfterMailing : Option Nat := none
  /-- P20: true if a judgment was entered in favor of the lienholder in that action. -/
  judgmentForLienholder : Bool := false
  /-- P21: true if that judgment is a money judgment. -/
  judgmentIsMoney : Bool := false
  /-- P21: days since the money judgment became final. -/
  daysSinceJudgmentFinal : Nat := 0
  /-- P21: true if the money judgment has been paid. -/
  judgmentPaid : Bool := false
  /-- P20: true if the declarant subsequently released their interest in the vehicle. -/
  declarantReleased : Bool := false
  /-- P23: true if certified-mail service on the declarant was returned unclaimed, or a marshal, sheriff or licensed process server was unable to serve the declarant in person. -/
  serviceAttemptFailed : Bool := false
  /-- P24-P25: true if the lienholder notified the DMV of the failed service with copies of the documents and the DMV sent authorization of the sale. -/
  dmvAuthorizedSale : Bool := false
  deriving DecidableEq, Repr

/-- Whether a storage charge may accrue beyond the 15-day period (P02): true only if the lienholder made the DMV request. Does not cover amount of the charge or the working-day deadline itself. -/
/- "A storage charge may not accrue beyond the 15-day period unless the lienholder has made a request to the Department of Motor Vehicles as provided for in this section."
   Plainest reading: any request at all suffices (the 15-working-day deadline of P01 is not applied here). -/
def storageMayAccrueBeyondPeriod (c : Case) : Bool :=
  c.dmvRequestWorkingDaysAfterPossession.isSome

/-- Whether the lienholder may now dispose of the vehicle to a licensed dismantler or scrap iron processor (P19-P25). Does not cover contents of notices beyond the single compliance field, or Section 22851.10 paperwork. -/
/- P19: "a statement that the lienholder may dispose of the vehicle ... if it is not redeemed or if a Declaration of Opposition form is not signed and mailed to the lienholder within 10 days of the date the notice form ... was mailed."
   Plainest reading: not redeemed AND no timely declaration (day 10 is still timely, so disposal only after day 10).
   P20: "If the lienholder receives a completed Declaration of Opposition form within the time prescribed, the vehicle shall not be disposed of unless the lienholder files an action in court within 20 days ... and a judgment is subsequently entered in favor of the lienholder or unless the declarant subsequently releases his or her interest in the vehicle."
   P21: "If a money judgment is entered in favor of the lienholder and the judgment is not paid within five days after becoming final, then the lienholder may dispose of the vehicle..."
   Read as: money judgment needs more than 5 days since final and unpaid; a non-money judgment suffices by itself.
   P23-P25: failed service plus DMV authorization lets the lienholder proceed with the sale. -/
def mayDispose (c : Case) : Bool :=
  let declTimely : Bool := (match c.declarationReceivedDaysAfterMailing with
    | some d => decide (d ≤ 10)
    | none => false)
  let actionTimely : Bool := (match c.courtActionFiledDaysAfterMailing with
    | some d => decide (d ≤ 20)
    | none => false)
  let moneyOk : Bool :=
    if c.judgmentIsMoney then (decide (c.daysSinceJudgmentFinal > 5) && !c.judgmentPaid) else true
  let judgmentOk : Bool := actionTimely && c.judgmentForLienholder && moneyOk
  let serviceOk : Bool := c.serviceAttemptFailed && c.dmvAuthorizedSale
  c.noticeSentCompliantly && !c.vehicleRedeemed &&
    (if declTimely then (judgmentOk || c.declarantReleased || serviceOk)
     else decide (c.daysSinceNoticeMailed > 10))

#guard storageMayAccrueBeyondPeriod {} == false
#guard storageMayAccrueBeyondPeriod { dmvRequestWorkingDaysAfterPossession := some 15 } == true
#guard mayDispose { noticeSentCompliantly := true, daysSinceNoticeMailed := 10 } == false
#guard mayDispose { noticeSentCompliantly := true, daysSinceNoticeMailed := 11 } == true
#guard mayDispose { noticeSentCompliantly := true, daysSinceNoticeMailed := 11, vehicleRedeemed := true } == false
#guard mayDispose { daysSinceNoticeMailed := 30 } == false
#guard mayDispose { noticeSentCompliantly := true, daysSinceNoticeMailed := 30, declarationReceivedDaysAfterMailing := some 10 } == false
#guard mayDispose { noticeSentCompliantly := true, daysSinceNoticeMailed := 11, declarationReceivedDaysAfterMailing := some 11 } == true
#guard mayDispose { noticeSentCompliantly := true, daysSinceNoticeMailed := 30, declarationReceivedDaysAfterMailing := some 10, courtActionFiledDaysAfterMailing := some 20, judgmentForLienholder := true } == true
#guard mayDispose { noticeSentCompliantly := true, daysSinceNoticeMailed := 30, declarationReceivedDaysAfterMailing := some 10, courtActionFiledDaysAfterMailing := some 21, judgmentForLienholder := true } == false
#guard mayDispose { noticeSentCompliantly := true, daysSinceNoticeMailed := 40, declarationReceivedDaysAfterMailing := some 5, courtActionFiledDaysAfterMailing := some 15, judgmentForLienholder := true, judgmentIsMoney := true, daysSinceJudgmentFinal := 5 } == false
#guard mayDispose { noticeSentCompliantly := true, daysSinceNoticeMailed := 40, declarationReceivedDaysAfterMailing := some 5, courtActionFiledDaysAfterMailing := some 15, judgmentForLienholder := true, judgmentIsMoney := true, daysSinceJudgmentFinal := 6 } == true
#guard mayDispose { noticeSentCompliantly := true, daysSinceNoticeMailed := 40, declarationReceivedDaysAfterMailing := some 5, courtActionFiledDaysAfterMailing := some 15, judgmentForLienholder := true, judgmentIsMoney := true, daysSinceJudgmentFinal := 6, judgmentPaid := true } == false
#guard mayDispose { noticeSentCompliantly := true, daysSinceNoticeMailed := 12, declarationReceivedDaysAfterMailing := some 5, declarantReleased := true } == true
#guard mayDispose { noticeSentCompliantly := true, daysSinceNoticeMailed := 12, declarationReceivedDaysAfterMailing := some 5, serviceAttemptFailed := true } == false
#guard mayDispose { noticeSentCompliantly := true, daysSinceNoticeMailed := 12, declarationReceivedDaysAfterMailing := some 5, serviceAttemptFailed := true, dmvAuthorizedSale := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no DMV request, no accrual (P02): storage charge may not accrue beyond 15 days unless request made
#guard (storageMayAccrueBeyondPeriod {dmvRequestWorkingDaysAfterPossession := none} == false)

-- request on day 0 (P01 P02): request made within 15 working days
#guard (storageMayAccrueBeyondPeriod {dmvRequestWorkingDaysAfterPossession := some 0} == true)

-- request on working day 14 (P01 P02): within 15 working days
#guard (storageMayAccrueBeyondPeriod {dmvRequestWorkingDaysAfterPossession := some 14} == true)

-- request on working day 15 (P01 P02): day 15 is within 15 working days
#guard (storageMayAccrueBeyondPeriod {dmvRequestWorkingDaysAfterPossession := some 15} == true)

-- no declaration, day 11, not redeemed (P19): 10-day window passed with no declaration and no redemption
#guard (mayDispose {dmvRequestWorkingDaysAfterPossession := some 5, noticeSentCompliantly := true, daysSinceNoticeMailed := 11} == true)

-- no declaration yet, day 9 (P15 P19): 10-day window for declaration still open
#guard (mayDispose {dmvRequestWorkingDaysAfterPossession := some 5, noticeSentCompliantly := true, daysSinceNoticeMailed := 9} == false)

-- vehicle redeemed (P19): redeemed vehicle may not be disposed of
#guard (mayDispose {dmvRequestWorkingDaysAfterPossession := some 5, noticeSentCompliantly := true, daysSinceNoticeMailed := 30, vehicleRedeemed := true} == false)

-- notice never sent properly (P03 P19): disposal right depends on the required notice
#guard (mayDispose {dmvRequestWorkingDaysAfterPossession := some 5, noticeSentCompliantly := false, daysSinceNoticeMailed := 30} == false)

-- declaration day 8, no action (P16 P20): timely declaration bars disposal without judgment or release
#guard (mayDispose {dmvRequestWorkingDaysAfterPossession := some 5, noticeSentCompliantly := true, daysSinceNoticeMailed := 30, declarationReceivedDaysAfterMailing := some 8} == false)

-- declaration day 10, no action (P15 P20): received within 10 days, so timely
#guard (mayDispose {dmvRequestWorkingDaysAfterPossession := some 5, noticeSentCompliantly := true, daysSinceNoticeMailed := 30, declarationReceivedDaysAfterMailing := some 10} == false)

-- action day 15, non-money judgment (P20): action within 20 days and judgment for lienholder
#guard (mayDispose {dmvRequestWorkingDaysAfterPossession := some 5, noticeSentCompliantly := true, daysSinceNoticeMailed := 60, declarationReceivedDaysAfterMailing := some 8, courtActionFiledDaysAfterMailing := some 15, judgmentForLienholder := true} == true)

-- action day 20, judgment (P20): day 20 is within 20 days
#guard (mayDispose {dmvRequestWorkingDaysAfterPossession := some 5, noticeSentCompliantly := true, daysSinceNoticeMailed := 60, declarationReceivedDaysAfterMailing := some 8, courtActionFiledDaysAfterMailing := some 20, judgmentForLienholder := true} == true)

-- action day 21, judgment (P20): action not filed within 20 days
#guard (mayDispose {dmvRequestWorkingDaysAfterPossession := some 5, noticeSentCompliantly := true, daysSinceNoticeMailed := 60, declarationReceivedDaysAfterMailing := some 8, courtActionFiledDaysAfterMailing := some 21, judgmentForLienholder := true} == false)

-- action filed, no judgment yet (P20): judgment required
#guard (mayDispose {dmvRequestWorkingDaysAfterPossession := some 5, noticeSentCompliantly := true, daysSinceNoticeMailed := 60, declarationReceivedDaysAfterMailing := some 8, courtActionFiledDaysAfterMailing := some 15} == false)

-- money judgment unpaid 6 days after final (P21): not paid within five days after final
#guard (mayDispose {dmvRequestWorkingDaysAfterPossession := some 5, noticeSentCompliantly := true, daysSinceNoticeMailed := 90, declarationReceivedDaysAfterMailing := some 8, courtActionFiledDaysAfterMailing := some 15, judgmentForLienholder := true, judgmentIsMoney := true, daysSinceJudgmentFinal := 6} == true)

-- money judgment unpaid 4 days after final (P21): five-day payment period not over
#guard (mayDispose {dmvRequestWorkingDaysAfterPossession := some 5, noticeSentCompliantly := true, daysSinceNoticeMailed := 90, declarationReceivedDaysAfterMailing := some 8, courtActionFiledDaysAfterMailing := some 15, judgmentForLienholder := true, judgmentIsMoney := true, daysSinceJudgmentFinal := 4} == false)

-- money judgment paid (P21): disposal under money judgment only if not paid
#guard (mayDispose {dmvRequestWorkingDaysAfterPossession := some 5, noticeSentCompliantly := true, daysSinceNoticeMailed := 90, declarationReceivedDaysAfterMailing := some 8, courtActionFiledDaysAfterMailing := some 15, judgmentForLienholder := true, judgmentIsMoney := true, daysSinceJudgmentFinal := 10, judgmentPaid := true} == false)

-- declarant released interest (P16 P20): subsequent release permits disposal
#guard (mayDispose {dmvRequestWorkingDaysAfterPossession := some 5, noticeSentCompliantly := true, daysSinceNoticeMailed := 30, declarationReceivedDaysAfterMailing := some 8, declarantReleased := true} == true)

-- service failed and DMV authorized sale (P16 P23 P25): declarant cannot be served; lien sale may proceed with DMV authorization
#guard (mayDispose {dmvRequestWorkingDaysAfterPossession := some 5, noticeSentCompliantly := true, daysSinceNoticeMailed := 40, declarationReceivedDaysAfterMailing := some 8, courtActionFiledDaysAfterMailing := some 15, serviceAttemptFailed := true, dmvAuthorizedSale := true} == true)

end CaliforniaLaw.VEH.S22851_8
