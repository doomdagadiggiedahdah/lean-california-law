/-!
# Vehicle Code § 22511.9

Status: **passed**

## The law

Stats. 1991, Ch. 928, Sec. 28 (AB 1886, 1991-92 session). In force from 1991-10-14.

**P01** Every new or replacement sign installed on or after January 1, 1992, relating to parking privileges for disabled persons shall refer to “disabled persons” rather than “physically handicapped persons” or any other similar term, whenever such a reference is required on a sign.
-/

/-!
## Choices made where the text is open

- P01: the text does not say when a reference to the persons is "required on a sign"; I take that as the caller's referenceRequired flag.
- P01: "new or replacement" and the install date overlap; I require both (new or replacement, and installed on or after 1992-01-01).
-/

/-!
## Points a checker marked as unclear or missing

- 'on or after January 1, 1992' is checked by year only. That is equivalent because the date falls on the first day of the year.
-/

namespace CaliforniaLaw.VEH.S22511_9

/-- A calendar date. -/
structure Date where
  /-- Four-digit year. -/
  year : Nat := 2024
  /-- Month, 1 to 12. -/
  month : Nat := 1
  /-- Day of month, 1 to 31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- A parking sign. -/
structure Case where
  /-- The sign relates to parking privileges for disabled persons (P01). -/
  relatesToDisabledParking : Bool := true
  /-- The sign is a new sign or a replacement sign (not an existing sign left in place) (P01). -/
  newOrReplacement : Bool := true
  /-- The date the sign was installed (P01). -/
  installDate : Date := {}
  /-- A reference to the persons concerned is required on the sign at all (P01, "whenever such a reference is required"). -/
  referenceRequired : Bool := true
  deriving DecidableEq, Repr

/-- True if the sign must refer to "disabled persons" rather than "physically handicapped persons" or a similar term. Does not cover whether a reference is required by other law beyond the field given. -/
/- "Every new or replacement sign installed on or after January 1, 1992, relating to parking privileges for disabled persons shall refer to 'disabled persons' ... whenever such a reference is required on a sign."
   On or after January 1, 1992 is the same as year >= 1992. -/
def mustSayDisabledPersons (c : Case) : Bool :=
  c.relatesToDisabledParking
  && c.newOrReplacement
  && decide (1992 ≤ c.installDate.year)
  && c.referenceRequired

#guard mustSayDisabledPersons ({} : Case) == true
#guard mustSayDisabledPersons ({ installDate := { year := 1992, month := 1, day := 1 } } : Case) == true
#guard mustSayDisabledPersons ({ installDate := { year := 1991, month := 12, day := 31 } } : Case) == false
#guard mustSayDisabledPersons ({ installDate := { year := 1993, month := 6, day := 15 } } : Case) == true
#guard mustSayDisabledPersons ({ relatesToDisabledParking := false } : Case) == false
#guard mustSayDisabledPersons ({ newOrReplacement := false } : Case) == false
#guard mustSayDisabledPersons ({ referenceRequired := false } : Case) == false
#guard mustSayDisabledPersons ({ newOrReplacement := false, installDate := { year := 1990, month := 1, day := 1 } } : Case) == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- new sign 2024 (P01): all conditions met
#guard (mustSayDisabledPersons {} == true)

-- installed 1991-12-31 (P01): before 1992-01-01
#guard (mustSayDisabledPersons {installDate := {year := 1991, month := 12, day := 31}} == false)

-- installed 1992-01-01 (P01): on or after 1992-01-01
#guard (mustSayDisabledPersons {installDate := {year := 1992, month := 1, day := 1}} == true)

-- installed 1992-01-02 (P01): after date
#guard (mustSayDisabledPersons {installDate := {year := 1992, month := 1, day := 2}} == true)

-- installed 1991-01-01 (P01): before date
#guard (mustSayDisabledPersons {installDate := {year := 1991, month := 1, day := 1}} == false)

-- installed 1980-06-15 (P01): before date
#guard (mustSayDisabledPersons {installDate := {year := 1980, month := 6, day := 15}} == false)

-- installed 2000-01-01 (P01): after date
#guard (mustSayDisabledPersons {installDate := {year := 2000, month := 1, day := 1}} == true)

-- not about disabled parking (P01): only disabled parking signs
#guard (mustSayDisabledPersons {relatesToDisabledParking := false} == false)

-- existing sign (P01): only new or replacement
#guard (mustSayDisabledPersons {newOrReplacement := false} == false)

-- no reference required (P01): only whenever reference required
#guard (mustSayDisabledPersons {referenceRequired := false} == false)

-- existing sign before 1992 (P01): neither condition
#guard (mustSayDisabledPersons {newOrReplacement := false, installDate := {year := 1991, month := 12, day := 31}} == false)

-- replacement 1992 no reference (P01): reference not required
#guard (mustSayDisabledPersons {installDate := {year := 1992, month := 1, day := 1}, referenceRequired := false} == false)

-- all false (P01): nothing met
#guard (mustSayDisabledPersons {relatesToDisabledParking := false, newOrReplacement := false, referenceRequired := false} == false)

end CaliforniaLaw.VEH.S22511_9
