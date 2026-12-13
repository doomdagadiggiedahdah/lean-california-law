/-!
# Civil Code § 1646

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** A contract is to be interpreted according to the law and usage of the place where it is to be performed; or, if it does not indicate a place of performance, according to the law and usage of the place where it is made.
-/

/-!
## Choices made where the text is open

- A contract with several places of performance, or a place only implied by its terms, cannot be shown in the header; "indicate" is taken as a single explicit place or none.
- An indicated place that is the empty string is treated as a real place (some ""), not as "none".
-/

/-!
## Points a checker marked as unclear or missing

- An empty-string indicated place, some "", is treated as indicating a place. This is an artefact of using strings, not a legal reading.
-/

namespace CaliforniaLaw.CIV.S1646

/-- Facts about a contract (CIV 1646, P01). -/
structure Case where
  /-- P01: the place where the contract indicates it is to be performed; none if the contract does not indicate a place of performance. -/
  indicatedPlaceOfPerformance : Option String := none
  /-- P01: the place where the contract is made. -/
  placeMade : String := ""
  deriving DecidableEq, Repr

/-- The place whose law and usage govern interpretation of the contract: the indicated place of performance if there is one, otherwise the place where it was made. Does not cover validity, choice-of-law clauses, or other sections. -/
-- "A contract is to be interpreted according to the law and usage of the place where it is to be
-- performed; or, if it does not indicate a place of performance, according to the law and usage of
-- the place where it is made."
def governingPlace (c : Case) : String :=
  match c.indicatedPlaceOfPerformance with
  | some p => p
  | none => c.placeMade

#guard governingPlace { indicatedPlaceOfPerformance := some "Nevada", placeMade := "California" } = "Nevada"
#guard governingPlace { indicatedPlaceOfPerformance := none, placeMade := "California" } = "California"
#guard governingPlace { placeMade := "Oregon" } = "Oregon"
#guard governingPlace { indicatedPlaceOfPerformance := some "Texas" } = "Texas"
#guard governingPlace { indicatedPlaceOfPerformance := some "", placeMade := "Utah" } = ""
#guard governingPlace {} = ""
#guard governingPlace { indicatedPlaceOfPerformance := some "A", placeMade := "A" } = "A"
#guard governingPlace { indicatedPlaceOfPerformance := some "A", placeMade := "B" } != "B"

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- performance place indicated (P01): place of performance governs
#guard (governingPlace {indicatedPlaceOfPerformance := some "Nevada", placeMade := "California"} == "Nevada")

-- no performance place (P01): falls back to place made
#guard (governingPlace {indicatedPlaceOfPerformance := none, placeMade := "California"} == "California")

-- same place (P01): both point to Oregon
#guard (governingPlace {indicatedPlaceOfPerformance := some "Oregon", placeMade := "Oregon"} == "Oregon")

-- performance place, not place made (P01): place made is only the fallback
#guard (governingPlace {indicatedPlaceOfPerformance := some "Texas", placeMade := "New York"} != "New York")

-- no performance place, made in Mexico (P01): fallback
#guard (governingPlace {placeMade := "Mexico"} == "Mexico")

-- performance in California made abroad (P01): performance place governs
#guard (governingPlace {indicatedPlaceOfPerformance := some "California", placeMade := "Japan"} == "California")

-- performance in Los Angeles made in San Francisco (P01): performance place governs
#guard (governingPlace {indicatedPlaceOfPerformance := some "Los Angeles", placeMade := "San Francisco"} == "Los Angeles")

-- none, made in San Francisco (P01): fallback
#guard (governingPlace {indicatedPlaceOfPerformance := none, placeMade := "San Francisco"} == "San Francisco")

-- indicated place with empty place made (P01): performance place governs
#guard (governingPlace {indicatedPlaceOfPerformance := some "Arizona", placeMade := ""} == "Arizona")

-- none, made in Arizona (P01): fallback
#guard (governingPlace {indicatedPlaceOfPerformance := none, placeMade := "Arizona"} == "Arizona")

-- decide form, indicated (P01): performance place governs
#guard (decide (governingPlace {indicatedPlaceOfPerformance := some "Utah", placeMade := "Idaho"} = "Utah"))

-- decide form, none (P01): fallback
#guard (decide (governingPlace {indicatedPlaceOfPerformance := none, placeMade := "Idaho"} = "Idaho"))

end CaliforniaLaw.CIV.S1646
