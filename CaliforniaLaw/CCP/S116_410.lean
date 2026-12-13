/-!
# Code of Civil Procedure § 116.410

Status: **passed**

## The law

Stats. 2004, Ch. 171, Sec. 1 (AB 3078, 2003-04 session). In force from 2005-01-01.

**P01** (a) Any person who is at least 18 years of age, or legally emancipated, and mentally competent may be a party to a small claims action.

**P02** (b) A minor or incompetent person may appear by a guardian ad litem appointed by a judge of the court in which the action is filed.
-/

/-!
## Choices made where the text is open

- In P01, does "mentally competent" apply to all three (18 or older, or emancipated) alternatives? I assumed yes: (18+ or emancipated) and competent.
- Is a legally emancipated person under 18 still a "minor" who may appear by a guardian ad litem in P02? I assumed yes (minor means under 18).
- The text does not say whether the person must be a party only if a guardian is appointed; I required an appointment for mayAppearByGuardian.
- Whether a minor or incompetent person "may appear by a guardian ad litem" when no guardian has yet been appointed (the permission could be read as available pending appointment).
- Whether a legally emancipated person under 18 still counts as a "minor" for P02.
- Whether "minor" means under 18 (the section only says "at least 18 years of age" in P01 and does not define minor).
-/

/-!
## Points a checker marked as unclear or missing

- mayAppearByGuardian counts an emancipated person under 18 as a 'minor'. The section does not define minor, so this is a fair reading.
- ageYears holds whole years only. That is enough for the 'at least 18' test.
-/

namespace CaliforniaLaw.CCP.S116_410

/-- A person who may be a party to a small claims action (CCP 116.410). -/
structure Case where
  /-- Age in whole years (P01). -/
  ageYears : Nat := 18
  /-- The person is legally emancipated (P01). -/
  legallyEmancipated : Bool := false
  /-- The person is mentally competent (P01). -/
  mentallyCompetent : Bool := true
  /-- A judge of the court where the action is filed has appointed a guardian ad litem for the person (P02). -/
  guardianAdLitemAppointed : Bool := false
  deriving DecidableEq, Repr

/-- True if the person may be a party to a small claims action in their own right (P01). Does not cover appearance through a guardian. -/
/- "Any person who is at least 18 years of age, or legally emancipated, and mentally competent may be a party"
   READING: (at least 18 or emancipated) AND competent. -/
def canBeParty (c : Case) : Bool :=
  (decide (18 ≤ c.ageYears) || c.legallyEmancipated) && c.mentallyCompetent

/-- True if the person, being a minor or incompetent, may appear by a guardian ad litem (P02). Does not cover whether they can be a party in their own right. -/
/- "A minor or incompetent person may appear by a guardian ad litem appointed by a judge of the court in which the action is filed."
   READING: minor = under 18 (even if emancipated); incompetent = not mentally competent. -/
def mayAppearByGuardian (c : Case) : Bool :=
  (decide (c.ageYears < 18) || !c.mentallyCompetent) && c.guardianAdLitemAppointed

-- Tests
#guard canBeParty { ageYears := 18 } == true
#guard canBeParty { ageYears := 17 } == false
#guard canBeParty { ageYears := 17, legallyEmancipated := true } == true
#guard canBeParty { ageYears := 18, mentallyCompetent := false } == false
#guard canBeParty { ageYears := 17, legallyEmancipated := true, mentallyCompetent := false } == false
#guard mayAppearByGuardian { ageYears := 17, guardianAdLitemAppointed := true } == true
#guard mayAppearByGuardian { ageYears := 17 } == false
#guard mayAppearByGuardian { ageYears := 18, guardianAdLitemAppointed := true } == false
#guard mayAppearByGuardian { ageYears := 30, mentallyCompetent := false, guardianAdLitemAppointed := true } == true
#guard mayAppearByGuardian { ageYears := 30, mentallyCompetent := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- exactly 18, competent (P01): at least 18 and mentally competent
#guard (canBeParty {ageYears := 18} == true)

-- 17, not emancipated (P01): under 18 and not emancipated
#guard (canBeParty {ageYears := 17} == false)

-- 19, competent (P01): over 18
#guard (canBeParty {ageYears := 19} == true)

-- 17 emancipated (P01): legally emancipated and competent
#guard (canBeParty {ageYears := 17, legallyEmancipated := true} == true)

-- 18 incompetent (P01): must be mentally competent
#guard (canBeParty {ageYears := 18, mentallyCompetent := false} == false)

-- emancipated but incompetent (P01): competence required in addition to age/emancipation
#guard (canBeParty {ageYears := 16, legallyEmancipated := true, mentallyCompetent := false} == false)

-- 40 incompetent (P01): not mentally competent
#guard (canBeParty {ageYears := 40, mentallyCompetent := false} == false)

-- minor with guardian not a party in own right (P01 P02): guardian does not make the minor a party in their own right
#guard (canBeParty {ageYears := 15, guardianAdLitemAppointed := true} == false)

-- minor with guardian appointed (P02): a minor may appear by a guardian ad litem appointed by the judge
#guard (mayAppearByGuardian {ageYears := 15, guardianAdLitemAppointed := true} == true)

-- 17 with guardian (P02): 17 is a minor
#guard (mayAppearByGuardian {ageYears := 17, guardianAdLitemAppointed := true} == true)

-- incompetent adult with guardian (P02): incompetent person may appear by guardian ad litem
#guard (mayAppearByGuardian {ageYears := 40, mentallyCompetent := false, guardianAdLitemAppointed := true} == true)

-- competent 18 with guardian (P02): neither a minor nor incompetent
#guard (mayAppearByGuardian {ageYears := 18, guardianAdLitemAppointed := true} == false)

-- competent 30 with guardian (P02): neither a minor nor incompetent
#guard (mayAppearByGuardian {ageYears := 30, guardianAdLitemAppointed := true} == false)

end CaliforniaLaw.CCP.S116_410
