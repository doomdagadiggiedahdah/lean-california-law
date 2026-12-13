/-!
# Labor Code § 1186

Status: **passed**

## The law

Stats. 1999, Ch. 190, Sec. 2 (SB 651, 1999-00 session). In force from 2000-01-01.

**P01** A person employed in the practice of pharmacy is not exempt from coverage under any provision of the orders of the Industrial Welfare Commission unless he or she individually meets the criteria established for exemption as executive or administrative employees.

**P02** No person employed in the practice of pharmacy may be subject to any exemption from coverage under the orders of the Industrial Welfare Commission established for professional employees.
-/

/-!
## Choices made where the text is open

- For a person not employed in pharmacy, this section says nothing. I treat them as exempt if they meet any exemption criteria (executive, administrative, professional or other). Please confirm that this fallback is wanted.
- A person not employed in the practice of pharmacy: the section does not say whether they are exempt. It does not govern them, so whether meeting professional or other criteria makes them exempt is not settled by its words.
-/

/-!
## Points a checker marked as unclear or missing

- The code applies P01 so that a pharmacy employee is not exempt under any other category (e.g. outside sales) unless they meet the executive or administrative criteria. This follows the words 'not exempt ... under any provision ... unless'.
- For people outside pharmacy practice, the code treats any exemption they meet as applying. This section says nothing about them, and the actual criteria are external.
-/

namespace CaliforniaLaw.LAB.S1186

/-- An employee's exemption status under Industrial Welfare Commission (IWC) orders. -/
structure Case where
  /-- Person is employed in the practice of pharmacy (P01, P02). -/
  employedInPharmacy : Bool := true
  /-- The person individually meets the IWC criteria for exemption as an executive employee (P01). -/
  meetsExecutiveCriteria : Bool := false
  /-- The person individually meets the IWC criteria for exemption as an administrative employee (P01). -/
  meetsAdministrativeCriteria : Bool := false
  /-- The person meets the IWC criteria for the professional employee exemption (P02). -/
  meetsProfessionalCriteria : Bool := false
  /-- The person is exempt under some other IWC exemption category, not executive, administrative or professional (e.g. outside salesperson) (P01). -/
  meetsOtherExemption : Bool := false
  deriving DecidableEq, Repr

/-- Whether the person is exempt from coverage under IWC orders after applying this section. 1 = exempt, 0 = not exempt. Does NOT decide the IWC criteria themselves. -/
/- P01: "A person employed in the practice of pharmacy is not exempt from coverage under any
   provision of the orders of the Industrial Welfare Commission unless he or she individually meets
   the criteria established for exemption as executive or administrative employees."
   P02: "No person employed in the practice of pharmacy may be subject to any exemption ...
   established for professional employees."
   So a pharmacy employee is exempt only through executive or administrative criteria. For anyone
   outside pharmacy this section does nothing: any exemption they meet applies. -/
def isExempt (c : Case) : Nat :=
  if c.employedInPharmacy then
    (if c.meetsExecutiveCriteria || c.meetsAdministrativeCriteria then 1 else 0)
  else
    (if c.meetsExecutiveCriteria || c.meetsAdministrativeCriteria
        || c.meetsProfessionalCriteria || c.meetsOtherExemption then 1 else 0)

#guard isExempt {} = 0
#guard isExempt { meetsExecutiveCriteria := true } = 1
#guard isExempt { meetsAdministrativeCriteria := true } = 1
#guard isExempt { meetsProfessionalCriteria := true } = 0
#guard isExempt { meetsOtherExemption := true } = 0
#guard isExempt { meetsProfessionalCriteria := true, meetsAdministrativeCriteria := true } = 1
#guard isExempt { employedInPharmacy := false, meetsProfessionalCriteria := true } = 1
#guard isExempt { employedInPharmacy := false, meetsOtherExemption := true } = 1
#guard isExempt { employedInPharmacy := false } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- pharmacy, no criteria (P01): not exempt unless executive or administrative criteria met
#guard (isExempt {} == 0)

-- pharmacy, executive (P01): meets executive criteria
#guard (isExempt {meetsExecutiveCriteria := true} == 1)

-- pharmacy, administrative (P01): meets administrative criteria
#guard (isExempt {meetsAdministrativeCriteria := true} == 1)

-- pharmacy, professional only (P02): professional exemption unavailable to pharmacy
#guard (isExempt {meetsProfessionalCriteria := true} == 0)

-- pharmacy, other exemption only (P01): not exempt under any provision unless exec/admin
#guard (isExempt {meetsOtherExemption := true} == 0)

-- pharmacy, professional and other (P01 P02): neither counts
#guard (isExempt {meetsProfessionalCriteria := true, meetsOtherExemption := true} == 0)

-- pharmacy, executive and professional (P01 P02): executive criteria suffice
#guard (isExempt {meetsExecutiveCriteria := true, meetsProfessionalCriteria := true} == 1)

-- pharmacy, administrative and professional (P01 P02): administrative criteria suffice
#guard (isExempt {meetsAdministrativeCriteria := true, meetsProfessionalCriteria := true} == 1)

-- pharmacy, administrative and other (P01): administrative criteria suffice
#guard (isExempt {meetsAdministrativeCriteria := true, meetsOtherExemption := true} == 1)

-- pharmacy, executive and other (P01): executive criteria suffice
#guard (isExempt {meetsExecutiveCriteria := true, meetsOtherExemption := true} == 1)

-- pharmacy, executive and administrative (P01): both
#guard (isExempt {meetsExecutiveCriteria := true, meetsAdministrativeCriteria := true} == 1)

-- pharmacy, all criteria (P01 P02): exec/admin criteria met
#guard (isExempt {employedInPharmacy := true, meetsExecutiveCriteria := true, meetsAdministrativeCriteria := true, meetsProfessionalCriteria := true, meetsOtherExemption := true} == 1)

end CaliforniaLaw.LAB.S1186
