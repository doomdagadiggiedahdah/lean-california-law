/-!
# Commercial Code § 9105.1

Status: **passed**

## The law

Stats. 2023, Ch. 210, Sec. 27 (SB 95, 2023-24 session). In force from 2024-01-01.

**P01** (a) A person has control of electronic money if each of the following conditions is satisfied:

**P02** (1) The electronic money, a record attached to or logically associated with the electronic money, or a system in which the electronic money is recorded gives the person all of the following:

**P03** (A) Power to avail itself of substantially all the benefit from the electronic money.

**P04** (B) Exclusive power, subject to subdivision (b), to do both of the following:

**P05** (i) Prevent others from availing
themselves of substantially all the benefit from the electronic money.

**P06** (ii) Transfer control of the electronic money to another person or cause another person to obtain control of other electronic money as a result of the transfer of the electronic money.

**P07** (2) The electronic money, a record attached to or logically associated with the electronic money, or a system in which the electronic money is recorded enables the person readily to identify itself in any way, including by name, identifying number, cryptographic key, office, or account number, as having the powers under paragraph (1).

**P08** (b) Subject to subdivision (c), a power is exclusive under clauses (i) and (ii) of subparagraph (B) of paragraph (1) of subdivision (a) even
if either of the following is true:

**P09** (1) The electronic money, a record attached to or logically
associated with the electronic money, or a system in which the electronic money is recorded limits the use of the electronic money or has a protocol programmed to cause a change, including a transfer or loss of control.

**P10** (2) The power is shared with another person.

**P11** (c) A power of a person is not shared with another person under paragraph (2) of subdivision (b) and the person’s power is not exclusive if each of the following conditions is satisfied:

**P12** (1) The person can exercise the power only if the power also is exercised by the other person.

**P13** (2) Either of the following is true:

**P14** (A) The
other person can exercise the power without exercise of the power by the person.

**P15** (B) The other person is the transferor to the person of an interest in the electronic money.

**P16** (d) If a person has the powers specified in clauses (i) and (ii) of subparagraph (B) of paragraph (1) of subdivision (a), the powers are presumed to be exclusive.

**P17** (e) A person has control of electronic money if another person, other than the transferor to the person of an interest in the electronic money, satisfies either of the following conditions:

**P18** (1) The other person has control of the electronic money and acknowledges that it has control on behalf of the person.

**P19** (2) The other person obtains control of the electronic money after having acknowledged that it will obtain control of the electronic money on behalf of the person.
-/

/-!
## Choices made where the text is open

- Subdivision (d) only presumes exclusivity; who bears the burden to rebut it and with what facts is not given. The rule treats the powers as exclusive unless the (c) conditions are met.
- Does (c) apply only when the power is actually shared (powerSharedWithOther), or whenever its two conditions are met? The rule applies it whenever the conditions are met and does not use powerSharedWithOther.
- Is control under (e) independent of (a), i.e. does the person need no powers of their own? Read as an independent alternative route.
- The header has no field for the sub-case where the (a) powers come from the money, a record, or the system (all three are treated alike); no missing fact, just noting it.
-/

/-!
## Points a checker marked as unclear or missing

- P16 - the (d) presumption of exclusivity is treated as rebutted only by (c); no other rebuttal facts exist, fair.
- P11-P15 - (c) is evaluated per power; the case has a single set of (c) fields for both powers (i) and (ii), so a case where (c) defeats only one of them cannot be expressed separately (though either defeat removes control, so the result is the same).
-/

namespace CaliforniaLaw.COM.S9105_1

/-- Facts about a person and electronic money (COM 9105.1). -/
structure Case where
  /-- (a)(1)(A) P03: the money, an attached/associated record, or the recording system gives the person power to avail itself of substantially all the benefit from the money. -/
  hasPowerToAvailBenefit : Bool := false
  /-- (a)(1)(B)(i) P05: the person has power to prevent others from availing themselves of substantially all the benefit. -/
  hasPowerToPreventOthers : Bool := false
  /-- (a)(1)(B)(ii) P06: the person has power to transfer control, or cause another to obtain control of other electronic money as a result of the transfer. -/
  hasPowerToTransfer : Bool := false
  /-- (a)(2) P07: the money, record or system enables the person readily to identify itself (name, number, key, office, account number, etc.) as having those powers. -/
  canReadilyIdentifySelf : Bool := false
  /-- (b)(2) P10: the person's power is shared with another person. (Use limits or programmed protocols under (b)(1) do not defeat exclusivity.) -/
  powerSharedWithOther : Bool := false
  /-- (c)(1) P12: the person can exercise the power only if the other person also exercises it. -/
  personCanActOnlyWithOther : Bool := false
  /-- (c)(2)(A) P14: the other person can exercise the power without the person exercising it. -/
  otherCanActWithoutPerson : Bool := false
  /-- (c)(2)(B) P15: the sharing other person is the transferor to the person of an interest in the electronic money. -/
  sharingOtherIsTransferor : Bool := false
  /-- (e)(1) P18: another person has control and acknowledges it has control on behalf of the person. -/
  otherHasControlAcknowledgesForPerson : Bool := false
  /-- (e)(2) P19: another person obtains control after having acknowledged it will obtain control on behalf of the person. -/
  otherObtainsControlAfterAcknowledging : Bool := false
  /-- (e) P17: that acknowledging other person is the transferor to the person of an interest in the money (then (e) does not apply). -/
  acknowledgingPersonIsTransferor : Bool := false
  deriving DecidableEq, Repr

/-- Helper: the (c) conditions that make the power not shared and not exclusive. -/
/- (c) "A power of a person is not shared with another person under paragraph (2) of subdivision (b) and the
   person's power is not exclusive if each of the following conditions is satisfied: (1) The person can exercise
   the power only if the power also is exercised by the other person. (2) Either of the following is true:
   (A) The other person can exercise the power without exercise of the power by the person.
   (B) The other person is the transferor to the person of an interest in the electronic money."
   "Each" joins (1) and (2); "either" inside (2) is an or. -/
def exclusivityDefeated (c : Case) : Bool :=
  c.personCanActOnlyWithOther && (c.otherCanActWithoutPerson || c.sharingOtherIsTransferor)

/-- Helper: control under (a). -/
/- (a) "A person has control of electronic money if each of the following conditions is satisfied: (1) ... gives
   the person all of the following: (A) Power to avail itself of substantially all the benefit ... (B) Exclusive
   power, subject to subdivision (b), to do both of the following: (i) Prevent others ... (ii) Transfer control ...
   (2) ... enables the person readily to identify itself ..."
   (b) "a power is exclusive ... even if ... limits the use ... or has a protocol ... (2) The power is shared with
   another person." Subject to (c). (d) "the powers are presumed to be exclusive."
   Reading: exclusive unless (c) applies; sharing (b)(2) and limits (b)(1) never defeat it by themselves.
   The presumption in (d) is treated as unrebutted because the facts have no rebuttal field. -/
def controlUnderA (c : Case) : Bool :=
  c.hasPowerToAvailBenefit && c.hasPowerToPreventOthers && c.hasPowerToTransfer
    && !exclusivityDefeated c && c.canReadilyIdentifySelf

/-- Helper: control under (e). -/
/- (e) "A person has control of electronic money if another person, other than the transferor to the person of an
   interest in the electronic money, satisfies either of the following conditions: (1) The other person has
   control of the electronic money and acknowledges that it has control on behalf of the person. (2) The other
   person obtains control ... after having acknowledged that it will obtain control ... on behalf of the person." -/
def controlUnderE (c : Case) : Bool :=
  (c.otherHasControlAcknowledgesForPerson || c.otherObtainsControlAfterAcknowledging)
    && !c.acknowledgingPersonIsTransferor

/-- Whether the person has control of the electronic money under (a)-(d) or (e). True = has control. Does not cover priority or perfection. -/
/- (a) and (e) are separate "has control" routes, so either one suffices. -/
def hasControl (c : Case) : Bool :=
  controlUnderA c || controlUnderE c

def fullA : Case :=
  { hasPowerToAvailBenefit := true, hasPowerToPreventOthers := true,
    hasPowerToTransfer := true, canReadilyIdentifySelf := true }

#guard hasControl fullA = true
#guard hasControl {} = false
#guard hasControl { fullA with hasPowerToAvailBenefit := false } = false
#guard hasControl { fullA with hasPowerToPreventOthers := false } = false
#guard hasControl { fullA with hasPowerToTransfer := false } = false
#guard hasControl { fullA with canReadilyIdentifySelf := false } = false
#guard hasControl { fullA with powerSharedWithOther := true } = true
#guard hasControl { fullA with powerSharedWithOther := true, personCanActOnlyWithOther := true } = true
#guard hasControl { fullA with personCanActOnlyWithOther := true, otherCanActWithoutPerson := true } = false
#guard hasControl { fullA with personCanActOnlyWithOther := true, sharingOtherIsTransferor := true } = false
#guard hasControl { fullA with otherCanActWithoutPerson := true } = true
#guard hasControl { otherHasControlAcknowledgesForPerson := true } = true
#guard hasControl { otherObtainsControlAfterAcknowledging := true } = true
#guard hasControl { otherHasControlAcknowledgesForPerson := true, acknowledgingPersonIsTransferor := true } = false
#guard hasControl { fullA with canReadilyIdentifySelf := false, otherHasControlAcknowledgesForPerson := true } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all powers, not shared (P01-P07 P16): (a) met; exclusivity presumed
#guard (hasControl {hasPowerToAvailBenefit := true, hasPowerToPreventOthers := true, hasPowerToTransfer := true, canReadilyIdentifySelf := true} == true)

-- no benefit power (P03): (a)(1)(A) missing
#guard (hasControl {hasPowerToPreventOthers := true, hasPowerToTransfer := true, canReadilyIdentifySelf := true} == false)

-- no prevent power (P05): (a)(1)(B)(i) missing
#guard (hasControl {hasPowerToAvailBenefit := true, hasPowerToTransfer := true, canReadilyIdentifySelf := true} == false)

-- no transfer power (P06): (a)(1)(B)(ii) missing
#guard (hasControl {hasPowerToAvailBenefit := true, hasPowerToPreventOthers := true, canReadilyIdentifySelf := true} == false)

-- cannot identify self (P07): (a)(2) missing
#guard (hasControl {hasPowerToAvailBenefit := true, hasPowerToPreventOthers := true, hasPowerToTransfer := true} == false)

-- shared power, still exclusive (P10): (b)(2) sharing does not defeat exclusivity
#guard (hasControl {hasPowerToAvailBenefit := true, hasPowerToPreventOthers := true, hasPowerToTransfer := true, canReadilyIdentifySelf := true, powerSharedWithOther := true} == true)

-- shared, needs other, other acts alone (P11 P12 P14): (c)(1) and (c)(2)(A): not exclusive
#guard (hasControl {hasPowerToAvailBenefit := true, hasPowerToPreventOthers := true, hasPowerToTransfer := true, canReadilyIdentifySelf := true, powerSharedWithOther := true, personCanActOnlyWithOther := true, otherCanActWithoutPerson := true} == false)

-- shared, needs other, other is transferor (P11 P12 P15): (c)(1) and (c)(2)(B): not exclusive
#guard (hasControl {hasPowerToAvailBenefit := true, hasPowerToPreventOthers := true, hasPowerToTransfer := true, canReadilyIdentifySelf := true, powerSharedWithOther := true, personCanActOnlyWithOther := true, sharingOtherIsTransferor := true} == false)

-- shared, needs other, neither (A) nor (B) (P11 P13): (c)(2) not met, so sharing allowed
#guard (hasControl {hasPowerToAvailBenefit := true, hasPowerToPreventOthers := true, hasPowerToTransfer := true, canReadilyIdentifySelf := true, powerSharedWithOther := true, personCanActOnlyWithOther := true} == true)

-- shared, person can act alone, other can too (P11 P12): (c)(1) not met
#guard (hasControl {hasPowerToAvailBenefit := true, hasPowerToPreventOthers := true, hasPowerToTransfer := true, canReadilyIdentifySelf := true, powerSharedWithOther := true, otherCanActWithoutPerson := true} == true)

-- custodian has control and acknowledges (P17 P18): (e)(1)
#guard (hasControl {otherHasControlAcknowledgesForPerson := true} == true)

-- custodian obtains control after acknowledging (P17 P19): (e)(2)
#guard (hasControl {otherObtainsControlAfterAcknowledging := true} == true)

-- acknowledging person is transferor (P17): (e) excludes the transferor
#guard (hasControl {otherHasControlAcknowledgesForPerson := true, acknowledgingPersonIsTransferor := true} == false)

-- non-exclusive shared power but custodian path (P11 P17 P18): (e) independent route
#guard (hasControl {hasPowerToAvailBenefit := true, hasPowerToPreventOthers := true, hasPowerToTransfer := true, canReadilyIdentifySelf := true, powerSharedWithOther := true, personCanActOnlyWithOther := true, otherCanActWithoutPerson := true, otherHasControlAcknowledgesForPerson := true} == true)

-- nothing (P01 P17): no route satisfied
#guard (hasControl {} == false)

end CaliforniaLaw.COM.S9105_1
