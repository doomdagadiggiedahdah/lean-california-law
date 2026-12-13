/-!
# Vehicle Code § 21359

Status: **passed**

## The law

Stats. 1974, Ch. 545. In force from between 1974-01-01 and 1976-01-01 (exact day not in files).

**P01** Whenever the Department of Transportation or a local authority as authorized by this code determines and declares a speed limit different from the limit otherwise applicable under Sections 22349 and 22352, appropriate speed restriction signs shall be erected and maintained at the outside entrance of the highway or portion thereof upon which the special speed limit is applicable.

**P02** The special speed limit is not effective until appropriate signs have been erected.
-/

/-!
## Choices made where the text is open

- Does "appropriate signs" in P02 require the signs to be at the outside entrance (P01) and/or maintained? I read it as only "signs erected", per the header note; a court may read it more strictly.
- P01 makes erecting and maintaining signs a duty; the rule models only effectiveness, not breach of that duty.
- Declared limit with signs erected but not at the outside entrance: whether such signs are "appropriate signs" under P02 (making the limit effective) is not settled by the words.
-/

/-!
## Points a checker marked as unclear or missing

- P02's 'appropriate signs' could be read to include P01's placement at the outside entrance. The code treats placement and maintenance as duties, not conditions of effectiveness. This is a fair reading of 'until ... erected'.
- the P01 duty to erect and maintain signs is not modeled as an output.
-/

namespace CaliforniaLaw.VEH.S21359

/-- Facts about a special speed limit on a highway (VEH 21359). -/
structure Case where
  /-- The Department of Transportation or an authorized local authority has determined and declared a speed limit different from the one otherwise applicable under Sections 22349 and 22352 (P01). -/
  specialLimitDeclared : Bool := false
  /-- Appropriate speed restriction signs have been erected (P01, P02). -/
  signsErected : Bool := false
  /-- The signs are at the outside entrance of the highway or portion where the special limit applies (P01). -/
  signsAtOutsideEntrance : Bool := false
  /-- The signs are being maintained (P01). -/
  signsMaintained : Bool := false
  deriving DecidableEq, Repr

/-- True if the special speed limit is effective (P02: not effective until appropriate signs have been erected).
Does NOT give the speed value, nor penalties.
-- Treat a declared limit with signs erected as effective; later lapse of maintenance is not covered. -/
/- "The special speed limit is not effective until appropriate signs have been erected."
Plainest reading: effective iff a special limit was declared AND signs have been erected.
Location at the outside entrance and maintenance are not made conditions of effectiveness
(they are duties in P01); whether "appropriate" implies them is listed in the open points above. -/
def specialLimitEffective (c : Case) : Bool :=
  c.specialLimitDeclared && c.signsErected

#guard specialLimitEffective { specialLimitDeclared := true, signsErected := true } = true
#guard specialLimitEffective { specialLimitDeclared := true, signsErected := false } = false
#guard specialLimitEffective { specialLimitDeclared := false, signsErected := true } = false
#guard specialLimitEffective {} = false
#guard specialLimitEffective { specialLimitDeclared := true, signsErected := true, signsAtOutsideEntrance := true, signsMaintained := true } = true
#guard specialLimitEffective { specialLimitDeclared := true, signsErected := true, signsAtOutsideEntrance := false } = true
#guard specialLimitEffective { specialLimitDeclared := true, signsErected := true, signsMaintained := false } = true
#guard specialLimitEffective { specialLimitDeclared := true, signsAtOutsideEntrance := true, signsMaintained := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- declared, all sign facts (P01 P02): declared and appropriate signs erected
#guard (specialLimitEffective {specialLimitDeclared := true, signsErected := true, signsAtOutsideEntrance := true, signsMaintained := true} == true)

-- declared, signs erected at entrance, not maintained (P01 P02): P02 only requires erection; header excludes later maintenance lapse
#guard (specialLimitEffective {specialLimitDeclared := true, signsErected := true, signsAtOutsideEntrance := true, signsMaintained := false} == true)

-- declared, no signs (P02): not effective until signs erected
#guard (specialLimitEffective {specialLimitDeclared := true} == false)

-- declared, not erected but flags set (P02): signs not erected
#guard (specialLimitEffective {specialLimitDeclared := true, signsErected := false, signsAtOutsideEntrance := true, signsMaintained := true} == false)

-- declared, not erected, at entrance only (P02): signs not erected
#guard (specialLimitEffective {specialLimitDeclared := true, signsAtOutsideEntrance := true} == false)

-- declared, not erected, maintained only (P02): signs not erected
#guard (specialLimitEffective {specialLimitDeclared := true, signsMaintained := true} == false)

-- nothing (P01 P02): no special limit declared, no signs
#guard (specialLimitEffective {} == false)

-- not declared, signs all (P01): no special limit was determined and declared
#guard (specialLimitEffective {specialLimitDeclared := false, signsErected := true, signsAtOutsideEntrance := true, signsMaintained := true} == false)

-- not declared, signs erected at entrance (P01): no special limit declared
#guard (specialLimitEffective {signsErected := true, signsAtOutsideEntrance := true} == false)

-- not declared, signs erected only (P01): no special limit declared
#guard (specialLimitEffective {signsErected := true} == false)

-- declared, erected at entrance (decide) (P01 P02): declared and signs erected
#guard (decide (specialLimitEffective {specialLimitDeclared := true, signsErected := true, signsAtOutsideEntrance := true} = true))

-- erection flips result (P02): erection is the trigger for effectiveness
#guard (specialLimitEffective {specialLimitDeclared := true, signsErected := true, signsAtOutsideEntrance := true} != specialLimitEffective {specialLimitDeclared := true, signsAtOutsideEntrance := true})

end CaliforniaLaw.VEH.S21359
