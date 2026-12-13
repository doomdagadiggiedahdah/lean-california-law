/-!
# Labor Code § 1175

Status: **passed**

## The law

Stats. 1979, Ch. 373. In force from between 1979-01-01 and 1981-01-01 (exact day not in files).

**P01** Any person, or officer or agent thereof, is guilty of a misdemeanor who:

**P02** (a) Neglects or refuses to furnish the information requested under the provisions of Section 1174.

**P03** (b) Refuses access to his place of business or employment to any member of the commission or employee of the Division of Labor Standards Enforcement when administering or enforcing this chapter.

**P04** (c) Hinders such member, or employee in securing information authorized by Section 1174.

**P05** (d) Fails to keep any of the records required by Section 1174.
-/

/-!
## Choices made where the text is open

- Subdivision (c) hinders "such member, or employee": read as a member of the commission or a Division employee, as the header's flag implies. It is not tied to administering or enforcing the chapter, unlike (b).
- The content of Section 1174 (what information and records are required) is not in the file; the header flags are taken as given.
-/

namespace CaliforniaLaw.LAB.S1175

/-- The conduct of a person (or officer or agent of a person). -/
structure Case where
  /-- True if information was requested under Section 1174 (P02). -/
  infoRequestedUnder1174 : Bool := false
  /-- True if the person neglects or refuses to furnish that information (P02). -/
  neglectedOrRefusedInfo : Bool := false
  /-- True if the person refused access to their place of business or employment (P03). -/
  refusedAccess : Bool := false
  /-- True if the one denied access is a member of the commission or an employee of the Division of Labor Standards Enforcement (P03). -/
  accessSeekerIsMemberOrDLSEEmployee : Bool := false
  /-- True if that member/employee was administering or enforcing this chapter (P03). -/
  whileAdministeringOrEnforcing : Bool := false
  /-- True if the person hindered such a member or employee in securing information authorized by Section 1174 (P04). -/
  hinderedSecuringInfo : Bool := false
  /-- True if the person failed to keep any of the records required by Section 1174 (P05). -/
  failedToKeepRequiredRecords : Bool := false
  deriving DecidableEq, Repr

/-- True if the person is guilty of a misdemeanor under any of P02-P05. Does NOT cover the punishment. -/
/- "Any person, or officer or agent thereof, is guilty of a misdemeanor who:
   (a) Neglects or refuses to furnish the information requested under the provisions of Section 1174.
   (b) Refuses access to his place of business or employment to any member of the commission or
   employee of the Division of Labor Standards Enforcement when administering or enforcing this chapter.
   (c) Hinders such member, or employee in securing information authorized by Section 1174.
   (d) Fails to keep any of the records required by Section 1174." -/
def guiltyOfMisdemeanor (c : Case) : Bool :=
  (c.infoRequestedUnder1174 && c.neglectedOrRefusedInfo) ||
  (c.refusedAccess && c.accessSeekerIsMemberOrDLSEEmployee && c.whileAdministeringOrEnforcing) ||
  c.hinderedSecuringInfo ||
  c.failedToKeepRequiredRecords

-- Tests
#guard guiltyOfMisdemeanor ({} : Case) == false
#guard guiltyOfMisdemeanor ({ infoRequestedUnder1174 := true, neglectedOrRefusedInfo := true } : Case) == true
#guard guiltyOfMisdemeanor ({ infoRequestedUnder1174 := false, neglectedOrRefusedInfo := true } : Case) == false
#guard guiltyOfMisdemeanor ({ infoRequestedUnder1174 := true, neglectedOrRefusedInfo := false } : Case) == false
#guard guiltyOfMisdemeanor ({ refusedAccess := true, accessSeekerIsMemberOrDLSEEmployee := true, whileAdministeringOrEnforcing := true } : Case) == true
#guard guiltyOfMisdemeanor ({ refusedAccess := true, accessSeekerIsMemberOrDLSEEmployee := false, whileAdministeringOrEnforcing := true } : Case) == false
#guard guiltyOfMisdemeanor ({ refusedAccess := true, accessSeekerIsMemberOrDLSEEmployee := true, whileAdministeringOrEnforcing := false } : Case) == false
#guard guiltyOfMisdemeanor ({ refusedAccess := false, accessSeekerIsMemberOrDLSEEmployee := true, whileAdministeringOrEnforcing := true } : Case) == false
#guard guiltyOfMisdemeanor ({ hinderedSecuringInfo := true } : Case) == true
#guard guiltyOfMisdemeanor ({ failedToKeepRequiredRecords := true } : Case) == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nothing (P01): no listed act
#guard (guiltyOfMisdemeanor {} == false)

-- requested and refused info (P02): (a)
#guard (guiltyOfMisdemeanor {infoRequestedUnder1174 := true, neglectedOrRefusedInfo := true} == true)

-- neglected but not requested (P02): info must be requested under 1174
#guard (guiltyOfMisdemeanor {infoRequestedUnder1174 := false, neglectedOrRefusedInfo := true} == false)

-- requested, furnished (P02): no neglect or refusal
#guard (guiltyOfMisdemeanor {infoRequestedUnder1174 := true} == false)

-- refused access to DLSE employee enforcing (P03): (b)
#guard (guiltyOfMisdemeanor {refusedAccess := true, accessSeekerIsMemberOrDLSEEmployee := true, whileAdministeringOrEnforcing := true} == true)

-- refused access, not administering (P03): must be administering or enforcing
#guard (guiltyOfMisdemeanor {refusedAccess := true, accessSeekerIsMemberOrDLSEEmployee := true, whileAdministeringOrEnforcing := false} == false)

-- refused access to non-member (P03): must be member or DLSE employee
#guard (guiltyOfMisdemeanor {refusedAccess := true, accessSeekerIsMemberOrDLSEEmployee := false, whileAdministeringOrEnforcing := true} == false)

-- member enforcing, no refusal (P03): access not refused
#guard (guiltyOfMisdemeanor {accessSeekerIsMemberOrDLSEEmployee := true, whileAdministeringOrEnforcing := true} == false)

-- refused access only (P03): other elements missing
#guard (guiltyOfMisdemeanor {refusedAccess := true} == false)

-- hindered (P04): (c)
#guard (guiltyOfMisdemeanor {hinderedSecuringInfo := true} == true)

-- failed to keep records (P05): (d)
#guard (guiltyOfMisdemeanor {failedToKeepRequiredRecords := true} == true)

-- refused info and failed records (P02 P05): any one suffices
#guard (guiltyOfMisdemeanor {infoRequestedUnder1174 := true, neglectedOrRefusedInfo := true, failedToKeepRequiredRecords := true} == true)

end CaliforniaLaw.LAB.S1175
