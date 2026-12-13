/-!
# Code of Civil Procedure § 412.30

Status: **passed**

## The law

Stats. 1969, Ch. 1610. In force from between 1969-01-01 and 1971-01-01 (exact day not in files).

**P01** In an action against a corporation or an unincorporated association (including a partnership), the copy of the summons that is served shall contain a notice stating in substance: “To the person served:

**P02** You are hereby served in the within action (or special proceeding) on behalf of (here state the name of the corporation or the unincorporated association) as a person upon whom a copy of the summons and of the complaint may be delivered to effect service on said party under the provisions of (here state appropriate provisions of Chapter 4 (commencing with Section 413.10) of the Code of Civil Procedure).”
If service is also made on such person as an individual, the notice shall also indicate that service is being made on such person as an individual as well as on behalf of the corporation or the unincorporated association.

**P03** If such notice does not appear on the copy of the summons served, no default may be taken against such corporation or unincorporated association or against such person individually, as the case may be.
-/

/-!
## Choices made where the text is open

- P03 "against such person individually, as the case may be": read as barring default against the individual only when also served as an individual and the notice (with the individual indication) is missing. If the person was not served individually, the function returns true because this section does not bar it; other law may.
- P03 "If such notice does not appear": for the individual, read as also failing when the individual-capacity indication is missing (as the header says). Whether a notice naming the wrong provisions counts as "in substance" is left to a court (the header gives one boolean).
- If the defendant is not an entity, both functions return true (section does not apply).
- Exact in-force date of the 1969 text is not in the files.
- If the person is also served individually and the notice appears but omits the individual-capacity indication, whether default may still be taken against the entity.
- Whether default may be taken against the person individually when the person was not served as an individual (the section does not address it).
- The result when the action is not against a corporation or unincorporated association.
-/

/-!
## Points a checker marked as unclear or missing

- P03 'such notice' could refer only to the entity notice. In that reading, a missing individual indication would not bar an individual default. The code treats the individual indication as part of the required notice, which is reasonable given P02's 'shall also indicate'.
- 'Stating in substance' (substantial compliance with the wording) is collapsed into one boolean.
-/

namespace CaliforniaLaw.CCP.S412_30

/-- Facts about a summons served in an action against a corporation or unincorporated association (including a partnership), and a person served on its behalf. -/
structure Case where
  /-- The action is against a corporation or unincorporated association (P01). -/
  defendantIsEntity : Bool := true
  /-- The served copy of the summons contains the notice "To the person served: You are hereby served ... on behalf of ..." naming the entity and the Chapter 4 provisions (P01, P02). -/
  noticeAppears : Bool := false
  /-- Service is also made on the person as an individual (P02). -/
  alsoServedAsIndividual : Bool := false
  /-- The notice also indicates service on the person as an individual as well as on behalf of the entity (P02). -/
  noticeIndicatesIndividual : Bool := false
  deriving DecidableEq, Repr

/-- Whether a default may be taken against the corporation or association (P03): false when the required notice does not appear. Does NOT cover other requirements for default. -/
-- "If such notice does not appear on the copy of the summons served, no default may be taken against such corporation or unincorporated association"
-- If the defendant is not an entity this section does not apply, so it does not bar default.
def defaultAllowedAgainstEntity (c : Case) : Bool :=
  !c.defendantIsEntity || c.noticeAppears

/-- Whether a default may be taken against the person individually (P03): only relevant when also served as an individual; false if the required notice (including the individual-capacity indication) is missing. Does NOT cover other requirements for default. -/
-- "If service is also made on such person as an individual, the notice shall also indicate that service is being made on such person as an individual ..." and "no default may be taken ... against such person individually, as the case may be."
-- Reading: if not served individually (or not an entity action) this section does not bar default; otherwise both notices are needed.
def defaultAllowedAgainstPersonIndividually (c : Case) : Bool :=
  if c.defendantIsEntity && c.alsoServedAsIndividual
  then c.noticeAppears && c.noticeIndicatesIndividual
  else true

#guard defaultAllowedAgainstEntity { noticeAppears := true } = true
#guard defaultAllowedAgainstEntity { noticeAppears := false } = false
#guard defaultAllowedAgainstEntity { defendantIsEntity := false, noticeAppears := false } = true
#guard defaultAllowedAgainstEntity { noticeAppears := true, alsoServedAsIndividual := true, noticeIndicatesIndividual := false } = true
#guard defaultAllowedAgainstPersonIndividually { noticeAppears := true, alsoServedAsIndividual := true, noticeIndicatesIndividual := true } = true
#guard defaultAllowedAgainstPersonIndividually { noticeAppears := true, alsoServedAsIndividual := true, noticeIndicatesIndividual := false } = false
#guard defaultAllowedAgainstPersonIndividually { noticeAppears := false, alsoServedAsIndividual := true, noticeIndicatesIndividual := true } = false
#guard defaultAllowedAgainstPersonIndividually { noticeAppears := false, alsoServedAsIndividual := false } = true
#guard defaultAllowedAgainstPersonIndividually { defendantIsEntity := false, alsoServedAsIndividual := true } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- notice appears (P01 P02 P03): notice present
#guard (defaultAllowedAgainstEntity {noticeAppears := true} == true)

-- notice missing (P03): no default against entity
#guard (defaultAllowedAgainstEntity {noticeAppears := false} == false)

-- notice missing, also served individually (P03): no notice
#guard (defaultAllowedAgainstEntity {noticeAppears := false, alsoServedAsIndividual := true, noticeIndicatesIndividual := true} == false)

-- full notice both capacities, entity (P02 P03): complete notice
#guard (defaultAllowedAgainstEntity {noticeAppears := true, alsoServedAsIndividual := true, noticeIndicatesIndividual := true} == true)

-- individual full notice (P02 P03): complete notice
#guard (defaultAllowedAgainstPersonIndividually {noticeAppears := true, alsoServedAsIndividual := true, noticeIndicatesIndividual := true} == true)

-- individual indication missing (P02 P03): required individual indication absent
#guard (defaultAllowedAgainstPersonIndividually {noticeAppears := true, alsoServedAsIndividual := true, noticeIndicatesIndividual := false} == false)

-- individual no notice (P03): no notice
#guard (defaultAllowedAgainstPersonIndividually {noticeAppears := false, alsoServedAsIndividual := true, noticeIndicatesIndividual := true} == false)

-- individual nothing (P03): no notice
#guard (defaultAllowedAgainstPersonIndividually {noticeAppears := false, alsoServedAsIndividual := true, noticeIndicatesIndividual := false} == false)

-- entity notice, not served individually (P03): notice present
#guard (defaultAllowedAgainstEntity {noticeAppears := true, alsoServedAsIndividual := false} == true)

-- entity notice, no individual service, indication irrelevant (P02 P03): indication only required if served individually
#guard (defaultAllowedAgainstEntity {noticeAppears := true, alsoServedAsIndividual := false, noticeIndicatesIndividual := false} == true)

-- entity no notice default fields (P03): notice false by default
#guard (defaultAllowedAgainstEntity {} == false)

-- entity notice and indication without individual service (P03): notice present
#guard (defaultAllowedAgainstEntity {noticeAppears := true, noticeIndicatesIndividual := true} == true)

end CaliforniaLaw.CCP.S412_30
