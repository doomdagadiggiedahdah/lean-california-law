/-!
# Vehicle Code § 21357

Status: **passed**

## The law

Stats. 1959, Ch. 11. In force from between 1959-01-01 and 1961-01-01 (exact day not in files).

**P01** Speed restriction signs may, but need not, be erected upon any highway other than a state highway at the entrance thereof into a business or residence district unless required in this chapter.
-/

/-!
## Choices made where the text is open

- "unless required in this chapter" could attach only to "need not" or to the whole sentence. Reading: it attaches to "need not", so a requirement elsewhere in the chapter makes erection mandatory.
- mustErect is limited to non-state highways at a district entrance (the scope of this section), and requires requiredByThisChapter. Whether a chapter requirement could apply on a state highway is outside this section.
- mayErect where the chapter requires a sign but the place is a state highway or not at a district entrance: P01 does not grant permission there, but a requirement elsewhere in the chapter may imply permission.
-/

/-!
## Points a checker marked as unclear or missing

- P01 says nothing about state highways or non-entrance locations; the code returns mayErect = false there, which is a fair way to say 'not permitted by this section', not a prohibition.
- The code treats a sign the chapter requires as also permitted anywhere, and mustErect as only the chapter's requirement. That fits 'unless required in this chapter'.
-/

namespace CaliforniaLaw.VEH.S21357

/-- One location for speed restriction signs. -/
structure Case where
  /-- The highway is a state highway (P01). -/
  isStateHighway : Bool := false
  /-- The sign would be at the entrance of the highway into a business or residence district (P01). -/
  atBusinessOrResidenceDistrictEntrance : Bool := false
  /-- Another provision of this chapter requires the sign (P01). -/
  requiredByThisChapter : Bool := false
  deriving DecidableEq, Repr

/-- True if speed restriction signs may be erected here under P01. Does NOT cover other places or other laws. -/
-- "Speed restriction signs may, but need not, be erected upon any highway other than a state
-- highway at the entrance thereof into a business or residence district unless required in this chapter."
-- Reading: the optional permission covers non-state highways at a district entrance.
-- A sign the chapter requires is also permitted (a duty implies permission), wherever it is.
def mayErect (c : Case) : Bool :=
  (!c.isStateHighway && c.atBusinessOrResidenceDistrictEntrance) || c.requiredByThisChapter

/-- True if erecting the signs is required (only where this chapter requires it, P01). -/
-- "... need not, be erected ... unless required in this chapter."
-- "unless" only removes the "need not": if the chapter requires the sign it must be erected,
-- on any highway, whether or not it is a state highway or a district entrance.
def mustErect (c : Case) : Bool :=
  c.requiredByThisChapter

#guard mayErect { atBusinessOrResidenceDistrictEntrance := true } = true
#guard mayErect { isStateHighway := true, atBusinessOrResidenceDistrictEntrance := true } = false
#guard mayErect {} = false
#guard mayErect { isStateHighway := true, atBusinessOrResidenceDistrictEntrance := true, requiredByThisChapter := true } = true
#guard mustErect { requiredByThisChapter := true } = true
#guard mustErect { isStateHighway := true, atBusinessOrResidenceDistrictEntrance := true, requiredByThisChapter := true } = true
#guard mustErect { atBusinessOrResidenceDistrictEntrance := true } = false
#guard mustErect {} = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- local highway entrance, not required: may (P01): may, but need not, be erected
#guard (mayErect {atBusinessOrResidenceDistrictEntrance := true} == true)

-- local highway entrance, not required: need not (P01): need not unless required
#guard (mustErect {atBusinessOrResidenceDistrictEntrance := true} == false)

-- local highway entrance, required: must (P01): required in this chapter
#guard (mustErect {atBusinessOrResidenceDistrictEntrance := true, requiredByThisChapter := true} == true)

-- local highway entrance, required: may (P01): a required sign is permitted
#guard (mayErect {atBusinessOrResidenceDistrictEntrance := true, requiredByThisChapter := true} == true)

-- state highway entrance: may (P01) (P01): P01 covers only highways other than state highways
#guard (mayErect {isStateHighway := true, atBusinessOrResidenceDistrictEntrance := true} == false)

-- state highway entrance: need not (P01): not required
#guard (mustErect {isStateHighway := true, atBusinessOrResidenceDistrictEntrance := true} == false)

-- local highway not at entrance: may (P01): P01 covers only the entrance into a district
#guard (mayErect {atBusinessOrResidenceDistrictEntrance := false} == false)

-- local highway not at entrance: need not (P01): not required
#guard (mustErect {} == false)

-- state highway not at entrance: may (P01): neither condition of P01
#guard (mayErect {isStateHighway := true} == false)

-- state highway not at entrance: need not (P01): not required
#guard (mustErect {isStateHighway := true} == false)

-- required elsewhere on local highway (P01): The 'need not' only applies where the chapter does not require signs. Here the facts say another provision of the chapter requires the sign, so it must be put up; the section does not make that duty depend on where the sign is.
#guard (mustErect {requiredByThisChapter := true} == true)

-- state highway entrance, required (P01): Leaving out state highways only narrows the optional 'may, but need not' rule. It does not cancel a duty that another provision of the chapter places on the sign. Since the facts say the chapter requires the sign, it must be put up.
#guard (mustErect {isStateHighway := true, atBusinessOrResidenceDistrictEntrance := true, requiredByThisChapter := true} == true)

end CaliforniaLaw.VEH.S21357
