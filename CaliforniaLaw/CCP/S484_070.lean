/-!
# Code of Civil Procedure § 484.070

Status: **passed**

## The law

Stats. 1998, Ch. 932, Sec. 14 (AB 1094, 1997-98 session). In force from 1999-01-01.

**P01** (a) If the defendant claims that the personal property described in the plaintiff’s application, or a portion of such property, is exempt from attachment, the defendant shall claim the exemption as provided in this section.

**P02** If the defendant fails to make the claim or makes the claim but fails to prove that the personal property is exempt, the defendant may not later claim the exemption except as provided in Section 482.100.

**P03** (b) If the defendant desires to claim at the
hearing that real or personal property not described in the plaintiff’s application or real property described in the plaintiff’s application is exempt from attachment, in whole or in part, the defendant shall claim the exemption as provided in this section.

**P04** Failure to make the claim does not preclude the defendant from later claiming the exemption.

**P05** If the claim is made as provided in this section but the defendant fails to prove that the property is exempt from attachment, the defendant may not later claim that the property, or a portion thereof, is exempt except as provided in Section 482.100.

**P06** (c) The claim of exemption shall:

**P07** (1) Describe the property claimed to be exempt.

**P08** (2) Specify the statute section supporting the claim.

**P09** (d) The claim of
exemption shall be accompanied by an affidavit supporting any factual issues raised by the claim and points and authorities supporting any legal issues raised.

**P10** (e) The claim of exemption, together with any supporting affidavit and points and authorities, shall be filed and served on the plaintiff not less than five court days before the date set for the hearing.

**P11** (f) If the plaintiff desires to oppose the claim of exemption, the plaintiff shall file and serve on the defendant, not less than two days before the date set for the hearing, a notice of opposition to the claim of exemption, accompanied by an affidavit supporting any factual issues raised and points and authorities supporting any legal issues raised.

**P12** If the plaintiff does not file and serve a notice of opposition as provided in this subdivision, no writ of attachment shall be issued as to the property claimed to be
exempt.

**P13** If all of the property described in the plaintiff’s application is claimed to be exempt and the plaintiff does not file and serve a notice of opposition as provided in this subdivision, no hearing shall be held and no right to attach order or writ of attachment shall be issued and any temporary protective order issued pursuant to Chapter 6 (commencing with Section 486.010) immediately expires.

**P14** (g) If the plaintiff files and serves a notice of opposition to the claim as provided in this section, the defendant has the burden of proving that the property is exempt from attachment.
-/

/-!
## Choices made where the text is open

- mayClaimLater: for described personal property I treat a claim that is made and proved as keeping the right, and anything else as barred unless Section 482.100 allows it. The text only states the bars; a person should confirm the proved case.
- For "other" property where a claim was made but not properly made (for example late), I treat it as a claim made and not proved. The text does not say whether an improper claim counts as "made as provided in this section".
- noOppositionResult does not re-check claimProperlyMade (the header says it is for a properly made claim). If the claim is not properly made, the result is not meaningful.
- noOppositionResult returns the P13 result whenever all application property is claimed; it does not check whether the claim is for described personal property or other property.
- "Not less than two days" for opposition is read as at least 2 calendar days (the header says calendar); "not less than five court days" as at least 5 court days.
- Section 482.100 and the temporary protective order rules (Chapter 6) are outside this section.
- Subdivision (b) property where a claim was made but not "as provided in this section" (e.g. filed late) and not proved: P05 applies only to claims made as provided, but whether such a defective claim counts as "failure to make the claim" under P04 is not stated.
- Outcome of `noOppositionResult` when the defendant's claim itself was not properly made: P11-P13 assume a claim of exemption, and the section does not say what follows from a defective claim.
- Whether "all of the property described in the plaintiff's application" (P13) applies when the claim concerns subdivision (b) property.
-/

/-!
## Points a checker marked as unclear or missing

- The code treats a defendant whose claim stopped all proceedings as having 'failed to prove' the exemption: P13 (all property claimed, no opposition, no hearing) or P12 (no writ). So mayClaimLater { claimMade := true, allApplicationPropertyClaimed := true } is false. You can argue the defendant never had to prove anything, so P02's bar should not apply. The text does not settle this.
- noOppositionResult does not check whether the defendant's claim was properly made. P12 and P13 are keyed only to whether the plaintiff opposed, so this is a fair reading.
- P12/P13 say no writ issues if the plaintiff does not oppose 'the claim of exemption'; the code applies this only to a properly made claim (notApplicable otherwise). Reading 'claim of exemption' as the claim made under this section is fair.
- P11 'two days' is treated as calendar days, unlike the 'court days' in P10; this follows the text.
- audit 2 case 0: Literal reading: the defendant made the claim and never proved exemption, so the later claim is barred (false). Other reading: with all property claimed and no opposition, P13 says no hearing is held and the claim wins by default; there was never a chance to prove, so the defendant did not 'fail to prove' and is not barred (true). Both readings are fair.
- audit 2 case 1: Literal reading: a proper claim was made and exemption was not proved, so P05 bars a later claim (false). Other reading: no opposition was filed and P13 means no hearing is held, so there was no failure to prove and no bar (true). Both readings are fair.
- provedExempt merges 'proved', 'not proved' and 'no proof required' into one Bool, so the unopposed-claim situation cannot be expressed separately; this is the cause of the counterexamples.
-/

namespace CaliforniaLaw.CCP.S484_070

/-- Which property the defendant claims exempt. -/
inductive PropertyKind where
  /-- P01-P02: personal property described in the plaintiff's application (subdivision (a)). -/
  | describedPersonal
  /-- P03-P05: real or personal property NOT described in the application, or real property described in it (subdivision (b)). -/
  | other
  deriving DecidableEq, Repr

/-- Result when the plaintiff files no proper notice of opposition. -/
inductive NoOppositionResult where
  /-- P11-P12: opposition was filed properly, so this rule does not apply. -/
  | notApplicable
  /-- P12: no writ of attachment may issue as to the claimed property. -/
  | noWritForClaimedProperty
  /-- P13: all application property is claimed: no hearing, no right to attach order or writ, and any temporary protective order immediately expires. -/
  | noHearingNoWritTpoExpires
  deriving DecidableEq, Repr

/-- A defendant's claim of exemption from attachment (CCP 484.070). -/
structure Case where
  /-- P01, P03: which property is claimed. -/
  kind : PropertyKind := PropertyKind.describedPersonal
  /-- P01, P03: the defendant actually made a claim of exemption for it. -/
  claimMade : Bool := false
  /-- P07: the claim describes the property. -/
  describesProperty : Bool := true
  /-- P08: the claim specifies the supporting statute section. -/
  specifiesStatute : Bool := true
  /-- P09: the claim is accompanied by an affidavit on factual issues and points and authorities on legal issues. -/
  hasAffidavitAndPoints : Bool := true
  /-- P10: court days before the hearing on which the claim (with affidavit and points) was filed AND served on the plaintiff (the later of the two). -/
  claimFiledCourtDaysBefore : Nat := 5
  /-- P11: the plaintiff filed and served a notice of opposition with affidavit and points. -/
  oppositionFiled : Bool := false
  /-- P11: days (calendar) before the hearing on which the opposition was filed and served. Ignored if none filed. -/
  oppositionFiledDaysBefore : Nat := 2
  /-- P11: the opposition was accompanied by affidavit and points and authorities. -/
  oppositionHasAffidavitAndPoints : Bool := true
  /-- P13: ALL the property described in the plaintiff's application is claimed exempt. -/
  allApplicationPropertyClaimed : Bool := false
  /-- P02, P05: the defendant, at the hearing, proved the property is exempt. False if no proof was made or no hearing occurred. -/
  provedExempt : Bool := false
  /-- P02, P05: Section 482.100 (a separate section; one yes/no) allows a later claim. -/
  later482_100Allows : Bool := false
  deriving DecidableEq, Repr

/- "(c) The claim of exemption shall: (1) Describe the property claimed to be exempt. (2) Specify the statute section supporting the claim. (d) The claim of exemption shall be accompanied by an affidavit supporting any factual issues raised by the claim and points and authorities supporting any legal issues raised. (e) The claim of exemption, together with any supporting affidavit and points and authorities, shall be filed and served on the plaintiff not less than five court days before the date set for the hearing."
All of: claim made, description, statute, affidavit and points, and at least five court days. -/
/-- True if the claim meets the requirements: made, describes the property, specifies the statute, accompanied by affidavit and points, and filed and served at least five court days before the hearing (P06-P10). -/
def claimProperlyMade (c : Case) : Bool :=
  c.claimMade && c.describesProperty && c.specifiesStatute && c.hasAffidavitAndPoints
    && decide (c.claimFiledCourtDaysBefore ≥ 5)

/- "(a) ... If the defendant fails to make the claim or makes the claim but fails to prove that the personal property is exempt, the defendant may not later claim the exemption except as provided in Section 482.100."
"(b) ... Failure to make the claim does not preclude the defendant from later claiming the exemption. If the claim is made as provided in this section but the defendant fails to prove that the property is exempt from attachment, the defendant may not later claim that the property, or a portion thereof, is exempt except as provided in Section 482.100."
Described personal property: barred unless proved or 482.100 allows.
Other property: barred only if the claim was made as provided in this section and was not proved; otherwise (no claim, or a claim not made as provided) not barred. -/
/-- True if the defendant may still claim the exemption later for this property. False where the defendant failed to claim (described personal property) or properly claimed but failed to prove (P02, P05), unless Section 482.100 allows it. Not barred for other property with no claim (P04). Not barred if the exemption was proved. -/
def mayClaimLater (c : Case) : Bool :=
  if c.provedExempt then true
  else
    match c.kind with
    | PropertyKind.describedPersonal => c.later482_100Allows
    | PropertyKind.other =>
        if claimProperlyMade c then c.later482_100Allows else true

/-- Helper: the plaintiff properly filed and served an opposition (with affidavit and points, at least two days before the hearing). -/
def oppositionProper (c : Case) : Bool :=
  c.oppositionFiled && c.oppositionHasAffidavitAndPoints
    && decide (c.oppositionFiledDaysBefore ≥ 2)

/- "(f) ... the plaintiff shall file and serve on the defendant, not less than two days before the date set for the hearing, a notice of opposition ... accompanied by an affidavit ... and points and authorities ... If the plaintiff does not file and serve a notice of opposition as provided in this subdivision, no writ of attachment shall be issued as to the property claimed to be exempt. If all of the property described in the plaintiff's application is claimed to be exempt and the plaintiff does not file and serve a notice of opposition as provided in this subdivision, no hearing shall be held and no right to attach order or writ of attachment shall be issued and any temporary protective order ... immediately expires."
Applies to a properly made claim; otherwise notApplicable. "two days" is read as calendar days, as the header says. -/
/-- What follows when the plaintiff does not properly file and serve a notice of opposition (at least two days before the hearing, with affidavit and points), for a properly made claim (P11-P13). -/
def noOppositionResult (c : Case) : NoOppositionResult :=
  if (!claimProperlyMade c) || oppositionProper c then NoOppositionResult.notApplicable
  else if c.allApplicationPropertyClaimed then NoOppositionResult.noHearingNoWritTpoExpires
  else NoOppositionResult.noWritForClaimedProperty

/- "(g) If the plaintiff files and serves a notice of opposition to the claim as provided in this section, the defendant has the burden of proving that the property is exempt from attachment." -/
/-- True if the defendant has the burden of proving the property is exempt: the plaintiff properly filed and served opposition (P14). -/
def defendantHasBurden (c : Case) : Bool := oppositionProper c

def okClaim : Case := { claimMade := true }

#guard claimProperlyMade okClaim = true
#guard claimProperlyMade {} = false
#guard claimProperlyMade { okClaim with claimFiledCourtDaysBefore := 4 } = false
#guard claimProperlyMade { okClaim with claimFiledCourtDaysBefore := 6 } = true
#guard claimProperlyMade { okClaim with describesProperty := false } = false
#guard claimProperlyMade { okClaim with specifiesStatute := false } = false
#guard claimProperlyMade { okClaim with hasAffidavitAndPoints := false } = false
#guard mayClaimLater { kind := PropertyKind.describedPersonal } = false
#guard mayClaimLater { kind := PropertyKind.describedPersonal, later482_100Allows := true } = true
#guard mayClaimLater { kind := PropertyKind.describedPersonal, claimMade := true } = false
#guard mayClaimLater { kind := PropertyKind.describedPersonal, claimMade := true, provedExempt := true } = true
#guard mayClaimLater { kind := PropertyKind.other } = true
#guard mayClaimLater { kind := PropertyKind.other, claimMade := true } = false
#guard mayClaimLater { kind := PropertyKind.other, claimMade := true, later482_100Allows := true } = true
#guard mayClaimLater { kind := PropertyKind.other, claimMade := true, claimFiledCourtDaysBefore := 4 } = true
#guard noOppositionResult okClaim = NoOppositionResult.noWritForClaimedProperty
#guard noOppositionResult { okClaim with allApplicationPropertyClaimed := true } = NoOppositionResult.noHearingNoWritTpoExpires
#guard noOppositionResult { okClaim with oppositionFiled := true } = NoOppositionResult.notApplicable
#guard noOppositionResult { okClaim with oppositionFiled := true, oppositionFiledDaysBefore := 1 } = NoOppositionResult.noWritForClaimedProperty
#guard noOppositionResult { okClaim with oppositionFiled := true, oppositionHasAffidavitAndPoints := false, allApplicationPropertyClaimed := true } = NoOppositionResult.noHearingNoWritTpoExpires
#guard noOppositionResult {} = NoOppositionResult.notApplicable
#guard defendantHasBurden { oppositionFiled := true } = true
#guard defendantHasBurden { oppositionFiled := true, oppositionFiledDaysBefore := 1 } = false
#guard defendantHasBurden {} = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- proper claim at 5 court days (P06 P07 P08 P09 P10): not less than five court days; all contents present
#guard (claimProperlyMade {claimMade := true, claimFiledCourtDaysBefore := 5} == true)

-- claim at 4 court days (P10): less than five court days
#guard (claimProperlyMade {claimMade := true, claimFiledCourtDaysBefore := 4} == false)

-- claim at 6 court days (P10): more than five court days
#guard (claimProperlyMade {claimMade := true, claimFiledCourtDaysBefore := 6} == true)

-- no claim made (P01): no claim
#guard (claimProperlyMade {claimMade := false} == false)

-- claim does not describe property (P07): must describe property
#guard (claimProperlyMade {claimMade := true, describesProperty := false} == false)

-- claim lacks statute (P08): must specify statute section
#guard (claimProperlyMade {claimMade := true, specifiesStatute := false} == false)

-- claim lacks affidavit (P09): must be accompanied by affidavit and points
#guard (claimProperlyMade {claimMade := true, hasAffidavitAndPoints := false} == false)

-- described personal, no claim (P02): failure to claim bars later claim
#guard (mayClaimLater {kind := PropertyKind.describedPersonal, claimMade := false, later482_100Allows := false} == false)

-- described personal, no claim, 482.100 allows (P02): except as provided in 482.100
#guard (mayClaimLater {kind := PropertyKind.describedPersonal, claimMade := false, later482_100Allows := true} == true)

-- described personal, claimed not proved (P02): made claim but failed to prove
#guard (mayClaimLater {kind := PropertyKind.describedPersonal, claimMade := true, provedExempt := false, later482_100Allows := false} == false)

-- described personal, proved (P02): not barred when exemption proved
#guard (mayClaimLater {kind := PropertyKind.describedPersonal, claimMade := true, provedExempt := true} == true)

-- other property, no claim (P04): failure to claim does not preclude later claim
#guard (mayClaimLater {kind := PropertyKind.other, claimMade := false, later482_100Allows := false} == true)

-- other property, proper claim not proved (P05): claim made as provided but not proved bars later claim
#guard (mayClaimLater {kind := PropertyKind.other, claimMade := true, provedExempt := false, later482_100Allows := false} == false)

-- other property, proper claim not proved, 482.100 (P05): except as provided in 482.100
#guard (mayClaimLater {kind := PropertyKind.other, claimMade := true, provedExempt := false, later482_100Allows := true} == true)

-- no opposition, some property (P12): no writ as to claimed property
#guard (decide (noOppositionResult {claimMade := true, oppositionFiled := false, allApplicationPropertyClaimed := false} = NoOppositionResult.noWritForClaimedProperty))

-- no opposition, all property (P13): all property claimed and no opposition
#guard (decide (noOppositionResult {claimMade := true, oppositionFiled := false, allApplicationPropertyClaimed := true} = NoOppositionResult.noHearingNoWritTpoExpires))

-- opposition at 2 days (P11): not less than two days: timely
#guard (decide (noOppositionResult {claimMade := true, oppositionFiled := true, oppositionFiledDaysBefore := 2, allApplicationPropertyClaimed := true} = NoOppositionResult.notApplicable))

-- opposition at 1 day, all property (P11 P13): late opposition is not as provided
#guard (decide (noOppositionResult {claimMade := true, oppositionFiled := true, oppositionFiledDaysBefore := 1, allApplicationPropertyClaimed := true} = NoOppositionResult.noHearingNoWritTpoExpires))

-- opposition at 3 days (P11): timely
#guard (decide (noOppositionResult {claimMade := true, oppositionFiled := true, oppositionFiledDaysBefore := 3} = NoOppositionResult.notApplicable))

-- opposition without affidavit (P11 P12): notice must be accompanied by affidavit and points
#guard (decide (noOppositionResult {claimMade := true, oppositionFiled := true, oppositionFiledDaysBefore := 2, oppositionHasAffidavitAndPoints := false} = NoOppositionResult.noWritForClaimedProperty))

-- burden: opposition at 2 days (P14): opposition properly filed
#guard (defendantHasBurden {claimMade := true, oppositionFiled := true, oppositionFiledDaysBefore := 2} == true)

-- burden: opposition at 1 day (P11 P14): not as provided
#guard (defendantHasBurden {claimMade := true, oppositionFiled := true, oppositionFiledDaysBefore := 1} == false)

-- burden: no opposition (P14): no opposition filed
#guard (defendantHasBurden {claimMade := true, oppositionFiled := false} == false)

-- burden: opposition lacks affidavit (P11 P14): not as provided
#guard (defendantHasBurden {claimMade := true, oppositionFiled := true, oppositionFiledDaysBefore := 5, oppositionHasAffidavitAndPoints := false} == false)

-- audit 1 case 0 (whole section): For subdivision (b) property, a later claim is barred only if the claim was 'made as provided in this section' and then not proved. A claim filed 4 court days before the hearing misses the five-court-day requirement in (e), so it was not made as provided. The bar does not apply, and the defendant may claim the exemption later.
#guard (mayClaimLater { kind := PropertyKind.other, claimMade := true, claimFiledCourtDaysBefore := 4 } == true)

end CaliforniaLaw.CCP.S484_070
