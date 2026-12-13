/-!
# Code of Civil Procedure § 460.5

Status: **passed**

## The law

Stats. 1972, Ch. 594. In force from between 1972-01-01 and 1974-01-01 (exact day not in files).

**P01** (a) In any action for libel or slander, for good cause shown upon ex parte written application, the court may order that the time to respond to the complaint is 20 days after the service of summons on the defendant.

**P02** The application shall be supported by an affidavit stating facts showing, among other things, that the alleged defamatory matter has been continuously published and that there is a reasonable likelihood that the publication will continue.

**P03** The order shall direct the clerk to endorse the summons to show that the time to respond has been shortened pursuant to this section.

**P04** A copy of the application, affidavit, and order shall be served with
the summons.

**P05** (b) In any such action, unless otherwise ordered by the court for good cause shown, the time allowed the defendant to respond to the complaint or amend the answer under Section 586 shall not exceed 10 days.

**P06** (c) The court shall give any such action precedence over all other civil actions, except actions to which special precedence is given by law, in the matter of the setting the case for hearing or trial, and in hearing the case, to the end that all such actions shall be quickly heard and determined.

**P07** Except for good cause shown, the court shall not grant a continuance in excess of 10 days without the consent of the adverse party.

**P08** (d) For purposes of this section, “continuously published” means three or more publications within 15 days.
-/

/-!
## Choices made where the text is open

- P08: "three or more publications within 15 days". I counted publications on days d to d + 15 (a span of at most 15). A 15-day window would be a span of at most 14. Which is meant?
- P08: do several publications on the same day count separately? I counted each list entry.
- P05: the header's cap functions do not check that the action is for libel or slander (the section says "any such action"). I followed the header and did not check it.
- P07: "Except for good cause shown ... without the consent of the adverse party": I read it as consent OR good cause. Could both be needed?
- P01: the header has one "goodCauseShown" for the 20-day order; (b)'s good cause for another time is a separate fact.
- Three publications whose first and last day numbers differ by exactly 15 (e.g. days 1, 8, 16): "within 15 days" may mean a difference of at most 15, or a window of 15 calendar days (difference at most 14).
- Several publications on the same day number (e.g. [5, 5, 5]): whether these count as three publications.
- Whether the (b) 10-day cap and (c) continuance limit apply to every libel/slander action or only to one where the time was shortened under (a) ("any such action").
-/

/-!
## Points a checker marked as unclear or missing

- 'three or more publications within 15 days' (P08) is modelled as publications on days d through d+15, so days 1, 8 and 16 qualify. Whether the window is 15 or 16 calendar days inclusive is a fair-reading choice.
- courtMayShortenTo20Days requires that continuous publication and likelihood of continuation are actually true, not just that the affidavit states facts showing them (P02). That is a fair reading.
- 'such action' in (b)/(c) could mean only libel/slander actions in which a shortening order was made. Either way, non-libel actions are outside the section, so the counterexamples hold.
- 'within 15 days' (P08). The code counts publications on days d..d+15 inclusive, so days 1, 8 and 16 count as continuous. A stricter reading (a 15-calendar-day window, d..d+14) would say no. Both readings are fair.
- when the court has ordered otherwise under (b), the code returns no statutory cap (none) rather than the ordered figure. That fits the doc's meaning: the statutory 10-day cap is displaced.
-/

namespace CaliforniaLaw.CCP.S460_5

/-- A libel or slander action and a request to shorten time (CCP 460.5). Time in days. -/
structure Case where
  /-- The action is for libel or slander (P01). -/
  isLibelOrSlander : Bool := false
  /-- Good cause is shown (P01). -/
  goodCauseShown : Bool := false
  /-- The application is ex parte and in writing (P01). -/
  exParteWrittenApplication : Bool := false
  /-- The application is supported by an affidavit stating facts showing continuous publication and a reasonable likelihood that it will continue (P02). -/
  affidavitSupportsApplication : Bool := false
  /-- The day numbers (any consistent day count) on which the matter was published (P08). -/
  publicationDays : List Nat := []
  /-- There is a reasonable likelihood that the publication will continue (P02). -/
  likelyToContinue : Bool := false
  /-- The court ordered a different response time for good cause under (b); none if not (P05). -/
  courtOrderedOtherResponseDays : Option Nat := none
  /-- The length in days of a continuance being requested (P07). -/
  continuanceDays : Nat := 0
  /-- Good cause is shown for a continuance longer than 10 days (P07). -/
  continuanceGoodCause : Bool := false
  /-- The adverse party consents to the continuance (P07). -/
  adversePartyConsents : Bool := false
  deriving DecidableEq, Repr

/-- Whether the matter is "continuously published": three or more publications within 15 days (P08). -/
-- "'continuously published' means three or more publications within 15 days."
-- Plainest reading (unclear, see the open points above): some publication day d such that at least three
-- listed publications fall on days d to d + 15. Two on the same day count as two publications.
def continuouslyPublished (c : Case) : Bool :=
  c.publicationDays.any (fun d =>
    decide (3 ≤ (c.publicationDays.filter (fun x => decide (d ≤ x) && decide (x ≤ d + 15))).length))

/-- Whether the court may order a response time of 20 days after service of summons: libel or slander, good cause, ex parte written application, affidavit, continuous publication and reasonable likelihood of continuation (P01, P02, P08). Does NOT say the court will. -/
-- "In any action for libel or slander, for good cause shown upon ex parte written application,
-- the court may order that the time to respond to the complaint is 20 days after the service of
-- summons ... supported by an affidavit stating facts showing ... that the alleged defamatory
-- matter has been continuously published and that there is a reasonable likelihood that the
-- publication will continue."
def courtMayShortenTo20Days (c : Case) : Bool :=
  c.isLibelOrSlander && c.goodCauseShown && c.exParteWrittenApplication &&
  c.affidavitSupportsApplication && continuouslyPublished c && c.likelyToContinue

/-- The statutory cap in days on the time to respond to the complaint or amend the answer under (b): some 10 unless the court ordered otherwise for good cause, in which case none (P05). -/
-- "unless otherwise ordered by the court for good cause shown, the time allowed the defendant to
-- respond to the complaint or amend the answer under Section 586 shall not exceed 10 days."
-- "In any such action" = libel or slander actions only; otherwise this section sets no cap.
def responseTimeCapDays (c : Case) : Option Nat :=
  if c.isLibelOrSlander then
    match c.courtOrderedOtherResponseDays with
    | none => some 10
    | some _ => none
  else none

/-- Whether the court may grant the requested continuance: true if it is 10 days or less, or the adverse party consents, or good cause is shown (P07). Does NOT cover precedence in setting. -/
-- "Except for good cause shown, the court shall not grant a continuance in excess of 10 days
-- without the consent of the adverse party."
-- Read as: a continuance over 10 days needs good cause or consent.
-- Subdivision (c) concerns "any such action" (libel or slander); other actions are not limited here.
def continuanceAllowed (c : Case) : Bool :=
  !c.isLibelOrSlander || decide (c.continuanceDays ≤ 10) || c.adversePartyConsents || c.continuanceGoodCause

#guard continuouslyPublished { publicationDays := [1, 2, 3] } == true
#guard continuouslyPublished { publicationDays := [1, 2] } == false
#guard continuouslyPublished { publicationDays := [] } == false
#guard continuouslyPublished { publicationDays := [1, 8, 16] } == true
#guard continuouslyPublished { publicationDays := [1, 8, 17] } == false
#guard continuouslyPublished { publicationDays := [5, 5, 5] } == true
#guard continuouslyPublished { publicationDays := [1, 20, 40, 60] } == false
#guard courtMayShortenTo20Days { isLibelOrSlander := true, goodCauseShown := true, exParteWrittenApplication := true, affidavitSupportsApplication := true, publicationDays := [1, 2, 3], likelyToContinue := true } == true
#guard courtMayShortenTo20Days { isLibelOrSlander := false, goodCauseShown := true, exParteWrittenApplication := true, affidavitSupportsApplication := true, publicationDays := [1, 2, 3], likelyToContinue := true } == false
#guard courtMayShortenTo20Days { isLibelOrSlander := true, goodCauseShown := true, exParteWrittenApplication := true, affidavitSupportsApplication := true, publicationDays := [1, 2], likelyToContinue := true } == false
#guard courtMayShortenTo20Days { isLibelOrSlander := true, goodCauseShown := true, exParteWrittenApplication := true, affidavitSupportsApplication := false, publicationDays := [1, 2, 3], likelyToContinue := true } == false
#guard responseTimeCapDays { isLibelOrSlander := true } == some 10
#guard responseTimeCapDays { isLibelOrSlander := true, courtOrderedOtherResponseDays := some 20 } == none
#guard responseTimeCapDays { isLibelOrSlander := false } == none
#guard continuanceAllowed { isLibelOrSlander := true, continuanceDays := 10 } == true
#guard continuanceAllowed { isLibelOrSlander := true, continuanceDays := 11 } == false
#guard continuanceAllowed { isLibelOrSlander := true, continuanceDays := 11, adversePartyConsents := true } == true
#guard continuanceAllowed { isLibelOrSlander := true, continuanceDays := 11, continuanceGoodCause := true } == true
#guard continuanceAllowed { isLibelOrSlander := false, continuanceDays := 30 } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- three pubs in 10 days (P08): three publications within 15 days
#guard (continuouslyPublished ({publicationDays := [1, 5, 10]} : Case) == true)

-- three pubs days 1 to 15 (P08): days 1 through 15 are a 15-day span
#guard (continuouslyPublished ({publicationDays := [1, 8, 15]} : Case) == true)

-- three pubs days 1 to 17 (P08): span of 17 days exceeds 15
#guard (continuouslyPublished ({publicationDays := [1, 8, 17]} : Case) == false)

-- two pubs only (P08): need three or more
#guard (continuouslyPublished ({publicationDays := [1, 2]} : Case) == false)

-- no pubs (P08): none
#guard (continuouslyPublished ({} : Case) == false)

-- unsorted list with three close (P08): 1, 5, 10 within 15 days
#guard (continuouslyPublished ({publicationDays := [20, 1, 10, 5]} : Case) == true)

-- three close among spread pubs (P08): 30, 35, 40 within 15 days
#guard (continuouslyPublished ({publicationDays := [1, 30, 35, 40]} : Case) == true)

-- spread pubs (P08): no three within 15 days
#guard (continuouslyPublished ({publicationDays := [1, 10, 30]} : Case) == false)

-- may shorten: all conditions (P01 P02 P08): all prerequisites met
#guard (courtMayShortenTo20Days ({isLibelOrSlander := true, goodCauseShown := true, exParteWrittenApplication := true, affidavitSupportsApplication := true, publicationDays := [1, 5, 10], likelyToContinue := true} : Case) == true)

-- no good cause (P01): good cause required
#guard (courtMayShortenTo20Days ({isLibelOrSlander := true, goodCauseShown := false, exParteWrittenApplication := true, affidavitSupportsApplication := true, publicationDays := [1, 5, 10], likelyToContinue := true} : Case) == false)

-- no written ex parte application (P01): requires ex parte written application
#guard (courtMayShortenTo20Days ({isLibelOrSlander := true, goodCauseShown := true, exParteWrittenApplication := false, affidavitSupportsApplication := true, publicationDays := [1, 5, 10], likelyToContinue := true} : Case) == false)

-- no affidavit (P02): application shall be supported by affidavit
#guard (courtMayShortenTo20Days ({isLibelOrSlander := true, goodCauseShown := true, exParteWrittenApplication := true, affidavitSupportsApplication := false, publicationDays := [1, 5, 10], likelyToContinue := true} : Case) == false)

-- not continuously published (P02 P08): must be continuously published
#guard (courtMayShortenTo20Days ({isLibelOrSlander := true, goodCauseShown := true, exParteWrittenApplication := true, affidavitSupportsApplication := true, publicationDays := [1, 20], likelyToContinue := true} : Case) == false)

-- not likely to continue (P02): reasonable likelihood of continuation required
#guard (courtMayShortenTo20Days ({isLibelOrSlander := true, goodCauseShown := true, exParteWrittenApplication := true, affidavitSupportsApplication := true, publicationDays := [1, 5, 10], likelyToContinue := false} : Case) == false)

-- not libel (P01): only libel or slander actions
#guard (courtMayShortenTo20Days ({isLibelOrSlander := false, goodCauseShown := true, exParteWrittenApplication := true, affidavitSupportsApplication := true, publicationDays := [1, 5, 10], likelyToContinue := true} : Case) == false)

-- cap 10 days (P05): shall not exceed 10 days
#guard (responseTimeCapDays ({isLibelOrSlander := true, goodCauseShown := true, exParteWrittenApplication := true, affidavitSupportsApplication := true, publicationDays := [1, 5, 10], likelyToContinue := true} : Case) == some 10)

-- cap lifted by court order (P05): unless otherwise ordered for good cause
#guard (responseTimeCapDays ({isLibelOrSlander := true, goodCauseShown := true, exParteWrittenApplication := true, affidavitSupportsApplication := true, publicationDays := [1, 5, 10], likelyToContinue := true, courtOrderedOtherResponseDays := some 30} : Case) == (none : Option Nat))

-- continuance 10 days (P07): not in excess of 10
#guard (continuanceAllowed ({isLibelOrSlander := true, continuanceDays := 10} : Case) == true)

-- continuance 9 days (P07): under 10
#guard (continuanceAllowed ({isLibelOrSlander := true, continuanceDays := 9} : Case) == true)

-- continuance 11 days (P07): in excess of 10 without consent or cause
#guard (continuanceAllowed ({isLibelOrSlander := true, continuanceDays := 11} : Case) == false)

-- continuance 11 days consent (P07): consent of adverse party
#guard (continuanceAllowed ({isLibelOrSlander := true, continuanceDays := 11, adversePartyConsents := true} : Case) == true)

-- continuance 11 days good cause (P07): except for good cause
#guard (continuanceAllowed ({isLibelOrSlander := true, continuanceDays := 11, continuanceGoodCause := true} : Case) == true)

-- audit 1 case 0 (whole section): The 10-day cap in (b) applies only to "such" actions, meaning libel or slander actions. For an action that is not libel or slander, this section sets no cap, so the result is none.
#guard (responseTimeCapDays { isLibelOrSlander := false } == none)

-- audit 1 case 1 (whole section): The 10-day limit on continuances sits in subdivision (c), which is about "any such action" (libel or slander). The whole section deals only with those actions. For a non-defamation action, this section puts no limit on a 30-day continuance.
#guard (continuanceAllowed { isLibelOrSlander := false, continuanceDays := 30 } == true)

end CaliforniaLaw.CCP.S460_5
