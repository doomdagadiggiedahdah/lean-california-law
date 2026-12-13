/-!
# Code of Civil Procedure § 403.040

Status: **passed**

## The law

Stats. 2001, Ch. 824, Sec. 4 (AB 1700, 2001-02 session). In force from 2002-01-01.

**P01** (a) The plaintiff, cross-complainant, or petitioner may file a motion for reclassification within the time allowed for that party to amend the initial pleading.

**P02** The defendant or cross-defendant may file a motion for reclassification within the time allowed for that party to respond to the initial pleading.

**P03** The court, on its own motion, may reclassify a case at any time.

**P04** A motion for reclassification does not extend the moving party’s time to amend or answer or otherwise respond.

**P05** The court shall grant the motion and enter an order for
reclassification, regardless of any fault or lack of fault, if the case has been classified in an incorrect jurisdictional classification.

**P06** (b) If a party files a motion for reclassification after the time for that party to amend that party’s initial pleading or to respond to a complaint, cross-complaint, or other initial pleading, the court shall grant the motion and enter an order for reclassification only if both of the following conditions are satisfied:

**P07** (1) The case is incorrectly classified.

**P08** (2) The moving party shows good cause for not seeking reclassification earlier.

**P09** (c) If the court grants a motion for reclassification, the payment of the reclassification fee shall be determined, unless the court orders otherwise, as follows:

**P10** (1) If a case is reclassified as an unlimited civil case, the party whose pleading causes the action or proceeding to exceed the maximum amount in controversy for a limited civil case or otherwise fails to satisfy the requirements of a limited civil case under Section 85 shall pay the reclassification fee provided in Section 403.060.

**P11** (2) If a case is reclassified as a limited civil case, no reclassification fee is required.

**P12** (d) If the court grants an order for reclassification of an action or proceeding pursuant to this section, the reclassification shall proceed as follows:

**P13** (1) If the required reclassification fee is paid pursuant to Section 403.060 or no reclassification fee is required, the clerk shall promptly reclassify the case.

**P14** (2) An action that has been reclassified pursuant to this section shall not be further prosecuted in any court until the required reclassification fee is paid.

**P15** If the required reclassification fee has not been paid within five days after service of notice of the order for reclassification, any party interested in the case, regardless of whether that party is named in the complaint, may pay the fee, and the clerk shall promptly reclassify the case as if the fee had been paid as provided in Section 403.060.

**P16** The fee shall then be a proper item of costs of the party paying it, recoverable if that party prevails in the action or proceeding.

**P17** Otherwise, the fee shall be offset against and deducted from the amount, if any, awarded to the party responsible for the fee, if that party prevails in the action or proceeding.

**P18** (3) If the fee is not paid within 30 days after service of notice of an
order of reclassification, the court on its own motion or the motion of any party may order the case to proceed as a limited civil case, dismiss the action or cross-action without prejudice on the condition that no other action or proceeding on the same matters may be commenced in any other court until the reclassification fee is paid, or take such other action as the court may deem appropriate.

**P19** (e) Nothing in this section shall be construed to require the superior court to reclassify an action or proceeding because the judgment to be rendered, as determined at the trial or hearing, is one that might have been rendered in a limited civil case.

**P20** (f) In any case where the misclassification is due solely to an excess in the amount of the demand, the excess may be remitted and the action may continue as a limited civil case.
-/

/-!
## Choices made where the text is open

- P15 "has not been paid within five days after service": I treated day 5 as still in time, so an interested party may pay only when more than 5 days have passed. Should it be 5 or more?
- If the motion is not granted I return `noFee` from feeResult. Should it be something else, or should courtOrdersOtherwiseOnFee win even when not granted?
- When the court orders a different fee arrangement, I still treat a fee as "required" for the P15 and P18 rules if the case becomes unlimited. Is that right?
- For a late motion (P06) I applied the "only if both" test to both the claimant and the defendant; the header's single filedWithinTime flag stands in for the separate amend and respond deadlines.
- Whether the court "may" reclassify on its own motion is discretionary, so mustGrantMotion is always false for the court mover.
- Exactly 5 days after service of notice (unpaid fee): "not been paid within five days" may or may not be satisfied on day 5 itself.
- Fee result, interested-party payment and enforcement when the court ordered a different fee arrangement (whether a fee is still "required").
- Fee result when the reclassification came on the court's own motion rather than a party's motion (P09 speaks of granting "a motion").
- Fee result when the motion was not granted.
-/

/-!
## Points a checker marked as unclear or missing

- P06 says 'shall grant ... only if both'. The code treats this as grant-if-and-only-if, which is a fair reading.
- P03 says the court may act on its own motion, so mustGrantMotion gives false for the court. That is a fair reading of 'may'.
- Which party's pleading causes the excess (P10) is not modelled. The code returns only the category pleadingParty.
- P04 (no extension of time), P16-P17 (cost recovery and offset), P19 and P20 (remittitur) have no facts or functions. Boundaries for 5 and 30 days ('within' includes the last day) are handled correctly.
-/

namespace CaliforniaLaw.CCP.S403_040

/-- Who seeks reclassification (P01-P03). -/
inductive Mover where
  /-- Plaintiff, cross-complainant or petitioner (P01). -/
  | claimant
  /-- Defendant or cross-defendant (P02). -/
  | defendant
  /-- The court on its own motion (P03). -/
  | court
  deriving DecidableEq, Repr

/-- Classification the case is moved to. -/
inductive Target where
  /-- Unlimited civil case (P10). -/
  | unlimited
  /-- Limited civil case (P11). -/
  | limited
  deriving DecidableEq, Repr

/-- Who bears the reclassification fee (P10, P11). -/
inductive FeeResult where
  /-- No fee required (P11). -/
  | noFee
  /-- The party whose pleading causes the excess or failure pays the Section 403.060 fee (P10). -/
  | pleadingParty
  /-- The court ordered otherwise, so the default rule does not decide (P09). -/
  | courtDecides
  deriving DecidableEq, Repr

/-- Facts about a reclassification motion (CCP 403.040). -/
structure Case where
  /-- Who made the motion (P01-P03). -/
  mover : Mover := Mover.claimant
  /-- The motion was filed within the time allowed for the mover to amend (claimant) or respond (defendant) to the initial pleading (P01, P02, P06). -/
  filedWithinTime : Bool := true
  /-- The case is in an incorrect jurisdictional classification (P05, P07). -/
  incorrectlyClassified : Bool := false
  /-- The moving party shows good cause for not seeking reclassification earlier (P08). -/
  goodCauseShown : Bool := false
  /-- The classification the court would move the case to if granted (P10, P11). -/
  target : Target := Target.unlimited
  /-- The court granted the motion (P09). -/
  granted : Bool := false
  /-- The court ordered a different fee arrangement (P09). -/
  courtOrdersOtherwiseOnFee : Bool := false
  /-- The reclassification fee has been paid (P14-P15). -/
  feePaid : Bool := false
  /-- Days since service of notice of the reclassification order (P15, P18). -/
  daysSinceNotice : Nat := 0
  deriving DecidableEq, Repr

/-- Whether the court must grant the motion and order reclassification (P05-P08). False for a court's own motion (it may, not must) and when conditions fail. Does NOT cover fees. -/
/- P05: "The court shall grant the motion and enter an order for reclassification, regardless of any
   fault or lack of fault, if the case has been classified in an incorrect jurisdictional classification."
   P06-P08: "If a party files a motion ... after the time ... the court shall grant the motion ...
   only if both ... (1) The case is incorrectly classified. (2) The moving party shows good cause
   for not seeking reclassification earlier."
   P03: "The court, on its own motion, may reclassify a case at any time." (may, so never must) -/
def mustGrantMotion (c : Case) : Bool :=
  match c.mover with
  | Mover.court => false
  | Mover.claimant =>
      if c.filedWithinTime then c.incorrectlyClassified
      else c.incorrectlyClassified && c.goodCauseShown
  | Mover.defendant =>
      if c.filedWithinTime then c.incorrectlyClassified
      else c.incorrectlyClassified && c.goodCauseShown

/-- Helper: a reclassification fee is required when the motion is granted and the case becomes unlimited (P10, P11). -/
/- P10: "If a case is reclassified as an unlimited civil case, the party ... shall pay the
   reclassification fee"; P11: "If ... limited civil case, no reclassification fee is required." -/
def feeRequired (c : Case) : Bool :=
  c.granted && c.target == Target.unlimited

/-- Who pays the reclassification fee once the motion is granted (P09-P11). Does NOT cover timing of payment. -/
/- P09: "If the court grants a motion for reclassification, the payment of the reclassification fee
   shall be determined, unless the court orders otherwise, as follows:"
   P10: unlimited -> the party whose pleading causes the excess pays. P11: limited -> no fee.
   If the motion is not granted there is no reclassification, so noFee (reading chosen). -/
def feeResult (c : Case) : FeeResult :=
  if !c.granted then FeeResult.noFee
  else if c.courtOrdersOtherwiseOnFee then FeeResult.courtDecides
  else
    match c.target with
    | Target.unlimited => FeeResult.pleadingParty
    | Target.limited => FeeResult.noFee

/-- Whether any interested party (even if not named in the complaint) may pay an unpaid required fee so the clerk reclassifies (P15): fee required and unpaid, five days after service of notice have passed. Does NOT cover cost recovery. -/
/- P15: "If the required reclassification fee has not been paid within five days after service of
   notice of the order for reclassification, any party interested in the case ... may pay the fee"
   Reading chosen: paid "within five days" includes day 5, so unpaid means more than 5 days. -/
def interestedPartyMayPay (c : Case) : Bool :=
  feeRequired c && !c.feePaid && decide (c.daysSinceNotice > 5)

/-- Whether the court may order the case to proceed as limited, dismiss without prejudice, or take other action for non-payment (P18): fee required and unpaid more than 30 days after service of notice. -/
/- P18: "If the fee is not paid within 30 days after service of notice of an order of
   reclassification, the court on its own motion or the motion of any party may order ..." -/
def courtMayEnforceNonpayment (c : Case) : Bool :=
  feeRequired c && !c.feePaid && decide (c.daysSinceNotice > 30)

#guard mustGrantMotion { mover := Mover.claimant, filedWithinTime := true, incorrectlyClassified := true }
#guard mustGrantMotion { mover := Mover.defendant, filedWithinTime := true, incorrectlyClassified := true }
#guard !mustGrantMotion { mover := Mover.claimant, filedWithinTime := true, incorrectlyClassified := false }
#guard !mustGrantMotion { mover := Mover.defendant, filedWithinTime := false, incorrectlyClassified := true, goodCauseShown := false }
#guard mustGrantMotion { mover := Mover.defendant, filedWithinTime := false, incorrectlyClassified := true, goodCauseShown := true }
#guard !mustGrantMotion { mover := Mover.claimant, filedWithinTime := false, incorrectlyClassified := false, goodCauseShown := true }
#guard !mustGrantMotion { mover := Mover.court, incorrectlyClassified := true }
#guard feeResult { granted := true, target := Target.unlimited } == FeeResult.pleadingParty
#guard feeResult { granted := true, target := Target.limited } == FeeResult.noFee
#guard feeResult { granted := true, target := Target.unlimited, courtOrdersOtherwiseOnFee := true } == FeeResult.courtDecides
#guard feeResult { granted := false, target := Target.unlimited } == FeeResult.noFee
#guard !interestedPartyMayPay { granted := true, target := Target.unlimited, daysSinceNotice := 5 }
#guard interestedPartyMayPay { granted := true, target := Target.unlimited, daysSinceNotice := 6 }
#guard !interestedPartyMayPay { granted := true, target := Target.unlimited, daysSinceNotice := 6, feePaid := true }
#guard !interestedPartyMayPay { granted := true, target := Target.limited, daysSinceNotice := 10 }
#guard !courtMayEnforceNonpayment { granted := true, target := Target.unlimited, daysSinceNotice := 30 }
#guard courtMayEnforceNonpayment { granted := true, target := Target.unlimited, daysSinceNotice := 31 }
#guard !courtMayEnforceNonpayment { granted := true, target := Target.unlimited, daysSinceNotice := 31, feePaid := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- claimant timely, misclassified (P01 P05): must grant if incorrect classification
#guard (mustGrantMotion { mover := Mover.claimant, filedWithinTime := true, incorrectlyClassified := true } == true)

-- defendant timely, misclassified (P02 P05): must grant
#guard (mustGrantMotion { mover := Mover.defendant, filedWithinTime := true, incorrectlyClassified := true } == true)

-- timely, correctly classified (P05): not incorrectly classified
#guard (mustGrantMotion { mover := Mover.claimant, filedWithinTime := true, incorrectlyClassified := false, goodCauseShown := true } == false)

-- late with good cause (P06 P07 P08): both conditions met
#guard (mustGrantMotion { mover := Mover.defendant, filedWithinTime := false, incorrectlyClassified := true, goodCauseShown := true } == true)

-- late without good cause (P06 P08): good cause required
#guard (mustGrantMotion { mover := Mover.claimant, filedWithinTime := false, incorrectlyClassified := true, goodCauseShown := false } == false)

-- late, correctly classified (P06 P07): must be incorrectly classified
#guard (mustGrantMotion { mover := Mover.defendant, filedWithinTime := false, incorrectlyClassified := false, goodCauseShown := true } == false)

-- court own motion (P03): court may, not must
#guard (mustGrantMotion { mover := Mover.court, incorrectlyClassified := true, goodCauseShown := true } == false)

-- fee to unlimited (P09 P10): pleading party pays
#guard (feeResult { granted := true, target := Target.unlimited } == FeeResult.pleadingParty)

-- fee to limited (P11): no fee for limited
#guard (feeResult { granted := true, target := Target.limited } == FeeResult.noFee)

-- court orders otherwise unlimited (P09): unless the court orders otherwise
#guard (feeResult { granted := true, target := Target.unlimited, courtOrdersOtherwiseOnFee := true } == FeeResult.courtDecides)

-- court orders otherwise limited (P09): unless the court orders otherwise
#guard (feeResult { granted := true, target := Target.limited, courtOrdersOtherwiseOnFee := true } == FeeResult.courtDecides)

-- interested party at 6 days (P15): not paid within five days
#guard (interestedPartyMayPay { granted := true, target := Target.unlimited, feePaid := false, daysSinceNotice := 6 } == true)

-- interested party at 4 days (P15): five days not yet passed
#guard (interestedPartyMayPay { granted := true, target := Target.unlimited, feePaid := false, daysSinceNotice := 4 } == false)

-- interested party, fee paid (P15): fee already paid
#guard (interestedPartyMayPay { granted := true, target := Target.unlimited, feePaid := true, daysSinceNotice := 10 } == false)

-- interested party, limited no fee (P11 P15): no fee required
#guard (interestedPartyMayPay { granted := true, target := Target.limited, feePaid := false, daysSinceNotice := 10 } == false)

-- enforce at 31 days (P18): not paid within 30 days
#guard (courtMayEnforceNonpayment { granted := true, target := Target.unlimited, feePaid := false, daysSinceNotice := 31 } == true)

-- enforce at 30 days (P18): still within 30 days
#guard (courtMayEnforceNonpayment { granted := true, target := Target.unlimited, feePaid := false, daysSinceNotice := 30 } == false)

-- enforce at 29 days (P18): within 30 days
#guard (courtMayEnforceNonpayment { granted := true, target := Target.unlimited, feePaid := false, daysSinceNotice := 29 } == false)

-- enforce, fee paid (P18): fee paid
#guard (courtMayEnforceNonpayment { granted := true, target := Target.unlimited, feePaid := true, daysSinceNotice := 40 } == false)

-- enforce, limited no fee (P11 P18): no fee required
#guard (courtMayEnforceNonpayment { granted := true, target := Target.limited, feePaid := false, daysSinceNotice := 40 } == false)

-- interested party at 31 days (P15): past five days, still unpaid
#guard (interestedPartyMayPay { granted := true, target := Target.unlimited, feePaid := false, daysSinceNotice := 31 } == true)

end CaliforniaLaw.CCP.S403_040
