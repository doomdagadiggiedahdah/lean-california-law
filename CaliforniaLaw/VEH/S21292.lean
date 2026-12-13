/-!
# Vehicle Code § 21292

Status: **passed**

## The law

Stats. 2015, Ch. 777, Sec. 3 (AB 604, 2015-16 session). In force from 2016-01-01.

**P01** A person shall not operate an electrically motorized board upon a highway, bikeway, or any other public bicycle path, sidewalk, or trail, unless that person is wearing a properly fitted and fastened bicycle helmet that meets the standards described in Section 21212.
-/

/-!
## Choices made where the text is open

- "Public" may modify only "bicycle path" or also sidewalk and trail; I treat highway, bikeway, public bicycle path, sidewalk and trail as all covered, as the header's Place type does.
- Whether a helmet that is "wearing" but not fitted or fastened counts as wearing is read strictly: all four helmet conditions are required.
- Whether "public" also qualifies "sidewalk" and "trail", so a private sidewalk or trail would not be covered. The Place type lists sidewalk and trail without a public/private split, so I did not test this.
-/

/-!
## Points a checker marked as unclear or missing

- 'Public' may or may not modify sidewalk and trail. The code covers all sidewalks and trails, and the enum gives no way to express private ones, which a fair reading allows.
-/

namespace CaliforniaLaw.VEH.S21292

/-- Where the board is operated (P01). -/
inductive Place where
  /-- A highway. -/
  | highway
  /-- A bikeway. -/
  | bikeway
  /-- A public bicycle path. -/
  | publicBicyclePath
  /-- A sidewalk. -/
  | sidewalk
  /-- A trail. -/
  | trail
  /-- Anywhere else, such as private property. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about one person operating an electrically motorized board (P01). -/
structure Case where
  /-- The person is operating an electrically motorized board (P01). -/
  operatingBoard : Bool := true
  /-- Where it is operated (P01). -/
  place : Place := Place.other
  /-- The person is wearing a bicycle helmet (P01). -/
  wearingHelmet : Bool := false
  /-- The helmet is properly fitted (P01). -/
  helmetProperlyFitted : Bool := false
  /-- The helmet is fastened (P01). -/
  helmetFastened : Bool := false
  /-- The helmet meets the standards described in Section 21212 (P01). -/
  helmetMeetsSection21212 : Bool := false
  deriving DecidableEq, Repr

/-- 1 if the person violates the helmet requirement of P01, 0 otherwise. Does not cover penalties. -/
-- "A person shall not operate an electrically motorized board upon a highway, bikeway, or any other
-- public bicycle path, sidewalk, or trail, unless that person is wearing a properly fitted and
-- fastened bicycle helmet that meets the standards described in Section 21212."
-- Reading: the helmet must be worn, fitted, fastened, and meet standards (all four).
def violatesHelmetRule (c : Case) : Nat :=
  let onCoveredPlace := c.place != Place.other
  let helmetOk := c.wearingHelmet && c.helmetProperlyFitted && c.helmetFastened && c.helmetMeetsSection21212
  if c.operatingBoard && onCoveredPlace && !helmetOk then 1 else 0

#guard violatesHelmetRule { place := Place.highway } == 1
#guard violatesHelmetRule { place := Place.highway, wearingHelmet := true, helmetProperlyFitted := true, helmetFastened := true, helmetMeetsSection21212 := true } == 0
#guard violatesHelmetRule { place := Place.sidewalk, wearingHelmet := true, helmetProperlyFitted := true, helmetFastened := false, helmetMeetsSection21212 := true } == 1
#guard violatesHelmetRule { place := Place.trail, wearingHelmet := true, helmetProperlyFitted := false, helmetFastened := true, helmetMeetsSection21212 := true } == 1
#guard violatesHelmetRule { place := Place.bikeway, wearingHelmet := true, helmetProperlyFitted := true, helmetFastened := true, helmetMeetsSection21212 := false } == 1
#guard violatesHelmetRule { place := Place.publicBicyclePath, wearingHelmet := false, helmetProperlyFitted := true, helmetFastened := true, helmetMeetsSection21212 := true } == 1
#guard violatesHelmetRule { place := Place.other } == 0
#guard violatesHelmetRule {} == 0
#guard violatesHelmetRule { operatingBoard := false, place := Place.highway } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- highway, no helmet (P01): operating on highway without helmet
#guard (violatesHelmetRule {place := Place.highway} == 1)

-- highway, full compliant helmet (P01): properly fitted, fastened, compliant helmet
#guard (violatesHelmetRule {place := Place.highway, wearingHelmet := true, helmetProperlyFitted := true, helmetFastened := true, helmetMeetsSection21212 := true} == 0)

-- bikeway, helmet not meeting 21212 (P01): helmet must meet Section 21212 standards
#guard (violatesHelmetRule {place := Place.bikeway, wearingHelmet := true, helmetProperlyFitted := true, helmetFastened := true, helmetMeetsSection21212 := false} == 1)

-- sidewalk, helmet not properly fitted (P01): must be properly fitted
#guard (violatesHelmetRule {place := Place.sidewalk, wearingHelmet := true, helmetProperlyFitted := false, helmetFastened := true, helmetMeetsSection21212 := true} == 1)

-- trail, helmet not fastened (P01): must be fastened
#guard (violatesHelmetRule {place := Place.trail, wearingHelmet := true, helmetProperlyFitted := true, helmetFastened := false, helmetMeetsSection21212 := true} == 1)

-- public bicycle path, full helmet (P01): compliant
#guard (violatesHelmetRule {place := Place.publicBicyclePath, wearingHelmet := true, helmetProperlyFitted := true, helmetFastened := true, helmetMeetsSection21212 := true} == 0)

-- other place, no helmet (P01): rule covers only listed places
#guard (violatesHelmetRule {place := Place.other} == 0)

-- not operating, highway, no helmet (P01): rule applies to operating a board
#guard (violatesHelmetRule {operatingBoard := false, place := Place.highway} == 0)

-- sidewalk, no helmet (P01): sidewalk listed
#guard (violatesHelmetRule {place := Place.sidewalk} == 1)

-- trail, no helmet (P01): trail listed
#guard (violatesHelmetRule {place := Place.trail} == 1)

-- public bicycle path, no helmet (P01): public bicycle path listed
#guard (violatesHelmetRule {place := Place.publicBicyclePath} == 1)

-- bikeway, full helmet (P01): compliant
#guard (violatesHelmetRule {place := Place.bikeway, wearingHelmet := true, helmetProperlyFitted := true, helmetFastened := true, helmetMeetsSection21212 := true} == 0)

-- highway, helmet qualities set but not worn (P01): person must be wearing the helmet
#guard (violatesHelmetRule {place := Place.highway, wearingHelmet := false, helmetProperlyFitted := true, helmetFastened := true, helmetMeetsSection21212 := true} == 1)

-- other place, full helmet (P01): not a covered place and compliant anyway
#guard (violatesHelmetRule {place := Place.other, wearingHelmet := true, helmetProperlyFitted := true, helmetFastened := true, helmetMeetsSection21212 := true} == 0)

-- defaults (P01): default place is other
#guard (violatesHelmetRule {} == 0)

-- bikeway, wearing only (P01): not fitted, fastened, or compliant
#guard (violatesHelmetRule {place := Place.bikeway, wearingHelmet := true} == 1)

end CaliforniaLaw.VEH.S21292
