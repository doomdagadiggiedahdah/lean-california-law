/-!
# Vehicle Code § 21964

Status: **passed**

## The law

Stats. 1968, Ch. 461. In force from between 1968-01-01 and 1970-01-01 (exact day not in files).

**P01** No person, other than those totally or partially blind, shall carry or use on any highway or in any public building, public facility, or other public place, a predominantly white cane (with or without a red tip).
-/

/-!
## Choices made where the text is open

- "Predominantly white" is taken as the plain fact `caneWhite`; how much white is enough is not defined.
- Whether a person claiming to be blind must prove it is not addressed; `personBlind` is treated as a given fact.
-/

namespace CaliforniaLaw.VEH.S21964

/-- Facts about a person carrying or using a cane (VEH 21964). -/
structure Case where
  /-- True if the person is totally or partially blind (P01). -/
  personBlind : Bool := false
  /-- True if the cane is predominantly white, with or without a red tip (P01). -/
  caneWhite : Bool := false
  /-- True if the person carries or uses it on a highway, in a public building, public facility, or other public place (P01). -/
  inPublicPlace : Bool := false
  deriving DecidableEq, Repr

/-- True if the conduct is prohibited by this section. Does NOT cover penalties. -/
-- "No person, other than those totally or partially blind, shall carry or use on any highway or
-- in any public building, public facility, or other public place, a predominantly white cane
-- (with or without a red tip)."
def prohibited (c : Case) : Bool :=
  !c.personBlind && c.caneWhite && c.inPublicPlace

#guard prohibited { caneWhite := true, inPublicPlace := true }
#guard !(prohibited { personBlind := true, caneWhite := true, inPublicPlace := true })
#guard !(prohibited { caneWhite := false, inPublicPlace := true })
#guard !(prohibited { caneWhite := true, inPublicPlace := false })
#guard !(prohibited {})
#guard !(prohibited { personBlind := true })
#guard !(prohibited { personBlind := true, caneWhite := true })
#guard !(prohibited { inPublicPlace := true })

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- sighted, white cane, public (P01): non-blind person carrying white cane in public
#guard (prohibited {personBlind := false, caneWhite := true, inPublicPlace := true} == true)

-- blind, white cane, public (P01): blind persons excepted
#guard (prohibited {personBlind := true, caneWhite := true, inPublicPlace := true} == false)

-- sighted, white cane, private (P01): only public places
#guard (prohibited {personBlind := false, caneWhite := true, inPublicPlace := false} == false)

-- sighted, other cane, public (P01): only white canes
#guard (prohibited {personBlind := false, caneWhite := false, inPublicPlace := true} == false)

-- blind, white cane, private (P01): excepted and not public
#guard (prohibited {personBlind := true, caneWhite := true, inPublicPlace := false} == false)

-- blind, other cane, public (P01): not white cane
#guard (prohibited {personBlind := true, caneWhite := false, inPublicPlace := true} == false)

-- blind, other cane, private (P01): nothing applies
#guard (prohibited {personBlind := true, caneWhite := false, inPublicPlace := false} == false)

-- sighted, other cane, private (P01): nothing applies
#guard (prohibited {personBlind := false, caneWhite := false, inPublicPlace := false} == false)

-- defaults (P01): no white cane, not public
#guard (prohibited {} == false)

-- only white and public set (P01): default not blind
#guard (prohibited {caneWhite := true, inPublicPlace := true} == true)

-- only white set (P01): not in public
#guard (prohibited {caneWhite := true} == false)

-- only public set (P01): not a white cane
#guard (prohibited {inPublicPlace := true} == false)

end CaliforniaLaw.VEH.S21964
