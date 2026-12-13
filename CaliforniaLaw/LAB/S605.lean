/-!
# Labor Code § 605

Status: **passed**

## The law

Stats. 2003, Ch. 329, Sec. 4 (AB 276, 2003-04 session). In force from 2004-01-01.

**P01** Any railroad corporation that violates any of the provisions of this chapter is liable to the state in a penalty of not less than five hundred dollars ($500) nor more than five thousand dollars ($5,000) for each offense.

**P02** The penalty shall be recovered and suit therefor shall be brought in the name of the state in a court of competent jurisdiction in any county into or through which said railroad may pass.

**P03** The suit may be brought either by the Attorney General of the state or under his or her direction by the district attorney of any county in the state into or through which said railroad passes.
-/

/-!
## Choices made where the text is open

- What counts as a separate "offense" is left to the facts (a count given in the header).
- P03 "may be brought either by the AG or ... the district attorney": I read it as exclusive (no other plaintiff), and a DA must act under the AG's direction.
- P02 says the suit goes in a county "into or through which said railroad may pass"; P03 says the DA's own county. I required the county to be one the railroad passes, with no separate check that it is the DA's county (header has no such fact; possibly missing).
- Penalty range is stated in total cents by multiplying per offense; the actual amount chosen within it is a court decision.
-/

/-!
## Points a checker marked as unclear or missing

- P03 requires the district attorney to be 'of any county ... into or through which said railroad passes'. The code has only countyRailroadPasses for the county of suit. A DA from a county the railroad does not pass, acting under AG direction and suing in a county it does pass, gets true, but the words do not authorize that DA. The facts cannot express the DA's own county.
- 'Court of competent jurisdiction' is folded into inNameOfState and cannot be tested separately.
-/

namespace CaliforniaLaw.LAB.S605

/-- Who brings the suit (P03). -/
inductive Plaintiff where
  | attorneyGeneral
  /-- A district attorney acting under the Attorney General's direction. -/
  | districtAttorneyUnderDirection
  /-- A district attorney not acting under the Attorney General's direction. -/
  | districtAttorneyOther
  | other
  deriving DecidableEq, Repr

/-- Facts about one defendant and its violations of this chapter. -/
structure Case where
  /-- The defendant is a railroad corporation (P01). -/
  isRailroadCorporation : Bool := true
  /-- Number of separate offenses (violations of this chapter) (P01). -/
  offenses : Nat := 0
  /-- Who brings the suit (P03). -/
  plaintiff : Plaintiff := Plaintiff.attorneyGeneral
  /-- The suit is brought in the name of the state in a court of competent jurisdiction (P02). -/
  inNameOfState : Bool := true
  /-- The county of suit is one into or through which the railroad passes (P02, P03). -/
  countyRailroadPasses : Bool := true
  deriving DecidableEq, Repr

/-- Minimum total penalty in cents: 50000 per offense for a railroad corporation, else 0. -/
-- "liable to the state in a penalty of not less than five hundred dollars ($500) ... for each offense."
def minPenaltyCents (c : Case) : Nat :=
  if c.isRailroadCorporation then 50000 * c.offenses else 0

/-- Maximum total penalty in cents: 500000 per offense for a railroad corporation, else 0. -/
-- "nor more than five thousand dollars ($5,000) for each offense."
def maxPenaltyCents (c : Case) : Nat :=
  if c.isRailroadCorporation then 500000 * c.offenses else 0

/-- Whether the suit is properly brought under P02 and P03: in the state's name, by the Attorney General or a district attorney under the Attorney General's direction, in a county the railroad passes into or through. -/
-- P02: "The penalty shall be recovered and suit therefor shall be brought in the name of the state ... in any county into or through which said railroad may pass."
-- P03: "The suit may be brought either by the Attorney General of the state or under his or her direction by the district attorney of any county ... into or through which said railroad passes."
def suitProperlyBrought (c : Case) : Bool :=
  let plaintiffOk :=
    match c.plaintiff with
    | Plaintiff.attorneyGeneral => true
    | Plaintiff.districtAttorneyUnderDirection => true
    | Plaintiff.districtAttorneyOther => false
    | Plaintiff.other => false
  c.inNameOfState && plaintiffOk && c.countyRailroadPasses

#guard minPenaltyCents {} == 0
#guard minPenaltyCents { offenses := 1 } == 50000
#guard minPenaltyCents { offenses := 3 } == 150000
#guard maxPenaltyCents { offenses := 1 } == 500000
#guard maxPenaltyCents { offenses := 2 } == 1000000
#guard minPenaltyCents { offenses := 2, isRailroadCorporation := false } == 0
#guard maxPenaltyCents { offenses := 2, isRailroadCorporation := false } == 0
#guard suitProperlyBrought {} == true
#guard suitProperlyBrought { plaintiff := Plaintiff.districtAttorneyUnderDirection } == true
#guard suitProperlyBrought { plaintiff := Plaintiff.districtAttorneyOther } == false
#guard suitProperlyBrought { plaintiff := Plaintiff.other } == false
#guard suitProperlyBrought { inNameOfState := false } == false
#guard suitProperlyBrought { countyRailroadPasses := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- Min, zero offenses (P01): no offense, no penalty
#guard (minPenaltyCents {offenses := 0} == 0)

-- Max, zero offenses (P01): no offense
#guard (maxPenaltyCents {offenses := 0} == 0)

-- Min, one offense (P01): $500 = 50000 cents
#guard (minPenaltyCents {offenses := 1} == 50000)

-- Max, one offense (P01): $5,000 = 500000 cents
#guard (maxPenaltyCents {offenses := 1} == 500000)

-- Min, three offenses (P01): 3 x 50000
#guard (minPenaltyCents {offenses := 3} == 150000)

-- Max, three offenses (P01): 3 x 500000
#guard (maxPenaltyCents {offenses := 3} == 1500000)

-- Min, not railroad corporation (P01): applies only to railroad corporations
#guard (minPenaltyCents {isRailroadCorporation := false, offenses := 2} == 0)

-- Max, not railroad corporation (P01): applies only to railroad corporations
#guard (maxPenaltyCents {isRailroadCorporation := false, offenses := 2} == 0)

-- Suit by AG, proper (P02 P03): AG, state's name, county railroad passes
#guard (suitProperlyBrought {} == true)

-- Suit by DA under direction (P03): DA under AG direction allowed
#guard (suitProperlyBrought {plaintiff := Plaintiff.districtAttorneyUnderDirection} == true)

-- Suit by DA not under direction (P03): DA must act under AG direction
#guard (suitProperlyBrought {plaintiff := Plaintiff.districtAttorneyOther} == false)

-- Suit by other (P03): only AG or DA under direction
#guard (suitProperlyBrought {plaintiff := Plaintiff.other} == false)

-- Not in name of state (P02): must be in name of the state
#guard (suitProperlyBrought {inNameOfState := false} == false)

-- County railroad doesn't pass (P02): county must be one railroad passes into or through
#guard (suitProperlyBrought {countyRailroadPasses := false} == false)

-- DA under direction, wrong county (P02 P03): county requirement
#guard (suitProperlyBrought {plaintiff := Plaintiff.districtAttorneyUnderDirection, countyRailroadPasses := false} == false)

-- Min, ten offenses (P01): 10 x 50000
#guard (minPenaltyCents {offenses := 10} == 500000)

end CaliforniaLaw.LAB.S605
