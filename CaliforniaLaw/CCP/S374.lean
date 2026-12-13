/-!
# Code of Civil Procedure § 374

Status: **passed**

## The law

Stats. 1998, Ch. 706, Sec. 2 (SB 326, 1997-98 session). In force from 1998-09-22.

**P01** (a) A minor under 12 years of age, accompanied by a duly appointed and acting guardian ad litem, shall be permitted to appear in court without counsel for the limited purpose of requesting or opposing a request for (1) an injunction or temporary restraining order or both to prohibit harassment pursuant to Section 527.6, (2) an injunction or temporary restraining order or both against violence or a credible threat of violence in the workplace pursuant to Section 527.8, (3) a protective order pursuant to Division 10 (commencing with Section
6200) of the Family Code, or (4) a protective order pursuant to Sections 7710 and 7720 of the Family Code.

**P02** (b) In making the determination concerning appointment of a particular guardian ad litem for purposes of this section, the court shall consider whether the minor and the guardian have divergent interests.

**P03** (c) The Judicial Council shall adopt forms by July 1, 1999, to implement this section.

**P04** The forms shall be designed to facilitate the appointment of the guardian ad litem for purposes of this section.
-/

/-!
## Choices made where the text is open

- "duly appointed and acting guardian ad litem" is taken as the given boolean; who decides whether the appointment is due is for a person.
- The section says a minor under 12 "shall be permitted" to appear; it does not say whether minors 12 or older may not appear without counsel under other law. The function returns false for them, meaning "not permitted by this section".
- "divergent interests" (P02): how much weight and what counts as divergent is left to the court.
- Whether (1)-(4) is an exhaustive list: read as exhaustive.
-/

/-!
## Points a checker marked as unclear or missing

- P02 (the court must consider divergent interests when appointing), P03 and P04 (Judicial Council forms by July 1, 1999) are duties with no output in the code. They don't affect whether the minor may appear.
-/

namespace CaliforniaLaw.CCP.S374

/-- The kind of proceeding in which the minor appears (P01). -/
inductive ProceedingKind where
  /-- (1) Injunction/TRO to prohibit harassment under Section 527.6. -/
  | harassment527_6
  /-- (2) Injunction/TRO against workplace violence or credible threat under Section 527.8. -/
  | workplaceViolence527_8
  /-- (3) Protective order under Family Code Division 10 (Section 6200 et seq.). -/
  | familyCodeDiv10
  /-- (4) Protective order under Family Code Sections 7710 and 7720. -/
  | familyCode7710_7720
  /-- Any other proceeding. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about a minor wishing to appear without counsel (P01-P02). -/
structure Case where
  /-- The minor's age in whole years. -/
  ageYears : Nat := 0
  /-- The minor is accompanied by a duly appointed and acting guardian ad litem. -/
  hasActingGuardianAdLitem : Bool := false
  /-- The kind of proceeding. -/
  proceeding : ProceedingKind := ProceedingKind.other
  /-- The appearance is solely for the limited purpose of requesting or opposing a request for the order (not other purposes). -/
  limitedPurposeOnly : Bool := true
  deriving DecidableEq, Repr

/-- Whether the minor is permitted to appear in court without counsel (true = permitted under this section). Does NOT cover whether the court appoints a particular guardian (divergent-interest consideration, P02) or the Judicial Council forms. -/
-- "A minor under 12 years of age, accompanied by a duly appointed and acting guardian ad litem,
-- shall be permitted to appear in court without counsel for the limited purpose of requesting
-- or opposing a request for (1) ... (2) ... (3) ... or (4) ..."
def mayAppearWithoutCounsel (c : Case) : Bool :=
  decide (c.ageYears < 12) && c.hasActingGuardianAdLitem && c.limitedPurposeOnly &&
    (match c.proceeding with
     | ProceedingKind.other => false
     | _ => true)

#guard mayAppearWithoutCounsel { ageYears := 11, hasActingGuardianAdLitem := true, proceeding := ProceedingKind.harassment527_6 } = true
#guard mayAppearWithoutCounsel { ageYears := 12, hasActingGuardianAdLitem := true, proceeding := ProceedingKind.harassment527_6 } = false
#guard mayAppearWithoutCounsel { ageYears := 0, hasActingGuardianAdLitem := true, proceeding := ProceedingKind.workplaceViolence527_8 } = true
#guard mayAppearWithoutCounsel { ageYears := 11, hasActingGuardianAdLitem := false, proceeding := ProceedingKind.familyCodeDiv10 } = false
#guard mayAppearWithoutCounsel { ageYears := 11, hasActingGuardianAdLitem := true, proceeding := ProceedingKind.familyCode7710_7720 } = true
#guard mayAppearWithoutCounsel { ageYears := 11, hasActingGuardianAdLitem := true, proceeding := ProceedingKind.other } = false
#guard mayAppearWithoutCounsel { ageYears := 11, hasActingGuardianAdLitem := true, proceeding := ProceedingKind.familyCodeDiv10, limitedPurposeOnly := false } = false
#guard mayAppearWithoutCounsel { ageYears := 5, hasActingGuardianAdLitem := true, proceeding := ProceedingKind.familyCodeDiv10 } = true
#guard mayAppearWithoutCounsel { ageYears := 17, hasActingGuardianAdLitem := true, proceeding := ProceedingKind.harassment527_6 } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- age 11 harassment with GAL (P01): under 12 with GAL
#guard (mayAppearWithoutCounsel {ageYears := 11, hasActingGuardianAdLitem := true, proceeding := ProceedingKind.harassment527_6} == true)

-- age 12 (P01): not under 12
#guard (mayAppearWithoutCounsel {ageYears := 12, hasActingGuardianAdLitem := true, proceeding := ProceedingKind.harassment527_6} == false)

-- age 13 (P01): not under 12
#guard (mayAppearWithoutCounsel {ageYears := 13, hasActingGuardianAdLitem := true, proceeding := ProceedingKind.harassment527_6} == false)

-- age 10 workplace (P01): listed (2)
#guard (mayAppearWithoutCounsel {ageYears := 10, hasActingGuardianAdLitem := true, proceeding := ProceedingKind.workplaceViolence527_8} == true)

-- family code div 10 (P01): listed (3)
#guard (mayAppearWithoutCounsel {ageYears := 8, hasActingGuardianAdLitem := true, proceeding := ProceedingKind.familyCodeDiv10} == true)

-- family code 7710/7720 (P01): listed (4)
#guard (mayAppearWithoutCounsel {ageYears := 5, hasActingGuardianAdLitem := true, proceeding := ProceedingKind.familyCode7710_7720} == true)

-- other proceeding (P01): not a listed proceeding
#guard (mayAppearWithoutCounsel {ageYears := 11, hasActingGuardianAdLitem := true, proceeding := ProceedingKind.other} == false)

-- no GAL (P01): must be accompanied by GAL
#guard (mayAppearWithoutCounsel {ageYears := 11, hasActingGuardianAdLitem := false, proceeding := ProceedingKind.harassment527_6} == false)

-- not limited purpose (P01): only for limited purpose
#guard (mayAppearWithoutCounsel {ageYears := 11, hasActingGuardianAdLitem := true, proceeding := ProceedingKind.familyCodeDiv10, limitedPurposeOnly := false} == false)

-- age 12 no GAL (P01): both fail
#guard (mayAppearWithoutCounsel {ageYears := 12, hasActingGuardianAdLitem := false, proceeding := ProceedingKind.familyCodeDiv10} == false)

-- age 0 with GAL (P01): under 12
#guard (mayAppearWithoutCounsel {ageYears := 0, hasActingGuardianAdLitem := true, proceeding := ProceedingKind.workplaceViolence527_8} == true)

-- defaults (P01): no GAL, other proceeding
#guard (mayAppearWithoutCounsel {} == false)

end CaliforniaLaw.CCP.S374
