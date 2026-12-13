/-!
# Civil Code § 1952

Status: **passed**

## The law

Stats. 1977, Ch. 49. In force from between 1977-01-01 and 1979-01-01 (exact day not in files).

**P01** (a) Except as provided in subdivision (c), nothing in Sections 1951 to 1951.8, inclusive, affects the provisions of Chapter 4 (commencing with Section 1159) of Title 3 of Part 3 of the Code of Civil Procedure, relating to actions for unlawful detainer, forcible entry, and forcible detainer.

**P02** (b) Unless the lessor amends the complaint as provided in paragraph (1) of subdivision (a) of Section 1952.3 to state a claim for damages not recoverable in the unlawful detainer proceeding, the bringing of an action under the provisions of Chapter 4
(commencing with Section 1159) of Title 3 of Part 3 of the Code of Civil Procedure does not affect the lessor’s right to bring a separate action for relief under Sections 1951.2, 1951.5, and 1951.8, but no damages shall be recovered in the subsequent action for any detriment for which a claim for damages was made and determined on the merits in the previous action.

**P03** (c) After the lessor obtains possession of the property under a judgment pursuant to Section 1174 of the Code of Civil Procedure, he is no longer entitled to the remedy provided under Section 1951.4 unless the lessee obtains relief under Section 1179 of the Code of Civil Procedure.
-/

/-!
## Choices made where the text is open

- In (b), "unless the lessor amends the complaint" is read to remove the preserved right only when an unlawful detainer action was brought and the complaint was amended.
- In (c), "after the lessor obtains possession" is read as a yes/no fact with no timing issue; relief under Section 1179 restores the 1951.4 remedy.
- Subdivision (a) says "except as provided in subdivision (c)": it is read as only pointing to (c), so no separate rule is written for it.
- Whether damagesRecoverableInSeparateAction is 1 when the lessor amended the complaint (so no separate action right) but no claim was determined on the merits.
- separateActionRightPreserved when amendment is flagged but no unlawful detainer action was brought (inconsistent facts).
-/

/-!
## Points a checker marked as unclear or missing

- P02 'Unless the lessor amends ...' only removes the statement that the UD action does not affect the separate-action right; it does not expressly say the right is lost. The code's 0 ('affected') when amended is a fair reading of the negative implication.
- P01 (subdivision (a), the general non-effect on the UD chapter) is not modelled; it produces no decision on the given facts.
-/

namespace CaliforniaLaw.CIV.S1952

/-- Facts about a lessor, a lessee, an unlawful detainer action and a possible later separate action (CIV 1952). -/
structure Case where
  /-- The lessor brought an unlawful detainer action under CCP Chapter 4 (Section 1159 ff.) (P02). -/
  unlawfulDetainerBrought : Bool := false
  /-- In that action the lessor amended the complaint under Section 1952.3(a)(1) to state a claim for damages not recoverable in unlawful detainer (P02). -/
  lessorAmendedComplaintForDamages : Bool := false
  /-- A claim for damages for the detriment now sued on was made AND determined on the merits in the earlier action (P02). -/
  damagesClaimDeterminedOnMerits : Bool := false
  /-- The lessor obtained possession of the property under a judgment pursuant to CCP Section 1174 (P03). -/
  lessorObtainedPossessionUnder1174 : Bool := false
  /-- The lessee obtained relief under CCP Section 1179 (P03). -/
  lesseeObtainedRelief1179 : Bool := false
  deriving DecidableEq, Repr

/-- 1 if the unlawful detainer action does not affect the lessor's right to bring a separate action for relief under Sections 1951.2, 1951.5 and 1951.8; 0 if it does (the lessor amended the complaint to claim damages not recoverable in unlawful detainer). Does NOT cover the bar on recovering damages already determined, or the merits of any claim. (P02) -/
-- "Unless the lessor amends the complaint as provided in paragraph (1) of subdivision (a) of
-- Section 1952.3 ..., the bringing of an action under ... Chapter 4 ... does not affect the
-- lessor's right to bring a separate action for relief under Sections 1951.2, 1951.5, and 1951.8"
def separateActionRightPreserved (c : Case) : Nat :=
  if c.unlawfulDetainerBrought && c.lessorAmendedComplaintForDamages then 0 else 1

/-- 1 if the lessor remains entitled to the Section 1951.4 remedy as far as this section goes; 0 if the lessor obtained possession under a Section 1174 judgment and the lessee did not obtain Section 1179 relief. Does NOT cover other requirements of Section 1951.4. (P03) -/
-- "After the lessor obtains possession of the property under a judgment pursuant to Section 1174
-- ..., he is no longer entitled to the remedy provided under Section 1951.4 unless the lessee
-- obtains relief under Section 1179"
def remedy19514Available (c : Case) : Nat :=
  if c.lessorObtainedPossessionUnder1174 && !c.lesseeObtainedRelief1179 then 0 else 1

/-- 1 if damages may still be recovered in the separate action for the detriment in question; 0 if a claim for that detriment was made and determined on the merits in the earlier action. Does NOT cover the amount. (P02) -/
-- "no damages shall be recovered in the subsequent action for any detriment for which a claim
-- for damages was made and determined on the merits in the previous action."
def damagesRecoverableInSeparateAction (c : Case) : Nat :=
  if c.damagesClaimDeterminedOnMerits then 0 else 1

#guard separateActionRightPreserved ({} : Case) == 1
#guard separateActionRightPreserved ({ unlawfulDetainerBrought := true } : Case) == 1
#guard separateActionRightPreserved ({ unlawfulDetainerBrought := true, lessorAmendedComplaintForDamages := true } : Case) == 0
#guard separateActionRightPreserved ({ lessorAmendedComplaintForDamages := true } : Case) == 1
#guard remedy19514Available ({} : Case) == 1
#guard remedy19514Available ({ lessorObtainedPossessionUnder1174 := true } : Case) == 0
#guard remedy19514Available ({ lessorObtainedPossessionUnder1174 := true, lesseeObtainedRelief1179 := true } : Case) == 1
#guard remedy19514Available ({ lesseeObtainedRelief1179 := true } : Case) == 1
#guard damagesRecoverableInSeparateAction ({} : Case) == 1
#guard damagesRecoverableInSeparateAction ({ damagesClaimDeterminedOnMerits := true } : Case) == 0
#guard damagesRecoverableInSeparateAction ({ unlawfulDetainerBrought := true } : Case) == 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- UD brought, no amendment (P02): bringing UD does not affect right to separate action
#guard (separateActionRightPreserved {unlawfulDetainerBrought := true} == 1)

-- UD brought, amended complaint (P02): unless lessor amends the complaint
#guard (separateActionRightPreserved {unlawfulDetainerBrought := true, lessorAmendedComplaintForDamages := true} == 0)

-- defaults, right preserved (P02): no amendment
#guard (separateActionRightPreserved {} == 1)

-- determined damages still keeps right (P02): the bar on damages does not remove the right to sue
#guard (separateActionRightPreserved {unlawfulDetainerBrought := true, damagesClaimDeterminedOnMerits := true} == 1)

-- damages determined on merits (P02): no damages for detriment claimed and determined on merits
#guard (damagesRecoverableInSeparateAction {unlawfulDetainerBrought := true, damagesClaimDeterminedOnMerits := true} == 0)

-- damages not determined (P02): not made and determined in earlier action
#guard (damagesRecoverableInSeparateAction {unlawfulDetainerBrought := true} == 1)

-- possession under 1174, no relief (P03): no longer entitled to 1951.4 remedy
#guard (remedy19514Available {lessorObtainedPossessionUnder1174 := true} == 0)

-- possession under 1174, relief under 1179 (P03): unless lessee obtains relief under 1179
#guard (remedy19514Available {lessorObtainedPossessionUnder1174 := true, lesseeObtainedRelief1179 := true} == 1)

-- no possession (P03): trigger not met
#guard (remedy19514Available {} == 1)

-- relief only, no possession (P03): trigger not met
#guard (remedy19514Available {lesseeObtainedRelief1179 := true} == 1)

-- possession no relief, damages determined: remedy (P02 P03): possession under 1174 without 1179 relief
#guard (remedy19514Available {unlawfulDetainerBrought := true, damagesClaimDeterminedOnMerits := true, lessorObtainedPossessionUnder1174 := true} == 0)

-- possession no relief, damages determined: damages (P02 P03): determined on merits
#guard (damagesRecoverableInSeparateAction {unlawfulDetainerBrought := true, damagesClaimDeterminedOnMerits := true, lessorObtainedPossessionUnder1174 := true} == 0)

-- possession no relief, UD brought: separate right (P02 P03): loss of 1951.4 does not affect the 1951.2 etc. separate action
#guard (separateActionRightPreserved {unlawfulDetainerBrought := true, lessorObtainedPossessionUnder1174 := true} == 1)

-- amended, possession with relief: remedy (P02 P03): 1179 relief restores 1951.4 remedy
#guard (remedy19514Available {unlawfulDetainerBrought := true, lessorAmendedComplaintForDamages := true, lessorObtainedPossessionUnder1174 := true, lesseeObtainedRelief1179 := true} == 1)

end CaliforniaLaw.CIV.S1952
