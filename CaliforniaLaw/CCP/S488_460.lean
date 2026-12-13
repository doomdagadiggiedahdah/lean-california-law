/-!
# Code of Civil Procedure § 488.460

Status: **passed**

## The law

Stats. 2012, Ch. 484, Sec. 3 (AB 2364, 2011-12 session). In force from 2013-01-01.

**P01** (a) Subject to Sections 488.465 and 684.115, to attach property in a safe-deposit box, the levying officer shall personally serve a copy of the writ of attachment and a notice of attachment on the financial institution with which the safe-deposit box is maintained.

**P02** (b) At the time of levy or promptly thereafter, the levying officer
shall serve a copy of the writ of attachment and a notice of attachment on any third person in whose name the safe-deposit box stands.

**P03** (c) During the time the attachment lien is in effect, the financial institution may not permit the removal of any of the contents of the safe-deposit box except as directed by the levying officer.

**P04** (d) Upon receipt of a garnishee’s memorandum from the financial institution, as required by Section 488.610, indicating a safe-deposit box is under levy, the levying officer shall promptly mail a written notice to the judgment creditor demanding an additional fee as required by Section 26723 of the Government Code, plus the costs to open the safe-deposit box and seize and store the contents.

**P05** The levying officer shall release the levy on the safe-deposit box if the plaintiff does not pay the required fee, plus costs, within three business days plus the
extended time period specified in subdivision (a) of Section 1013 for service by mail by the levying officer.

**P06** (e) The levying officer may first give the person in whose name the safe-deposit box stands an opportunity to open the safe-deposit box to permit the removal pursuant to the attachment of the attached property.

**P07** The financial institution may refuse to permit the forcible opening of the safe-deposit box to permit the removal of the attached property unless the plaintiff or levying officer pays in advance the cost of forcibly opening the safe-deposit box and of repairing any damage caused thereby.

**P08** (f) During the time the attachment lien is in effect, the financial institution is not liable to any person for any of the following:

**P09** (1) Performance of the duties of a garnishee under the attachment.

**P10** (2) Refusal to permit access to the safe-deposit box by the person in whose name it stands.

**P11** (3) Removal of any of the contents of the safe-deposit box pursuant to the attachment.

**P12** (g) If the levying officer removes any property from the safe-deposit box to satisfy the levy, but allows other property to remain in the safe-deposit box, the attachment lien is released automatically with respect to any property that remains in the safe-deposit box.
-/

/-!
## Choices made where the text is open

- P05: the paragraph has no subdivision letter; I read it as belonging to (d). Release is modelled as required only when the demand was mailed, the period has elapsed and no timely payment was made.
- P12: "removes any property ... but allows other property to remain" is read as at least one item removed and at least one remaining; the release covers all remaining items.
- Header: the fee demand in P04 is triggered by the garnishee's memorandum; mustReleaseLevy does not itself require garnisheeMemoReceived (feeDemandMailed is assumed to imply it).
- Whether release under P05 also requires that the garnishee's memorandum was received (P04) when a demand was nevertheless mailed; all release cases here set the memo as received.
-/

/-!
## Points a checker marked as unclear or missing

- if the fee was paid within the period but without the full costs, the text treats it as unpaid. The code relies on the caller to set feePaidWithinPeriod=false in that case, which the field's description supports.
- the duties to serve the writ (P01, P02, including the 488.465/684.115 carve-outs), the officer's option to let the box holder open the box (P06), the institution's right to demand forcible-opening and repair costs in advance (P07), and its immunities (P08-P11) are not modeled. No function's answer depends on them, so they are omissions rather than errors.
-/

namespace CaliforniaLaw.CCP.S488_460

/-- Facts about one levy on a safe-deposit box under an attachment (CCP 488.460). -/
structure Case where
  /-- P03: the attachment lien on the box is currently in effect. -/
  lienInEffect : Bool := true
  /-- P03: the levying officer has directed the removal of the contents in question. -/
  removalDirectedByLevyingOfficer : Bool := false
  /-- P04: the levying officer has received a garnishee's memorandum (Section 488.610) from the institution saying the box is under levy. -/
  garnisheeMemoReceived : Bool := false
  /-- P04: the levying officer has mailed the judgment creditor the written notice demanding the additional fee (Gov. Code 26723) plus costs to open, seize and store. -/
  feeDemandMailed : Bool := false
  /-- P05: the plaintiff paid the required fee plus costs within three business days plus the extended period for service by mail in CCP 1013(a), counted from the mailing of the demand. False if unpaid or paid late. -/
  feePaidWithinPeriod : Bool := false
  /-- P05: the three business days plus the 1013(a) extension have fully elapsed since the demand was mailed. -/
  feePeriodElapsed : Bool := false
  /-- P12: number of items of property the levying officer removed from the box to satisfy the levy. -/
  itemsRemoved : Nat := 0
  /-- P12: number of items of property that remain in the box after the removal. -/
  itemsRemaining : Nat := 0
  deriving DecidableEq, Repr

/-- Must the levying officer release the levy on the box (P04, P05)? True only when the fee demand was mailed, the payment period has fully elapsed, and the fee plus costs was not paid within it. Does not cover other reasons for release (Sections 488.465, 684.115) or service duties. -/
-- "The levying officer shall release the levy on the safe-deposit box if the plaintiff does not
-- pay the required fee, plus costs, within three business days plus the extended time period..."
def mustReleaseLevy (c : Case) : Bool :=
  c.feeDemandMailed && c.feePeriodElapsed && !c.feePaidWithinPeriod

/-- Number of items still in the box whose attachment lien is automatically released under P12: the remaining items if the officer removed at least one item to satisfy the levy and left others, otherwise 0. Does not cover release for other reasons. -/
-- "If the levying officer removes any property from the safe-deposit box to satisfy the levy, but
-- allows other property to remain in the safe-deposit box, the attachment lien is released
-- automatically with respect to any property that remains in the safe-deposit box."
def itemsAutoReleased (c : Case) : Nat :=
  if c.itemsRemoved ≥ 1 && c.itemsRemaining ≥ 1 then c.itemsRemaining else 0

/-- May the financial institution permit removal of box contents (P03)? Only if the lien is not in effect or the levying officer directed the removal. Does not cover forcible-opening cost advances (P07) or institutional liability. -/
-- "During the time the attachment lien is in effect, the financial institution may not permit the
-- removal of any of the contents of the safe-deposit box except as directed by the levying officer."
def institutionMayPermitRemoval (c : Case) : Bool :=
  !c.lienInEffect || c.removalDirectedByLevyingOfficer

#guard mustReleaseLevy { feeDemandMailed := true, feePeriodElapsed := true } = true
#guard mustReleaseLevy { feeDemandMailed := true, feePeriodElapsed := true, feePaidWithinPeriod := true } = false
#guard mustReleaseLevy { feeDemandMailed := true, feePeriodElapsed := false } = false
#guard mustReleaseLevy { feeDemandMailed := false, feePeriodElapsed := true } = false
#guard itemsAutoReleased { itemsRemoved := 1, itemsRemaining := 1 } = 1
#guard itemsAutoReleased { itemsRemoved := 3, itemsRemaining := 5 } = 5
#guard itemsAutoReleased { itemsRemoved := 0, itemsRemaining := 4 } = 0
#guard itemsAutoReleased { itemsRemoved := 2, itemsRemaining := 0 } = 0
#guard institutionMayPermitRemoval {} = false
#guard institutionMayPermitRemoval { removalDirectedByLevyingOfficer := true } = true
#guard institutionMayPermitRemoval { lienInEffect := false } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- fee unpaid after period elapsed (P04 P05): plaintiff did not pay within three business days plus mail extension, so officer shall release
#guard (mustReleaseLevy {garnisheeMemoReceived := true, feeDemandMailed := true, feePeriodElapsed := true, feePaidWithinPeriod := false} == true)

-- fee paid within period (P05): release only if plaintiff does not pay within the period
#guard (mustReleaseLevy {garnisheeMemoReceived := true, feeDemandMailed := true, feePeriodElapsed := true, feePaidWithinPeriod := true} == false)

-- period not yet elapsed (P05): plaintiff still has time to pay
#guard (mustReleaseLevy {garnisheeMemoReceived := true, feeDemandMailed := true, feePeriodElapsed := false, feePaidWithinPeriod := false} == false)

-- no demand mailed (P04 P05): the payment period runs from the mailed demand; without a demand there is no required fee to miss
#guard (mustReleaseLevy {garnisheeMemoReceived := true, feeDemandMailed := false, feePeriodElapsed := true, feePaidWithinPeriod := false} == false)

-- one removed, three remain (P12): property removed and other property left: lien released on what remains
#guard (itemsAutoReleased {itemsRemoved := 1, itemsRemaining := 3} == 3)

-- one removed, one remains (P12): minimum removal and minimum remaining both trigger release of the remaining item
#guard (itemsAutoReleased {itemsRemoved := 1, itemsRemaining := 1} == 1)

-- nothing removed (P12): P12 applies only if the officer removes property
#guard (itemsAutoReleased {itemsRemoved := 0, itemsRemaining := 3} == 0)

-- all removed, none remain (P12): no property remains to be released
#guard (itemsAutoReleased {itemsRemoved := 2, itemsRemaining := 0} == 0)

-- lien in effect, not directed (P03): institution may not permit removal during lien except as directed
#guard (institutionMayPermitRemoval {lienInEffect := true, removalDirectedByLevyingOfficer := false} == false)

-- lien in effect, directed (P03): exception: as directed by the levying officer
#guard (institutionMayPermitRemoval {lienInEffect := true, removalDirectedByLevyingOfficer := true} == true)

-- lien not in effect (P03): the prohibition only applies during the time the lien is in effect
#guard (institutionMayPermitRemoval {lienInEffect := false, removalDirectedByLevyingOfficer := false} == true)

-- lien not in effect, directed (P03): neither condition of the prohibition bars removal
#guard (institutionMayPermitRemoval {lienInEffect := false, removalDirectedByLevyingOfficer := true} == true)

end CaliforniaLaw.CCP.S488_460
