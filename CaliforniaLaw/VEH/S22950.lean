/-!
# Vehicle Code § 22950

Status: **passed**

## The law

Stats. 1976, Ch. 802. In force from between 1976-01-01 and 1978-01-01 (exact day not in files).

**P01** Any city having a population of over 2,000,000 inhabitants shall regulate offstreet parking facilities within its jurisdiction in a manner not inconsistent with any provisions of this chapter.
-/

/-!
## Choices made where the text is open

- The section does not say which population count applies (latest census, state estimate, or other) or at what date. I take the number given in the case.
- Header gap: no fact says whether the city has any offstreet parking facilities; the duty is modelled only by population.
-/

/-!
## Points a checker marked as unclear or missing

- there is no fact for whether the entity is a city (as opposed to a county). The Case is assumed to describe a city.
-/

namespace CaliforniaLaw.VEH.S22950

/-- Facts about a city (P01). -/
structure Case where
  /-- Number of inhabitants of the city (P01). -/
  populationInhabitants : Nat := 0
  deriving DecidableEq, Repr

/-- True if the city must regulate offstreet parking facilities within its jurisdiction (P01): its population is over 2,000,000.
Does NOT cover the content of the regulation. -/
-- "Any city having a population of over 2,000,000 inhabitants shall regulate offstreet
-- parking facilities within its jurisdiction ..."
def mustRegulateOffstreetParking (c : Case) : Bool :=
  decide (c.populationInhabitants > 2000000)

#guard mustRegulateOffstreetParking { populationInhabitants := 2000001 }
#guard !(mustRegulateOffstreetParking { populationInhabitants := 2000000 })
#guard !(mustRegulateOffstreetParking { populationInhabitants := 1999999 })
#guard !(mustRegulateOffstreetParking {})
#guard mustRegulateOffstreetParking { populationInhabitants := 3900000 }
#guard !(mustRegulateOffstreetParking { populationInhabitants := 1 })
#guard mustRegulateOffstreetParking { populationInhabitants := 10000000 }
#guard !(mustRegulateOffstreetParking { populationInhabitants := 2000000 - 1 })

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- exactly 2,000,000 (P01): must be over 2,000,000
#guard (mustRegulateOffstreetParking {populationInhabitants := 2000000} == false)

-- 2,000,001 (P01): over 2,000,000
#guard (mustRegulateOffstreetParking {populationInhabitants := 2000001} == true)

-- 1,999,999 (P01): under
#guard (mustRegulateOffstreetParking {populationInhabitants := 1999999} == false)

-- 2,000,002 (P01): over
#guard (mustRegulateOffstreetParking {populationInhabitants := 2000002} == true)

-- zero (P01): under
#guard (mustRegulateOffstreetParking {populationInhabitants := 0} == false)

-- one (P01): under
#guard (mustRegulateOffstreetParking {populationInhabitants := 1} == false)

-- 1,000,000 (P01): under
#guard (mustRegulateOffstreetParking {populationInhabitants := 1000000} == false)

-- 1,999,000 (P01): under
#guard (mustRegulateOffstreetParking {populationInhabitants := 1999000} == false)

-- 2,500,000 (P01): over
#guard (mustRegulateOffstreetParking {populationInhabitants := 2500000} == true)

-- 3,000,000 (P01): over
#guard (mustRegulateOffstreetParking {populationInhabitants := 3000000} == true)

-- 4,000,000 (P01): over
#guard (mustRegulateOffstreetParking {populationInhabitants := 4000000} == true)

-- 10,000,000 (P01): over
#guard (mustRegulateOffstreetParking {populationInhabitants := 10000000} == true)

end CaliforniaLaw.VEH.S22950
