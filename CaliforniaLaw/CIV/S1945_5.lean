/-!
# Civil Code § 1945.5

Status: **passed**

## The law

Stats. 1976, Ch. 1107. In force from between 1976-01-01 and 1978-01-01 (exact day not in files).

**P01** Notwithstanding any other provision of law, any term of a lease executed after the effective date of this section for the hiring of residential real property which provides for the automatic renewal or extension of the lease for all or part of the full term of the lease if the lessee remains in possession after the expiration of the lease or fails to give notice of his intent not to renew or extend before the expiration of the lease shall be voidable by the party who did not prepare the lease unless such renewal or extension provision appears in at least eight-point boldface type, if the contract is printed, in the body of
the lease agreement and a recital of the fact that such provision is contained in the body of the agreement appears in at least eight-point boldface type, if the contract is printed, immediately prior to the place where the lessee executes the agreement.

**P02** In such case, the presumption in Section 1945 of this code shall apply.

**P03** Any waiver of the provisions of this section is void as against public policy.
-/

/-!
## Choices made where the text is open

- If neither party prepared the lease (e.g. a third party), I let either party void it, as the header says. The text only says "the party who did not prepare the lease".
- Does "if the contract is printed" excuse only the type size/boldface rule, or also the recital and the "in the body" requirement? I applied it only to the size/boldface; the body placement and the recital before the signature are required for all leases.
- "Presumption in Section 1945 shall apply. In such case": I read "such case" as the term being voidable under this section, not that it has actually been voided by a party.
- Does a waiver affect voidability? I treat a waiver as void and not changing voidability.
- The effective date (1976-1978 range) is not in the text; executedAfterEffectiveDate is taken as given.
- Is "at least eight-point" satisfied at exactly 8 points? I assumed yes.
- Lease prepared by neither party (third party): "the party who did not prepare the lease" does not say whether both parties, either, or no one may void.
- presumption1945Applies for a noncompliant lease: "In such case" may mean when the term is voidable or only once actually voided; no fact records whether it was voided.
- waiverIsVoid when no waiver is present.
-/

/-!
## Points a checker marked as unclear or missing

- if a third party prepared the lease, the code lets either party void the term. That is a fair literal reading of 'the party who did not prepare the lease'.
- P02 'In such case' is read as 'the term is voidable', not 'the term has actually been voided'. The Case has no fact for an exercised avoidance.
- 'if the contract is printed' is read as qualifying only the type-size and boldface requirement. The in-body and recital-placement requirements still apply to unprinted leases. This is a fair reading.
-/

namespace CaliforniaLaw.CIV.S1945_5

/-- Who prepared the lease (P01). -/
inductive Preparer where
  | lessor
  | lessee
  /-- Neither party prepared it (for example a third party). -/
  | neither
  deriving DecidableEq, Repr

/-- Who may void the renewal term (P01). -/
inductive Voidability where
  | notVoidable
  | byLessor
  | byLessee
  /-- Either party may void it. -/
  | byEither
  deriving DecidableEq, Repr

/-- Facts about one residential lease. Type sizes in points. -/
structure Case where
  /-- True if the lease hires residential real property (P01). -/
  residential : Bool := false
  /-- True if the lease was executed after the effective date of this section (P01). -/
  executedAfterEffectiveDate : Bool := false
  /-- True if the lease has a term automatically renewing or extending it for all or part of the full term (P01). -/
  hasAutomaticRenewalTerm : Bool := false
  /-- True if renewal happens when the lessee remains in possession after expiration or fails to give notice of intent not to renew before expiration (P01). -/
  triggeredByPossessionOrNoNotice : Bool := false
  /-- True if the contract is printed (P01). -/
  printed : Bool := false
  /-- Who prepared the lease (P01). -/
  preparedBy : Preparer := Preparer.neither
  /-- True if the renewal provision appears in the body of the lease agreement (P01). -/
  provisionInBody : Bool := false
  /-- True if the renewal provision is in boldface (P01). -/
  provisionBoldface : Bool := false
  /-- Type size in points of the renewal provision (P01). -/
  provisionPointSize : Nat := 0
  /-- True if a recital that the provision is in the body appears immediately before where the lessee signs (P01). -/
  recitalImmediatelyBeforeSignature : Bool := false
  /-- True if the recital is in boldface (P01). -/
  recitalBoldface : Bool := false
  /-- Type size in points of the recital (P01). -/
  recitalPointSize : Nat := 0
  /-- True if the lessee purported to waive this section's protections (P03). -/
  waiverPresent : Bool := false
  deriving DecidableEq, Repr

-- "at least eight-point boldface type, if the contract is printed": the type requirement applies only to printed contracts.
def typeOk (printed bold : Bool) (size : Nat) : Bool :=
  !printed || (bold && decide (size ≥ 8))

-- The provision is in the body in proper type, and the recital appears immediately before the signature in proper type.
def provisionCompliant (c : Case) : Bool :=
  c.provisionInBody
    && typeOk c.printed c.provisionBoldface c.provisionPointSize
    && c.recitalImmediatelyBeforeSignature
    && typeOk c.printed c.recitalBoldface c.recitalPointSize

/-- Who, if anyone, may void the automatic renewal term under this section (P01, P03). Does NOT cover other grounds for voiding. -/
-- "any term of a lease executed after the effective date of this section for the hiring of residential real
--   property which provides for the automatic renewal or extension of the lease ... if the lessee remains in
--   possession after the expiration of the lease or fails to give notice of his intent not to renew ... shall be
--   voidable by the party who did not prepare the lease unless such renewal or extension provision appears in at
--   least eight-point boldface type, if the contract is printed, in the body of the lease agreement and a recital ..."
-- Reading: if neither party prepared it, both did not prepare it, so either may void (as the header says).
def renewalVoidableBy (c : Case) : Voidability :=
  if c.residential && c.executedAfterEffectiveDate && c.hasAutomaticRenewalTerm
      && c.triggeredByPossessionOrNoNotice && !provisionCompliant c then
    match c.preparedBy with
    | Preparer.lessor => Voidability.byLessee
    | Preparer.lessee => Voidability.byLessor
    | Preparer.neither => Voidability.byEither
  else Voidability.notVoidable

/-- True if the presumption in Section 1945 applies because the term is voided (P02). -/
-- "In such case, the presumption in Section 1945 of this code shall apply."
-- Reading: "such case" = the term is voidable under this section.
def presumption1945Applies (c : Case) : Bool :=
  renewalVoidableBy c != Voidability.notVoidable

/-- True if a waiver of this section is void (P03). Answer is true whenever `waiverPresent` is true. -/
-- "Any waiver of the provisions of this section is void as against public policy."
def waiverIsVoid (c : Case) : Bool := c.waiverPresent

-- Tests
def baseLease : Case :=
  { residential := true, executedAfterEffectiveDate := true, hasAutomaticRenewalTerm := true,
    triggeredByPossessionOrNoNotice := true, printed := true, preparedBy := Preparer.lessor,
    provisionInBody := true, provisionBoldface := true, provisionPointSize := 8,
    recitalImmediatelyBeforeSignature := true, recitalBoldface := true, recitalPointSize := 8 }

#guard renewalVoidableBy baseLease = Voidability.notVoidable
#guard renewalVoidableBy { baseLease with provisionPointSize := 7 } = Voidability.byLessee
#guard renewalVoidableBy { baseLease with recitalPointSize := 7 } = Voidability.byLessee
#guard renewalVoidableBy { baseLease with provisionBoldface := false } = Voidability.byLessee
#guard renewalVoidableBy { baseLease with recitalBoldface := false } = Voidability.byLessee
#guard renewalVoidableBy { baseLease with recitalImmediatelyBeforeSignature := false } = Voidability.byLessee
#guard renewalVoidableBy { baseLease with provisionInBody := false } = Voidability.byLessee
#guard renewalVoidableBy { baseLease with provisionPointSize := 7, preparedBy := Preparer.lessee } = Voidability.byLessor
#guard renewalVoidableBy { baseLease with provisionPointSize := 7, preparedBy := Preparer.neither } = Voidability.byEither
#guard renewalVoidableBy { baseLease with printed := false, provisionPointSize := 0, provisionBoldface := false, recitalPointSize := 0, recitalBoldface := false } = Voidability.notVoidable
#guard renewalVoidableBy { baseLease with printed := false, recitalImmediatelyBeforeSignature := false } = Voidability.byLessee
#guard renewalVoidableBy { baseLease with provisionPointSize := 7, residential := false } = Voidability.notVoidable
#guard renewalVoidableBy { baseLease with provisionPointSize := 7, executedAfterEffectiveDate := false } = Voidability.notVoidable
#guard renewalVoidableBy { baseLease with provisionPointSize := 7, triggeredByPossessionOrNoNotice := false } = Voidability.notVoidable
#guard renewalVoidableBy { baseLease with provisionPointSize := 7, waiverPresent := true } = Voidability.byLessee
#guard presumption1945Applies { baseLease with provisionPointSize := 7 } = true
#guard presumption1945Applies baseLease = false
#guard waiverIsVoid { baseLease with waiverPresent := true } = true
#guard waiverIsVoid baseLease = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- fully compliant printed lease (P01): exactly eight-point boldface in body and recital before signature
#guard (renewalVoidableBy {residential := true, executedAfterEffectiveDate := true, hasAutomaticRenewalTerm := true, triggeredByPossessionOrNoNotice := true, printed := true, preparedBy := Preparer.lessor, provisionInBody := true, provisionBoldface := true, provisionPointSize := 8, recitalImmediatelyBeforeSignature := true, recitalBoldface := true, recitalPointSize := 8} == Voidability.notVoidable)

-- provision 7-point (P01): under eight-point; voidable by the party who did not prepare (lessee)
#guard (renewalVoidableBy {residential := true, executedAfterEffectiveDate := true, hasAutomaticRenewalTerm := true, triggeredByPossessionOrNoNotice := true, printed := true, preparedBy := Preparer.lessor, provisionInBody := true, provisionBoldface := true, provisionPointSize := 7, recitalImmediatelyBeforeSignature := true, recitalBoldface := true, recitalPointSize := 8} == Voidability.byLessee)

-- provision 9-point (P01): at least eight-point
#guard (renewalVoidableBy {residential := true, executedAfterEffectiveDate := true, hasAutomaticRenewalTerm := true, triggeredByPossessionOrNoNotice := true, printed := true, preparedBy := Preparer.lessor, provisionInBody := true, provisionBoldface := true, provisionPointSize := 9, recitalImmediatelyBeforeSignature := true, recitalBoldface := true, recitalPointSize := 9} == Voidability.notVoidable)

-- recital 7-point (P01): recital must be at least eight-point
#guard (renewalVoidableBy {residential := true, executedAfterEffectiveDate := true, hasAutomaticRenewalTerm := true, triggeredByPossessionOrNoNotice := true, printed := true, preparedBy := Preparer.lessor, provisionInBody := true, provisionBoldface := true, provisionPointSize := 8, recitalImmediatelyBeforeSignature := true, recitalBoldface := true, recitalPointSize := 7} == Voidability.byLessee)

-- provision not boldface (P01): must be boldface
#guard (renewalVoidableBy {residential := true, executedAfterEffectiveDate := true, hasAutomaticRenewalTerm := true, triggeredByPossessionOrNoNotice := true, printed := true, preparedBy := Preparer.lessor, provisionInBody := true, provisionBoldface := false, provisionPointSize := 10, recitalImmediatelyBeforeSignature := true, recitalBoldface := true, recitalPointSize := 10} == Voidability.byLessee)

-- recital not boldface (P01): recital must be boldface
#guard (renewalVoidableBy {residential := true, executedAfterEffectiveDate := true, hasAutomaticRenewalTerm := true, triggeredByPossessionOrNoNotice := true, printed := true, preparedBy := Preparer.lessor, provisionInBody := true, provisionBoldface := true, provisionPointSize := 10, recitalImmediatelyBeforeSignature := true, recitalBoldface := false, recitalPointSize := 10} == Voidability.byLessee)

-- no recital before signature (P01): recital must appear immediately prior to where lessee executes
#guard (renewalVoidableBy {residential := true, executedAfterEffectiveDate := true, hasAutomaticRenewalTerm := true, triggeredByPossessionOrNoNotice := true, printed := true, preparedBy := Preparer.lessor, provisionInBody := true, provisionBoldface := true, provisionPointSize := 8, recitalImmediatelyBeforeSignature := false, recitalBoldface := true, recitalPointSize := 8} == Voidability.byLessee)

-- provision not in body (P01): provision must appear in the body
#guard (renewalVoidableBy {residential := true, executedAfterEffectiveDate := true, hasAutomaticRenewalTerm := true, triggeredByPossessionOrNoNotice := true, printed := true, preparedBy := Preparer.lessor, provisionInBody := false, provisionBoldface := true, provisionPointSize := 8, recitalImmediatelyBeforeSignature := true, recitalBoldface := true, recitalPointSize := 8} == Voidability.byLessee)

-- lessee prepared, noncompliant (P01): party who did not prepare is the lessor
#guard (renewalVoidableBy {residential := true, executedAfterEffectiveDate := true, hasAutomaticRenewalTerm := true, triggeredByPossessionOrNoNotice := true, printed := true, preparedBy := Preparer.lessee, provisionInBody := true, provisionBoldface := true, provisionPointSize := 7, recitalImmediatelyBeforeSignature := true, recitalBoldface := true, recitalPointSize := 8} == Voidability.byLessor)

-- lessee prepared, compliant (P01): compliant
#guard (renewalVoidableBy {residential := true, executedAfterEffectiveDate := true, hasAutomaticRenewalTerm := true, triggeredByPossessionOrNoNotice := true, printed := true, preparedBy := Preparer.lessee, provisionInBody := true, provisionBoldface := true, provisionPointSize := 8, recitalImmediatelyBeforeSignature := true, recitalBoldface := true, recitalPointSize := 8} == Voidability.notVoidable)

-- not residential (P01): section covers only residential leases
#guard (renewalVoidableBy {residential := false, executedAfterEffectiveDate := true, hasAutomaticRenewalTerm := true, triggeredByPossessionOrNoNotice := true, printed := true, preparedBy := Preparer.lessor} == Voidability.notVoidable)

-- executed before effective date (P01): only leases executed after effective date
#guard (renewalVoidableBy {residential := true, executedAfterEffectiveDate := false, hasAutomaticRenewalTerm := true, triggeredByPossessionOrNoNotice := true, printed := true, preparedBy := Preparer.lessor} == Voidability.notVoidable)

-- no automatic renewal term (P01): nothing to void
#guard (renewalVoidableBy {residential := true, executedAfterEffectiveDate := true, hasAutomaticRenewalTerm := false, triggeredByPossessionOrNoNotice := false, printed := true, preparedBy := Preparer.lessor} == Voidability.notVoidable)

-- renewal not triggered by possession or no-notice (P01): section covers only those triggers
#guard (renewalVoidableBy {residential := true, executedAfterEffectiveDate := true, hasAutomaticRenewalTerm := true, triggeredByPossessionOrNoNotice := false, printed := true, preparedBy := Preparer.lessor} == Voidability.notVoidable)

-- not printed, in body and recital, small plain type (P01): type requirements apply only if printed
#guard (renewalVoidableBy {residential := true, executedAfterEffectiveDate := true, hasAutomaticRenewalTerm := true, triggeredByPossessionOrNoNotice := true, printed := false, preparedBy := Preparer.lessor, provisionInBody := true, provisionBoldface := false, provisionPointSize := 0, recitalImmediatelyBeforeSignature := true, recitalBoldface := false, recitalPointSize := 0} == Voidability.notVoidable)

-- not printed, provision not in body (P01): placement in body still required
#guard (renewalVoidableBy {residential := true, executedAfterEffectiveDate := true, hasAutomaticRenewalTerm := true, triggeredByPossessionOrNoNotice := true, printed := false, preparedBy := Preparer.lessor, provisionInBody := false, recitalImmediatelyBeforeSignature := true} == Voidability.byLessee)

-- not printed, no recital (P01): recital still required
#guard (renewalVoidableBy {residential := true, executedAfterEffectiveDate := true, hasAutomaticRenewalTerm := true, triggeredByPossessionOrNoNotice := true, printed := false, preparedBy := Preparer.lessor, provisionInBody := true, recitalImmediatelyBeforeSignature := false} == Voidability.byLessee)

-- waiver does not save noncompliant term (P01 P03): waiver is void
#guard (renewalVoidableBy {residential := true, executedAfterEffectiveDate := true, hasAutomaticRenewalTerm := true, triggeredByPossessionOrNoNotice := true, printed := true, preparedBy := Preparer.lessor, provisionInBody := true, provisionBoldface := true, provisionPointSize := 6, recitalImmediatelyBeforeSignature := true, recitalBoldface := true, recitalPointSize := 8, waiverPresent := true} == Voidability.byLessee)

-- presumption not applied for compliant lease (P02): term cannot be voided under this section
#guard (presumption1945Applies {residential := true, executedAfterEffectiveDate := true, hasAutomaticRenewalTerm := true, triggeredByPossessionOrNoNotice := true, printed := true, preparedBy := Preparer.lessor, provisionInBody := true, provisionBoldface := true, provisionPointSize := 8, recitalImmediatelyBeforeSignature := true, recitalBoldface := true, recitalPointSize := 8} == false)

-- waiver void (P03): any waiver is void as against public policy
#guard (waiverIsVoid {waiverPresent := true} == true)

-- waiver void even in compliant lease (P03): any waiver is void
#guard (waiverIsVoid {residential := true, executedAfterEffectiveDate := true, hasAutomaticRenewalTerm := true, triggeredByPossessionOrNoNotice := true, printed := true, preparedBy := Preparer.lessee, provisionInBody := true, provisionBoldface := true, provisionPointSize := 8, recitalImmediatelyBeforeSignature := true, recitalBoldface := true, recitalPointSize := 8, waiverPresent := true} == true)

end CaliforniaLaw.CIV.S1945_5
