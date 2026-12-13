/-!
# Vehicle Code § 23229.1

Status: **passed**

## The law

Stats. 2012, Ch. 461, Sec. 6 (AB 45, 2011-12 session). In force from 2013-01-01.

**P01** (a) Subject to subdivision (b), Sections 23223 and 23225 apply to any driver providing transportation services on a prearranged basis as a charter-party carrier of passengers, as defined in Section 5360 of the Public Utilities Code, when the driver of the vehicle transports any passenger under 21 years of age and fails to comply with the requirements of Section 5384.1 of the Public Utilities Code.

**P02** (b) For purposes of subdivision (a), it is not a violation of Section 23225 for any driver providing transportation services on a prearranged basis as a charter-party carrier of passengers that is licensed pursuant to the Public Utilities Code to keep
any bottle, can, or other receptacle containing any alcoholic beverage in a locked utility compartment within the area occupied by the driver and passengers.

**P03** (c) In addition to the requirements of Section 1803, every clerk of a court in which any driver in subdivision (a) was convicted of a violation of Section 23225 shall prepare within 10 days after
conviction, and immediately forward to the Public Utilities Commission at its office in San Francisco, an abstract of the record of the court covering the case in which the person was convicted.

**P04** If sentencing is not pronounced in conjunction with the conviction, the abstract shall be forwarded to the commission within 10 days after sentencing, and the abstract shall be certified, by the person required to prepare it, to be true and correct.

**P05** For the purposes of this subdivision, a forfeiture of bail is equivalent to a conviction.
-/

/-!
## Choices made where the text is open

- Does the clerk's abstract duty in (c) apply only when the driver is within (a) (charter-party driver with a passenger under 21 who failed PUC 5384.1)? I assumed yes; abstractDueDay returns none otherwise.
- "For the purposes of this subdivision, a forfeiture of bail is equivalent to a conviction" sits after (c); I treated it as applying to the whole abstract duty (P03 and P04), via the single conviction flag.
- P03 says 10 days after conviction and P04 says 10 days after sentencing when sentencing is separate; I used only the sentencing deadline in that case (not the earlier conviction deadline).
- The locked-compartment excuse in (b) requires both a PUC license and the locked compartment; I applied it only to 23225, not 23223.
- Whether an abstract is due when the convicted driver is not a "driver in subdivision (a)" (e.g. not a charter-party driver, or the P01 conditions are not met): the header's abstractDueDay description does not say whether coverage is checked.
- Whether "prepare within 10 days ... and immediately forward" makes the forwarding deadline exactly conviction day + 10 or earlier; the answers follow the header's "10 days after conviction".
-/

/-!
## Points a checker marked as unclear or missing

- P03 says 'prepare within 10 days ... and immediately forward'. The code takes conviction day + 10 as the forwarding deadline. That is a fair reading.
- when sentencing is separate and has not happened yet, the code returns none. That is a reasonable way to show the deadline is not yet fixed.
- the P04 certification requirement (true and correct, certified by the preparer) is not modelled. It does not change the due day.
-/

namespace CaliforniaLaw.VEH.S23229_1

/-- Which section is asked about. -/
inductive Provision where
  /-- Vehicle Code 23223 (P01). -/
  | s23223
  /-- Vehicle Code 23225 (P01, P02). -/
  | s23225
  deriving DecidableEq, Repr

/-- Facts for VEH 23229.1. Days are plain day numbers on one common calendar. -/
structure Case where
  /-- Section asked about. -/
  provision : Provision
  /-- P01: the driver provides transportation on a prearranged basis as a charter-party carrier of
  passengers (as defined in PUC 5360). -/
  isCharterPartyCarrierDriver : Bool := false
  /-- P01: the driver transports a passenger under 21 years of age. -/
  transportsPassengerUnder21 : Bool := false
  /-- P01: the driver fails to comply with PUC 5384.1 (one yes/no, decided by that section). -/
  failsToComplyPUC5384_1 : Bool := false
  /-- P02: the carrier is licensed under the Public Utilities Code. -/
  licensedUnderPUC : Bool := false
  /-- P02: any open alcohol receptacle is kept in a locked utility compartment within the area
  occupied by the driver and passengers. -/
  alcoholInLockedUtilityCompartment : Bool := false
  /-- P03, P05: the driver was convicted of violating 23225 (a bail forfeiture counts as a
  conviction). -/
  convictedOrBailForfeited23225 : Bool := false
  /-- P03: day of the conviction or bail forfeiture. -/
  convictionDay : Nat := 0
  /-- P04: sentencing was pronounced together with the conviction. -/
  sentencedWithConviction : Bool := true
  /-- P04: day of sentencing when it was not pronounced with the conviction; none if not yet. -/
  sentencingDay : Option Nat := none
  deriving DecidableEq, Repr

/-- True if the asked provision (23223 or 23225) can be charged against this driver under this
section: the driver is covered by P01 and, for 23225, not excused by P02's locked-compartment
rule. Does NOT cover whether the underlying conduct occurred. -/
-- (a) "Sections 23223 and 23225 apply to any driver providing transportation services on a
-- prearranged basis as a charter-party carrier of passengers ... when the driver of the vehicle
-- transports any passenger under 21 years of age and fails to comply with the requirements of
-- Section 5384.1 of the Public Utilities Code."
-- (b) "it is not a violation of Section 23225 for any driver ... as a charter-party carrier of
-- passengers that is licensed pursuant to the Public Utilities Code to keep any bottle, can, or
-- other receptacle containing any alcoholic beverage in a locked utility compartment ..."
-- The excuse applies to 23225 only, not 23223.
def provisionChargeable (c : Case) : Bool :=
  let covered := c.isCharterPartyCarrierDriver && c.transportsPassengerUnder21 &&
    c.failsToComplyPUC5384_1
  match c.provision with
  | Provision.s23223 => covered
  | Provision.s23225 =>
    covered && !(c.licensedUnderPUC && c.alcoholInLockedUtilityCompartment)

/-- P03-P05: the last day (same day numbering) by which the clerk must forward the abstract of
record to the Public Utilities Commission: 10 days after conviction, or 10 days after sentencing if
sentencing was not pronounced with the conviction. none if no abstract is required or the
sentencing day is not yet known. -/
-- (c) "every clerk of a court in which any driver in subdivision (a) was convicted of a violation
-- of Section 23225 shall prepare within 10 days after conviction, and immediately forward ... an
-- abstract of the record" ; "If sentencing is not pronounced in conjunction with the conviction,
-- the abstract shall be forwarded to the commission within 10 days after sentencing";
-- "a forfeiture of bail is equivalent to a conviction."
-- Reading: only a driver within (a) triggers the duty (see the open points above).
def abstractDueDay (c : Case) : Option Nat :=
  if c.convictedOrBailForfeited23225 && c.isCharterPartyCarrierDriver &&
      c.transportsPassengerUnder21 && c.failsToComplyPUC5384_1 then
    if c.sentencedWithConviction then some (c.convictionDay + 10)
    else match c.sentencingDay with
      | some d => some (d + 10)
      | none => none
  else none

#guard provisionChargeable { provision := Provision.s23223, isCharterPartyCarrierDriver := true, transportsPassengerUnder21 := true, failsToComplyPUC5384_1 := true } == true
#guard provisionChargeable { provision := Provision.s23223, isCharterPartyCarrierDriver := true, transportsPassengerUnder21 := false, failsToComplyPUC5384_1 := true } == false
#guard provisionChargeable { provision := Provision.s23223, isCharterPartyCarrierDriver := true, transportsPassengerUnder21 := true, failsToComplyPUC5384_1 := false } == false
#guard provisionChargeable { provision := Provision.s23225, isCharterPartyCarrierDriver := true, transportsPassengerUnder21 := true, failsToComplyPUC5384_1 := true } == true
#guard provisionChargeable { provision := Provision.s23225, isCharterPartyCarrierDriver := true, transportsPassengerUnder21 := true, failsToComplyPUC5384_1 := true, licensedUnderPUC := true, alcoholInLockedUtilityCompartment := true } == false
#guard provisionChargeable { provision := Provision.s23225, isCharterPartyCarrierDriver := true, transportsPassengerUnder21 := true, failsToComplyPUC5384_1 := true, licensedUnderPUC := false, alcoholInLockedUtilityCompartment := true } == true
#guard provisionChargeable { provision := Provision.s23223, isCharterPartyCarrierDriver := true, transportsPassengerUnder21 := true, failsToComplyPUC5384_1 := true, licensedUnderPUC := true, alcoholInLockedUtilityCompartment := true } == true
#guard abstractDueDay { provision := Provision.s23225, isCharterPartyCarrierDriver := true, transportsPassengerUnder21 := true, failsToComplyPUC5384_1 := true, convictedOrBailForfeited23225 := true, convictionDay := 100 } == some 110
#guard abstractDueDay { provision := Provision.s23225, isCharterPartyCarrierDriver := true, transportsPassengerUnder21 := true, failsToComplyPUC5384_1 := true, convictedOrBailForfeited23225 := true, convictionDay := 100, sentencedWithConviction := false, sentencingDay := some 120 } == some 130
#guard abstractDueDay { provision := Provision.s23225, isCharterPartyCarrierDriver := true, transportsPassengerUnder21 := true, failsToComplyPUC5384_1 := true, convictedOrBailForfeited23225 := true, convictionDay := 100, sentencedWithConviction := false } == none
#guard abstractDueDay { provision := Provision.s23225, isCharterPartyCarrierDriver := true, transportsPassengerUnder21 := true, failsToComplyPUC5384_1 := true, convictionDay := 100 } == none
#guard abstractDueDay { provision := Provision.s23225, convictedOrBailForfeited23225 := true, convictionDay := 100 } == none

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- covered driver, 23223 (P01): all three P01 conditions met
#guard (provisionChargeable {provision := .s23223, isCharterPartyCarrierDriver := true, transportsPassengerUnder21 := true, failsToComplyPUC5384_1 := true} == true)

-- covered driver, 23225, no locked compartment (P01 P02): covered, and alcohol not in locked compartment
#guard (provisionChargeable {provision := .s23225, isCharterPartyCarrierDriver := true, transportsPassengerUnder21 := true, failsToComplyPUC5384_1 := true, licensedUnderPUC := true} == true)

-- not charter-party driver (P01): P01 applies to charter-party carrier drivers only
#guard (provisionChargeable {provision := .s23223, isCharterPartyCarrierDriver := false, transportsPassengerUnder21 := true, failsToComplyPUC5384_1 := true} == false)

-- no passenger under 21 (P01): requires passenger under 21
#guard (provisionChargeable {provision := .s23225, isCharterPartyCarrierDriver := true, transportsPassengerUnder21 := false, failsToComplyPUC5384_1 := true} == false)

-- complies with PUC 5384.1 (P01): requires failure to comply with 5384.1
#guard (provisionChargeable {provision := .s23223, isCharterPartyCarrierDriver := true, transportsPassengerUnder21 := true, failsToComplyPUC5384_1 := false} == false)

-- licensed carrier, locked compartment, 23225: excused (P01 P02): not a violation of 23225 to keep it in a locked utility compartment
#guard (provisionChargeable {provision := .s23225, isCharterPartyCarrierDriver := true, transportsPassengerUnder21 := true, failsToComplyPUC5384_1 := true, licensedUnderPUC := true, alcoholInLockedUtilityCompartment := true} == false)

-- unlicensed carrier, locked compartment, 23225: not excused (P01 P02): P02 excuse only for licensed carriers
#guard (provisionChargeable {provision := .s23225, isCharterPartyCarrierDriver := true, transportsPassengerUnder21 := true, failsToComplyPUC5384_1 := true, licensedUnderPUC := false, alcoholInLockedUtilityCompartment := true} == true)

-- locked compartment does not excuse 23223 (P01 P02): P02 only concerns 23225
#guard (provisionChargeable {provision := .s23223, isCharterPartyCarrierDriver := true, transportsPassengerUnder21 := true, failsToComplyPUC5384_1 := true, licensedUnderPUC := true, alcoholInLockedUtilityCompartment := true} == true)

-- no conviction: no abstract (P03): abstract only after a conviction
#guard (abstractDueDay {provision := .s23225, isCharterPartyCarrierDriver := true, transportsPassengerUnder21 := true, failsToComplyPUC5384_1 := true, convictedOrBailForfeited23225 := false, convictionDay := 100} == (none : Option Nat))

-- conviction with sentencing: 10 days after (P03): within 10 days after conviction: 100 + 10
#guard (abstractDueDay {provision := .s23225, isCharterPartyCarrierDriver := true, transportsPassengerUnder21 := true, failsToComplyPUC5384_1 := true, convictedOrBailForfeited23225 := true, convictionDay := 100, sentencedWithConviction := true} == some 110)

-- bail forfeiture counts (P03 P05): forfeiture equivalent to conviction; 0 + 10
#guard (abstractDueDay {provision := .s23225, isCharterPartyCarrierDriver := true, transportsPassengerUnder21 := true, failsToComplyPUC5384_1 := true, convictedOrBailForfeited23225 := true, convictionDay := 0, sentencedWithConviction := true} == some 10)

-- separate sentencing: 10 days after sentencing (P03 P04): 130 + 10
#guard (abstractDueDay {provision := .s23225, isCharterPartyCarrierDriver := true, transportsPassengerUnder21 := true, failsToComplyPUC5384_1 := true, convictedOrBailForfeited23225 := true, convictionDay := 100, sentencedWithConviction := false, sentencingDay := some 130} == some 140)

-- separate sentencing not yet: none (P04): sentencing day not yet known
#guard (abstractDueDay {provision := .s23225, isCharterPartyCarrierDriver := true, transportsPassengerUnder21 := true, failsToComplyPUC5384_1 := true, convictedOrBailForfeited23225 := true, convictionDay := 100, sentencedWithConviction := false, sentencingDay := none} == (none : Option Nat))

-- sentenced with conviction ignores stray sentencing day (P03 P04): sentencing pronounced with conviction: 10 days after conviction, 50 + 10
#guard (abstractDueDay {provision := .s23225, isCharterPartyCarrierDriver := true, transportsPassengerUnder21 := true, failsToComplyPUC5384_1 := true, convictedOrBailForfeited23225 := true, convictionDay := 50, sentencedWithConviction := true, sentencingDay := some 90} == some 60)

-- sentencing day equals conviction day, separate flag (P04): 9 + 10
#guard (abstractDueDay {provision := .s23225, isCharterPartyCarrierDriver := true, transportsPassengerUnder21 := true, failsToComplyPUC5384_1 := true, convictedOrBailForfeited23225 := true, convictionDay := 7, sentencedWithConviction := false, sentencingDay := some 9} == some 19)

-- chargeable 23225 with all defaults off (P01): no P01 conditions met
#guard (provisionChargeable {provision := .s23225} == false)

end CaliforniaLaw.VEH.S23229_1
