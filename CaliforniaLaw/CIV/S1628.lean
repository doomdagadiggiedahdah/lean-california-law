/-!
# Civil Code § 1628

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** A corporate or official seal may be affixed to an instrument by a mere impression upon the paper or other material on which such instrument is written.
-/

/-!
## Choices made where the text is open

- The text says a seal "may" be affixed by impression. I read this as a permission: impression is valid. It does not say other methods (wax, wafer, ink) are invalid; the rule returns false for them only because the list of facts says it covers just this method.
- "mere impression" is read as no extra material or ink needed; no fact for that.
- Whether a seal that is not corporate or official, affixed by impression on the instrument's own material, counts as validly affixed; the section speaks only of corporate or official seals.
-/

/-!
## Points a checker marked as unclear or missing

- sealValidlyAffixed is false for non-impression methods. The section is permissive and doesn't forbid other methods, but the docstring limits the function to 'by the method this section permits', so returning false only means 'not authorized by this section'.
-/

namespace CaliforniaLaw.CIV.S1628

/-- Facts about how a seal was put on an instrument (P01). -/
structure Case where
  /-- The seal is a corporate or official seal (P01). -/
  corporateOrOfficialSeal : Bool := false
  /-- The seal was affixed by a mere impression upon the paper or other material on which the instrument is written (P01). -/
  byImpressionOnInstrumentMaterial : Bool := false
  deriving DecidableEq, Repr

/-- True if the seal is validly affixed by the method this section permits (impression on the instrument's own material). Does not cover other methods of sealing or whether the instrument is otherwise valid. -/
-- P01: "A corporate or official seal may be affixed to an instrument by a mere impression upon the paper or other material on which such instrument is written."
def sealValidlyAffixed (c : Case) : Bool :=
  c.corporateOrOfficialSeal && c.byImpressionOnInstrumentMaterial

#guard sealValidlyAffixed {} == false
#guard sealValidlyAffixed { corporateOrOfficialSeal := true, byImpressionOnInstrumentMaterial := true } == true
#guard sealValidlyAffixed { corporateOrOfficialSeal := true } == false
#guard sealValidlyAffixed { byImpressionOnInstrumentMaterial := true } == false
#guard sealValidlyAffixed { corporateOrOfficialSeal := false, byImpressionOnInstrumentMaterial := false } == false
#guard sealValidlyAffixed { byImpressionOnInstrumentMaterial := true, corporateOrOfficialSeal := true } == true
#guard sealValidlyAffixed { corporateOrOfficialSeal := true, byImpressionOnInstrumentMaterial := false } == false
#guard sealValidlyAffixed { corporateOrOfficialSeal := false, byImpressionOnInstrumentMaterial := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- corporate seal by impression (P01): permitted method
#guard (sealValidlyAffixed {corporateOrOfficialSeal := true, byImpressionOnInstrumentMaterial := true} == true)

-- corporate seal not by impression (P01): not the method this section permits
#guard (sealValidlyAffixed {corporateOrOfficialSeal := true} == false)

-- neither (P01): nothing this section permits
#guard (sealValidlyAffixed {} == false)

-- impression flag decides for corporate seal (P01): impression is the permitted method
#guard ((sealValidlyAffixed {corporateOrOfficialSeal := true, byImpressionOnInstrumentMaterial := true} != sealValidlyAffixed {corporateOrOfficialSeal := true, byImpressionOnInstrumentMaterial := false}) == true)

-- official seal by impression via decide (P01): permitted method
#guard (decide (sealValidlyAffixed {corporateOrOfficialSeal := true, byImpressionOnInstrumentMaterial := true} = true))

-- corporate seal without impression via decide (P01): not by impression
#guard (decide (sealValidlyAffixed {corporateOrOfficialSeal := true, byImpressionOnInstrumentMaterial := false} = false))

-- explicit all false (P01): nothing
#guard (sealValidlyAffixed {corporateOrOfficialSeal := false, byImpressionOnInstrumentMaterial := false} == false)

-- impression plus corporate beats corporate alone (P01): impression required
#guard ((sealValidlyAffixed {corporateOrOfficialSeal := true, byImpressionOnInstrumentMaterial := true} && !sealValidlyAffixed {corporateOrOfficialSeal := true}) == true)

-- neither nor corporate-only is valid (P01): no impression
#guard ((sealValidlyAffixed {} || sealValidlyAffixed {corporateOrOfficialSeal := true}) == false)

-- valid case not equal to empty case (P01): only the full case is valid
#guard ((sealValidlyAffixed {corporateOrOfficialSeal := true, byImpressionOnInstrumentMaterial := true} != sealValidlyAffixed {}) == true)

-- valid case and empty case both decided (P01): permitted vs nothing
#guard (decide (sealValidlyAffixed {corporateOrOfficialSeal := true, byImpressionOnInstrumentMaterial := true} = true ∧ sealValidlyAffixed {} = false))

-- corporate without impression, explicit (P01): not by impression
#guard ((!(sealValidlyAffixed {corporateOrOfficialSeal := true, byImpressionOnInstrumentMaterial := false})) == true)

end CaliforniaLaw.CIV.S1628
