/-!
# Vehicle Code § 21201

Status: **passed**

## The law

Stats. 2025, Ch. 36, Sec. 1 (AB 544, 2025-26 session). In force from 2026-01-01.

**P01** (a) A person shall not operate a bicycle on a roadway unless it is equipped with a brake that will enable the operator to make one braked wheel skid on dry, level, clean pavement.

**P02** (b) A person shall not operate on the highway a bicycle equipped with handlebars so raised that the operator must elevate their hands above the level of their shoulders in order to grasp the normal steering grip area.

**P03** (c) A person shall not operate upon a highway a bicycle that is of a size that prevents the operator from safely stopping the bicycle, supporting it in an upright position with at least one foot on the ground, and restarting it in a safe manner.

**P04** (d) A bicycle operated during darkness on a highway, a sidewalk where bicycle operation is not prohibited by the local jurisdiction, or a bikeway, as defined in Section 890.4 of the Streets and Highways Code, shall be equipped with all of the following:

**P05** (1) A lamp emitting a white light that, while the bicycle is in motion, illuminates the highway, sidewalk, or bikeway in front of the bicyclist and is visible from a distance of 300 feet in front and from the sides of the bicycle.

**P06** (2) A red reflector or a solid or flashing red light with a built-in reflector on the rear that shall be visible from a distance of 500 feet to the rear when directly in front of lawful upper beams of headlamps on a motor vehicle.

**P07** (3) A white or yellow reflector on each pedal, shoe, or ankle visible from the front and rear of
the bicycle from a distance of 200 feet.

**P08** (4) A white or yellow reflector on each side forward of the center of the bicycle, and a white or red reflector on each side to the rear of the center of the bicycle, except that bicycles that are equipped with reflectorized tires on the front and the rear need not be equipped with these side reflectors.

**P09** The reflectors and reflectorized tires shall be of a type meeting requirements established by the department.

**P10** (e) A lamp or lamp combination, emitting a white light, attached to the operator and visible from a distance of 300 feet in front and from the sides of the bicycle, may be used in lieu of the lamp required by paragraph (1) of subdivision (d).

**P11** (f) An electric bicycle shall comply with paragraph (2) of subdivision (d) during all
hours.
-/

/-!
## Choices made where the text is open

- P11: "during all hours" - I require an electric bicycle to have the rear red reflector or light wherever it is operated, not only on a highway, sidewalk or bikeway. Is that intended?
- P09: the department-type requirement is one yes/no field. I require it whenever the night equipment rules apply and for an electric bicycle's rear reflector. I do not check separately whether tires or reflectors are the ones relied on.
- P01 uses "roadway" and P02/P03 use "highway"; the header has separate flags for each, so I treat them as different places.
- P04: darkness is a given flag; the section does not define when darkness starts.
- P08: if reflectorized tires are on front and rear, I drop both the front and rear side reflector requirements. The "except" could be read as dropping only the side reflectors named in (4), which is the same thing.
- P10: an operator-worn lamp replaces the front lamp for (d)(1) only; I assume it needs no further condition beyond the header flag.
- Header gap: no field for whether the brake or lamp is actually working or whether the visibility distances (300/500/200 feet) are met; they are folded into the yes/no fields.
- Electric bicycle without a rear red reflector, operated somewhere other than a highway, sidewalk or bikeway: whether P11 "during all hours" also extends the places.
- Whether reflectorsMeetDepartmentType matters outside darkness (non-electric bike in daytime).
- Inconsistent fields (onRoadway true but onHighway false, or place disagreeing with onHighway).
-/

/-!
## Points a checker marked as unclear or missing

- P11 ('during all hours') is applied to e-bikes in every place, including Place.other. Its words drop only the darkness condition. It is fair to read them as also keeping or also dropping P04's list of places (highway, sidewalk, bikeway).
- P09 is modelled as one flag, reflectorsMeetDepartmentType, for all reflectors and tires. Take an e-bike ridden in daylight whose rear reflector meets the department type but whose pedal reflectors do not. Under P11 it complies, because only (d)(2) applies in daylight. The single flag cannot be true for one reflector and false for another, so this case cannot be expressed.
-/

namespace CaliforniaLaw.VEH.S21201

/-- Where the bicycle is operated at night. -/
inductive Place where
  /-- On a highway. -/
  | highway
  /-- On a sidewalk where bicycle operation is not prohibited locally. -/
  | sidewalk
  /-- On a bikeway (Streets and Highways Code 890.4). -/
  | bikeway
  /-- Anywhere else. -/
  | other
  deriving DecidableEq, Repr

/-- A bicycle being operated (VEH 21201). -/
structure Case where
  /-- P01: where operated: on a roadway. -/
  onRoadway : Bool := false
  /-- P02, P03: operated on a highway. -/
  onHighway : Bool := false
  /-- P01: bicycle has a brake enabling the operator to make one braked wheel skid on dry, level, clean pavement. -/
  hasSkidBrake : Bool := false
  /-- P02: handlebars so raised the operator must lift hands above shoulder level to grasp the normal grip area. -/
  handlebarsAboveShoulder : Bool := false
  /-- P03: bicycle size lets operator safely stop, support it upright with a foot on the ground, and restart safely. -/
  sizeAllowsSafeStopAndRestart : Bool := true
  /-- P04: operated during darkness. -/
  duringDarkness : Bool := false
  /-- P04: place of operation. -/
  place : Place := .other
  /-- P05: bicycle has a white front lamp lighting the way ahead, visible 300 feet in front and from the sides. -/
  hasFrontLamp : Bool := false
  /-- P10: operator wears a white lamp visible 300 feet in front and from the sides (substitute for front lamp). -/
  hasOperatorWhiteLamp : Bool := false
  /-- P06: red rear reflector or solid/flashing red light with built-in reflector, visible 500 feet to the rear. -/
  hasRearRedReflectorOrLight : Bool := false
  /-- P07: white or yellow reflector on each pedal, shoe, or ankle, visible front and rear from 200 feet. -/
  hasPedalShoeAnkleReflectors : Bool := false
  /-- P08: white or yellow reflector on each side forward of center. -/
  hasFrontSideReflectors : Bool := false
  /-- P08: white or red reflector on each side rear of center. -/
  hasRearSideReflectors : Bool := false
  /-- P08: reflectorized tires on both front and rear. -/
  hasReflectorizedTiresFrontAndRear : Bool := false
  /-- P09: reflectors and reflectorized tires are of a type meeting department requirements. -/
  reflectorsMeetDepartmentType : Bool := false
  /-- P11: the bicycle is an electric bicycle. -/
  isElectricBicycle : Bool := false
  deriving DecidableEq, Repr

/-- True if operating this bicycle as described complies with every requirement of this section (P01-P11); false if any requirement is violated. Does not cover penalties. -/
-- P01: "A person shall not operate a bicycle on a roadway unless it is equipped with a brake that will enable the operator to make one braked wheel skid on dry, level, clean pavement."
-- P02: "A person shall not operate on the highway a bicycle equipped with handlebars so raised that the operator must elevate their hands above the level of their shoulders ..."
-- P03: "A person shall not operate upon a highway a bicycle that is of a size that prevents the operator from safely stopping the bicycle, supporting it in an upright position ..., and restarting it in a safe manner."
-- P04-P08: "A bicycle operated during darkness on a highway, a sidewalk where bicycle operation is not prohibited ..., or a bikeway ... shall be equipped with all of the following: (1) a lamp ... (2) A red reflector or ... red light ... (3) A white or yellow reflector on each pedal, shoe, or ankle ... (4) A white or yellow reflector on each side forward of the center ..., and a white or red reflector on each side to the rear of the center ..., except that bicycles that are equipped with reflectorized tires on the front and the rear need not be equipped with these side reflectors."
-- P09: "The reflectors and reflectorized tires shall be of a type meeting requirements established by the department."
-- P10: "A lamp or lamp combination, emitting a white light, attached to the operator ... may be used in lieu of the lamp required by paragraph (1) of subdivision (d)."
-- P11: "An electric bicycle shall comply with paragraph (2) of subdivision (d) during all hours."
-- Plain reading: P11 applies to an electric bicycle wherever and whenever operated, and P09's type
-- requirement is applied to the reflectors whenever they are required.
def complies (c : Case) : Bool :=
  let brakeOk := !c.onRoadway || c.hasSkidBrake
  let handlebarsOk := !c.onHighway || !c.handlebarsAboveShoulder
  let sizeOk := !c.onHighway || c.sizeAllowsSafeStopAndRestart
  let nightPlace := match c.place with
    | Place.other => false
    | _ => true
  let lampOk := c.hasFrontLamp || c.hasOperatorWhiteLamp
  let sideOk := (c.hasFrontSideReflectors && c.hasRearSideReflectors) || c.hasReflectorizedTiresFrontAndRear
  let nightOk := !(c.duringDarkness && nightPlace)
    || (lampOk && c.hasRearRedReflectorOrLight && c.hasPedalShoeAnkleReflectors && sideOk
        && c.reflectorsMeetDepartmentType)
  let ebikeOk := !c.isElectricBicycle || (c.hasRearRedReflectorOrLight && c.reflectorsMeetDepartmentType)
  brakeOk && handlebarsOk && sizeOk && nightOk && ebikeOk

def tBase : Case :=
  { duringDarkness := true, place := Place.highway, hasFrontLamp := true, hasRearRedReflectorOrLight := true,
    hasPedalShoeAnkleReflectors := true, hasFrontSideReflectors := true, hasRearSideReflectors := true,
    reflectorsMeetDepartmentType := true }

#guard complies {} = true
#guard complies { onRoadway := true } = false
#guard complies { onRoadway := true, hasSkidBrake := true } = true
#guard complies { onHighway := true, handlebarsAboveShoulder := true } = false
#guard complies { onHighway := false, handlebarsAboveShoulder := true } = true
#guard complies { onHighway := true, sizeAllowsSafeStopAndRestart := false } = false
#guard complies { onHighway := true } = true
#guard complies tBase = true
#guard complies { tBase with duringDarkness := false, hasFrontLamp := false } = true
#guard complies { tBase with place := Place.other, hasFrontLamp := false } = true
#guard complies { tBase with hasFrontLamp := false } = false
#guard complies { tBase with hasFrontLamp := false, hasOperatorWhiteLamp := true } = true
#guard complies { tBase with hasRearRedReflectorOrLight := false } = false
#guard complies { tBase with hasPedalShoeAnkleReflectors := false } = false
#guard complies { tBase with hasRearSideReflectors := false } = false
#guard complies { tBase with hasRearSideReflectors := false, hasFrontSideReflectors := false, hasReflectorizedTiresFrontAndRear := true } = true
#guard complies { tBase with reflectorsMeetDepartmentType := false } = false
#guard complies { tBase with place := Place.sidewalk, hasFrontLamp := false } = false
#guard complies { isElectricBicycle := true } = false
#guard complies { isElectricBicycle := true, hasRearRedReflectorOrLight := true, reflectorsMeetDepartmentType := true } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- day, roadway, good brake (P01): all daytime requirements met
#guard (complies {onRoadway := true, onHighway := true, hasSkidBrake := true, place := .highway} == true)

-- day, roadway, no brake (P01): brake required on roadway
#guard (complies {onRoadway := true, onHighway := true, hasSkidBrake := false, place := .highway} == false)

-- off roadway, no brake (P01): brake rule applies on roadway only
#guard (complies {onRoadway := false, onHighway := false, hasSkidBrake := false, place := .other} == true)

-- ape-hanger handlebars on highway (P02): hands above shoulders
#guard (complies {onRoadway := true, onHighway := true, hasSkidBrake := true, handlebarsAboveShoulder := true, place := .highway} == false)

-- wrong size on highway (P03): size must allow safe stop and restart
#guard (complies {onRoadway := true, onHighway := true, hasSkidBrake := true, sizeAllowsSafeStopAndRestart := false, place := .highway} == false)

-- dark highway, fully equipped (P04 P05 P06 P07 P08 P09): all darkness equipment present
#guard (complies {onRoadway := true, onHighway := true, hasSkidBrake := true, duringDarkness := true, place := .highway, hasFrontLamp := true, hasRearRedReflectorOrLight := true, hasPedalShoeAnkleReflectors := true, hasFrontSideReflectors := true, hasRearSideReflectors := true, reflectorsMeetDepartmentType := true} == true)

-- dark, operator-worn lamp instead (P10): operator lamp may be used in lieu
#guard (complies {onRoadway := true, onHighway := true, hasSkidBrake := true, duringDarkness := true, place := .highway, hasFrontLamp := false, hasOperatorWhiteLamp := true, hasRearRedReflectorOrLight := true, hasPedalShoeAnkleReflectors := true, hasFrontSideReflectors := true, hasRearSideReflectors := true, reflectorsMeetDepartmentType := true} == true)

-- dark, no front lamp of either kind (P05 P10): front lamp required
#guard (complies {onRoadway := true, onHighway := true, hasSkidBrake := true, duringDarkness := true, place := .highway, hasFrontLamp := false, hasOperatorWhiteLamp := false, hasRearRedReflectorOrLight := true, hasPedalShoeAnkleReflectors := true, hasFrontSideReflectors := true, hasRearSideReflectors := true, reflectorsMeetDepartmentType := true} == false)

-- dark, no rear red (P06): rear red required
#guard (complies {onRoadway := true, onHighway := true, hasSkidBrake := true, duringDarkness := true, place := .highway, hasFrontLamp := true, hasRearRedReflectorOrLight := false, hasPedalShoeAnkleReflectors := true, hasFrontSideReflectors := true, hasRearSideReflectors := true, reflectorsMeetDepartmentType := true} == false)

-- dark, no pedal reflectors (P07): pedal/shoe/ankle reflectors required
#guard (complies {onRoadway := true, onHighway := true, hasSkidBrake := true, duringDarkness := true, place := .highway, hasFrontLamp := true, hasRearRedReflectorOrLight := true, hasPedalShoeAnkleReflectors := false, hasFrontSideReflectors := true, hasRearSideReflectors := true, reflectorsMeetDepartmentType := true} == false)

-- dark, reflectorized tires instead of side reflectors (P08): tires excuse side reflectors
#guard (complies {onRoadway := true, onHighway := true, hasSkidBrake := true, duringDarkness := true, place := .highway, hasFrontLamp := true, hasRearRedReflectorOrLight := true, hasPedalShoeAnkleReflectors := true, hasFrontSideReflectors := false, hasRearSideReflectors := false, hasReflectorizedTiresFrontAndRear := true, reflectorsMeetDepartmentType := true} == true)

-- dark, no side reflectors, no tires (P08): side reflectors required
#guard (complies {onRoadway := true, onHighway := true, hasSkidBrake := true, duringDarkness := true, place := .highway, hasFrontLamp := true, hasRearRedReflectorOrLight := true, hasPedalShoeAnkleReflectors := true, hasFrontSideReflectors := false, hasRearSideReflectors := false, reflectorsMeetDepartmentType := true} == false)

-- dark, only front side reflectors (P08): rear side reflectors also required
#guard (complies {onRoadway := true, onHighway := true, hasSkidBrake := true, duringDarkness := true, place := .highway, hasFrontLamp := true, hasRearRedReflectorOrLight := true, hasPedalShoeAnkleReflectors := true, hasFrontSideReflectors := true, hasRearSideReflectors := false, reflectorsMeetDepartmentType := true} == false)

-- dark, reflectors not department type (P09): reflectors must meet department type
#guard (complies {onRoadway := true, onHighway := true, hasSkidBrake := true, duringDarkness := true, place := .highway, hasFrontLamp := true, hasRearRedReflectorOrLight := true, hasPedalShoeAnkleReflectors := true, hasFrontSideReflectors := true, hasRearSideReflectors := true, reflectorsMeetDepartmentType := false} == false)

-- dark sidewalk, no equipment (P04): darkness rules apply on sidewalks
#guard (complies {onRoadway := false, onHighway := false, hasSkidBrake := true, duringDarkness := true, place := .sidewalk} == false)

-- dark bikeway, no equipment (P04): darkness rules apply on bikeways
#guard (complies {onRoadway := false, onHighway := false, hasSkidBrake := true, duringDarkness := true, place := .bikeway} == false)

-- dark elsewhere, no equipment (P04): darkness rules limited to highway, sidewalk, bikeway
#guard (complies {onRoadway := false, onHighway := false, hasSkidBrake := true, duringDarkness := true, place := .other} == true)

-- day highway, no lights (P04): lighting only in darkness
#guard (complies {onRoadway := true, onHighway := true, hasSkidBrake := true, duringDarkness := false, place := .highway} == true)

-- e-bike daytime highway, no rear red (P11 P06): e-bike needs rear red at all hours
#guard (complies {onRoadway := true, onHighway := true, hasSkidBrake := true, place := .highway, isElectricBicycle := true, hasRearRedReflectorOrLight := false, reflectorsMeetDepartmentType := true} == false)

-- e-bike daytime highway, rear red (P11 P06): rear red present; other darkness equipment not needed by day
#guard (complies {onRoadway := true, onHighway := true, hasSkidBrake := true, place := .highway, isElectricBicycle := true, hasRearRedReflectorOrLight := true, reflectorsMeetDepartmentType := true} == true)

-- dark, front lamp and operator lamp, no brake (P01 P04): brake still required
#guard (complies {onRoadway := true, onHighway := true, hasSkidBrake := false, duringDarkness := true, place := .highway, hasFrontLamp := true, hasOperatorWhiteLamp := true, hasRearRedReflectorOrLight := true, hasPedalShoeAnkleReflectors := true, hasFrontSideReflectors := true, hasRearSideReflectors := true, reflectorsMeetDepartmentType := true} == false)

end CaliforniaLaw.VEH.S21201
