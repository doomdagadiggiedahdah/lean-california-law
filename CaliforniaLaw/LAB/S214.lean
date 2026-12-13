/-!
# Labor Code § 214

Status: **passed**

## The law

Stats. 1937, Ch. 90. In force from between 1937-01-01 and 1939-01-01 (exact day not in files).

**P01** Prosecution under section 212 may be brought either at the place where the alleged illegal order, check, draft, note, memorandum or other acknowledgment of wage indebtedness is issued or at the place where it is made payable.
-/

/-!
## Choices made where the text is open

- Place names are compared as exact strings (case-sensitive); a person must decide how "same place" is judged (e.g. county versus city).
- An empty prosecution place is treated as unknown and never proper.
- "Either ... or" is read as inclusive (both places are allowed, not just one).
- Whether the instrument actually falls under section 212 is not in the header and is not checked.
-/

/-!
## Points a checker marked as unclear or missing

- Places are compared as exact, case-sensitive strings. Different spellings of the same place would not match. That is a modelling convention, not a legal error.
- An empty prosecutionPlace is treated as never proper, which is a reasonable sentinel for an unknown place.
-/

namespace CaliforniaLaw.LAB.S214

/-- A prosecution under Labor Code section 212 and where it is brought. -/
structure Case where
  /-- Place (e.g. county) where the alleged illegal order, check, draft, note, memorandum or other acknowledgment of wage indebtedness was issued (P01). -/
  issuedPlace : String := ""
  /-- Place where that instrument is made payable (P01). -/
  payablePlace : String := ""
  /-- Place where the prosecution is brought (P01). -/
  prosecutionPlace : String := ""
  deriving DecidableEq, Repr

/-- Whether the prosecution place is a proper venue: the place of issue or the place payable. True means proper. Does NOT cover other venue rules. -/
-- "Prosecution under section 212 may be brought either at the place where the alleged illegal
-- order, check, draft, note, memorandum or other acknowledgment of wage indebtedness is issued or
-- at the place where it is made payable."
-- Reading: inclusive "either ... or"; an empty string means no place is known and never matches.
def venueProper (c : Case) : Bool :=
  c.prosecutionPlace != "" && (c.prosecutionPlace == c.issuedPlace || c.prosecutionPlace == c.payablePlace)

#guard venueProper { issuedPlace := "A", payablePlace := "B", prosecutionPlace := "A" } = true
#guard venueProper { issuedPlace := "A", payablePlace := "B", prosecutionPlace := "B" } = true
#guard venueProper { issuedPlace := "A", payablePlace := "B", prosecutionPlace := "C" } = false
#guard venueProper { issuedPlace := "A", payablePlace := "A", prosecutionPlace := "A" } = true
#guard venueProper { issuedPlace := "A", payablePlace := "B", prosecutionPlace := "a" } = false
#guard venueProper {} = false
#guard venueProper { issuedPlace := "A", payablePlace := "B" } = false
#guard venueProper { issuedPlace := "", payablePlace := "B", prosecutionPlace := "" } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- place of issue (P01): place where issued
#guard (venueProper {issuedPlace := "Fresno", payablePlace := "Kern", prosecutionPlace := "Fresno"} == true)

-- place payable (P01): place where made payable
#guard (venueProper {issuedPlace := "Fresno", payablePlace := "Kern", prosecutionPlace := "Kern"} == true)

-- third place (P01): neither issue nor payment place
#guard (venueProper {issuedPlace := "Fresno", payablePlace := "Kern", prosecutionPlace := "Tulare"} == false)

-- all the same (P01): both issue and payment place
#guard (venueProper {issuedPlace := "Fresno", payablePlace := "Fresno", prosecutionPlace := "Fresno"} == true)

-- issue and payable same, prosecution elsewhere (P01): neither
#guard (venueProper {issuedPlace := "Fresno", payablePlace := "Fresno", prosecutionPlace := "Kern"} == false)

-- LA issue, Orange payable, Orange (P01): place payable
#guard (venueProper {issuedPlace := "Los Angeles", payablePlace := "Orange", prosecutionPlace := "Orange"} == true)

-- LA issue, Orange payable, San Diego (P01): neither
#guard (venueProper {issuedPlace := "Los Angeles", payablePlace := "Orange", prosecutionPlace := "San Diego"} == false)

-- Sacramento issue (P01): place of issue
#guard (venueProper {issuedPlace := "Sacramento", payablePlace := "Yolo", prosecutionPlace := "Sacramento"} == true)

-- Placer prosecution (P01): neither
#guard (venueProper {issuedPlace := "Sacramento", payablePlace := "Yolo", prosecutionPlace := "Placer"} == false)

-- Sonoma payable (P01): place payable
#guard (venueProper {issuedPlace := "Marin", payablePlace := "Sonoma", prosecutionPlace := "Sonoma"} == true)

-- Napa prosecution (P01): neither
#guard (venueProper {issuedPlace := "Marin", payablePlace := "Sonoma", prosecutionPlace := "Napa"} == false)

-- Butte payable (P01): place payable
#guard (venueProper {issuedPlace := "Shasta", payablePlace := "Butte", prosecutionPlace := "Butte"} == true)

end CaliforniaLaw.LAB.S214
