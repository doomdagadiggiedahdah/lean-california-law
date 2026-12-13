/-!
# Code of Civil Procedure § 393

Status: **passed**

## The law

Stats. 2003, Ch. 449, Sec. 7 (AB 1712, 2003-04 session). In force from 2004-01-01.

**P01** Subject to the power of the court to transfer actions and proceedings as provided in this title, the county in which the cause, or some part of the cause, arose, is the proper county for the trial of the following actions:

**P02** (a) For the recovery of a penalty or forfeiture imposed by statute, except, that when it is imposed for an offense committed on a lake, river, or other stream of water, situated in two or more counties, the action may be tried in any county bordering on the lake, river, or stream,
and opposite to the place where the offense was committed.

**P03** (b) Against a public officer or person especially appointed to execute the duties of a public officer, for an act done by the officer or person in virtue of the office, or against a person who, by the officer’s command or in the officer’s aid, does anything touching the duties of the officer.
-/

/-!
## Choices made where the text is open

- For a penalty or forfeiture for an offense on a multi-county lake or stream, the text says the action "may be tried in any county bordering" it and opposite the offense. I read this as an addition: the county where the cause arose also stays proper. It could be read as replacing it.
- The text says "bordering on the lake, river, or stream, and opposite to the place where the offense was committed". I treat this as one combined fact, as the header does.
- Penalty for an offense on a multi-county lake or river, tested in the county where the cause arose but which does not border the water opposite the offense: "except" could mean the water rule replaces the cause-arose rule, while "may" suggests it only adds counties.
-/

/-!
## Points a checker marked as unclear or missing

- the code treats the water exception in P02 as adding counties ('may be tried'), not replacing the county where the cause arose. That is a fair reading of permissive wording introduced by 'except'.
-/

namespace CaliforniaLaw.CCP.S393

/-- Kind of action. Source: P02, P03. -/
inductive ActionKind where
  /-- Action to recover a penalty or forfeiture imposed by statute (P02). -/
  | statutoryPenaltyOrForfeiture
  /-- Action against a public officer or specially appointed person for an act done by virtue of office, or against a person acting by the officer's command or in the officer's aid on matters touching the officer's duties (P03). -/
  | againstOfficerOrAider
  /-- Any other action (not covered by this section). -/
  | other
  deriving DecidableEq, Repr

/-- Facts for asking whether a particular county is a proper county for trial. -/
structure Case where
  /-- Kind of action. Source: P02, P03. -/
  kind : ActionKind := ActionKind.other
  /-- The cause of action, or some part of it, arose in the county being tested. Source: P01. -/
  causeAroseInCounty : Bool := false
  /-- The offense was committed on a lake, river or other stream situated in two or more counties. Source: P02. -/
  offenseOnMultiCountyWater : Bool := false
  /-- The county being tested borders that lake, river or stream and is opposite the place where the offense was committed. Source: P02. -/
  countyBordersWaterOppositeOffense : Bool := false
  deriving DecidableEq, Repr

/-- True if the county being tested is a proper county for trial under this section. False if the section does not make it proper (other law, or transfer power of the court, may still apply; this does not cover transfers). -/
-- "the county in which the cause, or some part of the cause, arose, is the proper county for the trial of the following actions: (a) For the recovery of a penalty or forfeiture imposed by statute, except, that when it is imposed for an offense committed on a lake, river, or other stream of water, situated in two or more counties, the action may be tried in any county bordering on the lake, river, or stream, and opposite to the place where the offense was committed. (b) Against a public officer ..."
-- Reading: the water exception ADDS a proper county; the county where the cause arose stays proper (see questions).
def countyIsProper (c : Case) : Bool :=
  match c.kind with
  | ActionKind.statutoryPenaltyOrForfeiture =>
      c.causeAroseInCounty
        || (c.offenseOnMultiCountyWater && c.countyBordersWaterOppositeOffense)
  | ActionKind.againstOfficerOrAider => c.causeAroseInCounty
  | ActionKind.other => false

#guard countyIsProper { kind := ActionKind.statutoryPenaltyOrForfeiture, causeAroseInCounty := true }
#guard !countyIsProper { kind := ActionKind.statutoryPenaltyOrForfeiture }
#guard countyIsProper { kind := ActionKind.statutoryPenaltyOrForfeiture, offenseOnMultiCountyWater := true, countyBordersWaterOppositeOffense := true }
#guard !countyIsProper { kind := ActionKind.statutoryPenaltyOrForfeiture, offenseOnMultiCountyWater := false, countyBordersWaterOppositeOffense := true }
#guard !countyIsProper { kind := ActionKind.statutoryPenaltyOrForfeiture, offenseOnMultiCountyWater := true, countyBordersWaterOppositeOffense := false }
#guard countyIsProper { kind := ActionKind.statutoryPenaltyOrForfeiture, causeAroseInCounty := true, offenseOnMultiCountyWater := true }
#guard countyIsProper { kind := ActionKind.againstOfficerOrAider, causeAroseInCounty := true }
#guard !countyIsProper { kind := ActionKind.againstOfficerOrAider }
#guard !countyIsProper { kind := ActionKind.againstOfficerOrAider, offenseOnMultiCountyWater := true, countyBordersWaterOppositeOffense := true }
#guard !countyIsProper { kind := ActionKind.other, causeAroseInCounty := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- penalty, cause arose here (P01 P02): county where cause arose
#guard (countyIsProper {kind := ActionKind.statutoryPenaltyOrForfeiture, causeAroseInCounty := true} == true)

-- penalty, cause arose elsewhere (P01 P02): not where cause arose
#guard (countyIsProper {kind := ActionKind.statutoryPenaltyOrForfeiture, causeAroseInCounty := false} == false)

-- penalty on multi-county river, opposite bordering county (P02): water exception
#guard (countyIsProper {kind := ActionKind.statutoryPenaltyOrForfeiture, causeAroseInCounty := false, offenseOnMultiCountyWater := true, countyBordersWaterOppositeOffense := true} == true)

-- penalty on river, cause arose and bordering (P01 P02): proper under either rule
#guard (countyIsProper {kind := ActionKind.statutoryPenaltyOrForfeiture, causeAroseInCounty := true, offenseOnMultiCountyWater := true, countyBordersWaterOppositeOffense := true} == true)

-- penalty on river, county not bordering opposite (P02): neither rule met
#guard (countyIsProper {kind := ActionKind.statutoryPenaltyOrForfeiture, causeAroseInCounty := false, offenseOnMultiCountyWater := true, countyBordersWaterOppositeOffense := false} == false)

-- penalty, bordering flag without multi-county water (P02): exception needs water in two or more counties
#guard (countyIsProper {kind := ActionKind.statutoryPenaltyOrForfeiture, causeAroseInCounty := false, offenseOnMultiCountyWater := false, countyBordersWaterOppositeOffense := true} == false)

-- officer, cause arose here (P01 P03): county where cause arose
#guard (countyIsProper {kind := ActionKind.againstOfficerOrAider, causeAroseInCounty := true} == true)

-- officer, cause arose elsewhere (P01 P03): not where cause arose
#guard (countyIsProper {kind := ActionKind.againstOfficerOrAider, causeAroseInCounty := false} == false)

-- officer, water exception not available (P02 P03): water exception only in (a)
#guard (countyIsProper {kind := ActionKind.againstOfficerOrAider, causeAroseInCounty := false, offenseOnMultiCountyWater := true, countyBordersWaterOppositeOffense := true} == false)

-- other action, cause arose (P01): not covered
#guard (countyIsProper {kind := ActionKind.other, causeAroseInCounty := true} == false)

-- other action, water facts (P01 P02): not covered
#guard (countyIsProper {kind := ActionKind.other, offenseOnMultiCountyWater := true, countyBordersWaterOppositeOffense := true} == false)

-- default (P01): other action
#guard (countyIsProper {} == false)

end CaliforniaLaw.CCP.S393
