/-!
# Commercial Code § 2209

Status: **passed**

## The law

Stats. 2023, Ch. 210, Sec. 10 (SB 95, 2023-24 session). In force from 2024-01-01.

**P01** (1) An agreement modifying a contract within this division needs no consideration to be binding.

**P02** (2) A signed agreement which excludes modification or rescission except by a signed writing or other signed record cannot be otherwise modified or rescinded, but except as between merchants such a requirement on a form supplied by the merchant must be separately signed by the other party.

**P03** (3) The requirements of the statute of frauds section of this division (Section 2201) must be satisfied if the contract as modified is within its provisions.

**P04** (4) Although an attempt at modification or rescission does not satisfy the requirements of subdivision (2) or (3) it can operate as a waiver.

**P05** (5) A party who has made a waiver affecting an executory portion of the contract may retract the waiver by reasonable notification received by the other party that strict performance will be required of any term waived, unless the retraction would be unjust in view of a material change of position in reliance on the waiver.
-/

/-!
## Choices made where the text is open

- Subdivision (2): I read "such a requirement on a form supplied by the merchant must be separately signed" as making the clause ineffective if the parties are not both merchants and the other party did not separately sign it. Please confirm.
- Subdivision (4): the header supplies only `waiverMade`. I did not model how a failed modification becomes a waiver. Please confirm that the caller decides this.
- Subdivision (5): I let only a waiver affecting an executory portion be retracted. A non-executory waiver stays in force.
- Whether a modification that is signed (modificationSigned) automatically satisfies the statute of frauds under Section 2201; the section leaves this to Section 2201.
-/

/-!
## Points a checker marked as unclear or missing

- P04 says a failed attempt 'can operate as a waiver'. The code takes waiverMade as an input instead of deriving it, which is fair because 'can' is permissive.
- retractionNoticeReceived folds 'reasonable' and 'received' (P05) into one flag.
- Rescission under P02 is not modelled separately; only modification is.
-/

namespace CaliforniaLaw.COM.S2209

/-- Facts about a modification of a contract within the sales division (COM 2209). -/
structure Case where
  /-- P01: the parties agreed to the modification. -/
  agreedModification : Bool := false
  /-- P02: the contract is a signed agreement excluding modification or rescission except by a signed writing or record. -/
  hasNoOralModClause : Bool := false
  /-- P02: the modification is made by a signed writing or other signed record. -/
  modificationSigned : Bool := false
  /-- P02: both parties are merchants. -/
  bothMerchants : Bool := false
  /-- P02: the exclusion clause is on a form supplied by a merchant. -/
  clauseOnMerchantForm : Bool := false
  /-- P02: the other party separately signed the clause. -/
  clauseSeparatelySigned : Bool := false
  /-- P03: the contract as modified is within the statute of frauds (Section 2201). -/
  withinStatuteOfFrauds : Bool := false
  /-- P03: the statute of frauds requirements are satisfied for the modified contract. -/
  statuteOfFraudsSatisfied : Bool := false
  /-- P04: a waiver was made (an attempted modification or rescission operating as waiver). -/
  waiverMade : Bool := false
  /-- P05: the waiver affects an executory portion of the contract. -/
  waiverExecutory : Bool := false
  /-- P05: reasonable notification was received by the other party that strict performance will be required of the waived term. -/
  retractionNoticeReceived : Bool := false
  /-- P05: retraction would be unjust given a material change of position in reliance on the waiver. -/
  retractionUnjust : Bool := false
  deriving DecidableEq, Repr

-- "A signed agreement which excludes modification or rescission except by a signed
-- writing or other signed record cannot be otherwise modified or rescinded, but except
-- as between merchants such a requirement on a form supplied by the merchant must be
-- separately signed by the other party."
-- Reading: the clause is effective unless it is on a merchant's form, the parties are
-- not both merchants, and the other party did not separately sign it.
def clauseEffective (c : Case) : Bool :=
  c.hasNoOralModClause &&
    !(c.clauseOnMerchantForm && !c.bothMerchants && !c.clauseSeparatelySigned)

/-- Whether the modification is binding as a modification (P01-P03). Does NOT cover waiver (P04). -/
-- P01 "needs no consideration to be binding": agreement alone suffices.
-- P02 an effective clause requires a signed writing/record.
-- P03 "must be satisfied if the contract as modified is within its provisions".
def modificationBinding (c : Case) : Bool :=
  c.agreedModification &&
    (!clauseEffective c || c.modificationSigned) &&
    (!c.withinStatuteOfFrauds || c.statuteOfFraudsSatisfied)

/-- Whether a waiver is still in force after any retraction (P04, P05). -/
-- P05 "may retract the waiver by reasonable notification received by the other party
-- ... unless the retraction would be unjust in view of a material change of position".
-- Only a waiver affecting an executory portion can be retracted.
def waiverInForce (c : Case) : Bool :=
  c.waiverMade &&
    !(c.waiverExecutory && c.retractionNoticeReceived && !c.retractionUnjust)

#guard modificationBinding { agreedModification := true } = true
#guard modificationBinding {} = false
#guard modificationBinding { agreedModification := true, hasNoOralModClause := true } = false
#guard modificationBinding { agreedModification := true, hasNoOralModClause := true, modificationSigned := true } = true
#guard modificationBinding { agreedModification := true, hasNoOralModClause := true, clauseOnMerchantForm := true } = true
#guard modificationBinding { agreedModification := true, hasNoOralModClause := true, clauseOnMerchantForm := true, bothMerchants := true } = false
#guard modificationBinding { agreedModification := true, hasNoOralModClause := true, clauseOnMerchantForm := true, clauseSeparatelySigned := true } = false
#guard modificationBinding { agreedModification := true, withinStatuteOfFrauds := true } = false
#guard modificationBinding { agreedModification := true, withinStatuteOfFrauds := true, statuteOfFraudsSatisfied := true } = true
#guard waiverInForce { waiverMade := true } = true
#guard waiverInForce {} = false
#guard waiverInForce { waiverMade := true, waiverExecutory := true, retractionNoticeReceived := true } = false
#guard waiverInForce { waiverMade := true, waiverExecutory := true, retractionNoticeReceived := true, retractionUnjust := true } = true
#guard waiverInForce { waiverMade := true, waiverExecutory := false, retractionNoticeReceived := true } = true
#guard waiverInForce { waiverMade := true, waiverExecutory := true } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- plain agreed modification, no consideration needed (P01): an agreement modifying needs no consideration to be binding
#guard (modificationBinding {agreedModification := true} == true)

-- no agreement to modify (P01): nothing was agreed, so there is no modification
#guard (modificationBinding {} == false)

-- no-oral-mod clause, unsigned modification, merchants (P02): signed agreement excluding modification except by signed writing cannot be otherwise modified
#guard (modificationBinding {agreedModification := true, hasNoOralModClause := true, bothMerchants := true} == false)

-- no-oral-mod clause, signed modification (P02): modification made by signed writing satisfies the clause
#guard (modificationBinding {agreedModification := true, hasNoOralModClause := true, modificationSigned := true} == true)

-- clause on merchant form, non-merchant did not separately sign (P02): except between merchants the requirement on a merchant's form must be separately signed; not signed so it does not bar the unsigned modification
#guard (modificationBinding {agreedModification := true, hasNoOralModClause := true, clauseOnMerchantForm := true} == true)

-- clause on merchant form, non-merchant separately signed (P02): requirement separately signed, so unsigned modification is barred
#guard (modificationBinding {agreedModification := true, hasNoOralModClause := true, clauseOnMerchantForm := true, clauseSeparatelySigned := true} == false)

-- clause on merchant form between merchants, not separately signed (P02): separate signing is not needed as between merchants
#guard (modificationBinding {agreedModification := true, hasNoOralModClause := true, bothMerchants := true, clauseOnMerchantForm := true} == false)

-- clause not on merchant form, non-merchants, unsigned modification (P02): separate-signing rule only concerns forms supplied by the merchant; clause stands
#guard (modificationBinding {agreedModification := true, hasNoOralModClause := true} == false)

-- modified contract within statute of frauds, not satisfied (P03): statute of frauds must be satisfied if contract as modified is within it
#guard (modificationBinding {agreedModification := true, withinStatuteOfFrauds := true} == false)

-- within statute of frauds, satisfied (P03): requirement met
#guard (modificationBinding {agreedModification := true, withinStatuteOfFrauds := true, statuteOfFraudsSatisfied := true} == true)

-- signed mod meets clause but statute of frauds unmet (P02 P03): both (2) and (3) must be met
#guard (modificationBinding {agreedModification := true, hasNoOralModClause := true, modificationSigned := true, withinStatuteOfFrauds := true} == false)

-- no waiver made (P04): no waiver exists
#guard (waiverInForce {} == false)

-- waiver made, not retracted (P04 P05): no retraction notice received
#guard (waiverInForce {waiverMade := true, waiverExecutory := true} == true)

-- executory waiver retracted by notice (P05): reasonable notification received retracts the waiver
#guard (waiverInForce {waiverMade := true, waiverExecutory := true, retractionNoticeReceived := true} == false)

-- retraction unjust due to reliance (P05): retraction not allowed when unjust given material change of position
#guard (waiverInForce {waiverMade := true, waiverExecutory := true, retractionNoticeReceived := true, retractionUnjust := true} == true)

-- non-executory waiver, notice sent (P05): only a waiver affecting an executory portion may be retracted
#guard (waiverInForce {waiverMade := true, retractionNoticeReceived := true} == true)

-- failed modification still operates as waiver (P02 P04): attempt failing (2) can operate as a waiver
#guard (waiverInForce {agreedModification := true, hasNoOralModClause := true, bothMerchants := true, waiverMade := true} == true)

end CaliforniaLaw.COM.S2209
