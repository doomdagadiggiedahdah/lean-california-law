/-!
# Civil Code § 1954.604

Status: **passed**

## The law

Stats. 2016, Ch. 599, Sec. 3 (AB 551, 2015-16 session). In force from 2017-01-01.

**P01** Entry to inspect a tenant’s dwelling unit shall comply with Section 1954.

**P02** Entry to inspect any unit selected by the pest control operator and to conduct followup inspections of surrounding units until bed bugs are eliminated is a necessary service for the purpose of Section 1954.

**P03** Tenants shall cooperate with the inspection to facilitate the detection and treatment of bed bugs, including providing requested information that is necessary to facilitate the detection and treatment of
bed bugs to the pest control operator.
-/

/-!
## Choices made where the text is open

- P02: "until bed bugs are eliminated" could attach only to the followup inspections or to both kinds of entry. I read it as attaching to followups only. A selected unit counts whether or not bed bugs are eliminated.
- P02: the text says "surrounding units" without saying surrounding what. The header says surrounding an infested unit. I used the header.
- P03: the cooperation rule is modelled as a single yes/no on inspectionForBedBugs. What counts as cooperation, and which information is "necessary", is left to a court.
- P01 requires compliance with Section 1954, which is outside this section. The header has no facts for notice, so it is not modelled.
- A unit selected by the operator, or a followup, when isInspectionOfTenantUnit is false: unclear whether the inspection flag is also required.
-/

/-!
## Points a checker marked as unclear or missing

- P01's requirement that the entry comply with Section 1954 is not modeled, so no function says whether a given entry is permitted. isInspectionOfTenantUnit is unused.
- P03 limits the duty to give information to requested information that is necessary. The model cannot tell whether a particular piece of information must be provided.
-/

namespace CaliforniaLaw.CIV.S1954_604

/-- Facts for CIV 1954.604. -/
structure Case where
  /-- True if the entry is to inspect a tenant's dwelling unit. P01 -/
  isInspectionOfTenantUnit : Bool := false
  /-- True if the unit was selected by the pest control operator for bed bug inspection. May be true together with isInspectionOfTenantUnit. P02 -/
  unitSelectedByOperator : Bool := false
  /-- True if the entry is a followup inspection of a unit surrounding an infested unit. P02 -/
  isFollowupOfSurroundingUnit : Bool := false
  /-- True if bed bugs have not yet been eliminated. P02 -/
  bedBugsNotYetEliminated : Bool := false
  /-- True if the question is about a tenant's response to an inspection (for cooperation). P03 -/
  inspectionForBedBugs : Bool := false
  deriving DecidableEq, Repr

/-- Whether the entry is a "necessary service" for the purpose of Section 1954 (P02): entry to inspect a unit selected by the pest control operator, or followup inspections of surrounding units until bed bugs are eliminated. Does NOT cover notice requirements of Section 1954 itself. -/
/- "Entry to inspect any unit selected by the pest control operator and to conduct followup
   inspections of surrounding units until bed bugs are eliminated is a necessary service for
   the purpose of Section 1954."  The "until eliminated" limit is read as attaching to the
   followup inspections only. -/
def entryIsNecessaryService (c : Case) : Bool :=
  c.unitSelectedByOperator || (c.isFollowupOfSurroundingUnit && c.bedBugsNotYetEliminated)

/-- Whether the tenant must cooperate with the inspection, including giving requested necessary information (P03). -/
/- "Tenants shall cooperate with the inspection to facilitate the detection and treatment of
   bed bugs, including providing requested information that is necessary ..." -/
def tenantMustCooperate (c : Case) : Bool :=
  c.inspectionForBedBugs

#guard entryIsNecessaryService { unitSelectedByOperator := true } == true
#guard entryIsNecessaryService { unitSelectedByOperator := true, bedBugsNotYetEliminated := false } == true
#guard entryIsNecessaryService { isFollowupOfSurroundingUnit := true, bedBugsNotYetEliminated := true } == true
#guard entryIsNecessaryService { isFollowupOfSurroundingUnit := true, bedBugsNotYetEliminated := false } == false
#guard entryIsNecessaryService { bedBugsNotYetEliminated := true } == false
#guard entryIsNecessaryService { isInspectionOfTenantUnit := true } == false
#guard tenantMustCooperate { inspectionForBedBugs := true } == true
#guard tenantMustCooperate { inspectionForBedBugs := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- inspect unit selected by operator (P02): selected unit
#guard (entryIsNecessaryService {isInspectionOfTenantUnit := true, unitSelectedByOperator := true} == true)

-- followup surrounding unit, bugs remain (P02): followup until eliminated
#guard (entryIsNecessaryService {isInspectionOfTenantUnit := true, isFollowupOfSurroundingUnit := true, bedBugsNotYetEliminated := true} == true)

-- followup surrounding unit, bugs eliminated (P02): followup only until eliminated
#guard (entryIsNecessaryService {isInspectionOfTenantUnit := true, isFollowupOfSurroundingUnit := true, bedBugsNotYetEliminated := false} == false)

-- plain inspection, not selected (P01 P02): neither selected nor followup
#guard (entryIsNecessaryService {isInspectionOfTenantUnit := true} == false)

-- selected unit, bugs eliminated (P02): time limit attaches to followups only
#guard (entryIsNecessaryService {isInspectionOfTenantUnit := true, unitSelectedByOperator := true, bedBugsNotYetEliminated := false} == true)

-- selected and followup, bugs remain (P02): both grounds
#guard (entryIsNecessaryService {isInspectionOfTenantUnit := true, unitSelectedByOperator := true, isFollowupOfSurroundingUnit := true, bedBugsNotYetEliminated := true} == true)

-- selected and followup, bugs eliminated (P02): selected ground suffices
#guard (entryIsNecessaryService {isInspectionOfTenantUnit := true, unitSelectedByOperator := true, isFollowupOfSurroundingUnit := true, bedBugsNotYetEliminated := false} == true)

-- all false (P02): nothing
#guard (entryIsNecessaryService {} == false)

-- bugs remain but not followup or selected (P02): not a followup of surrounding unit
#guard (entryIsNecessaryService {isInspectionOfTenantUnit := true, bedBugsNotYetEliminated := true} == false)

-- tenant cooperation in bed bug inspection (P03): tenants shall cooperate
#guard (tenantMustCooperate {inspectionForBedBugs := true} == true)

-- no bed bug inspection (P03): not about inspection
#guard (tenantMustCooperate {inspectionForBedBugs := false} == false)

-- cooperation with selected unit inspection (P02 P03): tenants shall cooperate
#guard (tenantMustCooperate {isInspectionOfTenantUnit := true, unitSelectedByOperator := true, inspectionForBedBugs := true} == true)

end CaliforniaLaw.CIV.S1954_604
