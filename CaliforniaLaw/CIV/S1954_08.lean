/-!
# Civil Code § 1954.08

Status: **passed**

## The law

Stats. 2024, Ch. 209, Sec. 1 (AB 2835, 2023-24 session). In force from 2025-01-01.

**P01** For the purposes of this chapter, the following definitions apply:

**P02** (a) “Harm-reduction” means a set of strategies, policies, and practices aimed at mitigating the negative social and physical consequences associated with various human behaviors, including, but not limited to, substance use, and that do not rely on punitive measures to gain program compliance.

**P03** (b) “Motel or hotel” means any hotel, motel, bed and breakfast inn, or other similar transient lodging establishment.

**P04** (c) “Self-exit” means when a shelter program participant voluntarily leaves a shelter program, including for a reason unknown to the shelter program operator, and does not return to the
site or make reasonable contact with the shelter program operator within 72 hours of leaving.

**P05** The shelter program operator shall contact hospitals, jails, and any other relevant sites to make a good faith effort to determine the location of the individual and if their exit from the program was voluntary.

**P06** (d) “Shelter program” means a city-, county-, continuum of care-, state-, or federally funded shelter, interim housing, motel voucher, or emergency shelter program in which the city, county, continuum of care, state, or federal governmental entity retains an oversight and accountability role in ensuring compliance with program regulations and proper program administration.

**P07** (e) “Shelter program administrator” means a city, county, or continuum of care entity that retains an oversight role in ensuring compliance with program regulations and proper program administration.

**P08** (f) “Shelter program operator” means a service provider agency that is contracting with a shelter program administrator to carry out the operations of the shelter program.

**P09** A “shelter program operator” may include community-based service providers as well as public government agencies carrying out program operations.

**P10** (g) “Shelter program participant” means an occupant of a motel, hotel, or other shelter site whose occupancy is solely due to their participation in a shelter program.

**P11** (h) “Trauma-informed” means a set of practices that promote safety, empowerment, and healing in recognition that program participants may have experienced trauma that informs their experiences and responses.
-/

/-!
## Choices made where the text is open

- P04: a return or contact exactly at 72 hours is counted as within the period, as the header says. Confirm.
- P04: what counts as "reasonable contact" is a judgment; the header gives only the hours until contact.
- P06/P08: the header has no fact for whether the service provider contracts with a shelter program administrator; that is left out of the participant test.
- P06 and P10: the participant test requires both the funding type and government oversight, read as "and".
-/

/-!
## Points a checker marked as unclear or missing

- In P04, 'within 72 hours' is read inclusively: a return or contact at exactly 72 hours defeats self-exit. That is a fair reading.
- isSelfExit does not require the person to have been a shelter program participant, although P04 speaks of a 'shelter program participant'. Callers presumably apply it only to participants.
- The operator's good-faith search duty in P05, and the definitions in P02, P03, P07, P08, P09 and P11, are not modeled.
-/

namespace CaliforniaLaw.CIV.S1954_08

/-- Facts about a person who left, or occupies, a shelter site (CIV 1954.08). -/
structure Case where
  /-- P04: the participant left the shelter program voluntarily (including for a reason unknown to the operator). -/
  leftVoluntarily : Bool := false
  /-- P04: hours after leaving until the person returned to the site or made reasonable contact with the operator; `none` if they never did. -/
  hoursUntilReturnOrContact : Option Nat := none
  /-- P10: the person occupies a motel, hotel, or other shelter site. -/
  occupiesMotelHotelOrShelterSite : Bool := false
  /-- P10: the occupancy is solely due to their participation in a shelter program. -/
  occupancySolelyDueToShelterProgram : Bool := false
  /-- P06: the program is city-, county-, continuum of care-, state-, or federally funded shelter, interim housing, motel voucher, or emergency shelter program. -/
  governmentFundedShelterType : Bool := false
  /-- P06: the funding government entity retains an oversight and accountability role in ensuring compliance and proper administration. -/
  governmentRetainsOversight : Bool := false
  deriving DecidableEq, Repr

/-- True if the person is a "self-exit" (P04): left voluntarily and did not return or make reasonable contact within 72 hours (a return or contact exactly at 72 hours counts as within). Does NOT cover the operator's duty to contact hospitals and jails (P05). -/
/- P04: "when a shelter program participant voluntarily leaves a shelter program, including for a reason unknown to the shelter program operator, and does not return to the site or make reasonable contact with the shelter program operator within 72 hours of leaving." -/
def isSelfExit (c : Case) : Bool :=
  c.leftVoluntarily
    && (match c.hoursUntilReturnOrContact with
        | none => true
        | some h => decide (72 < h))

/-- True if the person is a "shelter program participant" (P10): an occupant of a motel, hotel, or other shelter site whose occupancy is solely due to participation in a shelter program, as defined in P06. -/
/- P10: "an occupant of a motel, hotel, or other shelter site whose occupancy is solely due to their participation in a shelter program."
   P06: the program is government funded and the government entity "retains an oversight and accountability role". -/
def isShelterProgramParticipant (c : Case) : Bool :=
  c.occupiesMotelHotelOrShelterSite && c.occupancySolelyDueToShelterProgram
    && c.governmentFundedShelterType && c.governmentRetainsOversight

#guard isSelfExit {} == false
#guard isSelfExit { leftVoluntarily := true } == true
#guard isSelfExit { leftVoluntarily := true, hoursUntilReturnOrContact := some 72 } == false
#guard isSelfExit { leftVoluntarily := true, hoursUntilReturnOrContact := some 73 } == true
#guard isSelfExit { leftVoluntarily := true, hoursUntilReturnOrContact := some 71 } == false
#guard isSelfExit { leftVoluntarily := true, hoursUntilReturnOrContact := some 0 } == false
#guard isSelfExit { hoursUntilReturnOrContact := some 100 } == false
#guard isShelterProgramParticipant {} == false
#guard isShelterProgramParticipant { occupiesMotelHotelOrShelterSite := true, occupancySolelyDueToShelterProgram := true, governmentFundedShelterType := true, governmentRetainsOversight := true } == true
#guard isShelterProgramParticipant { occupiesMotelHotelOrShelterSite := true, occupancySolelyDueToShelterProgram := false, governmentFundedShelterType := true, governmentRetainsOversight := true } == false
#guard isShelterProgramParticipant { occupiesMotelHotelOrShelterSite := true, occupancySolelyDueToShelterProgram := true, governmentFundedShelterType := false, governmentRetainsOversight := true } == false
#guard isShelterProgramParticipant { occupiesMotelHotelOrShelterSite := true, occupancySolelyDueToShelterProgram := true, governmentFundedShelterType := true, governmentRetainsOversight := false } == false
#guard isShelterProgramParticipant { occupiesMotelHotelOrShelterSite := false, occupancySolelyDueToShelterProgram := true, governmentFundedShelterType := true, governmentRetainsOversight := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- left voluntarily, never returned (P04): no return or contact
#guard (isSelfExit {leftVoluntarily := true, hoursUntilReturnOrContact := none} == true)

-- contact at 71 hours (P04): within 72 hours
#guard (isSelfExit {leftVoluntarily := true, hoursUntilReturnOrContact := some 71} == false)

-- contact at 72 hours (P04): exactly 72 is within
#guard (isSelfExit {leftVoluntarily := true, hoursUntilReturnOrContact := some 72} == false)

-- contact at 73 hours (P04): after 72 hours
#guard (isSelfExit {leftVoluntarily := true, hoursUntilReturnOrContact := some 73} == true)

-- returned immediately (P04): returned
#guard (isSelfExit {leftVoluntarily := true, hoursUntilReturnOrContact := some 0} == false)

-- involuntary, never returned (P04): must leave voluntarily
#guard (isSelfExit {leftVoluntarily := false, hoursUntilReturnOrContact := none} == false)

-- involuntary, back at 100 hours (P04): must leave voluntarily
#guard (isSelfExit {leftVoluntarily := false, hoursUntilReturnOrContact := some 100} == false)

-- full participant (P06 P10): all elements met
#guard (isShelterProgramParticipant {occupiesMotelHotelOrShelterSite := true, occupancySolelyDueToShelterProgram := true, governmentFundedShelterType := true, governmentRetainsOversight := true} == true)

-- not an occupant (P10): must occupy a site
#guard (isShelterProgramParticipant {occupancySolelyDueToShelterProgram := true, governmentFundedShelterType := true, governmentRetainsOversight := true} == false)

-- occupancy not solely due to program (P10): solely due to program required
#guard (isShelterProgramParticipant {occupiesMotelHotelOrShelterSite := true, governmentFundedShelterType := true, governmentRetainsOversight := true} == false)

-- program not government funded type (P06 P10): not a shelter program
#guard (isShelterProgramParticipant {occupiesMotelHotelOrShelterSite := true, occupancySolelyDueToShelterProgram := true, governmentRetainsOversight := true} == false)

-- government retains no oversight (P06 P10): oversight role required
#guard (isShelterProgramParticipant {occupiesMotelHotelOrShelterSite := true, occupancySolelyDueToShelterProgram := true, governmentFundedShelterType := true} == false)

-- nothing (P10): no elements
#guard (isShelterProgramParticipant {} == false)

end CaliforniaLaw.CIV.S1954_08
