/-!
# Vehicle Code § 21058

Status: **passed**

## The law

Stats. 1959, Ch. 1996. In force from between 1959-01-01 and 1961-01-01 (exact day not in files).

**P01** A physician traveling in response to an emergency call shall be exempt from the provisions of Sections 22351 and 22352 if the vehicle so used by him displays an insigne approved by the department indicating that the vehicle is owned by a licensed physician.

**P02** The provisions of this section do not relieve the driver of the vehicle from the duty to drive with due regard for the safety of all persons using the highway, nor protect the driver from the consequences of an arbitrary exercise of the privileges of this section.
-/

/-!
## Choices made where the text is open

- Must the physician be the owner of the vehicle, or only must the vehicle be owned by some licensed physician? I use the header field as given.
- Whether the physician's use is "arbitrary" (P02) is left to a court and is not modelled; no header field covers it.
- Physician on an emergency call in a vehicle displaying the approved insigne that is not actually owned by a licensed physician: P01 requires only that the vehicle display an insigne "indicating" ownership; unclear whether actual ownership is also required.
-/

/-!
## Points a checker marked as unclear or missing

- P01 conditions the exemption on the vehicle displaying an approved insigne 'indicating that the vehicle is owned by a licensed physician'. The code ignores actual ownership (ownedByLicensedPhysician) and requires only the insigne. That matches the literal condition.
- P02 (the duty of due regard, and no protection for arbitrary use) is not modelled. It limits the effect of the exemption, not whether it applies.
-/

namespace CaliforniaLaw.VEH.S21058

/-- Facts about a physician's vehicle on an emergency call (P01, P02). -/
structure Case where
  /-- The driver is a physician (P01). -/
  isPhysician : Bool := false
  /-- The physician is traveling in response to an emergency call (P01). -/
  respondingToEmergencyCall : Bool := false
  /-- The vehicle is owned by a licensed physician (P01). -/
  ownedByLicensedPhysician : Bool := false
  /-- The vehicle displays an insigne approved by the department indicating ownership by a licensed physician (P01). -/
  displaysApprovedInsigne : Bool := false
  deriving DecidableEq, Repr

/-- True if the physician is exempt from Sections 22351 and 22352 under P01. Does NOT cover the continuing duty to drive with due regard for the safety of others, or protection from consequences of arbitrary use (P02). -/
/- P01: "A physician traveling in response to an emergency call shall be exempt from the provisions
   of Sections 22351 and 22352 if the vehicle so used by him displays an insigne approved by the
   department indicating that the vehicle is owned by a licensed physician." -/
def exemptFrom22351And22352 (c : Case) : Bool :=
  -- Ownership is only what the insigne indicates; the stated condition is displaying the insigne.
  c.isPhysician && c.respondingToEmergencyCall && c.displaysApprovedInsigne

#guard exemptFrom22351And22352 { isPhysician := true, respondingToEmergencyCall := true, ownedByLicensedPhysician := true, displaysApprovedInsigne := true } == true
#guard exemptFrom22351And22352 { isPhysician := false, respondingToEmergencyCall := true, ownedByLicensedPhysician := true, displaysApprovedInsigne := true } == false
#guard exemptFrom22351And22352 { isPhysician := true, respondingToEmergencyCall := false, ownedByLicensedPhysician := true, displaysApprovedInsigne := true } == false
#guard exemptFrom22351And22352 { isPhysician := true, respondingToEmergencyCall := true, ownedByLicensedPhysician := false, displaysApprovedInsigne := true } == true
#guard exemptFrom22351And22352 { isPhysician := true, respondingToEmergencyCall := true, ownedByLicensedPhysician := true, displaysApprovedInsigne := false } == false
#guard exemptFrom22351And22352 {} == false
#guard exemptFrom22351And22352 { displaysApprovedInsigne := true } == false
#guard exemptFrom22351And22352 { isPhysician := true, displaysApprovedInsigne := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions met (P01): physician, emergency call, insigne displayed
#guard (exemptFrom22351And22352 {isPhysician := true, respondingToEmergencyCall := true, ownedByLicensedPhysician := true, displaysApprovedInsigne := true} == true)

-- no insigne (P01): insigne required
#guard (exemptFrom22351And22352 {isPhysician := true, respondingToEmergencyCall := true, ownedByLicensedPhysician := true} == false)

-- no emergency call (P01): must be responding to emergency call
#guard (exemptFrom22351And22352 {isPhysician := true, ownedByLicensedPhysician := true, displaysApprovedInsigne := true} == false)

-- not a physician (P01): only a physician is exempt
#guard (exemptFrom22351And22352 {respondingToEmergencyCall := true, ownedByLicensedPhysician := true, displaysApprovedInsigne := true} == false)

-- nothing (P01): no condition met
#guard (exemptFrom22351And22352 ({} : Case) == false)

-- physician only (P01): no emergency, no insigne
#guard (exemptFrom22351And22352 {isPhysician := true} == false)

-- emergency only (P01): not physician, no insigne
#guard (exemptFrom22351And22352 {respondingToEmergencyCall := true} == false)

-- insigne only (P01): not physician, no emergency
#guard (exemptFrom22351And22352 {displaysApprovedInsigne := true} == false)

-- physician on emergency, no insigne, not owned (P01): insigne required
#guard (exemptFrom22351And22352 {isPhysician := true, respondingToEmergencyCall := true} == false)

-- physician with insigne, no emergency (P01): emergency call required
#guard (exemptFrom22351And22352 {isPhysician := true, displaysApprovedInsigne := true, ownedByLicensedPhysician := true, respondingToEmergencyCall := false} == false)

-- owned and insigne only (P01): driver not physician, no emergency
#guard (exemptFrom22351And22352 {ownedByLicensedPhysician := true, displaysApprovedInsigne := true} == false)

-- emergency and insigne, not physician (P01): only a physician is exempt
#guard (exemptFrom22351And22352 {respondingToEmergencyCall := true, displaysApprovedInsigne := true} == false)

-- audit 1 case 0 (whole section): The only condition on the vehicle is that it displays the approved insigne. Ownership is only what the insigne indicates; it is not a separate requirement. A physician responding to an emergency call in a vehicle displaying the insigne is exempt. The other side would say the insigne must truthfully reflect ownership, but the text does not set actual ownership as a condition.
#guard (exemptFrom22351And22352 ({ isPhysician := true, respondingToEmergencyCall := true, ownedByLicensedPhysician := false, displaysApprovedInsigne := true } : Case) == true)

end CaliforniaLaw.VEH.S21058
