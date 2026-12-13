/-!
# Vehicle Code § 22854

Status: **passed**

## The law

Stats. 1975, Ch. 239. In force from between 1975-01-01 and 1977-01-01 (exact day not in files).

**P01** The Department of Justice upon receiving notice under Section 22853 of the removal of a vehicle from a highway, or from public or private property, shall notify the registered and legal owner in writing at the addresses of such persons as shown by the records of the Department of Motor Vehicles, if the vehicle is registered in this state, of the removal of such vehicle, and give the name of the officer reporting such removal, the grounds upon which the removal was authorized and the location of the vehicle.

**P02** If the vehicle is not registered in this state, the department shall make reasonable effort to notify the legal or registered owner of the removal and location of the vehicle.

**P03** The notice to the registered or legal owner shall list the amount of mileage on the vehicle at the time of removal.
-/

/-!
## Choices made where the text is open

- P01 says "registered and legal owner" but P02 and P03 say "legal or registered owner" / "registered or legal owner". Unclear whether these are the same people or whether each owner must be notified separately. The model does not distinguish them.
- P01 also requires the notice to give the officer's name, the grounds for removal and the vehicle's location. These contents are not modelled (the header says contents are out of scope), apart from the mileage in P03.
- P02 "reasonable effort" is left to a court; the model only says that the duty is reasonable effort.
- P01 does not say when the notice must be sent. Not modelled.
- Whether the mileage requirement (P03) applies to the reasonable-effort notice for vehicles not registered in this state (P02), since P03 speaks of "the notice to the registered or legal owner".
-/

/-!
## Points a checker marked as unclear or missing

- the required contents (officer name, grounds, location under P01; removal and location under P02) and the DMV-address requirement are not modelled. Only the kind of duty is returned.
-/

namespace CaliforniaLaw.VEH.S22854

/-- What the Department of Justice must do for the owner (P01, P02). -/
inductive NoticeDuty where
  /-- Must notify the registered and legal owner in writing at the addresses in Department
  of Motor Vehicles records (P01). -/
  | writtenNotice
  /-- Must make reasonable effort to notify the legal or registered owner (P02). -/
  | reasonableEffort
  /-- No duty under this section (no Section 22853 notice received). -/
  | noDuty
  deriving DecidableEq, Repr

/-- A vehicle removal reported to the Department of Justice. -/
structure Case where
  /-- The Department received notice under Section 22853 of the removal from a highway or
  public or private property (P01). -/
  receivedNotice : Bool := true
  /-- The vehicle is registered in this state (P01, P02). -/
  registeredInState : Bool := true
  deriving DecidableEq, Repr

/-- The Department's duty to notify the owner (P01, P02). Does NOT cover the notice's
contents or timing. -/
-- P01: "The Department of Justice upon receiving notice under Section 22853 of the removal of a
-- vehicle ... shall notify the registered and legal owner in writing at the addresses of such
-- persons as shown by the records of the Department of Motor Vehicles, if the vehicle is
-- registered in this state"
-- P02: "If the vehicle is not registered in this state, the department shall make reasonable
-- effort to notify the legal or registered owner of the removal and location of the vehicle."
-- The duty arises on receipt of the Section 22853 notice. P01 says "registered and legal owner"
-- and P02 says "legal or registered owner"; we treat both as the same owners (see questions).
def ownerNoticeDuty (c : Case) : NoticeDuty :=
  if c.receivedNotice then
    (if c.registeredInState then NoticeDuty.writtenNotice else NoticeDuty.reasonableEffort)
  else NoticeDuty.noDuty

/-- True when the owner notice must list the mileage on the vehicle at removal (P03). It
applies whenever the Department sends the owner notice (written or by reasonable effort). -/
-- P03: "The notice to the registered or legal owner shall list the amount of mileage on the
-- vehicle at the time of removal."
def mustListMileage (c : Case) : Bool :=
  c.receivedNotice

#guard ownerNoticeDuty {} = NoticeDuty.writtenNotice
#guard ownerNoticeDuty { registeredInState := false } = NoticeDuty.reasonableEffort
#guard ownerNoticeDuty { receivedNotice := false } = NoticeDuty.noDuty
#guard ownerNoticeDuty { receivedNotice := false, registeredInState := false } = NoticeDuty.noDuty
#guard ownerNoticeDuty { receivedNotice := true, registeredInState := true } = NoticeDuty.writtenNotice
#guard mustListMileage {} = true
#guard mustListMileage { registeredInState := false } = true
#guard mustListMileage { receivedNotice := false } = false
#guard mustListMileage { receivedNotice := false, registeredInState := false } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- notice received, registered in state (P01): written notice at DMV addresses
#guard (ownerNoticeDuty {receivedNotice := true, registeredInState := true} == NoticeDuty.writtenNotice)

-- defaults (P01): defaults: notice received, registered
#guard (ownerNoticeDuty {} == NoticeDuty.writtenNotice)

-- registered is not reasonable effort (P01 P02): registered vehicles get written notice
#guard (ownerNoticeDuty {registeredInState := true} != NoticeDuty.reasonableEffort)

-- registered is not no duty (P01): duty arises on receipt of notice
#guard (ownerNoticeDuty {registeredInState := true} != NoticeDuty.noDuty)

-- notice received, not registered (P02): reasonable effort for out-of-state vehicles
#guard (ownerNoticeDuty {receivedNotice := true, registeredInState := false} == NoticeDuty.reasonableEffort)

-- not registered is not written notice (P02): P01 written notice only if registered in state
#guard (ownerNoticeDuty {registeredInState := false} != NoticeDuty.writtenNotice)

-- no notice received, registered (P01): duty triggered upon receiving notice
#guard (ownerNoticeDuty {receivedNotice := false, registeredInState := true} == NoticeDuty.noDuty)

-- no notice received, not registered (P01 P02): duty triggered upon receiving notice
#guard (ownerNoticeDuty {receivedNotice := false, registeredInState := false} == NoticeDuty.noDuty)

-- mileage on written notice (P01 P03): notice to owner lists mileage
#guard (mustListMileage {receivedNotice := true, registeredInState := true} == true)

-- mileage defaults (P03): written notice sent
#guard (mustListMileage {} == true)

-- no notice, no mileage (P01 P03): no owner notice is sent
#guard (mustListMileage {receivedNotice := false, registeredInState := true} == false)

-- no notice, unregistered, no mileage (P01 P03): no owner notice is sent
#guard (mustListMileage {receivedNotice := false, registeredInState := false} == false)

end CaliforniaLaw.VEH.S22854
