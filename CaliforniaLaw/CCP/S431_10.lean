/-!
# Code of Civil Procedure § 431.10

Status: **passed**

## The law

Stats. 1986, Ch. 540, Sec. 2. In force from between 1986-01-01 and 1988-01-01 (exact day not in files).

**P01** (a) A material allegation in a pleading is one essential to the claim or defense and which could not be stricken from the pleading without leaving it insufficient as to that claim or defense.

**P02** (b) An immaterial allegation in a pleading is any of the following:

**P03** (1) An allegation that is not essential to the statement of a claim or defense.

**P04** (2) An allegation that is neither pertinent to nor supported by an otherwise sufficient claim or
defense.

**P05** (3) A demand for judgment requesting relief not supported by the allegations of the complaint or cross-complaint.

**P06** (c) An “immaterial allegation” means “irrelevant matter” as that term is used in Section 436.
-/

/-!
## Choices made where the text is open

- (b)(2) "neither pertinent to nor supported by an otherwise sufficient claim or defense": I read it as immaterial only if the allegation is both not pertinent and not supported. If either holds, it is not immaterial under (b)(2). Please confirm.
- An allegation can be essential yet strikable without leaving the pleading insufficient, so it is neither material nor immaterial under my rules. Is that intended?
- For a demand for judgment, (b)(1) uses the essential-to-claim fact; whether a demand for relief is itself an "allegation" that can be non-essential is not settled by the text.
-/

/-!
## Points a checker marked as unclear or missing

- an allegation can come out as both material and immaterial (e.g. a material item that is also a demand for unsupported relief). The section defines the two terms separately and does not resolve the overlap, so the code's independent definitions are a fair reading.
-/

namespace CaliforniaLaw.CCP.S431_10

/-- Facts about one allegation (or demand for judgment) in a pleading (P01-P05). -/
structure Case where
  /-- The allegation is essential to the claim or defense (P01). -/
  isEssentialToClaimOrDefense : Bool := false
  /-- Striking the allegation from the pleading would leave the pleading insufficient as to that claim or defense (P01). -/
  pleadingInsufficientIfStricken : Bool := false
  /-- The allegation is pertinent to an otherwise sufficient claim or defense (P04). -/
  isPertinentToSufficientClaimOrDefense : Bool := false
  /-- The allegation is supported by an otherwise sufficient claim or defense (P04). -/
  isSupportedBySufficientClaimOrDefense : Bool := false
  /-- The item is a demand for judgment requesting relief (P05). -/
  isDemandForJudgment : Bool := false
  /-- For a demand for judgment: the relief requested is supported by the allegations of the complaint or cross-complaint (P05). -/
  demandedReliefSupportedByAllegations : Bool := false
  deriving DecidableEq, Repr

/-- True if the allegation is a "material allegation" (P01): essential to the claim or defense and could not be stricken without leaving the pleading insufficient.
Does NOT cover whether it is immaterial. -/
-- "A material allegation in a pleading is one essential to the claim or defense and which
-- could not be stricken from the pleading without leaving it insufficient as to that claim
-- or defense."
def isMaterialAllegation (c : Case) : Bool :=
  c.isEssentialToClaimOrDefense && c.pleadingInsufficientIfStricken

/-- True if the allegation is an "immaterial allegation", i.e. "irrelevant matter" under Section 436 (P02-P06): not essential to a claim or defense, or neither pertinent nor supported, or a demand for judgment for unsupported relief.
Does NOT cover whether a court strikes it. -/
-- "(1) An allegation that is not essential to the statement of a claim or defense.
-- (2) An allegation that is neither pertinent to nor supported by an otherwise sufficient
-- claim or defense. (3) A demand for judgment requesting relief not supported by the
-- allegations of the complaint or cross-complaint." Any one suffices ("any of the following").
-- (c) "An 'immaterial allegation' means 'irrelevant matter' as that term is used in Section 436."
def isImmaterialAllegation (c : Case) : Bool :=
  !c.isEssentialToClaimOrDefense ||
  (!c.isPertinentToSufficientClaimOrDefense && !c.isSupportedBySufficientClaimOrDefense) ||
  (c.isDemandForJudgment && !c.demandedReliefSupportedByAllegations)

#guard isMaterialAllegation { isEssentialToClaimOrDefense := true, pleadingInsufficientIfStricken := true }
#guard !(isMaterialAllegation { isEssentialToClaimOrDefense := true })
#guard !(isMaterialAllegation { pleadingInsufficientIfStricken := true })
#guard !(isMaterialAllegation {})
#guard isImmaterialAllegation {}
#guard !(isImmaterialAllegation { isEssentialToClaimOrDefense := true, isPertinentToSufficientClaimOrDefense := true })
#guard !(isImmaterialAllegation { isEssentialToClaimOrDefense := true, isSupportedBySufficientClaimOrDefense := true })
#guard isImmaterialAllegation { isEssentialToClaimOrDefense := true }
#guard isImmaterialAllegation { isEssentialToClaimOrDefense := true, isPertinentToSufficientClaimOrDefense := true, isDemandForJudgment := true }
#guard !(isImmaterialAllegation { isEssentialToClaimOrDefense := true, isPertinentToSufficientClaimOrDefense := true, isDemandForJudgment := true, demandedReliefSupportedByAllegations := true })
#guard !(isImmaterialAllegation { isEssentialToClaimOrDefense := true, isPertinentToSufficientClaimOrDefense := true, demandedReliefSupportedByAllegations := false })

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- essential and insufficient if stricken (P01): both elements of material allegation
#guard (isMaterialAllegation {isEssentialToClaimOrDefense := true, pleadingInsufficientIfStricken := true} == true)

-- essential but could be stricken (P01): must also be unstrikable without insufficiency
#guard (isMaterialAllegation {isEssentialToClaimOrDefense := true, pleadingInsufficientIfStricken := false} == false)

-- not essential but insufficient (P01): must be essential
#guard (isMaterialAllegation {isEssentialToClaimOrDefense := false, pleadingInsufficientIfStricken := true} == false)

-- neither (P01): no element
#guard (isMaterialAllegation {} == false)

-- not essential is immaterial (P02 P03): (b)(1) not essential
#guard (isImmaterialAllegation {isEssentialToClaimOrDefense := false, isPertinentToSufficientClaimOrDefense := true, isSupportedBySufficientClaimOrDefense := true} == true)

-- essential, pertinent, supported (P02 P03 P04 P05): no branch of (b) applies
#guard (isImmaterialAllegation {isEssentialToClaimOrDefense := true, pleadingInsufficientIfStricken := true, isPertinentToSufficientClaimOrDefense := true, isSupportedBySufficientClaimOrDefense := true} == false)

-- essential, pertinent only (P04): (b)(2) requires neither pertinent nor supported
#guard (isImmaterialAllegation {isEssentialToClaimOrDefense := true, isPertinentToSufficientClaimOrDefense := true, isSupportedBySufficientClaimOrDefense := false} == false)

-- essential, supported only (P04): (b)(2) requires neither
#guard (isImmaterialAllegation {isEssentialToClaimOrDefense := true, isPertinentToSufficientClaimOrDefense := false, isSupportedBySufficientClaimOrDefense := true} == false)

-- essential, neither pertinent nor supported (P04): (b)(2)
#guard (isImmaterialAllegation {isEssentialToClaimOrDefense := true, isPertinentToSufficientClaimOrDefense := false, isSupportedBySufficientClaimOrDefense := false} == true)

-- demand for unsupported relief (P05): (b)(3)
#guard (isImmaterialAllegation {isEssentialToClaimOrDefense := true, isPertinentToSufficientClaimOrDefense := true, isSupportedBySufficientClaimOrDefense := true, isDemandForJudgment := true, demandedReliefSupportedByAllegations := false} == true)

-- demand for supported relief (P05): relief supported; no branch applies
#guard (isImmaterialAllegation {isEssentialToClaimOrDefense := true, isPertinentToSufficientClaimOrDefense := true, isSupportedBySufficientClaimOrDefense := true, isDemandForJudgment := true, demandedReliefSupportedByAllegations := true} == false)

-- not a demand, relief flag false (P05): (b)(3) applies only to a demand for judgment
#guard (isImmaterialAllegation {isEssentialToClaimOrDefense := true, isPertinentToSufficientClaimOrDefense := true, isSupportedBySufficientClaimOrDefense := true, isDemandForJudgment := false, demandedReliefSupportedByAllegations := false} == false)

end CaliforniaLaw.CCP.S431_10
