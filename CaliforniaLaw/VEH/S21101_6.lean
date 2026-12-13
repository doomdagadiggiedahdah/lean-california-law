/-!
# Vehicle Code § 21101.6

Status: **passed**

## The law

Stats. 1987, Ch. 689, Sec. 3. In force from 1990-01-01.

**P01** Notwithstanding Section 21101, local authorities may not place gates or other selective devices on any street which deny or restrict the access of certain members of the public to the street, while permitting others unrestricted access to the street.

**P02** This section is not intended to make a change in the existing law, but is intended to codify the decision of the Court of Appeal in City of Lafayette v.

**P03** County of Contra Costa (91 Cal.

**P04** App. 3d 749).
This section shall become operative on January 1, 1990.
-/

/-!
## Choices made where the text is open

- The section is operative only from 1990-01-01 (P04), but the header's Case has no date field, so the operative date is not modelled.
- "Gates or other selective devices" is taken to be any device; whether a given device is "selective" is left to the caller's facts.
-/

/-!
## Points a checker marked as unclear or missing

- whether the device is a 'gate or other selective device' is folded into the restriction facts. That is a fair reading.
- the operative date of January 1, 1990 (P04) is not modeled. There is no date fact, so a device placed before 1990 is still reported as forbidden under this section.
-/

namespace CaliforniaLaw.VEH.S21101_6

/-- A street device placed by local authorities (P01). -/
structure Case where
  /-- The device (gate or other selective device) was placed on a street by a local authority (P01). -/
  placedByLocalAuthority : Bool := false
  /-- The device is placed on a street (P01). -/
  onStreet : Bool := false
  /-- The device denies or restricts access to the street for certain members of the public (P01). -/
  deniesOrRestrictsSome : Bool := false
  /-- The device permits other members of the public unrestricted access to the same street (P01). -/
  othersUnrestricted : Bool := false
  deriving DecidableEq, Repr

/-- True if the section forbids local authorities from placing this device (P01). Does NOT cover
other street-closure powers (e.g. under other sections) or remedies. -/
-- "Notwithstanding Section 21101, local authorities may not place gates or other selective
-- devices on any street which deny or restrict the access of certain members of the public to
-- the street, while permitting others unrestricted access to the street."
-- All four facts must hold together (the "while" joins restriction and unrestricted access).
def forbidden (c : Case) : Bool :=
  c.placedByLocalAuthority && c.onStreet && c.deniesOrRestrictsSome && c.othersUnrestricted

#guard forbidden { placedByLocalAuthority := true, onStreet := true, deniesOrRestrictsSome := true, othersUnrestricted := true }
#guard !forbidden { onStreet := true, deniesOrRestrictsSome := true, othersUnrestricted := true }
#guard !forbidden { placedByLocalAuthority := true, deniesOrRestrictsSome := true, othersUnrestricted := true }
#guard !forbidden { placedByLocalAuthority := true, onStreet := true, othersUnrestricted := true }
#guard !forbidden { placedByLocalAuthority := true, onStreet := true, deniesOrRestrictsSome := true }
#guard !forbidden {}
#guard !forbidden { placedByLocalAuthority := true, onStreet := true }
#guard !forbidden { deniesOrRestrictsSome := true, othersUnrestricted := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all elements of a selective gate (P01): local authority places a selective device on a street restricting some while others pass freely
#guard (forbidden {placedByLocalAuthority := true, onStreet := true, deniesOrRestrictsSome := true, othersUnrestricted := true} == true)

-- not placed by local authority (P01): P01 restrains only local authorities
#guard (forbidden {placedByLocalAuthority := false, onStreet := true, deniesOrRestrictsSome := true, othersUnrestricted := true} == false)

-- not on a street (P01): P01 covers devices on a street
#guard (forbidden {placedByLocalAuthority := true, onStreet := false, deniesOrRestrictsSome := true, othersUnrestricted := true} == false)

-- restricts nobody (P01): device must deny or restrict access of certain members of the public
#guard (forbidden {placedByLocalAuthority := true, onStreet := true, deniesOrRestrictsSome := false, othersUnrestricted := true} == false)

-- no one has unrestricted access (P01): selectivity requires permitting others unrestricted access
#guard (forbidden {placedByLocalAuthority := true, onStreet := true, deniesOrRestrictsSome := true, othersUnrestricted := false} == false)

-- all false (P01): no element present
#guard (forbidden {} == false)

-- only local authority placement (P01): other elements missing
#guard (forbidden {placedByLocalAuthority := true} == false)

-- private party selective gate on street (P01): not a local authority
#guard (forbidden {onStreet := true, deniesOrRestrictsSome := true, othersUnrestricted := true} == false)

-- local authority, off street, non-selective (P01): not on street and no one has unrestricted access
#guard (forbidden {placedByLocalAuthority := true, deniesOrRestrictsSome := true} == false)

-- selective but neither street nor restriction (P01): missing street and restriction
#guard (forbidden {placedByLocalAuthority := true, othersUnrestricted := true} == false)

-- on street, local authority, but neither selective element (P01): neither restricts some nor lets others through
#guard (forbidden {placedByLocalAuthority := true, onStreet := true} == false)

-- restricts some but not local and not street (P01): missing authority and street
#guard (forbidden {deniesOrRestrictsSome := true, othersUnrestricted := true} == false)

end CaliforniaLaw.VEH.S21101_6
