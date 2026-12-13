/-!
# Code of Civil Procedure § 487.025

Status: **passed**

## The law

Stats. 1982, Ch. 1198, Sec. 47.5. In force from 1983-07-01.

**P01** (a) The recording of a homestead declaration (as defined in Section 704.910) does not limit or affect the right of a plaintiff to attach the declared homestead described in the homestead declaration, whether the homestead declaration is recorded before or after the declared homestead is attached.

**P02** (b) An attachment lien attaches to a homestead (as defined in Section 704.710) in the amount of any surplus over the total of the following:

**P03** (1) All liens and encumbrances on the homestead at the time the
attachment lien is created.

**P04** (2) The homestead exemption set forth in Section 704.730.

**P05** (c) Nothing in subdivision (a) or (b) limits the right of the defendant to an exemption under subdivision (b) of Section 487.020.

**P06** (d) Notwithstanding subdivision (b), a homestead (as defined in Section 704.710) is exempt from sale to the extent provided in Section 704.800 when it is sought to be sold to enforce the judgment obtained in the action in which the attachment was obtained.
-/

/-!
## Choices made where the text is open

- For a property that is not a homestead, subdivision (b) does not apply; I return 0. A person must decide whether the whole value should be attachable instead (that is outside this section).
- "any surplus over the total" is read as value minus (liens plus exemption), never below 0.
- The exemption under 487.020(b) (P05) and the sale exemption of 704.800 (P06) are not modelled because the header has no facts for them.
- Property that is not a homestead (isHomestead false): subdivision (b) does not apply and the section does not state the attachable amount.
-/

/-!
## Points a checker marked as unclear or missing

- For a non-homestead the code returns 0. Subdivision (b) does not limit attachment of non-homestead property, so 0 means 'outside this rule', not 'nothing attachable'.
- P05 (exemption under 487.020(b)) and P06 (exemption from sale under 704.800) are not modeled.
-/

namespace CaliforniaLaw.CCP.S487_025

/-- Facts about an attachment against a homestead. All money in cents. -/
structure Case where
  /-- True if the property is a homestead as defined in Section 704.710 (P02, P06). -/
  isHomestead : Bool := false
  /-- Value of the homestead in cents at the time the attachment lien is created (P02). -/
  homesteadValueCents : Nat := 0
  /-- Total in cents of all liens and encumbrances on the homestead at the time the attachment lien is created (P03). -/
  liensAndEncumbrancesCents : Nat := 0
  /-- The homestead exemption amount in cents under Section 704.730 that applies to this defendant (P04). Supplied as a fact since it is in another section. -/
  homesteadExemptionCents : Nat := 0
  /-- True if a homestead declaration is recorded; whether before or after attachment does not matter (P01). -/
  declarationRecorded : Bool := false
  deriving DecidableEq, Repr

-- P01: "The recording of a homestead declaration ... does not limit or affect the right of a
-- plaintiff to attach the declared homestead" (so declarationRecorded is ignored)
-- P02: "An attachment lien attaches to a homestead ... in the amount of any surplus over the
-- total of the following: (1) All liens and encumbrances ... (2) The homestead exemption"
-- Natural number subtraction gives 0 when there is no surplus.
-- Reading: a non-homestead is outside this subdivision, so 0 is returned.
/-- Amount in cents to which the attachment lien attaches to the homestead: the surplus of value over liens plus the homestead exemption, or 0 if none (P02). Recording a declaration does not change it (P01). Does NOT cover the exemption under 487.020(b) (P05) or exemption from sale to enforce the judgment (P06). -/
def attachableAmountCents (c : Case) : Nat :=
  if c.isHomestead then
    c.homesteadValueCents - (c.liensAndEncumbrancesCents + c.homesteadExemptionCents)
  else 0

#guard attachableAmountCents { isHomestead := true, homesteadValueCents := 50000000, liensAndEncumbrancesCents := 30000000, homesteadExemptionCents := 10000000 } == 10000000
#guard attachableAmountCents { isHomestead := true, homesteadValueCents := 40000000, liensAndEncumbrancesCents := 30000000, homesteadExemptionCents := 10000000 } == 0
#guard attachableAmountCents { isHomestead := true, homesteadValueCents := 40000001, liensAndEncumbrancesCents := 30000000, homesteadExemptionCents := 10000000 } == 1
#guard attachableAmountCents { isHomestead := true, homesteadValueCents := 39999999, liensAndEncumbrancesCents := 30000000, homesteadExemptionCents := 10000000 } == 0
#guard attachableAmountCents { isHomestead := true, homesteadValueCents := 100, liensAndEncumbrancesCents := 500, homesteadExemptionCents := 0 } == 0
#guard attachableAmountCents { isHomestead := false, homesteadValueCents := 50000000 } == 0
#guard attachableAmountCents { isHomestead := true, homesteadValueCents := 500, liensAndEncumbrancesCents := 0, homesteadExemptionCents := 0 } == 500
#guard attachableAmountCents { isHomestead := true, homesteadValueCents := 500, declarationRecorded := true } == attachableAmountCents { isHomestead := true, homesteadValueCents := 500, declarationRecorded := false }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- value exactly equals liens plus exemption (P02 P03 P04): no surplus
#guard (attachableAmountCents {isHomestead := true, homesteadValueCents := 50000000, liensAndEncumbrancesCents := 20000000, homesteadExemptionCents := 30000000} == 0)

-- one cent over (P02 P03 P04): surplus of one cent
#guard (attachableAmountCents {isHomestead := true, homesteadValueCents := 50000001, liensAndEncumbrancesCents := 20000000, homesteadExemptionCents := 30000000} == 1)

-- one cent under (P02): no surplus
#guard (attachableAmountCents {isHomestead := true, homesteadValueCents := 49999999, liensAndEncumbrancesCents := 20000000, homesteadExemptionCents := 30000000} == 0)

-- large surplus (P02 P03 P04): 100M - (20M + 30M) = 50M
#guard (attachableAmountCents {isHomestead := true, homesteadValueCents := 100000000, liensAndEncumbrancesCents := 20000000, homesteadExemptionCents := 30000000} == 50000000)

-- declaration recorded does not change (P01 P02): declaration does not limit attachment
#guard (attachableAmountCents {isHomestead := true, homesteadValueCents := 100000000, liensAndEncumbrancesCents := 20000000, homesteadExemptionCents := 30000000, declarationRecorded := true} == 50000000)

-- liens exceed value (P02 P03): no surplus
#guard (attachableAmountCents {isHomestead := true, homesteadValueCents := 10000000, liensAndEncumbrancesCents := 20000000, homesteadExemptionCents := 0} == 0)

-- no liens, no exemption (P02): whole value is surplus
#guard (attachableAmountCents {isHomestead := true, homesteadValueCents := 100, liensAndEncumbrancesCents := 0, homesteadExemptionCents := 0} == 100)

-- exemption only (P02 P04): 70M - 60M
#guard (attachableAmountCents {isHomestead := true, homesteadValueCents := 70000000, liensAndEncumbrancesCents := 0, homesteadExemptionCents := 60000000} == 10000000)

-- liens only (P02 P03): 70M - 25M
#guard (attachableAmountCents {isHomestead := true, homesteadValueCents := 70000000, liensAndEncumbrancesCents := 25000000, homesteadExemptionCents := 0} == 45000000)

-- exemption alone exceeds value (P02 P04): no surplus
#guard (attachableAmountCents {isHomestead := true, homesteadValueCents := 30000000, liensAndEncumbrancesCents := 0, homesteadExemptionCents := 60000000} == 0)

-- declaration recorded, at boundary plus one (P01 P02): declaration irrelevant; one cent surplus
#guard (attachableAmountCents {isHomestead := true, homesteadValueCents := 50000001, liensAndEncumbrancesCents := 20000000, homesteadExemptionCents := 30000000, declarationRecorded := true} == 1)

-- lien combined over exemption (P02 P03 P04): liens plus exemption 55M exceed 50M
#guard (attachableAmountCents {isHomestead := true, homesteadValueCents := 50000000, liensAndEncumbrancesCents := 25000000, homesteadExemptionCents := 30000000} == 0)

end CaliforniaLaw.CCP.S487_025
