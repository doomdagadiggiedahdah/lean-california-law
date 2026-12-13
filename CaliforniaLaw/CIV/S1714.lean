/-!
# Civil Code § 1714

Status: **passed with doubts**

## The law

Stats. 2011, Ch. 410, Sec. 1 (AB 1407, 2011-12 session). In force from 2012-01-01.

**P01** (a) Everyone is responsible, not only for the result of his or her willful acts, but also for an injury occasioned to another by his or her want of ordinary care or skill in the management of his or her property or person, except so far as the latter has, willfully or by want of ordinary care, brought the injury upon himself or herself.

**P02** The design, distribution, or marketing of firearms and ammunition is
not exempt from the duty to use ordinary care and skill that is required by this section.

**P03** The extent of liability in these cases is defined by the Title on Compensatory Relief.

**P04** (b) It is the intent of the Legislature to abrogate the holdings in cases such as Vesely v.

**P05** Sager (1971) 5 Cal.3d 153, Bernhard v.

**P06** Harrah’s Club (1976) 16 Cal.3d 313, and Coulter v.

**P07** Superior Court (1978) 21 Cal.3d 144 and to reinstate the prior judicial interpretation of this section as it relates to proximate cause for injuries incurred as a result of furnishing alcoholic beverages to an intoxicated person, namely that the furnishing of alcoholic beverages is not the proximate cause of injuries resulting from intoxication, but rather the consumption of alcoholic beverages is the proximate cause of injuries inflicted upon another by an intoxicated person.

**P08** (c) Except as provided in subdivision (d), no social
host who furnishes alcoholic beverages to any person may be held legally accountable for damages suffered by that person, or for injury to the person or property of, or death of, any third person, resulting from the consumption of those beverages.

**P09** (d) (1) Nothing in subdivision (c) shall preclude a claim against a parent, guardian, or another adult who knowingly furnishes alcoholic beverages at his or her residence to a person whom he or she knows, or should have known, to be under 21 years of age, in which case, notwithstanding subdivision (b), the furnishing of the alcoholic beverage may be found to be the proximate cause of resulting injuries or death.

**P10** (2) A claim under this subdivision may be brought by, or on behalf of, the person under 21 years of age or by a person who was harmed by the person under 21 years of age.
-/

/-!
## Doubts

- The exception applies only 'so far as' the injured person brought the injury on themself, which limits liability to that extent and is not a complete bar. injuredBroughtOnSelf is a Bool and the function treats it as an outright bar. Any fault at all by the plaintiff therefore wipes out liability. For example: A pedestrian who was partly careless is hit by a negligent driver. Under the section the driver is still responsible except to the extent of the pedestrian's own fault, but the facts force canBeHeldLiable = false.
- Subdivision (b) states as a rule of law that furnishing alcohol is not the proximate cause of injuries from intoxication; consumption is. Outside the (d) exception this defeats liability for anyone who furnishes alcohol, not only social hosts. The facts only apply the social-host immunity of (c). The doc comment's exclusion of 'proof of causation' does not cover this legal rule, and readers would fill wantOfOrdinaryCare ('causing injury') differently for furnishers. For example: A commercial bar serves an obviously intoxicated adult, who then injures a third party. Setting claimBasedOnFurnishingAlcohol = true, defendantIsSocialHost = false and wantOfOrdinaryCare = true gives canBeHeldLiable = true, but under (b) the furnishing is not the proximate cause.
-/

/-!
## Choices made where the text is open

- (d)(1) says the furnishing "may be found" to be proximate cause. I treat a qualifying (d) case as just opening the ordinary (a) analysis, not as automatic liability. Is that right?
- Does (d) require the defendant to be a social host? I assumed not (parent, guardian or adult is enough), as the text does not say so.
- Does "knowingly furnishes" in (d)(1) cover knowing the recipient's age, or only knowing that alcohol was furnished? I use the separate header flags for both.
- If the claim is based on furnishing alcohol by a non-social-host (e.g. a commercial seller), I follow the header and the P07 text and find no liability unless (d) applies. Please confirm.
- Willful acts by the defendant are also reduced by the injured person's own fault, since the "except so far as" clause is attached to the whole sentence.
- Only the injury year is compared with 2012; the header says the version is in force from 2012-01-01, so month and day are not needed.
- Header: a flag for a minor's or guardian's capacity, or for the "management of property or person" element, is not provided; the ordinary-care flag is treated as covering it.
- Willful act plus the injured person's own fault: "except so far as the latter has..." may limit only the want-of-care branch or both branches.
- A (d) claim that meets every requirement: "may be found to be the proximate cause" does not say whether the result is plain liability, liability reduced by the injured person's own fault, or whether want of ordinary care must also be shown.
- Defendant knew or should have known the recipient was under 21 but the recipient was in fact 21 or older: the words "a person whom he or she knows, or should have known, to be under 21" do not clearly say the person must actually be under 21.
- An alcohol-furnishing claim based on a willful act by the furnisher: unclear whether P07/P08 also bar it.
-/

/-!
## Points a checker marked as unclear or missing

- In P01 the clause 'except so far as the latter has ... brought the injury upon himself' follows the want-of-ordinary-care clause ('injury occasioned to another'). It can be read as reducing only negligence liability, not liability for willful acts. The code applies the own-fault reduction to willful acts too (willfulAct with injuredBroughtOnSelf gives liableExceptToExtentOfOwnFault). Both readings are fair.
- The code applies the alcohol bar to every claim based on furnishing alcohol, including claims against non-social-hosts. P08's immunity covers only social hosts, but the P07 proximate-cause rule covers all furnishers, so the result matches the words.
- defendantIsAdult bundles 'parent, guardian, or another adult' into one flag. Whether a minor parent or guardian qualifies depends on how the user fills it in.
- P03 (extent of liability under the Title on Compensatory Relief) and the size of the own-fault reduction are not modeled. The output is only a liability category.
-/

namespace CaliforniaLaw.CIV.S1714

/-- A calendar date (year, month 1-12, day 1-31). -/
structure Date where
  /-- Year, e.g. 2011. -/
  year : Nat := 0
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month 1-31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Who is bringing the claim (P10, subdivision (d)(2)). -/
inductive ClaimantKind where
  /-- The person under 21 who was furnished alcohol, or someone suing on that person's behalf. -/
  | underage21PersonOrOnTheirBehalf
  /-- A person who was harmed by the person under 21. -/
  | personHarmedByUnder21
  /-- Anyone else. -/
  | other
  deriving DecidableEq, Repr

/-- Result of the liability question. -/
inductive Liability where
  /-- The injury happened before this version took effect (2012-01-01); this version does not apply. -/
  | notCovered
  /-- No liability under this section. -/
  | notLiable
  /-- Responsible under (a) with no reduction for the injured person's own fault. -/
  | liable
  /-- Responsible under (a) except to the extent the injured person brought the injury on themself. -/
  | liableExceptToExtentOfOwnFault
  deriving DecidableEq, Repr

/-- One injury claim (everything is about one defendant and one injured person). -/
structure Case where
  /-- Date the injury occurred. This version is in force from 2012-01-01 (header). -/
  injuryDate : Date := {}
  /-- P01: the defendant willfully caused the injury. -/
  willfulAct : Bool := false
  /-- P01: the injury was occasioned by the defendant's want of ordinary care or skill in managing their property or person (ordinary-care question treated as one yes/no). Firearm/ammunition design, distribution or marketing is not exempt from this duty (P02). -/
  wantOfOrdinaryCare : Bool := false
  /-- P01: the injured person, willfully or by want of ordinary care, brought the injury on themself at least in part. -/
  injuredBroughtOnSelf : Bool := false
  /-- P04-P08: the claim is that furnishing alcoholic beverages caused injury or death (to the drinker or a third person) resulting from consumption of them. -/
  claimBasedOnFurnishingAlcohol : Bool := false
  /-- P08: the defendant who furnished the alcohol is a social host (not a commercial seller/furnisher). -/
  defendantIsSocialHost : Bool := false
  /-- P09: the defendant is a parent, guardian, or another adult. -/
  defendantIsAdult : Bool := false
  /-- P09: the alcohol was furnished at the defendant's residence. -/
  furnishedAtDefendantResidence : Bool := false
  /-- P09: the defendant furnished the alcohol knowingly. -/
  furnishedKnowingly : Bool := false
  /-- P09: the recipient was in fact under 21 years of age. -/
  recipientUnder21 : Bool := false
  /-- P09: the defendant knew, or should have known, the recipient was under 21 (one yes/no; left to the fact-finder). -/
  knewOrShouldHaveKnownUnder21 : Bool := false
  /-- P10: who is bringing the claim. Only matters for the under-21 claim in (d). -/
  claimant : ClaimantKind := ClaimantKind.other
  deriving DecidableEq, Repr

/-- True if the date is before 2012-01-01. -/
def beforeEffective (d : Date) : Bool := decide (d.year < 2012)

/-- P10: claimant is one of the two kinds allowed by (d)(2). -/
def claimantAllowed (k : ClaimantKind) : Bool :=
  match k with
  | ClaimantKind.underage21PersonOrOnTheirBehalf => true
  | ClaimantKind.personHarmedByUnder21 => true
  | ClaimantKind.other => false

/-- P09/P10: the (d) exception to the alcohol rule applies.
"Nothing in subdivision (c) shall preclude a claim against a parent, guardian, or another adult who knowingly furnishes alcoholic beverages at his or her residence to a person whom he or she knows, or should have known, to be under 21 years of age"
"A claim under this subdivision may be brought by, or on behalf of, the person under 21 years of age or by a person who was harmed by the person under 21 years of age."
Reading: "knows or should have known" is the single flag; recipient must in fact be under 21. -/
def underage21Exception (c : Case) : Bool :=
  c.defendantIsAdult && c.furnishedAtDefendantResidence && c.furnishedKnowingly
    && c.recipientUnder21 && c.knewOrShouldHaveKnownUnder21 && claimantAllowed c.claimant

/-- Whether and how far the defendant can be held liable under this section. Does NOT cover the amount of damages (P03, left to the Title on Compensatory Relief), or proof of ordinary causation facts beyond the fields. If the claim is based on furnishing alcohol, liability exists only through the (d) under-21 claim (furnisher is not the proximate cause otherwise, P07; social hosts are immune, P08). -/
-- P01: "Everyone is responsible, not only for the result of his or her willful acts, but also for an injury occasioned to another by his or her want of ordinary care or skill ..., except so far as the latter has, willfully or by want of ordinary care, brought the injury upon himself or herself."
-- P02: firearm/ammunition design, distribution or marketing "is not exempt from the duty" -> no special case needed.
-- P07/P08: furnishing alcohol is not the proximate cause; social host not accountable, "Except as provided in subdivision (d)".
-- P09: under (d) the furnishing "may be found to be the proximate cause" -> then ordinary (a) analysis applies.
def liabilityStatus (c : Case) : Liability :=
  if beforeEffective c.injuryDate then Liability.notCovered
  else if c.claimBasedOnFurnishingAlcohol && !underage21Exception c then Liability.notLiable
  else if c.willfulAct || c.wantOfOrdinaryCare then
    (if c.injuredBroughtOnSelf then Liability.liableExceptToExtentOfOwnFault else Liability.liable)
  else Liability.notLiable

#guard liabilityStatus { injuryDate := { year := 2011, month := 12, day := 31 }, willfulAct := true } = Liability.notCovered
#guard liabilityStatus { injuryDate := { year := 2012, month := 1, day := 1 }, willfulAct := true } = Liability.liable
#guard liabilityStatus { injuryDate := { year := 2012 }, wantOfOrdinaryCare := true } = Liability.liable
#guard liabilityStatus { injuryDate := { year := 2012 }, wantOfOrdinaryCare := true, injuredBroughtOnSelf := true } = Liability.liableExceptToExtentOfOwnFault
#guard liabilityStatus { injuryDate := { year := 2012 } } = Liability.notLiable
#guard liabilityStatus { injuryDate := { year := 2012 }, wantOfOrdinaryCare := true, claimBasedOnFurnishingAlcohol := true, defendantIsSocialHost := true } = Liability.notLiable
#guard liabilityStatus { injuryDate := { year := 2012 }, wantOfOrdinaryCare := true, claimBasedOnFurnishingAlcohol := true, defendantIsAdult := true, furnishedAtDefendantResidence := true, furnishedKnowingly := true, recipientUnder21 := true, knewOrShouldHaveKnownUnder21 := true, claimant := ClaimantKind.personHarmedByUnder21 } = Liability.liable
#guard liabilityStatus { injuryDate := { year := 2012 }, wantOfOrdinaryCare := true, claimBasedOnFurnishingAlcohol := true, defendantIsAdult := true, furnishedAtDefendantResidence := true, furnishedKnowingly := true, recipientUnder21 := true, knewOrShouldHaveKnownUnder21 := true, claimant := ClaimantKind.other } = Liability.notLiable
#guard liabilityStatus { injuryDate := { year := 2012 }, wantOfOrdinaryCare := true, claimBasedOnFurnishingAlcohol := true, defendantIsAdult := true, furnishedAtDefendantResidence := false, furnishedKnowingly := true, recipientUnder21 := true, knewOrShouldHaveKnownUnder21 := true, claimant := ClaimantKind.underage21PersonOrOnTheirBehalf } = Liability.notLiable

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- want of care, no own fault (P01): responsible for injury occasioned by want of ordinary care
#guard (liabilityStatus {injuryDate := ⟨2015, 6, 1⟩, wantOfOrdinaryCare := true} == Liability.liable)

-- willful act, no own fault (P01): responsible for result of willful acts
#guard (liabilityStatus {injuryDate := ⟨2015, 6, 1⟩, willfulAct := true} == Liability.liable)

-- want of care, injured partly at fault (P01): except so far as injured brought injury on self
#guard (liabilityStatus {injuryDate := ⟨2015, 6, 1⟩, wantOfOrdinaryCare := true, injuredBroughtOnSelf := true} == Liability.liableExceptToExtentOfOwnFault)

-- no fault at all (P01): neither willful nor want of care
#guard (liabilityStatus {injuryDate := ⟨2015, 6, 1⟩} == Liability.notLiable)

-- no fault, injured at fault (P01): defendant has no ground of responsibility
#guard (liabilityStatus {injuryDate := ⟨2015, 6, 1⟩, injuredBroughtOnSelf := true} == Liability.notLiable)

-- day before in force (P01): in force from 2012-01-01
#guard (liabilityStatus {injuryDate := ⟨2011, 12, 31⟩, wantOfOrdinaryCare := true} == Liability.notCovered)

-- first day in force (P01): exactly at start date
#guard (liabilityStatus {injuryDate := ⟨2012, 1, 1⟩, wantOfOrdinaryCare := true} == Liability.liable)

-- day after in force (P01): after start date
#guard (liabilityStatus {injuryDate := ⟨2012, 1, 2⟩, wantOfOrdinaryCare := true} == Liability.liable)

-- before in force, nothing (P01): version not in force
#guard (liabilityStatus {injuryDate := ⟨2005, 3, 3⟩} == Liability.notCovered)

-- commercial furnisher of alcohol (P07): furnishing is not the proximate cause; consumption is
#guard (liabilityStatus {injuryDate := ⟨2015, 6, 1⟩, wantOfOrdinaryCare := true, claimBasedOnFurnishingAlcohol := true} == Liability.notLiable)

-- social host, adult drinker (P08): recipient not under 21 and not known to be; social host immune
#guard (liabilityStatus {injuryDate := ⟨2015, 6, 1⟩, wantOfOrdinaryCare := true, claimBasedOnFurnishingAlcohol := true, defendantIsSocialHost := true, defendantIsAdult := true, furnishedAtDefendantResidence := true, furnishedKnowingly := true, claimant := ClaimantKind.personHarmedByUnder21} == Liability.notLiable)

-- social host, under 21, not at residence (P08 P09): (d) requires furnishing at defendant's residence
#guard (liabilityStatus {injuryDate := ⟨2015, 6, 1⟩, wantOfOrdinaryCare := true, claimBasedOnFurnishingAlcohol := true, defendantIsSocialHost := true, defendantIsAdult := true, furnishedKnowingly := true, recipientUnder21 := true, knewOrShouldHaveKnownUnder21 := true, claimant := ClaimantKind.underage21PersonOrOnTheirBehalf} == Liability.notLiable)

-- social host, under 21, not knowingly (P08 P09): (d) requires knowingly furnishes
#guard (liabilityStatus {injuryDate := ⟨2015, 6, 1⟩, wantOfOrdinaryCare := true, claimBasedOnFurnishingAlcohol := true, defendantIsSocialHost := true, defendantIsAdult := true, furnishedAtDefendantResidence := true, recipientUnder21 := true, knewOrShouldHaveKnownUnder21 := true, claimant := ClaimantKind.underage21PersonOrOnTheirBehalf} == Liability.notLiable)

-- social host, under 21, no reason to know age (P08 P09): (d) requires knew or should have known under 21
#guard (liabilityStatus {injuryDate := ⟨2015, 6, 1⟩, wantOfOrdinaryCare := true, claimBasedOnFurnishingAlcohol := true, defendantIsSocialHost := true, defendantIsAdult := true, furnishedAtDefendantResidence := true, furnishedKnowingly := true, recipientUnder21 := true, claimant := ClaimantKind.underage21PersonOrOnTheirBehalf} == Liability.notLiable)

-- social host not an adult (P08 P09): (d) only reaches parent, guardian, or another adult
#guard (liabilityStatus {injuryDate := ⟨2015, 6, 1⟩, wantOfOrdinaryCare := true, claimBasedOnFurnishingAlcohol := true, defendantIsSocialHost := true, furnishedAtDefendantResidence := true, furnishedKnowingly := true, recipientUnder21 := true, knewOrShouldHaveKnownUnder21 := true, claimant := ClaimantKind.underage21PersonOrOnTheirBehalf} == Liability.notLiable)

-- under-21 claim by other claimant (P08 P09 P10): (d) claim may be brought only by the minor or one harmed by the minor
#guard (liabilityStatus {injuryDate := ⟨2015, 6, 1⟩, wantOfOrdinaryCare := true, claimBasedOnFurnishingAlcohol := true, defendantIsSocialHost := true, defendantIsAdult := true, furnishedAtDefendantResidence := true, furnishedKnowingly := true, recipientUnder21 := true, knewOrShouldHaveKnownUnder21 := true, claimant := ClaimantKind.other} == Liability.notLiable)

-- under-21 claim, before in force (P09): version not yet in force
#guard (liabilityStatus {injuryDate := ⟨2011, 12, 31⟩, wantOfOrdinaryCare := true, claimBasedOnFurnishingAlcohol := true, defendantIsSocialHost := true, defendantIsAdult := true, furnishedAtDefendantResidence := true, furnishedKnowingly := true, recipientUnder21 := true, knewOrShouldHaveKnownUnder21 := true, claimant := ClaimantKind.underage21PersonOrOnTheirBehalf} == Liability.notCovered)

-- firearm-style want of care, injured not at fault (P01 P02): firearm design/marketing not exempt from ordinary care duty
#guard (liabilityStatus {injuryDate := ⟨2020, 2, 29⟩, wantOfOrdinaryCare := true, claimant := ClaimantKind.other} == Liability.liable)

end CaliforniaLaw.CIV.S1714
