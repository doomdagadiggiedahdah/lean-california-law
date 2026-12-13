/-!
# Vehicle Code § 21356.5

Status: **passed**

## The law

Stats. 1997, Ch. 150, Sec. 2 (AB 296, 1997-98 session). In force from 1998-01-01.

**P01** Local authorities may place signs, mirrors, or other visual or audible devices at exits from alleys that are under their jurisdiction to warn drivers to watch for pedestrians and bicyclists on the sidewalk prior to exiting the alley.
-/

/-!
## Choices made where the text is open

- Reading: a placement outside the listed conditions (not local authority, not its own alley, not at an exit, other device kind, or not warning) is treated as not authorized by this section; other law may still allow it.
- "visual or audible devices" is read as any device of kind sign, mirror, otherVisual or audible.
-/

namespace CaliforniaLaw.VEH.S21356_5

/-- Kind of device proposed (P01). -/
inductive DeviceKind where
  /-- A sign. -/
  | sign
  /-- A mirror. -/
  | mirror
  /-- Some other visual device. -/
  | otherVisual
  /-- Some audible device. -/
  | audible
  /-- Anything else (not a sign, mirror, or visual/audible device). -/
  | other
  deriving DecidableEq, Repr

/-- One proposed placement of a device (P01). -/
structure Case where
  /-- The placing body is a local authority (P01). -/
  isLocalAuthority : Bool := false
  /-- The alley is under that local authority's jurisdiction (P01). -/
  alleyUnderJurisdiction : Bool := false
  /-- The device is placed at an exit from the alley (P01). -/
  atAlleyExit : Bool := false
  /-- Kind of device (P01). -/
  device : DeviceKind := DeviceKind.other
  /-- The device's purpose is to warn drivers, before exiting the alley, to watch for pedestrians and bicyclists on the sidewalk (P01). -/
  warnsDriversOfSidewalkPedestriansAndBicyclists : Bool := false
  deriving DecidableEq, Repr

/-- Helper: the device is one of the kinds named in the law. -/
def deviceListed (d : DeviceKind) : Bool :=
  match d with
  | DeviceKind.sign => true
  | DeviceKind.mirror => true
  | DeviceKind.otherVisual => true
  | DeviceKind.audible => true
  | DeviceKind.other => false

/-- True if the section authorizes this placement (permission only; true means the local authority is allowed to, not required to). Does NOT cover funding, design standards, or other laws. -/
-- "Local authorities may place signs, mirrors, or other visual or audible devices at exits from
-- alleys that are under their jurisdiction to warn drivers to watch for pedestrians and bicyclists
-- on the sidewalk prior to exiting the alley."
-- All conditions must hold; anything else is simply not authorized by this section.
def placementAuthorized (c : Case) : Bool :=
  c.isLocalAuthority && c.alleyUnderJurisdiction && c.atAlleyExit &&
  deviceListed c.device && c.warnsDriversOfSidewalkPedestriansAndBicyclists

#guard placementAuthorized { isLocalAuthority := true, alleyUnderJurisdiction := true, atAlleyExit := true, device := DeviceKind.sign, warnsDriversOfSidewalkPedestriansAndBicyclists := true } = true
#guard placementAuthorized { isLocalAuthority := true, alleyUnderJurisdiction := true, atAlleyExit := true, device := DeviceKind.mirror, warnsDriversOfSidewalkPedestriansAndBicyclists := true } = true
#guard placementAuthorized { isLocalAuthority := true, alleyUnderJurisdiction := true, atAlleyExit := true, device := DeviceKind.audible, warnsDriversOfSidewalkPedestriansAndBicyclists := true } = true
#guard placementAuthorized { isLocalAuthority := true, alleyUnderJurisdiction := true, atAlleyExit := true, device := DeviceKind.otherVisual, warnsDriversOfSidewalkPedestriansAndBicyclists := true } = true
#guard placementAuthorized { isLocalAuthority := true, alleyUnderJurisdiction := true, atAlleyExit := true, device := DeviceKind.other, warnsDriversOfSidewalkPedestriansAndBicyclists := true } = false
#guard placementAuthorized { isLocalAuthority := false, alleyUnderJurisdiction := true, atAlleyExit := true, device := DeviceKind.sign, warnsDriversOfSidewalkPedestriansAndBicyclists := true } = false
#guard placementAuthorized { isLocalAuthority := true, alleyUnderJurisdiction := false, atAlleyExit := true, device := DeviceKind.sign, warnsDriversOfSidewalkPedestriansAndBicyclists := true } = false
#guard placementAuthorized { isLocalAuthority := true, alleyUnderJurisdiction := true, atAlleyExit := false, device := DeviceKind.sign, warnsDriversOfSidewalkPedestriansAndBicyclists := true } = false
#guard placementAuthorized { isLocalAuthority := true, alleyUnderJurisdiction := true, atAlleyExit := true, device := DeviceKind.sign, warnsDriversOfSidewalkPedestriansAndBicyclists := false } = false
#guard placementAuthorized {} = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- sign all met (P01): signs authorized
#guard (placementAuthorized {isLocalAuthority := true, alleyUnderJurisdiction := true, atAlleyExit := true, device := DeviceKind.sign, warnsDriversOfSidewalkPedestriansAndBicyclists := true} == true)

-- mirror all met (P01): mirrors authorized
#guard (placementAuthorized {isLocalAuthority := true, alleyUnderJurisdiction := true, atAlleyExit := true, device := DeviceKind.mirror, warnsDriversOfSidewalkPedestriansAndBicyclists := true} == true)

-- other visual all met (P01): other visual devices
#guard (placementAuthorized {isLocalAuthority := true, alleyUnderJurisdiction := true, atAlleyExit := true, device := DeviceKind.otherVisual, warnsDriversOfSidewalkPedestriansAndBicyclists := true} == true)

-- audible all met (P01): audible devices
#guard (placementAuthorized {isLocalAuthority := true, alleyUnderJurisdiction := true, atAlleyExit := true, device := DeviceKind.audible, warnsDriversOfSidewalkPedestriansAndBicyclists := true} == true)

-- other device (P01): not a listed device
#guard (placementAuthorized {isLocalAuthority := true, alleyUnderJurisdiction := true, atAlleyExit := true, device := DeviceKind.other, warnsDriversOfSidewalkPedestriansAndBicyclists := true} == false)

-- not local authority (P01): local authorities only
#guard (placementAuthorized {isLocalAuthority := false, alleyUnderJurisdiction := true, atAlleyExit := true, device := DeviceKind.sign, warnsDriversOfSidewalkPedestriansAndBicyclists := true} == false)

-- alley not under jurisdiction (P01): alleys under their jurisdiction
#guard (placementAuthorized {isLocalAuthority := true, alleyUnderJurisdiction := false, atAlleyExit := true, device := DeviceKind.sign, warnsDriversOfSidewalkPedestriansAndBicyclists := true} == false)

-- not at exit (P01): at exits from alleys
#guard (placementAuthorized {isLocalAuthority := true, alleyUnderJurisdiction := true, atAlleyExit := false, device := DeviceKind.mirror, warnsDriversOfSidewalkPedestriansAndBicyclists := true} == false)

-- wrong purpose (P01): must warn drivers of sidewalk pedestrians and bicyclists
#guard (placementAuthorized {isLocalAuthority := true, alleyUnderJurisdiction := true, atAlleyExit := true, device := DeviceKind.sign, warnsDriversOfSidewalkPedestriansAndBicyclists := false} == false)

-- defaults (P01): nothing met
#guard (placementAuthorized ({} : Case) == false)

-- audible not at exit (P01): at exits only
#guard (placementAuthorized {isLocalAuthority := true, alleyUnderJurisdiction := true, atAlleyExit := false, device := DeviceKind.audible, warnsDriversOfSidewalkPedestriansAndBicyclists := true} == false)

-- not local, other device (P01): two failures
#guard (placementAuthorized {isLocalAuthority := false, alleyUnderJurisdiction := true, atAlleyExit := true, device := DeviceKind.other, warnsDriversOfSidewalkPedestriansAndBicyclists := true} == false)

end CaliforniaLaw.VEH.S21356_5
