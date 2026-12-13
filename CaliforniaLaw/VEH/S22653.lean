/-!
# Vehicle Code § 22653

Status: **passed**

## The law

Stats. 1985, Ch. 912, Sec. 3. In force from between 1985-01-01 and 1987-01-01 (exact day not in files).

**P01** (a) Any peace officer, as that term is defined in Chapter 4.5 (commencing with Section 830) of Title 3 of Part 2 of the Penal Code, other than an employee directing traffic or enforcing parking laws and regulations, may remove a vehicle from private property located within the territorial limits in which the officer is empowered to act, when a report has previously been made that the vehicle has been stolen or a complaint has been filed and a warrant thereon issued charging that the vehicle has been embezzled.

**P02** (b) Any peace officer, as that term is defined in Chapter 4.5
(commencing with Section 830) of Title 3 of Part 2 of the Penal Code, may, after a reasonable period of time, remove a vehicle from private property located within the territorial limits in which the officer is empowered to act, if the vehicle has been involved in, and left at the scene of, a traffic accident and no owner is available to grant permission to remove the vehicle.

**P03** This subdivision does not authorize the removal of a vehicle where the owner has been contacted and has refused to grant permission to remove the vehicle.

**P04** (c) Any peace officer, as that term is defined in Chapter 4.5 (commencing with Section 830) of Title 3 of Part 2 of the Penal Code, may, at the request of the property owner or person in lawful possession of any private property, remove a vehicle from private property located within the territorial limits in which the officer is empowered to act when an officer arrests any person driving or in control of a vehicle for
an alleged offense and the officer is, by this code or other law, required or authorized to take, and does take the person arrested before a magistrate without unnecessary delay.
-/

/-!
## Choices made where the text is open

- The "other than an employee directing traffic or enforcing parking laws" exclusion is applied to subdivision (a) only, as the header says; (b) and (c) say "any peace officer" without it.
- In (a), "a report ... stolen or a complaint ... and a warrant ... embezzled" is read as: stolen report, or (complaint and warrant) for embezzlement.
- In (b), "reasonable period of time" is taken as a given fact; what counts as reasonable is left to a court.
- In (c), "required or authorized to take, and does take" is read as needing both the authority and the actual taking before a magistrate without unnecessary delay.
- (b) P03 bars removal if the owner was contacted and refused; if an owner was contacted and neither granted nor refused, "no owner is available" is left as the given flag.
-/

/-!
## Points a checker marked as unclear or missing

- P04 says 'when an officer arrests'; the code uses officerArrestedDriver without requiring it to be the same officer who removes the vehicle, which matches 'an officer'.
- the traffic/parking-employee exclusion is applied only to (a), consistent with the text of (b) and (c).
-/

namespace CaliforniaLaw.VEH.S22653

/-- Facts about one removal of a vehicle from private property by an officer. -/
structure Case where
  /-- The remover is a peace officer as defined in Penal Code Ch. 4.5 (Section 830 et seq.) (P01, P02, P04). -/
  isPeaceOfficer : Bool := false
  /-- The remover is an employee directing traffic or enforcing parking laws; excluded from subdivision (a) only (P01). -/
  isTrafficOrParkingEmployee : Bool := false
  /-- The vehicle is on private property within the territorial limits in which the officer is empowered to act (P01, P02, P04). -/
  onPrivatePropertyWithinTerritory : Bool := false
  /-- A report has previously been made that the vehicle was stolen (P01). -/
  reportedStolen : Bool := false
  /-- A complaint was filed and a warrant issued charging that the vehicle was embezzled (P01). -/
  embezzlementComplaintAndWarrant : Bool := false
  /-- The vehicle was involved in a traffic accident and left at the scene (P02). -/
  involvedInAccidentAndLeftAtScene : Bool := false
  /-- No owner is available to grant permission to remove the vehicle (P02). -/
  noOwnerAvailable : Bool := false
  /-- A reasonable period of time has passed (P02). -/
  reasonableTimePassed : Bool := false
  /-- The owner has been contacted and has refused permission to remove the vehicle (P03). -/
  ownerContactedAndRefused : Bool := false
  /-- The property owner or person in lawful possession requested the removal (P04). -/
  propertyOwnerRequested : Bool := false
  /-- The officer arrested a person driving or in control of the vehicle for an alleged offense (P04). -/
  officerArrestedDriver : Bool := false
  /-- The officer is required or authorized by law to take the arrestee before a magistrate (P04). -/
  requiredOrAuthorizedToTakeBeforeMagistrate : Bool := false
  /-- The officer does take the arrestee before a magistrate without unnecessary delay (P04). -/
  tookBeforeMagistrateWithoutDelay : Bool := false
  deriving DecidableEq, Repr

/-- Helper: subdivision (a). -/
-- "(a) Any peace officer ..., other than an employee directing traffic or enforcing parking laws
-- and regulations, may remove a vehicle from private property located within the territorial limits
-- in which the officer is empowered to act, when a report has previously been made that the vehicle
-- has been stolen or a complaint has been filed and a warrant thereon issued charging that the
-- vehicle has been embezzled." Read: stolen report, OR (complaint AND warrant).
def subdivA (c : Case) : Bool :=
  c.isPeaceOfficer && !c.isTrafficOrParkingEmployee && c.onPrivatePropertyWithinTerritory
  && (c.reportedStolen || c.embezzlementComplaintAndWarrant)

/-- Helper: subdivision (b), including the owner-refusal limit in P03. -/
-- "(b) Any peace officer ... may, after a reasonable period of time, remove a vehicle from private
-- property ..., if the vehicle has been involved in, and left at the scene of, a traffic accident
-- and no owner is available to grant permission to remove the vehicle. This subdivision does not
-- authorize the removal of a vehicle where the owner has been contacted and has refused".
def subdivB (c : Case) : Bool :=
  c.isPeaceOfficer && c.onPrivatePropertyWithinTerritory
  && c.involvedInAccidentAndLeftAtScene && c.noOwnerAvailable && c.reasonableTimePassed
  && !c.ownerContactedAndRefused

/-- Helper: subdivision (c). -/
-- "(c) Any peace officer ... may, at the request of the property owner or person in lawful
-- possession of any private property, remove a vehicle from private property ... when an officer
-- arrests any person driving or in control of a vehicle for an alleged offense and the officer is,
-- by this code or other law, required or authorized to take, and does take the person arrested
-- before a magistrate without unnecessary delay."
def subdivC (c : Case) : Bool :=
  c.isPeaceOfficer && c.onPrivatePropertyWithinTerritory && c.propertyOwnerRequested
  && c.officerArrestedDriver && c.requiredOrAuthorizedToTakeBeforeMagistrate
  && c.tookBeforeMagistrateWithoutDelay

/-- Whether this section authorizes the officer to remove the vehicle from private property under subdivision (a), (b) or (c) (P01-P04). Does not cover removal from public property or other authority. -/
-- Any one subdivision suffices.
def mayRemove (c : Case) : Bool :=
  subdivA c || subdivB c || subdivC c

#guard mayRemove { isPeaceOfficer := true, onPrivatePropertyWithinTerritory := true, reportedStolen := true } = true
#guard mayRemove { isPeaceOfficer := true, onPrivatePropertyWithinTerritory := true, embezzlementComplaintAndWarrant := true } = true
#guard mayRemove { isPeaceOfficer := true, isTrafficOrParkingEmployee := true, onPrivatePropertyWithinTerritory := true, reportedStolen := true } = false
#guard mayRemove { isPeaceOfficer := true, onPrivatePropertyWithinTerritory := true } = false
#guard mayRemove { isPeaceOfficer := true, onPrivatePropertyWithinTerritory := true, involvedInAccidentAndLeftAtScene := true, noOwnerAvailable := true, reasonableTimePassed := true } = true
#guard mayRemove { isPeaceOfficer := true, onPrivatePropertyWithinTerritory := true, involvedInAccidentAndLeftAtScene := true, noOwnerAvailable := true, reasonableTimePassed := false } = false
#guard mayRemove { isPeaceOfficer := true, onPrivatePropertyWithinTerritory := true, involvedInAccidentAndLeftAtScene := true, noOwnerAvailable := true, reasonableTimePassed := true, ownerContactedAndRefused := true } = false
#guard mayRemove { isPeaceOfficer := true, onPrivatePropertyWithinTerritory := true, propertyOwnerRequested := true, officerArrestedDriver := true, requiredOrAuthorizedToTakeBeforeMagistrate := true, tookBeforeMagistrateWithoutDelay := true } = true
#guard mayRemove { isPeaceOfficer := true, onPrivatePropertyWithinTerritory := true, propertyOwnerRequested := false, officerArrestedDriver := true, requiredOrAuthorizedToTakeBeforeMagistrate := true, tookBeforeMagistrateWithoutDelay := true } = false
#guard mayRemove { isPeaceOfficer := false, onPrivatePropertyWithinTerritory := true, reportedStolen := true } = false
#guard mayRemove { isPeaceOfficer := true, isTrafficOrParkingEmployee := true, onPrivatePropertyWithinTerritory := true, involvedInAccidentAndLeftAtScene := true, noOwnerAvailable := true, reasonableTimePassed := true } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- (a) reported stolen (P01): peace officer, private property in territory, stolen report
#guard (mayRemove {isPeaceOfficer := true, onPrivatePropertyWithinTerritory := true, reportedStolen := true} == true)

-- (a) embezzlement warrant (P01): complaint filed and warrant issued for embezzlement
#guard (mayRemove {isPeaceOfficer := true, onPrivatePropertyWithinTerritory := true, embezzlementComplaintAndWarrant := true} == true)

-- (a) traffic/parking employee excluded (P01): subdivision (a) excludes employees directing traffic or enforcing parking
#guard (mayRemove {isPeaceOfficer := true, isTrafficOrParkingEmployee := true, onPrivatePropertyWithinTerritory := true, reportedStolen := true} == false)

-- (a) not a peace officer (P01): only peace officers
#guard (mayRemove {isPeaceOfficer := false, onPrivatePropertyWithinTerritory := true, reportedStolen := true} == false)

-- (a) outside territory (P01): property must be within officer's territorial limits
#guard (mayRemove {isPeaceOfficer := true, onPrivatePropertyWithinTerritory := false, reportedStolen := true} == false)

-- (b) accident, no owner, reasonable time (P02): all (b) conditions met
#guard (mayRemove {isPeaceOfficer := true, onPrivatePropertyWithinTerritory := true, involvedInAccidentAndLeftAtScene := true, noOwnerAvailable := true, reasonableTimePassed := true} == true)

-- (b) traffic employee peace officer allowed (P02): the traffic/parking exclusion is only in (a)
#guard (mayRemove {isPeaceOfficer := true, isTrafficOrParkingEmployee := true, onPrivatePropertyWithinTerritory := true, involvedInAccidentAndLeftAtScene := true, noOwnerAvailable := true, reasonableTimePassed := true} == true)

-- (b) reasonable time not passed (P02): only after a reasonable period of time
#guard (mayRemove {isPeaceOfficer := true, onPrivatePropertyWithinTerritory := true, involvedInAccidentAndLeftAtScene := true, noOwnerAvailable := true, reasonableTimePassed := false} == false)

-- (b) owner available (P02): requires no owner available to grant permission
#guard (mayRemove {isPeaceOfficer := true, onPrivatePropertyWithinTerritory := true, involvedInAccidentAndLeftAtScene := true, noOwnerAvailable := false, reasonableTimePassed := true} == false)

-- (b) owner contacted and refused (P02 P03): (b) does not authorize removal where owner contacted and refused
#guard (mayRemove {isPeaceOfficer := true, onPrivatePropertyWithinTerritory := true, involvedInAccidentAndLeftAtScene := true, noOwnerAvailable := true, reasonableTimePassed := true, ownerContactedAndRefused := true} == false)

-- (b) not accident vehicle (P02): vehicle must have been in an accident and left at the scene
#guard (mayRemove {isPeaceOfficer := true, onPrivatePropertyWithinTerritory := true, involvedInAccidentAndLeftAtScene := false, noOwnerAvailable := true, reasonableTimePassed := true} == false)

-- (a) stolen even though owner refused (P01 P03): P03 limits only subdivision (b)
#guard (mayRemove {isPeaceOfficer := true, onPrivatePropertyWithinTerritory := true, reportedStolen := true, ownerContactedAndRefused := true} == true)

-- (c) arrest, request, magistrate (P04): all (c) conditions met
#guard (mayRemove {isPeaceOfficer := true, onPrivatePropertyWithinTerritory := true, propertyOwnerRequested := true, officerArrestedDriver := true, requiredOrAuthorizedToTakeBeforeMagistrate := true, tookBeforeMagistrateWithoutDelay := true} == true)

-- (c) no property-owner request (P04): requires request of property owner or person in lawful possession
#guard (mayRemove {isPeaceOfficer := true, onPrivatePropertyWithinTerritory := true, propertyOwnerRequested := false, officerArrestedDriver := true, requiredOrAuthorizedToTakeBeforeMagistrate := true, tookBeforeMagistrateWithoutDelay := true} == false)

-- (c) did not take before magistrate (P04): officer must actually take the person before a magistrate
#guard (mayRemove {isPeaceOfficer := true, onPrivatePropertyWithinTerritory := true, propertyOwnerRequested := true, officerArrestedDriver := true, requiredOrAuthorizedToTakeBeforeMagistrate := true, tookBeforeMagistrateWithoutDelay := false} == false)

-- (c) not required or authorized (P04): must be required or authorized by law to take arrestee before magistrate
#guard (mayRemove {isPeaceOfficer := true, onPrivatePropertyWithinTerritory := true, propertyOwnerRequested := true, officerArrestedDriver := true, requiredOrAuthorizedToTakeBeforeMagistrate := false, tookBeforeMagistrateWithoutDelay := true} == false)

-- (c) no arrest (P04): requires arrest of person driving or in control
#guard (mayRemove {isPeaceOfficer := true, onPrivatePropertyWithinTerritory := true, propertyOwnerRequested := true, officerArrestedDriver := false, requiredOrAuthorizedToTakeBeforeMagistrate := true, tookBeforeMagistrateWithoutDelay := true} == false)

-- (c) traffic employee peace officer allowed (P04): exclusion only in (a)
#guard (mayRemove {isPeaceOfficer := true, isTrafficOrParkingEmployee := true, onPrivatePropertyWithinTerritory := true, propertyOwnerRequested := true, officerArrestedDriver := true, requiredOrAuthorizedToTakeBeforeMagistrate := true, tookBeforeMagistrateWithoutDelay := true} == true)

-- (c) outside territory (P04): private property must be within territorial limits
#guard (mayRemove {isPeaceOfficer := true, onPrivatePropertyWithinTerritory := false, propertyOwnerRequested := true, officerArrestedDriver := true, requiredOrAuthorizedToTakeBeforeMagistrate := true, tookBeforeMagistrateWithoutDelay := true} == false)

-- no ground at all (P01 P02 P04): no subdivision satisfied
#guard (mayRemove {isPeaceOfficer := true, onPrivatePropertyWithinTerritory := true} == false)

end CaliforniaLaw.VEH.S22653
