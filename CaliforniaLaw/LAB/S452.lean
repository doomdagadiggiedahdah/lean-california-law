/-!
# Labor Code § 452

Status: **passed**

## The law

Stats. 1937, Ch. 90. In force from between 1937-01-01 and 1939-01-01 (exact day not in files).

**P01** Nothing in this article shall prohibit an employer from prescribing the weight, color, quality, texture, style, form and make of uniforms required to be worn by his employees.
-/

/-!
## Choices made where the text is open

- The list "weight, color, quality, texture, style, form and make" uses "and": must the employer prescribe all of them, or may it prescribe any of them? I read it as any.
- Whether prescribing something else (such as who pays) takes the requirement outside the safe harbour is left to other law; I used the header's flag.
- The "article" containing this section is not in the text, so which prohibitions are affected cannot be modelled.
- When the employer does not require uniforms at all (uniformRequired false), the section says nothing, so the answer is not forced.
-/

/-!
## Points a checker marked as unclear or missing

- the attribute list is read as covering any of the attributes, and a prescription that goes beyond them falls outside the safe harbour. Both are fair readings.
-/

namespace CaliforniaLaw.LAB.S452

/-- An employer's uniform requirement (LAB 452). -/
structure Case where
  /-- P01: the employer requires employees to wear uniforms. -/
  uniformRequired : Bool := true
  /-- P01: the requirement only prescribes weight, color, quality, texture, style, form or make of the uniform (not something else, such as who pays). -/
  prescribesOnlyWeightColorQualityTextureStyleFormMake : Bool := true
  deriving DecidableEq, Repr

/-- Whether this article's prohibitions do not stop the employer from the uniform requirement (P01). Does NOT cover who must pay for uniforms or any other article. -/
-- P01: "Nothing in this article shall prohibit an employer from prescribing the weight,
--   color, quality, texture, style, form and make of uniforms required to be worn by his employees."
-- Choice: the safe harbour covers a required uniform whose prescription is limited to those
--   attributes. The list is read as any of the attributes ("and" as a list, not all at once).
def articleAllowsUniformRequirement (c : Case) : Bool :=
  c.uniformRequired && c.prescribesOnlyWeightColorQualityTextureStyleFormMake

-- Tests
#guard articleAllowsUniformRequirement {} == true
#guard articleAllowsUniformRequirement { uniformRequired := false } == false
#guard articleAllowsUniformRequirement { prescribesOnlyWeightColorQualityTextureStyleFormMake := false } == false
#guard articleAllowsUniformRequirement { uniformRequired := false, prescribesOnlyWeightColorQualityTextureStyleFormMake := false } == false
#guard articleAllowsUniformRequirement { uniformRequired := true, prescribesOnlyWeightColorQualityTextureStyleFormMake := true } == true
#guard articleAllowsUniformRequirement { uniformRequired := true } == true
#guard articleAllowsUniformRequirement { prescribesOnlyWeightColorQualityTextureStyleFormMake := true } == true
#guard articleAllowsUniformRequirement { uniformRequired := false, prescribesOnlyWeightColorQualityTextureStyleFormMake := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- defaults: uniform with style rules (P01): nothing prohibits prescribing style
#guard (articleAllowsUniformRequirement {} == true)

-- explicit uniform and only style terms (P01): within the listed attributes
#guard (articleAllowsUniformRequirement {uniformRequired := true, prescribesOnlyWeightColorQualityTextureStyleFormMake := true} == true)

-- uniform required, only style terms (field order swapped) (P01): same facts
#guard (articleAllowsUniformRequirement {prescribesOnlyWeightColorQualityTextureStyleFormMake := true, uniformRequired := true} == true)

-- uniform required, defaults for terms (P01): within listed attributes
#guard (articleAllowsUniformRequirement {uniformRequired := true} == true)

-- only terms set (P01): uniform required by default
#guard (articleAllowsUniformRequirement {prescribesOnlyWeightColorQualityTextureStyleFormMake := true} == true)

-- decide form, allowed (P01): nothing prohibits prescribing style
#guard (decide (articleAllowsUniformRequirement {} = true))

-- requirement goes beyond listed attributes (P01): section only shelters weight, color, quality, texture, style, form and make
#guard (articleAllowsUniformRequirement {prescribesOnlyWeightColorQualityTextureStyleFormMake := false} == false)

-- beyond listed attributes, uniform required explicit (P01): not sheltered
#guard (articleAllowsUniformRequirement {uniformRequired := true, prescribesOnlyWeightColorQualityTextureStyleFormMake := false} == false)

-- decide form, beyond attributes (P01): not sheltered
#guard (decide (articleAllowsUniformRequirement {prescribesOnlyWeightColorQualityTextureStyleFormMake := false} = false))

-- not equal to true when beyond attributes (P01): not sheltered
#guard (!(articleAllowsUniformRequirement {prescribesOnlyWeightColorQualityTextureStyleFormMake := false}))

-- allowed value is true (P01): within the listed attributes
#guard (articleAllowsUniformRequirement {uniformRequired := true, prescribesOnlyWeightColorQualityTextureStyleFormMake := true})

-- different answers for the two cases (P01): the listed attributes decide it
#guard (articleAllowsUniformRequirement {} != articleAllowsUniformRequirement {prescribesOnlyWeightColorQualityTextureStyleFormMake := false})

end CaliforniaLaw.LAB.S452
