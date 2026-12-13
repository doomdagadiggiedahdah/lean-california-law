/-!
# Code of Civil Procedure § 322

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** When it appears that the occupant, or those under whom he claims, entered into the possession of the property under claim of title, exclusive of other right, founding such claim upon a written instrument, as being a conveyance of the property in question, or upon the decree or judgment of a competent Court, and that there has been a continued occupation and possession of the property included in such instrument, decree, or judgment, or of some part of the property, under such claim, for five years, the property so included is deemed to have been held adversely, except that when it consists of a tract divided into lots, the possession of one lot is not deemed a possession of any other lot of
the same tract.
-/

/-!
## Choices made where the text is open

- "For five years" could mean at least five years or more than five years. I read it as at least five, so exactly five counts.
- P01 requires a "continued occupation and possession of the property ... or of some part of the property". For an undivided property I return 1 whether the whole or only part was occupied, as the header says. A person should confirm that occupying only part deems the whole included property adverse.
- For an undivided property the text does not say whether the "some part" language limits the deeming to the occupied part. I did not limit it.
- For a divided tract I count only lots that are both included and occupied, following the header. Whether the five years must be met lot by lot is not clear. I used one years field for the whole claim.
- "Competent Court" and "claim of title, exclusive of other right" are legal judgments. They are taken from the header's yes/no fields.
-/

/-!
## Points a checker marked as unclear or missing

- for a tract divided into lots, the code counts only lots that are both included and actually occupied. It does not give the whole tract constructive possession, which matches the lot exception.
- possession is counted in whole years (Nat), so periods like 4 years 11 months cannot be entered exactly. Continuity, and the requirement that possession be 'exclusive of other right', are folded into the input fields.
- competence of the court is folded into foundedOnCourtJudgment. A decree from an incompetent court has to be entered as false.
-/

namespace CaliforniaLaw.CCP.S322

/-- One lot of a tract divided into lots. Source: CCP 322 (P01). -/
structure Lot where
  /-- The lot is included in the instrument, decree or judgment. -/
  included : Bool := true
  /-- The occupant actually occupied and possessed this particular lot under the claim. -/
  occupied : Bool := false
  deriving DecidableEq, Repr

/-- Facts about an occupant's claim to property. Source: CCP 322. -/
structure Case where
  /-- Occupant (or those under whom they claim) entered under claim of title, exclusive of other right. P01 -/
  claimOfTitle : Bool := false
  /-- The claim is founded on a written instrument purporting to convey the property. P01 -/
  foundedOnWrittenConveyance : Bool := false
  /-- The claim is founded on a decree or judgment of a competent court. P01 -/
  foundedOnCourtJudgment : Bool := false
  /-- Years of continued occupation and possession under the claim (of the property or some part). P01 -/
  yearsContinuousPossession : Nat := 0
  /-- The property is a tract divided into lots. P01 -/
  dividedIntoLots : Bool := false
  /-- The lots, used only when dividedIntoLots is true. P01 -/
  lots : List Lot := []
  deriving DecidableEq, Repr

/-- Helper: the conditions for the deeming rule are met (claim of title founded on a written
conveyance or on a court decree or judgment, with five years of continued possession). -/
def claimMet (c : Case) : Bool :=
  c.claimOfTitle && (c.foundedOnWrittenConveyance || c.foundedOnCourtJudgment)
    && decide (5 ≤ c.yearsContinuousPossession)

/-- Number of parcels deemed held adversely: if not divided into lots, 1 if the conditions are met (the whole property included) else 0; if divided into lots, the number of included lots actually occupied when the conditions are met (possession of one lot is not possession of another), else 0. Does NOT cover other requirements of adverse possession (e.g. taxes, other sections). -/
/- P01: "When it appears that the occupant, or those under whom he claims, entered into the
   possession of the property under claim of title, exclusive of other right, founding such claim
   upon a written instrument, as being a conveyance of the property in question, or upon the
   decree or judgment of a competent Court, and that there has been a continued occupation and
   possession of the property included in such instrument, decree, or judgment, or of some part of
   the property, under such claim, for five years, the property so included is deemed to have been
   held adversely, except that when it consists of a tract divided into lots, the possession of one
   lot is not deemed a possession of any other lot of the same tract."
   The "or" joins the two kinds of founding document; the claim and the five years are both needed. -/
def parcelsDeemedAdverse (c : Case) : Nat :=
  if claimMet c then
    if c.dividedIntoLots then (c.lots.filter (fun l => l.included && l.occupied)).length
    else 1
  else 0

#guard parcelsDeemedAdverse ({ claimOfTitle := true, foundedOnWrittenConveyance := true, yearsContinuousPossession := 5 } : Case) = 1
#guard parcelsDeemedAdverse ({ claimOfTitle := true, foundedOnWrittenConveyance := true, yearsContinuousPossession := 4 } : Case) = 0
#guard parcelsDeemedAdverse ({ claimOfTitle := true, foundedOnWrittenConveyance := true, yearsContinuousPossession := 6 } : Case) = 1
#guard parcelsDeemedAdverse ({ claimOfTitle := true, foundedOnCourtJudgment := true, yearsContinuousPossession := 5 } : Case) = 1
#guard parcelsDeemedAdverse ({ claimOfTitle := true, yearsContinuousPossession := 5 } : Case) = 0
#guard parcelsDeemedAdverse ({ foundedOnWrittenConveyance := true, yearsContinuousPossession := 5 } : Case) = 0
#guard parcelsDeemedAdverse ({ claimOfTitle := true, foundedOnWrittenConveyance := true, yearsContinuousPossession := 5, dividedIntoLots := true, lots := [{ occupied := true }, { occupied := true }, { occupied := false }] } : Case) = 2
#guard parcelsDeemedAdverse ({ claimOfTitle := true, foundedOnWrittenConveyance := true, yearsContinuousPossession := 5, dividedIntoLots := true, lots := [{ occupied := true, included := false }, { occupied := true }] } : Case) = 1
#guard parcelsDeemedAdverse ({ claimOfTitle := true, foundedOnWrittenConveyance := true, yearsContinuousPossession := 4, dividedIntoLots := true, lots := [{ occupied := true }] } : Case) = 0
#guard parcelsDeemedAdverse ({ claimOfTitle := true, foundedOnWrittenConveyance := true, yearsContinuousPossession := 5, dividedIntoLots := true, lots := [] } : Case) = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- written conveyance, exactly five years (P01): five years continued possession under written claim
#guard (parcelsDeemedAdverse {claimOfTitle := true, foundedOnWrittenConveyance := true, yearsContinuousPossession := 5} == 1)

-- written conveyance, four years (P01): under five years
#guard (parcelsDeemedAdverse {claimOfTitle := true, foundedOnWrittenConveyance := true, yearsContinuousPossession := 4} == 0)

-- written conveyance, six years (P01): over five years
#guard (parcelsDeemedAdverse {claimOfTitle := true, foundedOnWrittenConveyance := true, yearsContinuousPossession := 6} == 1)

-- court judgment, five years (P01): decree or judgment of competent court suffices
#guard (parcelsDeemedAdverse {claimOfTitle := true, foundedOnCourtJudgment := true, yearsContinuousPossession := 5} == 1)

-- no written instrument or judgment (P01): claim must be founded on instrument or judgment
#guard (parcelsDeemedAdverse {claimOfTitle := true, yearsContinuousPossession := 10} == 0)

-- no claim of title (P01): must enter under claim of title
#guard (parcelsDeemedAdverse {claimOfTitle := false, foundedOnWrittenConveyance := true, yearsContinuousPossession := 10} == 0)

-- lots, two of three occupied (P01): possession of one lot is not possession of another
#guard (parcelsDeemedAdverse {claimOfTitle := true, foundedOnWrittenConveyance := true, yearsContinuousPossession := 5, dividedIntoLots := true, lots := [({included := true, occupied := true} : Lot), ({included := true, occupied := false} : Lot), ({included := true, occupied := true} : Lot)]} == 2)

-- lots, only one occupied (P01): only the occupied lot
#guard (parcelsDeemedAdverse {claimOfTitle := true, foundedOnWrittenConveyance := true, yearsContinuousPossession := 7, dividedIntoLots := true, lots := [({included := true, occupied := true} : Lot), ({included := true, occupied := false} : Lot), ({included := true, occupied := false} : Lot)]} == 1)

-- occupied lot not included (P01): only property included in the instrument is deemed held
#guard (parcelsDeemedAdverse {claimOfTitle := true, foundedOnWrittenConveyance := true, yearsContinuousPossession := 5, dividedIntoLots := true, lots := [({included := false, occupied := true} : Lot), ({included := true, occupied := true} : Lot)]} == 1)

-- lots, four years (P01): under five years
#guard (parcelsDeemedAdverse {claimOfTitle := true, foundedOnWrittenConveyance := true, yearsContinuousPossession := 4, dividedIntoLots := true, lots := [({included := true, occupied := true} : Lot), ({included := true, occupied := true} : Lot)]} == 0)

-- lots, none occupied (P01): no lot actually possessed
#guard (parcelsDeemedAdverse {claimOfTitle := true, foundedOnWrittenConveyance := true, yearsContinuousPossession := 5, dividedIntoLots := true, lots := [({included := true, occupied := false} : Lot), ({included := true, occupied := false} : Lot)]} == 0)

-- lots, judgment, all occupied (P01): each occupied included lot counts
#guard (parcelsDeemedAdverse {claimOfTitle := true, foundedOnCourtJudgment := true, yearsContinuousPossession := 6, dividedIntoLots := true, lots := [({included := true, occupied := true} : Lot), ({included := true, occupied := true} : Lot), ({included := true, occupied := true} : Lot)]} == 3)

end CaliforniaLaw.CCP.S322
