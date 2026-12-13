/-!
# Civil Code § 1941.7

Status: **passed**

## The law

Stats. 2015, Ch. 720, Sec. 1 (SB 655, 2015-16 session). In force from 2016-01-01.

**P01** (a) An obligation shall not arise under Section 1941 or 1942 to repair a dilapidation relating to the presence of mold pursuant to paragraph (13) of subdivision (a) of Section 17920.3 of the Health and Safety Code until the lessor has notice of the dilapidation or if the tenant is in violation of Section 1941.2.

**P02** (b) A landlord may enter a dwelling unit to repair a dilapidation relating to the
presence of mold pursuant to paragraph (13) of subdivision (a) of Section 17920.3 of the Health and Safety Code provided the landlord complies with the provisions of Section 1954.
-/

/-!
## Choices made where the text is open

- In (a), "until the lessor has notice ... or if the tenant is in violation of Section 1941.2": does a tenant violation block the obligation (what I used), or does it make the obligation arise even without notice (the literal "until A or B" reading)? Unclear.
- For a non-mold dilapidation I return true (this section does not bar it). Is that the right output?
- Can the landlord enter for mold repair before the repair obligation arises (no notice yet)? I allowed it, since (b) only requires compliance with Section 1954.
- What either function should return when the dilapidation is not a mold dilapidation (`isMoldDilapidation := false`); the section covers only mold.
-/

/-!
## Points a checker marked as unclear or missing

- P01 'until the lessor has notice ... or if the tenant is in violation of Section 1941.2' is read as two separate bars (no notice -> none; tenant violation -> none). The code requires notice AND no violation, which matches that reading.
- for a non-mold dilapidation, repairObligationArises returns true and landlordMayEnter returns false. The section is silent on both; the docstrings say these cases are outside the section's scope, so neither result decides anything the text speaks to.
-/

namespace CaliforniaLaw.CIV.S1941_7

/-- One mold dilapidation in a rental. -/
structure Case where
  /-- The dilapidation relates to the presence of mold under Health & Safety Code 17920.3(a)(13) (P01, P02). -/
  isMoldDilapidation : Bool := true
  /-- The lessor has notice of the dilapidation (P01). -/
  lessorHasNotice : Bool := false
  /-- The tenant is in violation of Civil Code 1941.2 (P01). -/
  tenantViolatesSection1941_2 : Bool := false
  /-- The landlord complies with Section 1954 (entry rules) (P02). -/
  landlordComplies1954 : Bool := false
  deriving DecidableEq, Repr

/-- Whether an obligation to repair the mold dilapidation arises under Civil Code 1941 or 1942 (P01). Does NOT cover other non-mold repair duties or the tenant's remedies. -/
-- "An obligation shall not arise under Section 1941 or 1942 to repair a dilapidation relating to
-- the presence of mold ... until the lessor has notice of the dilapidation or if the tenant is in
-- violation of Section 1941.2."
-- Reading: no obligation until notice, and none while the tenant is in violation of 1941.2.
-- For a non-mold dilapidation this section imposes no bar, so it returns true there.
def repairObligationArises (c : Case) : Bool :=
  !c.isMoldDilapidation || (c.lessorHasNotice && !c.tenantViolatesSection1941_2)

/-- Whether the landlord may enter the dwelling unit to repair the mold dilapidation (P02). Does NOT cover other reasons for entry. -/
-- "A landlord may enter a dwelling unit to repair a dilapidation relating to the presence of mold
-- ... provided the landlord complies with the provisions of Section 1954."
def landlordMayEnter (c : Case) : Bool :=
  c.isMoldDilapidation && c.landlordComplies1954

#guard repairObligationArises ({ lessorHasNotice := true } : Case) == true
#guard repairObligationArises ({ lessorHasNotice := false } : Case) == false
#guard repairObligationArises ({ lessorHasNotice := true, tenantViolatesSection1941_2 := true } : Case) == false
#guard repairObligationArises ({ lessorHasNotice := false, tenantViolatesSection1941_2 := true } : Case) == false
#guard repairObligationArises ({ isMoldDilapidation := false } : Case) == true
#guard repairObligationArises ({} : Case) == false
#guard landlordMayEnter ({ landlordComplies1954 := true } : Case) == true
#guard landlordMayEnter ({ landlordComplies1954 := false } : Case) == false
#guard landlordMayEnter ({ isMoldDilapidation := false, landlordComplies1954 := true } : Case) == false
#guard landlordMayEnter ({ lessorHasNotice := true, landlordComplies1954 := true } : Case) == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no notice, no violation (P01): no obligation until lessor has notice
#guard (repairObligationArises {lessorHasNotice := false, tenantViolatesSection1941_2 := false} == false)

-- notice, no violation (P01): notice given and tenant not in violation
#guard (repairObligationArises {lessorHasNotice := true, tenantViolatesSection1941_2 := false} == true)

-- notice, tenant violates 1941.2 (P01): no obligation if tenant violates 1941.2
#guard (repairObligationArises {lessorHasNotice := true, tenantViolatesSection1941_2 := true} == false)

-- no notice, tenant violates (P01): both bars apply
#guard (repairObligationArises {lessorHasNotice := false, tenantViolatesSection1941_2 := true} == false)

-- notice, no violation, no 1954 compliance (P01 P02): entry rules do not affect when the obligation arises
#guard (repairObligationArises {lessorHasNotice := true, tenantViolatesSection1941_2 := false, landlordComplies1954 := false} == true)

-- all flags true (P01): tenant violation bars obligation
#guard (repairObligationArises {lessorHasNotice := true, tenantViolatesSection1941_2 := true, landlordComplies1954 := true} == false)

-- entry with 1954 compliance (P02): may enter provided complies with 1954
#guard (landlordMayEnter {landlordComplies1954 := true, lessorHasNotice := true} == true)

-- entry without 1954 compliance (P02): proviso not met
#guard (landlordMayEnter {landlordComplies1954 := false, lessorHasNotice := true} == false)

-- entry compliant, no notice (P02): P02 only requires compliance with 1954
#guard (landlordMayEnter {landlordComplies1954 := true, lessorHasNotice := false} == true)

-- entry compliant, tenant violates (P02): P02 only requires compliance with 1954
#guard (landlordMayEnter {landlordComplies1954 := true, tenantViolatesSection1941_2 := true} == true)

-- entry not compliant, tenant violates (P02): proviso not met
#guard (landlordMayEnter {landlordComplies1954 := false, tenantViolatesSection1941_2 := true, lessorHasNotice := true} == false)

-- entry defaults (P02): no compliance with 1954 by default
#guard (landlordMayEnter {} == false)

end CaliforniaLaw.CIV.S1941_7
