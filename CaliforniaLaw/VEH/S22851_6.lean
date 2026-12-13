/-!
# Vehicle Code § 22851.6

Status: **passed**

## The law

Stats. 2004, Ch. 650, Sec. 14 (AB 3047, 2003-04 session). In force from 2005-01-01.

**P01** (a) Lienholders who acquire a vehicle subject to Section 22851.2 shall satisfy their lien pursuant to Sections 22851.8 and 22851.10 if the vehicle has a value not exceeding five hundred dollars ($500), as determined pursuant to Section 22670.

**P02** (b) All forms required by Sections 22851.8 and 22851.10 shall be prescribed by the Department of Motor Vehicles.

**P03** The language used in the notices and declarations shall be simple and nontechnical.
-/

/-!
## Points a checker marked as unclear or missing

- P02-P03 (DMV-prescribed forms, simple and nontechnical language) are not modeled.
-/

namespace CaliforniaLaw.VEH.S22851_6

/-- Facts about a lienholder and a vehicle (P01). -/
structure Case where
  /-- The lienholder acquired the vehicle subject to Section 22851.2 (P01). -/
  acquiredSubjectTo22851_2 : Bool := false
  /-- Value of the vehicle in cents, as determined under Section 22670 (P01). -/
  valueCents : Nat := 0
  deriving DecidableEq, Repr

/-- Whether the lienholder must satisfy its lien under Sections 22851.8 and 22851.10
(vehicle acquired under 22851.2 and value not exceeding $500). Does NOT cover other cases. -/
/- "Lienholders who acquire a vehicle subject to Section 22851.2 shall satisfy their lien
   pursuant to Sections 22851.8 and 22851.10 if the vehicle has a value not exceeding five
   hundred dollars ($500), as determined pursuant to Section 22670." Exactly $500 qualifies. -/
def mustUseSections22851_8_and_10 (c : Case) : Bool :=
  c.acquiredSubjectTo22851_2 && decide (c.valueCents ≤ 50000)

#guard mustUseSections22851_8_and_10 { acquiredSubjectTo22851_2 := true, valueCents := 50000 } == true
#guard mustUseSections22851_8_and_10 { acquiredSubjectTo22851_2 := true, valueCents := 50001 } == false
#guard mustUseSections22851_8_and_10 { acquiredSubjectTo22851_2 := true, valueCents := 49999 } == true
#guard mustUseSections22851_8_and_10 { acquiredSubjectTo22851_2 := true, valueCents := 0 } == true
#guard mustUseSections22851_8_and_10 { acquiredSubjectTo22851_2 := false, valueCents := 100 } == false
#guard mustUseSections22851_8_and_10 { acquiredSubjectTo22851_2 := false, valueCents := 60000 } == false
#guard mustUseSections22851_8_and_10 {} == false
#guard mustUseSections22851_8_and_10 { acquiredSubjectTo22851_2 := true, valueCents := 1000000 } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- exactly $500 (P01): value not exceeding $500 includes $500
#guard (mustUseSections22851_8_and_10 {acquiredSubjectTo22851_2 := true, valueCents := 50000} == true)

-- $499.99 (P01): under $500
#guard (mustUseSections22851_8_and_10 {acquiredSubjectTo22851_2 := true, valueCents := 49999} == true)

-- $500.01 (P01): exceeds $500
#guard (mustUseSections22851_8_and_10 {acquiredSubjectTo22851_2 := true, valueCents := 50001} == false)

-- $100 (P01): well under $500
#guard (mustUseSections22851_8_and_10 {acquiredSubjectTo22851_2 := true, valueCents := 10000} == true)

-- zero value (P01): zero does not exceed $500
#guard (mustUseSections22851_8_and_10 {acquiredSubjectTo22851_2 := true, valueCents := 0} == true)

-- $1000 (P01): exceeds $500
#guard (mustUseSections22851_8_and_10 {acquiredSubjectTo22851_2 := true, valueCents := 100000} == false)

-- not under 22851.2, $500 (P01): only vehicles subject to 22851.2
#guard (mustUseSections22851_8_and_10 {acquiredSubjectTo22851_2 := false, valueCents := 50000} == false)

-- not under 22851.2, $100 (P01): only vehicles subject to 22851.2
#guard (mustUseSections22851_8_and_10 {acquiredSubjectTo22851_2 := false, valueCents := 10000} == false)

-- not under 22851.2, $600 (P01): neither condition met
#guard (mustUseSections22851_8_and_10 {acquiredSubjectTo22851_2 := false, valueCents := 60000} == false)

-- defaults (P01): not acquired under 22851.2
#guard (mustUseSections22851_8_and_10 {} == false)

-- $499 (P01): under $500
#guard (mustUseSections22851_8_and_10 {acquiredSubjectTo22851_2 := true, valueCents := 49900} == true)

-- $501 (P01): over $500
#guard (mustUseSections22851_8_and_10 {acquiredSubjectTo22851_2 := true, valueCents := 50100} == false)

end CaliforniaLaw.VEH.S22851_6
