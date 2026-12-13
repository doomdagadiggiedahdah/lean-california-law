/-!
# Commercial Code § 8502

Status: **passed**

## The law

Stats. 1996, Ch. 497, Sec. 9 (SB 1591, 1995-96 session). In force from 1997-01-01.

**P01** An action based on an adverse claim to a financial asset, whether framed in conversion, replevin, constructive trust, equitable lien, or other theory, may not be asserted against a person who acquires a security entitlement under Section 8501 for value and without notice of the adverse claim.
-/

/-!
## Choices made where the text is open

- "for value and without notice": read as both required (value given AND no notice). Plainest reading; confirm.
- What counts as "notice" of an adverse claim, and when it is judged, is not defined in this section; taken as a single yes/no fact.
-/

/-!
## Points a checker marked as unclear or missing

- Notice is taken at the time of acquisition, following the field's doc. The section says only 'without notice of the adverse claim', and this is a fair reading.
-/

namespace CaliforniaLaw.COM.S8502

/-- Facts about one action based on an adverse claim to a financial asset (P01). -/
structure Case where
  /-- The action is based on an adverse claim to a financial asset, under any theory
      (conversion, replevin, constructive trust, equitable lien, or other) (P01). -/
  isAdverseClaimAction : Bool := true
  /-- The defendant acquired a security entitlement under Section 8501. Decided by
      Section 8501, so a single yes/no here (P01). -/
  acquiredSecurityEntitlement : Bool := false
  /-- The defendant gave value for the security entitlement (P01). -/
  gaveValue : Bool := false
  /-- The defendant had notice of the adverse claim when acquiring it (P01). -/
  hadNoticeOfAdverseClaim : Bool := false
  deriving DecidableEq, Repr

/-- True if the adverse-claim action may NOT be asserted against the defendant (P01).
    It does not cover claims against anyone else, or any other defense. -/
-- "An action based on an adverse claim to a financial asset, whether framed in
-- conversion, replevin, constructive trust, equitable lien, or other theory, may not
-- be asserted against a person who acquires a security entitlement under Section 8501
-- for value and without notice of the adverse claim."
def adverseClaimBarred (c : Case) : Bool :=
  c.isAdverseClaimAction && c.acquiredSecurityEntitlement && c.gaveValue
    && !c.hadNoticeOfAdverseClaim

#guard adverseClaimBarred { acquiredSecurityEntitlement := true, gaveValue := true } = true
#guard adverseClaimBarred { acquiredSecurityEntitlement := true, gaveValue := true, hadNoticeOfAdverseClaim := true } = false
#guard adverseClaimBarred { acquiredSecurityEntitlement := true, gaveValue := false } = false
#guard adverseClaimBarred { acquiredSecurityEntitlement := false, gaveValue := true } = false
#guard adverseClaimBarred { isAdverseClaimAction := false, acquiredSecurityEntitlement := true, gaveValue := true } = false
#guard adverseClaimBarred {} = false
#guard adverseClaimBarred { acquiredSecurityEntitlement := true } = false
#guard adverseClaimBarred { gaveValue := true, hadNoticeOfAdverseClaim := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- entitlement for value without notice (P01): all elements met
#guard (adverseClaimBarred {isAdverseClaimAction := true, acquiredSecurityEntitlement := true, gaveValue := true, hadNoticeOfAdverseClaim := false} == true)

-- had notice (P01): must be without notice
#guard (adverseClaimBarred {isAdverseClaimAction := true, acquiredSecurityEntitlement := true, gaveValue := true, hadNoticeOfAdverseClaim := true} == false)

-- no value (P01): must be for value
#guard (adverseClaimBarred {isAdverseClaimAction := true, acquiredSecurityEntitlement := true, gaveValue := false, hadNoticeOfAdverseClaim := false} == false)

-- no security entitlement (P01): must acquire entitlement under 8501
#guard (adverseClaimBarred {isAdverseClaimAction := true, acquiredSecurityEntitlement := false, gaveValue := true, hadNoticeOfAdverseClaim := false} == false)

-- not an adverse-claim action (P01): section only bars adverse-claim actions
#guard (adverseClaimBarred {isAdverseClaimAction := false, acquiredSecurityEntitlement := true, gaveValue := true, hadNoticeOfAdverseClaim := false} == false)

-- defaults (P01): no entitlement, no value
#guard (adverseClaimBarred {} == false)

-- no value and notice (P01): two elements missing
#guard (adverseClaimBarred {isAdverseClaimAction := true, acquiredSecurityEntitlement := true, gaveValue := false, hadNoticeOfAdverseClaim := true} == false)

-- no entitlement, no value, no notice (P01): no entitlement
#guard (adverseClaimBarred {isAdverseClaimAction := true, acquiredSecurityEntitlement := false, gaveValue := false, hadNoticeOfAdverseClaim := false} == false)

-- no entitlement with notice (P01): no entitlement and notice
#guard (adverseClaimBarred {isAdverseClaimAction := true, acquiredSecurityEntitlement := false, gaveValue := true, hadNoticeOfAdverseClaim := true} == false)

-- not adverse, had notice (P01): not adverse-claim action
#guard (adverseClaimBarred {isAdverseClaimAction := false, acquiredSecurityEntitlement := true, gaveValue := true, hadNoticeOfAdverseClaim := true} == false)

-- not adverse, no value (P01): not adverse-claim action
#guard (adverseClaimBarred {isAdverseClaimAction := false, acquiredSecurityEntitlement := true, gaveValue := false, hadNoticeOfAdverseClaim := false} == false)

-- all elements missing (P01): nothing met
#guard (adverseClaimBarred {isAdverseClaimAction := false, acquiredSecurityEntitlement := false, gaveValue := false, hadNoticeOfAdverseClaim := true} == false)

end CaliforniaLaw.COM.S8502
