/-!
# Vehicle Code § 21226

Status: **passed**

## The law

Stats. 2004, Ch. 755, Sec. 7 (AB 1878, 2003-04 session). In force from 2005-01-01.

**P01** (a) A person shall not sell or offer for sale a motorized scooter that produces a maximum noise level exceeding 80 dbA at a distance of 50 feet from the centerline of travel when tested in accordance with Society of Automotive Engineers (SAE) Recommended Practice J331 JAN00.

**P02** (b) A motorized scooter, as defined in subdivision (b) of Section 407.5, shall at all times be equipped with a muffler meeting the requirements of this section, in constant operation and properly maintained to prevent any excessive or unusual noise, and a muffler or exhaust system shall not be equipped with a cutout, bypass, or similar device.

**P03** (c) A motorized scooter, as defined in subdivision (b) of Section 407.5, operated off the highways shall at all times be equipped with a muffler meeting the requirements of this section, in constant operation and properly maintained to prevent any excessive or unusual noise, and a muffler or exhaust system shall not be equipped with a cutout, bypass, or similar device.

**P04** (d) A person shall not modify the exhaust system of a motorized scooter in a manner that will amplify or increase the noise level emitted by the motor of the scooter so that it is not in compliance with this section or exceeds the noise level limit established by subdivision (a).

**P05** A person shall not operate a motorized scooter with an exhaust system so modified.
-/

/-!
## Choices made where the text is open

- P02 says the scooter must "at all times" have a conforming muffler. I only count a violation while the scooter is being operated (as the header's operationViolation describes). Should an unoperated scooter without a muffler also violate?
- P04 forbids a person modifying the exhaust to be noisier. No function in the header covers that, so personModified is unused. Should modification itself be modelled?
- P03 (off-highway) repeats P02 word for word, so I treated it as adding nothing. Confirm that P02 applies on highways and off.
- P01 is read as strictly over 80 dbA (80 exactly is allowed).
- The header lacks a fact for whether a muffler "meets the requirements of this section" beyond hasConformingMuffler; this is taken as given.
- Scooter not being operated but lacking a muffler or having a cutout: P02/P03 say "at all times", but the function covers violations "by operating".
-/

/-!
## Points a checker marked as unclear or missing

- P02 says the scooter 'shall at all times' be equipped with a muffler, operated or not. operationViolation is scoped to operating, and no function covers a scooter that is not being operated. So a scooter parked or held without a muffler cannot be found in breach of P02.
- P04 forbids the act of modifying the exhaust. personModified exists but no function uses it, so a modification violation cannot be computed.
- exhaustModifiedNoisier already includes the result 'so that it is out of compliance or exceeds 80'. A modification that increases noise but stays compliant cannot be tested against the noise figure.
-/

namespace CaliforniaLaw.VEH.S21226

/-- Facts about a motorized scooter (as defined in Section 407.5(b)) and a person dealing with it. -/
structure Case where
  /-- The person sells or offers for sale the scooter (P01). -/
  sellsOrOffers : Bool := false
  /-- Maximum noise level in dbA at 50 feet from the centerline of travel, tested per SAE J331 JAN00 (P01). -/
  noiseDbA : Nat := 0
  /-- The scooter is operated (P02-P05). -/
  beingOperated : Bool := false
  /-- The scooter is operated off the highways (P03). -/
  operatedOffHighway : Bool := false
  /-- The scooter is equipped with a muffler meeting this section, in constant operation (P02, P03). -/
  hasConformingMuffler : Bool := true
  /-- The muffler is properly maintained to prevent excessive or unusual noise (P02, P03). -/
  properlyMaintained : Bool := true
  /-- The muffler or exhaust system has a cutout, bypass, or similar device (P02, P03). -/
  hasCutoutOrBypass : Bool := false
  /-- The exhaust system was modified in a way that amplifies or increases motor noise so that
  it is out of compliance or exceeds 80 dbA (P04). -/
  exhaustModifiedNoisier : Bool := false
  /-- The person made the modification (P04). -/
  personModified : Bool := false
  deriving DecidableEq, Repr

/-- True if selling or offering the scooter for sale violates P01 (noise over 80 dbA). -/
-- "A person shall not sell or offer for sale a motorized scooter that produces a maximum noise
-- level exceeding 80 dbA" -- strictly over 80.
def saleViolation (c : Case) : Bool :=
  c.sellsOrOffers && decide (c.noiseDbA > 80)

/-- True if the person violates the section by operating the scooter: lacking required
muffler/maintenance, having a cutout or bypass, or operating with a noise-increasing modified
exhaust (P02-P05). Does NOT cover sale or modification itself. -/
-- "shall at all times be equipped with a muffler ..., in constant operation and properly
-- maintained ..., and a muffler or exhaust system shall not be equipped with a cutout, bypass"
-- (P02; P03 repeats it for off-highway use, so it adds nothing beyond P02 here).
-- "A person shall not operate a motorized scooter with an exhaust system so modified." (P05)
-- Reading: violation only counts while the scooter is being operated (per the signature note).
def operationViolation (c : Case) : Bool :=
  c.beingOperated &&
    (!c.hasConformingMuffler || !c.properlyMaintained || c.hasCutoutOrBypass || c.exhaustModifiedNoisier)

#guard saleViolation { sellsOrOffers := true, noiseDbA := 81 } == true
#guard saleViolation { sellsOrOffers := true, noiseDbA := 80 } == false
#guard saleViolation { sellsOrOffers := true, noiseDbA := 79 } == false
#guard saleViolation { sellsOrOffers := false, noiseDbA := 95 } == false
#guard operationViolation {} == false
#guard operationViolation { beingOperated := true } == false
#guard operationViolation { beingOperated := true, hasConformingMuffler := false } == true
#guard operationViolation { beingOperated := true, properlyMaintained := false } == true
#guard operationViolation { beingOperated := true, hasCutoutOrBypass := true } == true
#guard operationViolation { beingOperated := true, exhaustModifiedNoisier := true } == true
#guard operationViolation { beingOperated := true, operatedOffHighway := true, hasConformingMuffler := false } == true
#guard operationViolation { beingOperated := false, hasConformingMuffler := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- sale at 80 dbA (P01): 80 does not exceed 80
#guard (saleViolation {sellsOrOffers := true, noiseDbA := 80} == false)

-- sale at 81 dbA (P01): exceeds 80
#guard (saleViolation {sellsOrOffers := true, noiseDbA := 81} == true)

-- sale at 79 dbA (P01): under limit
#guard (saleViolation {sellsOrOffers := true, noiseDbA := 79} == false)

-- no sale, loud (P01): not selling or offering
#guard (saleViolation {sellsOrOffers := false, noiseDbA := 90} == false)

-- operated, all fine (P02): muffler conforming and maintained, no cutout
#guard (operationViolation {beingOperated := true} == false)

-- operated without muffler (P02): must at all times have muffler
#guard (operationViolation {beingOperated := true, hasConformingMuffler := false} == true)

-- operated, not maintained (P02): must be properly maintained
#guard (operationViolation {beingOperated := true, properlyMaintained := false} == true)

-- operated with cutout (P02): no cutout or bypass
#guard (operationViolation {beingOperated := true, hasCutoutOrBypass := true} == true)

-- off highway without muffler (P03): off-highway also requires muffler
#guard (operationViolation {beingOperated := true, operatedOffHighway := true, hasConformingMuffler := false} == true)

-- off highway all fine (P03): complies
#guard (operationViolation {beingOperated := true, operatedOffHighway := true} == false)

-- operated modified by someone else (P05): shall not operate with exhaust so modified
#guard (operationViolation {beingOperated := true, exhaustModifiedNoisier := true, personModified := false} == true)

-- modified but not operated (P04 P05): modification itself is not an operation violation
#guard (operationViolation {beingOperated := false, exhaustModifiedNoisier := true, personModified := true} == false)

-- loud sale, fine operation (P01 P02): sale noise is not an operation violation
#guard (operationViolation {sellsOrOffers := true, noiseDbA := 81, beingOperated := true} == false)

-- sale at 80 with cutout (P01): sale violation depends only on >80 dbA
#guard (saleViolation {sellsOrOffers := true, noiseDbA := 80, beingOperated := true, hasCutoutOrBypass := true} == false)

-- off highway with bypass (P03): no bypass off highway either
#guard (operationViolation {beingOperated := true, operatedOffHighway := true, hasCutoutOrBypass := true} == true)

end CaliforniaLaw.VEH.S21226
