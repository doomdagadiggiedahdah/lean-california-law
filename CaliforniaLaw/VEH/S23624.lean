/-!
# Vehicle Code § 23624

Status: **passed**

## The law

Stats. 1998, Ch. 118, Sec. 84 (SB 1186, 1997-98 session). In force from 1999-07-01.

**P01** Only one challenge shall be permitted to the constitutionality of a separate conviction of a violation of Section 14601, 14601.2, 23152, or 23153, which was entered in a separate proceeding.

**P02** When a proceeding to declare a separate judgment of conviction constitutionally invalid has been held, a determination by the court that the separate conviction is constitutional precludes any subsequent attack on constitutional grounds in a subsequent prosecution in which the same separate conviction is charged.

**P03** In
addition, any determination that a separate conviction is unconstitutional precludes any allegation or use of that separate conviction in any judicial or administrative proceeding, and the department shall strike that separate conviction from its records.

**P04** Pursuant to Section 1803, the court shall report to the Department of Motor Vehicles any determination upholding a conviction on constitutional grounds and any determination that a conviction is unconstitutional.

**P05** This section shall not preclude a subsequent challenge to a conviction if, at a later time, a subsequent statute or appellate court decision having retroactive application affords any new basis to challenge the constitutionality of the conviction.
-/

/-!
## Choices made where the text is open

- P01 says only one challenge is permitted. I read this as: after any earlier challenge (upheld or held unconstitutional) a further challenge is barred unless P05 applies. P02 only expressly bars after an "upheld" result. Please confirm.
- P03 speaks of "a separate conviction" without repeating the P01 list of Vehicle Code sections. I applied it only to covered convictions (coveredConviction = true). Please confirm.
- Does the P05 new retroactive basis revive use of a conviction already struck under P03? I assumed not (header says it is irrelevant to usability).
- Challenge permitted after a prior determination that the conviction is unconstitutional: P01 allows only one challenge, but a renewed challenge to an already-invalidated conviction is moot; the expected Bool is unclear.
- Conviction not under 14601, 14601.2, 23152 or 23153 with a prior upheld determination: P01 is limited to those statutes but P02 speaks of "a separate judgment of conviction" generally.
- Conviction not under the listed statutes held unconstitutional: whether P03 applies to it.
-/

/-!
## Points a checker marked as unclear or missing

- P03 'any determination that a separate conviction is unconstitutional' is read by the code as limited to convictions covered by P01 (14601, 14601.2, 23152, 23153); the context supports that reading.
- after a finding of unconstitutionality, the code treats a further challenge as barred by P01's one-challenge limit unless P05 applies. That is consistent with P01, though in practice it hardly matters.
- P04 (reporting to DMV) and the DMV striking duty in P03 are not modeled as outputs. Neither changes the result of challengePermitted or convictionUsable.
-/

namespace CaliforniaLaw.VEH.S23624

/-- Outcome of an earlier constitutional challenge to a separate conviction. -/
inductive Prior where
  /-- No earlier challenge has been held (P01). -/
  | none
  /-- Court held the conviction constitutional (P02). -/
  | upheld
  /-- Court held the conviction unconstitutional (P03). -/
  | unconstitutional
  deriving DecidableEq, Repr

/-- Facts about a constitutional attack on a separate conviction. -/
structure Case where
  /-- The separate conviction is of Veh. Code 14601, 14601.2, 23152 or 23153, entered in a separate proceeding (P01). -/
  coveredConviction : Bool := true
  /-- Result of the earlier challenge, if any (P01-P03). -/
  prior : Prior := .none
  /-- A later statute or appellate decision with retroactive application gives a new basis to challenge (P05). -/
  newRetroactiveBasis : Bool := false
  deriving DecidableEq, Repr

/-- True if a constitutional challenge to the conviction (or its use in a later prosecution) is
permitted by this section. False if barred. Does not cover the merits or non-constitutional attacks. -/
-- P01: "Only one challenge shall be permitted to the constitutionality of a separate conviction ..."
-- P02: "a determination by the court that the separate conviction is constitutional precludes any
--       subsequent attack on constitutional grounds in a subsequent prosecution ..."
-- P05: "This section shall not preclude a subsequent challenge to a conviction if, at a later time,
--       a subsequent statute or appellate court decision having retroactive application affords any
--       new basis to challenge the constitutionality of the conviction."
-- Reading: once any challenge has been held (upheld or unconstitutional), a further one is barred
-- unless there is a new retroactive basis. A conviction not covered by P01 is not restricted here.
def challengePermitted (c : Case) : Bool :=
  if c.coveredConviction then
    match c.prior with
    | Prior.none => true
    | Prior.upheld => c.newRetroactiveBasis
    | Prior.unconstitutional => c.newRetroactiveBasis
  else true

/-- True if the conviction may be alleged or used in judicial or administrative proceedings:
false once held unconstitutional (P03, DMV must strike it), unless a retroactive new basis is
irrelevant to this; otherwise true. -/
-- P03: "any determination that a separate conviction is unconstitutional precludes any allegation
--       or use of that separate conviction in any judicial or administrative proceeding, and the
--       department shall strike that separate conviction from its records."
-- Reading: the new-basis flag does not matter here; only covered convictions are affected.
def convictionUsable (c : Case) : Bool :=
  match c.prior with
  | Prior.unconstitutional => !c.coveredConviction
  | _ => true

#guard challengePermitted {} = true
#guard challengePermitted { prior := Prior.upheld } = false
#guard challengePermitted { prior := Prior.upheld, newRetroactiveBasis := true } = true
#guard challengePermitted { prior := Prior.unconstitutional } = false
#guard challengePermitted { prior := Prior.unconstitutional, newRetroactiveBasis := true } = true
#guard challengePermitted { coveredConviction := false, prior := Prior.upheld } = true
#guard challengePermitted { newRetroactiveBasis := true } = true
#guard convictionUsable {} = true
#guard convictionUsable { prior := Prior.upheld } = true
#guard convictionUsable { prior := Prior.unconstitutional } = false
#guard convictionUsable { prior := Prior.unconstitutional, newRetroactiveBasis := true } = false
#guard convictionUsable { coveredConviction := false, prior := Prior.unconstitutional } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- first challenge (P01): one challenge permitted
#guard (challengePermitted {coveredConviction := true, prior := Prior.none} == true)

-- first challenge with new basis (P01 P05): no prior challenge
#guard (challengePermitted {coveredConviction := true, prior := Prior.none, newRetroactiveBasis := true} == true)

-- second challenge after upheld (P01 P02): determination of constitutionality precludes later attack
#guard (challengePermitted {coveredConviction := true, prior := Prior.upheld, newRetroactiveBasis := false} == false)

-- after upheld, retroactive new basis (P02 P05): retroactive new basis allows subsequent challenge
#guard (challengePermitted {coveredConviction := true, prior := Prior.upheld, newRetroactiveBasis := true} == true)

-- uncovered statute, no prior (P01): nothing bars a first challenge
#guard (challengePermitted {coveredConviction := false, prior := Prior.none} == true)

-- usable, no prior (P03): no determination of unconstitutionality
#guard (convictionUsable {prior := Prior.none} == true)

-- usable after upheld (P02 P03): upheld conviction may be used
#guard (convictionUsable {prior := Prior.upheld} == true)

-- unusable after unconstitutional (P03): precludes any allegation or use
#guard (convictionUsable {prior := Prior.unconstitutional} == false)

-- unusable after unconstitutional, new basis (P03 P05): P05 only allows challenges; still precluded
#guard (convictionUsable {prior := Prior.unconstitutional, newRetroactiveBasis := true} == false)

-- usable after upheld with new basis (P02 P05): not determined unconstitutional
#guard (convictionUsable {prior := Prior.upheld, newRetroactiveBasis := true} == true)

-- upheld then barred, but still usable (P02 P03): combination: challenge barred, conviction usable
#guard (challengePermitted {prior := Prior.upheld} == false && convictionUsable {prior := Prior.upheld} == true)

-- default case (P01): covered conviction, no prior challenge
#guard (challengePermitted {} == true && convictionUsable {} == true)

end CaliforniaLaw.VEH.S23624
