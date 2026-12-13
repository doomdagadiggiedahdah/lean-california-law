/-!
# Code of Civil Procedure § 418.11

Status: **passed**

## The law

Stats. 1987, Ch. 62, Sec. 1. In force from between 1987-01-01 and 1989-01-01 (exact day not in files).

**P01** An appearance at a hearing at which ex parte relief is sought, or an appearance at a hearing for which an ex parte application for a provisional remedy is made, is not a general appearance and does not constitute a waiver of the right to make a motion under Section 418.10.
-/

namespace CaliforniaLaw.CCP.S418_11

/-- Facts about one appearance by a defendant. -/
structure Case where
  /-- The appearance was at a hearing at which ex parte relief is sought (P01). -/
  atExParteReliefHearing : Bool := false
  /-- The appearance was at a hearing for which an ex parte application for a provisional remedy was made (P01). -/
  atExParteProvisionalRemedyHearing : Bool := false
  deriving DecidableEq, Repr

/-- Whether the appearance is protected by this section: true means it is not a general appearance and does not waive the right to move under Section 418.10 (P01). False only means this section does not so provide; it does not decide whether other appearances are general appearances. -/
-- "An appearance at a hearing at which ex parte relief is sought, or an appearance at a
-- hearing for which an ex parte application for a provisional remedy is made, is not a
-- general appearance and does not constitute a waiver of the right to make a motion under
-- Section 418.10."
def protectedFromGeneralAppearance (c : Case) : Bool :=
  c.atExParteReliefHearing || c.atExParteProvisionalRemedyHearing

#guard protectedFromGeneralAppearance {} = false
#guard protectedFromGeneralAppearance { atExParteReliefHearing := true } = true
#guard protectedFromGeneralAppearance { atExParteProvisionalRemedyHearing := true } = true
#guard protectedFromGeneralAppearance { atExParteReliefHearing := true, atExParteProvisionalRemedyHearing := true } = true
#guard protectedFromGeneralAppearance { atExParteReliefHearing := false, atExParteProvisionalRemedyHearing := false } = false
#guard (protectedFromGeneralAppearance { atExParteReliefHearing := true } && !protectedFromGeneralAppearance {}) = true
#guard protectedFromGeneralAppearance { atExParteProvisionalRemedyHearing := false, atExParteReliefHearing := true } = true
#guard protectedFromGeneralAppearance { atExParteProvisionalRemedyHearing := true, atExParteReliefHearing := false } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- ex parte relief hearing (P01): first kind
#guard (protectedFromGeneralAppearance {atExParteReliefHearing := true} == true)

-- provisional remedy hearing (P01): second kind
#guard (protectedFromGeneralAppearance {atExParteProvisionalRemedyHearing := true} == true)

-- both (P01): either suffices
#guard (protectedFromGeneralAppearance {atExParteReliefHearing := true, atExParteProvisionalRemedyHearing := true} == true)

-- neither (P01): section does not provide
#guard (protectedFromGeneralAppearance {} == false)

-- neither explicit (P01): section does not provide
#guard (protectedFromGeneralAppearance {atExParteReliefHearing := false, atExParteProvisionalRemedyHearing := false} == false)

-- relief only, provisional explicit false (P01): first kind
#guard (protectedFromGeneralAppearance {atExParteReliefHearing := true, atExParteProvisionalRemedyHearing := false} == true)

-- provisional only, relief explicit false (P01): second kind
#guard (protectedFromGeneralAppearance {atExParteReliefHearing := false, atExParteProvisionalRemedyHearing := true} == true)

-- both kinds equal (P01): both protected
#guard (protectedFromGeneralAppearance {atExParteReliefHearing := true} == protectedFromGeneralAppearance {atExParteProvisionalRemedyHearing := true})

-- protected vs not (P01): only listed hearings
#guard ((protectedFromGeneralAppearance {atExParteReliefHearing := true} && !protectedFromGeneralAppearance {}) == true)

-- decide form, relief (P01): first kind
#guard (decide (protectedFromGeneralAppearance {atExParteReliefHearing := true} = true))

-- decide form, neither (P01): neither kind
#guard (decide (protectedFromGeneralAppearance {} = false))

-- decide form, provisional (P01): second kind
#guard (decide (protectedFromGeneralAppearance {atExParteProvisionalRemedyHearing := true} = true))

end CaliforniaLaw.CCP.S418_11
