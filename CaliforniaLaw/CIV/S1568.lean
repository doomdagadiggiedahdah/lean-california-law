/-!
# Civil Code § 1568

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** Consent is deemed to have been obtained through one of the causes mentioned in the last section only when it would not have been given had such cause not existed.
-/

/-!
## Choices made where the text is open

- "Only when" is read as a necessary condition; the section is also read as sufficient (cause existed and consent would not have been given without it). The text strictly states only the necessary condition.
-/

namespace CaliforniaLaw.CIV.S1568

/-- Facts about one consent and a cause that may have vitiated it (CIV 1568). -/
structure Case where
  /-- True if one of the causes mentioned in the last section (the preceding section on consent not being free) existed (P01). -/
  causeExisted : Bool := false
  /-- True if the consent would have been given even had that cause not existed (P01). -/
  wouldHaveConsentedWithoutCause : Bool := false
  deriving DecidableEq, Repr

/-- True if consent is deemed to have been obtained through the cause. It does NOT cover whether the cause itself is proven or what remedy follows. -/
-- "Consent is deemed to have been obtained through one of the causes mentioned in the last
-- section only when it would not have been given had such cause not existed."
-- Read as: the cause existed AND the consent would not have been given without it.
def consentObtainedThroughCause (c : Case) : Bool :=
  c.causeExisted && !c.wouldHaveConsentedWithoutCause

#guard consentObtainedThroughCause { causeExisted := true, wouldHaveConsentedWithoutCause := false } == true
#guard consentObtainedThroughCause { causeExisted := true, wouldHaveConsentedWithoutCause := true } == false
#guard consentObtainedThroughCause { causeExisted := false, wouldHaveConsentedWithoutCause := false } == false
#guard consentObtainedThroughCause { causeExisted := false, wouldHaveConsentedWithoutCause := true } == false
#guard consentObtainedThroughCause {} == false
#guard consentObtainedThroughCause { causeExisted := true } == true
#guard consentObtainedThroughCause { wouldHaveConsentedWithoutCause := true } == false
#guard consentObtainedThroughCause { causeExisted := true, wouldHaveConsentedWithoutCause := true } != true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- but-for cause (P01): consent would not have been given without the cause
#guard (consentObtainedThroughCause {causeExisted := true, wouldHaveConsentedWithoutCause := false} == true)

-- cause not decisive (P01): only when consent would not have been given otherwise
#guard (consentObtainedThroughCause {causeExisted := true, wouldHaveConsentedWithoutCause := true} == false)

-- no cause, would consent (P01): no cause existed to obtain consent through
#guard (consentObtainedThroughCause {causeExisted := false, wouldHaveConsentedWithoutCause := true} == false)

-- no cause, flag false (P01): no cause existed
#guard (consentObtainedThroughCause {causeExisted := false, wouldHaveConsentedWithoutCause := false} == false)

-- default (P01): no cause existed
#guard (consentObtainedThroughCause {} == false)

-- only cause set (P01): default would-have-consented is false, so cause was decisive
#guard (consentObtainedThroughCause {causeExisted := true} == true)

-- only would-consent set (P01): no cause existed
#guard (consentObtainedThroughCause {wouldHaveConsentedWithoutCause := true} == false)

-- negated: cause not decisive (P01): would have consented anyway
#guard (!consentObtainedThroughCause {causeExisted := true, wouldHaveConsentedWithoutCause := true})

-- flipping would-consent changes result (P01): but-for test decides when a cause existed
#guard (consentObtainedThroughCause {causeExisted := true, wouldHaveConsentedWithoutCause := false} != consentObtainedThroughCause {causeExisted := true, wouldHaveConsentedWithoutCause := true})

-- flipping cause changes result (P01): no cause, no consent through a cause
#guard (consentObtainedThroughCause {causeExisted := true, wouldHaveConsentedWithoutCause := false} != consentObtainedThroughCause {causeExisted := false, wouldHaveConsentedWithoutCause := false})

-- would-consent never true (P01): if consent would have been given anyway, it is never through the cause
#guard (!consentObtainedThroughCause {causeExisted := false, wouldHaveConsentedWithoutCause := true} && !consentObtainedThroughCause {causeExisted := true, wouldHaveConsentedWithoutCause := true})

-- exactly one combination true (P01): only an existing, decisive cause counts
#guard (decide ([consentObtainedThroughCause {causeExisted := true, wouldHaveConsentedWithoutCause := false}, consentObtainedThroughCause {causeExisted := true, wouldHaveConsentedWithoutCause := true}, consentObtainedThroughCause {causeExisted := false, wouldHaveConsentedWithoutCause := false}, consentObtainedThroughCause {causeExisted := false, wouldHaveConsentedWithoutCause := true}] = [true, false, false, false]))

end CaliforniaLaw.CIV.S1568
