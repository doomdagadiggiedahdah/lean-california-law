/-!
# Code of Civil Procedure § 341.5

Status: **passed**

## The law

Stats. 1994, Ch. 156, Sec. 1 (SB 2127, 1993-94 session). In force from 1994-07-11.

**P01** Notwithstanding any other provision of law, any action or proceeding in which a county, city, city and county, school district, special district, or any other local agency is a plaintiff or petitioner, that is brought against the State of California challenging the constitutionality of any statute relating to state funding for counties, cities, cities and counties, school districts, special districts, or other local agencies, shall be commenced within 90 days of the effective date of the statute at issue in the action.

**P02** For purposes of this section, “State of
California” means the State of California itself, or any of its agencies, departments, commissions, boards, or public officials.
-/

/-!
## Choices made where the text is open

- P01: "within 90 days of the effective date" - I count the effective date as day 0 and treat 90 days as still timely, 91 as late. A person should confirm how days are counted.
- P01: "relating to state funding" is taken as the single header flag statuteRelatesToLocalFunding; whether a statute so relates is left to the caller.
-/

/-!
## Points a checker marked as unclear or missing

- 'within 90 days of the effective date' is read as 90 days or fewer after it. An action commenced before the effective date cannot be represented.
-/

namespace CaliforniaLaw.CCP.S341_5

/-- Whether the section's time limit is met. -/
inductive Timeliness where
  /-- The section does not apply to this action. -/
  | notCovered
  /-- The section applies and the action was commenced in time. -/
  | timely
  /-- The section applies and the action was commenced too late. -/
  | late
  deriving DecidableEq, Repr

/-- An action against the State of California. -/
structure Case where
  /-- A county, city, city and county, school district, special district, or other local agency is a plaintiff or petitioner (P01). -/
  localAgencyIsPlaintiff : Bool := false
  /-- The action is brought against the State of California itself, or any of its agencies, departments, commissions, boards, or public officials (P01, P02). -/
  againstState : Bool := false
  /-- The action challenges the constitutionality of a statute (P01). -/
  challengesConstitutionality : Bool := false
  /-- The challenged statute relates to state funding for counties, cities, school districts, special districts, or other local agencies (P01). -/
  statuteRelatesToLocalFunding : Bool := false
  /-- Number of days from the effective date of the challenged statute to the day the action was commenced. 0 if commenced on the effective date (P01). -/
  daysFromEffectiveDateToCommencement : Nat := 0
  deriving DecidableEq, Repr

/-- Whether the action was commenced within the 90 days after the statute's effective date required by this section. Does not cover other limitation periods or defenses. -/
/- "any action or proceeding in which a county, city, ... or any other local agency is a plaintiff or petitioner, that is brought against the State of California challenging the constitutionality of any statute relating to state funding for ... local agencies, shall be commenced within 90 days of the effective date of the statute"
   "State of California" means the State itself or any of its agencies, departments, commissions, boards, or public officials.
   All four conditions must hold. "Within 90 days" is read as at most 90 days (day 90 is timely). -/
def timeliness (c : Case) : Timeliness :=
  if c.localAgencyIsPlaintiff && c.againstState && c.challengesConstitutionality && c.statuteRelatesToLocalFunding then
    if c.daysFromEffectiveDateToCommencement ≤ 90 then Timeliness.timely else Timeliness.late
  else
    Timeliness.notCovered

#guard timeliness ({} : Case) == Timeliness.notCovered
#guard timeliness ({ localAgencyIsPlaintiff := true, againstState := true, challengesConstitutionality := true, statuteRelatesToLocalFunding := true } : Case) == Timeliness.timely
#guard timeliness ({ localAgencyIsPlaintiff := true, againstState := true, challengesConstitutionality := true, statuteRelatesToLocalFunding := true, daysFromEffectiveDateToCommencement := 89 } : Case) == Timeliness.timely
#guard timeliness ({ localAgencyIsPlaintiff := true, againstState := true, challengesConstitutionality := true, statuteRelatesToLocalFunding := true, daysFromEffectiveDateToCommencement := 90 } : Case) == Timeliness.timely
#guard timeliness ({ localAgencyIsPlaintiff := true, againstState := true, challengesConstitutionality := true, statuteRelatesToLocalFunding := true, daysFromEffectiveDateToCommencement := 91 } : Case) == Timeliness.late
#guard timeliness ({ localAgencyIsPlaintiff := false, againstState := true, challengesConstitutionality := true, statuteRelatesToLocalFunding := true, daysFromEffectiveDateToCommencement := 500 } : Case) == Timeliness.notCovered
#guard timeliness ({ localAgencyIsPlaintiff := true, againstState := false, challengesConstitutionality := true, statuteRelatesToLocalFunding := true, daysFromEffectiveDateToCommencement := 500 } : Case) == Timeliness.notCovered
#guard timeliness ({ localAgencyIsPlaintiff := true, againstState := true, challengesConstitutionality := false, statuteRelatesToLocalFunding := true, daysFromEffectiveDateToCommencement := 500 } : Case) == Timeliness.notCovered
#guard timeliness ({ localAgencyIsPlaintiff := true, againstState := true, challengesConstitutionality := true, statuteRelatesToLocalFunding := false, daysFromEffectiveDateToCommencement := 500 } : Case) == Timeliness.notCovered

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- covered, day 0 (P01): within 90 days
#guard (timeliness {localAgencyIsPlaintiff := true, againstState := true, challengesConstitutionality := true, statuteRelatesToLocalFunding := true, daysFromEffectiveDateToCommencement := 0} == Timeliness.timely)

-- covered, day 89 (P01): within 90 days
#guard (timeliness {localAgencyIsPlaintiff := true, againstState := true, challengesConstitutionality := true, statuteRelatesToLocalFunding := true, daysFromEffectiveDateToCommencement := 89} == Timeliness.timely)

-- covered, day 90 (P01): exactly 90 days is within
#guard (timeliness {localAgencyIsPlaintiff := true, againstState := true, challengesConstitutionality := true, statuteRelatesToLocalFunding := true, daysFromEffectiveDateToCommencement := 90} == Timeliness.timely)

-- covered, day 91 (P01): past 90 days
#guard (timeliness {localAgencyIsPlaintiff := true, againstState := true, challengesConstitutionality := true, statuteRelatesToLocalFunding := true, daysFromEffectiveDateToCommencement := 91} == Timeliness.late)

-- covered, day 365 (P01): past 90 days
#guard (timeliness {localAgencyIsPlaintiff := true, againstState := true, challengesConstitutionality := true, statuteRelatesToLocalFunding := true, daysFromEffectiveDateToCommencement := 365} == Timeliness.late)

-- not local agency plaintiff (P01): needs local agency plaintiff
#guard (timeliness {localAgencyIsPlaintiff := false, againstState := true, challengesConstitutionality := true, statuteRelatesToLocalFunding := true, daysFromEffectiveDateToCommencement := 200} == Timeliness.notCovered)

-- not against state (P01 P02): must be against the State
#guard (timeliness {localAgencyIsPlaintiff := true, againstState := false, challengesConstitutionality := true, statuteRelatesToLocalFunding := true, daysFromEffectiveDateToCommencement := 200} == Timeliness.notCovered)

-- not constitutional challenge (P01): must challenge constitutionality
#guard (timeliness {localAgencyIsPlaintiff := true, againstState := true, challengesConstitutionality := false, statuteRelatesToLocalFunding := true, daysFromEffectiveDateToCommencement := 200} == Timeliness.notCovered)

-- statute not about local funding (P01): statute must relate to local funding
#guard (timeliness {localAgencyIsPlaintiff := true, againstState := true, challengesConstitutionality := true, statuteRelatesToLocalFunding := false, daysFromEffectiveDateToCommencement := 200} == Timeliness.notCovered)

-- nothing applies (P01): no element met
#guard (timeliness {} == Timeliness.notCovered)

-- not local agency, day 0 (P01): not covered regardless of timing
#guard (timeliness {againstState := true, challengesConstitutionality := true, statuteRelatesToLocalFunding := true, daysFromEffectiveDateToCommencement := 0} == Timeliness.notCovered)

-- not funding, day 91 (P01): not covered so not late
#guard (timeliness {localAgencyIsPlaintiff := true, againstState := true, challengesConstitutionality := true, daysFromEffectiveDateToCommencement := 91} == Timeliness.notCovered)

end CaliforniaLaw.CCP.S341_5
