/-!
# Code of Civil Procedure § 340.9

Status: **passed**

## The law

Stats. 2000, Ch. 1090, Sec. 1 (SB 1899, 1999-00 session). In force from 2001-01-01.

**P01** (a) Notwithstanding any other provision of law or contract, any insurance claim for damages arising out of the Northridge earthquake of 1994 which is barred as of the effective date of this section solely because the applicable statute of limitations has or had expired is hereby revived and a cause of action thereon may be commenced provided that the action is commenced within one year of the effective date of this section.

**P02** This subdivision shall only apply to cases in which an insured contacted an insurer or an insurer’s representative
prior to January 1, 2000, regarding potential Northridge earthquake damage.

**P03** (b) Any action pursuant to this section commenced prior to, or within one year from, the effective date of this section shall not be barred based upon this limitations period.

**P04** (c) Nothing in this section shall be construed to alter the applicable limitations period of an action that is not time barred as of the effective date of this section.

**P05** (d) This section shall not apply to either of the following:

**P06** (1) Any claim that has been litigated to finality in any court of competent jurisdiction prior to the effective date of this section.

**P07** (2) Any written compromised settlement agreement which has been made between an
insurer and its insured where the insured was represented by counsel admitted to the practice of law in California at the time of the settlement, and who signed the agreement.
-/

/-!
## Choices made where the text is open

- If a Northridge claim was not time barred but is also finally litigated or settled with counsel, the result could be ordinaryPeriodUnchanged (P04) or noRelief (P06/P07 "shall not apply"). Read as ordinaryPeriodUnchanged.
- P02 says "this subdivision" (subdivision (a)); the rule applies the pre-2000 contact condition only to revival, not to P03 beyond that.
- A non-Northridge claim is returned as noRelief even if not time barred.
- "Within one year of the effective date" is taken from the header fact as a single boolean.
- A Northridge claim not time barred at the effective date that was also litigated to finality or settled with counsel: (c) says the period is unaltered, (d) says the section does not apply; which result label governs is unclear.
- A non-Northridge claim not time barred: (c) speaks of "an action" generally, so it could be ordinaryPeriodUnchanged or noRelief.
- A not-time-barred Northridge claim commenced within the window: (b) could be read as also protecting it.
-/

/-!
## Points a checker marked as unclear or missing

- The code gives ordinaryPeriodUnchanged (P04) to a claim that was not barred, even when a (d) exclusion also applies. Either outcome leaves the limitations period unchanged, so this is fair.
- P07's conditions (a written compromise, California-admitted counsel at the time, and counsel's signature) are merged into one Boolean. Callers have to apply all of them when setting it.
-/

namespace CaliforniaLaw.CCP.S340_9

/-- What this section does for a claim (P01-P07). -/
inductive Result where
  /-- Section revives the claim, or an action filed in the window is not barred by the limitations period (P01, P03). -/
  | notBarred
  /-- Section gives no relief; other law decides (not Northridge insurance claim, no pre-2000 contact, finally litigated, or counsel-signed settlement, or filed too late) (P01, P02, P06, P07). -/
  | noRelief
  /-- Claim was not time barred on the effective date (2001-01-01); its ordinary limitations period is unchanged (P04). -/
  | ordinaryPeriodUnchanged
  deriving DecidableEq, Repr

/-- One insurance claim and action (P01). The effective date is 2001-01-01. -/
structure Case where
  /-- The claim is an insurance claim for damages arising out of the Northridge earthquake of 1994 (P01). -/
  northridgeInsuranceClaim : Bool := false
  /-- As of the effective date, the claim was barred solely because the statute of limitations had expired (P01). -/
  barredSolelyByLimitationsAtEffectiveDate : Bool := false
  /-- The insured contacted the insurer or its representative before January 1, 2000 about potential Northridge damage (P02). -/
  insuredContactedBefore2000 : Bool := false
  /-- The action was commenced before the effective date or within one year after it (P01, P03). -/
  commencedByOneYearAfterEffectiveDate : Bool := false
  /-- The claim was litigated to finality in a court of competent jurisdiction before the effective date (P06). -/
  litigatedToFinality : Bool := false
  /-- A written compromise settlement between insurer and insured exists, made while the insured was represented by California-admitted counsel who signed it (P07). -/
  counselSignedSettlement : Bool := false
  deriving DecidableEq, Repr

/-- Result for the claim: ordinaryPeriodUnchanged if a Northridge insurance claim was not time barred at the effective date (P04); noRelief if excluded (P02, P06, P07) or barred but filed after the window; notBarred if revived and filed within the window (P01, P03). Does NOT decide the merits. -/
-- P01: "any insurance claim for damages arising out of the Northridge earthquake of 1994 which is barred ...
--   solely because the applicable statute of limitations has or had expired is hereby revived ... provided
--   that the action is commenced within one year of the effective date"
-- P02: "only apply to cases in which an insured contacted an insurer ... prior to January 1, 2000"
-- P04: "Nothing ... shall be construed to alter the applicable limitations period of an action that is not time barred"
-- P06/P07: "shall not apply to" finally litigated claims or counsel-signed written settlements.
-- Reading: an unbarred Northridge claim gets ordinaryPeriodUnchanged even if an exclusion also applies.
def limitationsOutcome (c : Case) : Result :=
  if !c.northridgeInsuranceClaim then Result.noRelief
  else if !c.barredSolelyByLimitationsAtEffectiveDate then Result.ordinaryPeriodUnchanged
  else if c.litigatedToFinality || c.counselSignedSettlement || !c.insuredContactedBefore2000
          || !c.commencedByOneYearAfterEffectiveDate then Result.noRelief
  else Result.notBarred

#guard limitationsOutcome { northridgeInsuranceClaim := true, barredSolelyByLimitationsAtEffectiveDate := true, insuredContactedBefore2000 := true, commencedByOneYearAfterEffectiveDate := true } == Result.notBarred
#guard limitationsOutcome { northridgeInsuranceClaim := false, barredSolelyByLimitationsAtEffectiveDate := true, insuredContactedBefore2000 := true, commencedByOneYearAfterEffectiveDate := true } == Result.noRelief
#guard limitationsOutcome { northridgeInsuranceClaim := true, barredSolelyByLimitationsAtEffectiveDate := true, insuredContactedBefore2000 := false, commencedByOneYearAfterEffectiveDate := true } == Result.noRelief
#guard limitationsOutcome { northridgeInsuranceClaim := true, barredSolelyByLimitationsAtEffectiveDate := true, insuredContactedBefore2000 := true, commencedByOneYearAfterEffectiveDate := false } == Result.noRelief
#guard limitationsOutcome { northridgeInsuranceClaim := true, barredSolelyByLimitationsAtEffectiveDate := true, insuredContactedBefore2000 := true, commencedByOneYearAfterEffectiveDate := true, litigatedToFinality := true } == Result.noRelief
#guard limitationsOutcome { northridgeInsuranceClaim := true, barredSolelyByLimitationsAtEffectiveDate := true, insuredContactedBefore2000 := true, commencedByOneYearAfterEffectiveDate := true, counselSignedSettlement := true } == Result.noRelief
#guard limitationsOutcome { northridgeInsuranceClaim := true, barredSolelyByLimitationsAtEffectiveDate := false } == Result.ordinaryPeriodUnchanged
#guard limitationsOutcome { northridgeInsuranceClaim := true, barredSolelyByLimitationsAtEffectiveDate := false, litigatedToFinality := true } == Result.ordinaryPeriodUnchanged
#guard limitationsOutcome {} == Result.noRelief

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- revived and filed in window (P01 P02 P03): revived claim commenced within one year
#guard (limitationsOutcome {northridgeInsuranceClaim := true, barredSolelyByLimitationsAtEffectiveDate := true, insuredContactedBefore2000 := true, commencedByOneYearAfterEffectiveDate := true} == Result.notBarred)

-- revived but filed too late (P01): must be commenced within one year
#guard (limitationsOutcome {northridgeInsuranceClaim := true, barredSolelyByLimitationsAtEffectiveDate := true, insuredContactedBefore2000 := true, commencedByOneYearAfterEffectiveDate := false} == Result.noRelief)

-- no pre-2000 contact (P02): revival only applies if insured contacted insurer before 2000
#guard (limitationsOutcome {northridgeInsuranceClaim := true, barredSolelyByLimitationsAtEffectiveDate := true, insuredContactedBefore2000 := false, commencedByOneYearAfterEffectiveDate := true} == Result.noRelief)

-- litigated to finality (P05 P06): excluded by (d)(1)
#guard (limitationsOutcome {northridgeInsuranceClaim := true, barredSolelyByLimitationsAtEffectiveDate := true, insuredContactedBefore2000 := true, commencedByOneYearAfterEffectiveDate := true, litigatedToFinality := true} == Result.noRelief)

-- counsel-signed settlement (P05 P07): excluded by (d)(2)
#guard (limitationsOutcome {northridgeInsuranceClaim := true, barredSolelyByLimitationsAtEffectiveDate := true, insuredContactedBefore2000 := true, commencedByOneYearAfterEffectiveDate := true, counselSignedSettlement := true} == Result.noRelief)

-- both exclusions (P06 P07): excluded
#guard (limitationsOutcome {northridgeInsuranceClaim := true, barredSolelyByLimitationsAtEffectiveDate := true, insuredContactedBefore2000 := true, commencedByOneYearAfterEffectiveDate := true, litigatedToFinality := true, counselSignedSettlement := true} == Result.noRelief)

-- not a Northridge claim (P01): only Northridge earthquake insurance claims revived
#guard (limitationsOutcome {northridgeInsuranceClaim := false, barredSolelyByLimitationsAtEffectiveDate := true, insuredContactedBefore2000 := true, commencedByOneYearAfterEffectiveDate := true} == Result.noRelief)

-- Northridge claim not time barred (P04): section does not alter period for claims not time barred
#guard (limitationsOutcome {northridgeInsuranceClaim := true, barredSolelyByLimitationsAtEffectiveDate := false, insuredContactedBefore2000 := true, commencedByOneYearAfterEffectiveDate := false} == Result.ordinaryPeriodUnchanged)

-- Northridge not barred, no contact (P04): nothing in section alters period of an action not time barred
#guard (limitationsOutcome {northridgeInsuranceClaim := true, barredSolelyByLimitationsAtEffectiveDate := false, insuredContactedBefore2000 := false} == Result.ordinaryPeriodUnchanged)

-- late and no contact (P01 P02): fails two conditions
#guard (limitationsOutcome {northridgeInsuranceClaim := true, barredSolelyByLimitationsAtEffectiveDate := true, insuredContactedBefore2000 := false, commencedByOneYearAfterEffectiveDate := false} == Result.noRelief)

-- late and settled (P01 P07): excluded and late
#guard (limitationsOutcome {northridgeInsuranceClaim := true, barredSolelyByLimitationsAtEffectiveDate := true, insuredContactedBefore2000 := true, commencedByOneYearAfterEffectiveDate := false, counselSignedSettlement := true} == Result.noRelief)

-- nothing (P01): not a Northridge claim
#guard (limitationsOutcome {northridgeInsuranceClaim := false, barredSolelyByLimitationsAtEffectiveDate := true} == Result.noRelief)

end CaliforniaLaw.CCP.S340_9
