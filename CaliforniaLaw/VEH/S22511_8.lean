/-!
# Vehicle Code § 22511.8

Status: **passed**

## The law

Stats. 2009, Ch. 200, Sec. 14 (SB 734, 2009-10 session). In force from 2010-01-01.

**P01** (a) A local authority, by ordinance or resolution, and a person in lawful possession of an offstreet parking facility may designate stalls or spaces in an offstreet parking facility owned or operated by the local authority or person for the exclusive use of a vehicle that displays either a special license plate issued pursuant to Section 5007 or a distinguishing placard issued pursuant to Section 22511.55
or 22511.59.

**P02** The designation shall be made by posting a sign as described in paragraph (1), and by either of the markings described in paragraph (2) or (3):

**P03** (1) (A) By posting immediately adjacent to, and visible from, each stall or space, a sign consisting of a profile view of a wheelchair with occupant in white on a blue background.

**P04** (B) The sign shall also clearly and conspicuously state the following: “Minimum Fine $250.” This subparagraph applies only to signs for parking spaces constructed on or after July 1, 2008, and signs that are replaced on or after July 1, 2008, or as the State Architect deems necessary when renovations, structural repair, alterations, and additions occur to existing buildings and facilities on or after July 1, 2008.

**P05** (2) (A) By outlining or
painting the stall or space in blue and outlining on the ground in the stall or space in white or suitable contrasting color a profile view depicting a wheelchair with occupant.

**P06** (B) The loading and unloading area of the pavement adjacent to a parking stall or space designated for disabled persons or disabled veterans shall be marked by a border and hatched lines.

**P07** The border shall be painted blue and the hatched lines shall be painted a suitable contrasting color to the parking space.

**P08** Blue or white paint is preferred.

**P09** In addition, within the border the words “No Parking” shall be painted in white letters no less than 12 inches high.

**P10** This subparagraph applies only to parking spaces constructed on or after July 1, 2008, and painting that is done on or after July 1, 2008, or as the State Architect deems necessary when renovations, structural repair, alterations, and additions occur to existing buildings and facilities on or after July 1, 2008.

**P11** (3) By outlining a profile view of a wheelchair with occupant in white on a blue background, of the same dimensions as in paragraph (2).

**P12** The profile view shall be located so that it is visible to a traffic enforcement officer when a vehicle is properly parked in the space.

**P13** (b) The Department of General Services under the Division of the State Architect shall develop pursuant to Section 4450 of the Government Code, as appropriate, conforming regulations to ensure compliance with subparagraph (B) of paragraph (1) of subdivision (a) and subparagraph (B) of paragraph (2) of subdivision (a).

**P14** Initial regulations to implement these provisions shall be adopted as emergency regulations.

**P15** The adoption of these regulations shall be considered by the Department of General Services to be an emergency necessary for the immediate preservation of the public peace, health and safety, or general
welfare.

**P16** (c) If posted in accordance with subdivision (e) or (f), the owner or person in lawful possession of a privately owned or operated offstreet parking facility, after notifying the police or sheriff’s department, may cause the removal of a vehicle from a stall or space designated pursuant to subdivision (a) in the facility to the nearest public garage unless a special license plate issued pursuant to Section 5007 or distinguishing placard issued pursuant to Section 22511.55 or 22511.59 is displayed on the vehicle.

**P17** (d) If posted in accordance with subdivision (e), the local authority owning or operating an offstreet parking facility, after notifying the police or sheriff’s department, may cause the removal of a vehicle from a stall or space designated pursuant to subdivision (a) in the facility to the nearest public garage unless a special license plate issued pursuant to
Section 5007 or a distinguishing placard issued pursuant to Section 22511.55 or 22511.59 is displayed on the vehicle.

**P18** (e) Except as provided in Section 22511.9, the posting required for an offstreet parking facility owned or operated either privately or by a local authority shall consist of a sign not less than 17 by 22 inches in size with lettering not less than one inch in height which clearly and conspicuously states the following: “Unauthorized vehicles parked in designated accessible spaces not displaying distinguishing placards or special license plates issued for persons with disabilities will be towed away at the owner’s expense.

**P19** Towed vehicles may be reclaimed at:
or by telephoning
|
(Address)
|
.”
|
(Telephone number of local law enforcement agency)
|
The sign shall be posted in either of the following locations:

**P20** (1) Immediately adjacent to, and visible from, the stall or space.

**P21** (2) In a conspicuous place at each entrance to the offstreet parking facility.

**P22** (f) If the parking facility is privately owned and public parking is prohibited by the posting of a sign meeting the requirements of paragraph (1) of subdivision (a) of Section 22658, the requirements of subdivision (c) may be met by the posting of a sign immediately adjacent to, and visible from, each stall or space indicating that a vehicle not meeting the requirements of subdivision (a) will be removed at the owner’s expense and containing the telephone number of the local traffic law enforcement agency.

**P23** (g) This section does not restrict the privilege granted to disabled persons and disabled veterans by Section 22511.5.
-/

/-!
## Choices made where the text is open

- Section 22511.9 is not in the files. When the exception flag is true I treat the (e) posting requirement as met. Should it instead be treated as unmet, or depend on what 22511.9 says?
- Subdivision (c) says "(e) or (f)" while the Case has separate (e) and (f) flags; I read (f) as an alternative only for private facilities, and (d) for local authorities only allows (e).
- The sign under (e) is read as needing size, text AND a permitted place; the header collapses the wording into signTextOk.
- Removal is allowed only if the stall was designated, police were notified, and no plate or placard is displayed; whether a displayed plate is valid is not checked.
- The sign and marking design rules in (a) and (b) are not modelled; the header's stallDesignated flag is assumed to cover compliance with them.
- Any case where `exceptionSection22511_9` is true: the posting is then governed by Section 22511.9, whose content is not given, so whether removal is allowed cannot be decided from this section.
-/

/-!
## Points a checker marked as unclear or missing

- P18: '17 by 22 inches' size and 'not less than one inch' lettering are a single Bool, so neither orientation nor the exact boundaries can be tested.
- P18: the code treats the Section 22511.9 exception as fully satisfying the (e) posting requirement. What 22511.9 actually requires is not in the section.
- P01-P12: whether the stall was properly designated (sign plus marking (2) or (3), Minimum Fine wording, dates) is collapsed into the stallDesignated flag, so those designation rules are not checked.
-/

namespace CaliforniaLaw.VEH.S22511_8

/-- Who owns or operates the offstreet parking facility (P16, P17). -/
inductive Owner where
  /-- Privately owned or operated; subdivision (c) applies. -/
  | privateOwner
  /-- Owned or operated by a local authority; subdivision (d) applies. -/
  | localAuthority
  deriving DecidableEq, Repr

/-- Where the towing warning sign is posted (P20, P21). -/
inductive SignPlace where
  /-- Immediately adjacent to, and visible from, the stall or space. -/
  | adjacentToStall
  /-- In a conspicuous place at each entrance to the facility. -/
  | atEachEntrance
  /-- Anywhere else, or not posted. -/
  | elsewhere
  deriving DecidableEq, Repr

/-- Facts about a vehicle in a designated accessible stall. -/
structure Case where
  /-- Who owns or operates the facility (P16, P17). -/
  owner : Owner := .privateOwner
  /-- True if the stall was designated for disabled-plate/placard vehicles under subdivision (a) (P01). -/
  stallDesignated : Bool := true
  /-- True if the owner or authority notified the police or sheriff's department before removal (P16, P17). -/
  policeNotified : Bool := false
  /-- True if the vehicle displays a special license plate under Section 5007 or a placard under Section 22511.55 or 22511.59 (P16, P17). -/
  displaysPlateOrPlacard : Bool := false
  /-- True if the Section 22511.9 exception applies to the posting requirement (P18); the content of that section is not given here. -/
  exceptionSection22511_9 : Bool := false
  /-- True if the (e) sign is at least 17 by 22 inches with lettering at least one inch high (P18). -/
  signSizeOk : Bool := false
  /-- True if the (e) sign states the required towing wording, with reclaim address and the local law enforcement telephone number (P18, P19). -/
  signTextOk : Bool := false
  /-- Where the (e) sign is posted (P20, P21). -/
  signPlace : SignPlace := .elsewhere
  /-- True if the facility is private and public parking is prohibited by a sign meeting Section 22658(a)(1) (P22). -/
  publicParkingProhibitedBy22658Sign : Bool := false
  /-- True if a sign immediately adjacent to and visible from each stall says a non-conforming vehicle will be removed at the owner's expense and gives the local traffic law enforcement telephone number (P22). -/
  adjacentSignPerSubdivisionF : Bool := false
  deriving DecidableEq, Repr

/-- Helper: posting per subdivision (e). If the Section 22511.9 exception applies, the (e) requirement is treated as met (flagged in the open points above). -/
def postedPerE (c : Case) : Bool :=
  c.exceptionSection22511_9 ||
    (c.signSizeOk && c.signTextOk &&
      (match c.signPlace with
       | SignPlace.adjacentToStall => true
       | SignPlace.atEachEntrance => true
       | SignPlace.elsewhere => false))

/-- True if the owner or local authority may have the vehicle removed to the nearest public garage under subdivision (c) (private facility) or (d) (local authority facility). Does NOT cover the design of signs and markings in (a)-(b), fees, or Section 22511.5 privileges. -/
/- P16 (c): "If posted in accordance with subdivision (e) or (f), the owner or person in lawful possession of a privately owned or operated offstreet parking facility, after notifying the police or sheriff's department, may cause the removal of a vehicle from a stall or space designated pursuant to subdivision (a) in the facility to the nearest public garage unless a special license plate ... or distinguishing placard ... is displayed on the vehicle."
   P17 (d): "If posted in accordance with subdivision (e), the local authority owning or operating an offstreet parking facility, after notifying the police or sheriff's department, may cause the removal of a vehicle ..."
   P18 (e): "Except as provided in Section 22511.9, the posting ... shall consist of a sign not less than 17 by 22 inches in size with lettering not less than one inch in height which clearly and conspicuously states [the towing wording]" ; P20/P21: posted adjacent to the stall, or at each entrance.
   P22 (f): private facility with a Section 22658(a)(1) no-public-parking sign may instead post a sign adjacent to each stall. -/
def mayRemoveVehicle (c : Case) : Bool :=
  let posted :=
    match c.owner with
    | Owner.privateOwner =>
        postedPerE c || (c.publicParkingProhibitedBy22658Sign && c.adjacentSignPerSubdivisionF)
    | Owner.localAuthority => postedPerE c
  c.stallDesignated && c.policeNotified && !c.displaysPlateOrPlacard && posted

def okE : Case := { policeNotified := true, signSizeOk := true, signTextOk := true, signPlace := SignPlace.adjacentToStall }

#guard mayRemoveVehicle okE = true
#guard mayRemoveVehicle { okE with signPlace := SignPlace.atEachEntrance } = true
#guard mayRemoveVehicle { okE with signPlace := SignPlace.elsewhere } = false
#guard mayRemoveVehicle { okE with signSizeOk := false } = false
#guard mayRemoveVehicle { okE with signTextOk := false } = false
#guard mayRemoveVehicle { okE with policeNotified := false } = false
#guard mayRemoveVehicle { okE with displaysPlateOrPlacard := true } = false
#guard mayRemoveVehicle { okE with stallDesignated := false } = false
#guard mayRemoveVehicle { okE with owner := Owner.localAuthority } = true
#guard mayRemoveVehicle { okE with owner := Owner.localAuthority, signPlace := SignPlace.elsewhere, publicParkingProhibitedBy22658Sign := true, adjacentSignPerSubdivisionF := true } = false
#guard mayRemoveVehicle { okE with signPlace := SignPlace.elsewhere, publicParkingProhibitedBy22658Sign := true, adjacentSignPerSubdivisionF := true } = true
#guard mayRemoveVehicle { okE with signPlace := SignPlace.elsewhere, publicParkingProhibitedBy22658Sign := false, adjacentSignPerSubdivisionF := true } = false
#guard mayRemoveVehicle { okE with signPlace := SignPlace.elsewhere, exceptionSection22511_9 := true } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- private, (e) sign adjacent, all met (P16 P18 P20): posted per (e), police notified, no placard
#guard (mayRemoveVehicle {owner := .privateOwner, stallDesignated := true, policeNotified := true, displaysPlateOrPlacard := false, signSizeOk := true, signTextOk := true, signPlace := .adjacentToStall} == true)

-- private, (e) sign at each entrance (P16 P18 P21): entrance is an allowed location
#guard (mayRemoveVehicle {owner := .privateOwner, stallDesignated := true, policeNotified := true, signSizeOk := true, signTextOk := true, signPlace := .atEachEntrance} == true)

-- private, (e) sign elsewhere (P16 P18 P19): sign must be in one of the two locations
#guard (mayRemoveVehicle {owner := .privateOwner, stallDesignated := true, policeNotified := true, signSizeOk := true, signTextOk := true, signPlace := .elsewhere} == false)

-- private, sign too small (P16 P18): sign must be at least 17 by 22 inches with 1-inch lettering
#guard (mayRemoveVehicle {owner := .privateOwner, stallDesignated := true, policeNotified := true, signSizeOk := false, signTextOk := true, signPlace := .adjacentToStall} == false)

-- private, sign wording missing (P16 P18 P19): required wording missing
#guard (mayRemoveVehicle {owner := .privateOwner, stallDesignated := true, policeNotified := true, signSizeOk := true, signTextOk := false, signPlace := .adjacentToStall} == false)

-- private, police not notified (P16): removal only after notifying police or sheriff
#guard (mayRemoveVehicle {owner := .privateOwner, stallDesignated := true, policeNotified := false, signSizeOk := true, signTextOk := true, signPlace := .adjacentToStall} == false)

-- private, vehicle displays placard (P16): unless placard or plate displayed
#guard (mayRemoveVehicle {owner := .privateOwner, stallDesignated := true, policeNotified := true, displaysPlateOrPlacard := true, signSizeOk := true, signTextOk := true, signPlace := .adjacentToStall} == false)

-- private, stall not designated (P16): removal only from a stall designated under (a)
#guard (mayRemoveVehicle {owner := .privateOwner, stallDesignated := false, policeNotified := true, signSizeOk := true, signTextOk := true, signPlace := .adjacentToStall} == false)

-- private, posted per (f) only (P16 P22): (c) allows posting per (f)
#guard (mayRemoveVehicle {owner := .privateOwner, stallDesignated := true, policeNotified := true, publicParkingProhibitedBy22658Sign := true, adjacentSignPerSubdivisionF := true} == true)

-- private, (f) adjacent sign but no 22658 sign (P16 P22): (f) requires public parking prohibited by a 22658 sign
#guard (mayRemoveVehicle {owner := .privateOwner, stallDesignated := true, policeNotified := true, publicParkingProhibitedBy22658Sign := false, adjacentSignPerSubdivisionF := true} == false)

-- private, 22658 sign but no adjacent sign (P16 P22): (f) also requires a sign at each stall
#guard (mayRemoveVehicle {owner := .privateOwner, stallDesignated := true, policeNotified := true, publicParkingProhibitedBy22658Sign := true, adjacentSignPerSubdivisionF := false} == false)

-- private, (f) met but placard displayed (P16 P22): placard displayed
#guard (mayRemoveVehicle {owner := .privateOwner, stallDesignated := true, policeNotified := true, displaysPlateOrPlacard := true, publicParkingProhibitedBy22658Sign := true, adjacentSignPerSubdivisionF := true} == false)

-- local authority, (e) sign adjacent (P17 P18 P20): (d) with posting per (e)
#guard (mayRemoveVehicle {owner := .localAuthority, stallDesignated := true, policeNotified := true, signSizeOk := true, signTextOk := true, signPlace := .adjacentToStall} == true)

-- local authority, (e) sign at entrance (P17 P21): entrance is an allowed location
#guard (mayRemoveVehicle {owner := .localAuthority, stallDesignated := true, policeNotified := true, signSizeOk := true, signTextOk := true, signPlace := .atEachEntrance} == true)

-- local authority, (f)-style posting only (P17 P22): (d) allows only posting per (e)
#guard (mayRemoveVehicle {owner := .localAuthority, stallDesignated := true, policeNotified := true, publicParkingProhibitedBy22658Sign := true, adjacentSignPerSubdivisionF := true} == false)

-- local authority, police not notified (P17): must notify police first
#guard (mayRemoveVehicle {owner := .localAuthority, stallDesignated := true, policeNotified := false, signSizeOk := true, signTextOk := true, signPlace := .adjacentToStall} == false)

-- local authority, placard displayed (P17): placard displayed
#guard (mayRemoveVehicle {owner := .localAuthority, stallDesignated := true, policeNotified := true, displaysPlateOrPlacard := true, signSizeOk := true, signTextOk := true, signPlace := .adjacentToStall} == false)

-- local authority, sign elsewhere (P17 P19): not in an allowed location
#guard (mayRemoveVehicle {owner := .localAuthority, stallDesignated := true, policeNotified := true, signSizeOk := true, signTextOk := true, signPlace := .elsewhere} == false)

end CaliforniaLaw.VEH.S22511_8
