/-!
# Code of Civil Procedure § 437

Status: **passed**

## The law

Stats. 1982, Ch. 704, Sec. 4. In force from between 1982-01-01 and 1984-01-01 (exact day not in files).

**P01** (a) The grounds for a motion to strike shall appear on the face of the challenged pleading or from any matter of which the court is required to take judicial notice.

**P02** (b) Where the motion to strike is based on matter of which the court may take judicial notice pursuant to Section 452 or 453 of the Evidence Code, such matter shall be specified in the notice of motion, or in the supporting points and authorities, except as the court may otherwise permit.
-/

/-!
## Choices made where the text is open

- Do (a) and (b) both apply? Under (a) the grounds must appear on the face of the pleading or from matter the court must notice. Matter the court may notice under Evidence Code 452 or 453 is not named in (a). I required (a) in every case and (b) in addition when the motion rests on permissive notice, so a motion resting only on permissively noticed matter fails. Should (b) instead be an extra route that satisfies (a)?
- "except as the court may otherwise permit": I treat it as a fact courtPermitsOtherwise that excuses the specification.
- "Required to take judicial notice" is given as a fact, not worked out from the Evidence Code.
- Motion based only on permissively noticeable matter (Evid. Code 452/453), with grounds neither on the face nor from matter the court is required to notice: P01 seems to exclude it, but P02 contemplates such motions.
-/

/-!
## Points a checker marked as unclear or missing

- (a) limits grounds to the face of the pleading or matter the court is required to notice, while (b) contemplates motions based on matter the court may notice (Evid. Code 452/453). The code requires (a) in every case and adds (b) as an extra specification duty. This works as long as 453 matter is classed as required notice, which is a fair reading.
-/

namespace CaliforniaLaw.CCP.S437

/-- Facts about a motion to strike (Code Civ. Proc. 437). -/
structure Case where
  /-- The grounds appear on the face of the challenged pleading (P01). -/
  groundsOnFace : Bool := false
  /-- The grounds appear from a matter the court is required to take judicial notice of (P01). -/
  groundsFromRequiredNotice : Bool := false
  /-- The motion is based on matter the court may judicially notice under Evidence Code 452 or 453 (P02). -/
  basedOnPermissiveNotice : Bool := false
  /-- The noticed matter is specified in the notice of motion or in the supporting points and authorities (P02). -/
  noticedMatterSpecified : Bool := false
  /-- The court otherwise permits omitting the specification (P02). -/
  courtPermitsOtherwise : Bool := false
  deriving DecidableEq, Repr

/-- Whether the motion to strike satisfies the requirements of this section on grounds and specification (P01-P02). Does not cover whether the motion should be granted. -/
-- "(a) The grounds for a motion to strike shall appear on the face of the challenged pleading or
-- from any matter of which the court is required to take judicial notice."
-- "(b) Where the motion to strike is based on matter of which the court may take judicial notice
-- pursuant to Section 452 or 453 of the Evidence Code, such matter shall be specified in the notice
-- of motion, or in the supporting points and authorities, except as the court may otherwise permit."
-- Reading: (a) and (b) both apply; (b) bites only if the motion is also based on permissive notice.
def motionMeetsRequirements (c : Case) : Bool :=
  (c.groundsOnFace || c.groundsFromRequiredNotice) &&
  (!c.basedOnPermissiveNotice || c.noticedMatterSpecified || c.courtPermitsOtherwise)

#guard motionMeetsRequirements { groundsOnFace := true }
#guard motionMeetsRequirements { groundsFromRequiredNotice := true }
#guard !motionMeetsRequirements {}
#guard motionMeetsRequirements { groundsOnFace := true, groundsFromRequiredNotice := true }
#guard !motionMeetsRequirements { groundsOnFace := true, basedOnPermissiveNotice := true }
#guard motionMeetsRequirements { groundsOnFace := true, basedOnPermissiveNotice := true, noticedMatterSpecified := true }
#guard motionMeetsRequirements { groundsOnFace := true, basedOnPermissiveNotice := true, courtPermitsOtherwise := true }
#guard !motionMeetsRequirements { basedOnPermissiveNotice := true, noticedMatterSpecified := true }
#guard motionMeetsRequirements { groundsFromRequiredNotice := true, basedOnPermissiveNotice := true, noticedMatterSpecified := true, courtPermitsOtherwise := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- grounds on face (P01): grounds appear on face
#guard (motionMeetsRequirements {groundsOnFace := true} == true)

-- grounds from required notice (P01): mandatory judicial notice matter
#guard (motionMeetsRequirements {groundsFromRequiredNotice := true} == true)

-- no grounds (P01): grounds neither on face nor from required notice
#guard (motionMeetsRequirements {} == false)

-- face and required notice (P01): both sources
#guard (motionMeetsRequirements {groundsOnFace := true, groundsFromRequiredNotice := true} == true)

-- face, permissive notice specified (P01 P02): matter specified
#guard (motionMeetsRequirements {groundsOnFace := true, basedOnPermissiveNotice := true, noticedMatterSpecified := true} == true)

-- face, permissive notice not specified (P02): matter must be specified
#guard (motionMeetsRequirements {groundsOnFace := true, basedOnPermissiveNotice := true} == false)

-- face, permissive, court permits (P02): court may otherwise permit
#guard (motionMeetsRequirements {groundsOnFace := true, basedOnPermissiveNotice := true, courtPermitsOtherwise := true} == true)

-- required notice, permissive not specified (P01 P02): specification missing, no permission
#guard (motionMeetsRequirements {groundsFromRequiredNotice := true, basedOnPermissiveNotice := true} == false)

-- required notice, permissive specified (P01 P02): both requirements met
#guard (motionMeetsRequirements {groundsFromRequiredNotice := true, basedOnPermissiveNotice := true, noticedMatterSpecified := true} == true)

-- face, not permissive, court permits flag (P01): P02 not triggered
#guard (motionMeetsRequirements {groundsOnFace := true, courtPermitsOtherwise := true} == true)

-- no grounds, specified anyway (P01): no grounds on face or required notice
#guard (motionMeetsRequirements {noticedMatterSpecified := true} == false)

-- face, specified, not permissive (P01): grounds on face
#guard (motionMeetsRequirements {groundsOnFace := true, noticedMatterSpecified := true} == true)

-- required notice, permissive, court permits (P02): court permission excuses specification
#guard (motionMeetsRequirements {groundsFromRequiredNotice := true, basedOnPermissiveNotice := true, courtPermitsOtherwise := true} == true)

end CaliforniaLaw.CCP.S437
