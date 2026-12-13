/-!
# Civil Code § 1782

Status: **passed**

## The law

Stats. 1999, Ch. 1000, Sec. 10 (SB 284, 1999-00 session). In force from 2000-01-01.

**P01** (a) Thirty days or more prior to the commencement of an action for damages pursuant to this title, the consumer shall do the following:

**P02** (1) Notify the person alleged to have employed or committed methods, acts, or practices declared unlawful by Section 1770 of the particular alleged violations of Section 1770.

**P03** (2) Demand that the person correct, repair, replace, or otherwise rectify the goods or services
alleged to be in violation of Section 1770.

**P04** The notice shall be in writing and shall be sent by certified or registered mail, return receipt requested, to the place where the transaction occurred or to the person’s principal place of business within California.

**P05** (b) Except as provided in subdivision (c), no action for damages may be maintained under Section 1780 if an appropriate correction, repair, replacement, or other remedy is given, or agreed to be given within a reasonable time, to the consumer within 30 days after receipt of the notice.

**P06** (c) No action for damages may be maintained under Section 1781 upon a showing by a person alleged to have employed or committed methods, acts, or practices declared unlawful by Section 1770 that all of the following exist:

**P07** (1) All
consumers similarly situated have been identified, or a reasonable effort to identify such other consumers has been made.

**P08** (2) All consumers so identified have been notified that upon their request the person shall make the appropriate correction, repair, replacement, or other remedy of the goods and services.

**P09** (3) The correction, repair, replacement, or other remedy requested by the consumers has been, or, in a reasonable time, shall be, given.

**P10** (4) The person has ceased from engaging, or if immediate cessation is impossible or unreasonably expensive under the circumstances, the person will, within a reasonable time, cease to engage, in the methods, act, or practices.

**P11** (d) An action for injunctive relief brought under the specific provisions of Section
1770 may be commenced without compliance with subdivision (a).

**P12** Not less than 30 days after the commencement of an action for injunctive relief, and after compliance with subdivision (a), the consumer may amend his or her complaint without leave of court to include a request for damages.

**P13** The appropriate provisions of subdivision (b) or (c) shall be applicable if the complaint for injunctive relief is amended to request damages.

**P14** (e) Attempts to comply with this section by a person receiving a demand shall be construed to be an offer to compromise and shall be inadmissible as evidence pursuant to Section 1152 of the Evidence Code.

**P15** Furthermore, these attempts to comply with a demand shall not be considered an admission of engaging in an act or practice declared unlawful by Section 1770.

**P16** Evidence of compliance or attempts to comply with this section may be introduced by a defendant for the purpose of establishing good faith or to show compliance
with this section.
-/

/-!
## Choices made where the text is open

- Is the remedy bar in (b) for Section 1780 limited to the consumer who sent the notice? I used the remedyGivenWithin30Days fact as given.
- Does the (c) bar need all four showings to be made by the defendant (burden on the defendant)? I treated "all four exist" as the bar, with no partial effect.
- "Thirty days or more prior" is read as at least 30 days; "Not less than 30 days after commencement" likewise.
- Does the (b)/(c) bar still apply to an amended injunctive action when the 30-day response period has not yet run? Not modelled.
- Does the section 1781 class action need the subdivision (a) notice? (a) says "an action for damages pursuant to this title", so I required it.
- The list of facts has no fact for whether the remedy was "appropriate" or "within a reasonable time" beyond the single yes/no fields; those court judgments are taken as given.
- If notice to a 1781 class claimant was perfect but the defendant only identified consumers through a "reasonable effort" while some went unidentified, whether P08 "all consumers so identified" is met depends on facts not modeled; left out.
-/

/-!
## Points a checker marked as unclear or missing

- P12 only allows amending to add damages 'without leave of court' once 30 days have passed. The code treats an amendment before 30 days as never valid, but the text does not rule out an earlier amendment made with leave of court. No input records leave of court.
- The code does not apply P05 (subdivision (b)) to class actions under 1781 and applies only the (c) showings to them. This is a fair reading of 'Except as provided in subdivision (c)'.
- For an injunctive action amended to add damages, the code measures the 30-day notice from the date of the amendment. P12 only says 'after compliance with subdivision (a)', so this is a fair reading.
- P14-P16 (evidence rules for attempts to comply) are not modeled. They do not affect whether an action may be maintained.
-/

namespace CaliforniaLaw.CIV.S1782

/-- What kind of action the consumer brings (P01, P05, P06, P11). -/
inductive Sought where
  /-- Action for damages under Section 1780 (P05). -/
  | damages1780
  /-- Class action for damages under Section 1781 (P06). -/
  | classDamages1781
  /-- Action for injunctive relief only under Section 1770 (P11). -/
  | injunctionOnly
  deriving DecidableEq, Repr

/-- Facts about a consumer's pre-suit notice and the defendant's response (CIV 1782). -/
structure Case where
  /-- What the consumer seeks in the action as it now stands (P05, P06, P11). -/
  sought : Sought := Sought.damages1780
  /-- The action began as one for injunctive relief and the complaint was amended to add damages (P11-P13). -/
  startedAsInjunctionAmendedToDamages : Bool := false
  /-- If so, days from commencement of the injunctive action until the amendment adding damages (P12). -/
  daysFromCommencementToAmendment : Nat := 0
  /-- Days before the commencement of the damages action (or, for an amended injunctive action, before the amendment) that the notice was sent (P01, P12). -/
  noticeDaysBeforeCommencement : Nat := 0
  /-- The notice identified the particular alleged violations of Section 1770 (P02). -/
  noticeIdentifiesViolations : Bool := false
  /-- The notice demanded that the person correct, repair, replace or otherwise rectify the goods or services (P03). -/
  noticeDemandsRemedy : Bool := false
  /-- The notice was in writing (P04). -/
  noticeInWriting : Bool := false
  /-- It was sent by certified or registered mail, return receipt requested (P04). -/
  sentCertifiedOrRegisteredReturnReceipt : Bool := false
  /-- It was sent to the place where the transaction occurred or to the person's principal place of business within California (P04). -/
  sentToProperAddress : Bool := false
  /-- An appropriate correction, repair, replacement or other remedy was given, or agreed to be given within a reasonable time, to the consumer within 30 days after receipt of the notice (P05). -/
  remedyGivenWithin30Days : Bool := false
  /-- For (c): all consumers similarly situated have been identified, or a reasonable effort to identify them was made (P07). -/
  similarConsumersIdentified : Bool := false
  /-- For (c): all identified consumers were notified that on request the person shall make the appropriate remedy (P08). -/
  identifiedConsumersNotified : Bool := false
  /-- For (c): the remedy requested by consumers has been, or in a reasonable time shall be, given (P09). -/
  requestedRemedyGivenOrWillBe : Bool := false
  /-- For (c): the person has ceased the practices, or will within a reasonable time if immediate cessation is impossible or unreasonably expensive (P10). -/
  practicesCeasedOrWillCease : Bool := false
  deriving DecidableEq, Repr

/-
(a) "Thirty days or more prior to the commencement of an action for damages pursuant to this title,
the consumer shall do the following: (1) Notify the person ... of the particular alleged violations
of Section 1770. (2) Demand that the person correct, repair, replace, or otherwise rectify the goods
or services ... The notice shall be in writing and shall be sent by certified or registered mail,
return receipt requested, to the place where the transaction occurred or to the person's principal
place of business within California."
"Thirty days or more" means at least 30 days.
-/
/-- True if the notice requirements of subdivision (a) are met: written notice of the particular violations and a demand for remedy, by certified or registered mail with return receipt, to the proper address, at least 30 days before commencement (P01-P04). Does NOT say whether an injunctive-only action needs it (it does not, P11). -/
def noticeRequirementsMet (c : Case) : Bool :=
  c.noticeIdentifiesViolations && c.noticeDemandsRemedy && c.noticeInWriting
    && c.sentCertifiedOrRegisteredReturnReceipt && c.sentToProperAddress
    && decide (c.noticeDaysBeforeCommencement ≥ 30)

/-
(c) "No action for damages may be maintained under Section 1781 upon a showing by a person ... that
ALL of the following exist: (1) ... (2) ... (3) ... (4) ..."
-/
def allCShowings (c : Case) : Bool :=
  c.similarConsumersIdentified && c.identifiedConsumersNotified
    && c.requestedRemedyGivenOrWillBe && c.practicesCeasedOrWillCease

/-
(d) "Not less than 30 days after the commencement of an action for injunctive relief, and after
compliance with subdivision (a), the consumer may amend his or her complaint without leave of court
to include a request for damages."
-/
def amendmentTimingOk (c : Case) : Bool :=
  !c.startedAsInjunctionAmendedToDamages || decide (c.daysFromCommencementToAmendment ≥ 30)

/-
(b) "Except as provided in subdivision (c), no action for damages may be maintained under Section
1780 if an appropriate correction, repair, replacement, or other remedy is given, or agreed to be
given within a reasonable time, to the consumer within 30 days after receipt of the notice."
(d) "An action for injunctive relief ... may be commenced without compliance with subdivision (a)."
"The appropriate provisions of subdivision (b) or (c) shall be applicable if the complaint for
injunctive relief is amended to request damages."
-/
/-- True if the action as it now stands may be maintained: an injunctive-only action may be (P11); a damages action requires notice (P01-P04; for an amended injunctive action also at least 30 days from commencement to amendment, P12) and is barred if the remedy was given within 30 days (P05) for Section 1780, or if all of the four showings of (c) exist for Section 1781 (P06-P10, P13). Does NOT cover the merits. -/
def actionMaintainable (c : Case) : Bool :=
  match c.sought with
  | Sought.injunctionOnly => true
  | Sought.damages1780 =>
    noticeRequirementsMet c && amendmentTimingOk c && !c.remedyGivenWithin30Days
  | Sought.classDamages1781 =>
    noticeRequirementsMet c && amendmentTimingOk c && !allCShowings c

def goodNotice : Case :=
  { noticeIdentifiesViolations := true, noticeDemandsRemedy := true, noticeInWriting := true,
    sentCertifiedOrRegisteredReturnReceipt := true, sentToProperAddress := true,
    noticeDaysBeforeCommencement := 30 }

#guard noticeRequirementsMet goodNotice
#guard !noticeRequirementsMet { goodNotice with noticeDaysBeforeCommencement := 29 }
#guard noticeRequirementsMet { goodNotice with noticeDaysBeforeCommencement := 31 }
#guard !noticeRequirementsMet { goodNotice with noticeInWriting := false }
#guard !noticeRequirementsMet { goodNotice with sentCertifiedOrRegisteredReturnReceipt := false }
#guard !noticeRequirementsMet { goodNotice with sentToProperAddress := false }
#guard !noticeRequirementsMet { goodNotice with noticeIdentifiesViolations := false }
#guard !noticeRequirementsMet { goodNotice with noticeDemandsRemedy := false }
#guard actionMaintainable goodNotice
#guard !actionMaintainable { goodNotice with remedyGivenWithin30Days := true }
#guard !actionMaintainable { goodNotice with noticeDaysBeforeCommencement := 29 }
#guard actionMaintainable { sought := Sought.injunctionOnly }
#guard actionMaintainable { goodNotice with sought := Sought.classDamages1781, remedyGivenWithin30Days := true }
#guard !actionMaintainable { goodNotice with sought := Sought.classDamages1781, similarConsumersIdentified := true, identifiedConsumersNotified := true, requestedRemedyGivenOrWillBe := true, practicesCeasedOrWillCease := true }
#guard actionMaintainable { goodNotice with sought := Sought.classDamages1781, similarConsumersIdentified := true, identifiedConsumersNotified := true, requestedRemedyGivenOrWillBe := true }
#guard actionMaintainable { goodNotice with startedAsInjunctionAmendedToDamages := true, daysFromCommencementToAmendment := 30 }
#guard !actionMaintainable { goodNotice with startedAsInjunctionAmendedToDamages := true, daysFromCommencementToAmendment := 29 }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- full notice 30 days (P01 P02 P03 P04): thirty days or more
#guard (noticeRequirementsMet {noticeIdentifiesViolations := true, noticeDemandsRemedy := true, noticeInWriting := true, sentCertifiedOrRegisteredReturnReceipt := true, sentToProperAddress := true, noticeDaysBeforeCommencement := 30} == true)

-- full notice 29 days (P01): under thirty days
#guard (noticeRequirementsMet {noticeIdentifiesViolations := true, noticeDemandsRemedy := true, noticeInWriting := true, sentCertifiedOrRegisteredReturnReceipt := true, sentToProperAddress := true, noticeDaysBeforeCommencement := 29} == false)

-- full notice 31 days (P01): more than thirty
#guard (noticeRequirementsMet {noticeIdentifiesViolations := true, noticeDemandsRemedy := true, noticeInWriting := true, sentCertifiedOrRegisteredReturnReceipt := true, sentToProperAddress := true, noticeDaysBeforeCommencement := 31} == true)

-- no demand (P03): demand required
#guard (noticeRequirementsMet {noticeIdentifiesViolations := true, noticeDemandsRemedy := false, noticeInWriting := true, sentCertifiedOrRegisteredReturnReceipt := true, sentToProperAddress := true, noticeDaysBeforeCommencement := 30} == false)

-- not in writing (P04): writing required
#guard (noticeRequirementsMet {noticeIdentifiesViolations := true, noticeDemandsRemedy := true, noticeInWriting := false, sentCertifiedOrRegisteredReturnReceipt := true, sentToProperAddress := true, noticeDaysBeforeCommencement := 30} == false)

-- ordinary mail (P04): certified or registered required
#guard (noticeRequirementsMet {noticeIdentifiesViolations := true, noticeDemandsRemedy := true, noticeInWriting := true, sentCertifiedOrRegisteredReturnReceipt := false, sentToProperAddress := true, noticeDaysBeforeCommencement := 30} == false)

-- wrong address (P04): proper address required
#guard (noticeRequirementsMet {noticeIdentifiesViolations := true, noticeDemandsRemedy := true, noticeInWriting := true, sentCertifiedOrRegisteredReturnReceipt := true, sentToProperAddress := false, noticeDaysBeforeCommencement := 30} == false)

-- injunction only, no notice (P11): injunctive action without compliance with (a)
#guard (actionMaintainable {sought := Sought.injunctionOnly} == true)

-- 1780 damages with notice (P01 P05): notice given, no remedy
#guard (actionMaintainable {noticeIdentifiesViolations := true, noticeDemandsRemedy := true, noticeInWriting := true, sentCertifiedOrRegisteredReturnReceipt := true, sentToProperAddress := true, noticeDaysBeforeCommencement := 30} == true)

-- 1780 damages notice 29 days (P01): notice too late
#guard (actionMaintainable {noticeIdentifiesViolations := true, noticeDemandsRemedy := true, noticeInWriting := true, sentCertifiedOrRegisteredReturnReceipt := true, sentToProperAddress := true, noticeDaysBeforeCommencement := 29} == false)

-- 1780 damages remedy given (P05): remedy within 30 days bars action
#guard (actionMaintainable {noticeIdentifiesViolations := true, noticeDemandsRemedy := true, noticeInWriting := true, sentCertifiedOrRegisteredReturnReceipt := true, sentToProperAddress := true, noticeDaysBeforeCommencement := 30, remedyGivenWithin30Days := true} == false)

-- 1780 damages, class showings irrelevant (P05 P06): (c) bars only Section 1781 actions
#guard (actionMaintainable {noticeIdentifiesViolations := true, noticeDemandsRemedy := true, noticeInWriting := true, sentCertifiedOrRegisteredReturnReceipt := true, sentToProperAddress := true, noticeDaysBeforeCommencement := 30, similarConsumersIdentified := true, identifiedConsumersNotified := true, requestedRemedyGivenOrWillBe := true, practicesCeasedOrWillCease := true} == true)

-- 1781 class, all four showings (P06 P07 P08 P09 P10): all four exist
#guard (actionMaintainable {sought := Sought.classDamages1781, noticeIdentifiesViolations := true, noticeDemandsRemedy := true, noticeInWriting := true, sentCertifiedOrRegisteredReturnReceipt := true, sentToProperAddress := true, noticeDaysBeforeCommencement := 30, similarConsumersIdentified := true, identifiedConsumersNotified := true, requestedRemedyGivenOrWillBe := true, practicesCeasedOrWillCease := true} == false)

-- 1781 class, practices not ceased (P06 P10): all four required
#guard (actionMaintainable {sought := Sought.classDamages1781, noticeIdentifiesViolations := true, noticeDemandsRemedy := true, noticeInWriting := true, sentCertifiedOrRegisteredReturnReceipt := true, sentToProperAddress := true, noticeDaysBeforeCommencement := 30, similarConsumersIdentified := true, identifiedConsumersNotified := true, requestedRemedyGivenOrWillBe := true, practicesCeasedOrWillCease := false} == true)

-- 1781 class, individual remedy given only (P05 P06): (b) excepts (c) and covers 1780 only
#guard (actionMaintainable {sought := Sought.classDamages1781, noticeIdentifiesViolations := true, noticeDemandsRemedy := true, noticeInWriting := true, sentCertifiedOrRegisteredReturnReceipt := true, sentToProperAddress := true, noticeDaysBeforeCommencement := 30, remedyGivenWithin30Days := true} == true)

-- 1781 class, no notice (P01): damages action needs notice
#guard (actionMaintainable {sought := Sought.classDamages1781} == false)

-- amended injunction at 30 days (P12): not less than 30 days
#guard (actionMaintainable {startedAsInjunctionAmendedToDamages := true, daysFromCommencementToAmendment := 30, noticeIdentifiesViolations := true, noticeDemandsRemedy := true, noticeInWriting := true, sentCertifiedOrRegisteredReturnReceipt := true, sentToProperAddress := true, noticeDaysBeforeCommencement := 30} == true)

-- amended injunction at 29 days (P12): less than 30 days
#guard (actionMaintainable {startedAsInjunctionAmendedToDamages := true, daysFromCommencementToAmendment := 29, noticeIdentifiesViolations := true, noticeDemandsRemedy := true, noticeInWriting := true, sentCertifiedOrRegisteredReturnReceipt := true, sentToProperAddress := true, noticeDaysBeforeCommencement := 30} == false)

-- amended injunction at 31 days, remedy given (P12 P13 P05): (b) applies after amendment
#guard (actionMaintainable {startedAsInjunctionAmendedToDamages := true, daysFromCommencementToAmendment := 31, noticeIdentifiesViolations := true, noticeDemandsRemedy := true, noticeInWriting := true, sentCertifiedOrRegisteredReturnReceipt := true, sentToProperAddress := true, noticeDaysBeforeCommencement := 30, remedyGivenWithin30Days := true} == false)

-- amended injunction at 31 days, no notice (P12): needs compliance with (a)
#guard (actionMaintainable {startedAsInjunctionAmendedToDamages := true, daysFromCommencementToAmendment := 31} == false)

end CaliforniaLaw.CIV.S1782
