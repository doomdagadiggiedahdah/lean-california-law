/-!
# Vehicle Code § 21211

Status: **passed**

## The law

Stats. 2001, Ch. 127, Sec. 7 (SB 46, 2001-02 session). In force from 2001-07-30.

**P01** (a) No person may stop, stand, sit, or loiter upon any class I bikeway, as defined in subdivision (a) of Section 890.4 of the Streets and Highways Code, or any other public or private bicycle path or trail, if the stopping, standing, sitting, or loitering impedes or blocks the normal and reasonable movement of any bicyclist.

**P02** (b) No person may place or park any bicycle, vehicle, or any other object upon any bikeway or bicycle path or trail, as specified in subdivision (a), which impedes or blocks the normal and reasonable movement of any bicyclist unless the placement or parking is necessary for safe operation or is otherwise in compliance with the law.

**P03** (c) This section does not apply to drivers or owners of utility or public utility vehicles, as provided in Section 22512.

**P04** (d) This section does not apply to owners or drivers of vehicles who make brief stops while engaged in the delivery of newspapers to customers along the person’s route.

**P05** (e) This section does not apply to the driver or owner of a rubbish or garbage truck while actually engaged in the collection of rubbish or garbage within a business or residence district if the front turn signal lamps at each side of the vehicle are being flashed simultaneously and the rear turn signal lamps at each side of the vehicle are being flashed simultaneously.

**P06** (f) This section does not apply to the driver or owner of a tow vehicle while actually engaged in the towing of a vehicle if the front turn signal lamps at each side of the vehicle are being flashed simultaneously and the rear turn signal lamps at each side of the vehicle are being flashed simultaneously.
-/

/-!
## Choices made where the text is open

- The (c) utility vehicle exemption depends on Section 22512, which is not in the file; the header supplies it as one yes/no. Is that enough, or are there conditions (for example only while working) that need a header field?
- (d) exempts "brief stops" for newspaper delivery. I applied it to both (a) and (b); should a newspaper vehicle that parks (not a brief stop) be exempt from (b)? The `newspaperDeliveryBriefStop` field decides.
- (e)/(f): the signal condition is applied to each of garbage and tow exemptions separately, and "each side" is one yes/no per front/rear. Confirm.
- (b) "unless ... necessary for safe operation or is otherwise in compliance with the law": either one is enough. Confirm.
- In (a) it is unclear whether "impedes or blocks" attaches to the stopping only or also to the location; I required both location and impedance.
- Whether the newspaper (P04), garbage (P05) and tow (P06) exemptions, phrased for vehicle drivers/owners, reach a person who stops, stands, sits or loiters on foot under P01; left out.
-/

/-!
## Points a checker marked as unclear or missing

- the 'within a business or residence district' condition of P05 is merged into the garbageTruckCollecting flag rather than modeled separately. That is correct only if the flag is set accordingly.
- 'brief' for the newspaper stop and the details of Section 22512 for utility vehicles are single input flags.
-/

namespace CaliforniaLaw.VEH.S21211

/-- What the person did (P01, P02). -/
inductive Act where
  /-- Stopped, stood, sat, or loitered (P01). -/
  | stopStandSitLoiter
  /-- Placed or parked a bicycle, vehicle, or other object (P02). -/
  | placeOrPark
  /-- Anything else. -/
  | other
  deriving DecidableEq, Repr

/-- A situation on a bikeway or path. -/
structure Case where
  /-- The act done (P01, P02). -/
  act : Act := Act.other
  /-- It was on a class I bikeway or any other public or private bicycle path or trail (P01, P02). -/
  onBikewayOrPath : Bool := false
  /-- The act impeded or blocked the normal and reasonable movement of a bicyclist (P01, P02). -/
  impedesBicyclist : Bool := false
  /-- For placing/parking: the placement was necessary for safe operation (P02). -/
  necessaryForSafeOperation : Bool := false
  /-- For placing/parking: the placement was otherwise in compliance with the law (P02). -/
  otherwiseLawful : Bool := false
  /-- The person is the driver or owner of a utility or public utility vehicle as provided in Section 22512 (not in the file; one yes/no) (P03). -/
  utilityVehicleExempt : Bool := false
  /-- The vehicle is making a brief stop while its owner or driver is delivering newspapers along their route (P04). -/
  newspaperDeliveryBriefStop : Bool := false
  /-- The person is the driver or owner of a rubbish or garbage truck actually collecting rubbish or garbage within a business or residence district (P05). -/
  garbageTruckCollecting : Bool := false
  /-- The vehicle is a tow vehicle actually engaged in towing a vehicle (P06). -/
  towVehicleTowing : Bool := false
  /-- The front turn signal lamps at each side are flashed simultaneously (P05, P06). -/
  frontSignalsFlashing : Bool := false
  /-- The rear turn signal lamps at each side are flashed simultaneously (P05, P06). -/
  rearSignalsFlashing : Bool := false
  deriving DecidableEq, Repr

/-- Whether the person violates Section 21211 (a) or (b), after applying the exemptions in (c) to (f). Does NOT cover penalties. -/
-- (a) "No person may stop, stand, sit, or loiter upon any class I bikeway ... or any other public or
-- private bicycle path or trail, if the stopping, standing, sitting, or loitering impedes or blocks the
-- normal and reasonable movement of any bicyclist."
-- (b) "No person may place or park any bicycle, vehicle, or any other object upon any bikeway ... which
-- impedes or blocks the normal and reasonable movement of any bicyclist unless the placement or parking
-- is necessary for safe operation or is otherwise in compliance with the law."
-- (c) "This section does not apply to drivers or owners of utility or public utility vehicles"
-- (d) "... owners or drivers of vehicles who make brief stops while engaged in the delivery of newspapers"
-- (e) "... rubbish or garbage truck while actually engaged in the collection ... if the front turn signal
-- lamps ... flashed simultaneously and the rear turn signal lamps ... flashed simultaneously."
-- (f) same signal condition for a tow vehicle actually engaged in towing.
-- Reading: each exemption applies to both (a) and (b); the signal condition attaches to (e) and (f) each;
-- "necessary for safe operation or otherwise lawful" is either one sufficient.
def exempt (c : Case) : Bool :=
  c.utilityVehicleExempt
    || c.newspaperDeliveryBriefStop
    || (c.garbageTruckCollecting && c.frontSignalsFlashing && c.rearSignalsFlashing)
    || (c.towVehicleTowing && c.frontSignalsFlashing && c.rearSignalsFlashing)

def violates (c : Case) : Bool :=
  let ruleA := c.act == Act.stopStandSitLoiter && c.onBikewayOrPath && c.impedesBicyclist
  let ruleB := c.act == Act.placeOrPark && c.onBikewayOrPath && c.impedesBicyclist
                && !(c.necessaryForSafeOperation || c.otherwiseLawful)
  (ruleA || ruleB) && !exempt c

#guard violates { act := Act.stopStandSitLoiter, onBikewayOrPath := true, impedesBicyclist := true } = true
#guard violates { act := Act.stopStandSitLoiter, onBikewayOrPath := true, impedesBicyclist := false } = false
#guard violates { act := Act.stopStandSitLoiter, onBikewayOrPath := false, impedesBicyclist := true } = false
#guard violates { act := Act.placeOrPark, onBikewayOrPath := true, impedesBicyclist := true } = true
#guard violates { act := Act.placeOrPark, onBikewayOrPath := true, impedesBicyclist := true, necessaryForSafeOperation := true } = false
#guard violates { act := Act.placeOrPark, onBikewayOrPath := true, impedesBicyclist := true, otherwiseLawful := true } = false
#guard violates { act := Act.other, onBikewayOrPath := true, impedesBicyclist := true } = false
#guard violates { act := Act.stopStandSitLoiter, onBikewayOrPath := true, impedesBicyclist := true, utilityVehicleExempt := true } = false
#guard violates { act := Act.stopStandSitLoiter, onBikewayOrPath := true, impedesBicyclist := true, newspaperDeliveryBriefStop := true } = false
#guard violates { act := Act.stopStandSitLoiter, onBikewayOrPath := true, impedesBicyclist := true, garbageTruckCollecting := true, frontSignalsFlashing := true, rearSignalsFlashing := true } = false
#guard violates { act := Act.stopStandSitLoiter, onBikewayOrPath := true, impedesBicyclist := true, garbageTruckCollecting := true, frontSignalsFlashing := true } = true
#guard violates { act := Act.placeOrPark, onBikewayOrPath := true, impedesBicyclist := true, towVehicleTowing := true, frontSignalsFlashing := true, rearSignalsFlashing := true } = false
#guard violates { act := Act.placeOrPark, onBikewayOrPath := true, impedesBicyclist := true, towVehicleTowing := true, rearSignalsFlashing := true } = true
#guard violates { act := Act.stopStandSitLoiter, onBikewayOrPath := true, impedesBicyclist := true, frontSignalsFlashing := true, rearSignalsFlashing := true } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- standing on path blocking cyclist (P01): P01 forbids stopping/standing that impedes a bicyclist on a bike path
#guard (violates {act := Act.stopStandSitLoiter, onBikewayOrPath := true, impedesBicyclist := true} == true)

-- standing on path not blocking (P01): P01 only applies if it impedes or blocks a bicyclist
#guard (violates {act := Act.stopStandSitLoiter, onBikewayOrPath := true, impedesBicyclist := false} == false)

-- standing off path blocking (P01): P01 only covers bikeways and bicycle paths or trails
#guard (violates {act := Act.stopStandSitLoiter, onBikewayOrPath := false, impedesBicyclist := true} == false)

-- standing, necessary for safety does not excuse P01 (P01 P02): the safe-operation exception is only in P02 for placing/parking
#guard (violates {act := Act.stopStandSitLoiter, onBikewayOrPath := true, impedesBicyclist := true, necessaryForSafeOperation := true} == true)

-- parked object blocking cyclist (P02): P02 forbids placing or parking that impedes a bicyclist
#guard (violates {act := Act.placeOrPark, onBikewayOrPath := true, impedesBicyclist := true} == true)

-- parked object not blocking (P02): P02 requires impeding or blocking
#guard (violates {act := Act.placeOrPark, onBikewayOrPath := true, impedesBicyclist := false} == false)

-- parked off bike path (P02): P02 only covers bikeways or bicycle paths or trails
#guard (violates {act := Act.placeOrPark, onBikewayOrPath := false, impedesBicyclist := true} == false)

-- parking necessary for safe operation (P02): P02 unless necessary for safe operation
#guard (violates {act := Act.placeOrPark, onBikewayOrPath := true, impedesBicyclist := true, necessaryForSafeOperation := true} == false)

-- parking otherwise lawful (P02): P02 unless otherwise in compliance with the law
#guard (violates {act := Act.placeOrPark, onBikewayOrPath := true, impedesBicyclist := true, otherwiseLawful := true} == false)

-- other act (P01 P02): neither prohibited act was done
#guard (violates {act := Act.other, onBikewayOrPath := true, impedesBicyclist := true} == false)

-- utility vehicle (P02 P03): section does not apply to utility vehicle drivers/owners
#guard (violates {act := Act.placeOrPark, onBikewayOrPath := true, impedesBicyclist := true, utilityVehicleExempt := true} == false)

-- newspaper brief stop (P02 P04): section does not apply to brief newspaper delivery stops
#guard (violates {act := Act.placeOrPark, onBikewayOrPath := true, impedesBicyclist := true, newspaperDeliveryBriefStop := true} == false)

-- garbage truck, all signals flashing (P02 P05): P05 exemption met: front and rear flashing
#guard (violates {act := Act.placeOrPark, onBikewayOrPath := true, impedesBicyclist := true, garbageTruckCollecting := true, frontSignalsFlashing := true, rearSignalsFlashing := true} == false)

-- garbage truck, only front flashing (P02 P05): P05 needs rear lamps flashing too
#guard (violates {act := Act.placeOrPark, onBikewayOrPath := true, impedesBicyclist := true, garbageTruckCollecting := true, frontSignalsFlashing := true, rearSignalsFlashing := false} == true)

-- garbage truck, only rear flashing (P02 P05): P05 needs front lamps flashing too
#guard (violates {act := Act.placeOrPark, onBikewayOrPath := true, impedesBicyclist := true, garbageTruckCollecting := true, frontSignalsFlashing := false, rearSignalsFlashing := true} == true)

-- garbage truck, no signals (P02 P05): P05 exemption requires flashing signals
#guard (violates {act := Act.placeOrPark, onBikewayOrPath := true, impedesBicyclist := true, garbageTruckCollecting := true} == true)

-- tow vehicle, all signals flashing (P02 P06): P06 exemption met
#guard (violates {act := Act.placeOrPark, onBikewayOrPath := true, impedesBicyclist := true, towVehicleTowing := true, frontSignalsFlashing := true, rearSignalsFlashing := true} == false)

-- tow vehicle, only front flashing (P02 P06): P06 needs rear lamps flashing too
#guard (violates {act := Act.placeOrPark, onBikewayOrPath := true, impedesBicyclist := true, towVehicleTowing := true, frontSignalsFlashing := true} == true)

-- tow vehicle, only rear flashing (P02 P06): P06 needs front lamps flashing too
#guard (violates {act := Act.placeOrPark, onBikewayOrPath := true, impedesBicyclist := true, towVehicleTowing := true, rearSignalsFlashing := true} == true)

-- flashers but not garbage or tow (P02 P05 P06): flashing alone is no exemption
#guard (violates {act := Act.placeOrPark, onBikewayOrPath := true, impedesBicyclist := true, frontSignalsFlashing := true, rearSignalsFlashing := true} == true)

end CaliforniaLaw.VEH.S21211
