/-!
# Civil Code § 1788.22

Status: **passed**

## The law

Stats. 2024, Ch. 522, Sec. 15 (SB 1286, 2023-24 session). In force from 2025-01-01.

**P01** (a) In connection with any covered credit extended to a person under an account:

**P02** (1) No such person shall attempt to consummate any covered credit transaction thereunder knowing that credit privileges under the account have been terminated or suspended.

**P03** (2) Each such person shall notify the creditor by telephone,
telegraph, letter, or any other reasonable means that an unauthorized use of the account has occurred or may occur as the result of loss or theft of a credit card, or other instrument identifying the account, within a reasonable time after that person’s discovery thereof, and shall reasonably assist the creditor in determining the facts and circumstances relating to any unauthorized use of the account.

**P04** (b) Each responsibility set forth in subdivision (a) shall apply only if and after the creditor clearly and conspicuously in writing discloses that responsibility to that person.
-/

/-!
## Choices made where the text is open

- Missing fact in header: "only if and after" the disclosure needs timing (disclosure before the conduct). The header has only yes/no disclosure flags, so timing is not modelled.
- Each duty is tied to its own disclosure; a single combined disclosure is assumed to set the matching flag.
-/

/-!
## Points a checker marked as unclear or missing

- The 'only after' timing of disclosure relative to the events is not represented. The model treats a disclosure at any time as activating the duty.
- Knowledge of termination or suspension (P02), discovery and timeliness (P03), the loss-or-theft trigger, and the duty to assist are not modeled. Only whether each duty applies is modeled.
-/

namespace CaliforniaLaw.CIV.S1788_22

/-- A person holding an account with covered credit (P01). -/
structure Case where
  /-- Covered credit has been extended to the person under the account (P01). -/
  coveredCredit : Bool := false
  /-- Creditor disclosed, clearly and conspicuously in writing, the duty not to attempt
      transactions after termination/suspension (P02, P04). -/
  disclosedNoAttemptDuty : Bool := false
  /-- Creditor disclosed, clearly and conspicuously in writing, the duty to notify of
      unauthorized use and assist (P03, P04). -/
  disclosedNotifyDuty : Bool := false
  deriving DecidableEq, Repr

/-- Whether the person is bound by the duty not to attempt a covered credit transaction knowing
    credit privileges are terminated or suspended (P02, P04). Does not cover whether the person
    actually knew or attempted. -/
/- "(a) In connection with any covered credit extended to a person under an account: (1) No such person shall attempt to consummate any covered credit transaction thereunder knowing that credit privileges under the account have been terminated or suspended. (b) Each responsibility set forth in subdivision (a) shall apply only if and after the creditor clearly and conspicuously in writing discloses that responsibility to that person." -/
def noAttemptDutyApplies (c : Case) : Bool :=
  c.coveredCredit && c.disclosedNoAttemptDuty

/-- Whether the person is bound by the duty to notify the creditor of loss or theft/unauthorized
    use and assist the creditor (P03, P04). Does not cover whether notice was timely. -/
/- "(2) Each such person shall notify the creditor ... that an unauthorized use of the account has occurred or may occur ... and shall reasonably assist the creditor ... (b) Each responsibility ... shall apply only if and after the creditor clearly and conspicuously in writing discloses that responsibility to that person." -/
def notifyDutyApplies (c : Case) : Bool :=
  c.coveredCredit && c.disclosedNotifyDuty

#guard noAttemptDutyApplies { coveredCredit := true, disclosedNoAttemptDuty := true }
#guard !noAttemptDutyApplies { coveredCredit := true, disclosedNoAttemptDuty := false }
#guard !noAttemptDutyApplies { coveredCredit := false, disclosedNoAttemptDuty := true }
#guard !noAttemptDutyApplies { coveredCredit := true, disclosedNotifyDuty := true }
#guard notifyDutyApplies { coveredCredit := true, disclosedNotifyDuty := true }
#guard !notifyDutyApplies { coveredCredit := true, disclosedNotifyDuty := false }
#guard !notifyDutyApplies { coveredCredit := false, disclosedNotifyDuty := true }
#guard !notifyDutyApplies { coveredCredit := true, disclosedNoAttemptDuty := true }
#guard !notifyDutyApplies {}
#guard !noAttemptDutyApplies {}

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no-attempt duty, covered and disclosed (P02 P04): applies after disclosure
#guard (noAttemptDutyApplies {coveredCredit := true, disclosedNoAttemptDuty := true} == true)

-- no-attempt duty, not disclosed (P04): only if disclosed
#guard (noAttemptDutyApplies {coveredCredit := true, disclosedNoAttemptDuty := false} == false)

-- no-attempt duty, only notify duty disclosed (P04): each responsibility disclosed separately
#guard (noAttemptDutyApplies {coveredCredit := true, disclosedNoAttemptDuty := false, disclosedNotifyDuty := true} == false)

-- no-attempt duty, not covered credit (P01): only covered credit
#guard (noAttemptDutyApplies {coveredCredit := false, disclosedNoAttemptDuty := true} == false)

-- no-attempt duty, defaults (P01 P04): not covered, not disclosed
#guard (noAttemptDutyApplies {} == false)

-- no-attempt duty, both disclosed (P02 P04): disclosed
#guard (noAttemptDutyApplies {coveredCredit := true, disclosedNoAttemptDuty := true, disclosedNotifyDuty := true} == true)

-- notify duty, covered and disclosed (P03 P04): applies after disclosure
#guard (notifyDutyApplies {coveredCredit := true, disclosedNotifyDuty := true} == true)

-- notify duty, not disclosed (P04): only if disclosed
#guard (notifyDutyApplies {coveredCredit := true, disclosedNotifyDuty := false} == false)

-- notify duty, only no-attempt disclosed (P04): each responsibility disclosed separately
#guard (notifyDutyApplies {coveredCredit := true, disclosedNoAttemptDuty := true, disclosedNotifyDuty := false} == false)

-- notify duty, not covered (P01): only covered credit
#guard (notifyDutyApplies {coveredCredit := false, disclosedNotifyDuty := true} == false)

-- notify duty, defaults (P01 P04): not covered, not disclosed
#guard (notifyDutyApplies {} == false)

-- notify duty, both disclosed (P03 P04): disclosed
#guard (notifyDutyApplies {coveredCredit := true, disclosedNoAttemptDuty := true, disclosedNotifyDuty := true} == true)

-- not covered, both disclosed (P01): only covered credit
#guard (noAttemptDutyApplies {coveredCredit := false, disclosedNoAttemptDuty := true, disclosedNotifyDuty := true} == false && notifyDutyApplies {coveredCredit := false, disclosedNoAttemptDuty := true, disclosedNotifyDuty := true} == false)

end CaliforniaLaw.CIV.S1788_22
