/-!
# Business and Professions Code § 17202

Status: **passed**

## The law

Stats. 1977, Ch. 299. In force from between 1977-01-01 and 1979-01-01 (exact day not in files).

**P01** Notwithstanding Section 3369 of the Civil Code, specific or preventive relief may be granted to enforce a penalty, forfeiture, or penal law in a case of unfair competition.
-/

/-!
## Choices made where the text is open

- Civil Code 3369 is not in the files, so what it would otherwise bar is unknown. Reading: relief is "may be granted" (not barred by 3369) only when all three header facts hold; outside that, this section says nothing and the function returns false.
-/

/-!
## Points a checker marked as unclear or missing

- false outside these conditions means 'this section gives no permission', not 'relief is barred'; the doc comment says so.
-/

namespace CaliforniaLaw.BPC.S17202

/-- One request for relief. -/
structure Case where
  /-- The case is one of unfair competition (P01). -/
  isUnfairCompetition : Bool := false
  /-- The relief sought is specific or preventive relief (P01). -/
  reliefSpecificOrPreventive : Bool := false
  /-- The relief is to enforce a penalty, forfeiture, or penal law (P01). -/
  enforcesPenaltyForfeitureOrPenalLaw : Bool := false
  deriving DecidableEq, Repr

/-- True if Civil Code Section 3369 does not bar the relief, i.e. the court may grant it under P01. Does NOT mean the court must grant it, nor cover other requirements. -/
-- "Notwithstanding Section 3369 of the Civil Code, specific or preventive relief may be granted
-- to enforce a penalty, forfeiture, or penal law in a case of unfair competition."
-- Plain reading: true only when all three facts hold; otherwise this section gives no permission.
def reliefMayBeGranted (c : Case) : Bool :=
  c.isUnfairCompetition && c.reliefSpecificOrPreventive && c.enforcesPenaltyForfeitureOrPenalLaw

#guard reliefMayBeGranted { isUnfairCompetition := true, reliefSpecificOrPreventive := true, enforcesPenaltyForfeitureOrPenalLaw := true } = true
#guard reliefMayBeGranted { isUnfairCompetition := false, reliefSpecificOrPreventive := true, enforcesPenaltyForfeitureOrPenalLaw := true } = false
#guard reliefMayBeGranted { isUnfairCompetition := true, reliefSpecificOrPreventive := false, enforcesPenaltyForfeitureOrPenalLaw := true } = false
#guard reliefMayBeGranted { isUnfairCompetition := true, reliefSpecificOrPreventive := true, enforcesPenaltyForfeitureOrPenalLaw := false } = false
#guard reliefMayBeGranted {} = false
#guard reliefMayBeGranted { isUnfairCompetition := true } = false
#guard reliefMayBeGranted { reliefSpecificOrPreventive := true, enforcesPenaltyForfeitureOrPenalLaw := true } = false
#guard reliefMayBeGranted { enforcesPenaltyForfeitureOrPenalLaw := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all three met (P01): specific relief to enforce a penalty in an unfair competition case may be granted
#guard (reliefMayBeGranted {isUnfairCompetition := true, reliefSpecificOrPreventive := true, enforcesPenaltyForfeitureOrPenalLaw := true} == true)

-- not unfair competition (P01): P01 only lifts the bar in a case of unfair competition
#guard (reliefMayBeGranted {isUnfairCompetition := false, reliefSpecificOrPreventive := true, enforcesPenaltyForfeitureOrPenalLaw := true} == false)

-- not specific or preventive relief (P01): P01 covers only specific or preventive relief
#guard (reliefMayBeGranted {isUnfairCompetition := true, reliefSpecificOrPreventive := false, enforcesPenaltyForfeitureOrPenalLaw := true} == false)

-- not enforcing a penalty (P01): P01 grants relief only to enforce a penalty, forfeiture or penal law
#guard (reliefMayBeGranted {isUnfairCompetition := true, reliefSpecificOrPreventive := true, enforcesPenaltyForfeitureOrPenalLaw := false} == false)

-- only penalty (P01): neither unfair competition nor specific relief
#guard (reliefMayBeGranted {enforcesPenaltyForfeitureOrPenalLaw := true} == false)

-- only specific relief (P01): no unfair competition and no penalty
#guard (reliefMayBeGranted {reliefSpecificOrPreventive := true} == false)

-- only unfair competition (P01): no specific relief and no penalty
#guard (reliefMayBeGranted {isUnfairCompetition := true} == false)

-- nothing (P01): no condition of P01 met
#guard (reliefMayBeGranted {} == false)

-- all met, decide form (P01): same as all three met
#guard (decide (reliefMayBeGranted {enforcesPenaltyForfeitureOrPenalLaw := true, isUnfairCompetition := true, reliefSpecificOrPreventive := true} = true))

-- penal law, no unfair competition, decide form (P01): outside unfair competition
#guard (decide (reliefMayBeGranted {reliefSpecificOrPreventive := true, enforcesPenaltyForfeitureOrPenalLaw := true} = false))

-- unfair competition, damages for penalty (P01): relief is not specific or preventive
#guard (!(reliefMayBeGranted {isUnfairCompetition := true, enforcesPenaltyForfeitureOrPenalLaw := true}))

-- unfair competition, specific relief, no penalty, negation form (P01): relief does not enforce a penalty, forfeiture or penal law
#guard (!(reliefMayBeGranted {isUnfairCompetition := true, reliefSpecificOrPreventive := true}))

end CaliforniaLaw.BPC.S17202
