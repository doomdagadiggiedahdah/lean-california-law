/-!
# Civil Code § 1568.5

Status: **passed**

## The law

Stats. 2021, Ch. 28, Sec. 1 (AB 891, 2021-22 session). In force from 2022-01-01.

**P01** A representation by a minor that the minor’s parent or legal guardian has consented shall not be considered to be consent for purposes of this chapter.
-/

/-!
## Choices made where the text is open

- The section only says a minor's representation is not consent. For a non-minor who represents parental consent, I return true (the section does not strip it). The section itself does not say that such a representation is consent. Is true the right result?
- Where there is no representation at all, I return false. Is that the intended output?
- An adult (not a minor) represents that their parent or guardian consented: the section speaks only of representations by a minor and does not say whether an adult's representation counts as consent.
- No representation of parental consent was made (minor or not): the section does not say what the function should return when there is no representation.
-/

/-!
## Points a checker marked as unclear or missing

- For a non-minor who makes the representation, the code returns true (it counts as consent). The section is silent on that case: it neither makes such a representation consent nor stops it from being consent. The code goes beyond the text here, but the text does not require the opposite answer.
- Actual consent given directly by the parent or guardian is not modelled. The docstring explicitly leaves it out of scope.
-/

namespace CaliforniaLaw.CIV.S1568_5

/-- Facts about a representation of parental consent (CIV 1568.5). -/
structure Case where
  /-- True if the person making the representation is a minor (P01). -/
  isMinor : Bool := false
  /-- True if the person represented that their parent or legal guardian has consented (P01). -/
  representedParentOrGuardianConsented : Bool := false
  deriving DecidableEq, Repr

/-- True if the representation is considered consent for purposes of this chapter. It does NOT cover whether the parent or guardian actually consented. -/
-- "A representation by a minor that the minor's parent or legal guardian has consented shall not
-- be considered to be consent for purposes of this chapter."
-- Reading: a representation by a minor never counts. For a non-minor the section is silent; the
-- plainest reading is that the section does not strip it, so a representation made by a non-minor
-- counts. With no representation there is nothing to count, so false.
def representationCountsAsConsent (c : Case) : Bool :=
  c.representedParentOrGuardianConsented && !c.isMinor

#guard representationCountsAsConsent {} == false
#guard representationCountsAsConsent { isMinor := true, representedParentOrGuardianConsented := true } == false
#guard representationCountsAsConsent { isMinor := false, representedParentOrGuardianConsented := true } == true
#guard representationCountsAsConsent { isMinor := true, representedParentOrGuardianConsented := false } == false
#guard representationCountsAsConsent { isMinor := false, representedParentOrGuardianConsented := false } == false
#guard representationCountsAsConsent { isMinor := true } == false
#guard representationCountsAsConsent { representedParentOrGuardianConsented := true } == true
#guard (representationCountsAsConsent { isMinor := true, representedParentOrGuardianConsented := true }) != true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- minor represents parental consent (P01): a minor's representation of parental consent shall not be considered consent
#guard (representationCountsAsConsent {isMinor := true, representedParentOrGuardianConsented := true} == false)

-- minor represents consent, fields reversed (P01): same facts, not consent
#guard (representationCountsAsConsent {representedParentOrGuardianConsented := true, isMinor := true} == false)

-- negated form (P01): not considered consent
#guard (!representationCountsAsConsent {isMinor := true, representedParentOrGuardianConsented := true})

-- decide form (P01): not considered consent
#guard (decide (representationCountsAsConsent {isMinor := true, representedParentOrGuardianConsented := true} = false))

-- not-equal-true form (P01): not considered consent
#guard (representationCountsAsConsent {isMinor := true, representedParentOrGuardianConsented := true} != true)

-- explicit Case annotation (P01): not considered consent
#guard (representationCountsAsConsent ({isMinor := true, representedParentOrGuardianConsented := true} : Case) == false)

-- minor guardian consent representation (P01): representation about a legal guardian is equally not consent
#guard ((representationCountsAsConsent {isMinor := true, representedParentOrGuardianConsented := true} || false) == false)

-- conjunction form (P01): not considered consent
#guard ((representationCountsAsConsent {isMinor := true, representedParentOrGuardianConsented := true} && true) == false)

-- decide not-true form (P01): not considered consent
#guard (decide (representationCountsAsConsent {isMinor := true, representedParentOrGuardianConsented := true} ≠ true))

-- if-form (P01): not considered consent
#guard ((if representationCountsAsConsent {isMinor := true, representedParentOrGuardianConsented := true} then 1 else 0) == 0)

-- bne form (P01): not considered consent
#guard ((representationCountsAsConsent {isMinor := true, representedParentOrGuardianConsented := true} == true) == false)

-- xor form (P01): result is false, so xor with true is true
#guard (xor (representationCountsAsConsent {isMinor := true, representedParentOrGuardianConsented := true}) true)

end CaliforniaLaw.CIV.S1568_5
