/-!
# Vehicle Code § 21057

Status: **passed**

## The law

Stats. 1971, Ch. 131. In force from between 1971-01-01 and 1973-01-01 (exact day not in files).

**P01** Every police and traffic officer is hereby expressly prohibited from using a siren or driving at an illegal speed when serving as an escort of any vehicle, except when the escort or conveyance is furnished for the preservation of life or when expediting movements of supplies and personnel for any federal, state, or local governmental agency during a national emergency, or state of war emergency, or state of emergency, or local emergency as defined in Section 8558 of the Government Code.
-/

/-!
## Choices made where the text is open

- "During a national emergency, or state of war emergency, ..." is read as qualifying only the "expediting supplies and personnel" exception, not the "preservation of life" exception. Please confirm.
- The prohibition is on using a siren OR driving at an illegal speed; the function gives one answer for both (they are prohibited together and excepted together).
-/

/-!
## Points a checker marked as unclear or missing

- 'supplies and personnel'. The single flag expeditingGovernmentSuppliesOrPersonnel does not separate expediting supplies only from expediting both. The text could be read as requiring both.
- the 'as defined in Section 8558' qualifier is applied to every emergency kind via the enum. Whether a declared emergency meets 8558 is an outside fact.
-/

namespace CaliforniaLaw.VEH.S21057

/-- The kind of declared emergency in effect, as defined in Government Code 8558 (P01). -/
inductive EmergencyKind where
  /-- No emergency in effect. -/
  | none
  /-- A national emergency. -/
  | national
  /-- A state of war emergency. -/
  | stateOfWar
  /-- A state of emergency. -/
  | state
  /-- A local emergency. -/
  | local
  deriving DecidableEq, Repr

/-- Facts about an officer serving as an escort (Vehicle Code 21057). -/
structure Case where
  /-- The person is a police or traffic officer (P01). -/
  isPoliceOrTrafficOfficer : Bool := true
  /-- The officer is serving as an escort of a vehicle (P01). -/
  servingAsEscort : Bool := true
  /-- The escort or conveyance is furnished for the preservation of life (P01). -/
  forPreservationOfLife : Bool := false
  /-- The escort is expediting movements of supplies and personnel for a federal, state, or local governmental agency (P01). -/
  expeditingGovernmentSuppliesOrPersonnel : Bool := false
  /-- The emergency in effect at the time (P01). -/
  emergency : EmergencyKind := EmergencyKind.none
  deriving DecidableEq, Repr

/-- True if the officer is prohibited from using a siren and from driving at an illegal speed while escorting (P01). False if not prohibited because the exception applies (life preservation, or expediting governmental supplies/personnel during an emergency), or if the person is not an escorting officer. Does NOT cover other traffic rules. -/
/- "Every police and traffic officer is hereby expressly prohibited from using a siren or driving at an
   illegal speed when serving as an escort of any vehicle, except when the escort or conveyance is
   furnished for the preservation of life or when expediting movements of supplies and personnel for any
   federal, state, or local governmental agency during a national emergency, or state of war emergency,
   or state of emergency, or local emergency".
   Reading: "during ... emergency" qualifies only the expediting exception; the life exception needs no
   emergency. Any emergency kind other than none counts. -/
def escortSirenSpeedProhibited (c : Case) : Bool :=
  c.isPoliceOrTrafficOfficer && c.servingAsEscort &&
  !(c.forPreservationOfLife ||
    (c.expeditingGovernmentSuppliesOrPersonnel && c.emergency != EmergencyKind.none))

#guard escortSirenSpeedProhibited {} == true
#guard escortSirenSpeedProhibited { forPreservationOfLife := true } == false
#guard escortSirenSpeedProhibited { expeditingGovernmentSuppliesOrPersonnel := true } == true
#guard escortSirenSpeedProhibited { expeditingGovernmentSuppliesOrPersonnel := true, emergency := EmergencyKind.national } == false
#guard escortSirenSpeedProhibited { expeditingGovernmentSuppliesOrPersonnel := true, emergency := EmergencyKind.stateOfWar } == false
#guard escortSirenSpeedProhibited { expeditingGovernmentSuppliesOrPersonnel := true, emergency := EmergencyKind.state } == false
#guard escortSirenSpeedProhibited { expeditingGovernmentSuppliesOrPersonnel := true, emergency := EmergencyKind.local } == false
#guard escortSirenSpeedProhibited { emergency := EmergencyKind.national } == true
#guard escortSirenSpeedProhibited { isPoliceOrTrafficOfficer := false } == false
#guard escortSirenSpeedProhibited { servingAsEscort := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- plain escort (P01): officer escorting, no exception
#guard (escortSirenSpeedProhibited {} == true)

-- not officer (P01): applies to police and traffic officers
#guard (escortSirenSpeedProhibited {isPoliceOrTrafficOfficer := false} == false)

-- not escorting (P01): only when serving as escort
#guard (escortSirenSpeedProhibited {servingAsEscort := false} == false)

-- preservation of life (P01): life exception, no emergency needed
#guard (escortSirenSpeedProhibited {forPreservationOfLife := true} == false)

-- expediting, national emergency (P01): exception
#guard (escortSirenSpeedProhibited {expeditingGovernmentSuppliesOrPersonnel := true, emergency := EmergencyKind.national} == false)

-- expediting, state of war (P01): exception
#guard (escortSirenSpeedProhibited {expeditingGovernmentSuppliesOrPersonnel := true, emergency := EmergencyKind.stateOfWar} == false)

-- expediting, state of emergency (P01): exception
#guard (escortSirenSpeedProhibited {expeditingGovernmentSuppliesOrPersonnel := true, emergency := EmergencyKind.state} == false)

-- expediting, local emergency (P01): exception
#guard (escortSirenSpeedProhibited {expeditingGovernmentSuppliesOrPersonnel := true, emergency := EmergencyKind.local} == false)

-- expediting, no emergency (P01): expediting exception requires an emergency
#guard (escortSirenSpeedProhibited {expeditingGovernmentSuppliesOrPersonnel := true, emergency := EmergencyKind.none} == true)

-- emergency, not expediting (P01): emergency alone not an exception
#guard (escortSirenSpeedProhibited {emergency := EmergencyKind.national} == true)

-- life plus emergency (P01): life exception
#guard (escortSirenSpeedProhibited {forPreservationOfLife := true, emergency := EmergencyKind.local} == false)

-- local emergency, not expediting (P01): emergency alone not enough
#guard (escortSirenSpeedProhibited {emergency := EmergencyKind.local} == true)

end CaliforniaLaw.VEH.S21057
