/-!
# Vehicle Code § 21103

Status: **passed**

## The law

Stats. 1980, Ch. 671, Sec. 4. In force from between 1980-01-01 and 1982-01-01 (exact day not in files).

**P01** No ordinance or resolution enacted under Section 21101 shall be effective until signs giving notice of the local traffic laws are posted at all entrances to the highway or part thereof affected.
-/

/-!
## Choices made where the text is open

- "All entrances" is a single yes/no fact; if signs are missing at even one entrance the fact is false. The header has no per-entrance data.
- An ordinance not enacted under Section 21101 is treated as not blocked by this section (isEffective true); its validity under other law is not decided here.
- The section has no exact in-force date in the files; no date is modelled.
-/

/-!
## Points a checker marked as unclear or missing

- 'isEffective' returns true for non-21101 ordinances, meaning they are not blocked by this section. The doc comment states this, and it is fair.
-/

namespace CaliforniaLaw.VEH.S21103

/-- One local ordinance or resolution (VEH 21103). -/
structure Case where
  /-- The ordinance or resolution was enacted under Section 21101 (P01). -/
  enactedUnderSection21101 : Bool := false
  /-- Signs giving notice of the local traffic laws are posted at all entrances to the highway or part thereof affected (P01). -/
  signsPostedAtAllEntrances : Bool := false
  deriving DecidableEq, Repr

/-- True if the ordinance or resolution is effective as far as this section goes (P01): it is not blocked because signs are missing.
Does NOT cover other requirements for validity under Section 21101 or elsewhere. -/
-- "No ordinance or resolution enacted under Section 21101 shall be effective until signs giving
-- notice of the local traffic laws are posted at all entrances to the highway or part thereof
-- affected."
-- An ordinance not enacted under 21101 is not touched by this section, so it is not blocked.
def isEffective (c : Case) : Bool :=
  !c.enactedUnderSection21101 || c.signsPostedAtAllEntrances

#guard isEffective { enactedUnderSection21101 := true, signsPostedAtAllEntrances := true }
#guard !isEffective { enactedUnderSection21101 := true, signsPostedAtAllEntrances := false }
#guard !isEffective { enactedUnderSection21101 := true }
#guard isEffective { enactedUnderSection21101 := false, signsPostedAtAllEntrances := false }
#guard isEffective { enactedUnderSection21101 := false, signsPostedAtAllEntrances := true }
#guard isEffective {}
#guard !isEffective { enactedUnderSection21101 := true, signsPostedAtAllEntrances := false } == true
#guard isEffective { signsPostedAtAllEntrances := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 21101 ordinance, signs posted (P01): signs posted at all entrances
#guard (isEffective {enactedUnderSection21101 := true, signsPostedAtAllEntrances := true} == true)

-- 21101 ordinance, no signs (P01): not effective until signs posted
#guard (isEffective {enactedUnderSection21101 := true, signsPostedAtAllEntrances := false} == false)

-- not under 21101, no signs (P01): this section only blocks 21101 ordinances
#guard (isEffective {enactedUnderSection21101 := false, signsPostedAtAllEntrances := false} == true)

-- not under 21101, signs posted (P01): not blocked
#guard (isEffective {enactedUnderSection21101 := false, signsPostedAtAllEntrances := true} == true)

-- defaults (P01): not enacted under 21101, so not blocked
#guard (isEffective {} == true)

-- 21101 ordinance only (default no signs) (P01): signs missing
#guard (isEffective {enactedUnderSection21101 := true} == false)

-- signs only (default not 21101) (P01): not blocked
#guard (isEffective {signsPostedAtAllEntrances := true} == true)

-- decide form, 21101 with signs (P01): signs posted at all entrances
#guard (decide (isEffective {signsPostedAtAllEntrances := true, enactedUnderSection21101 := true} = true))

-- decide form, 21101 without signs (P01): blocked until signs posted
#guard (decide (isEffective {enactedUnderSection21101 := true} = false))

-- negation form, 21101 without signs (P01): blocked until signs posted
#guard (!(isEffective {enactedUnderSection21101 := true, signsPostedAtAllEntrances := false}))

-- direct form, 21101 with signs (P01): effective
#guard (isEffective {enactedUnderSection21101 := true, signsPostedAtAllEntrances := true})

-- direct form, non-21101 (P01): section does not reach it
#guard (isEffective {enactedUnderSection21101 := false})

end CaliforniaLaw.VEH.S21103
