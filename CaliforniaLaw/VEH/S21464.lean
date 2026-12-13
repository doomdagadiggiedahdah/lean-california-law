/-!
# Vehicle Code § 21464

Status: **passed**

## The law

Stats. 2011, Ch. 15, Sec. 607 (AB 109, 2011-12 session). In force from 2011-10-01.

**P01** (a) A person, without lawful authority, may not deface, injure, attach any material or substance to, knock down, or remove, nor may a person shoot at, any official traffic control device, traffic guidepost, traffic signpost, motorist callbox, or historical marker placed or erected as authorized or required by law, nor may a person without lawful authority deface, injure, attach any material or substance to, or remove, nor may a person shoot at, any inscription, shield, or insignia on any device, guide, or marker.

**P02** (b) A person may not use, and a vehicle, other than an authorized emergency vehicle or a public transit passenger vehicle, may not be equipped with, any device, including,
but not limited to, a mobile infrared transmitter, that is capable of sending a signal that interrupts or changes the sequence patterns of an official traffic control signal unless that device or use is authorized by the Department of Transportation pursuant to Section 21350 or by local authorities pursuant to Section 21351.

**P03** (c) A person may not buy, possess, manufacture, install, sell, offer for sale, or otherwise distribute a device described in subdivision (b), including, but not limited to, a mobile infrared transmitter (MIRT), unless the purchase, possession, manufacture, installation, sale, offer for sale, or distribution is for the use of the device by a peace officer or other person authorized to operate an authorized emergency vehicle or a public transit passenger vehicle, in the scope of his or her duties.

**P04** (d) Any willful violation of subdivision (a), (b), or (c) that
results in injury to, or the death of, a person is punishable by imprisonment pursuant to subdivision (h) of Section 1170 of the Penal Code, or by imprisonment in a county jail for a period of not more than six months, and by a fine of not less than five thousand dollars ($5,000) nor more than ten thousand dollars ($10,000).

**P05** (e) Any willful violation of subdivision (a), (b), or (c) that does not result in injury to, or the death of, a person is punishable by a fine of not more than five thousand dollars ($5,000).

**P06** (f) The court shall allow the offender to perform community service designated by the court in lieu of all or part of any fine imposed under this section.
-/

/-!
## Choices made where the text is open

- Does the "other than an authorized emergency vehicle or public transit passenger vehicle" exception apply to the person who USES the device, or only to equipping the vehicle? I applied it only to equipping (the clause follows "a vehicle"). A person should confirm.
- Does the DOT/local authorization exception in (b) also excuse the (c) acts (buying, possessing, selling)? I applied only the official-use exception in (c).
- In (d), is the fine required together with imprisonment ("and a fine")? I report the fine range whenever the willful violation caused injury or death.
- Does the (d) minimum fine of $5,000 remain if the court orders community service under (f)? Not modelled.
- The header has one `willful` flag and no field for the imprisonment alternative under Penal Code 1170(h); I did not model it.
- damageDevice with lawful authority: "without lawful authority" qualifies defacing etc., but "nor may a person shoot at" has no such qualifier, and the act value lumps shooting together.
- useSignalDevice by an emergency or transit vehicle without Caltrans/local authorization: the emergency/transit exception grammatically attaches to "equipped with", not to "use".
- possessOrDistribute when the device is authorized by Caltrans or local authorities but not for official use: (c) states only the official-use exception.
-/

/-!
## Points a checker marked as unclear or missing

- the emergency/transit-vehicle exception in P02 is attached only to 'equipped with', not to 'use'; this follows the sentence structure.
- P01 qualifies deface/injure/attach/knock down/remove with 'without lawful authority' but the 'nor may a person shoot at' clauses carry no such qualifier. Act.damageDevice merges shooting with the other acts, so shooting at a covered device by someone with lawful authority (prohibited on the words) cannot be expressed; the model would answer not prohibited.
- Act.damageDevice also merges 'knock down', which P01 lists for devices but not for inscriptions/shields/insignia.
- P06 community service in lieu of fine, and Penal Code 1170(h) imprisonment, are not modeled.
-/

namespace CaliforniaLaw.VEH.S21464

/-- P01-P03: the kind of act the person did. -/
inductive Act where
  /-- P01: defaced, injured, attached material to, knocked down, removed, or shot at a covered traffic device, sign, marker, or its inscription/shield/insignia. -/
  | damageDevice
  /-- P02: used a signal-interrupting device. -/
  | useSignalDevice
  /-- P02: equipped a vehicle with a signal-interrupting device. -/
  | equipVehicle
  /-- P03: bought, possessed, manufactured, installed, sold, offered for sale, or distributed such a device. -/
  | possessOrDistribute
  /-- Any other act. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about one person's act (VEH 21464). -/
structure Case where
  /-- P01-P03: the act. -/
  act : Act := Act.other
  /-- P01: the person had lawful authority. -/
  hadLawfulAuthority : Bool := false
  /-- P01: the target is an official traffic control device, guidepost, signpost, motorist callbox, historical marker, or inscription/shield/insignia on one, placed as authorized or required by law. -/
  targetIsCoveredDevice : Bool := false
  /-- P02: the device is capable of sending a signal that interrupts or changes official traffic signal sequence patterns. -/
  deviceCanInterruptSignals : Bool := false
  /-- P02: the vehicle is an authorized emergency vehicle or public transit passenger vehicle. -/
  vehicleIsEmergencyOrTransit : Bool := false
  /-- P02: the device or use is authorized by the Department of Transportation (Sec. 21350) or local authorities (Sec. 21351). -/
  authorizedByCaltransOrLocal : Bool := false
  /-- P03: the act was for use by a peace officer or person authorized to operate an emergency or public transit vehicle, within the scope of duties. -/
  forAuthorizedOfficialUseInDuties : Bool := false
  /-- P04-P05: the violation was willful. -/
  willful : Bool := false
  /-- P04-P05: the violation resulted in injury to or death of a person. -/
  resultedInInjuryOrDeath : Bool := false
  deriving DecidableEq, Repr

/-- P01-P03: true if the act is a prohibited act (ignoring willfulness and punishment). -/
-- (a) "A person, without lawful authority, may not deface, injure, ... any official traffic control device, ..."
-- (b) "A person may not use, and a vehicle, other than an authorized emergency vehicle or a public transit passenger vehicle, may not be equipped with, any device ... capable of sending a signal that interrupts or changes the sequence patterns of an official traffic control signal unless that device or use is authorized by the Department of Transportation ... or by local authorities"
-- (c) "A person may not buy, possess, manufacture, ... a device described in subdivision (b) ... unless ... for the use of the device by a peace officer or other person authorized to operate an authorized emergency vehicle or a public transit passenger vehicle, in the scope of his or her duties."
-- The emergency/transit vehicle exception is attached to the equipping clause only; the DOT/local authorization is attached to both use and equipping; (c) has only the official-use exception.
def isProhibited (c : Case) : Bool :=
  match c.act with
  | Act.damageDevice => !c.hadLawfulAuthority && c.targetIsCoveredDevice
  | Act.useSignalDevice => c.deviceCanInterruptSignals && !c.authorizedByCaltransOrLocal
  | Act.equipVehicle =>
      c.deviceCanInterruptSignals && !c.vehicleIsEmergencyOrTransit && !c.authorizedByCaltransOrLocal
  | Act.possessOrDistribute => c.deviceCanInterruptSignals && !c.forAuthorizedOfficialUseInDuties
  | Act.other => false

def willfulViolation (c : Case) : Bool := c.willful && isProhibited c

/-- P04-P05: minimum fine in cents for a willful violation (0 if none or not willful). Community service in lieu (P06) is NOT counted. -/
-- "(d) ... a fine of not less than five thousand dollars ($5,000) nor more than ten thousand dollars ($10,000)." (injury or death)
-- "(e) ... punishable by a fine of not more than five thousand dollars ($5,000)." (no minimum)
def minFineCents (c : Case) : Nat :=
  if willfulViolation c && c.resultedInInjuryOrDeath then 500000 else 0

/-- P04-P05: maximum fine in cents for a willful violation (0 if none or not willful). Community service in lieu (P06) is NOT counted. -/
def maxFineCents (c : Case) : Nat :=
  if willfulViolation c then (if c.resultedInInjuryOrDeath then 1000000 else 500000) else 0

/-- P04: maximum county jail term in months for a willful violation causing injury or death (6); 0 otherwise. Does NOT cover the alternative imprisonment under Penal Code 1170(h). -/
-- "(d) ... imprisonment in a county jail for a period of not more than six months"
def maxJailMonths (c : Case) : Nat :=
  if willfulViolation c && c.resultedInInjuryOrDeath then 6 else 0

#guard isProhibited { act := Act.damageDevice, targetIsCoveredDevice := true } == true
#guard isProhibited { act := Act.damageDevice, targetIsCoveredDevice := true, hadLawfulAuthority := true } == false
#guard isProhibited { act := Act.damageDevice } == false
#guard isProhibited { act := Act.useSignalDevice, deviceCanInterruptSignals := true } == true
#guard isProhibited { act := Act.useSignalDevice, deviceCanInterruptSignals := true, authorizedByCaltransOrLocal := true } == false
#guard isProhibited { act := Act.useSignalDevice, deviceCanInterruptSignals := true, vehicleIsEmergencyOrTransit := true } == true
#guard isProhibited { act := Act.equipVehicle, deviceCanInterruptSignals := true } == true
#guard isProhibited { act := Act.equipVehicle, deviceCanInterruptSignals := true, vehicleIsEmergencyOrTransit := true } == false
#guard isProhibited { act := Act.equipVehicle, deviceCanInterruptSignals := false } == false
#guard isProhibited { act := Act.possessOrDistribute, deviceCanInterruptSignals := true } == true
#guard isProhibited { act := Act.possessOrDistribute, deviceCanInterruptSignals := true, forAuthorizedOfficialUseInDuties := true } == false
#guard isProhibited { act := Act.other, deviceCanInterruptSignals := true } == false
#guard minFineCents { act := Act.damageDevice, targetIsCoveredDevice := true, willful := true, resultedInInjuryOrDeath := true } == 500000
#guard maxFineCents { act := Act.damageDevice, targetIsCoveredDevice := true, willful := true, resultedInInjuryOrDeath := true } == 1000000
#guard maxJailMonths { act := Act.damageDevice, targetIsCoveredDevice := true, willful := true, resultedInInjuryOrDeath := true } == 6
#guard minFineCents { act := Act.damageDevice, targetIsCoveredDevice := true, willful := true } == 0
#guard maxFineCents { act := Act.damageDevice, targetIsCoveredDevice := true, willful := true } == 500000
#guard maxJailMonths { act := Act.damageDevice, targetIsCoveredDevice := true, willful := true } == 0
#guard maxFineCents { act := Act.damageDevice, targetIsCoveredDevice := true, resultedInInjuryOrDeath := true } == 0
#guard maxFineCents { act := Act.other, willful := true, resultedInInjuryOrDeath := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- damage covered device (P01): no lawful authority
#guard (isProhibited {act := Act.damageDevice, targetIsCoveredDevice := true} == true)

-- damage uncovered object (P01): not a covered device
#guard (isProhibited {act := Act.damageDevice} == false)

-- use interrupting device (P02): may not use
#guard (isProhibited {act := Act.useSignalDevice, deviceCanInterruptSignals := true} == true)

-- use authorized (P02): authorized under 21350/21351
#guard (isProhibited {act := Act.useSignalDevice, deviceCanInterruptSignals := true, authorizedByCaltransOrLocal := true} == false)

-- use non-interrupting device (P02): not capable of interrupting
#guard (isProhibited {act := Act.useSignalDevice} == false)

-- equip private vehicle (P02): may not be equipped
#guard (isProhibited {act := Act.equipVehicle, deviceCanInterruptSignals := true} == true)

-- equip emergency vehicle (P02): emergency/transit excepted
#guard (isProhibited {act := Act.equipVehicle, deviceCanInterruptSignals := true, vehicleIsEmergencyOrTransit := true} == false)

-- equip authorized (P02): authorized device
#guard (isProhibited {act := Act.equipVehicle, deviceCanInterruptSignals := true, authorizedByCaltransOrLocal := true} == false)

-- possess device (P03): may not possess
#guard (isProhibited {act := Act.possessOrDistribute, deviceCanInterruptSignals := true} == true)

-- possess for official use (P03): for peace officer use
#guard (isProhibited {act := Act.possessOrDistribute, deviceCanInterruptSignals := true, forAuthorizedOfficialUseInDuties := true} == false)

-- other act (P01): no listed act
#guard (isProhibited {act := Act.other, targetIsCoveredDevice := true, deviceCanInterruptSignals := true, willful := true} == false)

-- willful injury min fine (P04): not less than $5000
#guard (minFineCents {act := Act.damageDevice, targetIsCoveredDevice := true, willful := true, resultedInInjuryOrDeath := true} == 500000)

-- willful injury max fine (P04): not more than $10000
#guard (maxFineCents {act := Act.damageDevice, targetIsCoveredDevice := true, willful := true, resultedInInjuryOrDeath := true} == 1000000)

-- willful injury jail (P04): not more than six months
#guard (maxJailMonths {act := Act.damageDevice, targetIsCoveredDevice := true, willful := true, resultedInInjuryOrDeath := true} == 6)

-- willful no injury min fine (P05): no minimum
#guard (minFineCents {act := Act.damageDevice, targetIsCoveredDevice := true, willful := true} == 0)

-- willful no injury max fine (P05): not more than $5000
#guard (maxFineCents {act := Act.damageDevice, targetIsCoveredDevice := true, willful := true} == 500000)

-- willful no injury jail (P05): fine only
#guard (maxJailMonths {act := Act.damageDevice, targetIsCoveredDevice := true, willful := true} == 0)

-- not willful with injury (P04): only willful violations
#guard (minFineCents {act := Act.damageDevice, targetIsCoveredDevice := true, resultedInInjuryOrDeath := true} == 0 && maxFineCents {act := Act.damageDevice, targetIsCoveredDevice := true, resultedInInjuryOrDeath := true} == 0 && maxJailMonths {act := Act.damageDevice, targetIsCoveredDevice := true, resultedInInjuryOrDeath := true} == 0)

-- willful but authorized (P02 P04): no violation
#guard (maxFineCents {act := Act.useSignalDevice, deviceCanInterruptSignals := true, authorizedByCaltransOrLocal := true, willful := true, resultedInInjuryOrDeath := true} == 0 && maxJailMonths {act := Act.useSignalDevice, deviceCanInterruptSignals := true, authorizedByCaltransOrLocal := true, willful := true, resultedInInjuryOrDeath := true} == 0)

-- possess willful injury (P03 P04): violation of (c) with injury
#guard (maxFineCents {act := Act.possessOrDistribute, deviceCanInterruptSignals := true, willful := true, resultedInInjuryOrDeath := true} == 1000000 && minFineCents {act := Act.possessOrDistribute, deviceCanInterruptSignals := true, willful := true, resultedInInjuryOrDeath := true} == 500000)

-- equip willful no injury (P02 P05): violation of (b) without injury
#guard (maxFineCents {act := Act.equipVehicle, deviceCanInterruptSignals := true, willful := true} == 500000)

-- use willful death jail (P02 P04): willful violation of (b) with death
#guard (maxJailMonths {act := Act.useSignalDevice, deviceCanInterruptSignals := true, willful := true, resultedInInjuryOrDeath := true} == 6)

end CaliforniaLaw.VEH.S21464
