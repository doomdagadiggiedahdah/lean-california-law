/-!
# Code of Civil Procedure § 405.23

Status: **passed**

## The law

Stats. 1992, Ch. 883, Sec. 2 (AB 3620, 1991-92 session). In force from 1993-01-01.

**P01** Any notice of pendency of action shall be void and invalid as to any adverse party or owner of record unless the requirements of Section 405.22 are met for that party or owner and a proof of service in the form and content specified in Section 1013a has been recorded with the notice of pendency of action.
-/

/-!
## Points a checker marked as unclear or missing

- the field proofOfServiceRecorded merges three things: the proof was in the 1013a form and content, it was recorded, and it was recorded with the notice. This is adequate.
-/

namespace CaliforniaLaw.CCP.S405_23

/-- Facts about a notice of pendency of action as to one adverse party or owner of record (CCP 405.23). -/
structure Case where
  /-- The requirements of Section 405.22 were met for this party or owner (P01). -/
  requirementsOf40522Met : Bool := false
  /-- A proof of service in the form and content specified in Section 1013a has been recorded with the notice (P01). -/
  proofOfServiceRecorded : Bool := false
  deriving DecidableEq, Repr

/-- True if the notice is NOT void and invalid as to this adverse party or owner of record. Does NOT cover other grounds of invalidity. -/
/- "Any notice of pendency of action shall be void and invalid as to any adverse party or owner of record
unless the requirements of Section 405.22 are met for that party or owner and a proof of service in the form
and content specified in Section 1013a has been recorded with the notice of pendency of action."
"Unless" attaches to both conditions joined by "and": void unless both are met, so valid only if both are met. -/
def noticeValid (c : Case) : Bool :=
  c.requirementsOf40522Met && c.proofOfServiceRecorded

#guard noticeValid { requirementsOf40522Met := true, proofOfServiceRecorded := true } = true
#guard noticeValid { requirementsOf40522Met := true, proofOfServiceRecorded := false } = false
#guard noticeValid { requirementsOf40522Met := false, proofOfServiceRecorded := true } = false
#guard noticeValid { requirementsOf40522Met := false, proofOfServiceRecorded := false } = false
#guard noticeValid {} = false
#guard noticeValid { requirementsOf40522Met := true } = false
#guard noticeValid { proofOfServiceRecorded := true } = false
#guard (!noticeValid { requirementsOf40522Met := true }) = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- both met (P01): both requirements met, not void
#guard (noticeValid {requirementsOf40522Met := true, proofOfServiceRecorded := true} == true)

-- both met (decide) (P01): both requirements met
#guard (decide (noticeValid {requirementsOf40522Met := true, proofOfServiceRecorded := true} = true))

-- both met (bare) (P01): both requirements met
#guard (noticeValid {proofOfServiceRecorded := true, requirementsOf40522Met := true})

-- both met (anonymous) (P01): both requirements met
#guard (noticeValid (⟨true, true⟩ : Case) == true)

-- 405.22 not met (P01): void unless 405.22 met
#guard (noticeValid {requirementsOf40522Met := false, proofOfServiceRecorded := true} == false)

-- 405.22 not met (anonymous) (P01): void unless 405.22 met
#guard (noticeValid (⟨false, true⟩ : Case) == false)

-- proof not recorded (P01): void unless proof of service recorded
#guard (noticeValid {requirementsOf40522Met := true, proofOfServiceRecorded := false} == false)

-- proof not recorded (anonymous) (P01): void unless proof of service recorded
#guard (noticeValid (⟨true, false⟩ : Case) == false)

-- neither (P01): neither requirement met
#guard (noticeValid {} == false)

-- neither (not) (P01): neither requirement met
#guard (!noticeValid {requirementsOf40522Met := false, proofOfServiceRecorded := false})

-- proof flips (P01): recording proof of service is required
#guard (noticeValid {requirementsOf40522Met := true, proofOfServiceRecorded := true} != noticeValid {requirementsOf40522Met := true})

-- 405.22 flips (P01): 405.22 compliance is required
#guard (noticeValid {requirementsOf40522Met := true, proofOfServiceRecorded := true} != noticeValid {proofOfServiceRecorded := true})

end CaliforniaLaw.CCP.S405_23
