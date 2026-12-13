/-!
# Vehicle Code § 23620

Status: **passed**

## The law

Stats. 2007, Ch. 747, Sec. 38 (AB 678, 2007-08 session). In force from 2008-01-01.

**P01** (a) For the purposes of this division, Section 13352, and Chapter 12 (commencing with Section 23100) of Division 11, a separate offense that resulted in a conviction of a violation of subdivision (f) of Section 655 of the Harbors and Navigation Code or of Section 191.5 of, or subdivision (a) of Section 192.5 of, the Penal Code is a separate offense of a violation of Section 23153.

**P02** (b) For the purposes of this division and Chapter 12 (commencing with Section 23100) of
Division 11, and Section 13352, a separate offense that resulted in a conviction of a violation of subdivision (b), (c), (d), or (e) of Section 655 of the Harbors and Navigation Code is a separate violation of Section 23152.
-/

/-!
## Points a checker marked as unclear or missing

- the counts are not limited to the stated purposes (this division, Section 13352, Chapter 12 of Division 11). There is no fact for the purpose the count is used for, and outside those purposes the reclassification does not apply.
-/

namespace CaliforniaLaw.VEH.S23620

/-- The statute a past conviction was under (P01, P02). -/
inductive ConvictionStatute where
  /-- Harbors and Navigation Code section 655(f) (P01). -/
  | hnc655f
  /-- Penal Code section 191.5 (P01). -/
  | pc191_5
  /-- Penal Code section 192.5(a) (P01). -/
  | pc192_5a
  /-- Harbors and Navigation Code section 655(b) (P02). -/
  | hnc655b
  /-- Harbors and Navigation Code section 655(c) (P02). -/
  | hnc655c
  /-- Harbors and Navigation Code section 655(d) (P02). -/
  | hnc655d
  /-- Harbors and Navigation Code section 655(e) (P02). -/
  | hnc655e
  /-- Any other statute, including Vehicle Code 23152 or 23153 themselves. -/
  | other
  deriving DecidableEq, Repr

/-- One past offense. -/
structure Offense where
  /-- Statute of the conviction (P01, P02). -/
  statute : ConvictionStatute := ConvictionStatute.other
  /-- True if this was a separate offense that resulted in a conviction (P01, P02). -/
  resultedInConviction : Bool := false
  deriving DecidableEq, Repr

/-- The facts: a person's past offenses. -/
structure Case where
  /-- All past offenses of the person (P01, P02). -/
  offenses : List Offense := []
  deriving DecidableEq, Repr

/-- Is the statute one of those treated as a 23153 violation by P01. -/
def is23153Statute (s : ConvictionStatute) : Bool :=
  match s with
  | ConvictionStatute.hnc655f => true
  | ConvictionStatute.pc191_5 => true
  | ConvictionStatute.pc192_5a => true
  | _ => false

/-- Is the statute one of those treated as a 23152 violation by P02. -/
def is23152Statute (s : ConvictionStatute) : Bool :=
  match s with
  | ConvictionStatute.hnc655b => true
  | ConvictionStatute.hnc655c => true
  | ConvictionStatute.hnc655d => true
  | ConvictionStatute.hnc655e => true
  | _ => false

/-- Number of the person's past offenses that, under this section, count as a separate violation of Vehicle Code section 23153 (P01). Does NOT cover offenses that are themselves convictions under 23153 or 23152, or other consequences. -/
-- P01: "a separate offense that resulted in a conviction of a violation of subdivision (f) of Section 655
--       of the Harbors and Navigation Code or of Section 191.5 of, or subdivision (a) of Section 192.5 of,
--       the Penal Code is a separate offense of a violation of Section 23153."
def countsAs23153 (c : Case) : Nat :=
  (c.offenses.filter (fun o => o.resultedInConviction && is23153Statute o.statute)).length

/-- Number of the person's past offenses that, under this section, count as a separate violation of Vehicle Code section 23152 (P02). Does NOT cover offenses that are themselves convictions under 23152 or 23153, or other consequences. -/
-- P02: "a separate offense that resulted in a conviction of a violation of subdivision (b), (c), (d),
--       or (e) of Section 655 of the Harbors and Navigation Code is a separate violation of Section 23152."
def countsAs23152 (c : Case) : Nat :=
  (c.offenses.filter (fun o => o.resultedInConviction && is23152Statute o.statute)).length

#guard countsAs23153 {} = 0
#guard countsAs23152 {} = 0
#guard countsAs23153 { offenses := [{ statute := ConvictionStatute.hnc655f, resultedInConviction := true }] } = 1
#guard countsAs23153 { offenses := [{ statute := ConvictionStatute.pc191_5, resultedInConviction := true }, { statute := ConvictionStatute.pc192_5a, resultedInConviction := true }] } = 2
#guard countsAs23153 { offenses := [{ statute := ConvictionStatute.hnc655f, resultedInConviction := false }] } = 0
#guard countsAs23153 { offenses := [{ statute := ConvictionStatute.hnc655b, resultedInConviction := true }] } = 0
#guard countsAs23152 { offenses := [{ statute := ConvictionStatute.hnc655b, resultedInConviction := true }] } = 1
#guard countsAs23152 { offenses := [{ statute := ConvictionStatute.hnc655c, resultedInConviction := true }, { statute := ConvictionStatute.hnc655d, resultedInConviction := true }, { statute := ConvictionStatute.hnc655e, resultedInConviction := true }] } = 3
#guard countsAs23152 { offenses := [{ statute := ConvictionStatute.hnc655e, resultedInConviction := false }] } = 0
#guard countsAs23152 { offenses := [{ statute := ConvictionStatute.hnc655f, resultedInConviction := true }, { statute := ConvictionStatute.other, resultedInConviction := true }] } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no offenses (P01 P02): nothing to count
#guard (countsAs23153 {offenses := []} == 0 && countsAs23152 {offenses := []} == 0)

-- HNC 655(f) conviction (P01): 655(f) counts as 23153
#guard (countsAs23153 {offenses := [{statute := ConvictionStatute.hnc655f, resultedInConviction := true}]} == 1)

-- HNC 655(f) not as 23152 (P01 P02): 655(f) is in P01 only
#guard (countsAs23152 {offenses := [{statute := ConvictionStatute.hnc655f, resultedInConviction := true}]} == 0)

-- PC 191.5 conviction (P01): 191.5 counts as 23153
#guard (countsAs23153 {offenses := [{statute := ConvictionStatute.pc191_5, resultedInConviction := true}]} == 1)

-- PC 192.5(a) conviction (P01): 192.5(a) counts as 23153
#guard (countsAs23153 {offenses := [{statute := ConvictionStatute.pc192_5a, resultedInConviction := true}]} == 1)

-- 655(f) without conviction (P01): must result in conviction
#guard (countsAs23153 {offenses := [{statute := ConvictionStatute.hnc655f, resultedInConviction := false}]} == 0)

-- HNC 655(b) conviction (P02): 655(b) counts as 23152 only
#guard (countsAs23152 {offenses := [{statute := ConvictionStatute.hnc655b, resultedInConviction := true}]} == 1 && countsAs23153 {offenses := [{statute := ConvictionStatute.hnc655b, resultedInConviction := true}]} == 0)

-- HNC 655(c) conviction (P02): 655(c) counts as 23152
#guard (countsAs23152 {offenses := [{statute := ConvictionStatute.hnc655c, resultedInConviction := true}]} == 1)

-- HNC 655(d) conviction (P02): 655(d) counts as 23152
#guard (countsAs23152 {offenses := [{statute := ConvictionStatute.hnc655d, resultedInConviction := true}]} == 1)

-- HNC 655(e) conviction (P02): 655(e) counts as 23152
#guard (countsAs23152 {offenses := [{statute := ConvictionStatute.hnc655e, resultedInConviction := true}]} == 1)

-- 655(e) without conviction (P02): must result in conviction
#guard (countsAs23152 {offenses := [{statute := ConvictionStatute.hnc655e, resultedInConviction := false}]} == 0)

-- other statute (P01 P02): not listed
#guard (countsAs23153 {offenses := [{statute := ConvictionStatute.other, resultedInConviction := true}]} == 0 && countsAs23152 {offenses := [{statute := ConvictionStatute.other, resultedInConviction := true}]} == 0)

-- mixed list 23153 (P01 P02): 655(f) and 191.5 convicted count; 192.5(a) not convicted; 655(b) and other not P01
#guard (countsAs23153 {offenses := [{statute := ConvictionStatute.hnc655f, resultedInConviction := true}, {statute := ConvictionStatute.pc191_5, resultedInConviction := true}, {statute := ConvictionStatute.pc192_5a, resultedInConviction := false}, {statute := ConvictionStatute.hnc655b, resultedInConviction := true}, {statute := ConvictionStatute.other, resultedInConviction := true}]} == 2)

-- mixed list 23152 (P01 P02): 655(b), (c), (e) convicted count; (d) not convicted; (f) is P01
#guard (countsAs23152 {offenses := [{statute := ConvictionStatute.hnc655b, resultedInConviction := true}, {statute := ConvictionStatute.hnc655c, resultedInConviction := true}, {statute := ConvictionStatute.hnc655d, resultedInConviction := false}, {statute := ConvictionStatute.hnc655f, resultedInConviction := true}, {statute := ConvictionStatute.hnc655e, resultedInConviction := true}]} == 3)

-- repeated same statute (P01): each separate offense counts
#guard (countsAs23153 {offenses := [{statute := ConvictionStatute.pc191_5, resultedInConviction := true}, {statute := ConvictionStatute.pc191_5, resultedInConviction := true}]} == 2)

-- default offense (P01 P02): other statute, no conviction
#guard (countsAs23153 {offenses := [{}]} == 0 && countsAs23152 {offenses := [{}]} == 0)

end CaliforniaLaw.VEH.S23620
