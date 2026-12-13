/-!
# Code of Civil Procedure § 425.55

Status: **passed**

## The law

Stats. 2015, Ch. 755, Sec. 6 (AB 1521, 2015-16 session). In force from 2015-10-10.

**P01** (a) The Legislature finds and declares all of the following:

**P02** (1) Protection of the civil rights of persons with disabilities is of the utmost importance to this state, and private enforcement is the essential means of achieving that goal, as the law has been designed.

**P03** (2) According to information from the California Commission on
Disability Access, more than one-half, or 54 percent, of all construction-related accessibility complaints filed between 2012 and 2014 were filed by two law firms.

**P04** Forty-six percent of all complaints were filed by a total of 14 parties.

**P05** Therefore, a very small number of plaintiffs have filed a disproportionately large number of the construction-related accessibility claims in the state, from 70 to 300 lawsuits each year.

**P06** Moreover, these lawsuits are frequently filed against small businesses on the basis of boilerplate complaints, apparently seeking quick cash settlements rather than correction of the accessibility violation.

**P07** This practice unfairly taints the reputation of other innocent disabled consumers who are merely trying to go about their daily lives accessing public accommodations as they are entitled to have full and equal access under the state’s Unruh Civil Rights Act (Section 51 of the Civil Code) and the federal Americans with Disability Act of 1990 (Public Law 101-336).

**P08** (3) Therefore, given these special and unique circumstances, the provisions of this section are warranted for this limited group of plaintiffs.

**P09** (b) For the purposes of this article, “high-frequency litigant” means a person, except as specified in paragraph (3), who utilizes court resources in actions arising from alleged construction-related access violations at such a high level that it is appropriate that additional safeguards apply so as to ensure that the claims are warranted.

**P10** A “high-frequency litigant” means one or more of the following:

**P11** (1) A plaintiff who has filed 10 or more complaints alleging a construction-related accessibility violation within the 12-month period immediately preceding the filing of the current complaint alleging a construction-related accessibility violation.

**P12** (2) An attorney who has represented as attorney of record 10 or more high-frequency litigant plaintiffs in actions that were resolved within the 12-month period immediately preceding the filing of the current complaint alleging a construction-related accessibility violation, excluding all of the following actions:

**P13** (A) An action in which an early evaluation conference was held pursuant to Section 55.54 of the Civil Code.

**P14** (B) An action in which judgment was entered in favor of the plaintiff.

**P15** (C) An action in which the construction-related accessibility violations alleged in the complaint were remedied in whole or in part, or a favorable result was achieved, after the plaintiff filed a complaint or provided a demand letter, as defined in Section 55.3 of the
Civil Code.

**P16** (3) This section does not apply to an attorney employed or retained by a qualified legal services project or a qualified support center, as defined in Section 6213 of the Business and Professions Code, when acting within the scope of employment to represent a client in asserting a construction-related accessibility claim, or the client in such a case.
-/

/-!
## Choices made where the text is open

- Exclusions (A)-(C) in P12: read as any single one excludes the action (not all three required). Confirm.
- P12 "10 or more high-frequency litigant plaintiffs": counted as 10 distinct clients, per the header. Confirm.
- P16 exempts "the client" too; the header folds this into one flag legalServicesExempt. Confirm that exemption overrides both prongs.
- P09 says a high-frequency litigant uses court resources "at such a high level that it is appropriate" for safeguards; plainest reading: the P10 numeric tests decide it, with no separate court finding.
- Moment at which a client counts as high-frequency (P12) is fixed by the header; the text does not say.
- P16 exempts a legal services attorney "when acting within the scope of employment"; whether a person who is also a plaintiff with 10+ complaints in their own right loses high-frequency status because they are a legal services attorney in another role is unclear, so attorney-and-plaintiff exempt combinations are left out.
-/

/-!
## Points a checker marked as unclear or missing

- The section does not say at what moment a client must have been a high-frequency litigant for P12 (when the prior action was filed, when it was resolved, or when the current complaint was filed). The code fixes this as when the prior action was filed, through the clientWasHighFrequency input.
- P12 counts '10 or more high-frequency litigant plaintiffs'. The code counts distinct clients rather than actions, which is a fair reading of 'plaintiffs'.
- legalServicesExempt is one Bool. It merges the P16 conditions (employed or retained by a qualified project or support center, acting within scope, representing a client asserting an accessibility claim, or being the client in such a case), so those conditions are not checked separately. The answer is right only if the user evaluates them correctly.
-/

namespace CaliforniaLaw.CCP.S425_55

/-- One resolved action in which an attorney was attorney of record for a plaintiff (P12-P15). -/
structure PriorAction where
  /-- Identifier of the client plaintiff; actions with the same number are for the same plaintiff (P12). -/
  clientId : Nat := 0
  /-- The client plaintiff was a high-frequency litigant under paragraph (1) of subdivision (b) (10 or more accessibility complaints in the 12 months before filing) when this prior action was filed (P12; the section does not state the moment, this reading is fixed here). -/
  clientWasHighFrequency : Bool := false
  /-- The action was resolved within the 12 months immediately preceding the filing of the current complaint (P12). -/
  resolvedWithin12Months : Bool := false
  /-- An early evaluation conference was held under Civil Code 55.54 (P13). -/
  earlyEvaluationConferenceHeld : Bool := false
  /-- Judgment was entered in favor of the plaintiff (P14). -/
  judgmentForPlaintiff : Bool := false
  /-- The alleged violations were remedied in whole or part, or a favorable result was achieved, after the complaint or demand letter (P15). -/
  remediedOrFavorableResult : Bool := false
  deriving DecidableEq, Repr

/-- Facts about a person and the current construction-related accessibility complaint (P09-P16). -/
structure Case where
  /-- The person is a plaintiff in the current complaint (P11). -/
  isPlaintiff : Bool := false
  /-- Number of complaints alleging construction-related accessibility violations the plaintiff filed in the 12 months immediately preceding the current complaint (P11). -/
  plaintiffComplaintsInPrior12Months : Nat := 0
  /-- The person is an attorney of record in the current matter (P12). -/
  isAttorney : Bool := false
  /-- The attorney's actions as attorney of record for plaintiffs (P12-P15). -/
  attorneyActions : List PriorAction := []
  /-- The attorney is employed or retained by a qualified legal services project or qualified support center (B&P 6213) and acts within scope of employment, or the person is the client in such a case (P16). -/
  legalServicesExempt : Bool := false
  deriving DecidableEq, Repr

/-- An action counts toward the attorney's total: client was a high-frequency
plaintiff, resolved in the 12 months, and none of the P13-P15 exclusions applies. -/
def actionCounts (a : PriorAction) : Bool :=
  a.clientWasHighFrequency && a.resolvedWithin12Months &&
  !a.earlyEvaluationConferenceHeld && !a.judgmentForPlaintiff && !a.remediedOrFavorableResult

/-- True if the person is a "high-frequency litigant" (P10-P12, P16): a plaintiff with 10 or more complaints in the prior 12 months, or an attorney who represented 10 or more DISTINCT high-frequency plaintiffs (by clientId) in actions resolved within the prior 12 months that are not excluded (no early evaluation conference, no judgment for plaintiff, no remedy or favorable result); false if exempt under P16.
Does NOT cover what additional safeguards then apply. -/
-- (b)(1) "A plaintiff who has filed 10 or more complaints ... within the 12-month period"
-- (b)(2) "An attorney who has represented as attorney of record 10 or more high-frequency litigant plaintiffs
--   in actions that were resolved within the 12-month period ..., excluding all of the following actions: (A) ... (B) ... (C) ..."
-- (b)(3) "This section does not apply to an attorney employed or retained by a qualified legal services project ..., or the client in such a case."
-- "one or more of the following": either prong suffices. Exclusions are read as any-one-excludes.
def isHighFrequencyLitigant (c : Case) : Bool :=
  if c.legalServicesExempt then false
  else
    (c.isPlaintiff && decide (c.plaintiffComplaintsInPrior12Months ≥ 10)) ||
    (c.isAttorney &&
      decide (((c.attorneyActions.filter actionCounts).map (·.clientId)).eraseDups.length ≥ 10))

private def mkActs (n : Nat) : List PriorAction :=
  (List.range n).map fun i =>
    { clientId := i, clientWasHighFrequency := true, resolvedWithin12Months := true }

#guard isHighFrequencyLitigant { isPlaintiff := true, plaintiffComplaintsInPrior12Months := 10 } == true
#guard isHighFrequencyLitigant { isPlaintiff := true, plaintiffComplaintsInPrior12Months := 9 } == false
#guard isHighFrequencyLitigant { isPlaintiff := true, plaintiffComplaintsInPrior12Months := 11 } == true
#guard isHighFrequencyLitigant { isPlaintiff := true, plaintiffComplaintsInPrior12Months := 50, legalServicesExempt := true } == false
#guard isHighFrequencyLitigant { isAttorney := true, attorneyActions := mkActs 10 } == true
#guard isHighFrequencyLitigant { isAttorney := true, attorneyActions := mkActs 9 } == false
#guard isHighFrequencyLitigant { isAttorney := true, attorneyActions := mkActs 9 ++ [{ clientId := 0, clientWasHighFrequency := true, resolvedWithin12Months := true }] } == false
#guard isHighFrequencyLitigant { isAttorney := true, attorneyActions := mkActs 9 ++ [{ clientId := 99, clientWasHighFrequency := true, resolvedWithin12Months := true, judgmentForPlaintiff := true }] } == false
#guard isHighFrequencyLitigant { isAttorney := true, attorneyActions := mkActs 9 ++ [{ clientId := 99, clientWasHighFrequency := true, resolvedWithin12Months := false }] } == false
#guard isHighFrequencyLitigant { isAttorney := true, attorneyActions := mkActs 9 ++ [{ clientId := 99, clientWasHighFrequency := false, resolvedWithin12Months := true }] } == false
#guard isHighFrequencyLitigant { isAttorney := true, attorneyActions := mkActs 9 ++ [{ clientId := 99, clientWasHighFrequency := true, resolvedWithin12Months := true }] } == true
#guard isHighFrequencyLitigant { isAttorney := true, attorneyActions := mkActs 10, legalServicesExempt := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- plaintiff exactly 10 complaints (P10 P11): 10 or more complaints
#guard (isHighFrequencyLitigant {isPlaintiff := true, plaintiffComplaintsInPrior12Months := 10} == true)

-- plaintiff 9 complaints (P11): one under 10
#guard (isHighFrequencyLitigant {isPlaintiff := true, plaintiffComplaintsInPrior12Months := 9} == false)

-- plaintiff 11 complaints (P11): over 10
#guard (isHighFrequencyLitigant {isPlaintiff := true, plaintiffComplaintsInPrior12Months := 11} == true)

-- plaintiff 0 complaints (P11): no prior complaints
#guard (isHighFrequencyLitigant {isPlaintiff := true} == false)

-- not plaintiff nor attorney, 10 complaints (P11): paragraph (1) covers a plaintiff only
#guard (isHighFrequencyLitigant {plaintiffComplaintsInPrior12Months := 10} == false)

-- plaintiff 20 complaints but legal services client (P11 P16): section does not apply to the client of a qualified legal services project
#guard (isHighFrequencyLitigant {isPlaintiff := true, plaintiffComplaintsInPrior12Months := 20, legalServicesExempt := true} == false)

-- attorney 10 distinct HF clients (P12): 10 high-frequency plaintiffs in actions resolved in prior 12 months
#guard (isHighFrequencyLitigant {isAttorney := true, attorneyActions := (List.range 10).map (fun i => ({clientId := i, clientWasHighFrequency := true, resolvedWithin12Months := true} : PriorAction))} == true)

-- attorney 9 distinct HF clients (P12): one under 10
#guard (isHighFrequencyLitigant {isAttorney := true, attorneyActions := (List.range 9).map (fun i => ({clientId := i, clientWasHighFrequency := true, resolvedWithin12Months := true} : PriorAction))} == false)

-- attorney 11 distinct HF clients (P12): over 10
#guard (isHighFrequencyLitigant {isAttorney := true, attorneyActions := (List.range 11).map (fun i => ({clientId := i, clientWasHighFrequency := true, resolvedWithin12Months := true} : PriorAction))} == true)

-- attorney 10 actions for one client (P12): counts plaintiffs, not actions: only 1 plaintiff
#guard (isHighFrequencyLitigant {isAttorney := true, attorneyActions := (List.range 10).map (fun _ => ({clientId := 0, clientWasHighFrequency := true, resolvedWithin12Months := true} : PriorAction))} == false)

-- attorney 9 clients plus duplicate (P12): 10 actions but only 9 distinct plaintiffs
#guard (isHighFrequencyLitigant {isAttorney := true, attorneyActions := (List.range 9).map (fun i => ({clientId := i, clientWasHighFrequency := true, resolvedWithin12Months := true} : PriorAction)) ++ [({clientId := 0, clientWasHighFrequency := true, resolvedWithin12Months := true} : PriorAction)]} == false)

-- attorney 10 clients, one not high-frequency (P12): only 9 high-frequency litigant plaintiffs
#guard (isHighFrequencyLitigant {isAttorney := true, attorneyActions := (List.range 9).map (fun i => ({clientId := i, clientWasHighFrequency := true, resolvedWithin12Months := true} : PriorAction)) ++ [({clientId := 9, resolvedWithin12Months := true} : PriorAction)]} == false)

-- attorney 10 clients, one resolved earlier (P12): only 9 actions resolved within the 12-month period
#guard (isHighFrequencyLitigant {isAttorney := true, attorneyActions := (List.range 9).map (fun i => ({clientId := i, clientWasHighFrequency := true, resolvedWithin12Months := true} : PriorAction)) ++ [({clientId := 9, clientWasHighFrequency := true} : PriorAction)]} == false)

-- attorney 10 clients, one with early evaluation conference (P12 P13): EEC action excluded, leaving 9
#guard (isHighFrequencyLitigant {isAttorney := true, attorneyActions := (List.range 9).map (fun i => ({clientId := i, clientWasHighFrequency := true, resolvedWithin12Months := true} : PriorAction)) ++ [({clientId := 9, clientWasHighFrequency := true, resolvedWithin12Months := true, earlyEvaluationConferenceHeld := true} : PriorAction)]} == false)

-- attorney 10 clients, one judgment for plaintiff (P12 P14): judgment-for-plaintiff action excluded, leaving 9
#guard (isHighFrequencyLitigant {isAttorney := true, attorneyActions := (List.range 9).map (fun i => ({clientId := i, clientWasHighFrequency := true, resolvedWithin12Months := true} : PriorAction)) ++ [({clientId := 9, clientWasHighFrequency := true, resolvedWithin12Months := true, judgmentForPlaintiff := true} : PriorAction)]} == false)

-- attorney 10 clients, one remedied (P12 P15): remedied action excluded, leaving 9
#guard (isHighFrequencyLitigant {isAttorney := true, attorneyActions := (List.range 9).map (fun i => ({clientId := i, clientWasHighFrequency := true, resolvedWithin12Months := true} : PriorAction)) ++ [({clientId := 9, clientWasHighFrequency := true, resolvedWithin12Months := true, remediedOrFavorableResult := true} : PriorAction)]} == false)

-- attorney 11 clients, one with EEC (P12 P13): 10 remain after exclusion
#guard (isHighFrequencyLitigant {isAttorney := true, attorneyActions := (List.range 10).map (fun i => ({clientId := i, clientWasHighFrequency := true, resolvedWithin12Months := true} : PriorAction)) ++ [({clientId := 10, clientWasHighFrequency := true, resolvedWithin12Months := true, earlyEvaluationConferenceHeld := true} : PriorAction)]} == true)

-- attorney 10 clients, client 0 also has an excluded action (P12 P14): excluding the extra action still leaves 10 distinct plaintiffs in qualifying actions
#guard (isHighFrequencyLitigant {isAttorney := true, attorneyActions := (List.range 10).map (fun i => ({clientId := i, clientWasHighFrequency := true, resolvedWithin12Months := true} : PriorAction)) ++ [({clientId := 0, clientWasHighFrequency := true, resolvedWithin12Months := true, judgmentForPlaintiff := true} : PriorAction)]} == true)

-- attorney 10 clients but exempt (P12 P16): qualified legal services attorney exempt
#guard (isHighFrequencyLitigant {isAttorney := true, legalServicesExempt := true, attorneyActions := (List.range 10).map (fun i => ({clientId := i, clientWasHighFrequency := true, resolvedWithin12Months := true} : PriorAction))} == false)

-- not attorney, has 10 qualifying actions (P12): paragraph (2) covers an attorney
#guard (isHighFrequencyLitigant {attorneyActions := (List.range 10).map (fun i => ({clientId := i, clientWasHighFrequency := true, resolvedWithin12Months := true} : PriorAction))} == false)

-- plaintiff 9 and attorney 10 (P10 P11 P12): one or more of the definitions suffices
#guard (isHighFrequencyLitigant {isPlaintiff := true, plaintiffComplaintsInPrior12Months := 9, isAttorney := true, attorneyActions := (List.range 10).map (fun i => ({clientId := i, clientWasHighFrequency := true, resolvedWithin12Months := true} : PriorAction))} == true)

-- plaintiff 10 and attorney 9 (P10 P11 P12): plaintiff prong met
#guard (isHighFrequencyLitigant {isPlaintiff := true, plaintiffComplaintsInPrior12Months := 10, isAttorney := true, attorneyActions := (List.range 9).map (fun i => ({clientId := i, clientWasHighFrequency := true, resolvedWithin12Months := true} : PriorAction))} == true)

-- attorney with no actions (P12): zero plaintiffs
#guard (isHighFrequencyLitigant {isAttorney := true} == false)

end CaliforniaLaw.CCP.S425_55
