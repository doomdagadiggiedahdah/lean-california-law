/-!
# Civil Code § 1942.1

Status: **passed**

## The law

Stats. 1970, Ch. 1280. In force from between 1970-01-01 and 1972-01-01 (exact day not in files).

**P01** Any agreement by a lessee of a dwelling waiving or modifying his rights under Section 1941 or 1942 shall be void as contrary to public policy with respect to any condition which renders the premises untenantable, except that the lessor and the lessee may agree that the lessee shall undertake to improve, repair or maintain all or stipulated portions of the dwelling as part of the consideration for rental.

**P02** The lessor and lessee may, if an agreement is in writing, set forth the provisions of Sections 1941 to 1942.1, inclusive, and provide that any controversy relating to a condition of
the premises claimed to make them untenantable may by application of either party be submitted to arbitration, pursuant to the provisions of Title 9 (commencing with Section 1280), Part 3 of the Code of Civil Procedure, and that the costs of such arbitration shall be apportioned by the arbitrator between the parties.
-/

/-!
## Choices made where the text is open

- Does the repair-undertaking exception save the whole agreement, or only the repair term while any other waiver stays void? Assumed: the agreement is not void.
- Does the repair exception apply to an untenantable condition not caused by the lessee? Assumed: yes, as written.
- Written arbitration clause in a lease that is not for a dwelling: P02 does not itself say "dwelling", so whether the clause is "permitted by this section" is unclear.
-/

/-!
## Points a checker marked as unclear or missing

- hasArbitrationClause bundles all the P02 elements into one flag: setting forth 1941 to 1942.1, application by either party, CCP Title 9 arbitration, and costs apportioned by the arbitrator. A clause missing one element (for example, only the lessor may apply) cannot be shown separately.
- For a repair undertaking agreed as consideration for rent, the P01 exception is read as fully removing voidness. That is a fair reading.
-/

namespace CaliforniaLaw.CIV.S1942_1

/-- Facts about a lease agreement term for a dwelling (CIV 1942.1). -/
structure Case where
  /-- The premises are a dwelling and the agreement is by a lessee (P01). -/
  isDwellingLease : Bool := false
  /-- The agreement waives or modifies the lessee's rights under Section 1941 or 1942 (P01). -/
  waivesOrModifies1941or1942 : Bool := false
  /-- The condition concerned renders the premises untenantable (P01). -/
  conditionMakesUntenantable : Bool := false
  /-- The agreement is that the lessee will improve, repair or maintain all or stipulated parts of the dwelling as part of the rent consideration (P01). -/
  lesseeUndertakesRepairAsConsideration : Bool := false
  /-- The agreement is in writing (P02). -/
  agreementInWriting : Bool := false
  /-- The agreement sets out Sections 1941 to 1942.1 and provides for arbitration of untenantability disputes on application of either party under CCP Title 9, Part 3, with costs apportioned by the arbitrator (P02). -/
  hasArbitrationClause : Bool := false
  deriving DecidableEq, Repr

/-- 1 if the waiver or modification is void as contrary to public policy under this section, else 0 (P01). -/
/- P01: "Any agreement by a lessee of a dwelling waiving or modifying his rights under Section 1941 or 1942 shall be void ... with respect to any condition which renders the premises untenantable, except that the lessor and the lessee may agree that the lessee shall undertake to improve, repair or maintain all or stipulated portions of the dwelling as part of the consideration for rental."
   Reading: the "except" removes the voidness for a repair-undertaking agreement. -/
def waiver_void (c : Case) : Nat :=
  if c.isDwellingLease && c.waivesOrModifies1941or1942 && c.conditionMakesUntenantable
     && !c.lesseeUndertakesRepairAsConsideration
  then 1 else 0

/-- 1 if the arbitration clause is permitted by this section, else 0 (P02). Does NOT cover other arbitration law. -/
/- P02: "The lessor and lessee may, if an agreement is in writing, set forth the provisions of Sections 1941 to 1942.1 ... and provide that any controversy ... may by application of either party be submitted to arbitration ... and that the costs ... shall be apportioned by the arbitrator." -/
def arbitration_clause_permitted (c : Case) : Nat :=
  if c.agreementInWriting && c.hasArbitrationClause then 1 else 0

#guard waiver_void { isDwellingLease := true, waivesOrModifies1941or1942 := true, conditionMakesUntenantable := true } = 1
#guard waiver_void { waivesOrModifies1941or1942 := true, conditionMakesUntenantable := true } = 0
#guard waiver_void { isDwellingLease := true, conditionMakesUntenantable := true } = 0
#guard waiver_void { isDwellingLease := true, waivesOrModifies1941or1942 := true } = 0
#guard waiver_void { isDwellingLease := true, waivesOrModifies1941or1942 := true, conditionMakesUntenantable := true, lesseeUndertakesRepairAsConsideration := true } = 0
#guard arbitration_clause_permitted { agreementInWriting := true, hasArbitrationClause := true } = 1
#guard arbitration_clause_permitted { hasArbitrationClause := true } = 0
#guard arbitration_clause_permitted { agreementInWriting := true } = 0
#guard arbitration_clause_permitted {} = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- waiver of untenantability rights (P01): void as contrary to public policy
#guard (waiver_void {isDwellingLease := true, waivesOrModifies1941or1942 := true, conditionMakesUntenantable := true} == 1)

-- lessee undertakes repair as consideration (P01): exception for lessee undertaking repairs as part of consideration
#guard (waiver_void {isDwellingLease := true, waivesOrModifies1941or1942 := true, conditionMakesUntenantable := true, lesseeUndertakesRepairAsConsideration := true} == 0)

-- condition not untenantable (P01): voidness limited to conditions rendering premises untenantable
#guard (waiver_void {isDwellingLease := true, waivesOrModifies1941or1942 := true, conditionMakesUntenantable := false} == 0)

-- not a dwelling lease (P01): applies to lessee of a dwelling
#guard (waiver_void {isDwellingLease := false, waivesOrModifies1941or1942 := true, conditionMakesUntenantable := true} == 0)

-- no waiver or modification (P01): nothing to void
#guard (waiver_void {isDwellingLease := true, waivesOrModifies1941or1942 := false, conditionMakesUntenantable := true} == 0)

-- waiver void despite written arbitration clause (P01 P02): arbitration clause does not save a waiver
#guard (waiver_void {isDwellingLease := true, waivesOrModifies1941or1942 := true, conditionMakesUntenantable := true, agreementInWriting := true, hasArbitrationClause := true} == 1)

-- repair undertaking, not untenantable (P01): not void
#guard (waiver_void {isDwellingLease := true, waivesOrModifies1941or1942 := true, conditionMakesUntenantable := false, lesseeUndertakesRepairAsConsideration := true} == 0)

-- written arbitration clause (P02): permitted if in writing
#guard (arbitration_clause_permitted {isDwellingLease := true, agreementInWriting := true, hasArbitrationClause := true} == 1)

-- oral arbitration clause (P02): agreement must be in writing
#guard (arbitration_clause_permitted {isDwellingLease := true, agreementInWriting := false, hasArbitrationClause := true} == 0)

-- written, no clause (P02): no qualifying clause
#guard (arbitration_clause_permitted {isDwellingLease := true, agreementInWriting := true, hasArbitrationClause := false} == 0)

-- defaults (P02): no clause, not in writing
#guard (arbitration_clause_permitted {} == 0)

-- written clause alongside void waiver (P01 P02): P02 permits clause independently
#guard (arbitration_clause_permitted {isDwellingLease := true, waivesOrModifies1941or1942 := true, conditionMakesUntenantable := true, agreementInWriting := true, hasArbitrationClause := true} == 1)

-- written clause with repair undertaking (P01 P02): P02 satisfied
#guard (arbitration_clause_permitted {isDwellingLease := true, lesseeUndertakesRepairAsConsideration := true, agreementInWriting := true, hasArbitrationClause := true} == 1)

end CaliforniaLaw.CIV.S1942_1
