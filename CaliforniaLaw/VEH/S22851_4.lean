/-!
# Vehicle Code § 22851.4

Status: **passed**

## The law

Stats. 2004, Ch. 650, Sec. 13 (AB 3047, 2003-04 session). In force from 2005-01-01.

**P01** If the vehicle is determined to have a value exceeding five hundred dollars ($500) pursuant to Section 22670, the lien shall be satisfied pursuant to Sections 3067 to 3074, inclusive, of the Civil Code.
-/

namespace CaliforniaLaw.VEH.S22851_4

/-- The facts about a vehicle lien case (P01). -/
structure Case where
  /-- Value of the vehicle, in cents, as determined pursuant to Section 22670. `none` if no such value determination has been made (P01). -/
  determinedValueCents : Option Nat := none
  deriving DecidableEq, Repr

/-- Whether the lien must be satisfied under Civil Code Sections 3067 to 3074 (P01): true only if a value was determined under Section 22670 and it exceeds $500 (50000 cents). Does NOT cover how the lien is satisfied for values of $500 or less, nor any procedure inside those Civil Code sections. -/
/- "If the vehicle is determined to have a value exceeding five hundred dollars ($500)
   pursuant to Section 22670, the lien shall be satisfied pursuant to Sections 3067 to 3074,
   inclusive, of the Civil Code." Strictly greater than 50000 cents; no determination -> false. -/
def lienUnderCivilCode (c : Case) : Bool :=
  match c.determinedValueCents with
  | some v => decide (v > 50000)
  | none => false

#guard lienUnderCivilCode { determinedValueCents := some 50001 } == true
#guard lienUnderCivilCode { determinedValueCents := some 50000 } == false
#guard lienUnderCivilCode { determinedValueCents := some 49999 } == false
#guard lienUnderCivilCode { determinedValueCents := none } == false
#guard lienUnderCivilCode { determinedValueCents := some 0 } == false
#guard lienUnderCivilCode { determinedValueCents := some 1000000 } == true
#guard lienUnderCivilCode {} == false
#guard lienUnderCivilCode { determinedValueCents := some 100000 } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no determination (P01): no value determined under 22670
#guard (lienUnderCivilCode {} == false)

-- exactly $500 (P01): must exceed $500
#guard (lienUnderCivilCode {determinedValueCents := some 50000} == false)

-- $500.01 (P01): exceeds $500
#guard (lienUnderCivilCode {determinedValueCents := some 50001} == true)

-- $499.99 (P01): under $500
#guard (lienUnderCivilCode {determinedValueCents := some 49999} == false)

-- zero value (P01): not over $500
#guard (lienUnderCivilCode {determinedValueCents := some 0} == false)

-- $1000 (P01): exceeds $500
#guard (lienUnderCivilCode {determinedValueCents := some 100000} == true)

-- $501 (P01): exceeds $500
#guard (lienUnderCivilCode {determinedValueCents := some 50100} == true)

-- $500.02 (P01): exceeds $500
#guard (lienUnderCivilCode {determinedValueCents := some 50002} == true)

-- one cent (P01): not over $500
#guard (lienUnderCivilCode {determinedValueCents := some 1} == false)

-- $250 (P01): not over $500
#guard (lienUnderCivilCode {determinedValueCents := some 25000} == false)

-- $600 (P01): exceeds $500
#guard (lienUnderCivilCode {determinedValueCents := some 60000} == true)

-- $50,000 (P01): exceeds $500
#guard (lienUnderCivilCode {determinedValueCents := some 5000000} == true)

end CaliforniaLaw.VEH.S22851_4
