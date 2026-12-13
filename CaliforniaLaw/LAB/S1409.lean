/-!
# Labor Code § 1409

Status: **passed**

## The law

Stats. 2022, Ch. 752, Sec. 4 (AB 1601, 2021-22 session). In force from 2023-01-01.

**P01** (a) This article shall apply to an employer’s relocation of a call center, as defined in this article.

**P02** (b) The definitions set forth in this subdivision shall apply to the construction and meaning of terms used in this article.

**P03** The definitions set forth in Section 1400.5 also apply to this article, except for the definition of “relocation” contained in subdivision (e) of Section 1400.5.

**P04** (1) “Call center” means a facility or other operation where employees, as their primary function, receive telephone calls or other electronic communication for the purpose of providing customer service or other related functions.

**P05** (2) “Call center employer” means an employer of a covered establishment, as those terms are defined in Section 1400.5, who operates a call center.

**P06** (3) “Relocation of a call center” includes when the employer intends to move its call center, or one or more facilities or operating units within a call center comprising at least 30 percent of the call center’s or operating unit’s total volume when measured against the average call volume for the previous 12 months, or substantially similar operations to a foreign country.
-/

/-!
## Choices made where the text is open

- P06: "to a foreign country" could attach only to "substantially similar operations" or to all three kinds of move. I read it as applying to all (as the header says).
- P06: "at least 30 percent of the call center's or operating unit's total volume" does not say which total is the base for a unit inside a center; the header supplies one percentage. 30.00 percent exactly counts.
- P06: "includes" may mean other moves also count; I treated the listed moves as the complete test.
- P06: "substantially similar operations" is a judgment call left to a court; I use a yes/no field.
- P03: the Section 1400.5 definitions (covered establishment, employer) are not in this section; the header gives yes/no fields for them.
- Whether a move by an employer that is not a "call center employer" (not an employer of a covered establishment) is a "relocation of a call center": P06 says "the employer" without saying it must be a call center employer.
- P06 uses "includes", so it is arguably non-exhaustive; the false results for moves under 30% or domestic moves rely on reading it as the full definition.
-/

/-!
## Points a checker marked as unclear or missing

- 'to a foreign country' is read as governing all three kinds of move (whole center, partial move of 30% or more, substantially similar operations). That is a fair reading of the sentence.
- 'Relocation ... includes' is non-exhaustive, but the code treats the listed cases as the full test. Nothing else is stated, so this is a fair choice.
- The code requires a 'call center employer' (P05), but P06 says only 'the employer'. Because P03 imports the Section 1400.5 definitions, this is a defensible reading.
- 'at least 30 percent' is checked as 3000 hundredths of a percent or more, with finer fractions rounded down. That is correct at the boundary.
-/

namespace CaliforniaLaw.LAB.S1409

/-- Facts about an employer's planned move of a call center. -/
structure Case where
  /-- The operation is a facility or operation whose employees' primary function is receiving telephone calls or other electronic communication to provide customer service or related functions (P04). -/
  isCallCenter : Bool := true
  /-- The employer is an employer of a covered establishment as defined in Section 1400.5 and operates a call center (P05). -/
  isCallCenterEmployer : Bool := true
  /-- The destination of whatever the employer intends to move (the whole call center, one or more facilities or operating units, or substantially similar operations) is a foreign country (P06). Applies to a partial move as well as a whole or substantially-similar-operations move. -/
  movesToForeignCountry : Bool := false
  /-- The employer intends to move the whole call center (P06). -/
  movesWholeCenter : Bool := false
  /-- The employer intends to move one or more facilities or operating units within the call center (P06). -/
  movesPartOfCenter : Bool := false
  /-- For a partial move: the moved portion's share of the call center's or operating unit's total volume, measured against average call volume for the previous 12 months, in hundredths of a percent (3000 = 30.00%). Round DOWN any finer fraction, never up (so 29.996% is 2999) (P06). -/
  movedVolumeHundredthsPercent : Nat := 0
  /-- The employer intends to move substantially similar operations (P06). -/
  movesSubstantiallySimilarOperations : Bool := false
  deriving DecidableEq, Repr

/-- Whether the employer's intended move is a "relocation of a call center" to which this article applies (P01, P06). Does NOT cover duties triggered by it. -/
/- P01: "This article shall apply to an employer's relocation of a call center"
   P04-P05: call center and call center employer.
   P06: "'Relocation of a call center' includes when the employer intends to move its call center, or one or more facilities or operating units
   within a call center comprising at least 30 percent of the call center's or operating unit's total volume ..., or substantially similar operations to a foreign country."
   Plainest reading (as the header says): "to a foreign country" governs all three kinds of move; "at least 30 percent" limits the partial move only.
   "includes" is read as the full test here, since nothing else is listed. -/
def isCallCenterRelocation (c : Case) : Bool :=
  c.isCallCenter
  && c.isCallCenterEmployer
  && c.movesToForeignCountry
  && (c.movesWholeCenter
      || (c.movesPartOfCenter && decide (c.movedVolumeHundredthsPercent ≥ 3000))
      || c.movesSubstantiallySimilarOperations)

#guard isCallCenterRelocation { movesToForeignCountry := true, movesWholeCenter := true } == true
#guard isCallCenterRelocation { movesToForeignCountry := true, movesPartOfCenter := true, movedVolumeHundredthsPercent := 3000 } == true
#guard isCallCenterRelocation { movesToForeignCountry := true, movesPartOfCenter := true, movedVolumeHundredthsPercent := 2999 } == false
#guard isCallCenterRelocation { movesToForeignCountry := true, movesPartOfCenter := true, movedVolumeHundredthsPercent := 3001 } == true
#guard isCallCenterRelocation { movesToForeignCountry := true, movesSubstantiallySimilarOperations := true } == true
#guard isCallCenterRelocation { movesToForeignCountry := false, movesWholeCenter := true } == false
#guard isCallCenterRelocation { movesToForeignCountry := true } == false
#guard isCallCenterRelocation { isCallCenter := false, movesToForeignCountry := true, movesWholeCenter := true } == false
#guard isCallCenterRelocation { isCallCenterEmployer := false, movesToForeignCountry := true, movesWholeCenter := true } == false
#guard isCallCenterRelocation { movesToForeignCountry := true, movesPartOfCenter := false, movedVolumeHundredthsPercent := 9000 } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- whole center abroad (P06): move call center to foreign country
#guard (isCallCenterRelocation {movesToForeignCountry := true, movesWholeCenter := true} == true)

-- whole center domestic (P06): must be to a foreign country
#guard (isCallCenterRelocation {movesWholeCenter := true} == false)

-- partial exactly 30% (P06): at least 30 percent
#guard (isCallCenterRelocation {movesToForeignCountry := true, movesPartOfCenter := true, movedVolumeHundredthsPercent := 3000} == true)

-- partial 29.99% (P06): under 30 percent
#guard (isCallCenterRelocation {movesToForeignCountry := true, movesPartOfCenter := true, movedVolumeHundredthsPercent := 2999} == false)

-- partial 30.01% (P06): over 30 percent
#guard (isCallCenterRelocation {movesToForeignCountry := true, movesPartOfCenter := true, movedVolumeHundredthsPercent := 3001} == true)

-- partial 50% domestic (P06): not to a foreign country
#guard (isCallCenterRelocation {movesPartOfCenter := true, movedVolumeHundredthsPercent := 5000} == false)

-- substantially similar operations abroad (P06): third alternative
#guard (isCallCenterRelocation {movesToForeignCountry := true, movesSubstantiallySimilarOperations := true} == true)

-- small partial plus similar operations abroad (P06): similar operations alternative suffices
#guard (isCallCenterRelocation {movesToForeignCountry := true, movesPartOfCenter := true, movedVolumeHundredthsPercent := 1000, movesSubstantiallySimilarOperations := true} == true)

-- partial 100% abroad (P06): well over 30 percent
#guard (isCallCenterRelocation {movesToForeignCountry := true, movesPartOfCenter := true, movedVolumeHundredthsPercent := 10000} == true)

-- whole center plus small partial abroad (P06): moving the whole center suffices
#guard (isCallCenterRelocation {movesToForeignCountry := true, movesWholeCenter := true, movesPartOfCenter := true, movedVolumeHundredthsPercent := 500} == true)

-- substantially similar operations domestic (P06): must be to a foreign country
#guard (isCallCenterRelocation {movesSubstantiallySimilarOperations := true} == false)

-- nothing moved (P06): no move intended
#guard (isCallCenterRelocation {movesToForeignCountry := true} == false)

-- not a call center (P01 P04): must be a call center
#guard (isCallCenterRelocation {isCallCenter := false, movesToForeignCountry := true, movesWholeCenter := true} == false)

end CaliforniaLaw.LAB.S1409
