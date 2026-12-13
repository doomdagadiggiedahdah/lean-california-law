/-!
# Civil Code § 3295

Status: **passed**

## The law

Stats. 1987, Ch. 1498, Sec. 6. In force from between 1987-01-01 and 1989-01-01 (exact day not in files).

**P01** (a) The court may, for good cause, grant any defendant a protective order requiring the plaintiff to produce evidence of a prima facie case of liability for damages pursuant to Section 3294, prior to the introduction of evidence of:

**P02** (1) The profits the defendant has gained by virtue of the wrongful course of conduct of the nature and type shown by the evidence.

**P03** (2) The financial condition of the defendant.

**P04** (b) Nothing in this section
shall prohibit the introduction of prima facie evidence to establish a case for damages pursuant to Section 3294.

**P05** (c) No pretrial discovery by the plaintiff shall be permitted with respect to the evidence referred to in paragraphs (1) and (2) of subdivision (a) unless the court enters an order permitting such discovery pursuant to this subdivision.

**P06** However, the plaintiff may subpoena documents or witnesses to be available at the trial for the purpose of establishing the profits or financial condition referred to in subdivision (a), and the defendant may be required to identify documents in the defendant’s possession which are relevant and admissible for that purpose and the witnesses employed by or related to the defendant who would be most competent to testify to those facts.

**P07** Upon motion by the plaintiff supported by appropriate affidavits and after a hearing, if the court deems a hearing to be necessary, the court may at any time enter an
order permitting the discovery otherwise prohibited by this subdivision if the court finds, on the basis of the supporting and opposing affidavits presented, that the plaintiff has established that there is a substantial probability that the plaintiff will prevail on the claim pursuant to Section 3294.

**P08** Such order shall not be considered to be a determination on the merits of the claim or any defense thereto and shall not be given in evidence or referred to at the trial.

**P09** (d) The court shall, on application of any defendant, preclude the admission of evidence of that defendant’s profits or financial condition until after the trier of fact returns a verdict for plaintiff awarding actual damages and finds that a defendant is guilty of malice, oppression, or fraud in accordance with Section 3294.

**P10** Evidence of profit and financial condition shall be admissible only as to the defendant or defendants found to be liable to the plaintiff and to be guilty
of malice, oppression, or fraud.

**P11** Evidence of profit and financial condition shall be presented to the same trier of fact that found for the plaintiff and found one or more defendants guilty of malice, oppression, or fraud.

**P12** (e) No claim for exemplary damages shall state an amount or amounts.

**P13** (f) The amendments to this section made by Senate Bill No. 241 of the 1987–88 Regular Session apply to all actions in which the initial trial has not commenced prior to January 1, 1988.
-/

/-!
## Choices made where the text is open

- Pretrial discovery: if the court entered an order without the plaintiff's motion or without the substantial-probability finding, is discovery still "permitted"? I required all three (motion, finding, order), since the text allows an order only on that basis.
- The header's fields for pretrial discovery do not say whether the discovery order was entered "at any time" before or after the hearing; not modelled.
- P10 and P11 are read as applying even when the defendant did not apply under (d); the header already states this reading. In (d) "a defendant is guilty" (any defendant) versus P10's "this defendant" differ; I used this defendant.
- "if the court deems a hearing to be necessary": no hearing field; ignored.
- Protective order: it requires the prima facie case before profit or financial-condition evidence; I did not add any extra rule for the "good cause" finding, which is taken as already made when protectiveOrderGranted is true.
- (f)/P13 and the 1988 cut-off: the header says the section does not govern if the initial trial began before 1988; I return none for all three functions.
- Whether P10/P11 restrict admissibility when no protective order and no (d) application were made: the words of P10/P11 read as general, but they sit in subdivision (d); the header adopts the general reading, which I followed.
- A discovery order entered without a motion or a substantial-probability finding: whether it still counts as permitting discovery.
-/

/-!
## Points a checker marked as unclear or missing

- financialEvidenceAdmissibleNow applies P10 and P11 (liability plus a guilt finding, and the same trier of fact) even when the defendant made no (d) application. That fits the unconditional wording of P10 and P11.
- P06 (trial subpoenas and identification of documents and witnesses) and P08 (the order is not a merits determination) are not modelled.
-/

namespace CaliforniaLaw.CIV.S3295

structure Case where
  /-- True if the action's initial trial began before January 1, 1988; then the 1987 amendments in this section do not apply (P13). -/
  initialTrialCommencedBefore1988 : Bool := false
  /-- True if the court granted this defendant a protective order for good cause requiring the plaintiff to produce a prima facie case of liability under Section 3294 before evidence of profits or financial condition (P01-P03). -/
  protectiveOrderGranted : Bool := false
  /-- True if the plaintiff has produced evidence of a prima facie case of liability for damages under Section 3294 (P01). Only matters with a protective order. -/
  primaFacieCaseProduced : Bool := false
  /-- True if the plaintiff seeks pretrial discovery of the defendant's profits or financial condition (P05). -/
  seeksPretrialDiscovery : Bool := false
  /-- True if the plaintiff moved for a discovery order supported by appropriate affidavits (P07). -/
  plaintiffMovedForDiscovery : Bool := false
  /-- True if the court found on the affidavits that the plaintiff established a substantial probability of prevailing on the Section 3294 claim (P07). -/
  courtFoundSubstantialProbability : Bool := false
  /-- True if the court actually entered an order permitting that discovery (P05, P07). The court may decline even after the finding. -/
  courtEnteredDiscoveryOrder : Bool := false
  /-- True if the defendant applied to preclude evidence of its profits or financial condition until after the verdict (P09). -/
  defendantAppliedToPreclude : Bool := false
  /-- True if the trier of fact has returned a verdict for the plaintiff awarding actual damages (P09). -/
  verdictActualDamages : Bool := false
  /-- True if the trier of fact has found this defendant guilty of malice, oppression or fraud under Section 3294 (P09, P10). -/
  foundGuiltyOfMaliceOppressionFraud : Bool := false
  /-- True if this defendant was found liable to the plaintiff (P10). -/
  defendantFoundLiable : Bool := false
  /-- True if the evidence would be presented to the same trier of fact that found for the plaintiff and found guilt (P11). -/
  sameTrierOfFact : Bool := true
  /-- True if a claim for exemplary damages states an amount or amounts (P12). -/
  claimStatesAmount : Bool := false
  deriving DecidableEq, Repr

/-- Whether pretrial discovery by the plaintiff of the defendant's profits or financial condition is permitted: true only if the court entered a discovery order (P05, P07). `none` if the initial trial began before 1988 (section not governing). Does not cover trial subpoenas or the identification of documents and witnesses (P06). -/
-- "No pretrial discovery by the plaintiff shall be permitted with respect to the evidence referred to
-- in paragraphs (1) and (2) of subdivision (a) unless the court enters an order permitting such
-- discovery pursuant to this subdivision."
-- "Upon motion by the plaintiff supported by appropriate affidavits ..., the court may at any time
-- enter an order permitting the discovery otherwise prohibited ... if the court finds ... that the
-- plaintiff has established that there is a substantial probability that the plaintiff will prevail"
-- Reading: an order "pursuant to this subdivision" needs the motion, the finding, and the entered order.
def pretrialDiscoveryPermitted (c : Case) : Option Bool :=
  if c.initialTrialCommencedBefore1988 then none
  else some (c.courtEnteredDiscoveryOrder && c.plaintiffMovedForDiscovery &&
    c.courtFoundSubstantialProbability)

/-- Whether evidence of the defendant's profits or financial condition may be admitted now (P01-P03, P09-P11). Reading adopted: P10 and P11 apply always, so it requires this defendant found liable AND guilty of malice, oppression or fraud, and the same trier of fact; if the defendant applied under (d) it also requires a verdict for the plaintiff with actual damages; if a protective order was granted it also requires the prima facie case to have been produced. `none` if the initial trial began before 1988. Does not cover other evidence rules. -/
-- "(a) The court may, for good cause, grant any defendant a protective order requiring the plaintiff
-- to produce evidence of a prima facie case of liability ... prior to the introduction of evidence of
-- (1) The profits ... (2) The financial condition of the defendant."
-- "(d) The court shall, on application of any defendant, preclude the admission of evidence of that
-- defendant's profits or financial condition until after the trier of fact returns a verdict for
-- plaintiff awarding actual damages and finds that a defendant is guilty of malice, oppression, or fraud"
-- "Evidence of profit and financial condition shall be admissible only as to the defendant or
-- defendants found to be liable to the plaintiff and to be guilty of malice, oppression, or fraud."
-- "... shall be presented to the same trier of fact that found for the plaintiff and found one or
-- more defendants guilty of malice, oppression, or fraud."
def financialEvidenceAdmissibleNow (c : Case) : Option Bool :=
  if c.initialTrialCommencedBefore1988 then none
  else some (c.defendantFoundLiable && c.foundGuiltyOfMaliceOppressionFraud && c.sameTrierOfFact &&
    ((!c.defendantAppliedToPreclude) || c.verdictActualDamages) &&
    ((!c.protectiveOrderGranted) || c.primaFacieCaseProduced))

/-- Whether a claim for exemplary damages is permitted in its form: false if it states an amount (P12). `none` if the initial trial began before 1988. -/
-- "(e) No claim for exemplary damages shall state an amount or amounts."
def claimFormAllowed (c : Case) : Option Bool :=
  if c.initialTrialCommencedBefore1988 then none
  else some (!c.claimStatesAmount)

-- Tests
#guard pretrialDiscoveryPermitted {} == some false
#guard pretrialDiscoveryPermitted { seeksPretrialDiscovery := true } == some false
#guard pretrialDiscoveryPermitted { plaintiffMovedForDiscovery := true, courtFoundSubstantialProbability := true, courtEnteredDiscoveryOrder := true } == some true
#guard pretrialDiscoveryPermitted { plaintiffMovedForDiscovery := true, courtFoundSubstantialProbability := true, courtEnteredDiscoveryOrder := false } == some false
#guard pretrialDiscoveryPermitted { plaintiffMovedForDiscovery := true, courtFoundSubstantialProbability := false, courtEnteredDiscoveryOrder := true } == some false
#guard pretrialDiscoveryPermitted { initialTrialCommencedBefore1988 := true, courtEnteredDiscoveryOrder := true } == none
#guard financialEvidenceAdmissibleNow { defendantFoundLiable := true, foundGuiltyOfMaliceOppressionFraud := true } == some true
#guard financialEvidenceAdmissibleNow { defendantFoundLiable := true, foundGuiltyOfMaliceOppressionFraud := false } == some false
#guard financialEvidenceAdmissibleNow { defendantFoundLiable := false, foundGuiltyOfMaliceOppressionFraud := true } == some false
#guard financialEvidenceAdmissibleNow { defendantFoundLiable := true, foundGuiltyOfMaliceOppressionFraud := true, sameTrierOfFact := false } == some false
#guard financialEvidenceAdmissibleNow { defendantFoundLiable := true, foundGuiltyOfMaliceOppressionFraud := true, defendantAppliedToPreclude := true } == some false
#guard financialEvidenceAdmissibleNow { defendantFoundLiable := true, foundGuiltyOfMaliceOppressionFraud := true, defendantAppliedToPreclude := true, verdictActualDamages := true } == some true
#guard financialEvidenceAdmissibleNow { defendantFoundLiable := true, foundGuiltyOfMaliceOppressionFraud := true, protectiveOrderGranted := true } == some false
#guard financialEvidenceAdmissibleNow { defendantFoundLiable := true, foundGuiltyOfMaliceOppressionFraud := true, protectiveOrderGranted := true, primaFacieCaseProduced := true } == some true
#guard financialEvidenceAdmissibleNow { initialTrialCommencedBefore1988 := true } == none
#guard claimFormAllowed {} == some true
#guard claimFormAllowed { claimStatesAmount := true } == some false
#guard claimFormAllowed { initialTrialCommencedBefore1988 := true, claimStatesAmount := true } == none

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- discovery with order (P05 P07): court entered order permitting discovery
#guard (pretrialDiscoveryPermitted {seeksPretrialDiscovery := true, plaintiffMovedForDiscovery := true, courtFoundSubstantialProbability := true, courtEnteredDiscoveryOrder := true} == some true)

-- discovery without order (P05): no pretrial discovery unless order entered
#guard (pretrialDiscoveryPermitted {seeksPretrialDiscovery := true} == some false)

-- finding made but no order entered (P05 P07): court may but need not enter order
#guard (pretrialDiscoveryPermitted {seeksPretrialDiscovery := true, plaintiffMovedForDiscovery := true, courtFoundSubstantialProbability := true, courtEnteredDiscoveryOrder := false} == some false)

-- discovery, trial before 1988 (P13): section not governing
#guard (pretrialDiscoveryPermitted {initialTrialCommencedBefore1988 := true, courtEnteredDiscoveryOrder := true} == (none : Option Bool))

-- evidence admissible: liable, guilty, same trier (P10 P11): liable and guilty, same trier
#guard (financialEvidenceAdmissibleNow {defendantFoundLiable := true, foundGuiltyOfMaliceOppressionFraud := true, sameTrierOfFact := true} == some true)

-- not found liable (P10): only as to defendants found liable
#guard (financialEvidenceAdmissibleNow {defendantFoundLiable := false, foundGuiltyOfMaliceOppressionFraud := true, sameTrierOfFact := true} == some false)

-- not found guilty (P10): only as to defendants found guilty
#guard (financialEvidenceAdmissibleNow {defendantFoundLiable := true, foundGuiltyOfMaliceOppressionFraud := false, sameTrierOfFact := true} == some false)

-- different trier of fact (P11): must go to same trier of fact
#guard (financialEvidenceAdmissibleNow {defendantFoundLiable := true, foundGuiltyOfMaliceOppressionFraud := true, sameTrierOfFact := false} == some false)

-- applied to preclude, no actual damages verdict (P09): precluded until verdict awarding actual damages
#guard (financialEvidenceAdmissibleNow {defendantAppliedToPreclude := true, verdictActualDamages := false, defendantFoundLiable := true, foundGuiltyOfMaliceOppressionFraud := true} == some false)

-- applied to preclude, verdict and guilt (P09 P10 P11): conditions met
#guard (financialEvidenceAdmissibleNow {defendantAppliedToPreclude := true, verdictActualDamages := true, defendantFoundLiable := true, foundGuiltyOfMaliceOppressionFraud := true} == some true)

-- protective order, no prima facie case (P01): prima facie case must come first
#guard (financialEvidenceAdmissibleNow {protectiveOrderGranted := true, primaFacieCaseProduced := false, defendantFoundLiable := true, foundGuiltyOfMaliceOppressionFraud := true} == some false)

-- protective order, prima facie produced (P01 P10 P11): all conditions met
#guard (financialEvidenceAdmissibleNow {protectiveOrderGranted := true, primaFacieCaseProduced := true, defendantFoundLiable := true, foundGuiltyOfMaliceOppressionFraud := true} == some true)

-- evidence, trial before 1988 (P13): section not governing
#guard (financialEvidenceAdmissibleNow {initialTrialCommencedBefore1988 := true, defendantFoundLiable := true, foundGuiltyOfMaliceOppressionFraud := true} == (none : Option Bool))

-- claim states amount (P12): no claim shall state an amount
#guard (claimFormAllowed {claimStatesAmount := true} == some false)

-- claim states no amount (P12): allowed
#guard (claimFormAllowed {claimStatesAmount := false} == some true)

-- claim form, trial before 1988 (P13): section not governing
#guard (claimFormAllowed {initialTrialCommencedBefore1988 := true, claimStatesAmount := true} == (none : Option Bool))

end CaliforniaLaw.CIV.S3295
