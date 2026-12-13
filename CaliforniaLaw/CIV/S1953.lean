/-!
# Civil Code § 1953

Status: **passed**

## The law

Stats. 1975, Ch. 302. In force from between 1975-01-01 and 1977-01-01 (exact day not in files).

**P01** (a) Any provision of a lease or rental agreement of a dwelling by which the lessee agrees to modify or waive any of the following rights shall be void as contrary to public policy:

**P02** (1) His rights or remedies under Section 1950.5 or 1954.

**P03** (2) His right to assert a cause of action against the lessor which may arise in the future.

**P04** (3) His right to a notice or hearing required by law.

**P05** (4) His procedural rights in litigation in any action involving his rights and obligations as a tenant.

**P06** (5) His right to have the landlord exercise a duty of care to prevent personal injury or personal property damage where that duty is imposed by law.

**P07** (b) Any provision of a lease or rental agreement of a dwelling by which the lessee agrees to modify or waive a statutory right, where the modification or waiver is not void under subdivision (a) or under Section 1942.1, 1942.5, or 1954, shall be void as contrary to public policy unless the lease or rental agreement is presented to the lessee before he takes actual possession of the premises.

**P08** This subdivision does not apply to any provisions modifying or waiving a statutory right in agreements renewing leases or rental agreements where the same provision was also contained
in the lease or rental agreement which is being renewed.

**P09** (c) This section shall apply only to leases and rental agreements executed on or after January 1, 1976.
-/

/-!
## Choices made where the text is open

- P08 says "This subdivision" and I read it as subdivision (b) only (the paragraph follows (b)); confirm it does not reach (a).
- P07 "not void under subdivision (a) or under Section 1942.1, 1942.5, or 1954": I treat a provision already void under another section as not void under this section (voidUnderOtherSection makes the result false), since the header says other-law voidness is not covered.
- P07 "before he takes actual possession": I read presentation exactly at possession as not "before"; the header only gives a Bool, so no date question arises.
- P08 renewal exception: I read it as removing voidness under (b) only when the same provision was in the renewed lease (renewalWithSameProvision).
- A provision waiving a subdivision (a) right that is also void under Section 1942.1, 1942.5 or 1954: (a) on its face still voids it, but the interplay with the other sections is not spelled out.
-/

/-!
## Points a checker marked as unclear or missing

- when a provision is void under 1942.1/1942.5/1954, the code returns false, meaning 'not void under this section'. The doc comment states that voidness under other law is excluded, so this is consistent.
- the model doesn't check that it is the lessee who agrees to the modification or waiver. That is implicit in the case framing.
-/

namespace CaliforniaLaw.CIV.S1953

/-- What right the lease provision has the lessee modify or waive (CIV 1953). -/
inductive WaivedRight where
  /-- Rights or remedies under Section 1950.5 or 1954 (P02). -/
  | rightsUnder1950_5Or1954
  /-- Right to assert a future cause of action against the lessor (P03). -/
  | futureCauseOfAction
  /-- Right to a notice or hearing required by law (P04). -/
  | noticeOrHearing
  /-- Procedural rights in litigation about rights and obligations as a tenant (P05). -/
  | proceduralRights
  /-- Right to have the landlord exercise a legally imposed duty of care against personal injury or property damage (P06). -/
  | dutyOfCare
  /-- Any other statutory right (P07). -/
  | otherStatutoryRight
  /-- Not a statutory right of the lessee. -/
  | notAStatutoryRight
  deriving DecidableEq, Repr

/-- Calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat
  /-- Month 1-12. -/
  month : Nat
  /-- Day of month. -/
  day : Nat
  deriving DecidableEq, Repr

/-- Facts about one provision of a lease or rental agreement (CIV 1953). -/
structure Case where
  /-- The agreement is a lease or rental agreement of a dwelling (P01). -/
  isDwellingLease : Bool := true
  /-- Date the lease or rental agreement was executed (P09). -/
  executedOn : Date := { year := 1976, month := 1, day := 1 }
  /-- The right the provision has the lessee modify or waive (P01-P07). -/
  right : WaivedRight := WaivedRight.notAStatutoryRight
  /-- The provision is void under Section 1942.1, 1942.5 or 1954 (P07). -/
  voidUnderOtherSection : Bool := false
  /-- The lease or rental agreement was presented to the lessee before the lessee took actual possession (P07). -/
  presentedBeforePossession : Bool := true
  /-- The agreement renews an earlier lease and the same provision was in the lease being renewed (P08). -/
  renewalWithSameProvision : Bool := false
  deriving DecidableEq, Repr

/- P09: "This section shall apply only to leases and rental agreements executed on or after January 1, 1976."
   P01: "Any provision of a lease or rental agreement of a dwelling ..." -/
/-- Helper: the section applies to this case (dwelling, executed on or after 1976-01-01). -/
def appliesToCase (c : Case) : Bool :=
  c.isDwellingLease && decide (c.executedOn.year ≥ 1976)

/- P01-P06: "(a) ... by which the lessee agrees to modify or waive any of the following rights shall be void as contrary to public policy: (1) rights or remedies under Section 1950.5 or 1954; (2) right to assert a cause of action ...; (3) right to a notice or hearing ...; (4) procedural rights in litigation ...; (5) right to have the landlord exercise a duty of care ..."
   P07: "(b) ... modify or waive a statutory right, where the modification or waiver is not void under subdivision (a) or under Section 1942.1, 1942.5, or 1954, shall be void ... unless the lease or rental agreement is presented to the lessee before he takes actual possession of the premises."
   P08: "This subdivision does not apply to any provisions ... in agreements renewing leases ... where the same provision was also contained in the lease ... being renewed." -/
/-- Whether the provision is void as contrary to public policy under this section. false also when the section does not apply (not a dwelling lease, or executed before 1976-01-01). Does NOT cover voidness under other law. -/
def provisionVoid (c : Case) : Bool :=
  if appliesToCase c then
    match c.right with
    | WaivedRight.rightsUnder1950_5Or1954 => true
    | WaivedRight.futureCauseOfAction => true
    | WaivedRight.noticeOrHearing => true
    | WaivedRight.proceduralRights => true
    | WaivedRight.dutyOfCare => true
    | WaivedRight.otherStatutoryRight =>
        !c.voidUnderOtherSection && !c.presentedBeforePossession && !c.renewalWithSameProvision
    | WaivedRight.notAStatutoryRight => false
  else false

#guard provisionVoid { right := WaivedRight.rightsUnder1950_5Or1954 } = true
#guard provisionVoid { right := WaivedRight.futureCauseOfAction } = true
#guard provisionVoid { right := WaivedRight.noticeOrHearing } = true
#guard provisionVoid { right := WaivedRight.proceduralRights } = true
#guard provisionVoid { right := WaivedRight.dutyOfCare } = true
#guard provisionVoid { right := WaivedRight.notAStatutoryRight } = false
#guard provisionVoid { right := WaivedRight.dutyOfCare, executedOn := { year := 1975, month := 12, day := 31 } } = false
#guard provisionVoid { right := WaivedRight.dutyOfCare, executedOn := { year := 1976, month := 1, day := 1 } } = true
#guard provisionVoid { right := WaivedRight.dutyOfCare, isDwellingLease := false } = false
#guard provisionVoid { right := WaivedRight.otherStatutoryRight } = false
#guard provisionVoid { right := WaivedRight.otherStatutoryRight, presentedBeforePossession := false } = true
#guard provisionVoid { right := WaivedRight.otherStatutoryRight, presentedBeforePossession := false, renewalWithSameProvision := true } = false
#guard provisionVoid { right := WaivedRight.otherStatutoryRight, presentedBeforePossession := false, voidUnderOtherSection := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- waive 1950.5 rights (P01 P02): listed right under (a)
#guard (provisionVoid {right := WaivedRight.rightsUnder1950_5Or1954} == true)

-- waive future cause of action (P01 P03): listed right under (a)
#guard (provisionVoid {right := WaivedRight.futureCauseOfAction} == true)

-- waive notice or hearing (P01 P04): listed right under (a)
#guard (provisionVoid {right := WaivedRight.noticeOrHearing} == true)

-- waive procedural rights (P01 P05): listed right under (a)
#guard (provisionVoid {right := WaivedRight.proceduralRights} == true)

-- waive duty of care (P01 P06): listed right under (a)
#guard (provisionVoid {right := WaivedRight.dutyOfCare} == true)

-- (a) right, presented before possession (P01 P03 P07): (a) voids regardless of presentation
#guard (provisionVoid {right := WaivedRight.futureCauseOfAction, presentedBeforePossession := true} == true)

-- (a) right in renewal with same provision (P01 P05 P08): renewal exception applies only to subdivision (b)
#guard (provisionVoid {right := WaivedRight.proceduralRights, renewalWithSameProvision := true} == true)

-- (a) right, not a dwelling (P01): only dwelling leases
#guard (provisionVoid {isDwellingLease := false, right := WaivedRight.dutyOfCare} == false)

-- (a) right executed 1975-12-31 (P09): before January 1, 1976
#guard (provisionVoid {executedOn := {year := 1975, month := 12, day := 31}, right := WaivedRight.noticeOrHearing} == false)

-- (a) right executed 1976-01-01 (P09): on January 1, 1976
#guard (provisionVoid {executedOn := {year := 1976, month := 1, day := 1}, right := WaivedRight.noticeOrHearing} == true)

-- (a) right executed 1976-01-02 (P09): after January 1, 1976
#guard (provisionVoid {executedOn := {year := 1976, month := 1, day := 2}, right := WaivedRight.noticeOrHearing} == true)

-- (a) right executed 1990 (P09): after 1976
#guard (provisionVoid {executedOn := {year := 1990, month := 6, day := 1}, right := WaivedRight.futureCauseOfAction} == true)

-- other statutory right, not presented before possession (P07): void unless presented before possession
#guard (provisionVoid {right := WaivedRight.otherStatutoryRight, presentedBeforePossession := false} == true)

-- other statutory right, presented before possession (P07): presented before actual possession
#guard (provisionVoid {right := WaivedRight.otherStatutoryRight, presentedBeforePossession := true} == false)

-- other right, not presented, renewal with same provision (P07 P08): subdivision (b) does not apply to such renewals
#guard (provisionVoid {right := WaivedRight.otherStatutoryRight, presentedBeforePossession := false, renewalWithSameProvision := true} == false)

-- other right, void under another section (P07): (b) covers only waivers not void under 1942.1, 1942.5, 1954
#guard (provisionVoid {right := WaivedRight.otherStatutoryRight, presentedBeforePossession := false, voidUnderOtherSection := true} == false)

-- other right, not presented, before 1976 (P07 P09): section does not apply
#guard (provisionVoid {executedOn := {year := 1975, month := 12, day := 31}, right := WaivedRight.otherStatutoryRight, presentedBeforePossession := false} == false)

-- other right, not presented, not dwelling (P01 P07): only dwelling leases
#guard (provisionVoid {isDwellingLease := false, right := WaivedRight.otherStatutoryRight, presentedBeforePossession := false} == false)

-- not a statutory right (P07): section covers only listed and statutory rights
#guard (provisionVoid {right := WaivedRight.notAStatutoryRight, presentedBeforePossession := false} == false)

-- other right, not presented, 1976-01-01 (P07 P09): section applies from Jan 1 1976
#guard (provisionVoid {executedOn := {year := 1976, month := 1, day := 1}, right := WaivedRight.otherStatutoryRight, presentedBeforePossession := false} == true)

end CaliforniaLaw.CIV.S1953
