/-!
# Code of Civil Procedure § 1172

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** On the trial of any proceeding for any forcible entry or forcible detainer, the plaintiff shall only be required to show, in addition to the forcible entry or forcible detainer complained of, that he was peaceably in the actual possession at the time of the forcible entry, or was entitled to the possession at the time of the forcible detainer.

**P02** The defendant may show in his defense that he or his ancestors, or those whose interest in such premises he claims, have been in the quiet possession thereof for the space of one whole year together next before the commencement of the proceedings, and that his interest therein is not then ended or
determined; and such showing is a bar to the proceedings.
-/

/-!
## Choices made where the text is open

- "Shall only be required to show" is read as: plaintiff needs the entry-plus-possession limb or the detainer-plus-entitlement limb, nothing else; whether the defense is also a plaintiff element is not decided here.
- "One whole year together next before the commencement" is taken as given in the header's single Bool; what counts as quiet possession or tacking of ancestors' possession is left to a court.
- The enactment date is not in the files, so no date check is modelled.
-/

/-!
## Points a checker marked as unclear or missing

- The one whole year of continuous quiet possession immediately before commencement, including tacking through ancestors or predecessors, is a single boolean. No duration or date facts are modeled.
-/

namespace CaliforniaLaw.CCP.S1172

/-- Facts at trial of a forcible entry or forcible detainer proceeding (CCP 1172). -/
structure Case where
  /-- A forcible entry was shown to have occurred (P01). -/
  forcibleEntryShown : Bool := false
  /-- A forcible detainer was shown to have occurred (P01). -/
  forcibleDetainerShown : Bool := false
  /-- Plaintiff was peaceably in actual possession at the time of the forcible entry (P01). -/
  plaintiffPeaceablyInPossessionAtEntry : Bool := false
  /-- Plaintiff was entitled to possession at the time of the forcible detainer (P01). -/
  plaintiffEntitledAtDetainer : Bool := false
  /-- Defendant, or ancestors, or those whose interest he claims, were in quiet possession for one whole year together immediately before the proceedings began (P02). -/
  defendantQuietPossessionOneYear : Bool := false
  /-- Defendant's interest in the premises had ended or been determined when proceedings began (P02). -/
  defendantInterestEnded : Bool := false
  deriving DecidableEq, Repr

/-- True if the plaintiff has made the showing required: the forcible entry plus peaceable actual possession at that time, or the forcible detainer plus entitlement to possession at that time (P01). Does NOT cover the defense. -/
-- "the plaintiff shall only be required to show, in addition to the forcible entry or
-- forcible detainer complained of, that he was peaceably in the actual possession at the
-- time of the forcible entry, or was entitled to the possession at the time of the
-- forcible detainer."
-- Each limb is paired with its own event (entry with possession, detainer with entitlement).
def plaintiffShowingMade (c : Case) : Bool :=
  (c.forcibleEntryShown && c.plaintiffPeaceablyInPossessionAtEntry) ||
  (c.forcibleDetainerShown && c.plaintiffEntitledAtDetainer)

/-- True if the defendant's one-year quiet possession defense bars the proceedings (P02). -/
-- "the defendant may show ... quiet possession ... for the space of one whole year together
-- next before the commencement of the proceedings, and that his interest therein is not then
-- ended or determined; and such showing is a bar to the proceedings."
-- Both showings are needed ("and").
def defenseBars (c : Case) : Bool :=
  c.defendantQuietPossessionOneYear && !c.defendantInterestEnded

#guard plaintiffShowingMade ({ forcibleEntryShown := true, plaintiffPeaceablyInPossessionAtEntry := true } : Case)
#guard !plaintiffShowingMade ({ forcibleEntryShown := true } : Case)
#guard plaintiffShowingMade ({ forcibleDetainerShown := true, plaintiffEntitledAtDetainer := true } : Case)
#guard !plaintiffShowingMade ({ forcibleDetainerShown := true, plaintiffPeaceablyInPossessionAtEntry := true } : Case)
#guard !plaintiffShowingMade ({ forcibleEntryShown := true, plaintiffEntitledAtDetainer := true } : Case)
#guard !plaintiffShowingMade ({} : Case)
#guard defenseBars ({ defendantQuietPossessionOneYear := true } : Case)
#guard !defenseBars ({ defendantQuietPossessionOneYear := true, defendantInterestEnded := true } : Case)
#guard !defenseBars ({ defendantInterestEnded := false } : Case)
#guard !defenseBars ({} : Case)

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- entry plus peaceable possession (P01): required showing for forcible entry
#guard (plaintiffShowingMade {forcibleEntryShown := true, plaintiffPeaceablyInPossessionAtEntry := true} == true)

-- entry without possession (P01): must also show peaceable actual possession
#guard (plaintiffShowingMade {forcibleEntryShown := true} == false)

-- detainer plus entitlement (P01): required showing for forcible detainer
#guard (plaintiffShowingMade {forcibleDetainerShown := true, plaintiffEntitledAtDetainer := true} == true)

-- detainer without entitlement (P01): must show entitlement to possession
#guard (plaintiffShowingMade {forcibleDetainerShown := true} == false)

-- entry with only detainer entitlement (P01): entry requires peaceable actual possession at time of entry
#guard (plaintiffShowingMade {forcibleEntryShown := true, plaintiffEntitledAtDetainer := true} == false)

-- detainer with only entry possession (P01): detainer requires entitlement at time of detainer
#guard (plaintiffShowingMade {forcibleDetainerShown := true, plaintiffPeaceablyInPossessionAtEntry := true} == false)

-- nothing shown (P01): no forcible entry or detainer
#guard (plaintiffShowingMade {} == false)

-- possession without any forcible act (P01): must show the forcible entry or detainer complained of
#guard (plaintiffShowingMade {plaintiffPeaceablyInPossessionAtEntry := true, plaintiffEntitledAtDetainer := true} == false)

-- both theories shown (P01): showing made
#guard (plaintiffShowingMade {forcibleEntryShown := true, forcibleDetainerShown := true, plaintiffPeaceablyInPossessionAtEntry := true, plaintiffEntitledAtDetainer := true} == true)

-- showing made even if defense exists (P01 P02): showing is separate from the defense
#guard (plaintiffShowingMade {forcibleEntryShown := true, plaintiffPeaceablyInPossessionAtEntry := true, defendantQuietPossessionOneYear := true} == true)

-- defense: one year, interest continuing (P02): such showing is a bar
#guard (defenseBars {defendantQuietPossessionOneYear := true, defendantInterestEnded := false} == true)

-- defense: one year, interest ended (P02): interest must not be ended or determined
#guard (defenseBars {defendantQuietPossessionOneYear := true, defendantInterestEnded := true} == false)

-- defense: no year, interest continuing (P02): needs one whole year of quiet possession
#guard (defenseBars {defendantQuietPossessionOneYear := false, defendantInterestEnded := false} == false)

-- defense: neither (P02): neither element
#guard (defenseBars {defendantQuietPossessionOneYear := false, defendantInterestEnded := true} == false)

-- defense bars despite plaintiff showing (P01 P02): bar applies regardless of plaintiff's showing
#guard (defenseBars {forcibleEntryShown := true, plaintiffPeaceablyInPossessionAtEntry := true, defendantQuietPossessionOneYear := true} == true)

end CaliforniaLaw.CCP.S1172
