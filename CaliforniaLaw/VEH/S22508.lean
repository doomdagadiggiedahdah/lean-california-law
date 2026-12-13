/-!
# Vehicle Code § 22508

Status: **passed**

## The law

Stats. 2024, Ch. 858, Sec. 1 (SB 532, 2023-24 session). In force from 2025-01-01.

**P01** (a) A local authority shall not establish parking payment zones or fix the rate of fees for those zones except by ordinance.

**P02** The rate of fees may be variable, based upon criteria identified by the local authority in the ordinance.

**P03** An ordinance establishing a parking payment zone shall describe the area that would be included within the zone.

**P04** (b) A local authority may, by ordinance, cause streets and highways to be marked with white lines designating parking spaces and require vehicles to park within the parking spaces.

**P05** (c) An ordinance adopted by a local authority pursuant to this section with respect to a state highway shall not
become effective until the proposed ordinance has been submitted to and approved in writing by the Department of Transportation.

**P06** The proposed ordinance shall be submitted to the department only by action of the local legislative body and the proposed ordinance shall be submitted in complete draft form.

**P07** (d) An ordinance adopted pursuant to this section establishing a parking payment zone or fixing rates of fees for that zone shall be subject to local referendum processes in the same manner as if the ordinance dealt with a matter of purely local concern.

**P08** (e) Except as described in Section 22508.2, a local authority may accept but shall not require payment of parking meter fees by a mobile device.
-/

/-!
## Choices made where the text is open

- Does "ordinance_effective" mean valid in general or only the effectiveness bar in (c)? I combined all the requirements (ordinance, area, criteria, Caltrans) into one result, as the header says.
- Does the Caltrans approval need to come after submission by the legislative body? The model only checks that all three facts are true, not their order.
- "Fix the rate of fees" for a flat rate: no criteria are needed; only variable rates need the criteria in the ordinance.
- Section 22508.2 is not in the provided text; the exception is taken as one yes/no.
- Whether an ordinance not submitted by the legislative body or not in complete draft form (P06) is ineffective when Caltrans nonetheless approved it in writing; the section only says P05 approval delays effectiveness. Included per the header's stated requirements, but the statute itself does not say P06 defects make it ineffective.
-/

/-!
## Points a checker marked as unclear or missing

- P02 treats variable rates without criteria in the ordinance as making the ordinance not effective. 'May be variable, based upon criteria identified ... in the ordinance' fairly supports this as a condition.
- P06 (submission by the legislative body, in complete draft form) is treated as a condition of effectiveness, alongside P05's written approval. This is a fair reading.
- P04 (white-line parking-space ordinances) and P07 (referendum) are not modeled.
- the content of the Section 22508.2 exception is reduced to one flag.
-/

namespace CaliforniaLaw.VEH.S22508

/-- Facts about a local authority's parking payment zone ordinance (VEH 22508). -/
structure Case where
  /-- The zone was established, or its fee rate fixed, by ordinance rather than by some other act (P01). -/
  byOrdinance : Bool := false
  /-- The ordinance establishes a new parking payment zone (P03). False if it only fixes or changes rates for an existing zone. -/
  establishesZone : Bool := false
  /-- The ordinance describes the area included within the zone (P03). Only matters when establishesZone is true. -/
  describesArea : Bool := false
  /-- The fee rates fixed by the ordinance are variable rather than a single flat rate (P02). -/
  ratesVariable : Bool := false
  /-- The ordinance itself identifies the criteria on which variable rates are based (P02). Only matters when ratesVariable is true. -/
  variableCriteriaInOrdinance : Bool := false
  /-- The ordinance concerns a state highway (P05). -/
  concernsStateHighway : Bool := false
  /-- The Department of Transportation approved the proposed ordinance in writing (P05). -/
  caltransApprovedInWriting : Bool := false
  /-- The proposed ordinance was submitted to the department by action of the local legislative body (P06). -/
  submittedByLegislativeBody : Bool := false
  /-- The proposed ordinance was submitted in complete draft form (P06). -/
  submittedInCompleteDraft : Bool := false
  /-- Section 22508.2 provides an exception allowing mobile device payment to be required (P08). -/
  exceptionUnder22508_2 : Bool := false
  deriving DecidableEq, Repr

/-- 1 if the parking payment zone ordinance is validly made and effective under this section, else 0. Requires: made by ordinance (P01); if it establishes a zone, it describes the area (P03); if rates are variable, the ordinance identifies the criteria (P02); if on a state highway, written Caltrans approval after submission by the legislative body in complete draft form (P05, P06).
Does NOT cover referendum outcomes (P07) or other law. -/
-- (a) "A local authority shall not establish parking payment zones or fix the rate of fees for those zones except by ordinance."
-- "The rate of fees may be variable, based upon criteria identified by the local authority in the ordinance."
-- "An ordinance establishing a parking payment zone shall describe the area that would be included within the zone."
-- (c) "shall not become effective until the proposed ordinance has been submitted to and approved in writing by the
--   Department of Transportation. The proposed ordinance shall be submitted to the department only by action of the
--   local legislative body and ... in complete draft form."
def ordinance_effective (c : Case) : Nat :=
  if c.byOrdinance
      && (!c.establishesZone || c.describesArea)
      && (!c.ratesVariable || c.variableCriteriaInOrdinance)
      && (!c.concernsStateHighway
          || (c.caltransApprovedInWriting && c.submittedByLegislativeBody && c.submittedInCompleteDraft))
  then 1 else 0

/-- 1 if the local authority may require payment of parking meter fees by mobile device, else 0 (P08). It may always accept such payment. -/
-- (e) "Except as described in Section 22508.2, a local authority may accept but shall not require payment of
--   parking meter fees by a mobile device."
def may_require_mobile_payment (c : Case) : Nat :=
  if c.exceptionUnder22508_2 then 1 else 0

-- Tests
#guard ordinance_effective ({ byOrdinance := true } : Case) = 1
#guard ordinance_effective ({} : Case) = 0
#guard ordinance_effective ({ byOrdinance := true, establishesZone := true } : Case) = 0
#guard ordinance_effective ({ byOrdinance := true, establishesZone := true, describesArea := true } : Case) = 1
#guard ordinance_effective ({ byOrdinance := true, ratesVariable := true } : Case) = 0
#guard ordinance_effective ({ byOrdinance := true, ratesVariable := true, variableCriteriaInOrdinance := true } : Case) = 1
#guard ordinance_effective ({ byOrdinance := true, concernsStateHighway := true } : Case) = 0
#guard ordinance_effective ({ byOrdinance := true, concernsStateHighway := true, caltransApprovedInWriting := true, submittedByLegislativeBody := true } : Case) = 0
#guard ordinance_effective ({ byOrdinance := true, concernsStateHighway := true, caltransApprovedInWriting := true, submittedByLegislativeBody := true, submittedInCompleteDraft := true } : Case) = 1
#guard ordinance_effective ({ byOrdinance := true, concernsStateHighway := true, submittedByLegislativeBody := true, submittedInCompleteDraft := true } : Case) = 0
#guard may_require_mobile_payment ({} : Case) = 0
#guard may_require_mobile_payment ({ exceptionUnder22508_2 := true } : Case) = 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nothing by ordinance (P01): zone or rates must be set by ordinance
#guard (ordinance_effective {} == 0)

-- by ordinance, flat rate, not state highway (P01): only the ordinance requirement applies
#guard (ordinance_effective {byOrdinance := true} == 1)

-- not by ordinance though everything else done (P01 P02 P03 P05 P06): P01 forbids establishing a zone except by ordinance
#guard (ordinance_effective {byOrdinance := false, establishesZone := true, describesArea := true, ratesVariable := true, variableCriteriaInOrdinance := true, concernsStateHighway := true, caltransApprovedInWriting := true, submittedByLegislativeBody := true, submittedInCompleteDraft := true} == 0)

-- establishes zone without describing area (P01 P03): ordinance establishing a zone shall describe the area
#guard (ordinance_effective {byOrdinance := true, establishesZone := true, describesArea := false} == 0)

-- establishes zone and describes area (P01 P03): area described
#guard (ordinance_effective {byOrdinance := true, establishesZone := true, describesArea := true} == 1)

-- rates only, no area description needed (P01 P03): P03 applies only to ordinances establishing a zone
#guard (ordinance_effective {byOrdinance := true, establishesZone := false, describesArea := false} == 1)

-- variable rates without criteria in ordinance (P01 P02): variable rates must be based on criteria identified in the ordinance
#guard (ordinance_effective {byOrdinance := true, ratesVariable := true, variableCriteriaInOrdinance := false} == 0)

-- variable rates with criteria in ordinance (P01 P02): criteria identified in ordinance
#guard (ordinance_effective {byOrdinance := true, ratesVariable := true, variableCriteriaInOrdinance := true} == 1)

-- state highway, no approval (P05): not effective until Caltrans approves in writing
#guard (ordinance_effective {byOrdinance := true, concernsStateHighway := true} == 0)

-- state highway, all approval steps (P05 P06): approved in writing after proper submission
#guard (ordinance_effective {byOrdinance := true, concernsStateHighway := true, caltransApprovedInWriting := true, submittedByLegislativeBody := true, submittedInCompleteDraft := true} == 1)

-- state highway, submitted properly but not approved (P05 P06): written approval required
#guard (ordinance_effective {byOrdinance := true, concernsStateHighway := true, caltransApprovedInWriting := false, submittedByLegislativeBody := true, submittedInCompleteDraft := true} == 0)

-- not state highway, no approval needed (P05): P05 applies only to state highways
#guard (ordinance_effective {byOrdinance := true, establishesZone := true, describesArea := true, concernsStateHighway := false, caltransApprovedInWriting := false} == 1)

-- state highway approved but zone area not described (P03 P05 P06): approval does not cure missing area description
#guard (ordinance_effective {byOrdinance := true, establishesZone := true, describesArea := false, concernsStateHighway := true, caltransApprovedInWriting := true, submittedByLegislativeBody := true, submittedInCompleteDraft := true} == 0)

-- everything satisfied (P01 P02 P03 P05 P06): all requirements met
#guard (ordinance_effective {byOrdinance := true, establishesZone := true, describesArea := true, ratesVariable := true, variableCriteriaInOrdinance := true, concernsStateHighway := true, caltransApprovedInWriting := true, submittedByLegislativeBody := true, submittedInCompleteDraft := true} == 1)

-- may not require mobile payment (P08): shall not require payment by mobile device
#guard (may_require_mobile_payment {} == 0)

-- may not require mobile payment even with valid ordinance (P08): no exception under 22508.2
#guard (may_require_mobile_payment {byOrdinance := true, establishesZone := true, describesArea := true} == 0)

-- 22508.2 exception allows requiring (P08): except as described in Section 22508.2
#guard (may_require_mobile_payment {exceptionUnder22508_2 := true} == 1)

end CaliforniaLaw.VEH.S22508
