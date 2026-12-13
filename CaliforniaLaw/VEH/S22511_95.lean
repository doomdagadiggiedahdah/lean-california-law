/-!
# Vehicle Code § 22511.95

Status: **passed**

## The law

Stats. 2007, Ch. 413, Sec. 5 (AB 1531, 2007-08 session). In force from 2008-01-01.

**P01** All new or replacement signs installed on or after July 1, 2008, relating to parking privileges for disabled persons shall refer to “persons with disabilities” rather than “disabled persons” or any other similar term, whenever the reference is required on the sign.
-/

/-!
## Choices made where the text is open

- "or any other similar term": which terms count as similar to "disabled persons" is left to a person or court; the header reduces it to the yes/no field usesPersonsWithDisabilities.
- "on or after July 1, 2008" is read as inclusive of July 1, 2008.
-/

/-!
## Points a checker marked as unclear or missing

- a sign that uses both 'persons with disabilities' and 'disabled persons' cannot be expressed; usesPersonsWithDisabilities is one Bool that combines the required term and the absence of the forbidden ones.
-/

namespace CaliforniaLaw.VEH.S22511_95

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat
  /-- Month 1-12. -/
  month : Nat
  /-- Day 1-31. -/
  day : Nat
  deriving DecidableEq, Repr

/-- Facts about one sign (P01). -/
structure Case where
  /-- The sign relates to parking privileges for disabled persons (P01). -/
  parkingPrivilegesForDisabled : Bool := true
  /-- The sign is new or a replacement (not an existing sign left in place) (P01). -/
  newOrReplacement : Bool := true
  /-- Date the sign was installed (P01). -/
  installedOn : Date := { year := 2008, month := 7, day := 1 }
  /-- The sign includes a reference to the people it concerns, so a reference is required on it (P01). -/
  referenceRequired : Bool := true
  /-- The reference uses the words "persons with disabilities" (P01). False if it says "disabled persons" or a similar term. -/
  usesPersonsWithDisabilities : Bool := true
  deriving DecidableEq, Repr

/-- Helper: a date as a comparable number yyyymmdd. -/
def dateKey (d : Date) : Nat := d.year * 10000 + d.month * 100 + d.day

/-- Whether the sign is covered by the wording requirement: parking-privilege sign, new or replacement, installed on or after July 1, 2008, and a reference is required (P01). -/
-- P01: "All new or replacement signs installed on or after July 1, 2008, relating to parking privileges for disabled persons shall refer to 'persons with disabilities' ... whenever the reference is required on the sign."
def wordingRequired (c : Case) : Bool :=
  c.parkingPrivilegesForDisabled
    && c.newOrReplacement
    && decide (20080701 ≤ dateKey c.installedOn)
    && c.referenceRequired

/-- Whether the sign complies with this section: true if the requirement does not apply, or the reference says "persons with disabilities" (P01). -/
-- P01: "shall refer to 'persons with disabilities' rather than 'disabled persons' or any other similar term"
def compliant (c : Case) : Bool :=
  !wordingRequired c || c.usesPersonsWithDisabilities

#guard wordingRequired {} == true
#guard compliant {} == true
#guard compliant { usesPersonsWithDisabilities := false } == false
#guard wordingRequired { installedOn := Date.mk 2008 6 30 } == false
#guard compliant { installedOn := Date.mk 2008 6 30, usesPersonsWithDisabilities := false } == true
#guard wordingRequired { installedOn := Date.mk 2008 7 1 } == true
#guard wordingRequired { installedOn := Date.mk 2008 7 2 } == true
#guard wordingRequired { installedOn := Date.mk 2007 12 31 } == false
#guard wordingRequired { newOrReplacement := false } == false
#guard compliant { newOrReplacement := false, usesPersonsWithDisabilities := false } == true
#guard compliant { referenceRequired := false, usesPersonsWithDisabilities := false } == true
#guard compliant { parkingPrivilegesForDisabled := false, usesPersonsWithDisabilities := false } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- installed exactly July 1 2008 is covered (P01): new sign installed on July 1, 2008 with a required reference is covered
#guard (wordingRequired {} == true)

-- July 1 2008 sign saying persons with disabilities complies (P01): covered sign uses the required words
#guard (compliant {} == true)

-- July 1 2008 sign saying disabled persons fails (P01): covered sign must say persons with disabilities rather than disabled persons
#guard (compliant {usesPersonsWithDisabilities := false} == false)

-- installed June 30 2008 not covered (P01): one day before July 1, 2008
#guard (wordingRequired {installedOn := {year := 2008, month := 6, day := 30}} == false)

-- installed June 30 2008 with old wording still compliant (P01): requirement does not apply before July 1, 2008
#guard (compliant {installedOn := {year := 2008, month := 6, day := 30}, usesPersonsWithDisabilities := false} == true)

-- installed July 2 2008 covered (P01): after July 1, 2008
#guard (wordingRequired {installedOn := {year := 2008, month := 7, day := 2}} == true)

-- installed Dec 31 2007 not covered (P01): before July 1, 2008
#guard (wordingRequired {installedOn := {year := 2007, month := 12, day := 31}} == false)

-- installed Jan 1 2009 with old wording fails (P01): after July 1, 2008, covered, wrong words
#guard (compliant {installedOn := {year := 2009, month := 1, day := 1}, usesPersonsWithDisabilities := false} == false)

-- installed Aug 1 2008 replacement with old wording fails (P01): replacement sign after the date must use the new words
#guard (compliant {installedOn := {year := 2008, month := 8, day := 1}, usesPersonsWithDisabilities := false} == false)

-- existing sign not new or replacement not covered (P01): only new or replacement signs are covered
#guard (wordingRequired {newOrReplacement := false} == false)

-- existing sign with old wording compliant (P01): requirement does not apply to a sign that is neither new nor a replacement
#guard (compliant {newOrReplacement := false, usesPersonsWithDisabilities := false} == true)

-- sign not about disabled parking not covered (P01): only signs relating to parking privileges for disabled persons
#guard (wordingRequired {parkingPrivilegesForDisabled := false} == false)

-- non-disabled-parking sign with other wording compliant (P01): requirement does not apply
#guard (compliant {parkingPrivilegesForDisabled := false, usesPersonsWithDisabilities := false} == true)

-- no reference required not covered (P01): applies only whenever the reference is required on the sign
#guard (wordingRequired {referenceRequired := false} == false)

-- no reference required compliant (P01): requirement does not apply when no reference is required
#guard (compliant {referenceRequired := false, usesPersonsWithDisabilities := false} == true)

-- pre-date existing sign not covered (P01): both old and not new or replacement
#guard (wordingRequired {newOrReplacement := false, installedOn := {year := 2000, month := 1, day := 1}} == false)

end CaliforniaLaw.VEH.S22511_95
