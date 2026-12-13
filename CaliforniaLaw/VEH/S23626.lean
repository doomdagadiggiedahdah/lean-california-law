/-!
# Vehicle Code § 23626

Status: **passed**

## The law

Stats. 2007, Ch. 747, Sec. 39 (AB 678, 2007-08 session). In force from 2008-01-01.

**P01** A conviction of an offense in any state, territory, or possession of the United States, the District of Columbia, the Commonwealth of Puerto Rico, or the Dominion of Canada that, if committed in this state, would be a violation of Section 23152 or 23153 of this code, or Section 191.5 of, or subdivision (a) of Section 192.5 of, the Penal Code, is a conviction of Section 23152 or 23153 of this code, or Section 191.5 of, or subdivision (a) of Section 192.5 of, the Penal Code for the purposes of this code.
-/

/-!
## Choices made where the text is open

- Whether the conduct "would be a violation" if committed in California is a legal judgment (comparing elements of the offenses); the header gives it as the fact `equivalent`, and I took it as given.
- "Dominion of Canada" is read as Canada, as covered by the header's listedJurisdiction. A person may confirm this.
- The text says "conviction"; whether a forfeiture, plea, or juvenile adjudication counts is not stated and not modelled.
- California conviction: "any state" literally includes California, but the section is aimed at out-of-state convictions; the words alone do not settle what this function returns.
-/

/-!
## Points a checker marked as unclear or missing

- 'any state ... of the United States' literally includes California. A California conviction whose conduct is a 23152 violation returns false, because the code explicitly limits itself to out-of-state convictions ('California convictions count on their own terms'). That is a scope choice, not a different legal answer.
-/

namespace CaliforniaLaw.VEH.S23626

/-- Where an out-of-jurisdiction conviction was entered. (P01) -/
inductive Place where
  /-- A conviction in California. -/
  | california
  /-- Another US state, a US territory or possession, the District of Columbia, Puerto Rico, or the Dominion of Canada. -/
  | listedJurisdiction
  /-- Any other place. -/
  | otherPlace
  deriving DecidableEq, Repr

/-- Which California offense the conduct would violate if committed in California. (P01) -/
inductive Equivalent where
  /-- Vehicle Code 23152. -/
  | veh23152
  /-- Vehicle Code 23153. -/
  | veh23153
  /-- Penal Code 191.5. -/
  | pen191_5
  /-- Penal Code 192.5(a). -/
  | pen192_5a
  /-- None of those. -/
  | none
  deriving DecidableEq, Repr

/-- Facts about one conviction. -/
structure Case where
  /-- Where the conviction was entered. (P01) -/
  place : Place := Place.california
  /-- Which listed offense the conduct would be if committed in California. (P01) -/
  equivalent : Equivalent := Equivalent.none
  deriving DecidableEq, Repr

/-- True if, for purposes of the Vehicle Code, the conviction counts as a conviction of the equivalent listed offense under this section (only for a conviction in a listed jurisdiction other than California whose equivalent is one of the four offenses). Does not cover California convictions, which count on their own terms. (P01) -/
/- "A conviction of an offense in any state, territory, or possession of the United States, the District of Columbia, the Commonwealth of Puerto Rico, or the Dominion of Canada that, if committed in this state, would be a violation of Section 23152 or 23153 of this code, or Section 191.5 of, or subdivision (a) of Section 192.5 of, the Penal Code, is a conviction of Section 23152 or 23153 of this code, or Section 191.5 of, or subdivision (a) of Section 192.5 of, the Penal Code for the purposes of this code." -/
def countsAsListedConviction (c : Case) : Bool :=
  match c.place, c.equivalent with
  | Place.listedJurisdiction, Equivalent.veh23152 => true
  | Place.listedJurisdiction, Equivalent.veh23153 => true
  | Place.listedJurisdiction, Equivalent.pen191_5 => true
  | Place.listedJurisdiction, Equivalent.pen192_5a => true
  | _, _ => false

#guard countsAsListedConviction { place := Place.listedJurisdiction, equivalent := Equivalent.veh23152 } == true
#guard countsAsListedConviction { place := Place.listedJurisdiction, equivalent := Equivalent.veh23153 } == true
#guard countsAsListedConviction { place := Place.listedJurisdiction, equivalent := Equivalent.pen191_5 } == true
#guard countsAsListedConviction { place := Place.listedJurisdiction, equivalent := Equivalent.pen192_5a } == true
#guard countsAsListedConviction { place := Place.listedJurisdiction, equivalent := Equivalent.none } == false
#guard countsAsListedConviction { place := Place.california, equivalent := Equivalent.veh23152 } == false
#guard countsAsListedConviction { place := Place.otherPlace, equivalent := Equivalent.veh23153 } == false
#guard countsAsListedConviction { place := Place.otherPlace, equivalent := Equivalent.none } == false
#guard countsAsListedConviction { } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- other state 23152 (P01): listed jurisdiction, equivalent to 23152
#guard (countsAsListedConviction {place := Place.listedJurisdiction, equivalent := Equivalent.veh23152} == true)

-- other state 23153 (P01): equivalent to 23153
#guard (countsAsListedConviction {place := Place.listedJurisdiction, equivalent := Equivalent.veh23153} == true)

-- other state PC 191.5 (P01): equivalent to PC 191.5
#guard (countsAsListedConviction {place := Place.listedJurisdiction, equivalent := Equivalent.pen191_5} == true)

-- other state PC 192.5(a) (P01): equivalent to PC 192.5(a)
#guard (countsAsListedConviction {place := Place.listedJurisdiction, equivalent := Equivalent.pen192_5a} == true)

-- other state, no equivalent (P01): not one of the listed offenses
#guard (countsAsListedConviction {place := Place.listedJurisdiction, equivalent := Equivalent.none} == false)

-- unlisted place 23152 (P01): place not listed
#guard (countsAsListedConviction {place := Place.otherPlace, equivalent := Equivalent.veh23152} == false)

-- unlisted place 23153 (P01): place not listed
#guard (countsAsListedConviction {place := Place.otherPlace, equivalent := Equivalent.veh23153} == false)

-- unlisted place PC 191.5 (P01): place not listed
#guard (countsAsListedConviction {place := Place.otherPlace, equivalent := Equivalent.pen191_5} == false)

-- unlisted place PC 192.5(a) (P01): place not listed
#guard (countsAsListedConviction {place := Place.otherPlace, equivalent := Equivalent.pen192_5a} == false)

-- listed place 23152 via decide (P01): listed jurisdiction and listed equivalent
#guard (decide (countsAsListedConviction {place := Place.listedJurisdiction, equivalent := Equivalent.veh23152} = true))

-- listed place none via decide (P01): default equivalent is none
#guard (decide (countsAsListedConviction {place := Place.listedJurisdiction} = false))

-- unlisted place no equivalent (P01): neither condition
#guard (countsAsListedConviction {place := Place.otherPlace, equivalent := Equivalent.none} == false)

end CaliforniaLaw.VEH.S23626
