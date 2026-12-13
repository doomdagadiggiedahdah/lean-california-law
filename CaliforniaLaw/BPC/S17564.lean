/-!
# Business and Professions Code § 17564

Status: **passed**

## The law

Stats. 1961, Ch. 1733. In force from between 1961-01-01 and 1963-01-01 (exact day not in files).

**P01** It shall be unlawful for any owner or operator of any establishment within the scope of this article, located within the State of California, to post or maintain posted on any outdoor or outside advertising sign pertaining to such establishment, any rates for accommodations in such establishment unless the sign shall have posted thereon the rates charged for all rooms, or other rental units or accommodations offered for rental, the number of rooms or other rental units offered for rental at each rate, and the number of persons accommodated at the rate posted.

**P02** All posted rates and descriptive data required by this article shall be in type and material of the same size and
prominence as the aforesaid data.

**P03** This section shall not be held to be complied with by signs stating the rate per person or bearing the legend “and up.”
-/

/-!
## Choices made where the text is open

- P02 says data must be "of the same size and prominence as the aforesaid data" without saying compared to what; read as the posted items being equally sized and prominent among themselves (as the header's sameSizeAndProminence field does).
- P03: read "stating the rate per person" as a sign that gives only per-person rates (header field ratePerPersonOnly). Unclear whether a sign that also lists full per-room data plus a per-person rate still complies.
- If the sign posts rates but offered is an empty list, nothing is missing, so it is lawful unless P03 flags are set. Is that intended? Header may be missing a fact for "rates posted but no unit data at all".
- Rates posted but the list of offered unit types is empty: the section does not say what compliance means when no units are offered.
-/

/-!
## Points a checker marked as unclear or missing

- P03 says a sign 'stating the rate per person' does not comply. It is not limited to signs that show only per-person rates. The field ratePerPersonOnly is described as 'only per person', so a sign that shows room rates and also a per-person rate has no clear field. If the caller sets ratePerPersonOnly false for such a sign, the code finds it lawful even though P03 makes it non-compliant.
- If rates are posted but 'offered' is empty, the code finds the sign lawful unless a P03 flag is set. This is right only if the caller lists every unit type offered.
-/

namespace CaliforniaLaw.BPC.S17564

/-- One kind of room, rental unit or accommodation offered for rental at the establishment (P01). -/
structure UnitType where
  /-- The sign shows the rate charged for this kind of unit (P01). -/
  rateShown : Bool := false
  /-- The sign shows how many units are offered at that rate (P01). -/
  countShown : Bool := false
  /-- The sign shows how many persons are accommodated at that rate (P01). -/
  personsShown : Bool := false
  /-- Every posted item for this unit (rate, number, persons) is in type and material of the same size and prominence as the other posted data (P02). -/
  sameSizeAndProminence : Bool := true
  deriving DecidableEq, Repr

/-- Facts about one establishment's outdoor sign. -/
structure Case where
  /-- The establishment is within the scope of this article, in California, and the owner or operator is the one asked about (P01). -/
  withinScope : Bool := true
  /-- Any rates for accommodations are posted or maintained posted on an outdoor or outside advertising sign pertaining to the establishment (P01). -/
  ratesPostedOnOutdoorSign : Bool := false
  /-- All kinds of rooms, units or accommodations the establishment offers for rental (P01). -/
  offered : List UnitType := []
  /-- The sign states rates only per person (P03). -/
  ratePerPersonOnly : Bool := false
  /-- The sign bears the legend "and up" (P03). -/
  hasAndUp : Bool := false
  deriving DecidableEq, Repr

/-- True if the owner or operator acts unlawfully: rates are posted on an outdoor sign and the sign lacks, for any offered unit type, the rate, the number of units or the number of persons, or the data is not equally sized and prominent, or relies on per-person rates or "and up" (P01-P03). False if no rates are posted or the establishment is out of scope. Does NOT cover penalties. -/
-- P01: "It shall be unlawful for any owner or operator of any establishment within the scope of this article, located within the State of California, to post or maintain posted on any outdoor or outside advertising sign pertaining to such establishment, any rates for accommodations in such establishment unless the sign shall have posted thereon the rates charged for all rooms, or other rental units or accommodations offered for rental, the number of rooms or other rental units offered for rental at each rate, and the number of persons accommodated at the rate posted."
-- P02: "All posted rates and descriptive data required by this article shall be in type and material of the same size and prominence as the aforesaid data."
-- P03: "This section shall not be held to be complied with by signs stating the rate per person or bearing the legend 'and up.'"
-- Reading: every offered unit type must have all three items shown and equally prominent;
-- a per-person-only sign or an "and up" legend never complies. With no offered units listed,
-- nothing is missing, so only the P03 flags can make the sign unlawful.
def unlawfulSign (c : Case) : Bool :=
  c.withinScope && c.ratesPostedOnOutdoorSign &&
    (c.offered.any (fun u =>
        !u.rateShown || !u.countShown || !u.personsShown || !u.sameSizeAndProminence)
      || c.ratePerPersonOnly || c.hasAndUp)

#guard unlawfulSign {} = false
#guard unlawfulSign { ratesPostedOnOutdoorSign := true } = false
#guard unlawfulSign { ratesPostedOnOutdoorSign := true,offered := [{ rateShown := true, countShown := true, personsShown := true }] } = false
#guard unlawfulSign { ratesPostedOnOutdoorSign := true,offered := [{ rateShown := true, countShown := true, personsShown := false }] } = true
#guard unlawfulSign { ratesPostedOnOutdoorSign := true,offered := [{ rateShown := false, countShown := true, personsShown := true }] } = true
#guard unlawfulSign { ratesPostedOnOutdoorSign := true,offered := [{ rateShown := true, countShown := false, personsShown := true }] } = true
#guard unlawfulSign { ratesPostedOnOutdoorSign := true,offered := [{ rateShown := true, countShown := true, personsShown := true, sameSizeAndProminence := false }] } = true
#guard unlawfulSign { ratesPostedOnOutdoorSign := true,offered := [{ rateShown := true, countShown := true, personsShown := true },            { rateShown := true, countShown := true, personsShown := false }] } = true
#guard unlawfulSign { ratesPostedOnOutdoorSign := true, hasAndUp := true,offered := [{ rateShown := true, countShown := true, personsShown := true }] } = true
#guard unlawfulSign { ratesPostedOnOutdoorSign := true, ratePerPersonOnly := true } = true
#guard unlawfulSign { withinScope := false, ratesPostedOnOutdoorSign := true, hasAndUp := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- complete single unit type (P01): all required data shown
#guard (unlawfulSign {ratesPostedOnOutdoorSign := true, offered := [{rateShown := true, countShown := true, personsShown := true}]} == false)

-- missing rate (P01): rate for all rooms required
#guard (unlawfulSign {ratesPostedOnOutdoorSign := true, offered := [{rateShown := false, countShown := true, personsShown := true}]} == true)

-- missing count (P01): number of rooms at each rate required
#guard (unlawfulSign {ratesPostedOnOutdoorSign := true, offered := [{rateShown := true, countShown := false, personsShown := true}]} == true)

-- missing persons (P01): number of persons required
#guard (unlawfulSign {ratesPostedOnOutdoorSign := true, offered := [{rateShown := true, countShown := true, personsShown := false}]} == true)

-- two units, both complete (P01): all units complete
#guard (unlawfulSign {ratesPostedOnOutdoorSign := true, offered := [{rateShown := true, countShown := true, personsShown := true}, {rateShown := true, countShown := true, personsShown := true}]} == false)

-- two units, second lacks rate (P01): rates for all rooms required
#guard (unlawfulSign {ratesPostedOnOutdoorSign := true, offered := [{rateShown := true, countShown := true, personsShown := true}, {rateShown := false, countShown := true, personsShown := true}]} == true)

-- unequal prominence (P02): same size and prominence
#guard (unlawfulSign {ratesPostedOnOutdoorSign := true, offered := [{rateShown := true, countShown := true, personsShown := true, sameSizeAndProminence := false}]} == true)

-- rate per person only (P03): per person rate does not comply
#guard (unlawfulSign {ratesPostedOnOutdoorSign := true, offered := [{rateShown := true, countShown := true, personsShown := true}], ratePerPersonOnly := true} == true)

-- and up legend (P03): 'and up' does not comply
#guard (unlawfulSign {ratesPostedOnOutdoorSign := true, offered := [{rateShown := true, countShown := true, personsShown := true}], hasAndUp := true} == true)

-- no rates posted, incomplete data (P01): duty only when rates posted
#guard (unlawfulSign {ratesPostedOnOutdoorSign := false, offered := [{rateShown := false, countShown := false, personsShown := false}]} == false)

-- no rates posted, and up (P01 P03): no rates posted
#guard (unlawfulSign {ratesPostedOnOutdoorSign := false, hasAndUp := true, offered := [{rateShown := true, countShown := true, personsShown := true}]} == false)

-- out of scope (P01): only establishments within scope in California
#guard (unlawfulSign {withinScope := false, ratesPostedOnOutdoorSign := true, offered := [{rateShown := false, countShown := false, personsShown := false}]} == false)

-- first unit lacks persons, second complete (P01): each unit needs persons
#guard (unlawfulSign {ratesPostedOnOutdoorSign := true, offered := [{rateShown := true, countShown := true, personsShown := false}, {rateShown := true, countShown := true, personsShown := true}]} == true)

-- second unit unequal prominence (P01 P02): all data same size and prominence
#guard (unlawfulSign {ratesPostedOnOutdoorSign := true, offered := [{rateShown := true, countShown := true, personsShown := true}, {rateShown := true, countShown := true, personsShown := true, sameSizeAndProminence := false}]} == true)

end CaliforniaLaw.BPC.S17564
