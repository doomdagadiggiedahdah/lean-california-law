/-!
# Code of Civil Procedure § 1167.5

Status: **passed**

## The law

Stats. 1971, Ch. 849. In force from between 1971-01-01 and 1973-01-01 (exact day not in files).

**P01** Unless otherwise ordered by the court for good cause shown, no extension of time allowed in any action under this chapter for the causes specified in Section 1054 shall exceed 10 days without the consent of the adverse party.
-/

/-!
## Choices made where the text is open

- Does the 10-day cap apply to each extension separately or to all extensions in the action combined? I applied it per extension.
- What counts as "good cause shown" is for the court; the header takes it as a flag.
-/

/-!
## Points a checker marked as unclear or missing

- 'otherwise ordered' could also let the court impose a shorter limit. The code models it only as lifting the cap, which is a fair reading.
-/

namespace CaliforniaLaw.CCP.S1167_5

/-- One extension of time in an action (CCP 1167.5). -/
structure Case where
  /-- The action is one under this chapter (P01). -/
  actionUnderChapter : Bool := true
  /-- The extension is allowed for one of the causes specified in Section 1054 (P01). -/
  causeIn1054 : Bool := false
  /-- The adverse party consents to a longer extension (P01). -/
  adversePartyConsents : Bool := false
  /-- The court has ordered otherwise for good cause shown (P01). -/
  courtOrderedOtherwiseForGoodCause : Bool := false
  deriving DecidableEq, Repr

/-- Maximum days an extension may last under this section: `some 10` if the cap applies; `none` if
this section sets no limit (it does not apply, or the adverse party consented or the court ordered
otherwise for good cause). -/
-- P01: "Unless otherwise ordered by the court for good cause shown, no extension of time allowed in
-- any action under this chapter for the causes specified in Section 1054 shall exceed 10 days
-- without the consent of the adverse party."
-- Reading: the "unless" clause and the consent clause are each independent exceptions to the cap.
-- The cap is applied per extension.
def maxExtensionDays (c : Case) : Option Nat :=
  if c.actionUnderChapter && c.causeIn1054 && !c.adversePartyConsents
      && !c.courtOrderedOtherwiseForGoodCause then some 10 else none

#guard maxExtensionDays { causeIn1054 := true } = some 10
#guard maxExtensionDays { causeIn1054 := true, adversePartyConsents := true } = none
#guard maxExtensionDays { causeIn1054 := true, courtOrderedOtherwiseForGoodCause := true } = none
#guard maxExtensionDays { causeIn1054 := false } = none
#guard maxExtensionDays { causeIn1054 := true, actionUnderChapter := false } = none
#guard maxExtensionDays { causeIn1054 := true, adversePartyConsents := true, courtOrderedOtherwiseForGoodCause := true } = none
#guard maxExtensionDays {} = none
#guard maxExtensionDays { causeIn1054 := true, actionUnderChapter := true } = some 10

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 1054 cause, no consent, no order (P01): cap of 10 days
#guard (maxExtensionDays {causeIn1054 := true} == some 10)

-- explicit chapter action, cap (P01): cap applies
#guard (maxExtensionDays {actionUnderChapter := true, causeIn1054 := true, adversePartyConsents := false, courtOrderedOtherwiseForGoodCause := false} == some 10)

-- adverse party consents (P01): consent lifts cap
#guard (maxExtensionDays {causeIn1054 := true, adversePartyConsents := true} == (none : Option Nat))

-- court ordered for good cause (P01): court order lifts cap
#guard (maxExtensionDays {causeIn1054 := true, courtOrderedOtherwiseForGoodCause := true} == (none : Option Nat))

-- both consent and court order (P01): either lifts cap
#guard (maxExtensionDays {causeIn1054 := true, adversePartyConsents := true, courtOrderedOtherwiseForGoodCause := true} == (none : Option Nat))

-- not a 1054 cause (P01): section applies only to 1054 causes
#guard (maxExtensionDays {causeIn1054 := false} == (none : Option Nat))

-- not under chapter (P01): only actions under this chapter
#guard (maxExtensionDays {actionUnderChapter := false, causeIn1054 := true} == (none : Option Nat))

-- default (P01): no 1054 cause
#guard (maxExtensionDays {} == (none : Option Nat))

-- not under chapter, no consent (P01): does not apply
#guard (maxExtensionDays {actionUnderChapter := false, causeIn1054 := false} == (none : Option Nat))

-- cap is not 9 or 11 (P01): exactly 10 days
#guard (maxExtensionDays {causeIn1054 := true} != some 9 && maxExtensionDays {causeIn1054 := true} != some 11)

-- not 1054, consent (P01): does not apply
#guard (maxExtensionDays {causeIn1054 := false, adversePartyConsents := true} == (none : Option Nat))

-- not under chapter, court order (P01): does not apply
#guard (maxExtensionDays {actionUnderChapter := false, causeIn1054 := true, courtOrderedOtherwiseForGoodCause := true} == (none : Option Nat))

end CaliforniaLaw.CCP.S1167_5
