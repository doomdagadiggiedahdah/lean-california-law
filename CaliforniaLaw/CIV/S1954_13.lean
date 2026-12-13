/-!
# Civil Code § 1954.13

Status: **passed**

## The law

Stats. 2016, Ch. 714, Sec. 5 (SB 944, 2015-16 session). In force from 2017-01-01.

**P01** (a) The program operator may seek, on its own behalf or on behalf of other participants, project employees, or persons residing within 100 feet of the program site, a temporary restraining order and an injunction prohibiting abuse or program misconduct as provided in this chapter.

**P02** A program operator may not seek a temporary restraining order, pursuant to this section, against a participant after the participant has been under contract with the program
operator for at least six months or longer, except when an action is pending against the participant or a temporary restraining order is in effect and subject to further orders.

**P03** Nothing in this section shall be construed to authorize a person residing within 100 feet of the program site to seek a temporary restraining order or injunction under this chapter.

**P04** (b) Upon filing a petition for an injunction under this chapter, the program operator may obtain a temporary restraining order in accordance with the provisions of this section.

**P05** No temporary restraining order shall be issued without notice to the opposite party, unless it shall appear from the facts shown by the affidavit that great or irreparable harm would result to the program operator, a program participant, or an individual residing within 100 feet of the program site before the matter can be heard on notice.

**P06** The program operator or the program operator’s attorney shall state in an
affidavit to the court (1) that within a reasonable time prior to the application for a temporary restraining order he or she informed the opposing party or his or her attorney at what time and where the application would be made, (2) that he or she in good faith attempted to so inform the opposing party and his or her attorney but was unable to so inform the opposing attorney or his or her party, specifying the efforts made to contact them, or (3) that for reasons specified he or she should not be required to inform the opposing party or his or her attorney.

**P07** A temporary restraining order may be granted upon an affidavit which, to the satisfaction of the court, shows reasonable proof of program misconduct or abuse by the participant, and that great or irreparable harm would result.

**P08** A temporary restraining order granted under this section shall remain in effect, at the court’s discretion, for a period not to exceed five days, unless otherwise modified, extended, or
terminated by the court.

**P09** (c) The matter shall be made returnable on an order requiring cause to be shown why the injunction should not be granted, not later than five days from the date of the order.

**P10** When the matter comes up for hearing, the party who obtained the temporary restraining order shall be ready to proceed and shall have personally served upon the opposite party at least two days prior to the hearing, a copy of the petition, a copy of the temporary restraining order, if any, the notice of hearing, copies of all affidavits to be used in the application, and a copy of any points and authorities in support of the petition.

**P11** If the party who obtained the temporary restraining order is not ready, or if he or she fails to serve a copy of his or her petition, affidavits, and points and authorities, as herein required, the court shall dissolve the temporary restraining order.

**P12** The court may, upon the filing of an affidavit by the program
operator or his or her attorney, that the participant could not be served on time, reissue any temporary restraining order previously issued pursuant to this section and dissolved by the court for failure to serve the participant.

**P13** An order reissued under this section shall state on its face the new date of expiration of the order.

**P14** No fees shall be charged for the reissuance of any order under this section.

**P15** The participant shall be entitled to a continuance, provided that the request is made on or before the hearing date and the hearing shall be set for a date within 15 days of the application, unless the participant requests a later date.

**P16** The court may extend, or modify and extend, any temporary restraining order until the date and time upon which the hearing is held.

**P17** The participant may file a response which explains, excuses, justifies, or denies the alleged conduct.

**P18** No fee shall be charged for the filing of a response.

**P19** At the hearing, the judge shall receive any testimony or evidence that is relevant, and
may make an independent inquiry.

**P20** If the judge finds by clear and convincing evidence that program misconduct or abuse exists, an injunction shall issue prohibiting that conduct.

**P21** An injunction issued pursuant to this section shall have a duration of not more than one year.

**P22** At any time within the three months before the expiration of the injunction, the program operator may apply for renewal of the injunction by filing a new petition for an injunction under this section.

**P23** (d) In addition to orders restraining abuse, the court may, upon clear and convincing evidence of abuse, issue an order excluding the participant from the program site, or restraining the participant from coming within 200 feet of the program site, upon an affidavit which, to the satisfaction of the court, shows clear and convincing evidence of abuse of a project employee, another participant, or a person who resides within 100 feet of the program site, by the participant and
that great or irreparable injury would result to one of these individuals if the order is not issued.

**P24** An order excluding the participant from the program site may be included in the temporary restraining order only in an emergency where it is necessary to protect another participant, a project employee, or an individual who lives within 100 feet of the project site from imminent serious bodily injury.

**P25** (e) Nothing in this chapter shall preclude either party from representation by private counsel or from appearing on his or her own behalf.

**P26** (f) The notice of hearing specified in subdivision (c) shall contain on its face the name and phone number of an office funded by the federal Legal Services Corporation which provides legal services to low-income persons in the county in which the action is filed.

**P27** The notice shall indicate that this number may be called for legal advice concerning
the filing of a response to the petition.

**P28** (g) Nothing in this chapter shall preclude the program operator’s right to utilize other existing civil remedies.

**P29** An order issued under this section shall not affect the rights of anyone not named in the order.
-/

/-!
## Choices made where the text is open

- P09 requires the hearing return within five days of the order but P15 allows a continuance and a hearing within 15 days of the application. How do these fit together? daysOrderToHearing is in the header but no rule uses it.
- P11 says dissolve if the holder "is not ready" or "fails to serve ... as herein required". I treated service fewer than 2 days before the hearing as a failure to serve. Is that right, and does a continuance for the participant excuse it?
- "at least six months or longer" in P02 is read as 6 months or more. Header counts whole months only.
- Header gap: no fact says whether the participant requested a continuance, which may affect P11 dissolution.
-/

/-!
## Points a checker marked as unclear or missing

- servedAllDocuments lumps together the petition, TRO copy, notice of hearing, affidavits, and points and authorities. P11 requires dissolution only for failure to serve the petition, affidavits, or points and authorities (or not being ready). Failure to serve only the notice of hearing or the TRO copy falls under P10 but is not listed in P11's dissolution trigger. The facts cannot express that case, and if the user sets servedAllDocuments = false for it, the code dissolves where the words do not require it.
- P15 continuance, P08 5-day TRO limit, P09 5-day return date (daysOrderToHearing is unused), P21 one-year limit, P22 renewal window, P23/P24 exclusion orders and the other procedure rules are not modelled. They do not affect the two outputs.
-/

namespace CaliforniaLaw.CIV.S1954_13

/-- Facts about a program operator's temporary restraining order (TRO) against a participant (CIV 1954.13). -/
structure Case where
  /-- Whole months the participant has been under contract with the program operator (P02). -/
  monthsUnderContract : Nat := 0
  /-- An action is pending against the participant (P02 exception). -/
  actionPending : Bool := false
  /-- A TRO against the participant is in effect and subject to further orders (P02 exception). -/
  troInEffect : Bool := false
  /-- The party who obtained the TRO is ready to proceed at the hearing (P10, P11). -/
  readyAtHearing : Bool := true
  /-- That party personally served the petition, TRO, notice of hearing, affidavits and points and authorities (P10, P11). -/
  servedAllDocuments : Bool := true
  /-- Days before the hearing that service was made (P10 requires at least 2). -/
  daysServedBeforeHearing : Nat := 0
  /-- Days from the date of the TRO order to the hearing date (P09 requires at most 5 unless continued). -/
  daysOrderToHearing : Nat := 0
  deriving DecidableEq, Repr

-- Whether the court shall dissolve the TRO under P11 is Bool.
/-- Whether the program operator may seek a TRO against the participant (P02): false only when the participant has been under contract for 6 months or more and neither exception (pending action, TRO in effect) applies. Does NOT cover whether the TRO is granted. -/
-- P02: "A program operator may not seek a temporary restraining order, pursuant to this section, against a
-- participant after the participant has been under contract with the program operator for at least six months
-- or longer, except when an action is pending against the participant or a temporary restraining order is in
-- effect and subject to further orders."
-- "at least six months or longer" is read as 6 or more. The exception is either condition.
def mayOperatorSeekTro (c : Case) : Bool :=
  !(c.monthsUnderContract ≥ 6 && !c.actionPending && !c.troInEffect)

/-- Whether the court must dissolve the TRO (P11): the TRO holder is not ready, or did not serve the required documents at least 2 days before the hearing (P10). Does NOT cover reissuance (P12). -/
-- P10: "...shall have personally served upon the opposite party at least two days prior to the hearing..."
-- P11: "If the party who obtained the temporary restraining order is not ready, or if he or she fails to serve
-- a copy of his or her petition, affidavits, and points and authorities, as herein required, the court shall
-- dissolve the temporary restraining order."
-- Late service (under 2 days) counts as failing to serve "as herein required".
def mustDissolveTro (c : Case) : Bool :=
  !c.readyAtHearing || !c.servedAllDocuments || c.daysServedBeforeHearing < 2

#guard mayOperatorSeekTro { monthsUnderContract := 5 } = true
#guard mayOperatorSeekTro { monthsUnderContract := 6 } = false
#guard mayOperatorSeekTro { monthsUnderContract := 7 } = false
#guard mayOperatorSeekTro { monthsUnderContract := 6, actionPending := true } = true
#guard mayOperatorSeekTro { monthsUnderContract := 12, troInEffect := true } = true
#guard mayOperatorSeekTro {} = true
#guard mustDissolveTro { daysServedBeforeHearing := 2 } = false
#guard mustDissolveTro { daysServedBeforeHearing := 1 } = true
#guard mustDissolveTro { daysServedBeforeHearing := 3 } = false
#guard mustDissolveTro { readyAtHearing := false, daysServedBeforeHearing := 5 } = true
#guard mustDissolveTro { servedAllDocuments := false, daysServedBeforeHearing := 5 } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 0 months under contract (P01 P02): under six months, may seek
#guard (mayOperatorSeekTro {monthsUnderContract := 0} == true)

-- 5 months under contract (P02): one under six months
#guard (mayOperatorSeekTro {monthsUnderContract := 5} == true)

-- exactly 6 months (P02): at least six months bars TRO
#guard (mayOperatorSeekTro {monthsUnderContract := 6} == false)

-- 7 months (P02): over six months bars TRO
#guard (mayOperatorSeekTro {monthsUnderContract := 7} == false)

-- 6 months, action pending (P02): exception: action pending
#guard (mayOperatorSeekTro {monthsUnderContract := 6, actionPending := true} == true)

-- 24 months, TRO in effect (P02): exception: TRO in effect and subject to further orders
#guard (mayOperatorSeekTro {monthsUnderContract := 24, troInEffect := true} == true)

-- 12 months, both exceptions (P02): exceptions apply
#guard (mayOperatorSeekTro {monthsUnderContract := 12, actionPending := true, troInEffect := true} == true)

-- 5 months, action pending (P02): under six months anyway
#guard (mayOperatorSeekTro {monthsUnderContract := 5, actionPending := true} == true)

-- ready, served 2 days before (P10 P11): at least two days prior is met exactly
#guard (mustDissolveTro {readyAtHearing := true, servedAllDocuments := true, daysServedBeforeHearing := 2} == false)

-- ready, served 1 day before (P10 P11): service less than two days prior is not as required
#guard (mustDissolveTro {readyAtHearing := true, servedAllDocuments := true, daysServedBeforeHearing := 1} == true)

-- ready, served 3 days before (P10 P11): more than two days prior
#guard (mustDissolveTro {readyAtHearing := true, servedAllDocuments := true, daysServedBeforeHearing := 3} == false)

-- served same day (P10 P11): not at least two days prior
#guard (mustDissolveTro {readyAtHearing := true, servedAllDocuments := true, daysServedBeforeHearing := 0} == true)

-- not ready, timely service (P11): party not ready: court shall dissolve
#guard (mustDissolveTro {readyAtHearing := false, servedAllDocuments := true, daysServedBeforeHearing := 5} == true)

-- documents not served (P11): failed to serve required documents
#guard (mustDissolveTro {readyAtHearing := true, servedAllDocuments := false, daysServedBeforeHearing := 5} == true)

-- not ready and not served (P11): both grounds
#guard (mustDissolveTro {readyAtHearing := false, servedAllDocuments := false, daysServedBeforeHearing := 0} == true)

-- hearing 10 days after order, otherwise compliant (P09 P11): P11 dissolution grounds are only unreadiness or failure to serve
#guard (mustDissolveTro {readyAtHearing := true, servedAllDocuments := true, daysServedBeforeHearing := 2, daysOrderToHearing := 10} == false)

-- contract months irrelevant to dissolution (P02 P11): ready and served on time
#guard (mustDissolveTro {monthsUnderContract := 12, readyAtHearing := true, servedAllDocuments := true, daysServedBeforeHearing := 4} == false)

end CaliforniaLaw.CIV.S1954_13
