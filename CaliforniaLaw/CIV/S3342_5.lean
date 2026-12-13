/-!
# Civil Code § 3342.5

Status: **passed**

## The law

Stats. 1998, Ch. 931, Sec. 18 (SB 2139, 1997-98 session). In force from 1998-09-28.

**P01** (a) The owner of any dog that has bitten a human being shall have the duty to take such reasonable steps as are necessary to remove any danger presented to other persons from bites by the animal.

**P02** (b) Whenever a dog has bitten a human being on at least two separate occasions, any person, the district attorney, or city attorney may bring an action against the owner of the animal to determine whether conditions of the treatment or confinement of the dog or other
circumstances existing at the time of the bites have been changed so as to remove the danger to other persons presented by the animal.

**P03** This action shall be brought in the county where a bite occurred.

**P04** The court, after hearing, may make any order it deems appropriate to prevent the recurrence of such an incident, including, but not limited to, the removal of the animal from the area or its destruction if necessary.

**P05** (c) Whenever a dog trained to fight, attack, or kill has bitten a human being, causing substantial physical injury, any person, including the district attorney, or city attorney may bring an action against the owner of the animal to determine whether conditions of the treatment or confinement of the dog or other circumstances existing at the time of the bites have been changed so as to remove the danger to other persons presented by the animal.

**P06** This action shall be brought in the county where a bite occurred.

**P07** The court, after hearing,
may make any order it deems appropriate to prevent the recurrence of such an incident, including, but not limited to, the removal of the animal from the area or its destruction if necessary.

**P08** (d) Nothing in this section shall authorize the bringing of an action pursuant to subdivision (b) based on a bite or bites inflicted upon a trespasser, or by a dog used in military or police work if the bite or bites occurred while the dog was actually performing in that capacity.

**P09** (e) Nothing in this section shall be construed to prevent legislation in the field of dog control by any city, county, or city and county.

**P10** (f) Nothing in this section shall be construed to affect the liability of the owner of a dog under Section 3342 or any other provision of the law.

**P11** (g) A proceeding under this section is a limited civil case.
-/

/-!
## Choices made where the text is open

- Subdivision (d): read as excluding trespasser and on-duty military or police dog bites from the count of two in (b). It could instead mean an action is barred only if it is "based on" such a bite while other bites still count; a person should decide.
- "Trespasser" and "actually performing in that capacity" are supplied as yes/no facts per bite.
- Subdivision (c) is read as not limited by (d), as (d) names only subdivision (b).
- (c) "causing substantial physical injury" is read as at least one bite causing it.
-/

/-!
## Points a checker marked as unclear or missing

- P08 says no (b) action 'based on' excluded bites. The code drops excluded bites and counts the rest toward the two occasions. This is a fair reading.
-/

namespace CaliforniaLaw.CIV.S3342_5

/-- One occasion on which the dog bit a human being (P02, P08). -/
structure Bite where
  /-- The person bitten was a trespasser (P08, subdivision (d)). -/
  onTrespasser : Bool := false
  /-- The dog was a military or police work dog and was actually performing in that capacity when it bit (P08). -/
  workingMilitaryOrPoliceDogPerforming : Bool := false
  /-- The bite caused substantial physical injury (P05). -/
  causedSubstantialPhysicalInjury : Bool := false
  deriving DecidableEq, Repr

/-- The facts about one dog and its bites. -/
structure Case where
  /-- Every separate occasion on which the dog bit a human being (P02). Each list entry is one separate occasion. -/
  bites : List Bite := []
  /-- The dog was trained to fight, attack, or kill (P05). -/
  trainedToFightAttackOrKill : Bool := false
  deriving DecidableEq, Repr

/- P08: "Nothing in this section shall authorize the bringing of an action pursuant to subdivision (b) based on a bite or bites inflicted upon a trespasser, or by a dog used in military or police work if the bite or bites occurred while the dog was actually performing in that capacity." (helper) -/
def bitCounts (b : Bite) : Bool :=
  !b.onTrespasser && !b.workingMilitaryOrPoliceDogPerforming

/-- Whether an action under subdivision (b) (P02, P08) may be brought against the owner: the dog has bitten a human on at least two separate occasions, not counting bites on a trespasser or bites by a military/police dog while actually performing in that capacity (reading of (d)). Does NOT cover venue, what order the court makes, or the owner's liability under Section 3342. -/
/- P02: "Whenever a dog has bitten a human being on at least two separate occasions, any person, the district attorney, or city attorney may bring an action against the owner".
   Reading of (d): excluded bites are not counted toward the two. -/
def actionUnderB (c : Case) : Bool :=
  decide ((c.bites.filter bitCounts).length ≥ 2)

/-- Whether an action under subdivision (c) (P05) may be brought against the owner: a dog trained to fight, attack, or kill has bitten a human causing substantial physical injury. Subdivision (d) does not limit this action. Does NOT cover venue or the court's order. -/
/- P05: "Whenever a dog trained to fight, attack, or kill has bitten a human being, causing substantial physical injury, any person, including the district attorney, or city attorney may bring an action against the owner of the animal". -/
def actionUnderC (c : Case) : Bool :=
  c.trainedToFightAttackOrKill && c.bites.any (fun b => b.causedSubstantialPhysicalInjury)

#guard actionUnderB {} = false
#guard actionUnderB { bites := [{}] } = false
#guard actionUnderB { bites := [{}, {}] } = true
#guard actionUnderB { bites := [{}, {}, {}] } = true
#guard actionUnderB { bites := [{}, { onTrespasser := true }] } = false
#guard actionUnderB { bites := [{}, {}, { workingMilitaryOrPoliceDogPerforming := true }] } = true
#guard actionUnderB { bites := [{ workingMilitaryOrPoliceDogPerforming := true }, { onTrespasser := true }, {}] } = false
#guard actionUnderC { trainedToFightAttackOrKill := true, bites := [{ causedSubstantialPhysicalInjury := true }] } = true
#guard actionUnderC { trainedToFightAttackOrKill := false, bites := [{ causedSubstantialPhysicalInjury := true }] } = false
#guard actionUnderC { trainedToFightAttackOrKill := true, bites := [{}] } = false
#guard actionUnderC { trainedToFightAttackOrKill := true, bites := [{ onTrespasser := true, causedSubstantialPhysicalInjury := true }] } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- B: no bites (P02): needs at least two occasions
#guard (actionUnderB {bites := []} == false)

-- B: one bite (P02): one occasion is under two
#guard (actionUnderB {bites := [{}]} == false)

-- B: two bites (P02): at least two separate occasions
#guard (actionUnderB {bites := [{}, {}]} == true)

-- B: three bites (P02): more than two occasions
#guard (actionUnderB {bites := [{}, {}, {}]} == true)

-- B: one trespasser bite plus one other (P02 P08): action may not be based on bite on trespasser; only one other
#guard (actionUnderB {bites := [{onTrespasser := true}, {}]} == false)

-- B: one trespasser bite plus two others (P02 P08): two qualifying bites remain
#guard (actionUnderB {bites := [{onTrespasser := true}, {}, {}]} == true)

-- B: two trespasser bites (P02 P08): bites on trespassers cannot support action under (b)
#guard (actionUnderB {bites := [{onTrespasser := true}, {onTrespasser := true}]} == false)

-- B: police dog performing plus one other (P02 P08): bite by police dog performing duty excluded
#guard (actionUnderB {bites := [{workingMilitaryOrPoliceDogPerforming := true}, {}]} == false)

-- B: two police dog bites while performing (P02 P08): both excluded
#guard (actionUnderB {bites := [{workingMilitaryOrPoliceDogPerforming := true}, {workingMilitaryOrPoliceDogPerforming := true}]} == false)

-- B: needs no injury or training (P02): (b) requires only two occasions
#guard (actionUnderB {bites := [{}, {}], trainedToFightAttackOrKill := false} == true)

-- C: trained dog, injurious bite (P05): trained dog bit causing substantial physical injury
#guard (actionUnderC {bites := [{causedSubstantialPhysicalInjury := true}], trainedToFightAttackOrKill := true} == true)

-- C: untrained dog, injurious bite (P05): dog must be trained to fight, attack, or kill
#guard (actionUnderC {bites := [{causedSubstantialPhysicalInjury := true}], trainedToFightAttackOrKill := false} == false)

-- C: trained dog, no substantial injury (P05): bite must cause substantial physical injury
#guard (actionUnderC {bites := [{}, {}], trainedToFightAttackOrKill := true} == false)

-- C: trained dog, no bites (P05): dog must have bitten
#guard (actionUnderC {bites := [], trainedToFightAttackOrKill := true} == false)

-- C: trespasser not excluded (P05 P08): (d) limits only actions under (b)
#guard (actionUnderC {bites := [{onTrespasser := true, causedSubstantialPhysicalInjury := true}], trainedToFightAttackOrKill := true} == true)

-- C: police dog not excluded (P05 P08): (d) limits only actions under (b)
#guard (actionUnderC {bites := [{workingMilitaryOrPoliceDogPerforming := true, causedSubstantialPhysicalInjury := true}], trainedToFightAttackOrKill := true} == true)

-- C: one of two bites injurious (P05): a bite causing substantial injury occurred
#guard (actionUnderC {bites := [{}, {causedSubstantialPhysicalInjury := true}], trainedToFightAttackOrKill := true} == true)

-- both B and C (P02 P05): two bites and trained dog with injury
#guard (actionUnderB {bites := [{}, {causedSubstantialPhysicalInjury := true}], trainedToFightAttackOrKill := true} && actionUnderC {bites := [{}, {causedSubstantialPhysicalInjury := true}], trainedToFightAttackOrKill := true})

-- C without B (P02 P05): single injurious bite by trained dog
#guard (actionUnderB {bites := [{causedSubstantialPhysicalInjury := true}], trainedToFightAttackOrKill := true} == false && actionUnderC {bites := [{causedSubstantialPhysicalInjury := true}], trainedToFightAttackOrKill := true} == true)

end CaliforniaLaw.CIV.S3342_5
