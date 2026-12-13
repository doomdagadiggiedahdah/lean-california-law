/-!
# Code of Civil Procedure § 435.5

Status: **passed with doubts**

## The law

Stats. 2023, Ch. 478, Sec. 10 (AB 1756, 2023-24 session). In force from 2024-01-01.

**P01** (a) Before filing a motion to strike pursuant to this chapter, the moving party shall meet and confer in person, by telephone, or by video conference with the party who filed the pleading that is subject to the motion to strike for the purpose of determining if an agreement can be reached that resolves the objections to be raised in the motion to strike.

**P02** If an amended pleading is filed, the responding party shall meet and confer again with the party who filed the amended pleading before filing a motion to strike the amended pleading.

**P03** (1) As part of the meet and confer process, the moving party shall identify all of the specific allegations that it believes are subject to being
stricken and identify with legal support the basis of the deficiencies.

**P04** The party who filed the pleading shall provide legal support for its position that the pleading is legally sufficient, or, in the alternative, how the pleading could be amended to cure any legal insufficiency.

**P05** (2) The parties shall meet and confer at least 5 days before the date a motion to strike must be filed.

**P06** If the parties are unable to meet and confer at least 5 days before the date the motion to strike must be filed, the moving party shall be granted an automatic 30-day extension of time within which to file a motion to strike, by filing and serving, on or before the date a motion to strike must be filed, a declaration stating under penalty of perjury that a good faith attempt to meet and confer was made and explaining the reasons why the parties could not meet and
confer.

**P07** The 30-day extension shall commence from the date the motion to strike was previously due, and the moving party shall not be subject to default during the period of the extension.

**P08** Any further extensions shall be obtained by court order upon a showing of good cause.

**P09** (3) The moving party shall file and serve with the motion to strike a declaration stating either of the following:

**P10** (A) The means by which the moving party met and conferred with the party who filed the pleading subject to the motion to strike, and that the parties did not reach an agreement resolving the objections raised by the motion to strike.

**P11** (B) That the party who filed the pleading subject to the motion to strike failed to respond to the meet and
confer request of the moving party or otherwise failed to meet and confer in good faith.

**P12** (4) A determination by the court that the meet and confer process was insufficient shall not be grounds to grant or deny the motion to strike.

**P13** (b) A party moving to strike a pleading that has been amended after a motion to strike an earlier version of the pleading was granted shall not move to strike any portion of the pleadings on grounds that could have been raised by a motion to strike as to the earlier version of the pleading.

**P14** (c) (1) If a court grants a motion to strike and grants leave to amend, the court may order a conference of the parties before an amended pleading, or a motion to strike an amended
pleading, may be filed.

**P15** If the conference is held, the court shall not preclude a party from filing a motion to strike and the time to file a motion to strike shall not begin until after the conference has concluded.

**P16** (2) This section does not prohibit the court from ordering a conference on its own motion at any time or prevent a party from requesting that the court order that a conference be held.

**P17** (d) This section does not apply to any of the following:

**P18** (1) An action in which a party not represented by counsel is incarcerated in a local, state, or federal correctional institution.

**P19** (2) A proceeding in forcible entry, forcible detainer, or unlawful detainer.

**P20** (3) A special motion brought pursuant to Section 425.16.

**P21** (4) A motion brought less than 30 days before trial.

**P22** (e) (1) In response to a motion to strike and before the case is at issue, a pleading shall not be amended more than three times, absent an offer to the trial court of additional facts to be pleaded that, if pleaded, would result in a reasonable possibility that the
defect can be cured.

**P23** The three-amendment limit does not include an amendment made without leave of the court pursuant to Section 472, if the amendment is made before a motion to strike as to the original pleading is filed.

**P24** (2) This section does not affect the rights of a party to amend its pleading or respond to an amended pleading after the case is at issue.

**P25** (f) This section does not affect appellate review or the rights of a party pursuant to Section 430.80.

**P26** (g) If a motion to strike is denied and the pleading is not further amended, the moving party preserves its right to appeal after final judgment without filing a further motion to strike.
-/

/-!
## Doubts

- Subdivision (d) says the whole section does not apply to the excluded actions, including the three-amendment limit in (e). But mayAmendAgain is specified as 'case at issue, or fewer than 3 amendments, or an offer of additional facts', with no check of sectionApplies or the exclusion fields. For example: In an unlawful detainer proceeding (isEvictionProceeding = true), the pleading has already been amended 3 times in response to motions to strike, the case is not at issue, and no additional facts are offered. The section does not apply, so it puts no limit on amendment. mayAmendAgain as specified returns false.
-/

/-!
## Choices made where the text is open

- (d) says "This section does not apply" for four kinds of motions. I read that as also lifting the three-amendment limit in (e), so mayAmendAgain returns 1 when a (d) exception applies. The header comment for mayAmendAgain does not mention (d); a person should confirm.
- (a)(2) "unable to meet and confer at least 5 days before": read as any case where the meeting was fewer than 5 days before the deadline or never happened (header field). If the parties could have met but chose not to, the declaration still has to state a good-faith attempt; whether the declaration's content is truthful is not modelled.
- "Shall not be amended more than three times": read as three amendments allowed and the fourth barred, so three prior amendments blocks another.
- Whether the (e) limit counts amendments before a motion to strike is filed (other than those under Section 472, P23) is left to the caller through amendmentsInResponseToMotion.
- Header may be missing facts: whether this is an amended pleading requiring a new meet and confer (P02), and the (c) court-ordered conference that delays the filing time (P15).
- The automatic extension in P06 requires a declaration filed "on or before" the due date; the header gives a single flag, so timing of filing is the caller's job.
- Whether the (d) exceptions (e.g. unlawful detainer, motion less than 30 days before trial) also lift the three-amendment limit of (e)(1): "this section does not apply" suggests yes, but the motion-level exception (d)(3)/(d)(4) fits awkwardly with a pleading-level limit.
- Whether "meet and confer at least 5 days before" counts the deadline day itself, i.e. whether a meeting recorded as exactly 5 days before could be read either way depending on how days are counted.
-/

/-!
## Points a checker marked as unclear or missing

- mayAmendAgain treats a (d) exclusion as also lifting the (e) amendment limit, because (d) says 'this section does not apply'. That is a fair literal reading.
- The P23 carve-out (an amendment without leave under section 472, made before any motion to strike the original pleading) is not a field. It works only if the caller leaves such amendments out of amendmentsInResponseToMotion. Counting one would wrongly block a later amendment.
- Nothing models whether the meet and confer used an allowed means (in person, telephone or video; P01). It also does not model the P02 duty to meet again after an amended pleading, the P13 bar on grounds that could have been raised earlier, or the P15 timing after a court-ordered conference.
-/

namespace CaliforniaLaw.CCP.S435_5

/-- Facts about a motion to strike under CCP 435.5. -/
structure Case where
  /-- P18: a party not represented by counsel is incarcerated in a correctional institution. -/
  unrepresentedIncarceratedParty : Bool := false
  /-- P19: the proceeding is forcible entry, forcible detainer, or unlawful detainer. -/
  unlawfulDetainerProceeding : Bool := false
  /-- P20: the motion is a special motion under Section 425.16. -/
  specialMotion425_16 : Bool := false
  /-- P21: the motion is brought less than 30 days before trial. -/
  lessThan30DaysBeforeTrial : Bool := false
  /-- P05: days before the motion's filing deadline on which the parties met and conferred; none if they did not. -/
  meetAndConferDaysBeforeDeadline : Option Nat := none
  /-- P06: moving party filed and served, on or before the deadline, a declaration under penalty of perjury of a good faith attempt and reasons. -/
  extensionDeclarationFiled : Bool := false
  /-- P22: number of times the pleading has already been amended in response to a motion to strike before the case is at issue (excluding P23 amendments). -/
  amendmentsInResponseToMotion : Nat := 0
  /-- P22: an offer of additional facts that would give a reasonable possibility the defect can be cured was made to the court. -/
  offerOfCuringFacts : Bool := false
  /-- P24: the case is at issue. -/
  caseAtIssue : Bool := false
  deriving DecidableEq, Repr

/-- 1 if the meet-and-confer requirement of subdivision (a) applies to this motion; 0 if an exception in (d) applies. -/
-- (d): "This section does not apply to any of the following: (1) An action in which a party not
-- represented by counsel is incarcerated ... (2) A proceeding in forcible entry, forcible detainer,
-- or unlawful detainer. (3) A special motion brought pursuant to Section 425.16. (4) A motion
-- brought less than 30 days before trial."
-- Any one exception is enough ("any of the following").
def meetAndConferRequired (c : Case) : Nat :=
  if c.unrepresentedIncarceratedParty || c.unlawfulDetainerProceeding
      || c.specialMotion425_16 || c.lessThan30DaysBeforeTrial then 0 else 1

/-- Days of automatic extension of the time to file the motion to strike: 30 if the requirement applies, the parties did not meet and confer at least 5 days before the deadline, and the declaration was filed; otherwise 0. Does not cover further extensions by court order for good cause (P08). -/
-- (a)(2): "The parties shall meet and confer at least 5 days before the date a motion to strike must
-- be filed. If the parties are unable to meet and confer at least 5 days before ... the moving party
-- shall be granted an automatic 30-day extension ... by filing and serving, on or before the date a
-- motion to strike must be filed, a declaration stating under penalty of perjury that a good faith
-- attempt to meet and confer was made ..."
-- Meeting exactly 5 days before is "at least 5 days", so no extension; 4 days or none gets it.
def automaticExtensionDays (c : Case) : Nat :=
  let metInTime := match c.meetAndConferDaysBeforeDeadline with
    | none => false
    | some d => decide (d ≥ 5)
  if meetAndConferRequired c == 1 && !metInTime && c.extensionDeclarationFiled then 30 else 0

/-- 1 if the pleading may be amended again in response to a motion to strike without court exception: fewer than 3 prior amendments, or an offer of curing facts made, or the case is at issue (P22-P24); otherwise 0. -/
-- (e)(1): "In response to a motion to strike and before the case is at issue, a pleading shall not be
-- amended more than three times, absent an offer to the trial court of additional facts to be pleaded
-- that, if pleaded, would result in a reasonable possibility that the defect can be cured."
-- (e)(2): "This section does not affect the rights of a party to amend ... after the case is at issue."
-- (d): "This section does not apply to ..." -- read as also lifting the amendment limit in (e)
-- when a (d) exception applies (flagged in the open points above).
def mayAmendAgain (c : Case) : Nat :=
  if meetAndConferRequired c == 0 || decide (c.amendmentsInResponseToMotion < 3)
      || c.offerOfCuringFacts || c.caseAtIssue then 1 else 0

#guard meetAndConferRequired {} = 1
#guard meetAndConferRequired { unrepresentedIncarceratedParty := true } = 0
#guard meetAndConferRequired { unlawfulDetainerProceeding := true } = 0
#guard meetAndConferRequired { specialMotion425_16 := true } = 0
#guard meetAndConferRequired { lessThan30DaysBeforeTrial := true } = 0
-- extension: met exactly 5 days before -> none; 4 days -> extension
#guard automaticExtensionDays { meetAndConferDaysBeforeDeadline := some 5, extensionDeclarationFiled := true } = 0
#guard automaticExtensionDays { meetAndConferDaysBeforeDeadline := some 4, extensionDeclarationFiled := true } = 30
#guard automaticExtensionDays { meetAndConferDaysBeforeDeadline := some 6, extensionDeclarationFiled := true } = 0
#guard automaticExtensionDays { extensionDeclarationFiled := true } = 30
#guard automaticExtensionDays { meetAndConferDaysBeforeDeadline := some 4 } = 0
#guard automaticExtensionDays { extensionDeclarationFiled := true, specialMotion425_16 := true } = 0
-- amendments: 2 prior ok, 3 prior blocked, exceptions
#guard mayAmendAgain { amendmentsInResponseToMotion := 2 } = 1
#guard mayAmendAgain { amendmentsInResponseToMotion := 3 } = 0
#guard mayAmendAgain { amendmentsInResponseToMotion := 3, offerOfCuringFacts := true } = 1
#guard mayAmendAgain { amendmentsInResponseToMotion := 5, caseAtIssue := true } = 1
#guard mayAmendAgain { amendmentsInResponseToMotion := 4, unlawfulDetainerProceeding := true } = 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- ordinary motion, requirement applies (P01): no (d) exception
#guard (meetAndConferRequired {} == 1)

-- unrepresented incarcerated party (P17 P18): (d)(1)
#guard (meetAndConferRequired { unrepresentedIncarceratedParty := true } == 0)

-- unlawful detainer (P17 P19): (d)(2)
#guard (meetAndConferRequired { unlawfulDetainerProceeding := true } == 0)

-- anti-SLAPP special motion (P17 P20): (d)(3)
#guard (meetAndConferRequired { specialMotion425_16 := true } == 0)

-- less than 30 days before trial (P17 P21): (d)(4)
#guard (meetAndConferRequired { lessThan30DaysBeforeTrial := true } == 0)

-- no meeting, declaration filed (P05 P06): automatic 30-day extension
#guard (automaticExtensionDays { meetAndConferDaysBeforeDeadline := none, extensionDeclarationFiled := true } == 30)

-- no meeting, no declaration (P06): extension requires the declaration
#guard (automaticExtensionDays { meetAndConferDaysBeforeDeadline := none, extensionDeclarationFiled := false } == 0)

-- met exactly 5 days before (P05 P06): met at least 5 days before, no extension
#guard (automaticExtensionDays { meetAndConferDaysBeforeDeadline := some 5, extensionDeclarationFiled := true } == 0)

-- met 4 days before, declaration (P05 P06): unable to meet at least 5 days before
#guard (automaticExtensionDays { meetAndConferDaysBeforeDeadline := some 4, extensionDeclarationFiled := true } == 30)

-- met 6 days before (P05): requirement satisfied
#guard (automaticExtensionDays { meetAndConferDaysBeforeDeadline := some 6, extensionDeclarationFiled := true } == 0)

-- met on deadline day, declaration (P05 P06): less than 5 days
#guard (automaticExtensionDays { meetAndConferDaysBeforeDeadline := some 0, extensionDeclarationFiled := true } == 30)

-- met 4 days before, no declaration (P06): no declaration
#guard (automaticExtensionDays { meetAndConferDaysBeforeDeadline := some 4, extensionDeclarationFiled := false } == 0)

-- unlawful detainer, no meeting, declaration (P06 P19): section does not apply
#guard (automaticExtensionDays { unlawfulDetainerProceeding := true, meetAndConferDaysBeforeDeadline := none, extensionDeclarationFiled := true } == 0)

-- 0 prior amendments (P22): under three
#guard (mayAmendAgain { amendmentsInResponseToMotion := 0 } == 1)

-- 2 prior amendments (P22): a third amendment is allowed
#guard (mayAmendAgain { amendmentsInResponseToMotion := 2 } == 1)

-- 3 prior amendments (P22): not more than three times
#guard (mayAmendAgain { amendmentsInResponseToMotion := 3 } == 0)

-- 4 prior amendments (P22): limit exceeded
#guard (mayAmendAgain { amendmentsInResponseToMotion := 4 } == 0)

-- 3 amendments with offer of curing facts (P22): offer of additional facts lifts the limit
#guard (mayAmendAgain { amendmentsInResponseToMotion := 3, offerOfCuringFacts := true } == 1)

-- 3 amendments, case at issue (P22 P24): limit applies only before the case is at issue
#guard (mayAmendAgain { amendmentsInResponseToMotion := 3, caseAtIssue := true } == 1)

end CaliforniaLaw.CCP.S435_5
