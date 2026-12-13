/-!
# Code of Civil Procedure § 484.360

Status: **passed**

## The law

Stats. 1974, Ch. 1516. In force from between 1974-01-01 and 1976-01-01 (exact day not in files).

**P01** (a) If the defendant files and serves a claim of exemption and the plaintiff desires to oppose the claim, he shall file and serve on the defendant, not less than two days before the date set for the hearing, a notice of opposition to the claim of exemption, accompanied by an affidavit supporting any factual issues raised and points and authorities supporting any legal issues raised.

**P02** (b) If the defendant files and serves a claim of exemption and supporting affidavit as provided in Section 484.350 and the plaintiff does not file and serve a notice of opposition as provided in this
section, no writ of attachment shall be issued as to the property claimed to be exempt.

**P03** If all of the property described in the plaintiff’s application is claimed to be exempt and the plaintiff does not file and serve a notice of opposition as provided in this section, no hearing shall be held and no writ of attachment shall be issued.

**P04** (c) If the plaintiff files and serves a notice of opposition to the claim as provided in this section, the defendant has the burden of proving that the property is exempt from attachment.
-/

/-!
## Choices made where the text is open

- P03 does not say it needs a claim filed under Section 484.350. I read it as part of (b), so noHearingHeld needs the claim with affidavit. Please confirm.
- P04 (burden) does not mention the affidavit on the claim. I give the defendant the burden whenever a proper opposition was filed, whether or not the claim had an affidavit.
- "Not less than two days before the hearing" is read as at least 2 whole days (2 passes, 1 fails).
- "As provided in this section": I treat an opposition that is late, or lacks a needed affidavit or points and authorities, as no opposition. The text does not say what happens to an opposition that is only partly defective (for example, an affidavit missing for one factual issue).
- The header has no fact for whether the opposition was served on time versus filed on time. It uses one days field for the later of the two.
- Whether P03 (no hearing) and P04 (burden) apply when the claim of exemption was not filed with the supporting affidavit under 484.350.
-/

/-!
## Points a checker marked as unclear or missing

- P01 'accompanied by an affidavit supporting any factual issues raised and points and authorities supporting any legal issues raised' is read conditionally: each attachment is needed only if that kind of issue is raised. That is a fair reading.
- P03 is read as part of (b), so the claim must have been filed with its affidavit. A fair reading.
-/

namespace CaliforniaLaw.CCP.S484_360

/-- Facts about one defendant's claim of exemption in an attachment proceeding (CCP 484.360). -/
structure Case where
  /-- The defendant filed and served a claim of exemption together with the supporting affidavit as provided in Section 484.350 (P02). -/
  claimWithAffidavitFiledAndServed : Bool := true
  /-- All of the property described in the plaintiff's application is claimed to be exempt (P03). -/
  allPropertyClaimedExempt : Bool := false
  /-- The plaintiff filed AND served a notice of opposition to the claim (P01). An opposition that is late or missing a required attachment is still recorded here as true; the fields below say what was wrong with it. -/
  oppositionFiledAndServed : Bool := false
  /-- Whole days between the date the opposition was both filed and served (the later of the two) and the date set for the hearing. The opposition must be at least 2 days before the hearing (P01). Unit: days. -/
  oppositionDaysBeforeHearing : Nat := 0
  /-- The opposition raises at least one factual issue (P01: an affidavit is needed "supporting any factual issues raised"). -/
  oppositionRaisesFactualIssue : Bool := false
  /-- The opposition raises at least one legal issue (P01: points and authorities are needed "supporting any legal issues raised"). -/
  oppositionRaisesLegalIssue : Bool := false
  /-- The opposition is accompanied by an affidavit supporting its factual issues (P01). -/
  oppositionHasAffidavit : Bool := false
  /-- The opposition is accompanied by points and authorities supporting its legal issues (P01). -/
  oppositionHasPointsAndAuthorities : Bool := false
  deriving DecidableEq, Repr

/-- A notice of opposition "as provided in this section": filed and served, not less than two days before the hearing, with an affidavit if factual issues are raised and points and authorities if legal issues are raised. -/
def properOpposition (c : Case) : Bool :=
  c.oppositionFiledAndServed &&
  decide (c.oppositionDaysBeforeHearing ≥ 2) &&
  (!c.oppositionRaisesFactualIssue || c.oppositionHasAffidavit) &&
  (!c.oppositionRaisesLegalIssue || c.oppositionHasPointsAndAuthorities)

/-- 1 if, under (b) (P02), no writ of attachment may issue as to the property claimed to be exempt because the plaintiff did not file and serve a notice of opposition "as provided in this section" (timely, with an affidavit if factual issues are raised, with points and authorities if legal issues are raised; an improper opposition counts as none); 0 otherwise. Applies only when the claim was filed with affidavit under 484.350. Does NOT cover whether the property is in fact exempt, or other grounds for refusing a writ. -/
/- (a) "he shall file and serve on the defendant, not less than two days before the date set for the hearing, a notice of
   opposition to the claim of exemption, accompanied by an affidavit supporting any factual issues raised and points and
   authorities supporting any legal issues raised."
   (b) "If the defendant files and serves a claim of exemption and supporting affidavit as provided in Section 484.350 and
   the plaintiff does not file and serve a notice of opposition as provided in this section, no writ of attachment shall be
   issued as to the property claimed to be exempt." -/
def writBarredForClaimedProperty (c : Case) : Nat :=
  if c.claimWithAffidavitFiledAndServed && !properOpposition c then 1 else 0

/-- 1 if, under P03, no hearing is held and no writ issues because all the property in the application is claimed exempt and there was no proper opposition; 0 otherwise. Does NOT cover hearings in other situations. -/
/- "If all of the property described in the plaintiff's application is claimed to be exempt and the plaintiff does not
   file and serve a notice of opposition as provided in this section, no hearing shall be held and no writ of attachment
   shall be issued." Read as part of (b), so the claim must be filed with affidavit. -/
def noHearingHeld (c : Case) : Nat :=
  if c.claimWithAffidavitFiledAndServed && c.allPropertyClaimedExempt && !properOpposition c then 1 else 0

/-- 1 if, under (c) (P04), the defendant has the burden of proving the property is exempt (because the plaintiff filed and served a proper opposition as provided in this section); 0 otherwise. Does NOT cover the standard of proof or whether the defendant meets it. -/
/- (c) "If the plaintiff files and serves a notice of opposition to the claim as provided in this section, the defendant
   has the burden of proving that the property is exempt from attachment." -/
def defendantHasBurden (c : Case) : Nat :=
  if properOpposition c then 1 else 0

def okOpp : Case := { oppositionFiledAndServed := true, oppositionDaysBeforeHearing := 2 }

#guard writBarredForClaimedProperty {} == 1
#guard writBarredForClaimedProperty okOpp == 0
#guard writBarredForClaimedProperty { okOpp with oppositionDaysBeforeHearing := 1 } == 1
#guard writBarredForClaimedProperty { okOpp with oppositionDaysBeforeHearing := 5 } == 0
#guard writBarredForClaimedProperty { okOpp with oppositionRaisesFactualIssue := true } == 1
#guard writBarredForClaimedProperty { okOpp with oppositionRaisesFactualIssue := true, oppositionHasAffidavit := true } == 0
#guard writBarredForClaimedProperty { okOpp with oppositionRaisesLegalIssue := true } == 1
#guard writBarredForClaimedProperty { okOpp with oppositionRaisesLegalIssue := true, oppositionHasPointsAndAuthorities := true } == 0
#guard writBarredForClaimedProperty { claimWithAffidavitFiledAndServed := false } == 0
#guard noHearingHeld { allPropertyClaimedExempt := true } == 1
#guard noHearingHeld {} == 0
#guard noHearingHeld { okOpp with allPropertyClaimedExempt := true } == 0
#guard noHearingHeld { allPropertyClaimedExempt := true, claimWithAffidavitFiledAndServed := false } == 0
#guard defendantHasBurden okOpp == 1
#guard defendantHasBurden {} == 0
#guard defendantHasBurden { okOpp with oppositionDaysBeforeHearing := 1 } == 0
#guard defendantHasBurden { okOpp with oppositionRaisesFactualIssue := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no opposition, partial claim (P02): claim with affidavit filed, plaintiff filed no opposition: no writ as to claimed property
#guard (writBarredForClaimedProperty {} == 1)

-- no opposition, partial claim, hearing still held (P03): not all property claimed exempt
#guard (noHearingHeld {} == 0)

-- no opposition, no burden (P04): no opposition filed
#guard (defendantHasBurden {} == 0)

-- no opposition, all property claimed (P02 P03): all property claimed exempt and no opposition: no hearing, no writ
#guard (noHearingHeld {allPropertyClaimedExempt := true} == 1 && writBarredForClaimedProperty {allPropertyClaimedExempt := true} == 1)

-- opposition exactly 2 days before (P01 P02 P04): not less than two days: 2 is enough
#guard (writBarredForClaimedProperty {oppositionFiledAndServed := true, oppositionDaysBeforeHearing := 2} == 0 && defendantHasBurden {oppositionFiledAndServed := true, oppositionDaysBeforeHearing := 2} == 1)

-- opposition 1 day before (P01 P02 P04): less than two days: not as provided in this section
#guard (writBarredForClaimedProperty {oppositionFiledAndServed := true, oppositionDaysBeforeHearing := 1} == 1 && defendantHasBurden {oppositionFiledAndServed := true, oppositionDaysBeforeHearing := 1} == 0)

-- opposition 3 days before (P01 P04): more than two days
#guard (defendantHasBurden {oppositionFiledAndServed := true, oppositionDaysBeforeHearing := 3} == 1)

-- late opposition, all property claimed (P01 P03): late opposition is not one as provided in this section
#guard (noHearingHeld {allPropertyClaimedExempt := true, oppositionFiledAndServed := true, oppositionDaysBeforeHearing := 1} == 1)

-- timely opposition, all property claimed (P03 P04): proper opposition: hearing held, defendant bears burden
#guard (noHearingHeld {allPropertyClaimedExempt := true, oppositionFiledAndServed := true, oppositionDaysBeforeHearing := 5} == 0 && defendantHasBurden {allPropertyClaimedExempt := true, oppositionFiledAndServed := true, oppositionDaysBeforeHearing := 5} == 1)

-- factual issue without affidavit (P01 P02): affidavit must accompany factual issues
#guard (writBarredForClaimedProperty {oppositionFiledAndServed := true, oppositionDaysBeforeHearing := 5, oppositionRaisesFactualIssue := true} == 1)

-- factual issue with affidavit (P01 P04): properly supported
#guard (defendantHasBurden {oppositionFiledAndServed := true, oppositionDaysBeforeHearing := 5, oppositionRaisesFactualIssue := true, oppositionHasAffidavit := true} == 1)

-- legal issue without points and authorities (P01 P04): points and authorities required for legal issues
#guard (defendantHasBurden {oppositionFiledAndServed := true, oppositionDaysBeforeHearing := 5, oppositionRaisesLegalIssue := true} == 0)

-- legal issue with points and authorities (P01 P02): properly supported
#guard (writBarredForClaimedProperty {oppositionFiledAndServed := true, oppositionDaysBeforeHearing := 5, oppositionRaisesLegalIssue := true, oppositionHasPointsAndAuthorities := true} == 0)

-- both issues, only affidavit (P01 P02): legal issue unsupported
#guard (writBarredForClaimedProperty {oppositionFiledAndServed := true, oppositionDaysBeforeHearing := 5, oppositionRaisesFactualIssue := true, oppositionRaisesLegalIssue := true, oppositionHasAffidavit := true} == 1)

-- both issues, both supports (P01 P04): fully proper opposition
#guard (defendantHasBurden {oppositionFiledAndServed := true, oppositionDaysBeforeHearing := 5, oppositionRaisesFactualIssue := true, oppositionRaisesLegalIssue := true, oppositionHasAffidavit := true, oppositionHasPointsAndAuthorities := true} == 1)

-- no claim with affidavit (P02): (b) requires claim and affidavit under 484.350
#guard (writBarredForClaimedProperty {claimWithAffidavitFiledAndServed := false} == 0)

end CaliforniaLaw.CCP.S484_360
