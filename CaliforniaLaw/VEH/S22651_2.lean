/-!
# Vehicle Code § 22651.2

Status: **passed**

## The law

Stats. 1997, Ch. 17, Sec. 144 (SB 947, 1997-98 session). In force from 1998-01-01.

**P01** (a) Any peace officer, as defined in Chapter 4.5 (commencing with Section 830) of Title 3 of Part 2 of the Penal Code, or any regularly employed and salaried employee, who is engaged in directing traffic or enforcing parking laws and regulations of a city, county, or jurisdiction of a state agency in which a vehicle is located, may remove a vehicle located within the territorial limits in which the officer or employee may act when the vehicle is found upon a highway or any public lands, and if all of the following requirements are
satisfied:

**P02** (1) Because of the size and placement of signs or placards on the vehicle, it appears that the primary purpose of parking the vehicle at that location is to advertise to the public an event or function on private property or on public property hired for a private event or function to which the public is invited.

**P03** (2) The vehicle is known to have been previously issued a notice of parking violation that was accompanied by a notice warning that an additional parking violation may result in the impoundment of the vehicle.

**P04** (3) The registered owner of the vehicle has been mailed a notice advising of the existence of the parking violation and that an additional violation may result in the impoundment of the vehicle.

**P05** (b) Subdivision (a) does not
apply to a vehicle bearing any sign or placard advertising any business or enterprise carried on by or through the use of that vehicle.

**P06** (c) Section 22852 applies to the removal of any vehicle pursuant to this section.
-/

/-!
## Choices made where the text is open

- P02: "appears" that the primary purpose is advertising is an objective or officer-judgment matter; the header takes it as a given fact. Who decides is left open.
- P03: "known to have been" issued a prior notice: whose knowledge counts is not stated; modelled as a plain fact.
- P01: "any public lands" and the territorial limits of a given officer depend on other law; modelled as given facts.
-/

namespace CaliforniaLaw.VEH.S22651_2

/-- Facts about a parked vehicle and the official removing it. -/
structure Case where
  /-- The remover is a peace officer (Penal Code ch. 4.5) or a regularly employed salaried employee engaged in directing traffic or enforcing parking laws (P01). -/
  removerQualifies : Bool := true
  /-- The vehicle is within the territorial limits in which the officer/employee may act (P01). -/
  withinTerritory : Bool := true
  /-- The vehicle is on a highway or public lands (P01). -/
  onHighwayOrPublicLands : Bool := true
  /-- Because of size and placement of signs/placards, the primary purpose of parking appears to be advertising to the public an event or function on private property or public property hired for a private event, to which the public is invited (P02). -/
  appearsToAdvertiseEvent : Bool := false
  /-- The vehicle is known to have previously been issued a notice of parking violation accompanied by a warning that another violation may result in impoundment (P03). -/
  priorNoticeWithWarning : Bool := false
  /-- The registered owner has been mailed a notice of the violation and that another violation may result in impoundment (P04). -/
  ownerMailedNotice : Bool := false
  /-- The vehicle bears a sign or placard advertising a business or enterprise carried on by or through use of that vehicle (P05). -/
  advertisesOwnBusiness : Bool := false
  deriving DecidableEq, Repr

/-- Whether the vehicle may be removed under this section (true = yes). Does NOT cover the procedures of Section 22852 (P06). -/
-- P01: "Any peace officer ... or any regularly employed and salaried employee, who is engaged in
-- directing traffic or enforcing parking laws ... may remove a vehicle located within the
-- territorial limits in which the officer or employee may act when the vehicle is found upon a
-- highway or any public lands, and if all of the following requirements are satisfied:"
-- P02: "(1) Because of the size and placement of signs or placards on the vehicle, it appears
-- that the primary purpose of parking the vehicle at that location is to advertise ..."
-- P03: "(2) The vehicle is known to have been previously issued a notice of parking violation
-- that was accompanied by a notice warning ..."
-- P04: "(3) The registered owner of the vehicle has been mailed a notice ..."
-- P05: "(b) Subdivision (a) does not apply to a vehicle bearing any sign or placard advertising any
-- business or enterprise carried on by or through the use of that vehicle."
def mayRemove (c : Case) : Bool :=
  c.removerQualifies && c.withinTerritory && c.onHighwayOrPublicLands
    && c.appearsToAdvertiseEvent && c.priorNoticeWithWarning && c.ownerMailedNotice
    && !c.advertisesOwnBusiness

#guard mayRemove {} = false
#guard mayRemove { appearsToAdvertiseEvent := true, priorNoticeWithWarning := true, ownerMailedNotice := true } = true
#guard mayRemove { appearsToAdvertiseEvent := true, priorNoticeWithWarning := true } = false
#guard mayRemove { appearsToAdvertiseEvent := true, ownerMailedNotice := true } = false
#guard mayRemove { priorNoticeWithWarning := true, ownerMailedNotice := true } = false
#guard mayRemove { appearsToAdvertiseEvent := true, priorNoticeWithWarning := true, ownerMailedNotice := true, advertisesOwnBusiness := true } = false
#guard mayRemove { removerQualifies := false, appearsToAdvertiseEvent := true, priorNoticeWithWarning := true, ownerMailedNotice := true } = false
#guard mayRemove { withinTerritory := false, appearsToAdvertiseEvent := true, priorNoticeWithWarning := true, ownerMailedNotice := true } = false
#guard mayRemove { onHighwayOrPublicLands := false, appearsToAdvertiseEvent := true, priorNoticeWithWarning := true, ownerMailedNotice := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all requirements met (P01 P02 P03 P04): qualified remover, on highway in territory, all three requirements satisfied
#guard (mayRemove {appearsToAdvertiseEvent := true, priorNoticeWithWarning := true, ownerMailedNotice := true} == true)

-- defaults, nothing satisfied (P01): none of the three requirements met
#guard (mayRemove {} == false)

-- no event advertising (P02): requirement (1) missing
#guard (mayRemove {priorNoticeWithWarning := true, ownerMailedNotice := true} == false)

-- no prior notice with warning (P03): requirement (2) missing
#guard (mayRemove {appearsToAdvertiseEvent := true, ownerMailedNotice := true} == false)

-- owner not mailed notice (P04): requirement (3) missing
#guard (mayRemove {appearsToAdvertiseEvent := true, priorNoticeWithWarning := true} == false)

-- only advertising (P02 P03 P04): all of the requirements needed
#guard (mayRemove {appearsToAdvertiseEvent := true} == false)

-- advertises own business (P05): subdivision (a) does not apply to vehicle advertising business carried on through it
#guard (mayRemove {appearsToAdvertiseEvent := true, priorNoticeWithWarning := true, ownerMailedNotice := true, advertisesOwnBusiness := true} == false)

-- own business only (P05): exception and no requirements
#guard (mayRemove {advertisesOwnBusiness := true} == false)

-- remover not qualified (P01): must be peace officer or traffic/parking employee
#guard (mayRemove {removerQualifies := false, appearsToAdvertiseEvent := true, priorNoticeWithWarning := true, ownerMailedNotice := true} == false)

-- outside territory (P01): must be within territorial limits
#guard (mayRemove {withinTerritory := false, appearsToAdvertiseEvent := true, priorNoticeWithWarning := true, ownerMailedNotice := true} == false)

-- not on highway or public lands (P01): must be found on highway or public lands
#guard (mayRemove {onHighwayOrPublicLands := false, appearsToAdvertiseEvent := true, priorNoticeWithWarning := true, ownerMailedNotice := true} == false)

-- all fields explicit (P01 P02 P03 P04 P05): everything satisfied, no exception
#guard (mayRemove {removerQualifies := true, withinTerritory := true, onHighwayOrPublicLands := true, appearsToAdvertiseEvent := true, priorNoticeWithWarning := true, ownerMailedNotice := true, advertisesOwnBusiness := false} == true)

end CaliforniaLaw.VEH.S22651_2
