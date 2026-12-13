/-!
# Civil Code § 1954.602

Status: **passed**

## The law

Stats. 2016, Ch. 599, Sec. 3 (AB 551, 2015-16 session). In force from 2017-01-01.

**P01** (a) A landlord shall not show, rent, or lease to a prospective tenant any vacant dwelling unit that the landlord knows has a current bed bug infestation.

**P02** (b) This section does not impose a duty on a landlord to inspect a dwelling unit or the common areas of the premises for bed bugs if the landlord has no notice of a suspected or actual bed bug infestation.

**P03** If a bed bug infestation is evident on visual
inspection, the landlord shall be considered to have notice pursuant to this section.
-/

/-!
## Choices made where the text is open

- If an infestation is evident on visual inspection, the landlord is deemed to have "notice" (P03), but the ban in P01 turns on what the landlord "knows". Does deemed notice count as knowledge? I treated them as separate, so deemed notice does not trigger the ban by itself.
- Does the landlord have any inspection duty once notice exists? The section only says it creates no duty when there is no notice. I read it as creating no inspection duty in any case, so landlordMustInspect is always false.
- It is unclear whether an infestation "evident on visual inspection" (deemed notice, P03), without actual knowledge, is enough for the (a) ban, which says "knows".
- It is unclear whether the section imposes a duty to inspect once the landlord has notice. (b) only says there is no duty without notice.
-/

/-!
## Points a checker marked as unclear or missing

- Under P03, an infestation that is evident on visual inspection gives the landlord 'notice'. The code does not treat that as the 'knows' that P01 requires. Notice and knowledge are different words, so this is a fair reading.
- landlordMustInspect is always false. P02 only says the section creates no duty when there is no notice. It is silent when there is notice and creates no duty there either, so returning false is defensible.
-/

namespace CaliforniaLaw.CIV.S1954_602

/-- Facts for CIV 1954.602 (bed bugs). -/
structure Case where
  /-- True if the dwelling unit is vacant. P01 -/
  unitVacant : Bool := false
  /-- True if the unit currently has a bed bug infestation. P01 -/
  currentInfestation : Bool := false
  /-- True if the landlord knows of the current infestation. P01 -/
  landlordKnowsInfestation : Bool := false
  /-- True if the landlord has notice of a suspected or actual infestation. P02 -/
  landlordHasNotice : Bool := false
  /-- True if the infestation is evident on visual inspection (landlord then deemed to have notice). P03 -/
  evidentOnVisualInspection : Bool := false
  deriving DecidableEq, Repr

/-- Whether the landlord is prohibited from showing, renting or leasing the unit to a prospective tenant. Does NOT cover remedies. -/
/- P01: "A landlord shall not show, rent, or lease to a prospective tenant any vacant dwelling unit that the landlord knows has a current bed bug infestation." -/
def showingOrRentingProhibited (c : Case) : Bool :=
  c.unitVacant && c.currentInfestation && c.landlordKnowsInfestation

/- P03: "If a bed bug infestation is evident on visual inspection, the landlord shall be considered to have notice pursuant to this section."
   Helper: notice, actual or deemed. It is NOT treated as knowledge for P01 (plainest reading: notice and knowledge differ). -/
def noticeDeemed (c : Case) : Bool :=
  c.landlordHasNotice || c.evidentOnVisualInspection

/-- Whether the landlord has a duty under this section to inspect the unit or common areas for bed bugs. -/
/- P02: "This section does not impose a duty on a landlord to inspect a dwelling unit or the common areas of the premises for bed bugs if the landlord has no notice of a suspected or actual bed bug infestation."
   Plainest reading: the section imposes no inspection duty at all (it creates none even when notice exists). -/
def landlordMustInspect (c : Case) : Bool :=
  if noticeDeemed c then false else false

#guard showingOrRentingProhibited { unitVacant := true, currentInfestation := true, landlordKnowsInfestation := true } = true
#guard showingOrRentingProhibited { unitVacant := false, currentInfestation := true, landlordKnowsInfestation := true } = false
#guard showingOrRentingProhibited { unitVacant := true, currentInfestation := false, landlordKnowsInfestation := true } = false
#guard showingOrRentingProhibited { unitVacant := true, currentInfestation := true, landlordKnowsInfestation := false } = false
#guard showingOrRentingProhibited {} = false
#guard landlordMustInspect {} = false
#guard landlordMustInspect { landlordHasNotice := true } = false
#guard landlordMustInspect { evidentOnVisualInspection := true } = false
#guard noticeDeemed { evidentOnVisualInspection := true } = true
#guard noticeDeemed {} = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- vacant, infested, landlord knows (P01): all elements of (a)
#guard (showingOrRentingProhibited {unitVacant := true, currentInfestation := true, landlordKnowsInfestation := true, landlordHasNotice := true} == true)

-- occupied unit (P01): (a) covers only vacant units
#guard (showingOrRentingProhibited {unitVacant := false, currentInfestation := true, landlordKnowsInfestation := true, landlordHasNotice := true} == false)

-- vacant, no infestation (P01): no current infestation
#guard (showingOrRentingProhibited {unitVacant := true, currentInfestation := false, landlordKnowsInfestation := false} == false)

-- vacant, infested, landlord unaware, not evident (P01 P02): landlord must know
#guard (showingOrRentingProhibited {unitVacant := true, currentInfestation := true, landlordKnowsInfestation := false, landlordHasNotice := false, evidentOnVisualInspection := false} == false)

-- all facts true (P01 P03): vacant, infested, known
#guard (showingOrRentingProhibited {unitVacant := true, currentInfestation := true, landlordKnowsInfestation := true, landlordHasNotice := true, evidentOnVisualInspection := true} == true)

-- default (P01): nothing true
#guard (showingOrRentingProhibited {} == false)

-- knows without separate notice flag (P01): (a) turns on knowledge
#guard (showingOrRentingProhibited {unitVacant := true, currentInfestation := true, landlordKnowsInfestation := true} == true)

-- occupied, known and evident (P01): not vacant
#guard (showingOrRentingProhibited {unitVacant := false, currentInfestation := true, landlordKnowsInfestation := true, landlordHasNotice := true, evidentOnVisualInspection := true} == false)

-- no inspect duty by default (P02): no notice: no duty
#guard (landlordMustInspect {} == false)

-- no inspect duty, hidden infestation (P02): no notice and not evident: no duty
#guard (landlordMustInspect {unitVacant := true, currentInfestation := true} == false)

-- no inspect duty, occupied hidden infestation (P02): no notice and not evident
#guard (landlordMustInspect {unitVacant := false, currentInfestation := true} == false)

-- no inspect duty, vacant clean unit (P02): no notice
#guard (landlordMustInspect {unitVacant := true} == false)

end CaliforniaLaw.CIV.S1954_602
