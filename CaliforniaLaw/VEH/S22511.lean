/-!
# Vehicle Code § 22511

Status: **passed**

## The law

Stats. 2017, Ch. 635, Sec. 1 (AB 1452, 2017-18 session). In force from 2018-01-01.

**P01** (a) (1) A local authority, by ordinance or resolution, and a person in lawful possession of an offstreet parking facility may designate stalls or spaces in an offstreet parking facility owned or operated by that local authority or person for the exclusive purpose of charging and parking a vehicle that is connected for electric charging purposes.

**P02** (2) A local authority, by ordinance or resolution, may designate stalls or spaces on a public street within its jurisdiction for the exclusive purpose of charging and parking a vehicle that is connected for electric charging purposes.

**P03** (b) If posted in accordance with
subdivision (d) or (e), the owner or person in lawful possession of a privately owned or operated offstreet parking facility, after notifying the police or sheriff’s department, may cause the removal of a vehicle from a stall or space designated pursuant to subdivision (a) in the facility to the nearest public garage if the vehicle is not connected for electric charging purposes.

**P04** (c) (1) If posted in accordance with paragraph (1) of subdivision (d), the local authority owning or operating an offstreet parking facility, after notifying the police or sheriff’s department, may cause the removal of a vehicle from a stall or space designated pursuant to paragraph (1) of subdivision (a) in the facility to the nearest garage, as defined in Section 340, that is owned, leased, or approved for use by a public agency if the vehicle
is not connected for electric charging purposes.

**P05** (2) If posted in accordance with paragraph (2) of subdivision (d), the local authority, after notifying the police or sheriff’s department, may cause the removal of a vehicle from a stall or space designated pursuant to paragraph (2) of subdivision (a) to the nearest garage, as defined in Section 340, that is owned, leased, or approved for use by a public agency if the vehicle is not connected for electric charging purposes.

**P06** (d) (1) The posting required for an offstreet parking facility owned or operated either privately or by a local authority shall consist of a sign not less than 17 by 22 inches in size with lettering not less than one inch in height that clearly and conspicuously states the following:
“Unauthorized vehicles not connected for electric charging purposes will be towed away at owner’s expense.

**P07** Towed vehicles may be reclaimed at
or by telephoning
|
(Address)
|
.”
|
(Telephone number of local law enforcement agency)
|
The sign shall be posted in either of the following locations:

**P08** (A) Immediately adjacent to, and visible
from, the stall or space.

**P09** (B) In a conspicuous place at each entrance to the offstreet parking facility.

**P10** (2) The posting required for stalls or spaces on a public street designated pursuant to paragraph (2) of subdivision (a) shall follow the California Manual of Uniform Traffic Control Devices.

**P11** (e) If the parking facility is privately owned and public parking is prohibited by the posting of a sign meeting the requirements of paragraph (1) of subdivision (a) of Section 22658, the requirements of
subdivision (b) may be met by the posting of a sign immediately adjacent to, and visible from, each stall or space indicating that a vehicle not meeting the requirements of subdivision (a) will be removed at the owner’s expense and containing the telephone number of the local traffic law enforcement agency.

**P12** (f) This section does not interfere with existing law governing the ability of local authorities to adopt ordinances related to parking programs within their jurisdiction, such as programs that provide free parking in metered areas or municipal garages for electric vehicles.
-/

/-!
## Choices made where the text is open

- Subdivision (b) lets the private owner remove a vehicle "if posted in accordance with (d) or (e)". I allowed either sign for private facilities. For a local-authority offstreet facility only the (d)(1) sign counts, as (c)(1) says.
- (b) says the vehicle is removed from a stall designated under (a) generally; I used the `designated` fact as covering the stall's valid designation for each place type.
- For private facilities, (e) applies only if public parking is prohibited by a 22658(a)(1) sign. The header folds that into privateAlternativeSignPosted; I trusted it.
- The (d)(1) sign location is "adjacent to the stall" or "at each entrance"; the header folds both into one fact.
- Public street stalls: the section has no private-owner removal right there; only the local authority. The Case has no field for who is removing, so I assumed the actor matches the place.
-/

/-!
## Points a checker marked as unclear or missing

- P03 lets private facilities be posted per 'subdivision (d)', and the code accepts only the (d)(1) sign or the (e) alternative. (d)(2) concerns public-street stalls only, so excluding it for private offstreet facilities is a fair reading.
- The sign size and lettering thresholds in P06 (17x22 inches, 1 inch) are collapsed into the boolean standardSignPosted. Boundary values therefore depend on how that fact is filled in.
-/

namespace CaliforniaLaw.VEH.S22511

/-- Kind of parking place where an electric-charging stall is designated. -/
inductive Place where
  /-- Offstreet parking facility privately owned or operated. P01, P03 -/
  | privateOffstreet
  /-- Offstreet parking facility owned or operated by a local authority. P01, P04 -/
  | publicOffstreet
  /-- Stall on a public street. P02, P05 -/
  | publicStreet
  deriving DecidableEq, Repr

/-- Facts about one vehicle in a designated electric-charging stall (VEH 22511). -/
structure Case where
  /-- Where the stall is. P01-P05 -/
  place : Place := Place.privateOffstreet
  /-- The stall was validly designated for charging and parking (by ordinance/resolution, or by the person in lawful possession for private facilities). P01, P02 -/
  designated : Bool := false
  /-- The vehicle is connected for electric charging purposes. P03 -/
  vehicleConnected : Bool := false
  /-- The police or sheriff's department was notified before removal. P03-P05 -/
  policeNotified : Bool := false
  /-- For offstreet facilities: a sign meeting subdivision (d)(1) (at least 17 by 22 inches, lettering at least one inch, required text) is posted adjacent to the stall or at each entrance. P06-P09 -/
  standardSignPosted : Bool := false
  /-- For a private facility: public parking is prohibited by a sign meeting Section 22658(a)(1) AND a sign adjacent to and visible from each stall says non-conforming vehicles will be removed at owner's expense with the local traffic law enforcement telephone number. P11 -/
  privateAlternativeSignPosted : Bool := false
  /-- For a public street stall: posting follows the California Manual of Uniform Traffic Control Devices. P10 -/
  streetPostingFollowsManual : Bool := false
  deriving DecidableEq, Repr

/-- True if the owner/person in possession/local authority may have the vehicle removed under this section. It does NOT cover where the vehicle must be taken beyond the section, fees, or other removal law. -/
/- P03: "If posted in accordance with subdivision (d) or (e), the owner or person in lawful possession of a privately owned or operated offstreet parking facility, after notifying the police or sheriff's department, may cause the removal of a vehicle ... if the vehicle is not connected for electric charging purposes."
   P04: "(c)(1) If posted in accordance with paragraph (1) of subdivision (d), the local authority owning or operating an offstreet parking facility, after notifying the police or sheriff's department, may cause the removal ..."
   P05: "(2) If posted in accordance with paragraph (2) of subdivision (d), the local authority, after notifying ... may cause the removal ..."
   P11: alternative private sign under (e) may satisfy (b). -/
def mayRemove (c : Case) : Bool :=
  c.designated && !c.vehicleConnected && c.policeNotified &&
    (match c.place with
     | Place.privateOffstreet => c.standardSignPosted || c.privateAlternativeSignPosted
     | Place.publicOffstreet => c.standardSignPosted
     | Place.publicStreet => c.streetPostingFollowsManual)

#guard mayRemove { designated := true, policeNotified := true, standardSignPosted := true } == true
#guard mayRemove { designated := true, policeNotified := true, privateAlternativeSignPosted := true } == true
#guard mayRemove { designated := true, policeNotified := true } == false
#guard mayRemove { designated := true, policeNotified := true, standardSignPosted := true, vehicleConnected := true } == false
#guard mayRemove { designated := true, standardSignPosted := true } == false
#guard mayRemove { policeNotified := true, standardSignPosted := true } == false
#guard mayRemove { place := Place.publicOffstreet, designated := true, policeNotified := true, standardSignPosted := true } == true
#guard mayRemove { place := Place.publicOffstreet, designated := true, policeNotified := true, privateAlternativeSignPosted := true } == false
#guard mayRemove { place := Place.publicStreet, designated := true, policeNotified := true, streetPostingFollowsManual := true } == true
#guard mayRemove { place := Place.publicStreet, designated := true, policeNotified := true, standardSignPosted := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- private, all conditions, standard sign (P01 P03 P06): posted per (d), notified, not connected
#guard (mayRemove {designated := true, policeNotified := true, standardSignPosted := true} == true)

-- private, alternative sign (P03 P11): posted per (e)
#guard (mayRemove {designated := true, policeNotified := true, privateAlternativeSignPosted := true} == true)

-- private, connected (P03): only unconnected vehicles
#guard (mayRemove {designated := true, policeNotified := true, standardSignPosted := true, vehicleConnected := true} == false)

-- private, no notice to police (P03): must notify police or sheriff
#guard (mayRemove {designated := true, standardSignPosted := true} == false)

-- private, no sign (P03): must be posted per (d) or (e)
#guard (mayRemove {designated := true, policeNotified := true} == false)

-- private, not designated (P01 P03): stall must be designated under (a)
#guard (mayRemove {policeNotified := true, standardSignPosted := true} == false)

-- private, only manual posting (P03 P10): manual posting is for street stalls
#guard (mayRemove {designated := true, policeNotified := true, streetPostingFollowsManual := true} == false)

-- public offstreet, standard sign (P04 P06): posted per (d)(1)
#guard (mayRemove {place := Place.publicOffstreet, designated := true, policeNotified := true, standardSignPosted := true} == true)

-- public offstreet, alternative sign only (P04 P11): (e) applies only to private facilities
#guard (mayRemove {place := Place.publicOffstreet, designated := true, policeNotified := true, privateAlternativeSignPosted := true} == false)

-- public offstreet, connected (P04): connected vehicle
#guard (mayRemove {place := Place.publicOffstreet, designated := true, policeNotified := true, standardSignPosted := true, vehicleConnected := true} == false)

-- public offstreet, no notice (P04): must notify
#guard (mayRemove {place := Place.publicOffstreet, designated := true, standardSignPosted := true} == false)

-- street, manual posting (P02 P05 P10): posted per (d)(2)
#guard (mayRemove {place := Place.publicStreet, designated := true, policeNotified := true, streetPostingFollowsManual := true} == true)

-- street, standard sign only (P05 P10): street posting must follow the Manual
#guard (mayRemove {place := Place.publicStreet, designated := true, policeNotified := true, standardSignPosted := true} == false)

-- street, connected (P05): connected vehicle
#guard (mayRemove {place := Place.publicStreet, designated := true, policeNotified := true, streetPostingFollowsManual := true, vehicleConnected := true} == false)

-- street, no notice (P05): must notify
#guard (mayRemove {place := Place.publicStreet, designated := true, streetPostingFollowsManual := true} == false)

-- street, not designated (P02 P05): not designated
#guard (mayRemove {place := Place.publicStreet, policeNotified := true, streetPostingFollowsManual := true} == false)

end CaliforniaLaw.VEH.S22511
