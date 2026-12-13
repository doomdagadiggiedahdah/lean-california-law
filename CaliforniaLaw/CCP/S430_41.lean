/-!
# Code of Civil Procedure § 430.41

Status: **passed**

## The law

Stats. 2023, Ch. 478, Sec. 9 (AB 1756, 2023-24 session). In force from 2024-01-01.

**P01** (a) Before filing a demurrer pursuant to this chapter, the demurring party shall meet and confer in person, by telephone, or by video conference with the party who filed the pleading that is subject to demurrer for the purpose of determining whether an agreement can be reached that would resolve the objections to be raised in the demurrer.

**P02** If an amended complaint, cross-complaint, or answer is filed, the responding party shall meet and confer again with the party who filed the amended pleading before filing a demurrer to the amended pleading.

**P03** (1) As part of the meet and confer process, the demurring party shall identify all of the specific causes of action that it believes are subject
to demurrer and identify with legal support the basis of the deficiencies.

**P04** The party who filed the complaint, cross-complaint, or answer shall provide legal support for its position that the pleading is legally sufficient or, in the alternative, how the complaint, cross-complaint, or answer could be amended to cure any legal insufficiency.

**P05** (2) The parties shall meet and confer at least 5 days before the date the responsive pleading is due.

**P06** If the parties are not able to meet and confer at least 5 days before the date the responsive pleading is due, the demurring party shall be granted an automatic 30-day extension of time within which to file a responsive pleading, by filing and serving, on or before the date on which a demurrer would be due, a declaration stating under penalty of perjury that a good faith attempt to meet and confer was made and
explaining the reasons why the parties could not meet and confer.

**P07** The 30-day extension shall commence from the date the responsive pleading was previously due, and the demurring party shall not be subject to default during the period of the extension.

**P08** Any further extensions shall be obtained by court order upon a showing of good cause.

**P09** (3) The demurring party shall file and serve with the demurrer a declaration stating either of the following:

**P10** (A) The means by which the demurring party met and conferred with the party who filed the pleading subject to demurrer, and that the parties did not reach an agreement resolving the objections raised in the demurrer.

**P11** (B) That the party who filed the pleading subject to demurrer failed
to respond to the meet and confer request of the demurring party or otherwise failed to meet and confer in good faith.

**P12** (4) A determination by the court that the meet and confer process was insufficient shall not be grounds to overrule or sustain a demurrer.

**P13** (b) A party demurring to a pleading that has been amended after a demurrer to an earlier version of the pleading was sustained shall not demur to any portion of the amended complaint, cross-complaint, or answer on grounds that could have been raised by demurrer to the earlier version of the complaint, cross-complaint, or answer.

**P14** (c) If a court sustains a demurrer to one or more causes of action and grants leave to amend, the court may order a conference of the
parties before an amended complaint or cross-complaint or a demurrer to an amended complaint or cross-complaint, may be filed.

**P15** If a conference is held, the court shall not preclude a party from filing a demurrer and the time to file a demurrer shall not begin until after the conference has concluded.

**P16** This section does not prohibit the court from ordering a conference on its own motion at any time or prevent a party from requesting that the court order a conference to be held.

**P17** (d) This section does not apply to the following civil actions:

**P18** (1) An action in which a party not represented by counsel is incarcerated in a local, state, or federal correctional institution.

**P19** (2) A proceeding in forcible entry, forcible detainer, or unlawful detainer.

**P20** (e) (1) In response to a demurrer and prior to the case being at issue, a complaint or cross-complaint shall not be amended more than three times, absent an offer to the trial court as to such additional facts to be pleaded that there is a reasonable possibility the defect can be cured to state a cause of action.

**P21** The three-amendment limit shall not include an amendment made without leave of the court pursuant to Section 472, provided the amendment is made before a demurrer to the original complaint or cross-complaint is filed.

**P22** (2) Nothing in this section affects the rights of a party to amend its pleading or respond to an amended pleading after the case is at issue.

**P23** (f) Nothing in this section
affects appellate review or the rights of a party pursuant to Section 430.80.

**P24** (g) If a demurrer is overruled as to a cause of action and that cause of action is not further amended, the demurring party preserves its right to appeal after final judgment without filing a further demurrer.
-/

/-!
## Choices made where the text is open

- Can the automatic 30-day extension be used more than once (e.g. again after an amended pleading)? I allowed it once per pleading, as the list of facts's flag suggests.
- Does the subdivision (b) bar apply only when the demurring party is demurring to an amended pleading? I required demurringToAmendedPleadingAfterSustained as well as the other two facts.
- "5 days" is read as calendar days; the text does not say.
- Does the extension need the declaration to be truthful (good faith attempt) or only filed on time? I used only the filed-on-time fact.
- Does the three-amendment limit count amendments made by leave of court only, or all? The list of facts counts all except a section 472 amendment before the first demurrer.
- Can a "further extension" by court order (P08) or a conference order (P14-P16) change the due date? Not modelled; the list of facts has no facts for them.
- Whether a P15 court conference after a sustained demurrer changes which grounds P13 bars is not stated; left out.
- Whether a meet-and-confer that happened fewer than 5 days before the due date still counts for P01 (as opposed to only triggering the P06 extension) is not stated; left out.
-/

/-!
## Points a checker marked as unclear or missing

- The code allows only one automatic 30-day extension per pleading (P06-P08). 'Any further extensions shall be obtained by court order' supports this.
- The P15 rule that demurrer time does not start until a court-ordered conference ends, and the P09-P11 declaration contents, are not modeled.
-/

namespace CaliforniaLaw.CCP.S430_41

/-- Kind of pleading involved (P02, P13, P20). -/
inductive PleadingKind where
  /-- A complaint (P20). -/
  | complaint
  /-- A cross-complaint (P20). -/
  | crossComplaint
  /-- An answer (P02). The three-amendment limit of P20 does not cover answers. -/
  | answer
  deriving DecidableEq, Repr

/-- Facts about a demurrer and the meet-and-confer rules (CCP 430.41, in force from 2024-01-01). -/
structure Case where
  /-- Kind of pleading that is demurred to or amended (P02, P20). -/
  pleadingKind : PleadingKind := PleadingKind.complaint
  /-- A party not represented by counsel is incarcerated in a local, state or federal correctional institution (P18). If so the whole section does not apply. -/
  unrepresentedPartyIncarcerated : Bool := false
  /-- The proceeding is forcible entry, forcible detainer or unlawful detainer (P19). If so the whole section does not apply. -/
  forcibleOrUnlawfulDetainer : Bool := false
  /-- The pleading demurred to is an amended complaint, cross-complaint or answer (P02). -/
  pleadingIsAmended : Bool := false
  /-- The parties met and conferred in person, by telephone or by video conference, at least 5 days before the date the responsive pleading is due (P01, P05). Written exchanges alone do not count. -/
  metAndConferredAtLeast5DaysBeforeDue : Bool := false
  /-- The demurring party filed and served, on or before the date the demurrer would be due, a declaration under penalty of perjury that a good faith attempt to meet and confer was made and explaining why the parties could not meet (P06). -/
  extensionDeclarationFiledOnTime : Bool := false
  /-- The automatic 30-day extension has already been used for this pleading (P06-P08). Further extensions need a court order on good cause. -/
  automaticExtensionAlreadyUsed : Bool := false
  /-- The demurring party seeks to demur to part of an amended pleading (P13). -/
  demurringToAmendedPleadingAfterSustained : Bool := false
  /-- An earlier demurrer to an earlier version of the pleading was sustained (P13). -/
  priorDemurrerSustained : Bool := false
  /-- The ground of the new demurrer could have been raised by demurrer to the earlier version (P13). -/
  groundCouldHaveBeenRaisedEarlier : Bool := false
  /-- Number of times the complaint or cross-complaint has ALREADY been amended in response to a demurrer, before the case is at issue, NOT counting an amendment made without leave under Section 472 before a demurrer to the original was filed (P20, P21). -/
  amendmentsInResponseToDemurrer : Nat := 0
  /-- The case is at issue (P22). -/
  caseAtIssue : Bool := false
  /-- The party offered the trial court additional facts to be pleaded showing a reasonable possibility the defect can be cured (P20). -/
  offerShowingReasonablePossibilityOfCure : Bool := false
  deriving DecidableEq, Repr

/-
(a) "Before filing a demurrer pursuant to this chapter, the demurring party shall meet and confer
in person, by telephone, or by video conference ..."  "If an amended complaint, cross-complaint,
or answer is filed, the responding party shall meet and confer again ..."
(d) "This section does not apply to the following civil actions: (1) An action in which a party not
represented by counsel is incarcerated in a local, state, or federal correctional institution.
(2) A proceeding in forcible entry, forcible detainer, or unlawful detainer."
-/
/-- True if the demurring party must meet and confer before filing the demurrer (P01-P02): true unless an exception in subdivision (d) applies (P17-P19). Does NOT cover how the process is done. -/
def mustMeetAndConfer (c : Case) : Bool :=
  !(c.unrepresentedPartyIncarcerated || c.forcibleOrUnlawfulDetainer)

/-
(a)(2) "The parties shall meet and confer at least 5 days before the date the responsive pleading is
due. If the parties are not able to meet and confer at least 5 days before the date the responsive
pleading is due, the demurring party shall be granted an automatic 30-day extension ..., by filing
and serving, on or before the date on which a demurrer would be due, a declaration ..."
"Any further extensions shall be obtained by court order upon a showing of good cause."
Reading: only one automatic extension (the 30-day extension is granted once); listed in questions.
-/
/-- Number of days of automatic extension to file a responsive pleading (P06-P07): 30 if the section applies (no subdivision (d) exception), the parties did not confer at least 5 days before the due date, the declaration was filed on time, and no automatic extension was already used; 0 otherwise. Does NOT cover court-ordered extensions. -/
def automaticExtensionDays (c : Case) : Nat :=
  if mustMeetAndConfer c && !c.metAndConferredAtLeast5DaysBeforeDue
      && c.extensionDeclarationFiledOnTime && !c.automaticExtensionAlreadyUsed then 30 else 0

/-
(b) "A party demurring to a pleading that has been amended after a demurrer to an earlier version of
the pleading was sustained shall not demur to any portion of the amended complaint, cross-complaint,
or answer on grounds that could have been raised by demurrer to the earlier version ..."
-/
/-- True if the party may demur on the ground in question to an amended pleading: false only if the section applies (no subdivision (d) exception, P17-P19), a prior demurrer was sustained and the ground could have been raised against the earlier version (P13); true otherwise. -/
def mayDemurOnGround (c : Case) : Bool :=
  !(mustMeetAndConfer c && c.demurringToAmendedPleadingAfterSustained
      && c.priorDemurrerSustained && c.groundCouldHaveBeenRaisedEarlier)

/-
(e)(1) "In response to a demurrer and prior to the case being at issue, a complaint or
cross-complaint shall not be amended more than three times, absent an offer to the trial court as to
such additional facts to be pleaded that there is a reasonable possibility the defect can be cured..."
(e)(2) "Nothing in this section affects the rights of a party to amend ... after the case is at issue."
With three amendments already made, a further one would be the fourth, so it is barred.
-/
/-- True if the complaint or cross-complaint may be amended once more in response to a demurrer before the case is at issue. The three-amendment limit (P20) bars a further amendment once three have already been made, unless there is an offer showing reasonable possibility of cure; so allowed when fewer than three have been made, or when the offer was made. Also true when the case is at issue (P22), when the pleading is an answer, or when the section does not apply because of subdivision (d) (P17-P19). -/
def furtherAmendmentAllowed (c : Case) : Bool :=
  !mustMeetAndConfer c || c.caseAtIssue || c.pleadingKind == PleadingKind.answer
    || decide (c.amendmentsInResponseToDemurrer < 3) || c.offerShowingReasonablePossibilityOfCure

#guard mustMeetAndConfer {}
#guard !mustMeetAndConfer { unrepresentedPartyIncarcerated := true }
#guard !mustMeetAndConfer { forcibleOrUnlawfulDetainer := true }
#guard automaticExtensionDays { extensionDeclarationFiledOnTime := true } == 30
#guard automaticExtensionDays { extensionDeclarationFiledOnTime := false } == 0
#guard automaticExtensionDays { extensionDeclarationFiledOnTime := true, metAndConferredAtLeast5DaysBeforeDue := true } == 0
#guard automaticExtensionDays { extensionDeclarationFiledOnTime := true, automaticExtensionAlreadyUsed := true } == 0
#guard automaticExtensionDays { extensionDeclarationFiledOnTime := true, forcibleOrUnlawfulDetainer := true } == 0
#guard !mayDemurOnGround { demurringToAmendedPleadingAfterSustained := true, priorDemurrerSustained := true, groundCouldHaveBeenRaisedEarlier := true }
#guard mayDemurOnGround { demurringToAmendedPleadingAfterSustained := true, priorDemurrerSustained := true, groundCouldHaveBeenRaisedEarlier := false }
#guard mayDemurOnGround { demurringToAmendedPleadingAfterSustained := true, priorDemurrerSustained := true, groundCouldHaveBeenRaisedEarlier := true, forcibleOrUnlawfulDetainer := true }
#guard furtherAmendmentAllowed { amendmentsInResponseToDemurrer := 2 }
#guard !furtherAmendmentAllowed { amendmentsInResponseToDemurrer := 3 }
#guard furtherAmendmentAllowed { amendmentsInResponseToDemurrer := 3, offerShowingReasonablePossibilityOfCure := true }
#guard furtherAmendmentAllowed { amendmentsInResponseToDemurrer := 5, caseAtIssue := true }
#guard furtherAmendmentAllowed { amendmentsInResponseToDemurrer := 5, pleadingKind := PleadingKind.answer }
#guard !furtherAmendmentAllowed { amendmentsInResponseToDemurrer := 4, pleadingKind := PleadingKind.crossComplaint }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- plain demurrer must meet and confer (P01): demurring party shall meet and confer before filing
#guard (mustMeetAndConfer {} == true)

-- amended pleading must meet again (P02): shall meet and confer again before demurring to the amended pleading
#guard (mustMeetAndConfer {pleadingIsAmended := true} == true)

-- amended answer must meet again (P02): P02 covers amended answers
#guard (mustMeetAndConfer {pleadingIsAmended := true, pleadingKind := PleadingKind.answer} == true)

-- unrepresented incarcerated party (P17 P18): section does not apply
#guard (mustMeetAndConfer {unrepresentedPartyIncarcerated := true} == false)

-- unlawful detainer (P17 P19): section does not apply
#guard (mustMeetAndConfer {forcibleOrUnlawfulDetainer := true} == false)

-- extension with declaration, no conference (P06 P07): automatic 30-day extension
#guard (automaticExtensionDays {extensionDeclarationFiledOnTime := true} == 30)

-- no extension when conferred in time (P05 P06): extension only if parties could not meet 5 days before
#guard (automaticExtensionDays {metAndConferredAtLeast5DaysBeforeDue := true, extensionDeclarationFiledOnTime := true} == 0)

-- no extension without declaration (P06): extension obtained by filing the declaration
#guard (automaticExtensionDays {} == 0)

-- second automatic extension refused (P08): further extensions need court order
#guard (automaticExtensionDays {extensionDeclarationFiledOnTime := true, automaticExtensionAlreadyUsed := true} == 0)

-- no extension in unlawful detainer (P06 P19): section does not apply
#guard (automaticExtensionDays {extensionDeclarationFiledOnTime := true, forcibleOrUnlawfulDetainer := true} == 0)

-- ground available earlier after sustained demurrer (P13): shall not demur on grounds that could have been raised earlier
#guard (mayDemurOnGround {demurringToAmendedPleadingAfterSustained := true, priorDemurrerSustained := true, groundCouldHaveBeenRaisedEarlier := true, pleadingIsAmended := true} == false)

-- new ground after sustained demurrer (P13): bar covers only grounds that could have been raised
#guard (mayDemurOnGround {demurringToAmendedPleadingAfterSustained := true, priorDemurrerSustained := true, groundCouldHaveBeenRaisedEarlier := false, pleadingIsAmended := true} == true)

-- earlier ground but prior demurrer not sustained (P13): P13 requires an earlier demurrer to have been sustained
#guard (mayDemurOnGround {demurringToAmendedPleadingAfterSustained := true, priorDemurrerSustained := false, groundCouldHaveBeenRaisedEarlier := true, pleadingIsAmended := true} == true)

-- earlier ground barred but incarcerated exception (P13 P18): section does not apply
#guard (mayDemurOnGround {demurringToAmendedPleadingAfterSustained := true, priorDemurrerSustained := true, groundCouldHaveBeenRaisedEarlier := true, pleadingIsAmended := true, unrepresentedPartyIncarcerated := true} == true)

-- no amendments yet (P20): under three
#guard (furtherAmendmentAllowed {} == true)

-- two amendments made (P20): third amendment still allowed
#guard (furtherAmendmentAllowed {amendmentsInResponseToDemurrer := 2} == true)

-- three amendments made (P20): a fourth would exceed three
#guard (furtherAmendmentAllowed {amendmentsInResponseToDemurrer := 3} == false)

-- four amendments made (P20): over the limit
#guard (furtherAmendmentAllowed {amendmentsInResponseToDemurrer := 4} == false)

-- three amendments cross-complaint (P20): limit covers cross-complaints
#guard (furtherAmendmentAllowed {amendmentsInResponseToDemurrer := 3, pleadingKind := PleadingKind.crossComplaint} == false)

-- three amendments with offer of cure (P20): offer of additional facts lifts limit
#guard (furtherAmendmentAllowed {amendmentsInResponseToDemurrer := 3, offerShowingReasonablePossibilityOfCure := true} == true)

-- three amendments case at issue (P20 P22): limit only before case at issue
#guard (furtherAmendmentAllowed {amendmentsInResponseToDemurrer := 3, caseAtIssue := true} == true)

-- three amendments to answer (P20): limit names only complaint or cross-complaint
#guard (furtherAmendmentAllowed {amendmentsInResponseToDemurrer := 3, pleadingKind := PleadingKind.answer} == true)

-- three amendments in unlawful detainer (P19 P20): section does not apply
#guard (furtherAmendmentAllowed {amendmentsInResponseToDemurrer := 3, forcibleOrUnlawfulDetainer := true} == true)

end CaliforniaLaw.CCP.S430_41
