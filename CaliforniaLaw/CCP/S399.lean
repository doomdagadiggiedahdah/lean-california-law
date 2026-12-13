/-!
# Code of Civil Procedure § 399

Status: **passed**

## The law

Stats. 2024, Ch. 853, Sec. 19 (AB 3281, 2023-24 session). In force from 2025-01-01.

**P01** (a) If an order is made transferring an action or proceeding under any provision of this title, the clerk shall, after expiration of the time within which a petition for writ of mandate could have been filed pursuant to Section 400, or if a writ petition is filed after judgment denying the writ becomes final, and upon payment of the costs and fees, transmit the pleadings and papers of the action or proceeding, or, if the pleadings are oral, a transcript of the pleadings, to the clerk of the court to which the action or proceeding is transferred.

**P02** If the transfer is sought on any ground specified in subdivision (b), (c), (d), or (e) of Section 397 or in Section 397.5, the costs and fees of the transfer, and of filing the papers in the court to which the transfer is ordered, shall be paid at the time the notice of motion is filed by
the party making the motion for the transfer.

**P03** If the transfer is sought solely, or is ordered, because the action or proceeding was commenced in a court other than that designated as proper by this title, those costs and fees, including any expenses and attorney’s fees awarded to the defendant pursuant to Section 396b, shall be paid by the plaintiff before the transfer is made.

**P04** If the defendant has paid those costs and fees at the time of filing a notice of motion, those costs and fees shall be repaid to the defendant, upon the making of the transfer order.

**P05** If those costs and fees have not been paid by the plaintiff within five days after service of notice of the transfer order, any other party interested in the action or proceeding, whether named in the complaint as a party or not, may pay those costs and fees, and the clerk shall transmit the papers and pleadings of the action or proceeding as if those costs and fees had been originally paid by the plaintiff, and those costs and fees shall be a proper item
of costs of the party paying them, recoverable by that party if that party prevails in the action.

**P06** Otherwise, those costs and fees shall be offset against and deducted from the amount, if any, awarded to the plaintiff if the plaintiff prevails against that party in the action.

**P07** The cause of action shall not be further prosecuted in any court until those costs and fees are paid.

**P08** If those costs and fees are not paid within 30 days after service of notice of the transfer order, if a copy of a petition for writ of mandate pursuant to Section 400 is filed in the trial court, or if an appeal is taken pursuant to Section 904.2, then, within 30 days after notice of finality of the order of transfer, the court on a duly noticed motion by any party may dismiss the action without prejudice to the cause on the condition that no other action on the cause may be commenced in another court before satisfaction of the court’s order for costs and fees.

**P09** If a petition for writ of mandate or appeal does not result in a stay of
proceedings, the time for payment of those costs and fees shall be 60 days after service of the notice of the order.

**P10** (b) At the time of transmittal of the papers and pleadings, the clerk shall mail notice to all parties who have appeared in the action or special proceeding, stating the date on which the transmittal occurred.

**P11** Promptly upon receipt of the papers and pleadings, the clerk of the court to which the action or proceeding is transferred shall mail notice to all parties who have appeared in the action or special proceeding, stating the date of the filing of the case and number assigned to the case in the court.

**P12** (c) The court to which an action or proceeding is transferred under this title shall have and exercise over the action or proceeding the like jurisdiction as if it had been originally commenced in that court, all prior proceedings being saved, and the court may
require amendment of the pleadings, the filing and service of amended, additional, or supplemental pleadings, and the giving of notice, as may be necessary for the proper presentation and determination of the action or proceeding in the court.

**P13** (d) Notwithstanding subdivision (c), the court transferring jurisdiction of a family law action or proceeding pursuant to Section 397, 397.5, or 398 shall, if another court has not assumed jurisdiction over the action or proceeding, retain jurisdiction to make orders designed to prevent:

**P14** (1) Immediate danger or irreparable harm to a party or to the children involved in the matter.

**P15** (2) Immediate loss or damage to property subject to disposition in the matter.

**P16** (e) By January 1, 2019, the Judicial Council shall, by
rule of court, establish:

**P17** (1) The timeframe for a court to transfer jurisdiction over a family law action or proceeding.

**P18** (2) The timeframe for a court to assume jurisdiction over a family law action or proceeding.
-/

/-!
## Choices made where the text is open

- P02/P03: when transfer is sought on a P02 ground and the action was also commenced in the wrong court, the plaintiff is named as payer (the header's order). The text does not say which paragraph prevails.
- P08/P09: when a writ or appeal leads to a stay, 30 days is used; the text gives no deadline for that case.
- Payment deadline when the action was not commenced in the wrong court (P02 ground only, or no ground): "those costs and fees" in P08/P09 may refer only to the P03 plaintiff-paid costs, so whether a 30/60-day deadline applies is not clear.
-/

/-!
## Points a checker marked as unclear or missing

- When both the P02 ground (397(b)-(e) or 397.5) and the P03 wrong-court ground are present, the code makes the plaintiff pay. The field commencedInWrongCourt already encodes 'sought solely, or ordered, because' of the wrong court, so P03 governs. That is a fair reading of how the two sentences interact.
- P08 can be read as follows: when a writ petition copy is filed or a 904.2 appeal is taken, the relevant period runs 30 days after notice of finality of the transfer order, not after service of the order. paymentDeadlineDays returns 30 days after service even when a petition or appeal was filed and a stay was granted. A deadline counted from finality cannot be expressed in these facts.
- Payment by other interested parties (P05), offset (P06), the stop on prosecution (P07) and dismissal (P08) are not modeled.
-/

namespace CaliforniaLaw.CCP.S399

/-- Who must pay the costs and fees of a transfer (P02, P03). -/
inductive Payer where
  /-- The party making the motion for transfer, at the time of filing the notice of motion (P02). -/
  | movingParty
  /-- The plaintiff, before the transfer is made (P03). -/
  | plaintiff
  /-- The section names no payer. -/
  | nobodyNamed
  deriving DecidableEq, Repr

/-- An order transferring an action under this title (P02-P09). -/
structure Case where
  /-- Transfer was sought on a ground in Section 397(b), (c), (d) or (e), or in Section 397.5 (P02). -/
  soughtOnSection397bcdeOr3975 : Bool := false
  /-- Transfer was sought solely, or ordered, because the action was commenced in a court other than that designated as proper by this title (P03). -/
  commencedInWrongCourt : Bool := false
  /-- A petition for writ of mandate under Section 400 was filed in the trial court, or an appeal under Section 904.2 was taken (P08, P09). -/
  writPetitionOrAppealFiled : Bool := false
  /-- That petition or appeal resulted in a stay of proceedings (P09). -/
  stayGranted : Bool := false
  deriving DecidableEq, Repr

/-- Who must pay the transfer costs and fees: the plaintiff if the action was commenced in the wrong court (P03, even if the defendant paid and is repaid, P04); otherwise the moving party if transfer is sought on a P02 ground; otherwise `nobodyNamed`. Does not cover payment by other interested parties (P05). -/
/- "If the transfer is sought on any ground specified in subdivision (b), (c), (d), or (e) of
   Section 397 or in Section 397.5, the costs and fees ... shall be paid at the time the notice of
   motion is filed by the party making the motion for the transfer. If the transfer is sought
   solely, or is ordered, because the action or proceeding was commenced in a court other than that
   designated as proper by this title, those costs and fees ... shall be paid by the plaintiff
   before the transfer is made." The wrong-court rule is taken as the more specific and wins. -/
def costsPayer (c : Case) : Payer :=
  if c.commencedInWrongCourt then Payer.plaintiff
  else if c.soughtOnSection397bcdeOr3975 then Payer.movingParty
  else Payer.nobodyNamed

/-- Days after service of notice of the transfer order allowed for payment of the costs and fees: 60 if a writ petition or appeal was filed and did not result in a stay (P09), otherwise 30 (P08). Does not cover the later dismissal motion deadline. -/
/- "If a petition for writ of mandate or appeal does not result in a stay of proceedings, the time
   for payment of those costs and fees shall be 60 days after service of the notice of the order."
   Otherwise "30 days after service of notice of the transfer order". -/
def paymentDeadlineDays (c : Case) : Nat :=
  if c.writPetitionOrAppealFiled && !c.stayGranted then 60 else 30

#guard costsPayer { commencedInWrongCourt := true } = Payer.plaintiff
#guard costsPayer { soughtOnSection397bcdeOr3975 := true } = Payer.movingParty
#guard costsPayer { commencedInWrongCourt := true, soughtOnSection397bcdeOr3975 := true } = Payer.plaintiff
#guard costsPayer {} = Payer.nobodyNamed
#guard paymentDeadlineDays {} = 30
#guard paymentDeadlineDays { writPetitionOrAppealFiled := true } = 60
#guard paymentDeadlineDays { writPetitionOrAppealFiled := true, stayGranted := true } = 30
#guard paymentDeadlineDays { stayGranted := true } = 30

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- Commenced in wrong court (P03): plaintiff pays before transfer
#guard (costsPayer { commencedInWrongCourt := true } == Payer.plaintiff)

-- Sought on 397(b)-(e)/397.5 ground (P02): moving party pays at filing of notice of motion
#guard (costsPayer { soughtOnSection397bcdeOr3975 := true } == Payer.movingParty)

-- Both grounds (P02 P03 P04): wrong-court transfer costs fall on plaintiff; defendant who paid is repaid
#guard (costsPayer { soughtOnSection397bcdeOr3975 := true, commencedInWrongCourt := true } == Payer.plaintiff)

-- No named ground (P02 P03): neither P02 nor P03 applies
#guard (costsPayer {} == Payer.nobodyNamed)

-- Wrong court with writ petition (P03): writ does not change payer
#guard (costsPayer { commencedInWrongCourt := true, writPetitionOrAppealFiled := true } == Payer.plaintiff)

-- P02 ground with writ and stay (P02): writ does not change payer
#guard (costsPayer { soughtOnSection397bcdeOr3975 := true, writPetitionOrAppealFiled := true, stayGranted := true } == Payer.movingParty)

-- Wrong court, no writ: 30 days (P08): 30 days after service of notice
#guard (paymentDeadlineDays { commencedInWrongCourt := true } == 30)

-- Wrong court, writ without stay: 60 days (P09): no stay extends time to 60 days
#guard (paymentDeadlineDays { commencedInWrongCourt := true, writPetitionOrAppealFiled := true } == 60)

-- Wrong court, writ with stay: 30 days (P08 P09): P09 applies only if no stay
#guard (paymentDeadlineDays { commencedInWrongCourt := true, writPetitionOrAppealFiled := true, stayGranted := true } == 30)

-- Stay flag without writ: 30 days (P08 P09): no writ or appeal, P09 not triggered
#guard (paymentDeadlineDays { commencedInWrongCourt := true, stayGranted := true } == 30)

-- Appeal without stay, defaults otherwise (P09): appeal did not result in stay
#guard (paymentDeadlineDays { commencedInWrongCourt := true, writPetitionOrAppealFiled := true, stayGranted := false } == 60)

-- Wrong court and P02 ground, no writ: 30 days (P08): 30 days after service of notice
#guard (paymentDeadlineDays { commencedInWrongCourt := true, soughtOnSection397bcdeOr3975 := true } == 30)

end CaliforniaLaw.CCP.S399
