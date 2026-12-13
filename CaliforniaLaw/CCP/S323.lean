/-!
# Code of Civil Procedure § 323

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** For the purpose of constituting an adverse possession by any person claiming a title founded upon a written instrument, or a judgment or decree, land is deemed to have been possessed and occupied in the following cases:
1.

**P02** Where it has been usually cultivated or improved;
2.

**P03** Where it has been protected by a substantial inclosure;
3.

**P04** Where, although not inclosed, it has been used for the supply of fuel, or of fencing timber for the purposes of husbandry, or for pasturage, or for the ordinary use of
the occupant;
4.

**P05** Where a known farm or single lot has been partly improved, the portion of such farm or lot that may have been left not cleared, or not inclosed according to the usual course and custom of the adjoining country, shall be deemed to have been occupied for the same length of time as the part improved and cultivated.
-/

/-!
## Choices made where the text is open

- Are the four cases alternatives (any one is enough)? The text lists them without "or"/"and"; I read them as alternatives.
- "Usually cultivated or improved", "substantial inclosure" and "usual course and custom of the adjoining country" are left to a court; the case supplies them as yes/no facts.
- If the uncleared portion also has its own use, which years count? I used the improved part's years as the header says.
- Whether the improved part's years must also satisfy P02 is not stated.
- In P05, "not cleared, or not inclosed" is read as either one making it the uncleared portion.
- Land that is both the uncleared portion of a partly improved farm (P05) and itself used under P02-P04 with a different number of years: the section does not say which length counts.
-/

/-!
## Points a checker marked as unclear or missing

- 'although not inclosed' in P04 is not required by the code; it reads as concessive, and inclosed land would fall under P03 in any case.
- When both the land's own use (P02-P04) and P05 apply, yearsDeemedOccupied takes the longer period. The section doesn't address combining them; max is a fair reading.
- P04's 'although not inclosed' is folded into a single flag; land that is inclosed but not substantially, and used for pasturage, depends on how the caller sets that flag.
-/

namespace CaliforniaLaw.CCP.S323

/-- Facts about a parcel for adverse possession by a claimant with title founded on a written instrument, judgment or decree (CCP 323). -/
structure Case where
  /-- The claimant's title is founded on a written instrument, judgment or decree (P01). -/
  titleFoundedOnInstrument : Bool := true
  /-- The land has been usually cultivated or improved (P02). -/
  cultivatedOrImproved : Bool := false
  /-- The land has been protected by a substantial inclosure (P03). -/
  substantialInclosure : Bool := false
  /-- Although not inclosed, used for fuel supply, fencing timber for husbandry, pasturage, or the occupant's ordinary use (P04). -/
  usedForFuelFencingPasturageOrOrdinaryUse : Bool := false
  /-- The land is part of a known farm or single lot that has been partly improved (P05). -/
  partOfPartlyImprovedFarmOrLot : Bool := false
  /-- This land is the portion of that farm or lot left not cleared, or not inclosed according to the usual course and custom of the adjoining country (P05). -/
  isUnclearedOrUninclosedPortion : Bool := false
  /-- Years the improved and cultivated part has been occupied (P05). -/
  yearsImprovedPartOccupied : Nat := 0
  /-- Years this land itself has been cultivated, inclosed or used under P02-P04. -/
  yearsOwnUse : Nat := 0
  deriving DecidableEq, Repr

/-- True iff the land is deemed possessed and occupied for adverse possession under this section (any of P02-P05). Does not cover the length of time required or other elements of adverse possession. -/
-- P01: "For the purpose of constituting an adverse possession by any person claiming a title founded upon a written instrument, or a judgment or decree, land is deemed to have been possessed and occupied in the following cases:"
-- P02: "Where it has been usually cultivated or improved;" P03: "Where it has been protected by a substantial inclosure;"
-- P04: "Where, although not inclosed, it has been used for the supply of fuel, or of fencing timber ..., or for pasturage, or for the ordinary use of the occupant;"
-- P05: "Where a known farm or single lot has been partly improved, the portion ... left not cleared, or not inclosed ... shall be deemed to have been occupied for the same length of time as the part improved and cultivated."
-- The cases are separate alternatives (any one suffices); all need the claimant's title.
def deemedOccupied (c : Case) : Bool :=
  c.titleFoundedOnInstrument &&
    (c.cultivatedOrImproved || c.substantialInclosure || c.usedForFuelFencingPasturageOrOrdinaryUse
      || (c.partOfPartlyImprovedFarmOrLot && c.isUnclearedOrUninclosedPortion))

/-- Number of years the land is deemed occupied under this section, in years: for the uncleared portion of a partly improved farm, the years the improved part was occupied (P05); otherwise its own years of use if deemed occupied; 0 if not deemed occupied. -/
-- Each case stands alone: the land's own use (P02-P04) gives its own years; P05 gives the improved part's years.
-- When both apply, the longer of the two is taken; P05 never cuts back a longer own period.
def yearsDeemedOccupied (c : Case) : Nat :=
  if c.titleFoundedOnInstrument then
    max
      (if c.cultivatedOrImproved || c.substantialInclosure || c.usedForFuelFencingPasturageOrOrdinaryUse
        then c.yearsOwnUse else 0)
      (if c.partOfPartlyImprovedFarmOrLot && c.isUnclearedOrUninclosedPortion
        then c.yearsImprovedPartOccupied else 0)
  else 0

#guard deemedOccupied {} == false
#guard deemedOccupied { cultivatedOrImproved := true } == true
#guard deemedOccupied { substantialInclosure := true } == true
#guard deemedOccupied { usedForFuelFencingPasturageOrOrdinaryUse := true } == true
#guard deemedOccupied { partOfPartlyImprovedFarmOrLot := true, isUnclearedOrUninclosedPortion := true } == true
#guard deemedOccupied { partOfPartlyImprovedFarmOrLot := true, isUnclearedOrUninclosedPortion := false } == false
#guard deemedOccupied { cultivatedOrImproved := true, titleFoundedOnInstrument := false } == false
#guard yearsDeemedOccupied { cultivatedOrImproved := true, yearsOwnUse := 7 } == 7
#guard yearsDeemedOccupied { partOfPartlyImprovedFarmOrLot := true, isUnclearedOrUninclosedPortion := true, yearsImprovedPartOccupied := 9 } == 9
#guard yearsDeemedOccupied { partOfPartlyImprovedFarmOrLot := true, isUnclearedOrUninclosedPortion := true, usedForFuelFencingPasturageOrOrdinaryUse := true, yearsImprovedPartOccupied := 9, yearsOwnUse := 12 } == 12
#guard yearsDeemedOccupied { partOfPartlyImprovedFarmOrLot := true, isUnclearedOrUninclosedPortion := true, substantialInclosure := true, yearsImprovedPartOccupied := 9, yearsOwnUse := 5 } == 9
#guard yearsDeemedOccupied { yearsOwnUse := 12 } == 0
#guard yearsDeemedOccupied { cultivatedOrImproved := true, yearsOwnUse := 7, titleFoundedOnInstrument := false } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- cultivated (P01 P02): case 1
#guard (deemedOccupied {cultivatedOrImproved := true} == true)

-- substantial inclosure (P01 P03): case 2
#guard (deemedOccupied {substantialInclosure := true} == true)

-- used for pasturage etc. (P01 P04): case 3
#guard (deemedOccupied {usedForFuelFencingPasturageOrOrdinaryUse := true} == true)

-- uncleared portion of partly improved farm (P01 P05): case 4
#guard (deemedOccupied {partOfPartlyImprovedFarmOrLot := true, isUnclearedOrUninclosedPortion := true} == true)

-- part of farm but not the uncleared portion (P05): no case applies
#guard (deemedOccupied {partOfPartlyImprovedFarmOrLot := true, isUnclearedOrUninclosedPortion := false} == false)

-- uncleared but not part of partly improved farm (P05): no case applies
#guard (deemedOccupied {partOfPartlyImprovedFarmOrLot := false, isUnclearedOrUninclosedPortion := true} == false)

-- nothing (P01): no case applies
#guard (deemedOccupied {} == false)

-- cultivated, title not on instrument (P01): section only for title founded on instrument, judgment or decree
#guard (deemedOccupied {titleFoundedOnInstrument := false, cultivatedOrImproved := true} == false)

-- farm portion, title not on instrument (P01 P05): title requirement
#guard (deemedOccupied {titleFoundedOnInstrument := false, partOfPartlyImprovedFarmOrLot := true, isUnclearedOrUninclosedPortion := true} == false)

-- years: cultivated 12 (P02): own years of use
#guard (yearsDeemedOccupied {cultivatedOrImproved := true, yearsOwnUse := 12} == 12)

-- years: inclosure 7, not farm portion (P03): P05 does not apply
#guard (yearsDeemedOccupied {substantialInclosure := true, yearsOwnUse := 7, yearsImprovedPartOccupied := 20} == 7)

-- years: uncleared portion (P05): same length of time as the improved part
#guard (yearsDeemedOccupied {partOfPartlyImprovedFarmOrLot := true, isUnclearedOrUninclosedPortion := true, yearsImprovedPartOccupied := 8} == 8)

-- years: uncleared portion, improved part 0 (P05): same length as improved part
#guard (yearsDeemedOccupied {partOfPartlyImprovedFarmOrLot := true, isUnclearedOrUninclosedPortion := true, yearsImprovedPartOccupied := 0} == 0)

-- years: not deemed occupied (P01): no case applies
#guard (yearsDeemedOccupied {yearsOwnUse := 10} == 0)

-- years: title not on instrument (P01): not deemed occupied
#guard (yearsDeemedOccupied {titleFoundedOnInstrument := false, cultivatedOrImproved := true, yearsOwnUse := 10} == 0)

-- years: farm but not uncleared portion (P05): not deemed occupied
#guard (yearsDeemedOccupied {partOfPartlyImprovedFarmOrLot := true, yearsImprovedPartOccupied := 9, yearsOwnUse := 3} == 0)

-- audit 1 case 0 (whole section): The listed cases are separate alternatives. Clause 3 independently deems this land occupied for its own 12 years of use, and clause 4 only extends occupation to match the improved part. Nothing in clause 4 cuts land that qualifies under clause 3 back to the improved part's 9 years, so at least 12 years counts.
#guard (decide (12 ≤ yearsDeemedOccupied { partOfPartlyImprovedFarmOrLot := true, isUnclearedOrUninclosedPortion := true, usedForFuelFencingPasturageOrOrdinaryUse := true, yearsImprovedPartOccupied := 9, yearsOwnUse := 12 }))

end CaliforniaLaw.CCP.S323
