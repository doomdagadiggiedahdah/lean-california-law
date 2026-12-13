/-!
# Vehicle Code § 22511.56

Status: **passed**

## The law

Stats. 2006, Ch. 203, Sec. 2 (AB 1910, 2005-06 session). In force from 2007-01-01.

**P01** (a) A person using a distinguishing placard issued under Section 22511.55 or 22511.59, or a special license plate issued under Section 5007, for parking as permitted by Section 22511.5 shall, upon request of a peace officer or person authorized to enforce parking laws, ordinances, or regulations, present identification and evidence of the issuance of that placard or plate to that person, or that vehicle if the plate was issued pursuant to paragraph (3) of subdivision (a) of Section 5007.

**P02** (b) Failure to present the requested identification and evidence of the issuance of that placard or plate shall be a rebuttable presumption that the placard or plate is being misused and that the associated vehicle has been parked in violation of Section 22507.8, or has exercised a disabled person’s parking privilege pursuant to Section 22511.5.

**P03** (c) In addition to any other applicable penalty for the misuse of a placard, the officer or parking enforcement person may confiscate a placard being used for parking purposes that benefit a person other than the person to whom the placard was issued by the Department of Motor Vehicles.

**P04** A placard lawfully used by a person transporting a disabled person pursuant to subdivision (b) of Section 4461 may not be confiscated.

**P05** (d) In addition to any other applicable penalty for the misuse of a special license plate issued under
Section 5007, a peace officer may confiscate the plate being used for parking purposes that benefit a person other than the person to whom the plate was issued by the Department of Motor Vehicles.

**P06** (e) After verification with the Department of Motor Vehicles that the user of the placard or plate is not the registered owner of the placard or plate, the appropriate agency that confiscated the placard or plate shall notify the department of the placard or plate number and the department shall cancel the placard or plate.

**P07** A placard or plate canceled by the department pursuant to this subdivision may be destroyed by the agency that confiscated the placard or plate.
-/

/-!
## Choices made where the text is open

- P02 presumes the placard is misused and the vehicle parked in violation "or has exercised a disabled person's parking privilege". The "or" is unclear; I model only that the presumption arises (it is rebuttable and the header asks for 1 or 0).
- P04: the transporting-a-disabled-person exemption is written only for placards (P03), not plates (P05). I applied it only to placards.
- P05 says "a peace officer may confiscate" a plate; I use the header fact `requesterIsPeaceOfficer`. For a placard, any officer or parking enforcement person may confiscate.
- P03 and P05: confiscation requires use for the benefit of another person; I did not also require a request for identification or that the person failed to show it.
- P01 requires the plate case for a vehicle plated under Section 5007(a)(3) to show evidence of that vehicle; the header has no fact for it.
- P06: "the department shall cancel" is read as mandatory once the user is verified as not the registered owner and the item was confiscated.
- Request made and not presented when the item is not being used for parking under Section 22511.5: P01 duty is limited to such use, but P02 presumption is about misuse.
- Plate with the "lawfully used transporting a disabled person" flag: P04 protects only placards, and the flag is described only for placards.
-/

/-!
## Points a checker marked as unclear or missing

- for plates (P05), the code uses requesterIsPeaceOfficer to mean the person who confiscates. That is fair if the requester and the confiscator are the same person.
- the P04 transport exception is applied only to placards. That matches the text, which states it for placards and not for plates.
- P07 (the agency may destroy a canceled placard or plate) is not modeled; no function answers it.
- P06 also makes the agency notify the DMV; only the DMV's duty to cancel is modeled.
-/

namespace CaliforniaLaw.VEH.S22511_56

/-- Whether the item is a placard or a special license plate. -/
inductive ItemKind where
  /-- Distinguishing placard issued under Section 22511.55 or 22511.59 (P01). -/
  | placard
  /-- Special license plate issued under Section 5007 (P01). -/
  | plate
  deriving DecidableEq, Repr

/-- Facts about a disabled person's parking placard or plate (VEH 22511.56). -/
structure Case where
  /-- Whether the item is a placard or plate (P01). -/
  kind : ItemKind := ItemKind.placard
  /-- The person is using the item for parking as permitted by Section 22511.5 (P01). -/
  usedForParkingUnder22511_5 : Bool := false
  /-- A peace officer or person authorized to enforce parking laws requested identification and evidence of issuance (P01). -/
  requestMade : Bool := false
  /-- The user presented the requested identification and evidence of issuance (P01-P02). -/
  presentedIdentificationAndEvidence : Bool := false
  /-- The requester is a peace officer (true) rather than only a parking enforcement person (false) (P03, P05). -/
  requesterIsPeaceOfficer : Bool := false
  /-- The item is being used for parking that benefits a person other than the person to whom the DMV issued it (P03, P05). -/
  usedForBenefitOfOtherPerson : Bool := false
  /-- A placard is lawfully used by a person transporting a disabled person under Section 4461(b) (P04). -/
  lawfullyUsedTransportingDisabled : Bool := false
  /-- The item was confiscated (P06). -/
  confiscated : Bool := false
  /-- Verification with the DMV showed that the user is not the registered owner of the item (P06). -/
  dmvVerifiedUserNotRegisteredOwner : Bool := false
  deriving DecidableEq, Repr

/-- 1 if failure to present the requested identification and evidence creates the rebuttable presumption of misuse and unlawful parking, else 0 (P01-P02). It is only a presumption. -/
/- Law (P01): "shall, upon request of a peace officer or person authorized to enforce parking laws ... present identification and evidence of the issuance".
   Law (P02): "Failure to present the requested identification and evidence ... shall be a rebuttable presumption that the placard or plate is being misused". -/
def misuse_presumed (c : Case) : Nat :=
  if c.usedForParkingUnder22511_5 && c.requestMade && !c.presentedIdentificationAndEvidence then 1 else 0

/-- 1 if the enforcer may confiscate the item (placard: officer or parking enforcement person; plate: peace officer only; not a placard lawfully used for transporting a disabled person), else 0 (P03-P05).
Does NOT cover other penalties. -/
/- Law (P03): "the officer or parking enforcement person may confiscate a placard being used for parking purposes that benefit a person other than the person to whom the placard was issued ... A placard lawfully used by a person transporting a disabled person pursuant to subdivision (b) of Section 4461 may not be confiscated."
   Law (P05): "a peace officer may confiscate the plate ...". -/
def may_confiscate (c : Case) : Nat :=
  if c.usedForBenefitOfOtherPerson then
    match c.kind with
    | .placard => if c.lawfullyUsedTransportingDisabled then 0 else 1
    | .plate => if c.requesterIsPeaceOfficer then 1 else 0
  else 0

/-- 1 if the DMV must cancel the item (it was confiscated and the DMV verified the user is not the registered owner), else 0 (P06). -/
/- Law (P06): "After verification with the Department of Motor Vehicles that the user ... is not the registered owner ..., the appropriate agency that confiscated the placard or plate shall notify the department ... and the department shall cancel the placard or plate." -/
def dmv_must_cancel (c : Case) : Nat :=
  if c.confiscated && c.dmvVerifiedUserNotRegisteredOwner then 1 else 0

#guard misuse_presumed { usedForParkingUnder22511_5 := true, requestMade := true } = 1
#guard misuse_presumed { usedForParkingUnder22511_5 := true, requestMade := true, presentedIdentificationAndEvidence := true } = 0
#guard misuse_presumed { usedForParkingUnder22511_5 := true, requestMade := false } = 0
#guard misuse_presumed { usedForParkingUnder22511_5 := false, requestMade := true } = 0
#guard misuse_presumed { kind := .plate, usedForParkingUnder22511_5 := true, requestMade := true } = 1
#guard may_confiscate { usedForBenefitOfOtherPerson := true } = 1
#guard may_confiscate { usedForBenefitOfOtherPerson := true, lawfullyUsedTransportingDisabled := true } = 0
#guard may_confiscate { usedForBenefitOfOtherPerson := false } = 0
#guard may_confiscate { kind := .plate, usedForBenefitOfOtherPerson := true, requesterIsPeaceOfficer := false } = 0
#guard may_confiscate { kind := .plate, usedForBenefitOfOtherPerson := true, requesterIsPeaceOfficer := true } = 1
#guard may_confiscate { kind := .plate, usedForBenefitOfOtherPerson := true, requesterIsPeaceOfficer := true, lawfullyUsedTransportingDisabled := true } = 1
#guard dmv_must_cancel { confiscated := true, dmvVerifiedUserNotRegisteredOwner := true } = 1
#guard dmv_must_cancel { confiscated := true, dmvVerifiedUserNotRegisteredOwner := false } = 0
#guard dmv_must_cancel { confiscated := false, dmvVerifiedUserNotRegisteredOwner := true } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- request made, not presented (P01 P02): failure creates presumption
#guard (misuse_presumed {usedForParkingUnder22511_5 := true, requestMade := true} == 1)

-- request made, presented (P02): no failure
#guard (misuse_presumed {usedForParkingUnder22511_5 := true, requestMade := true, presentedIdentificationAndEvidence := true} == 0)

-- no request (P02): nothing was requested
#guard (misuse_presumed {usedForParkingUnder22511_5 := true} == 0)

-- plate, request, not presented (P01 P02): applies to plates too
#guard (misuse_presumed {kind := ItemKind.plate, usedForParkingUnder22511_5 := true, requestMade := true} == 1)

-- placard for other, parking enforcer (P03): parking enforcement person may confiscate placard
#guard (may_confiscate {usedForBenefitOfOtherPerson := true} == 1)

-- placard for other, peace officer (P03): officer may confiscate
#guard (may_confiscate {usedForBenefitOfOtherPerson := true, requesterIsPeaceOfficer := true} == 1)

-- placard for holder (P03): not benefitting another person
#guard (may_confiscate {requesterIsPeaceOfficer := true} == 0)

-- placard lawfully transporting (P04): may not be confiscated
#guard (may_confiscate {usedForBenefitOfOtherPerson := true, requesterIsPeaceOfficer := true, lawfullyUsedTransportingDisabled := true} == 0)

-- plate for other, peace officer (P05): peace officer may confiscate plate
#guard (may_confiscate {kind := ItemKind.plate, usedForBenefitOfOtherPerson := true, requesterIsPeaceOfficer := true} == 1)

-- plate for other, parking enforcer (P05): plate only by peace officer
#guard (may_confiscate {kind := ItemKind.plate, usedForBenefitOfOtherPerson := true} == 0)

-- plate for holder (P05): not benefitting another
#guard (may_confiscate {kind := ItemKind.plate, requesterIsPeaceOfficer := true} == 0)

-- confiscated and verified (P06): department shall cancel
#guard (dmv_must_cancel {confiscated := true, dmvVerifiedUserNotRegisteredOwner := true} == 1)

-- confiscated, not verified (P06): needs verification
#guard (dmv_must_cancel {confiscated := true} == 0)

-- verified, not confiscated (P06): needs confiscation
#guard (dmv_must_cancel {dmvVerifiedUserNotRegisteredOwner := true} == 0)

-- plate confiscated and verified (P06): placard or plate
#guard (dmv_must_cancel {kind := ItemKind.plate, confiscated := true, dmvVerifiedUserNotRegisteredOwner := true} == 1)

end CaliforniaLaw.VEH.S22511_56
