/-!
# Code of Civil Procedure § 1160

Status: **passed**

## The law

Stats. 2018, Ch. 92, Sec. 43 (SB 1289, 2017-18 session). In force from 2019-01-01.

**P01** (a) Every person is guilty of a forcible detainer who either:

**P02** (1) By force, or by menaces and threats of violence, unlawfully holds and keeps the possession of any real property, whether the same was acquired peaceably or otherwise.

**P03** (2) Who, in the night-time, or during the absence of the
occupant of any lands, unlawfully enters upon real property, and who, after demand made for the surrender thereof, for the period of five days, refuses to surrender the same to such former occupant.

**P04** (b) The occupant of real property, within the meaning of this section is one who, within five days preceding such unlawful entry, was in the peaceable and undisturbed possession of such lands.
-/

/-!
## Choices made where the text is open

- P03: "for the period of five days, refuses to surrender": I read this as at least 5 days of refusal (5 counts, 4 does not). It could mean more than 5 days. A person should confirm.
- P04: "within five days preceding such unlawful entry": I read exactly 5 days before entry as inside the window. A person should confirm.
- P03/P04: I require a former occupant under P04 for the entry route, even for the "absence of the occupant" case, because the demand must go to "such former occupant". If there was no such occupant, the entry route fails.
- P03: "demand made ... by the former occupant" and the refusal are taken as the header facts `demandMade` and `refusedToSurrender`. I did not check that the refusal days start after the demand beyond using `daysRefusedAfterDemand`.
- P02: `acquiredPeaceably` is ignored, as the text says it makes no difference. "Force, or menaces and threats" is read as either one being enough.
- Header: no missing facts found. A fact on whether the former occupant's possession ended by the entry is not needed under the plain reading.
- Occupant last in peaceable possession exactly 5 days before the entry: whether that is "within five days preceding such unlawful entry" (P04) depends on how the days are counted, so it is left out.
- Occupant in possession 0 days before the entry (on the day of entry itself): whether a same-day possession counts as "preceding" the entry under P04 is not settled by the words, so it is left out.
-/

/-!
## Points a checker marked as unclear or missing

- P03 'for the period of five days' is read as at least 5 days (>= 5), so exactly 5 days qualifies. This is the plain reading.
- P04 'within five days preceding' is read as <= 5, so exactly 5 days before entry counts. This is the plain reading.
- the code requires a P04 occupant on the night-time branch as well, not only on the absence branch. This is supported by 'surrender the same to such former occupant', which points back to the defined occupant. It is a fair reading, though one could argue that the night-time branch does not need a P04-qualified occupant.
- demandMade is taken to mean a demand made by or for the former occupant (per its field doc). The section only says 'after demand made for the surrender thereof' and does not say who must make it. The code's reading is reasonable.
-/

namespace CaliforniaLaw.CCP.S1160

/-- Facts about one person's holding of one piece of real property (CCP 1160). -/
structure Case where
  /-- P02: the person holds and keeps possession of real property, and that holding is unlawful. -/
  unlawfullyHolds : Bool := false
  /-- P02: the person holds possession by force. -/
  holdsByForce : Bool := false
  /-- P02: the person holds possession by menaces and threats of violence. A separate fact from `holdsByForce`. -/
  holdsByMenacesOrThreats : Bool := false
  /-- P02: the possession was originally acquired peaceably (true) or otherwise (false). The section says this makes no difference; recorded for completeness. -/
  acquiredPeaceably : Bool := false
  /-- P03: the person entered the real property unlawfully. -/
  enteredUnlawfully : Bool := false
  /-- P03: the unlawful entry was made in the night-time. -/
  entryAtNight : Bool := false
  /-- P03: the unlawful entry was made during the absence of the occupant. A separate fact from `entryAtNight`. -/
  entryDuringOccupantAbsence : Bool := false
  /-- P04: whole days before the unlawful entry (counting back from the day of entry) at which the former occupant was last in peaceable and undisturbed possession of the land. `none` means the former occupant had no such possession at all before the entry. Whether a value of exactly 5 is "within five days" is for the rule writer to read from P04. -/
  occupantLastPeaceablePossessionDaysBeforeEntry : Option Nat := none
  /-- P03: a demand for surrender was made to the person, by the former occupant (the person defined in P04). -/
  demandMade : Bool := false
  /-- P03: number of whole days, counted from the demand, for which the person has refused to surrender. Meaningful only if `demandMade`. -/
  daysRefusedAfterDemand : Nat := 0
  /-- P03: the person refused (rather than complied with) the demand to surrender. -/
  refusedToSurrender : Bool := false
  deriving DecidableEq, Repr

/-- Whether the person is guilty of a forcible detainer under CCP 1160(a), by either P02 or P03 (with the occupant defined by P04). It does NOT cover penalties, remedies, any other section's unlawful detainer or eviction procedure, or any court process. -/
-- P01: "Every person is guilty of a forcible detainer who either:" (1) or (2) below.
-- P02: "By force, or by menaces and threats of violence, unlawfully holds and keeps
--   the possession of any real property, whether the same was acquired peaceably or otherwise."
--   "by force, or by menaces and threats" is an either/or; `acquiredPeaceably` is ignored.
-- P03: "in the night-time, or during the absence of the occupant of any lands, unlawfully
--   enters upon real property, and who, after demand made for the surrender thereof, for the
--   period of five days, refuses to surrender the same to such former occupant."
--   Night OR absence; AND entry, demand, refusal. PLAINEST READING: "for the period of
--   five days" means at least 5 days (>= 5). Listed in the open points above.
-- P04: "The occupant ... is one who, within five days preceding such unlawful entry, was in
--   the peaceable and undisturbed possession of such lands."
--   PLAINEST READING: exactly 5 days before counts as within (<= 5). No such occupant
--   (`none`) means there is no former occupant to demand from, so P03 fails.
def isForcibleDetainer (c : Case) : Bool :=
  let byForceOrThreat : Bool :=
    c.unlawfullyHolds && (c.holdsByForce || c.holdsByMenacesOrThreats)
  let hasFormerOccupant : Bool :=
    match c.occupantLastPeaceablePossessionDaysBeforeEntry with
    | some d => decide (d ≤ 5)
    | none => false
  let byEntryAndRefusal : Bool :=
    c.enteredUnlawfully && (c.entryAtNight || c.entryDuringOccupantAbsence)
      && hasFormerOccupant && c.demandMade && c.refusedToSurrender
      && decide (5 ≤ c.daysRefusedAfterDemand)
  byForceOrThreat || byEntryAndRefusal

-- Tests
#guard isForcibleDetainer { unlawfullyHolds := true, holdsByForce := true }
#guard isForcibleDetainer { unlawfullyHolds := true, holdsByMenacesOrThreats := true }
#guard !isForcibleDetainer { unlawfullyHolds := true }
#guard !isForcibleDetainer { holdsByForce := true }
#guard isForcibleDetainer { enteredUnlawfully := true, entryAtNight := true, occupantLastPeaceablePossessionDaysBeforeEntry := some 3, demandMade := true, refusedToSurrender := true, daysRefusedAfterDemand := 5 }
#guard !isForcibleDetainer { enteredUnlawfully := true, entryAtNight := true, occupantLastPeaceablePossessionDaysBeforeEntry := some 3, demandMade := true, refusedToSurrender := true, daysRefusedAfterDemand := 4 }
#guard isForcibleDetainer { enteredUnlawfully := true, entryDuringOccupantAbsence := true, occupantLastPeaceablePossessionDaysBeforeEntry := some 5, demandMade := true, refusedToSurrender := true, daysRefusedAfterDemand := 6 }
#guard !isForcibleDetainer { enteredUnlawfully := true, entryDuringOccupantAbsence := true, occupantLastPeaceablePossessionDaysBeforeEntry := some 6, demandMade := true, refusedToSurrender := true, daysRefusedAfterDemand := 6 }
#guard !isForcibleDetainer { enteredUnlawfully := true, entryAtNight := true, occupantLastPeaceablePossessionDaysBeforeEntry := none, demandMade := true, refusedToSurrender := true, daysRefusedAfterDemand := 9 }
#guard !isForcibleDetainer { enteredUnlawfully := true, occupantLastPeaceablePossessionDaysBeforeEntry := some 0, demandMade := true, refusedToSurrender := true, daysRefusedAfterDemand := 9 }
#guard !isForcibleDetainer { enteredUnlawfully := true, entryAtNight := true, occupantLastPeaceablePossessionDaysBeforeEntry := some 0, demandMade := true, refusedToSurrender := false, daysRefusedAfterDemand := 9 }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nothing happened (P01): no facts make either paragraph apply
#guard (isForcibleDetainer {} == false)

-- unlawful holding by force (P01 P02): by force unlawfully holds and keeps possession
#guard (isForcibleDetainer {unlawfullyHolds := true, holdsByForce := true} == true)

-- unlawful holding by menaces and threats (P01 P02): or by menaces and threats of violence
#guard (isForcibleDetainer {unlawfullyHolds := true, holdsByMenacesOrThreats := true} == true)

-- unlawful holding by force, acquired peaceably (P02): whether the same was acquired peaceably or otherwise
#guard (isForcibleDetainer {unlawfullyHolds := true, holdsByForce := true, acquiredPeaceably := true} == true)

-- unlawful holding by both force and threats (P02): either means suffices, both together too
#guard (isForcibleDetainer {unlawfullyHolds := true, holdsByForce := true, holdsByMenacesOrThreats := true} == true)

-- unlawful holding without force or threats (P02): P02 needs force or menaces and threats
#guard (isForcibleDetainer {unlawfullyHolds := true, acquiredPeaceably := true} == false)

-- force but holding not unlawful (P02): P02 needs the holding to be unlawful
#guard (isForcibleDetainer {holdsByForce := true, holdsByMenacesOrThreats := true} == false)

-- night entry, refused 5 days, occupant 2 days before (P01 P03 P04): all elements of P03, refusal for exactly the five-day period
#guard (isForcibleDetainer {enteredUnlawfully := true, entryAtNight := true, occupantLastPeaceablePossessionDaysBeforeEntry := some 2, demandMade := true, daysRefusedAfterDemand := 5, refusedToSurrender := true} == true)

-- absence entry, refused 5 days, occupant 2 days before (P03 P04): during the absence of the occupant is the alternative to night-time
#guard (isForcibleDetainer {enteredUnlawfully := true, entryDuringOccupantAbsence := true, occupantLastPeaceablePossessionDaysBeforeEntry := some 2, demandMade := true, daysRefusedAfterDemand := 5, refusedToSurrender := true} == true)

-- refused only 4 days (P03): refusal must last for the period of five days; 4 is one under
#guard (isForcibleDetainer {enteredUnlawfully := true, entryAtNight := true, occupantLastPeaceablePossessionDaysBeforeEntry := some 2, demandMade := true, daysRefusedAfterDemand := 4, refusedToSurrender := true} == false)

-- refused 6 days (P03): 6 days of refusal includes the five-day period
#guard (isForcibleDetainer {enteredUnlawfully := true, entryAtNight := true, occupantLastPeaceablePossessionDaysBeforeEntry := some 2, demandMade := true, daysRefusedAfterDemand := 6, refusedToSurrender := true} == true)

-- no demand made (P03): refusal must come after demand made for the surrender
#guard (isForcibleDetainer {enteredUnlawfully := true, entryAtNight := true, occupantLastPeaceablePossessionDaysBeforeEntry := some 2, demandMade := false, daysRefusedAfterDemand := 5, refusedToSurrender := true} == false)

-- did not refuse (P03): P03 requires that the person refuses to surrender
#guard (isForcibleDetainer {enteredUnlawfully := true, entryAtNight := true, occupantLastPeaceablePossessionDaysBeforeEntry := some 2, demandMade := true, daysRefusedAfterDemand := 5, refusedToSurrender := false} == false)

-- entry by day with occupant present (P03): entry must be in the night-time or during the occupant's absence
#guard (isForcibleDetainer {enteredUnlawfully := true, occupantLastPeaceablePossessionDaysBeforeEntry := some 2, demandMade := true, daysRefusedAfterDemand := 5, refusedToSurrender := true} == false)

-- entry not unlawful (P03): P03 requires that the person unlawfully enters
#guard (isForcibleDetainer {entryAtNight := true, entryDuringOccupantAbsence := true, occupantLastPeaceablePossessionDaysBeforeEntry := some 2, demandMade := true, daysRefusedAfterDemand := 5, refusedToSurrender := true} == false)

-- no prior occupant (P03 P04): no one is an occupant under P04, so there is no former occupant to refuse
#guard (isForcibleDetainer {enteredUnlawfully := true, entryAtNight := true, occupantLastPeaceablePossessionDaysBeforeEntry := (none : Option Nat), demandMade := true, daysRefusedAfterDemand := 5, refusedToSurrender := true} == false)

-- occupant 4 days before entry (P03 P04): 4 days is within five days preceding the entry
#guard (isForcibleDetainer {enteredUnlawfully := true, entryDuringOccupantAbsence := true, occupantLastPeaceablePossessionDaysBeforeEntry := some 4, demandMade := true, daysRefusedAfterDemand := 5, refusedToSurrender := true} == true)

-- occupant 6 days before entry (P03 P04): 6 days is not within five days preceding the entry
#guard (isForcibleDetainer {enteredUnlawfully := true, entryDuringOccupantAbsence := true, occupantLastPeaceablePossessionDaysBeforeEntry := some 6, demandMade := true, daysRefusedAfterDemand := 5, refusedToSurrender := true} == false)

-- occupant 1 day before, night and absence (P03 P04): both entry conditions met, occupant within five days, refused past five days
#guard (isForcibleDetainer {enteredUnlawfully := true, entryAtNight := true, entryDuringOccupantAbsence := true, occupantLastPeaceablePossessionDaysBeforeEntry := some 1, demandMade := true, daysRefusedAfterDemand := 10, refusedToSurrender := true} == true)

-- P03 fails but P02 holds (P01 P02 P03): either paragraph is enough (who either)
#guard (isForcibleDetainer {unlawfullyHolds := true, holdsByMenacesOrThreats := true, enteredUnlawfully := true, entryAtNight := true, occupantLastPeaceablePossessionDaysBeforeEntry := some 6, demandMade := true, daysRefusedAfterDemand := 4, refusedToSurrender := true} == true)

-- P02 fails but P03 holds (P01 P02 P03): P03 alone suffices; P02 needing force does not block it
#guard (isForcibleDetainer {unlawfullyHolds := true, enteredUnlawfully := true, entryAtNight := true, occupantLastPeaceablePossessionDaysBeforeEntry := some 3, demandMade := true, daysRefusedAfterDemand := 5, refusedToSurrender := true} == true)

-- force without unlawful holding, P03 short of days (P02 P03): neither paragraph is fully met
#guard (isForcibleDetainer {holdsByForce := true, enteredUnlawfully := true, entryAtNight := true, occupantLastPeaceablePossessionDaysBeforeEntry := some 3, demandMade := true, daysRefusedAfterDemand := 4, refusedToSurrender := true} == false)

end CaliforniaLaw.CCP.S1160
