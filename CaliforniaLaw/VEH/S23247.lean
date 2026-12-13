/-!
# Vehicle Code § 23247

Status: **passed**

## The law

Stats. 2025, Ch. 689, Sec. 20 (AB 366, 2025-26 session). In force from 2026-01-01.

**P01** (a) It is unlawful for a person to knowingly rent, lease, or lend a motor vehicle to another person known to have had their driving privilege restricted as provided in Section 13352, 13352.1, 13353.6, 13353.75, 23575, 23575.3, or 23700, unless the vehicle is equipped with a functioning, certified ignition interlock device.

**P02** A person, whose driving privilege is restricted pursuant to Section 13352, 13352.1, 13353.6, 13353.75, 23575, 23575.3, or 23700,
shall notify any other person who rents, leases, or loans a motor vehicle to them of the driving restriction imposed under that section.

**P03** (b) It is unlawful for any person whose driving privilege is restricted pursuant to Section 13352, 13352.1, 13353.6, 13353.75, 23575, 23575.3, or 23700 to request or solicit any other person to blow into an ignition interlock device or to start a motor vehicle equipped with the device for the purpose of providing the person so restricted with an operable motor vehicle.

**P04** (c) It is unlawful to blow into an ignition interlock device or to start a motor vehicle equipped with the device for the purpose of providing an operable motor
vehicle to a person whose driving privilege is restricted pursuant to Section 13352, 13352.1, 13353.6, 13353.75, 23575, 23575.3, or 23700.

**P05** (d) It is unlawful to remove, bypass, or tamper with, an ignition interlock device.

**P06** (e) It is unlawful for any person whose driving privilege is restricted pursuant to Section 13352, 13352.1, 13353.6, 13353.75, 23575, 23575.3, or 23700 to operate any vehicle not equipped with a functioning ignition interlock device.

**P07** (f) Any person convicted of a violation of this section shall be punished by imprisonment in a county jail for not more than six months or by a fine of not more than five thousand dollars ($5,000), or by both that fine and imprisonment.

**P08** (g) (1) If any person whose driving privilege
is restricted pursuant to Section 13352, 13352.1, 13353.6, or 13353.75 is convicted of a violation of subdivision (e), the court shall notify the Department of Motor Vehicles, which shall immediately terminate the restriction and shall suspend or revoke the person’s driving privilege for the remaining period of the originating suspension or revocation and until all reinstatement requirements in Section 13352 or 13353.3 are met.

**P09** (2) If any person who is restricted pursuant to Section 23575.3, subdivision (a) or (i) of Section 23575, or Section 23700 is convicted of a violation of subdivision (e), the department shall suspend the person’s driving privilege for one year from the date of the conviction.

**P10** (h) Notwithstanding any other law, if a vehicle in which a functioning, certified ignition interlock device has been installed is impounded, the manufacturer or installer of the device
shall have the right to remove the device from the vehicle during normal business hours.

**P11** No charge shall be imposed for the removal of the device nor shall the manufacturer or installer be liable for any removal, towing, impoundment, storage, release, or administrative costs or penalties associated with the impoundment.

**P12** Upon request, the person seeking to remove the device shall present documentation to justify removal of the device from the vehicle.

**P13** Any damage to the vehicle resulting from the removal of the device is the responsibility of the person removing it.

**P14** (i) This section shall become operative on January 1, 2019.

**P15** (j) This section shall remain in effect only until January 1,
2033, and as of that date is repealed, unless a later enacted statute, that is enacted before January 1, 2033, deletes or extends that date.
-/

/-!
## Choices made where the text is open

- P02 says the restricted person "shall notify" the lender; it does not say "unlawful". I treated failing to notify as unlawful when the person is restricted, because (f) punishes any violation of "this section". Please confirm.
- P02: I did not require the restricted person to have "known" anything, and I did not exempt vehicles that have an interlock; the "unless" in P01 is read as attaching only to the rental sentence.
- P03 and P04 turn on a purpose ("for the purpose of providing ... an operable motor vehicle"). The header has no purpose field, so I assume the act is done for that purpose.
- P04 (c) has no "knowingly" wording and is not limited to restricted persons. I treat it as unlawful whenever the beneficiary is restricted, whatever the actor knew.
- P09 "subdivision (a) or (i) of Section 23575" is read as attached to 23575 only, not to 23575.3. A conviction under another 23575 subdivision gets no DMV action from this section.
- The repeal date: I treat 2032 as the last year in force and 2033 as repealed (it ends "January 1, 2033"); the header only has a year, not a day.
- maxFineCents returns 500000 for any conviction of an unlawful act. If the header flag convicted is set for an act that is not unlawful (e.g. other), I return 0.
- Failure of the restricted person to notify a lender (P02): it is a duty ("shall notify") rather than a stated "unlawful" act, so whether isUnlawful is true is not settled by the words.
- Blowing into a device (c) without knowing the driver is restricted: (c) requires a purpose of providing a vehicle to a restricted person, but does not say whether knowledge is needed.
- Renting a vehicle with an interlock that is functioning but not certified, versus operating under (e), which requires only "functioning".
-/

/-!
## Points a checker marked as unclear or missing

- P02: the code reads the duty to notify as an unlawful act punishable under (f). That is a fair reading, since (f) punishes 'a violation of this section'.
- P09: a 23575 restriction under some subdivision other than (a) or (i) gets no DMV action from (g). The code follows the words.
- P01 vs P06: the single field vehicleHasFunctioningInterlock stands for 'functioning, certified' (P01). But (e)/P06 requires only a 'functioning' device. Take a restricted person who operates a vehicle with a functioning but uncertified device. The words make that lawful under (e). The facts can only say false, which gives isUnlawful = true. They also cannot say true without wrongly clearing a rental under (a) of a vehicle with an uncertified device.
- P10-P13: the right of the manufacturer or installer to remove a functioning, certified device from an impounded vehicle during normal business hours is not modeled. isUnlawful treats every Act.tamper as unlawful, including that authorized removal ('notwithstanding any other law').
- P15: the repeal date of 2033-01-01 is hard-coded. The facts cannot express a later statute, enacted before 2033, that deletes or extends the date.
- P03/P04: the 'for the purpose of providing ... an operable motor vehicle' element is not a separate fact. It is assumed to be part of choosing Act.requestToBlow or Act.blowForRestricted.
- P01: 'knowingly' renting and the other person being 'known' to be restricted are combined into the single fact actorKnew.
-/

namespace CaliforniaLaw.VEH.S23247

/-- The Vehicle Code section under which a person's driving privilege is restricted (P01). -/
inductive RestrictionSection where
  | s13352
  | s13352_1
  | s13353_6
  | s13353_75
  /-- Section 23575 (see subdivision field). -/
  | s23575
  | s23575_3
  | s23700
  /-- Not restricted under any listed section. -/
  | none
  deriving DecidableEq, Repr

/-- The act in question (P01-P06). -/
inductive Act where
  /-- (a): rent, lease or lend a motor vehicle to a restricted person. -/
  | rentLeaseLend
  /-- (a): restricted person fails to tell the lender of the restriction. -/
  | failToNotify
  /-- (b): restricted person requests someone to blow into or start an interlock device. -/
  | requestToBlow
  /-- (c): blowing into or starting an interlock device to provide a vehicle to a restricted person. -/
  | blowForRestricted
  /-- (d): remove, bypass or tamper with an interlock device. -/
  | tamper
  /-- (e): restricted person operates a vehicle without a functioning interlock device. -/
  | operateWithoutInterlock
  /-- Any other act. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about one act and person (VEH 23247). -/
structure Case where
  /-- P14-P15: year of the act; the section is operative from 2019 and repealed on 1 January 2033. -/
  year : Nat := 2026
  /-- P01-P06: the act. -/
  act : Act := Act.other
  /-- P01: the section restricting the relevant person's driving privilege. -/
  restriction : RestrictionSection := RestrictionSection.none
  /-- P08-P09: for Section 23575, the restriction is under subdivision (a) or (i). -/
  s23575SubdivisionAOrI : Bool := false
  /-- P01: the actor knew of the restriction (for rentals, knowingly renting to a known restricted person). -/
  actorKnew : Bool := false
  /-- P01, P06: the vehicle is equipped with a functioning, certified ignition interlock device. -/
  vehicleHasFunctioningInterlock : Bool := false
  /-- P07-P09: the person was convicted of violating this section. -/
  convicted : Bool := false
  deriving DecidableEq, Repr

/-- What the Department of Motor Vehicles must do after a conviction of (e) (P08-P09). -/
inductive DmvAction where
  /-- No action under this section. -/
  | none
  /-- Terminate the restriction and suspend or revoke the privilege for the remainder of the originating period and until reinstatement requirements are met (P08). -/
  | terminateAndSuspendOrRevoke
  /-- Suspend the driving privilege for one year from the conviction date (P09). -/
  | suspendOneYear
  deriving DecidableEq, Repr

/-- True if the act is unlawful under (a)-(e) in force that year (P01-P06, P14-P15). Does not cover penalties. -/
/- P01: "It is unlawful for a person to knowingly rent, lease, or lend a motor vehicle to another person
known to have had their driving privilege restricted ... unless the vehicle is equipped with a
functioning, certified ignition interlock device." The "unless" attaches to the rental only.
P02: "A person, whose driving privilege is restricted ... shall notify any other person who rents,
leases, or loans a motor vehicle to them of the driving restriction" (read as unlawful if restricted,
since (f) punishes any violation of this section; no "unless" applies to it).
P03: "(b) It is unlawful for any person whose driving privilege is restricted ... to request or solicit
any other person to blow into an ignition interlock device or to start a motor vehicle equipped with
the device ..."
P04: "(c) It is unlawful to blow into an ignition interlock device or to start a motor vehicle equipped
with the device for the purpose of providing an operable motor vehicle to a person whose driving
privilege is restricted ..."
P05: "(d) It is unlawful to remove, bypass, or tamper with, an ignition interlock device."
P06: "(e) It is unlawful for any person whose driving privilege is restricted ... to operate any vehicle
not equipped with a functioning ignition interlock device."
P14: "This section shall become operative on January 1, 2019."
P15: "This section shall remain in effect only until January 1, 2033, and as of that date is repealed"
Reading: in force for years 2019 to 2032 inclusive. -/
def isUnlawful (c : Case) : Bool :=
  let inForce := decide (2019 ≤ c.year) && decide (c.year < 2033)
  let restricted := c.restriction != RestrictionSection.none
  inForce &&
    (match c.act with
     | Act.rentLeaseLend => c.actorKnew && restricted && !c.vehicleHasFunctioningInterlock
     | Act.failToNotify => restricted
     | Act.requestToBlow => restricted
     | Act.blowForRestricted => restricted
     | Act.tamper => true
     | Act.operateWithoutInterlock => restricted && !c.vehicleHasFunctioningInterlock
     | Act.other => false)

/-- Maximum fine in cents on conviction (P07): 500000 if convicted of an unlawful act, otherwise 0. Does not cover jail. -/
/- P07: "Any person convicted of a violation of this section shall be punished by imprisonment in a
county jail for not more than six months or by a fine of not more than five thousand dollars ($5,000),
or by both that fine and imprisonment." -/
def maxFineCents (c : Case) : Nat :=
  if c.convicted && isUnlawful c then 500000 else 0

/-- The DMV action after a conviction for operating without a functioning interlock (P08-P09). -/
/- P08: "If any person whose driving privilege is restricted pursuant to Section 13352, 13352.1,
13353.6, or 13353.75 is convicted of a violation of subdivision (e), the court shall notify the
Department of Motor Vehicles, which shall immediately terminate the restriction and shall suspend or
revoke the person's driving privilege ..."
P09: "If any person who is restricted pursuant to Section 23575.3, subdivision (a) or (i) of Section
23575, or Section 23700 is convicted of a violation of subdivision (e), the department shall suspend
the person's driving privilege for one year from the date of the conviction."
Reading: "subdivision (a) or (i)" attaches to Section 23575 only; other 23575 subdivisions get no action. -/
def dmvAction (c : Case) : DmvAction :=
  if c.convicted && c.act == Act.operateWithoutInterlock && isUnlawful c then
    match c.restriction with
    | RestrictionSection.s13352 => DmvAction.terminateAndSuspendOrRevoke
    | RestrictionSection.s13352_1 => DmvAction.terminateAndSuspendOrRevoke
    | RestrictionSection.s13353_6 => DmvAction.terminateAndSuspendOrRevoke
    | RestrictionSection.s13353_75 => DmvAction.terminateAndSuspendOrRevoke
    | RestrictionSection.s23575 =>
      if c.s23575SubdivisionAOrI then DmvAction.suspendOneYear else DmvAction.none
    | RestrictionSection.s23575_3 => DmvAction.suspendOneYear
    | RestrictionSection.s23700 => DmvAction.suspendOneYear
    | RestrictionSection.none => DmvAction.none
  else DmvAction.none

#guard isUnlawful { act := Act.rentLeaseLend, restriction := RestrictionSection.s13352, actorKnew := true } == true
#guard isUnlawful { act := Act.rentLeaseLend, restriction := RestrictionSection.s13352, actorKnew := true, vehicleHasFunctioningInterlock := true } == false
#guard isUnlawful { act := Act.rentLeaseLend, restriction := RestrictionSection.s13352, actorKnew := false } == false
#guard isUnlawful { act := Act.rentLeaseLend, restriction := RestrictionSection.none, actorKnew := true } == false
#guard isUnlawful { act := Act.failToNotify, restriction := RestrictionSection.s23700 } == true
#guard isUnlawful { act := Act.requestToBlow, restriction := RestrictionSection.s23575_3 } == true
#guard isUnlawful { act := Act.requestToBlow } == false
#guard isUnlawful { act := Act.blowForRestricted, restriction := RestrictionSection.s13353_6 } == true
#guard isUnlawful { act := Act.tamper } == true
#guard isUnlawful { act := Act.operateWithoutInterlock, restriction := RestrictionSection.s13352_1 } == true
#guard isUnlawful { act := Act.operateWithoutInterlock, restriction := RestrictionSection.s13352_1, vehicleHasFunctioningInterlock := true } == false
#guard isUnlawful { act := Act.other, restriction := RestrictionSection.s13352 } == false
#guard isUnlawful { act := Act.tamper, year := 2018 } == false
#guard isUnlawful { act := Act.tamper, year := 2019 } == true
#guard isUnlawful { act := Act.tamper, year := 2032 } == true
#guard isUnlawful { act := Act.tamper, year := 2033 } == false
#guard maxFineCents { act := Act.tamper, convicted := true } == 500000
#guard maxFineCents { act := Act.tamper, convicted := false } == 0
#guard maxFineCents { act := Act.other, convicted := true } == 0
#guard dmvAction { act := Act.operateWithoutInterlock, restriction := RestrictionSection.s13352, convicted := true } == DmvAction.terminateAndSuspendOrRevoke
#guard dmvAction { act := Act.operateWithoutInterlock, restriction := RestrictionSection.s13353_75, convicted := true } == DmvAction.terminateAndSuspendOrRevoke
#guard dmvAction { act := Act.operateWithoutInterlock, restriction := RestrictionSection.s23575, s23575SubdivisionAOrI := true, convicted := true } == DmvAction.suspendOneYear
#guard dmvAction { act := Act.operateWithoutInterlock, restriction := RestrictionSection.s23575, s23575SubdivisionAOrI := false, convicted := true } == DmvAction.none
#guard dmvAction { act := Act.operateWithoutInterlock, restriction := RestrictionSection.s23575_3, convicted := true } == DmvAction.suspendOneYear
#guard dmvAction { act := Act.operateWithoutInterlock, restriction := RestrictionSection.s23700, convicted := true } == DmvAction.suspendOneYear
#guard dmvAction { act := Act.operateWithoutInterlock, restriction := RestrictionSection.s23700, convicted := false } == DmvAction.none
#guard dmvAction { act := Act.tamper, restriction := RestrictionSection.s23700, convicted := true } == DmvAction.none

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- knowingly rent to restricted person, no interlock (P01): knowingly renting to known restricted person without device
#guard (isUnlawful {act := Act.rentLeaseLend, restriction := RestrictionSection.s13352, actorKnew := true, vehicleHasFunctioningInterlock := false} == true)

-- knowingly rent, vehicle has interlock (P01): unless equipped with functioning certified device
#guard (isUnlawful {act := Act.rentLeaseLend, restriction := RestrictionSection.s13352, actorKnew := true, vehicleHasFunctioningInterlock := true} == false)

-- rent without knowledge (P01): must be knowingly to a person known to be restricted
#guard (isUnlawful {act := Act.rentLeaseLend, restriction := RestrictionSection.s23700, actorKnew := false} == false)

-- rent to unrestricted person (P01): person not restricted
#guard (isUnlawful {act := Act.rentLeaseLend, restriction := RestrictionSection.none, actorKnew := true} == false)

-- restricted person requests someone to blow (P03): (b)
#guard (isUnlawful {act := Act.requestToBlow, restriction := RestrictionSection.s23575_3} == true)

-- blow for restricted person (P04): (c)
#guard (isUnlawful {act := Act.blowForRestricted, restriction := RestrictionSection.s13353_6, actorKnew := true} == true)

-- tamper by unrestricted person (P05): (d) applies to anyone
#guard (isUnlawful {act := Act.tamper, restriction := RestrictionSection.none} == true)

-- restricted operates without interlock (P06): (e)
#guard (isUnlawful {act := Act.operateWithoutInterlock, restriction := RestrictionSection.s13352_1, vehicleHasFunctioningInterlock := false} == true)

-- restricted operates with interlock (P06): vehicle equipped with functioning device
#guard (isUnlawful {act := Act.operateWithoutInterlock, restriction := RestrictionSection.s13352_1, vehicleHasFunctioningInterlock := true} == false)

-- other act (P01 P06): not an act listed
#guard (isUnlawful {act := Act.other, restriction := RestrictionSection.s13352, actorKnew := true} == false)

-- tamper in 2018 (P14): operative January 1, 2019
#guard (isUnlawful {year := 2018, act := Act.tamper} == false)

-- tamper in 2019 (P14): operative from 2019
#guard (isUnlawful {year := 2019, act := Act.tamper} == true)

-- tamper in 2032 (P15): in effect until January 1, 2033
#guard (isUnlawful {year := 2032, act := Act.tamper} == true)

-- tamper in 2033 (P15): repealed as of January 1, 2033
#guard (isUnlawful {year := 2033, act := Act.tamper} == false)

-- fine when convicted (P07): fine of not more than $5,000
#guard (maxFineCents {act := Act.tamper, convicted := true} == 500000)

-- fine when not convicted (P07): no conviction
#guard (maxFineCents {act := Act.tamper, convicted := false} == 0)

-- DMV: 13352 restricted, convicted of (e) (P08): (g)(1)
#guard (decide (dmvAction {act := Act.operateWithoutInterlock, restriction := RestrictionSection.s13352, convicted := true} = DmvAction.terminateAndSuspendOrRevoke))

-- DMV: 13353.75 restricted, convicted of (e) (P08): (g)(1)
#guard (decide (dmvAction {act := Act.operateWithoutInterlock, restriction := RestrictionSection.s13353_75, convicted := true} = DmvAction.terminateAndSuspendOrRevoke))

-- DMV: 23700 restricted, convicted of (e) (P09): (g)(2)
#guard (decide (dmvAction {act := Act.operateWithoutInterlock, restriction := RestrictionSection.s23700, convicted := true} = DmvAction.suspendOneYear))

-- DMV: 23575(a)/(i), convicted of (e) (P09): subdivision (a) or (i) of 23575
#guard (decide (dmvAction {act := Act.operateWithoutInterlock, restriction := RestrictionSection.s23575, s23575SubdivisionAOrI := true, convicted := true} = DmvAction.suspendOneYear))

-- DMV: 23575 other subdivision (P09): (g)(2) names only subdivisions (a) or (i)
#guard (decide (dmvAction {act := Act.operateWithoutInterlock, restriction := RestrictionSection.s23575, s23575SubdivisionAOrI := false, convicted := true} = DmvAction.none))

-- DMV: 23575.3, convicted of (e) (P09): (g)(2)
#guard (decide (dmvAction {act := Act.operateWithoutInterlock, restriction := RestrictionSection.s23575_3, convicted := true} = DmvAction.suspendOneYear))

-- DMV: not convicted (P08): requires conviction
#guard (decide (dmvAction {act := Act.operateWithoutInterlock, restriction := RestrictionSection.s13352, convicted := false} = DmvAction.none))

-- DMV: convicted of tampering, not (e) (P08): only a conviction of subdivision (e)
#guard (decide (dmvAction {act := Act.tamper, restriction := RestrictionSection.s13352, convicted := true} = DmvAction.none))

end CaliforniaLaw.VEH.S23247
