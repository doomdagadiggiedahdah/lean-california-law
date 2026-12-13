/-!
# Civil Code § 1780

Status: **passed**

## The law

Stats. 2009, Ch. 140, Sec. 27 (AB 1164, 2009-10 session). In force from 2010-01-01.

**P01** (a) Any consumer who suffers any damage as a result of the use or employment by any person of a method, act, or practice declared to be unlawful by Section 1770 may bring an action against that person to recover or obtain any of the following:

**P02** (1) Actual damages, but in no case shall the total award of damages in a class action be less
than one thousand dollars ($1,000).

**P03** (2) An order enjoining the methods, acts, or practices.

**P04** (3) Restitution of property.

**P05** (4) Punitive damages.
(5) Any other relief that the court deems proper.

**P06** (b) (1) Any consumer who is a senior citizen or a disabled person, as defined in subdivisions (f) and (g) of Section 1761, as part of an action under subdivision (a), may seek and be awarded, in addition to the remedies specified therein, up to five thousand dollars ($5,000) where the trier of fact does all of the following:

**P07** (A) Finds that the consumer has suffered substantial physical, emotional, or economic
damage resulting from the defendant’s conduct.

**P08** (B) Makes an affirmative finding in regard to one or more of the factors set forth in subdivision (b) of Section 3345.

**P09** (C) Finds that an additional award is appropriate.

**P10** (2) Judgment in a class action by senior citizens or disabled persons under Section 1781 may award each class member that additional award if the trier of fact has made the foregoing findings.

**P11** (c) Whenever it is proven by a preponderance of the evidence that a defendant has engaged in conduct in violation of paragraph (24) of subdivision (a) of Section 1770, in addition to all other remedies otherwise provided in this section, the court shall award treble actual damages to the plaintiff.

**P12** This subdivision shall not apply to attorneys
licensed to practice law in California, who are subject to the California Rules of Professional Conduct and to the mandatory fee arbitration provisions of Article 13 (commencing with Section 6200) of Chapter 4 of Division 3 of the Business and Professions Code, when the fees charged or received are for providing representation in administrative agency appeal proceedings or court proceedings for purposes of procuring, maintaining, or securing public social services on behalf of a person or group of persons.

**P13** (d) An action under subdivision (a) or (b) may be commenced in the county in which the person against whom it is brought resides, has his or her principal place of business, or is doing business, or in the county where the transaction or any substantial portion thereof occurred.

**P14** In any action subject to this section, concurrently with the filing of the complaint, the plaintiff shall file an affidavit
stating facts showing that the action has been commenced in a county described in this section as a proper place for the trial of the action.

**P15** If a plaintiff fails to file the affidavit required by this section, the court shall, upon its own motion or upon motion of any party, dismiss the action without prejudice.

**P16** (e) The court shall award court costs and attorney’s fees to a prevailing plaintiff in litigation filed pursuant to this section.

**P17** Reasonable attorney’s fees may be awarded to a prevailing defendant upon a finding by the court that the plaintiff’s prosecution of the action was not in good faith.
-/

/-!
## Choices made where the text is open

- Does "treble actual damages" in (c) mean three times actual damages in total, or an extra award of three times on top of actual damages (four times in total)? I used three times in total.
- In a class action with trebled damages, is the $1,000 minimum applied to the trebled total? I applied it after trebling.
- Does the senior or disabled add-on require that the consumer was damaged under (a)? I followed the header: it depends only on the four facts.
- The attorney exception is a fact the header supplies; I did not model its conditions beyond that fact.
- If the consumer was not damaged (consumerDamaged false), I return 0 damages.
- A class action with a paragraph (24) violation: whether the $1,000 class floor applies before or after trebling is not settled.
- A class action with zero proven actual damages: whether the $1,000 floor yields an award when no damages are proven is not settled.
-/

/-!
## Points a checker marked as unclear or missing

- P11 awards treble actual damages 'in addition to all other remedies'. The code reads this as 3x actual damages in total, not 3x on top of actual damages. That is a fair reading.
- The P02 class-action floor applies to the 'total award of damages', which could include punitive damages. The code applies it to actual damages, trebled where P11 applies.
- P12 lists several conditions (a California-licensed attorney, fees for public social services representation). They are merged into one flag.
- P13 venue and the affidavit's content are not checked; only whether the affidavit was filed is modelled.
-/

namespace CaliforniaLaw.CIV.S1780

/-- Facts about a consumer action for violation of Section 1770 (P01-P17). -/
structure Case where
  /-- True if plaintiff suffered damage from a practice declared unlawful by Section 1770 (P01). -/
  consumerDamaged : Bool := true
  /-- Plaintiff's proven actual damages in cents (P02). -/
  actualDamagesCents : Nat := 0
  /-- True if the action is a class action (P02). -/
  isClassAction : Bool := false
  /-- True if it is proven by a preponderance that defendant violated paragraph (24) of Section 1770(a) (P11). -/
  violatedPara24 : Bool := false
  /-- True if defendant is a California-licensed attorney under the P12 exception, fees for representation in administrative appeals or court proceedings to obtain public social services (P12). -/
  attorneyException : Bool := false
  /-- True if the consumer is a senior citizen or disabled person as defined in Section 1761(f),(g) (P06). -/
  seniorOrDisabled : Bool := false
  /-- True if the trier of fact found substantial physical, emotional or economic damage from defendant's conduct (P07). -/
  foundSubstantialDamage : Bool := false
  /-- True if the trier of fact made an affirmative finding on a factor in Section 3345(b) (P08). -/
  foundSection3345Factor : Bool := false
  /-- True if the trier of fact found an additional award appropriate (P09). -/
  foundAdditionalAppropriate : Bool := false
  /-- True if plaintiff prevailed (P16). -/
  plaintiffPrevailed : Bool := false
  /-- True if defendant prevailed and the court found plaintiff's prosecution was not in good faith (P17). -/
  plaintiffBadFaith : Bool := false
  /-- True if the plaintiff filed the venue affidavit with the complaint (P14). -/
  venueAffidavitFiled : Bool := true
  deriving DecidableEq, Repr

/-- Outcome on court costs and attorney's fees. -/
inductive FeeOutcome where
  /-- Court must award costs and fees to the plaintiff (P16). -/
  | plaintiffMustBeAwarded
  /-- Court may award reasonable fees to the defendant (P17). -/
  | defendantMayBeAwarded
  /-- No award under this section. -/
  | none
  deriving DecidableEq, Repr

/-- Actual-damages component in cents that the plaintiff recovers under (a)(1) and (c): actual damages, tripled if (c) applies and the attorney exception does not; in a class action at least 100000 cents. Does NOT include punitive damages, other relief, or the senior add-on. -/
-- (a)(1) "Actual damages, but in no case shall the total award of damages in a class action be
-- less than one thousand dollars ($1,000)."
-- (c) "the court shall award treble actual damages to the plaintiff. This subdivision shall not
-- apply to attorneys licensed to practice law in California ..."
-- Reading: treble = three times actual damages in total; the class minimum applies after that.
def damagesCents (c : Case) : Nat :=
  if !c.consumerDamaged then 0
  else
    let mult := if c.violatedPara24 && !c.attorneyException then 3 else 1
    let base := c.actualDamagesCents * mult
    if c.isClassAction then Nat.max base 100000 else base

/-- Maximum additional award in cents under (b) for a senior or disabled consumer: 500000 if all three findings were made, else 0. -/
-- (b)(1) "may seek and be awarded ... up to five thousand dollars ($5,000) where the trier of
-- fact does all of the following: (A) Finds ... substantial ... damage ... (B) Makes an
-- affirmative finding in regard to one or more of the factors set forth in subdivision (b) of
-- Section 3345. (C) Finds that an additional award is appropriate."
-- (b)(2) the same additional award may be made to each class member.
def maxAdditionalAwardCents (c : Case) : Nat :=
  if c.seniorOrDisabled && c.foundSubstantialDamage && c.foundSection3345Factor &&
      c.foundAdditionalAppropriate then 500000 else 0

/-- Outcome on costs and fees (P16-P17). Plaintiff-prevailing takes priority. -/
-- (e) "The court shall award court costs and attorney's fees to a prevailing plaintiff ...
-- Reasonable attorney's fees may be awarded to a prevailing defendant upon a finding by the
-- court that the plaintiff's prosecution of the action was not in good faith."
def feeOutcome (c : Case) : FeeOutcome :=
  if c.plaintiffPrevailed then FeeOutcome.plaintiffMustBeAwarded
  else if c.plaintiffBadFaith then FeeOutcome.defendantMayBeAwarded
  else FeeOutcome.none

/-- Whether the court must dismiss the action without prejudice for failure to file the venue affidavit (P15). -/
-- (d) "If a plaintiff fails to file the affidavit required by this section, the court shall,
-- upon its own motion or upon motion of any party, dismiss the action without prejudice."
def mustDismissForNoAffidavit (c : Case) : Bool := !c.venueAffidavitFiled

#guard damagesCents { actualDamagesCents := 5000 } = 5000
#guard damagesCents { actualDamagesCents := 5000, isClassAction := true } = 100000
#guard damagesCents { actualDamagesCents := 100000, isClassAction := true } = 100000
#guard damagesCents { actualDamagesCents := 100001, isClassAction := true } = 100001
#guard damagesCents { actualDamagesCents := 99999, isClassAction := true } = 100000
#guard damagesCents { actualDamagesCents := 5000, violatedPara24 := true } = 15000
#guard damagesCents { actualDamagesCents := 5000, violatedPara24 := true, attorneyException := true } = 5000
#guard damagesCents { actualDamagesCents := 40000, violatedPara24 := true, isClassAction := true } = 120000
#guard damagesCents { actualDamagesCents := 5000, consumerDamaged := false } = 0
#guard maxAdditionalAwardCents { seniorOrDisabled := true, foundSubstantialDamage := true, foundSection3345Factor := true, foundAdditionalAppropriate := true } = 500000
#guard maxAdditionalAwardCents { seniorOrDisabled := true, foundSubstantialDamage := true, foundSection3345Factor := true } = 0
#guard maxAdditionalAwardCents { foundSubstantialDamage := true, foundSection3345Factor := true, foundAdditionalAppropriate := true } = 0
#guard maxAdditionalAwardCents { seniorOrDisabled := true, foundSection3345Factor := true, foundAdditionalAppropriate := true } = 0
#guard feeOutcome { plaintiffPrevailed := true } = FeeOutcome.plaintiffMustBeAwarded
#guard feeOutcome { plaintiffPrevailed := true, plaintiffBadFaith := true } = FeeOutcome.plaintiffMustBeAwarded
#guard feeOutcome { plaintiffBadFaith := true } = FeeOutcome.defendantMayBeAwarded
#guard feeOutcome {} = FeeOutcome.none
#guard mustDismissForNoAffidavit { venueAffidavitFiled := false } = true
#guard mustDismissForNoAffidavit {} = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- plain actual damages (P01 P02): actual damages
#guard (damagesCents {actualDamagesCents := 12345} == 12345)

-- individual small damages no floor (P02): the $1,000 floor applies only in class actions
#guard (damagesCents {actualDamagesCents := 500} == 500)

-- paragraph 24 treble (P11): treble actual damages
#guard (damagesCents {actualDamagesCents := 10000, violatedPara24 := true} == 30000)

-- paragraph 24 attorney exception (P11 P12): (c) does not apply to excepted attorneys
#guard (damagesCents {actualDamagesCents := 10000, violatedPara24 := true, attorneyException := true} == 10000)

-- class action below floor (P02): class total at least $1,000
#guard (damagesCents {isClassAction := true, actualDamagesCents := 99999} == 100000)

-- class action at floor (P02): exactly $1,000
#guard (damagesCents {isClassAction := true, actualDamagesCents := 100000} == 100000)

-- class action above floor (P02): above floor, actual amount
#guard (damagesCents {isClassAction := true, actualDamagesCents := 100001} == 100001)

-- senior with all three findings (P06 P07 P08 P09): up to $5,000
#guard (maxAdditionalAwardCents {seniorOrDisabled := true, foundSubstantialDamage := true, foundSection3345Factor := true, foundAdditionalAppropriate := true} == 500000)

-- senior missing 3345 finding (P06 P08): all three findings required
#guard (maxAdditionalAwardCents {seniorOrDisabled := true, foundSubstantialDamage := true, foundAdditionalAppropriate := true} == 0)

-- senior missing appropriateness finding (P06 P09): all three findings required
#guard (maxAdditionalAwardCents {seniorOrDisabled := true, foundSubstantialDamage := true, foundSection3345Factor := true} == 0)

-- senior missing substantial damage finding (P06 P07): all three findings required
#guard (maxAdditionalAwardCents {seniorOrDisabled := true, foundSection3345Factor := true, foundAdditionalAppropriate := true} == 0)

-- not senior or disabled (P06): only senior or disabled consumers
#guard (maxAdditionalAwardCents {foundSubstantialDamage := true, foundSection3345Factor := true, foundAdditionalAppropriate := true} == 0)

-- plaintiff prevails (P16): court shall award costs and fees
#guard (feeOutcome {plaintiffPrevailed := true} == FeeOutcome.plaintiffMustBeAwarded)

-- defendant prevails, bad faith (P17): may award reasonable fees
#guard (feeOutcome {plaintiffBadFaith := true} == FeeOutcome.defendantMayBeAwarded)

-- neither (P16 P17): no fee rule triggered
#guard (feeOutcome {} == FeeOutcome.none)

-- no affidavit (P14 P15): court shall dismiss without prejudice
#guard (mustDismissForNoAffidavit {venueAffidavitFiled := false} == true)

-- affidavit filed (P14 P15): affidavit filed
#guard (mustDismissForNoAffidavit {} == false)

end CaliforniaLaw.CIV.S1780
