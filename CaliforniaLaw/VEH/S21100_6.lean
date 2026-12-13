/-!
# Vehicle Code § 21100.6

Status: **passed**

## The law

Stats. 2023, Ch. 202, Sec. 1 (AB 592, 2023-24 session). In force from 2024-01-01.

**P01** (a) The Counties of Alameda, Contra Costa, and Solano may create a three-year pilot program to regulate the transport of solid waste by commercial nonfranchise solid waste haulers on public roads in unincorporated areas of the county and may adopt an ordinance, as described in subdivision (b),
as part of the pilot program.

**P02** (b) An ordinance adopted pursuant to this section may include, but is not limited to, provisions requiring commercial nonfranchise solid waste haulers to do any or all of the following:

**P03** (1) Obtain a permit to transport solid waste on public roads in unincorporated areas.

**P04** (2) Display evidence of the permit described in paragraph (1) when transporting solid waste.

**P05** (3) Notwithstanding Section 9400.8, pay a fee to cover the county’s reasonable regulatory cost of enforcing the ordinance.

**P06** (c) This section does not grant a county any new authority over solid waste hauling operations pursuant to a franchise agreement and does not affect, limit, or abrogate in any manner any franchise granted to a solid waste enterprise for the handling of solid waste.

**P07** (d) For purposes of this section, the following definitions apply:”

**P08** (1) “Commercial nonfranchise solid waste hauler” means an entity that charges a fee to haul and dispose of solid waste that is not part of any exclusive or
nonexclusive franchise contract or agreement.

**P09** (2) “Solid waste” has the same meaning as defined in Section 40191 of the Public Resources Code.

**P10** (e) This section shall remain in effect only until January 1, 2028, and as of that date is repealed.
-/

/-!
## Choices made where the text is open

- P01: "three-year pilot program" is read as running from pilotStartDate up to but not including its third anniversary. Is the last day instead the anniversary?
- P01: the pilot start is not limited by the section, but the section operates only from 2024-01-01, so asOfDate before that is refused.
- P01: "on public roads in unincorporated areas" is taken as a condition on the hauling, using the header flag unincorporatedPublicRoad.
- P08: a hauler under any franchise contract (exclusive or not) is excluded. If a county may regulate the non-franchise part of a mixed hauler's work, a person must decide; the header has only one flag.
- P10: after repeal on 2028-01-01, can an ordinance already adopted keep operating? Not modelled; asOfDate on or after 2028-01-01 gives false.
- The exact three-year anniversary of the pilot start (e.g. start 2024-03-01, date 2027-03-01): P01 does not say whether the last day is included.
- A pilot start date before 2024-01-01, when the section took effect.
-/

/-!
## Points a checker marked as unclear or missing

- the 'three-year pilot program' is modelled as [pilotStartDate, third anniversary), cut off by the repeal on 2028-01-01 and starting no earlier than the 2024-01-01 operative date. This is a fair reading of P01 and P10.
- P05 limits the fee to the county's reasonable regulatory cost of enforcement, but no fee amount or cost is modelled, so an excessive fee cannot be checked.
- P06 (no effect on franchises) is reflected only by requiring !underFranchise. Other effects on franchise rights are not modelled.
-/

namespace CaliforniaLaw.VEH.S21100_6

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 2024
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day 1-31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- The county asking. -/
inductive County where
  /-- Alameda County (P01). -/
  | alameda
  /-- Contra Costa County (P01). -/
  | contraCosta
  /-- Solano County (P01). -/
  | solano
  /-- Any other county. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about a county's attempt to regulate a solid waste hauler. -/
structure Case where
  /-- The county adopting the ordinance (P01). -/
  county : County := County.other
  /-- Date the pilot program ordinance would apply/operate; the section is repealed on 2028-01-01 (P10). -/
  asOfDate : Date := {}
  /-- Date the pilot program started; it lasts three years (P01). -/
  pilotStartDate : Date := {}
  /-- True if the road is a public road in an unincorporated area of the county (P01, P03). -/
  unincorporatedPublicRoad : Bool := true
  /-- True if the hauler charges a fee to haul and dispose of solid waste (P08). -/
  chargesFee : Bool := true
  /-- True if the hauling is part of an exclusive or nonexclusive franchise contract or agreement (P08, P06). -/
  underFranchise : Bool := false
  /-- True if the material is "solid waste" as defined in Public Resources Code 40191 (P09). -/
  isSolidWaste : Bool := true
  deriving DecidableEq, Repr

/-- True if the county may regulate this hauling (permit, display of permit, regulatory-cost fee) under the pilot program: county is Alameda, Contra Costa or Solano, hauler is a commercial nonfranchise hauler of solid waste on unincorporated public roads, within the three-year pilot and before 2028-01-01 (P01-P10). Does NOT cover the content of any ordinance beyond P02-P05 or franchised haulers. -/
-- "The Counties of Alameda, Contra Costa, and Solano may create a three-year pilot program to regulate the transport
--   of solid waste by commercial nonfranchise solid waste haulers on public roads in unincorporated areas" (P01)
-- "'Commercial nonfranchise solid waste hauler' means an entity that charges a fee to haul and dispose of solid waste
--   that is not part of any exclusive or nonexclusive franchise contract or agreement." (P08)
-- "This section does not grant a county any new authority over solid waste hauling operations pursuant to a franchise agreement" (P06)
-- "This section shall remain in effect only until January 1, 2028, and as of that date is repealed." (P10)
-- Reading: the pilot covers asOfDate from its start date up to but not including the third anniversary;
-- the section itself operates from 2024-01-01 and until 2028-01-01 (exclusive).
def mayRegulate (c : Case) : Bool :=
  let k (d : Date) : Nat := d.year * 10000 + d.month * 100 + d.day
  let now := k c.asOfDate
  let start := k c.pilotStartDate
  let stop := (c.pilotStartDate.year + 3) * 10000 + c.pilotStartDate.month * 100 + c.pilotStartDate.day
  let countyOk :=
    match c.county with
    | County.other => false
    | _ => true
  countyOk && c.unincorporatedPublicRoad && c.chargesFee && !c.underFranchise && c.isSolidWaste &&
  decide (20240101 ≤ now) && decide (now < 20280101) &&
  decide (start ≤ now) && decide (now < stop)

-- Tests
#guard mayRegulate { county := County.alameda } = true
#guard mayRegulate { county := County.contraCosta } = true
#guard mayRegulate { county := County.solano } = true
#guard mayRegulate {} = false
#guard mayRegulate { county := County.alameda, underFranchise := true } = false
#guard mayRegulate { county := County.alameda, chargesFee := false } = false
#guard mayRegulate { county := County.alameda, isSolidWaste := false } = false
#guard mayRegulate { county := County.alameda, unincorporatedPublicRoad := false } = false
#guard mayRegulate { county := County.alameda, asOfDate := { year := 2027, month := 12, day := 31 }, pilotStartDate := { year := 2025 } } = true
#guard mayRegulate { county := County.alameda, asOfDate := { year := 2028, month := 1, day := 1 }, pilotStartDate := { year := 2025 } } = false
#guard mayRegulate { county := County.alameda, asOfDate := { year := 2027, month := 5, day := 31 }, pilotStartDate := { year := 2024, month := 6, day := 1 } } = true
#guard mayRegulate { county := County.alameda, asOfDate := { year := 2027, month := 6, day := 1 }, pilotStartDate := { year := 2024, month := 6, day := 1 } } = false
#guard mayRegulate { county := County.alameda, asOfDate := { year := 2024, month := 5, day := 31 }, pilotStartDate := { year := 2024, month := 6, day := 1 } } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- Alameda, in pilot (P01 P03 P08): listed county, inside pilot and before repeal
#guard (mayRegulate { county := County.alameda, pilotStartDate := { year := 2024, month := 3, day := 1 }, asOfDate := { year := 2025, month := 6, day := 1 } } == true)

-- Contra Costa, in pilot (P01): listed county
#guard (mayRegulate { county := County.contraCosta, pilotStartDate := { year := 2024, month := 3, day := 1 }, asOfDate := { year := 2025, month := 6, day := 1 } } == true)

-- Solano, in pilot (P01): listed county
#guard (mayRegulate { county := County.solano, pilotStartDate := { year := 2024, month := 3, day := 1 }, asOfDate := { year := 2025, month := 6, day := 1 } } == true)

-- other county (P01): only the three counties
#guard (mayRegulate { county := County.other, pilotStartDate := { year := 2024, month := 3, day := 1 }, asOfDate := { year := 2025, month := 6, day := 1 } } == false)

-- one day before three years end (P01): within three years
#guard (mayRegulate { county := County.alameda, pilotStartDate := { year := 2024, month := 3, day := 1 }, asOfDate := { year := 2027, month := 2, day := 28 } } == true)

-- day after three-year anniversary (P01): past the three-year pilot
#guard (mayRegulate { county := County.alameda, pilotStartDate := { year := 2024, month := 3, day := 1 }, asOfDate := { year := 2027, month := 3, day := 2 } } == false)

-- before pilot starts (P01): pilot not yet running
#guard (mayRegulate { county := County.alameda, pilotStartDate := { year := 2024, month := 3, day := 1 }, asOfDate := { year := 2024, month := 2, day := 1 } } == false)

-- 2027-12-31 within pilot (P10): last day before repeal
#guard (mayRegulate { county := County.solano, pilotStartDate := { year := 2025, month := 6, day := 1 }, asOfDate := { year := 2027, month := 12, day := 31 } } == true)

-- 2028-01-01 repeal (P10): repealed January 1, 2028, though pilot not over
#guard (mayRegulate { county := County.solano, pilotStartDate := { year := 2025, month := 6, day := 1 }, asOfDate := { year := 2028, month := 1, day := 1 } } == false)

-- franchise hauler (P06 P08): not a nonfranchise hauler
#guard (mayRegulate { county := County.alameda, pilotStartDate := { year := 2024, month := 3, day := 1 }, asOfDate := { year := 2025, month := 6, day := 1 }, underFranchise := true } == false)

-- no fee charged (P08): hauler must charge a fee
#guard (mayRegulate { county := County.alameda, pilotStartDate := { year := 2024, month := 3, day := 1 }, asOfDate := { year := 2025, month := 6, day := 1 }, chargesFee := false } == false)

-- not solid waste (P09): only solid waste
#guard (mayRegulate { county := County.alameda, pilotStartDate := { year := 2024, month := 3, day := 1 }, asOfDate := { year := 2025, month := 6, day := 1 }, isSolidWaste := false } == false)

-- incorporated road (P01 P03): only public roads in unincorporated areas
#guard (mayRegulate { county := County.alameda, pilotStartDate := { year := 2024, month := 3, day := 1 }, asOfDate := { year := 2025, month := 6, day := 1 }, unincorporatedPublicRoad := false } == false)

end CaliforniaLaw.VEH.S21100_6
