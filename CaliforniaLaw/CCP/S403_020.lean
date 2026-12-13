/-!
# Code of Civil Procedure § 403.020

Status: **passed**

## The law

Stats. 2001, Ch. 824, Sec. 2 (AB 1700, 2001-02 session). In force from 2002-01-01.

**P01** (a) If a plaintiff, cross-complainant, or petitioner files an amended complaint or other amended initial pleading that changes the jurisdictional classification from limited to unlimited, the party at the time of filing the pleading shall pay the reclassification fee provided in Section 403.060, and the clerk shall promptly reclassify the case.

**P02** If the amendment changes the jurisdictional classification from unlimited to limited, no reclassification fee is required, and the clerk shall promptly reclassify the case.

**P03** (b) For purposes of this chapter, an amendment to an initial pleading shall be treated in the same manner as an amended initial pleading.
-/

/-!
## Choices made where the text is open

- If the filer of a limited-to-unlimited amendment is not a plaintiff, cross-complainant or petitioner (for example a defendant), the text is silent. Modelled as no fee and no reclassification duty under this section.
- The unlimited-to-limited sentence names no filer, so the clerk's duty is modelled as applying to any filer.
- Who pays if the filer is a party other than the one named in P01 is not stated.
- Whether the clerk must reclassify when the amending filer is not a plaintiff, cross-complainant, or petitioner (P01 names those filers; P02 says only "the amendment").
-/

/-!
## Points a checker marked as unclear or missing

- P02 'If the amendment changes ... from unlimited to limited' may refer back to the amendment filed by a plaintiff, cross-complainant, or petitioner in P01; the code requires reclassification for unlimited-to-limited regardless of filer. Either reading is defensible.
-/

namespace CaliforniaLaw.CCP.S403_020

/-- How an amended or amending pleading changes the case's jurisdictional classification (P01, P02). -/
inductive ClassChange where
  /-- Changes from limited to unlimited (P01). -/
  | limitedToUnlimited
  /-- Changes from unlimited to limited (P02). -/
  | unlimitedToLimited
  /-- No change in classification. -/
  | noChange
  deriving DecidableEq, Repr

/-- Facts about an amended initial pleading or an amendment to an initial pleading. -/
structure Case where
  /-- The change in classification the pleading or amendment makes (P01, P02, P03; an amendment to an initial pleading is treated the same as an amended initial pleading). -/
  change : ClassChange := .noChange
  /-- True if the filer is a plaintiff, cross-complainant, or petitioner (P01). -/
  filerIsPlaintiffCrossComplainantOrPetitioner : Bool := true
  deriving DecidableEq, Repr

-- "(a) If a plaintiff, cross-complainant, or petitioner files an amended complaint or other amended
-- initial pleading that changes the jurisdictional classification from limited to unlimited, the
-- party at the time of filing the pleading shall pay the reclassification fee ..."
-- "If the amendment changes the jurisdictional classification from unlimited to limited, no
-- reclassification fee is required"
-- "(b) ... an amendment to an initial pleading shall be treated in the same manner as an amended
-- initial pleading." (Both kinds are already covered by the single `change` field.)
/-- True if the party must pay the reclassification fee (the amount is in Section 403.060 and not covered here) at the time of filing. Does NOT cover the amount. -/
def reclassificationFeeRequired (c : Case) : Bool :=
  c.filerIsPlaintiffCrossComplainantOrPetitioner && c.change == ClassChange.limitedToUnlimited

-- "...and the clerk shall promptly reclassify the case." (limited to unlimited, by the filer types
-- named in P01); "If the amendment changes ... from unlimited to limited, ... the clerk shall
-- promptly reclassify the case." (P02, no filer restriction stated)
/-- True if the clerk shall promptly reclassify the case. Does NOT cover other duties of the clerk. -/
def clerkMustReclassify (c : Case) : Bool :=
  match c.change with
  | .limitedToUnlimited => c.filerIsPlaintiffCrossComplainantOrPetitioner
  | .unlimitedToLimited => true
  | .noChange => false

#guard reclassificationFeeRequired { change := .limitedToUnlimited } = true
#guard reclassificationFeeRequired { change := .unlimitedToLimited } = false
#guard reclassificationFeeRequired { change := .noChange } = false
#guard reclassificationFeeRequired { change := .limitedToUnlimited, filerIsPlaintiffCrossComplainantOrPetitioner := false } = false
#guard clerkMustReclassify { change := .limitedToUnlimited } = true
#guard clerkMustReclassify { change := .unlimitedToLimited } = true
#guard clerkMustReclassify { change := .noChange } = false
#guard clerkMustReclassify { change := .unlimitedToLimited, filerIsPlaintiffCrossComplainantOrPetitioner := false } = true
#guard clerkMustReclassify { change := .limitedToUnlimited, filerIsPlaintiffCrossComplainantOrPetitioner := false } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- limited to unlimited by plaintiff, fee (P01): shall pay reclassification fee
#guard (reclassificationFeeRequired { change := .limitedToUnlimited } == true)

-- limited to unlimited by plaintiff, reclassify (P01): clerk shall promptly reclassify
#guard (clerkMustReclassify { change := .limitedToUnlimited } == true)

-- unlimited to limited, no fee (P02): no reclassification fee
#guard (reclassificationFeeRequired { change := .unlimitedToLimited } == false)

-- unlimited to limited, reclassify (P02): clerk shall promptly reclassify
#guard (clerkMustReclassify { change := .unlimitedToLimited } == true)

-- no change, no fee (P01 P02): no classification change
#guard (reclassificationFeeRequired { change := .noChange } == false)

-- no change, no reclassify (P01 P02): no classification change
#guard (clerkMustReclassify { change := .noChange } == false)

-- limited to unlimited, filer not plaintiff etc., no fee (P01): fee duty is on plaintiff, cross-complainant, or petitioner
#guard (reclassificationFeeRequired { change := .limitedToUnlimited, filerIsPlaintiffCrossComplainantOrPetitioner := false } == false)

-- unlimited to limited, filer not plaintiff, no fee (P02): no fee for downgrade in any case
#guard (reclassificationFeeRequired { change := .unlimitedToLimited, filerIsPlaintiffCrossComplainantOrPetitioner := false } == false)

-- no change, filer not plaintiff, no fee (P01): nothing triggered
#guard (reclassificationFeeRequired { change := .noChange, filerIsPlaintiffCrossComplainantOrPetitioner := false } == false)

-- no change, filer not plaintiff, no reclassify (P01): nothing triggered
#guard (clerkMustReclassify { change := .noChange, filerIsPlaintiffCrossComplainantOrPetitioner := false } == false)

-- default case fee (P01): no change
#guard (reclassificationFeeRequired ({} : Case) == false)

-- default case reclassify (P01): no change
#guard (clerkMustReclassify ({} : Case) == false)

end CaliforniaLaw.CCP.S403_020
