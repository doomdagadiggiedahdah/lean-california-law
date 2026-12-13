/-!
# Code of Civil Procedure § 439

Status: **passed**

## The law

Stats. 2023, Ch. 478, Sec. 11 (AB 1756, 2023-24 session). In force from 2024-01-01.

**P01** (a) Before filing a motion for judgment on the pleadings pursuant to this chapter, the moving party shall meet and confer in person, by telephone, or by video conference with the party who filed the pleading that is subject to the motion for judgment on the pleadings for the purpose of determining if an agreement can be reached that resolves the claims to be raised in the motion for judgment on the pleadings.

**P02** If an amended pleading is filed, the responding party shall meet and confer again with the party who filed the amended pleading before filing a motion for judgment on the pleadings against the amended pleading.

**P03** (1) As part of the meet and confer process, the moving party shall
identify all of the specific allegations that it believes are subject to judgment and identify with legal support the basis of the claims.

**P04** The party who filed the pleading shall provide legal support for its position that the pleading is not subject to judgment, or, in the alternative, how the pleading could be amended to cure any claims it is subject to judgment.

**P05** (2) The parties shall meet and confer at least 5 days before the date a motion for judgment on the pleadings is filed.

**P06** If the parties are unable to meet and confer by that time, the moving party shall be granted an automatic 30-day extension of time within which to file a motion for judgment on the pleadings, by filing and serving, on or before the date a motion for judgment on the pleadings must be filed, a declaration stating under penalty of perjury that a good faith attempt to
meet and confer was made and explaining the reasons why the parties could not meet and confer.

**P07** The 30-day extension shall commence from the date the motion for judgment on the pleadings was previously filed, and the moving party shall not be subject to default during the period of the extension.

**P08** Any further extensions shall be obtained by court order upon a showing of good cause.

**P09** (3) The moving party shall file and serve with the motion for judgment on the pleadings a declaration stating either of the following:

**P10** (A) The means by which the moving party met and conferred with the party who filed the pleading subject to the motion for judgment on the pleadings, and that the parties did not reach an agreement resolving the claims raised by the motion for judgment on the
pleadings.

**P11** (B) That the party who filed the pleading subject to the motion for judgment on the pleadings failed to respond to the meet and confer request of the moving party or otherwise failed to meet and confer in good faith.

**P12** (4) A determination by the court that the meet and confer process was insufficient shall not be grounds to grant or deny the motion for judgment on the pleadings.

**P13** (b) A party moving for judgment on a pleading that has been amended after a motion for judgment on the pleadings on an earlier version of the pleading was granted shall not move for judgment on any portion of the pleadings on grounds that could have been raised by a motion for judgment on the pleadings as to the earlier version of
the pleading.

**P14** (c) (1) If a court grants a motion for judgment on the pleadings and grants leave to amend, the court may order a conference of the parties before an amended pleading, or a motion for judgment on an amended pleading, may be filed.

**P15** If the conference is held, the court shall not preclude a party from filing a motion for judgment on the pleadings and the time to file a motion for judgment on the pleadings shall not begin until after the conference has concluded.

**P16** (2) This section does not prohibit the court from ordering a conference on its own motion at any time or prevent a party from requesting that the court order that a conference be held.

**P17** (d) This section does not apply to any of the
following:

**P18** (1) An action in which a party not represented by counsel is incarcerated in a local, state, or federal correctional institution.

**P19** (2) A proceeding in forcible entry, forcible detainer, or unlawful detainer.

**P20** (3) A special motion brought pursuant to Section 425.16.

**P21** (4) A motion brought less than 30 days before trial.

**P22** (e) (1) In response to a motion for judgment on the pleadings and before the case is at issue, a pleading shall not be amended more than three times, absent an offer to the trial court of additional facts to be pleaded that, if pleaded, would result in a reasonable possibility
that the defect can be cured.

**P23** The three-amendment limit does not include an amendment made without leave of the court pursuant to Section 472, if the amendment is made before a motion for judgments on the pleadings as to the original pleading is filed.

**P24** (2) This section does not affect the rights of a party to amend its pleading or respond to an amended pleading after the case is at issue.

**P25** (f) This section does not affect appellate review or the rights of a party pursuant to Section 430.80.

**P26** (g) If a motion for judgment on the pleadings is denied and the pleading is not further amended, the moving party preserves its right to appeal after final judgment without filing a further motion for judgment on the
pleadings.
-/

/-!
## Choices made where the text is open

- P22 "shall not be amended more than three times": I read it as up to three counted amendments allowed, a fourth barred (matches header). A court could read it differently.
- P05/P06: I use only the unableToMeet fact for the extension and ignore daysConferBeforeFiling. Is "unable to meet by that time" the same as fewer than 5 days before filing?
- P17: I treat the (d) exceptions as lifting the whole section, including the three-amendment limit in P22, so mayAmendAgain is true when an exception applies. Should the amendment limit still bind?
- P13 and P01-P02: header facts metAndConferred and groundCouldHaveBeenRaisedEarlier exist but no signature outputs a result for them, so those duties are marked out. Is a rule for "may file the motion" wanted?
- P06 extension: the header has no fact for whether the declaration was timely or whether the motion deadline itself is known; I rely on extensionDeclarationFiled being true only if timely.
- P22/P23: header counts amendments "in response to a motion"; whether an amendment after a granted motion with leave counts is left to the header fact.
- Whether mayAmendAgain is limited when a P18-P21 exception applies ("this section does not apply") — the three-amendment limit might then not bind; left out.
- How daysConferBeforeFiling interacts with unableToMeet for the extension (e.g. met only 3 days before filing with unableToMeet false): whether that counts as "unable to meet and confer by that time" is not settled by the fields; left out.
- Whether the extension requires metAndConferred to be false, or the declaration to be filed on or before the deadline beyond the single flag; left out.
-/

/-!
## Points a checker marked as unclear or missing

- P05-P06 - automaticExtensionDays relies only on the input fact unableToMeet and never reads daysConferBeforeFiling or metAndConferred. If the parties met only 1-4 days before the filing date, whether they were 'unable to meet and confer by that time' depends on how the user sets unableToMeet. The code's choice to treat that as an input fact is a fair one.
- P22 with P17-P21 - mayAmendAgain returns true whenever an exclusion in (d) applies, including P21 ('a motion brought less than 30 days before trial'), which is about a particular motion rather than the whole action. Treating it as switching off the three-amendment limit is a fair reading of 'This section does not apply'.
- P13 - groundCouldHaveBeenRaisedEarlier is a field but no function uses it, so nothing reports that such a motion ground is barred. P01-P04, P09-P11, P12 and P14-P16 are not computed either. None of the functions that exist gives a wrong answer because of this.
- P23 - the §472 exclusion is folded into the input countedAmendments, so the code cannot check whether a §472 amendment came before the first motion against the original pleading. The user has to work that out when entering the count.
-/

namespace CaliforniaLaw.CCP.S439

/-- Facts about a planned motion for judgment on the pleadings (CCP 439). -/
structure Case where
  /-- True if a party not represented by counsel is incarcerated in a correctional institution (P18). -/
  unrepresentedIncarceratedParty : Bool := false
  /-- True if the proceeding is forcible entry, forcible detainer or unlawful detainer (P19). -/
  unlawfulDetainerType : Bool := false
  /-- True if the motion is a special motion under Section 425.16 (P20). -/
  specialMotion42516 : Bool := false
  /-- True if the motion is brought less than 30 days before trial (P21). -/
  lessThan30DaysBeforeTrial : Bool := false
  /-- True if the parties met and conferred (in person, phone or video) before filing, and again for any amended pleading (P01-P02). -/
  metAndConferred : Bool := false
  /-- Days between the meet and confer and the date the motion is filed (P05). -/
  daysConferBeforeFiling : Nat := 0
  /-- True if the parties were unable to meet and confer in time (P06). -/
  unableToMeet : Bool := false
  /-- True if the moving party filed and served, on or before the filing deadline, a declaration under penalty of perjury of good-faith attempt and reasons (P06). -/
  extensionDeclarationFiled : Bool := false
  /-- True if the motion is against an amended pleading that was filed after an earlier motion was granted, and the ground could have been raised against the earlier version (P13). -/
  groundCouldHaveBeenRaisedEarlier : Bool := false
  /-- True if the case is at issue (P22, P24). -/
  atIssue : Bool := false
  /-- Number of times the pleading has been amended in response to a motion for judgment on the pleadings, not counting a no-leave amendment under Section 472 made before the first such motion on the original pleading (P22-P23). -/
  countedAmendments : Nat := 0
  /-- True if the amending party offered the court additional facts that would give a reasonable possibility of curing the defect (P22). -/
  offeredCuringFacts : Bool := false
  deriving DecidableEq, Repr

/-- Whether CCP 439 applies to this motion, so the meet-and-confer rules bind (true), i.e. none of the exceptions in P17-P21 applies. Does NOT cover whether the meet and confer was adequate; inadequacy is not a ground to grant or deny (P12). -/
/- "(d) This section does not apply to any of the following: (1) An action in which a party not represented by counsel is incarcerated ... (2) A proceeding in forcible entry, forcible detainer, or unlawful detainer. (3) A special motion brought pursuant to Section 425.16. (4) A motion brought less than 30 days before trial."
   "Any of" means one exception is enough. -/
def sectionApplies (c : Case) : Bool :=
  !(c.unrepresentedIncarceratedParty || c.unlawfulDetainerType
    || c.specialMotion42516 || c.lessThan30DaysBeforeTrial)

/-- Days of automatic extension to file the motion, in days: 30 if the section applies, the parties could not meet at least 5 days before filing, and the timely declaration was filed (P05-P07); otherwise 0. Further extensions need a court order (P08) and are not covered. -/
/- "The parties shall meet and confer at least 5 days before the date a motion ... is filed. If the parties are unable to meet and confer by that time, the moving party shall be granted an automatic 30-day extension of time ... by filing and serving, on or before the date a motion ... must be filed, a declaration ..."
   Reading: the header fact unableToMeet already means "unable to meet 5 days before"; daysConferBeforeFiling is not consulted. -/
def automaticExtensionDays (c : Case) : Nat :=
  if sectionApplies c && c.unableToMeet && c.extensionDeclarationFiled then 30 else 0

/-- Whether the pleading may be amended once more in response to a motion before the case is at issue (true): fewer than three counted amendments, or additional curing facts offered (P22-P24). Does NOT cover amendments after the case is at issue (always unaffected, so true). -/
/- "In response to a motion for judgment on the pleadings and before the case is at issue, a pleading shall not be amended more than three times, absent an offer to the trial court of additional facts to be pleaded that, if pleaded, would result in a reasonable possibility that the defect can be cured. The three-amendment limit does not include an amendment made without leave of the court pursuant to Section 472 ... This section does not affect the rights of a party to amend its pleading ... after the case is at issue."
   Reading: with 3 counted amendments a further one would be a fourth, so it is barred. If the section does not apply (exceptions in (d)), the limit does not bind either. -/
def mayAmendAgain (c : Case) : Bool :=
  !sectionApplies c || c.atIssue || decide (c.countedAmendments < 3) || c.offeredCuringFacts

#guard sectionApplies {} == true
#guard sectionApplies { unlawfulDetainerType := true } == false
#guard sectionApplies { lessThan30DaysBeforeTrial := true } == false
#guard sectionApplies { unrepresentedIncarceratedParty := true, specialMotion42516 := true } == false
#guard automaticExtensionDays { unableToMeet := true, extensionDeclarationFiled := true } == 30
#guard automaticExtensionDays { unableToMeet := true } == 0
#guard automaticExtensionDays { extensionDeclarationFiled := true } == 0
#guard automaticExtensionDays { unableToMeet := true, extensionDeclarationFiled := true, specialMotion42516 := true } == 0
#guard mayAmendAgain { countedAmendments := 2 } == true
#guard mayAmendAgain { countedAmendments := 3 } == false
#guard mayAmendAgain { countedAmendments := 4 } == false
#guard mayAmendAgain { countedAmendments := 3, offeredCuringFacts := true } == true
#guard mayAmendAgain { countedAmendments := 5, atIssue := true } == true
#guard mayAmendAgain { countedAmendments := 5, unlawfulDetainerType := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no exceptions: section applies (P01 P17): none of the P18-P21 exceptions applies
#guard (sectionApplies {} == true)

-- unrepresented incarcerated party (P17 P18): exception (d)(1)
#guard (sectionApplies {unrepresentedIncarceratedParty := true} == false)

-- unlawful detainer proceeding (P17 P19): exception (d)(2)
#guard (sectionApplies {unlawfulDetainerType := true} == false)

-- special motion 425.16 (P17 P20): exception (d)(3)
#guard (sectionApplies {specialMotion42516 := true} == false)

-- less than 30 days before trial (P17 P21): exception (d)(4)
#guard (sectionApplies {lessThan30DaysBeforeTrial := true} == false)

-- two exceptions at once (P17 P18 P19): any exception takes the motion out of the section
#guard (sectionApplies {unrepresentedIncarceratedParty := true, unlawfulDetainerType := true} == false)

-- poor meet and confer does not stop the section applying (P12 P17): inadequacy of meet and confer is not an exception
#guard (sectionApplies {metAndConferred := false, unableToMeet := true} == true)

-- unable to meet, declaration filed (P05 P06 P07): automatic 30-day extension on timely declaration
#guard (automaticExtensionDays {unableToMeet := true, extensionDeclarationFiled := true} == 30)

-- unable to meet, no declaration (P06): extension is obtained by filing the declaration
#guard (automaticExtensionDays {unableToMeet := true, extensionDeclarationFiled := false} == 0)

-- met in time 10 days before, no extension (P05 P06): parties met in time so no extension
#guard (automaticExtensionDays {metAndConferred := true, daysConferBeforeFiling := 10, unableToMeet := false} == 0)

-- unable to meet but special motion (P06 P17 P20): section does not apply
#guard (automaticExtensionDays {specialMotion42516 := true, unableToMeet := true, extensionDeclarationFiled := true} == 0)

-- unable to meet but within 30 days of trial (P06 P17 P21): section does not apply
#guard (automaticExtensionDays {lessThan30DaysBeforeTrial := true, unableToMeet := true, extensionDeclarationFiled := true} == 0)

-- no amendments yet (P22): under the three-amendment limit
#guard (mayAmendAgain {countedAmendments := 0} == true)

-- two amendments (P22): a third amendment is not more than three
#guard (mayAmendAgain {countedAmendments := 2} == true)

-- three amendments, no curing facts (P22): a fourth would be more than three
#guard (mayAmendAgain {countedAmendments := 3} == false)

-- four amendments, no curing facts (P22): over the limit
#guard (mayAmendAgain {countedAmendments := 4} == false)

-- three amendments with curing facts (P22): offer of curing facts lifts the limit
#guard (mayAmendAgain {countedAmendments := 3, offeredCuringFacts := true} == true)

-- three amendments, case at issue (P22 P24): limit applies only before the case is at issue
#guard (mayAmendAgain {countedAmendments := 3, atIssue := true} == true)

-- five amendments, at issue and curing facts (P22 P24): both reasons allow amendment
#guard (mayAmendAgain {countedAmendments := 5, atIssue := true, offeredCuringFacts := true} == true)

end CaliforniaLaw.CCP.S439
