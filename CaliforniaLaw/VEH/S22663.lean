/-!
# Vehicle Code § 22663

Status: **passed**

## The law

Stats. 1976, Ch. 29. In force from between 1976-01-01 and 1978-01-01 (exact day not in files).

**P01** Any ordinance adopted pursuant to Section 22660 shall provide for administration of the ordinance by regularly salaried full-time employees of the city, county, or city and county, except that the removal of vehicles or parts thereof from property may be by any other duly authorized person.

**P02** Any such authorized person may enter upon private property for the purposes specified in the ordinance to examine a vehicle or parts thereof, obtain information as to the identity of a vehicle, and remove or cause the removal of a vehicle or part thereof declared to be a nuisance pursuant to the ordinance.
-/

/-!
## Choices made where the text is open

- "Any such authorized person" in P02 could mean only the "other duly authorized person" of P01, or also the salaried employees. Plainest reading used: both may enter, for purposes specified in the ordinance.
- Whether removal needs a purpose specified in the ordinance is not stated; none required in the rule.
- Whether an act that is none of administration, removal or entry is ever permitted by this section; treated as not permitted.
- Salaried full-time employee entering private property for a specified purpose: P02's "Any such authorized person" may refer only to the "other duly authorized person" of P01, so the section does not clearly grant employees entry.
-/

/-!
## Points a checker marked as unclear or missing

- The code reads 'such authorized person' in P02 as covering both salaried full-time employees and other duly authorized persons. This is a fair reading.
- The three entry purposes are merged into purposeSpecifiedInOrdinance. Because of that, the facts cannot say separately that removal on entry needs a nuisance declaration under the ordinance.
-/

namespace CaliforniaLaw.VEH.S22663

/-- Facts about a person acting under an ordinance adopted under Section 22660 (VEH 22663). -/
structure Case where
  /-- Person is a regularly salaried full-time employee of the city, county, or city and county (P01). -/
  isSalariedFullTimeEmployee : Bool := false
  /-- Person is another duly authorized person (P01, P02). -/
  isOtherAuthorizedPerson : Bool := false
  /-- The act is removal of vehicles or parts from property (P01). -/
  actIsRemoval : Bool := false
  /-- The act is administering the ordinance (P01). -/
  actIsAdministration : Bool := false
  /-- The act is entering private property (P02). -/
  actIsEntryOnPrivateProperty : Bool := false
  /-- Entry is for a purpose specified in the ordinance: examine vehicle or parts, obtain identity information, or remove a vehicle or part declared a nuisance under the ordinance (P02). -/
  purposeSpecifiedInOrdinance : Bool := false
  deriving DecidableEq, Repr

/-- True if this person may perform the act under this section. Does NOT cover other limits on entry or removal. -/
-- P01: "Any ordinance ... shall provide for administration of the ordinance by regularly salaried
-- full-time employees of the city, county, or city and county, except that the removal of vehicles
-- or parts thereof from property may be by any other duly authorized person."
-- P02: "Any such authorized person may enter upon private property for the purposes specified in the
-- ordinance ..."
-- Reading: administration needs an employee; removal needs an employee or other authorized person;
-- entry needs an employee or other authorized person plus a purpose specified in the ordinance
-- ("such authorized person" read as either kind). An act matching none of the three is not permitted.
-- If several act flags are set, every one must be permitted.
def actPermitted (c : Case) : Bool :=
  let anyAct := c.actIsAdministration || c.actIsRemoval || c.actIsEntryOnPrivateProperty
  let eitherPerson := c.isSalariedFullTimeEmployee || c.isOtherAuthorizedPerson
  anyAct
    && (!c.actIsAdministration || c.isSalariedFullTimeEmployee)
    && (!c.actIsRemoval || eitherPerson)
    && (!c.actIsEntryOnPrivateProperty || (eitherPerson && c.purposeSpecifiedInOrdinance))

#guard actPermitted { isSalariedFullTimeEmployee := true, actIsAdministration := true } = true
#guard actPermitted { isOtherAuthorizedPerson := true, actIsAdministration := true } = false
#guard actPermitted { isOtherAuthorizedPerson := true, actIsRemoval := true } = true
#guard actPermitted { isSalariedFullTimeEmployee := true, actIsRemoval := true } = true
#guard actPermitted { actIsRemoval := true } = false
#guard actPermitted { isOtherAuthorizedPerson := true, actIsEntryOnPrivateProperty := true, purposeSpecifiedInOrdinance := true } = true
#guard actPermitted { isOtherAuthorizedPerson := true, actIsEntryOnPrivateProperty := true } = false
#guard actPermitted { isSalariedFullTimeEmployee := true, actIsEntryOnPrivateProperty := true, purposeSpecifiedInOrdinance := true } = true
#guard actPermitted { actIsEntryOnPrivateProperty := true, purposeSpecifiedInOrdinance := true } = false
#guard actPermitted { isSalariedFullTimeEmployee := true } = false
#guard actPermitted {} = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- employee administers (P01): administration by salaried full-time employees
#guard (actPermitted {isSalariedFullTimeEmployee := true, actIsAdministration := true} == true)

-- other person administers (P01): administration reserved to employees
#guard (actPermitted {isOtherAuthorizedPerson := true, actIsAdministration := true} == false)

-- other person removes (P01): removal exception
#guard (actPermitted {isOtherAuthorizedPerson := true, actIsRemoval := true} == true)

-- employee removes (P01): removal by employees as part of administration; 'any other' person also allowed
#guard (actPermitted {isSalariedFullTimeEmployee := true, actIsRemoval := true} == true)

-- unauthorized person removes (P01): neither employee nor duly authorized
#guard (actPermitted {actIsRemoval := true} == false)

-- other person enters for purpose (P02): entry for specified purposes
#guard (actPermitted {isOtherAuthorizedPerson := true, actIsEntryOnPrivateProperty := true, purposeSpecifiedInOrdinance := true} == true)

-- other person enters without purpose (P02): entry only for specified purposes
#guard (actPermitted {isOtherAuthorizedPerson := true, actIsEntryOnPrivateProperty := true, purposeSpecifiedInOrdinance := false} == false)

-- unauthorized person enters (P02): not an authorized person
#guard (actPermitted {actIsEntryOnPrivateProperty := true, purposeSpecifiedInOrdinance := true} == false)

-- unauthorized person administers (P01): administration by employees only
#guard (actPermitted {actIsAdministration := true} == false)

-- employee who is also authorized administers (P01): is a salaried full-time employee
#guard (actPermitted {isSalariedFullTimeEmployee := true, isOtherAuthorizedPerson := true, actIsAdministration := true} == true)

-- both roles, entry for purpose (P02): authorized person entering for specified purpose
#guard (actPermitted {isSalariedFullTimeEmployee := true, isOtherAuthorizedPerson := true, actIsEntryOnPrivateProperty := true, purposeSpecifiedInOrdinance := true} == true)

-- unauthorized enters without purpose (P02): neither authorized nor proper purpose
#guard (actPermitted {actIsEntryOnPrivateProperty := true, purposeSpecifiedInOrdinance := false} == false)

end CaliforniaLaw.VEH.S22663
