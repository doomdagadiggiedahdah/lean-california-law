/-!
# Code of Civil Procedure § 352.1

Status: **passed**

## The law

Stats. 1994, Ch. 1083, Sec. 5 (SB 1445, 1993-94 session). In force from 1995-01-01.

**P01** (a) If a person entitled to bring an action, mentioned in Chapter 3 (commencing with Section 335), is, at the time the cause of action accrued, imprisoned on a criminal charge, or in execution under the sentence of a criminal court for a term less than for life, the time of that disability is not a part of the time limited for the commencement of the action, not to exceed two years.

**P02** (b) This section does not apply to an action against a public entity or public employee upon a
cause of action for which a claim is required to be presented in accordance with Chapter 1 (commencing with Section 900) or Chapter 2 (commencing with Section 910) of Part 3, or Chapter 3 (commencing with Section 950) of Part 4, of Division 3.6 of Title 1 of the Government Code.

**P03** This subdivision shall not apply to any claim presented to a public entity prior to January 1, 1971.

**P04** (c) This section does not apply to an action, other than an action to recover damages or that portion of an action that is for the recovery of damages, relating to the conditions of confinement, including an action brought by that person pursuant to Section 1983 of Title 42 of the United States Code.
-/

/-!
## Choices made where the text is open

- Does "for a term less than for life" limit only the sentence limb, or also "imprisoned on a criminal charge"? I read it as the sentence limb only.
- "Not to exceed two years": modelled as 730 days in total (a cap on the excluded time, not per period); leap days are not considered.
- P03 ("This subdivision ... prior to January 1, 1971") sits as a separate piece after (b); I read it as an exception to (b), so pre-1971 claims are not carved out by (b).
- For (c), a mixed action: I assume the caller sets seeksDamages for the portion being considered; whether a mixed action is split is for a court.
- Whether "for a term less than for life" also limits "imprisoned on a criminal charge" (e.g., imprisonedOnCharge true with sentenceIsLife true).
- Whether "two years" is exactly 730 days when a leap day falls in the period (header fixes 730; not tested beyond that).
-/

/-!
## Points a checker marked as unclear or missing

- P01 'for a term less than for life' could be read to qualify both the 'imprisoned on a criminal charge' and the 'in execution under the sentence' limbs; the code attaches it only to the sentence limb, which is a fair grammatical reading.
- P01 'not to exceed two years' is modeled as 730 days; a two-year disability period spanning a February 29 is 731 days, so a full two years would be excluded by the words but capped one day short by the code. Facts give only a day count, not dates, so this cannot be expressed.
-/

namespace CaliforniaLaw.CCP.S352_1

/-- Facts about a plaintiff's imprisonment when the cause of action accrued. -/
structure Case where
  /-- P01: the action is one mentioned in Chapter 3 (commencing with Section 335). -/
  actionInChapter3 : Bool := true
  /-- P01: at accrual, the person was imprisoned on a criminal charge. -/
  imprisonedOnCharge : Bool := false
  /-- P01: at accrual, the person was in execution under a criminal court sentence. -/
  imprisonedUnderSentence : Bool := false
  /-- P01: that sentence is for life (the section covers only terms less than life). -/
  sentenceIsLife : Bool := false
  /-- Days from accrual until the imprisonment ended. -/
  imprisonmentDays : Nat := 0
  /-- P02: the action is against a public entity or public employee on a cause of action requiring presentation of a Government Code claim. -/
  publicEntityClaimRequired : Bool := false
  /-- P03: the claim was presented to the public entity before 1971-01-01. -/
  claimPresentedBefore1971 : Bool := false
  /-- P04: the action (or portion) relates to conditions of confinement, including 42 U.S.C. 1983 actions. -/
  relatesToConditionsOfConfinement : Bool := false
  /-- P04: the action (or the portion considered) seeks recovery of damages. -/
  seeksDamages : Bool := true
  deriving DecidableEq, Repr

/- (a) "is, at the time the cause of action accrued, imprisoned on a criminal charge, or in execution
   under the sentence of a criminal court for a term less than for life, the time of that disability
   is not a part of the time limited ..., not to exceed two years."
   Reading: "for a term less than for life" attaches only to the sentence limb, not the charge limb.
   (b) "does not apply to an action against a public entity or public employee [requiring a claim]";
   (P03) "This subdivision shall not apply to any claim presented ... prior to January 1, 1971":
   so the public-entity carve-out does not operate for pre-1971 claims.
   (c) "does not apply to an action, other than an action to recover damages ..., relating to the
   conditions of confinement": non-damages conditions-of-confinement actions are excluded. -/
/-- Number of days of imprisonment NOT counted toward the time limit (P01-P04), at most two years (count two years as 730 days); 0 if the section does not apply. Does NOT compute the filing deadline. -/
def excludedDays (c : Case) : Nat :=
  let imprisoned := c.imprisonedOnCharge || (c.imprisonedUnderSentence && !c.sentenceIsLife)
  let publicCarveOut := c.publicEntityClaimRequired && !c.claimPresentedBefore1971
  let confinementCarveOut := c.relatesToConditionsOfConfinement && !c.seeksDamages
  if c.actionInChapter3 && imprisoned && !publicCarveOut && !confinementCarveOut then
    Nat.min c.imprisonmentDays 730
  else 0

#guard excludedDays ({} : Case) == 0
#guard excludedDays ({ imprisonedOnCharge := true, imprisonmentDays := 100 } : Case) == 100
#guard excludedDays ({ imprisonedOnCharge := true, imprisonmentDays := 730 } : Case) == 730
#guard excludedDays ({ imprisonedOnCharge := true, imprisonmentDays := 731 } : Case) == 730
#guard excludedDays ({ imprisonedOnCharge := true, imprisonmentDays := 729 } : Case) == 729
#guard excludedDays ({ imprisonedUnderSentence := true, imprisonmentDays := 50 } : Case) == 50
#guard excludedDays ({ imprisonedUnderSentence := true, sentenceIsLife := true, imprisonmentDays := 50 } : Case) == 0
#guard excludedDays ({ imprisonedOnCharge := true, imprisonmentDays := 50, publicEntityClaimRequired := true } : Case) == 0
#guard excludedDays ({ imprisonedOnCharge := true, imprisonmentDays := 50, publicEntityClaimRequired := true, claimPresentedBefore1971 := true } : Case) == 50
#guard excludedDays ({ imprisonedOnCharge := true, imprisonmentDays := 50, relatesToConditionsOfConfinement := true, seeksDamages := false } : Case) == 0
#guard excludedDays ({ imprisonedOnCharge := true, imprisonmentDays := 50, relatesToConditionsOfConfinement := true, seeksDamages := true } : Case) == 50
#guard excludedDays ({ imprisonedOnCharge := true, imprisonmentDays := 50, actionInChapter3 := false } : Case) == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- not imprisoned (P01): no imprisonment at accrual, no tolling
#guard (excludedDays {} == 0)

-- on charge 100 days (P01): time of disability not counted
#guard (excludedDays {imprisonedOnCharge := true, imprisonmentDays := 100} == 100)

-- under sentence less than life 100 days (P01): sentence for term less than life tolls
#guard (excludedDays {imprisonedUnderSentence := true, imprisonmentDays := 100} == 100)

-- life sentence (P01): only terms less than life
#guard (excludedDays {imprisonedUnderSentence := true, sentenceIsLife := true, imprisonmentDays := 100} == 0)

-- exactly two years (P01): not to exceed two years (730 days)
#guard (excludedDays {imprisonedOnCharge := true, imprisonmentDays := 730} == 730)

-- one day under two years (P01): under cap
#guard (excludedDays {imprisonedOnCharge := true, imprisonmentDays := 729} == 729)

-- one day over two years (P01): capped at two years
#guard (excludedDays {imprisonedOnCharge := true, imprisonmentDays := 731} == 730)

-- long sentence capped (P01): capped at two years
#guard (excludedDays {imprisonedUnderSentence := true, imprisonmentDays := 2000} == 730)

-- not a Chapter 3 action (P01): only actions mentioned in Chapter 3
#guard (excludedDays {actionInChapter3 := false, imprisonedOnCharge := true, imprisonmentDays := 100} == 0)

-- public entity claim required (P02): section does not apply to Government Code claim actions
#guard (excludedDays {publicEntityClaimRequired := true, imprisonedOnCharge := true, imprisonmentDays := 100} == 0)

-- public claim presented before 1971 (P02 P03): subdivision (b) does not apply to pre-1971 claims
#guard (excludedDays {publicEntityClaimRequired := true, claimPresentedBefore1971 := true, imprisonedOnCharge := true, imprisonmentDays := 100} == 100)

-- public claim before 1971 over cap (P01 P02 P03): exception lifted, cap still applies
#guard (excludedDays {publicEntityClaimRequired := true, claimPresentedBefore1971 := true, imprisonedOnCharge := true, imprisonmentDays := 731} == 730)

-- conditions of confinement, not damages (P04): non-damages confinement actions excluded
#guard (excludedDays {relatesToConditionsOfConfinement := true, seeksDamages := false, imprisonedOnCharge := true, imprisonmentDays := 100} == 0)

-- conditions of confinement, damages (P04): damages actions are carved back in
#guard (excludedDays {relatesToConditionsOfConfinement := true, seeksDamages := true, imprisonedOnCharge := true, imprisonmentDays := 100} == 100)

-- confinement damages over cap (P01 P04): applies, capped
#guard (excludedDays {relatesToConditionsOfConfinement := true, seeksDamages := true, imprisonedUnderSentence := true, imprisonmentDays := 1000} == 730)

-- pre-1971 claim but confinement non-damages (P03 P04): subdivision (c) still excludes
#guard (excludedDays {publicEntityClaimRequired := true, claimPresentedBefore1971 := true, relatesToConditionsOfConfinement := true, seeksDamages := false, imprisonedOnCharge := true, imprisonmentDays := 100} == 0)

-- imprisoned zero days (P01): no disability time
#guard (excludedDays {imprisonedOnCharge := true, imprisonmentDays := 0} == 0)

end CaliforniaLaw.CCP.S352_1
