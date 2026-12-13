/-!
# Vehicle Code § 22511.5

Status: **passed**

## The law

Stats. 2010, Ch. 478, Sec. 11 (AB 2777, 2009-10 session). In force from 2011-01-01.

**P01** (a) (1) A disabled person or disabled veteran displaying special license plates issued under Section 5007 or a distinguishing placard issued under Section 22511.55 or 22511.59 is allowed to park for unlimited periods in any of the following zones:

**P02** (A) In any restricted zone described in paragraph (5) of subdivision (a)
of Section 21458 or on streets upon which preferential parking privileges and height limits have been given pursuant to Section 22507.

**P03** (B) In any parking zone that is restricted as to the length of time parking is permitted as indicated by a sign erected pursuant to a local ordinance.

**P04** (2) A disabled person or disabled veteran is allowed to park in any metered parking space without being required to pay parking meter fees.

**P05** (3) This subdivision does not apply to a zone for which state law or ordinance absolutely prohibits stopping, parking, or standing of all vehicles, or which the law or ordinance reserves for special types of vehicles, or to the parking of a vehicle that is involved in the operation of a street vending business.

**P06** (b) A disabled person or
disabled veteran is allowed to park a motor vehicle displaying a special disabled person license plate or placard issued by a foreign jurisdiction with the same parking privileges authorized in this code for any motor vehicle displaying a special license plate or a distinguishing placard issued by the Department of Motor Vehicles.
-/

/-!
## Choices made where the text is open

- P05 says "This subdivision does not apply" (subdivision (a)). It is unclear whether the same exclusions limit the foreign-plate privilege in (b), which gives "the same parking privileges". I applied the exclusions to foreign displays too.
- P05 exclusions are applied to the meter exemption (a)(2) as well, as part of subdivision (a).
- "reserves for special types of vehicles" and "street vending business" may need a court to decide in a given case; the header gives them as facts.
- The header's mustPayMeter note says "false only when metered ... false also when not metered"; I read it as: pay only if metered and not exempt.
- P01 reads "unlimited periods": the rule only allows unlimited time; any other limits (e.g. a time limit on the person's use of the zone) are not in this section.
- Metered space with no plate or placard displayed: P04 speaks of "a disabled person" without mentioning a display, unlike P01.
-/

/-!
## Points a checker marked as unclear or missing

- The P05 exclusions are applied to foreign-jurisdiction displays under P06. That is a fair reading of 'same parking privileges'.
- Someone could argue the display requirement in P01 and the display-based wording of P06 carry over to P04. The text of P04 itself does not contain it.
- P04 ((a)(2), meter fees) does not itself say 'displaying' a plate or placard, unlike (a)(1). The code requires only disabled status for the meter exemption. This is a fair textual reading, though (a)(2) could be read together with (a)(1)'s display requirement.
-/

namespace CaliforniaLaw.VEH.S22511_5

/-- What special plate or placard the vehicle displays. -/
inductive Display where
  /-- Special license plate under Section 5007 (P01). -/
  | californiaPlate
  /-- Distinguishing placard under Section 22511.55 or 22511.59 (P01). -/
  | californiaPlacard
  /-- Special disabled person plate or placard issued by a foreign jurisdiction (P06). -/
  | foreignJurisdiction
  /-- None of these. -/
  | none
  deriving DecidableEq, Repr

/-- One disabled person or disabled veteran parking one motor vehicle in one zone. -/
structure Case where
  /-- The driver or passenger is a disabled person or disabled veteran (P01, P06). -/
  disabledPersonOrVeteran : Bool := true
  /-- What plate or placard is displayed (P01, P06). -/
  display : Display := .californiaPlacard
  /-- The zone is restricted under Section 21458(a)(5) or is a street with preferential parking and height limits under Section 22507 (P02). -/
  restrictedOrPreferentialZone : Bool := false
  /-- The zone limits the length of time parking is permitted, as shown by a sign under a local ordinance (P03). -/
  timeLimitedZone : Bool := false
  /-- The space is a metered parking space (P04). -/
  metered : Bool := false
  /-- State law or ordinance absolutely prohibits stopping, parking or standing of all vehicles in the zone (P05). -/
  absolutelyProhibited : Bool := false
  /-- The law or ordinance reserves the zone for special types of vehicles (P05). -/
  reservedForSpecialVehicles : Bool := false
  /-- The vehicle is involved in the operation of a street vending business (P05). -/
  streetVending : Bool := false
  deriving DecidableEq, Repr

/- P01, P06: a disabled person or veteran displaying a California plate or placard, or (P06) a foreign one. (helper) -/
def qualifies (c : Case) : Bool :=
  c.disabledPersonOrVeteran && c.display != Display.none

/- P05: "This subdivision does not apply to a zone for which state law or ordinance absolutely prohibits stopping, parking, or standing of all vehicles, or which the law or ordinance reserves for special types of vehicles, or to the parking of a vehicle that is involved in the operation of a street vending business."
   Reading: "or" joins three separate exclusions; any one removes the privilege. (helper) -/
def excluded (c : Case) : Bool :=
  c.absolutelyProhibited || c.reservedForSpecialVehicles || c.streetVending

/-- True if the person may park for unlimited periods in this zone under this section: displays a qualifying plate or placard, and the zone is a restricted/preferential zone or a time-limited zone, and no P05 exclusion applies. Does NOT cover meter fees. -/
/- P01: "is allowed to park for unlimited periods in any of the following zones: (A) restricted zone ... or preferential parking ...; (B) any parking zone that is restricted as to the length of time parking is permitted". -/
def unlimitedTimeAllowed (c : Case) : Bool :=
  qualifies c && (c.restrictedOrPreferentialZone || c.timeLimitedZone) && !excluded c

/-- True if the person must still pay the parking meter fee: false only when the space is metered, the person qualifies, and no P05 exclusion applies; false also when the space is not metered. Does NOT cover time limits. -/
-- Note: per (a)(2) no plate or placard display is needed for the meter exemption, only disabled status.
/- P04: "A disabled person or disabled veteran is allowed to park in any metered parking space without being required to pay parking meter fees."
   Paragraph (2) has no display requirement, unlike (1); only disabled status matters. P05 exclusions still apply to the subdivision. -/
def mustPayMeter (c : Case) : Bool :=
  c.metered && !(c.disabledPersonOrVeteran && !excluded c)

#guard unlimitedTimeAllowed { restrictedOrPreferentialZone := true } = true
#guard unlimitedTimeAllowed { timeLimitedZone := true } = true
#guard unlimitedTimeAllowed {} = false
#guard unlimitedTimeAllowed { timeLimitedZone := true, display := .none } = false
#guard unlimitedTimeAllowed { timeLimitedZone := true, display := .foreignJurisdiction } = true
#guard unlimitedTimeAllowed { timeLimitedZone := true, display := .californiaPlate } = true
#guard unlimitedTimeAllowed { timeLimitedZone := true, disabledPersonOrVeteran := false } = false
#guard unlimitedTimeAllowed { timeLimitedZone := true, absolutelyProhibited := true } = false
#guard unlimitedTimeAllowed { timeLimitedZone := true, reservedForSpecialVehicles := true } = false
#guard unlimitedTimeAllowed { timeLimitedZone := true, streetVending := true } = false
#guard mustPayMeter { metered := true } = false
#guard mustPayMeter { metered := true, display := .none } = false
#guard mustPayMeter { metered := true, display := .none, streetVending := true } = true
#guard mustPayMeter { metered := true, streetVending := true } = true
#guard mustPayMeter { metered := false, display := .none } = false
#guard mustPayMeter { metered := true, disabledPersonOrVeteran := false } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- placard in time-limited zone (P01 P03): unlimited periods in time-limited zone
#guard (unlimitedTimeAllowed {timeLimitedZone := true} == true)

-- placard in restricted zone (P01 P02): listed zone
#guard (unlimitedTimeAllowed {restrictedOrPreferentialZone := true} == true)

-- no listed zone (P01): not one of the zones
#guard (unlimitedTimeAllowed {} == false)

-- California plate (P01 P03): Section 5007 plate qualifies
#guard (unlimitedTimeAllowed {timeLimitedZone := true, display := .californiaPlate} == true)

-- foreign placard (P06 P03): same privileges as DMV plate or placard
#guard (unlimitedTimeAllowed {timeLimitedZone := true, display := .foreignJurisdiction} == true)

-- nothing displayed (P01): must display plate or placard
#guard (unlimitedTimeAllowed {timeLimitedZone := true, display := .none} == false)

-- absolutely prohibited zone (P05): exclusion
#guard (unlimitedTimeAllowed {timeLimitedZone := true, absolutelyProhibited := true} == false)

-- reserved for special vehicles (P05): exclusion
#guard (unlimitedTimeAllowed {restrictedOrPreferentialZone := true, reservedForSpecialVehicles := true} == false)

-- street vending (P05): exclusion
#guard (unlimitedTimeAllowed {timeLimitedZone := true, streetVending := true} == false)

-- not disabled (P01): only disabled person or veteran
#guard (unlimitedTimeAllowed {timeLimitedZone := true, disabledPersonOrVeteran := false} == false)

-- metered space, placard (P04): no meter fees
#guard (mustPayMeter {metered := true} == false)

-- not metered (P04): no meter
#guard (mustPayMeter {} == false)

-- metered, street vending (P04 P05): subdivision does not apply
#guard (mustPayMeter {metered := true, streetVending := true} == true)

-- metered, absolutely prohibited (P04 P05): subdivision does not apply
#guard (mustPayMeter {metered := true, absolutelyProhibited := true} == true)

-- metered, not disabled (P04): privilege only for disabled person or veteran
#guard (mustPayMeter {metered := true, disabledPersonOrVeteran := false} == true)

-- metered, foreign placard (P04 P06): same privileges
#guard (mustPayMeter {metered := true, display := .foreignJurisdiction} == false)

-- audit 1 case 0 (whole section): Paragraph (1) makes its privilege depend on displaying a plate or placard. Paragraph (2) has no display requirement and is given to any disabled person or disabled veteran. A parking meter space is not a P05 excluded zone, so this person does not have to pay, and mustPayMeter is false.
#guard (mustPayMeter { metered := true, display := .none } == false)

end CaliforniaLaw.VEH.S22511_5
