/-!
# Code of Civil Procedure § 425.19

Status: **passed**

## The law

Stats. 2023, Ch. 779, Sec. 1 (SB 439, 2023-24 session). In force from 2024-01-01.

**P01** (a) The Legislature finds and declares all of the following:

**P02** (1) The lack of affordable housing is a critical problem that threatens the economic, environmental, and social quality of life in California.

**P03** (2) It is in the public interest to encourage priority housing development projects in which 100 percent of the units, exclusive of any manager’s unit or units,
are reserved for lower income households, as defined in Section 50079.5 of the Health and Safety Code, and ensure such developments are not unnecessarily delayed or caused to fail through abuse of the judicial process.

**P04** To this end, this section shall be construed broadly.

**P05** (b) (1) (A) In all civil actions brought by any plaintiff to challenge the approval or permitting of a priority housing development project, including, but not limited to, actions brought pursuant to Section 21167 of the Public Resources Code, a defendant may bring a special motion to strike the whole or any part of a pleading.

**P06** The court shall deny the motion to strike if it determines that the plaintiff has established that there is a probability that the plaintiff will prevail on the claim.

**P07** (B) The
court shall make its determination on the special motion to strike based on the pleadings, and supporting and opposing affidavits stating the facts upon which the liability or defense is based.

**P08** Affidavits submitted with the pleadings may include a request for judicial notice of facts and documents relevant to the court’s determination.

**P09** (C) (i) If the court is unable to determine whether the plaintiff has established a probability that the plaintiff will prevail on the claim without reviewing the
administrative record in an action where the administrative record is required, the court shall make its determination on the special motion to strike based on the documents specified in subparagraph (B) and the administrative record, once prepared.

**P10** (ii) If the court determines that an administrative record is required for its decision, the moving party may, notwithstanding the 60-day filing requirement pursuant to paragraph (4) and without appealing an order denying a special motion to strike pursuant to paragraph (7), file the special motion to strike within 60 days of the service of the administrative record or, in the court’s discretion, at any later time it deems proper.

**P11** (D) If the court determines that the plaintiff has established a probability that the plaintiff will prevail on the claim, neither that determination nor the fact of that determination shall be admissible in evidence at any later stage of the case, or in any subsequent action, and no burden of proof or degree of proof otherwise applicable shall be affected by that determination in any later stage of the case or in any subsequent proceeding.

**P12** (2) In any action subject to paragraph (1), a prevailing defendant on a special motion to strike shall be entitled to recover that defendant’s attorney’s fees and costs.

**P13** If the court finds that a special motion to strike is frivolous or is solely intended to
cause unnecessary delay, the court shall award costs and reasonable attorney’s fees to a plaintiff prevailing on the motion, pursuant to Section 128.5.

**P14** (3) This subdivision does not apply to any enforcement action brought in the name of the people of the State of California by the
Attorney General, district attorney, or city attorney, acting as a public prosecutor.

**P15** (4) The special motion may be filed within 60 days of the service of the complaint or, in the court’s discretion, at any later time upon terms it deems proper.

**P16** The motion shall be scheduled by the clerk of the court for a hearing not more than 30 days after the service of the motion unless the docket conditions of the court require a later hearing.

**P17** (5) All discovery proceedings in the action shall be stayed upon the filing of a notice of motion made pursuant to this section.

**P18** The stay of discovery shall remain in effect until notice of entry of the order ruling on the motion.

**P19** The court, on noticed motion and for good cause shown, may order that specified discovery be conducted notwithstanding
this subdivision.

**P20** (6) For purposes of this section, “complaint” includes “cross-complaint” and “petition,” “plaintiff” includes “cross-complainant” and “petitioner,” and “defendant” includes “cross-defendant” and “respondent.”

**P21** (7) An order granting or denying a special motion to strike is appealable under Section 904.1.

**P22** (c) “Priority housing development” means a development in which 100 percent of the units, exclusive of any manager’s unit or units, will be reserved for lower income households, as defined in Section 50079.5 of the Health and Safety Code,
for at least 55 years.
-/

/-!
## Choices made where the text is open

- "This section shall be construed broadly" (P04): how far does it widen the definition of priority housing development or the motion's reach? I applied the text literally.
- A court order for "specified discovery" (P19) only lifts the stay for that discovery. I treated any such order as ending the stay (discoveryStayed is false). Is that right?
- P10 says the record-based 60-day window applies "notwithstanding" the 60-day rule in P15. I treated either window as timely, plus any late filing the court allows. Is that right?
- Is the fee outcome meant to depend on the motion being timely? I did not require it.
- The 55-year reservation is read as years ≥ 55, and 100 percent as exactly 100.
- If both defendantPrevailedOnMotion and plaintiffPrevailedOnMotion are true, which controls? I gave the defendant priority.
- P13 awards fees "pursuant to Section 128.5", which is outside this section. I did not model any extra conditions from it.
- The header has no field for whether an administrative record is "required" in the action. It only has the court's determination that it needs the record. A field for that may be missing.
- The header has no field for the 30-day hearing schedule (P16) or the docket conditions that can delay it.
- Whether the discovery stay continues for discovery not covered by the court's "specified discovery" order (P19).
-/

/-!
## Points a checker marked as unclear or missing

- P13 (frivolous-motion fees to a prevailing plaintiff) sits in paragraph (2), which opens 'In any action subject to paragraph (1)'. The code returns none when motionAvailable is false, e.g. a frivolous motion brought against a 50% lower-income project. Grammatically that opener may qualify only the first sentence (P12), so a plaintiff could still recover fees under P13. The code chose the narrower reading, which is fair.
- P19 lets the court allow only 'specified' discovery. The code treats any such order as lifting the whole stay. The facts cannot express a partial stay.
- P16 (hearing within 30 days unless docket conditions require later), P06 (deny on a showing of probability) and P11 (the finding is inadmissible later) are not modelled as outputs.
- motionTimely treats 'record needed' with daysFromRecordServiceToMotion defaulting to 0 as timely, even before the record is served. That is harmless, since P10 allows filing within 60 days.
-/

namespace CaliforniaLaw.CCP.S425_19

/-- Facts about one civil action and one special motion to strike. Days are whole days; no money fields. -/
structure Case where
  /-- Percent (0-100) of the development's units, exclusive of any manager's unit or units, that will be reserved for lower income households as defined in Health & Safety Code 50079.5 (P03, P22). -/
  lowerIncomeUnitPercent : Nat := 0
  /-- Number of years the units will be reserved for lower income households (P22: at least 55 years needed). -/
  reservationYears : Nat := 0
  /-- The action is a civil action brought by a plaintiff (including cross-complainant or petitioner, P20) to challenge the approval or permitting of the development (P05). -/
  challengesApprovalOrPermitting : Bool := false
  /-- The action is an enforcement action brought in the name of the People by the Attorney General, a district attorney, or a city attorney acting as public prosecutor (P14). -/
  publicProsecutorEnforcement : Bool := false
  /-- Days from service of the complaint (or cross-complaint/petition) to filing of the special motion to strike (P15). -/
  daysFromComplaintServiceToMotion : Nat := 0
  /-- The court, in its discretion, allows a later filing than 60 days after service of the complaint (P15). -/
  courtAllowsLateFiling : Bool := false
  /-- The court determined that it needs the administrative record (in an action where it is required) to decide the motion (P09, P10). -/
  administrativeRecordNeeded : Bool := false
  /-- Days from service of the administrative record to filing of the motion; only matters if the record was needed (P10). -/
  daysFromRecordServiceToMotion : Nat := 0
  /-- The court determined that the plaintiff has established a probability of prevailing on the claim (P06). -/
  plaintiffShowedProbabilityOfPrevailing : Bool := false
  /-- The defendant (including cross-defendant/respondent, P20) prevailed on the special motion (P12). -/
  defendantPrevailedOnMotion : Bool := false
  /-- The plaintiff prevailed on the special motion (P13). -/
  plaintiffPrevailedOnMotion : Bool := false
  /-- The court found the special motion frivolous or solely intended to cause unnecessary delay (P13). -/
  motionFrivolousOrForDelay : Bool := false
  /-- A notice of motion under this section has been filed and no notice of entry of the order ruling on it has yet occurred (P17, P18). -/
  motionPendingUnruled : Bool := false
  /-- The court, on noticed motion and for good cause, ordered specified discovery to proceed despite the stay (P19). -/
  courtOrderedDiscoveryDespiteStay : Bool := false
  deriving DecidableEq, Repr

/-- Whether the development is a "priority housing development" (P22) and the action is one in which a special motion to strike may be brought by a defendant (P05, P14). True only if: 100 percent of units (excluding manager's units) reserved for lower income households for at least 55 years, the action challenges approval or permitting, and it is not a public prosecutor enforcement action. Does NOT cover timing or outcome. -/
-- "'Priority housing development' means a development in which 100 percent of the units,
-- exclusive of any manager's unit or units, will be reserved for lower income households ...
-- for at least 55 years."  "In all civil actions brought by any plaintiff to challenge the
-- approval or permitting of a priority housing development project ... a defendant may bring
-- a special motion to strike"  "This subdivision does not apply to any enforcement action
-- brought in the name of the people ... acting as a public prosecutor."
def motionAvailable (c : Case) : Bool :=
  c.lowerIncomeUnitPercent == 100 && decide (55 ≤ c.reservationYears) &&
  c.challengesApprovalOrPermitting && !c.publicProsecutorEnforcement

/-- Whether the motion was filed in time without needing the court's discretion: within 60 days of service of the complaint (P15), or, when the court needs the administrative record, within 60 days of service of that record (P10). Late filing allowed by the court's discretion also counts as true. Does NOT cover whether the motion is available or wins. -/
-- "The special motion may be filed within 60 days of the service of the complaint or, in the
-- court's discretion, at any later time upon terms it deems proper."
-- "the moving party may, notwithstanding the 60-day filing requirement ... file the special
-- motion to strike within 60 days of the service of the administrative record or, in the
-- court's discretion, at any later time it deems proper."
def motionTimely (c : Case) : Bool :=
  decide (c.daysFromComplaintServiceToMotion ≤ 60) ||
  (c.administrativeRecordNeeded && decide (c.daysFromRecordServiceToMotion ≤ 60)) ||
  c.courtAllowsLateFiling

/-- Whether discovery in the action is currently stayed because of this motion (P17-P19): stayed while the motion is pending unless the court has ordered specified discovery. False if the motion is not available. -/
-- "All discovery proceedings in the action shall be stayed upon the filing of a notice of
-- motion ... until notice of entry of the order ruling on the motion. The court, on noticed
-- motion and for good cause shown, may order that specified discovery be conducted"
-- Plainest reading: a court order for specified discovery means discovery is not (fully) stayed.
def discoveryStayed (c : Case) : Bool :=
  motionAvailable c && c.motionPendingUnruled && !c.courtOrderedDiscoveryDespiteStay

/-- Who recovers attorney's fees and costs on the motion (P12, P13). -/
inductive FeeResult where
  /-- Defendant recovers fees and costs (P12). -/
  | defendantRecovers
  /-- Plaintiff is awarded costs and reasonable fees under Section 128.5 (P13). -/
  | plaintiffRecovers
  /-- Neither recovers under this section. -/
  | none
  deriving DecidableEq, Repr

/-- Fee outcome on the special motion: the prevailing defendant recovers fees and costs; a prevailing plaintiff gets fees only if the court found the motion frivolous or solely for delay; none if the motion is not available. Does NOT give an amount. -/
-- "a prevailing defendant on a special motion to strike shall be entitled to recover that
-- defendant's attorney's fees and costs. If the court finds that a special motion to strike is
-- frivolous or is solely intended to cause unnecessary delay, the court shall award costs and
-- reasonable attorney's fees to a plaintiff prevailing on the motion"
-- If both flags are set (inconsistent), defendant is checked first.
def feeResult (c : Case) : FeeResult :=
  if !motionAvailable c then FeeResult.none
  else if c.defendantPrevailedOnMotion then FeeResult.defendantRecovers
  else if c.plaintiffPrevailedOnMotion && c.motionFrivolousOrForDelay then FeeResult.plaintiffRecovers
  else FeeResult.none

private def base : Case :=
  { lowerIncomeUnitPercent := 100, reservationYears := 55, challengesApprovalOrPermitting := true }

#guard motionAvailable base == true
#guard motionAvailable { base with lowerIncomeUnitPercent := 99 } == false
#guard motionAvailable { base with reservationYears := 54 } == false
#guard motionAvailable { base with publicProsecutorEnforcement := true } == false
#guard motionTimely { base with daysFromComplaintServiceToMotion := 60 } == true
#guard motionTimely { base with daysFromComplaintServiceToMotion := 61 } == false
#guard motionTimely { base with daysFromComplaintServiceToMotion := 61, administrativeRecordNeeded := true, daysFromRecordServiceToMotion := 60 } == true
#guard motionTimely { base with daysFromComplaintServiceToMotion := 61, administrativeRecordNeeded := true, daysFromRecordServiceToMotion := 61 } == false
#guard motionTimely { base with daysFromComplaintServiceToMotion := 90, courtAllowsLateFiling := true } == true
#guard discoveryStayed { base with motionPendingUnruled := true } == true
#guard discoveryStayed { base with motionPendingUnruled := true, courtOrderedDiscoveryDespiteStay := true } == false
#guard discoveryStayed { base with motionPendingUnruled := false } == false
#guard feeResult { base with defendantPrevailedOnMotion := true } == FeeResult.defendantRecovers
#guard feeResult { base with plaintiffPrevailedOnMotion := true } == FeeResult.none
#guard feeResult { base with plaintiffPrevailedOnMotion := true, motionFrivolousOrForDelay := true } == FeeResult.plaintiffRecovers
#guard feeResult { base with lowerIncomeUnitPercent := 50, defendantPrevailedOnMotion := true } == FeeResult.none

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 100 percent 55 years challenge (P05 P22): priority housing, at least 55 years
#guard (motionAvailable { lowerIncomeUnitPercent := 100, reservationYears := 55, challengesApprovalOrPermitting := true } == true)

-- 99 percent (P22): must be 100 percent
#guard (motionAvailable { lowerIncomeUnitPercent := 99, reservationYears := 55, challengesApprovalOrPermitting := true } == false)

-- 54 years (P22): under 55 years
#guard (motionAvailable { lowerIncomeUnitPercent := 100, reservationYears := 54, challengesApprovalOrPermitting := true } == false)

-- 56 years (P22): over 55 years
#guard (motionAvailable { lowerIncomeUnitPercent := 100, reservationYears := 56, challengesApprovalOrPermitting := true } == true)

-- public prosecutor action (P14): subdivision does not apply
#guard (motionAvailable { lowerIncomeUnitPercent := 100, reservationYears := 55, challengesApprovalOrPermitting := true, publicProsecutorEnforcement := true } == false)

-- not a challenge to approval (P05): must challenge approval or permitting
#guard (motionAvailable { lowerIncomeUnitPercent := 100, reservationYears := 55, challengesApprovalOrPermitting := false } == false)

-- filed day 60 (P15): within 60 days
#guard (motionTimely { daysFromComplaintServiceToMotion := 60 } == true)

-- filed day 59 (P15): within 60 days
#guard (motionTimely { daysFromComplaintServiceToMotion := 59 } == true)

-- filed day 61 (P15): late
#guard (motionTimely { daysFromComplaintServiceToMotion := 61 } == false)

-- day 61 court allows (P15): court discretion
#guard (motionTimely { daysFromComplaintServiceToMotion := 61, courtAllowsLateFiling := true } == true)

-- record needed filed 60 days after record (P10): within 60 days of record
#guard (motionTimely { daysFromComplaintServiceToMotion := 200, administrativeRecordNeeded := true, daysFromRecordServiceToMotion := 60 } == true)

-- record needed filed 61 days after record (P10): late on both clocks
#guard (motionTimely { daysFromComplaintServiceToMotion := 200, administrativeRecordNeeded := true, daysFromRecordServiceToMotion := 61 } == false)

-- record not needed (P10 P15): record clock only when record needed
#guard (motionTimely { daysFromComplaintServiceToMotion := 90, administrativeRecordNeeded := false, daysFromRecordServiceToMotion := 10 } == false)

-- discovery stayed while pending (P17 P18): stay until notice of entry
#guard (discoveryStayed { lowerIncomeUnitPercent := 100, reservationYears := 55, challengesApprovalOrPermitting := true, motionPendingUnruled := true } == true)

-- court orders discovery (P19): good cause order
#guard (discoveryStayed { lowerIncomeUnitPercent := 100, reservationYears := 55, challengesApprovalOrPermitting := true, motionPendingUnruled := true, courtOrderedDiscoveryDespiteStay := true } == false)

-- motion ruled (P18): stay ended
#guard (discoveryStayed { lowerIncomeUnitPercent := 100, reservationYears := 55, challengesApprovalOrPermitting := true, motionPendingUnruled := false } == false)

-- motion not available no stay (P17): not available
#guard (discoveryStayed { lowerIncomeUnitPercent := 99, reservationYears := 55, challengesApprovalOrPermitting := true, motionPendingUnruled := true } == false)

-- defendant prevails (P12): entitled to fees and costs
#guard (feeResult { lowerIncomeUnitPercent := 100, reservationYears := 55, challengesApprovalOrPermitting := true, defendantPrevailedOnMotion := true } == FeeResult.defendantRecovers)

-- plaintiff prevails frivolous motion (P13): frivolous motion
#guard (feeResult { lowerIncomeUnitPercent := 100, reservationYears := 55, challengesApprovalOrPermitting := true, plaintiffPrevailedOnMotion := true, motionFrivolousOrForDelay := true } == FeeResult.plaintiffRecovers)

-- plaintiff prevails non-frivolous (P13): no fee award
#guard (feeResult { lowerIncomeUnitPercent := 100, reservationYears := 55, challengesApprovalOrPermitting := true, plaintiffPrevailedOnMotion := true, motionFrivolousOrForDelay := false } == FeeResult.none)

-- defendant prevails motion unavailable (P12 P14): subdivision does not apply
#guard (feeResult { lowerIncomeUnitPercent := 100, reservationYears := 55, challengesApprovalOrPermitting := true, publicProsecutorEnforcement := true, defendantPrevailedOnMotion := true } == FeeResult.none)

end CaliforniaLaw.CCP.S425_19
