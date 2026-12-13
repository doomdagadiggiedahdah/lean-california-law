/-!
# Code of Civil Procedure § 425.14

Status: **passed**

## The law

Stats. 1988, Ch. 1410, Sec. 1. In force from between 1988-01-01 and 1990-01-01 (exact day not in files).

**P01** No claim for punitive or exemplary damages against a religious corporation or religious corporation sole shall be included in a complaint or other pleading unless the court enters an order allowing an amended pleading that includes a claim for punitive or exemplary damages to be filed.

**P02** The court may allow the filing of an amended pleading claiming punitive or exemplary damages on a motion by the party seeking the amended pleading and upon a finding, on the basis of the supporting and opposing affidavits presented, that the plaintiff has established evidence which substantiates that plaintiff will meet the clear and convincing standard of proof under
Section 3294 of the Civil Code.

**P03** Nothing in this section is intended to affect the plaintiff’s right to discover evidence on the issue of punitive or exemplary damages.
-/

/-!
## Choices made where the text is open

- courtMayAllowAmendment does not check that the defendant is a religious corporation (P02 does not say so itself); I read it as applying whenever asked. Should it also require the defendant to be a religious corporation?
- Whether courtMayAllowAmendment should be true when the defendant is not a religious corporation but a motion and finding exist: P02 describes the procedure only in the context of P01's religious-corporation bar, and the section says nothing about other defendants.
-/

namespace CaliforniaLaw.CCP.S425_14

/-- Facts about a punitive damages claim in a pleading (CCP 425.14). -/
structure Case where
  /-- The claim is against a religious corporation or religious corporation sole (P01). -/
  defendantIsReligiousCorporation : Bool := false
  /-- The court has entered an order allowing an amended pleading that includes a punitive or exemplary damages claim to be filed (P01). -/
  courtOrderAllowingAmendedPleading : Bool := false
  /-- The party seeking the amended pleading has made a motion for it (P02). -/
  motionMadeByPartySeekingAmendment : Bool := false
  /-- The court finds, on the supporting and opposing affidavits, that the plaintiff has established evidence substantiating that the plaintiff will meet the clear and convincing standard of Civil Code 3294. This is a court finding, one yes/no field (P02). -/
  courtFindsEvidenceSubstantiatesClearAndConvincing : Bool := false
  deriving DecidableEq, Repr

-- "No claim for punitive or exemplary damages against a religious corporation or
-- religious corporation sole shall be included in a complaint or other pleading unless
-- the court enters an order allowing an amended pleading that includes a claim ... to be filed."
-- The bar attaches only to religious corporations; others are not restricted here.
/-- True if a claim for punitive or exemplary damages may be included in the complaint or other pleading (P01): either the defendant is not a religious corporation (this section then imposes no bar), or a court order allowing it has been entered. Does NOT cover whether punitive damages are ultimately recoverable under Civil Code 3294. -/
def claimMayBeIncluded (c : Case) : Bool :=
  !c.defendantIsReligiousCorporation || c.courtOrderAllowingAmendedPleading

-- "The court may allow the filing of an amended pleading ... on a motion by the party
-- seeking the amended pleading and upon a finding, on the basis of the supporting and
-- opposing affidavits ..., that the plaintiff has established evidence which substantiates
-- that plaintiff will meet the clear and convincing standard of proof"
-- Both the motion and the finding are required.
/-- True if the court may allow an amended pleading claiming punitive damages against a religious corporation (P02): a motion was made by the party seeking it and the court makes the required finding. Does NOT cover discovery on punitive damages, which this section leaves unaffected (P03). -/
def courtMayAllowAmendment (c : Case) : Bool :=
  c.motionMadeByPartySeekingAmendment && c.courtFindsEvidenceSubstantiatesClearAndConvincing

#guard claimMayBeIncluded ({} : Case) == true
#guard claimMayBeIncluded ({ defendantIsReligiousCorporation := true } : Case) == false
#guard claimMayBeIncluded ({ defendantIsReligiousCorporation := true, courtOrderAllowingAmendedPleading := true } : Case) == true
#guard claimMayBeIncluded ({ courtOrderAllowingAmendedPleading := true } : Case) == true
#guard courtMayAllowAmendment ({} : Case) == false
#guard courtMayAllowAmendment ({ motionMadeByPartySeekingAmendment := true } : Case) == false
#guard courtMayAllowAmendment ({ courtFindsEvidenceSubstantiatesClearAndConvincing := true } : Case) == false
#guard courtMayAllowAmendment ({ motionMadeByPartySeekingAmendment := true, courtFindsEvidenceSubstantiatesClearAndConvincing := true } : Case) == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- non-religious defendant, no order (P01): the bar applies only to religious corporations
#guard (claimMayBeIncluded {} == true)

-- non-religious defendant, order entered (P01): no bar applies
#guard (claimMayBeIncluded {courtOrderAllowingAmendedPleading := true} == true)

-- religious, no order (P01): no claim unless the court enters an order
#guard (claimMayBeIncluded {defendantIsReligiousCorporation := true} == false)

-- religious, order entered (P01): order lifts the bar
#guard (claimMayBeIncluded {defendantIsReligiousCorporation := true, courtOrderAllowingAmendedPleading := true} == true)

-- religious, motion and finding but no order yet (P01 P02): the claim needs the order actually entered, not just grounds for it
#guard (claimMayBeIncluded {defendantIsReligiousCorporation := true, motionMadeByPartySeekingAmendment := true, courtFindsEvidenceSubstantiatesClearAndConvincing := true} == false)

-- religious, all facts true (P01 P02): order entered
#guard (claimMayBeIncluded {defendantIsReligiousCorporation := true, courtOrderAllowingAmendedPleading := true, motionMadeByPartySeekingAmendment := true, courtFindsEvidenceSubstantiatesClearAndConvincing := true} == true)

-- motion and finding (P02): both conditions of P02 met
#guard (courtMayAllowAmendment {defendantIsReligiousCorporation := true, motionMadeByPartySeekingAmendment := true, courtFindsEvidenceSubstantiatesClearAndConvincing := true} == true)

-- motion only (P02): finding also required
#guard (courtMayAllowAmendment {defendantIsReligiousCorporation := true, motionMadeByPartySeekingAmendment := true} == false)

-- finding only (P02): a motion by the party seeking the amendment is also required
#guard (courtMayAllowAmendment {defendantIsReligiousCorporation := true, courtFindsEvidenceSubstantiatesClearAndConvincing := true} == false)

-- neither motion nor finding (P02): neither condition met
#guard (courtMayAllowAmendment {defendantIsReligiousCorporation := true} == false)

-- order already entered but no motion or finding (P02): P02 power depends on motion and finding, not on the order field
#guard (courtMayAllowAmendment {defendantIsReligiousCorporation := true, courtOrderAllowingAmendedPleading := true} == false)

-- all facts true, amendment allowed (P02): motion and finding present
#guard (courtMayAllowAmendment {defendantIsReligiousCorporation := true, courtOrderAllowingAmendedPleading := true, motionMadeByPartySeekingAmendment := true, courtFindsEvidenceSubstantiatesClearAndConvincing := true} == true)

end CaliforniaLaw.CCP.S425_14
