/-!
# Code of Civil Procedure § 395.2

Status: **passed**

## The law

Stats. 2004, Ch. 178, Sec. 2 (SB 1746, 2003-04 session). In force from 2005-01-01.

**P01** If an unincorporated association has filed a statement with the Secretary of State pursuant to statute, designating its principal office in this state, the proper county for the trial of an action against the unincorporated association is the same as it would be if the unincorporated association were a corporation and, for the purpose of determining the proper county, the principal place of business of the unincorporated association shall be deemed to be the principal office in this state listed in the statement.
-/

/-!
## Choices made where the text is open

- When no statement is filed the section is silent; I return 0 (not proper). Confirm that 0 is the wanted answer rather than "not determined".
- The corporation venue rule is outside this section; I treat otherCorporationCounties as given input. Should the header also supply the corporation rule's own principal-place-of-business county?
-/

/-!
## Points a checker marked as unclear or missing

- P01 — the corporation venue rules come from outside this section and are taken as input (otherCorporationCounties); the principal office county is treated as the deemed principal place of business, as the text requires.
- P01 — when no statement is filed the code answers 0. The section is silent in that case, so 0 means 'not established by this section', not 'improper'.
- county names are compared as exact strings (case-sensitive), which is a representation choice.
-/

namespace CaliforniaLaw.CCP.S395_2

/-- Facts for venue in an action against an unincorporated association (P01). Counties are named by String. -/
structure Case where
  /-- The association has filed a statement with the Secretary of State designating its principal office in this state (P01). -/
  statementFiled : Bool := false
  /-- County of the principal office in this state listed in that statement (P01). Only meaningful if statementFiled. -/
  principalOfficeCounty : String := ""
  /-- Counties that would be proper for trial if the association were a corporation, other than the county of its principal place of business (the corporation rule comes from outside this section; treated as given input). -/
  otherCorporationCounties : List String := []
  /-- County in which the action is filed or proposed to be tried. -/
  filedCounty : String := ""
  deriving DecidableEq, Repr

/-- Answer 1 if filedCounty is a proper county for trial under P01, else 0. When a statement is filed, proper counties are the principal office county (deemed principal place of business) plus otherCorporationCounties. Answer 0 also when no statement was filed: this section does not say what is proper then. Does NOT cover changes of venue by the court. -/
-- "If an unincorporated association has filed a statement with the Secretary of State ...
-- designating its principal office in this state, the proper county for the trial of an action
-- against the unincorporated association is the same as it would be if the unincorporated
-- association were a corporation and, for the purpose of determining the proper county, the
-- principal place of business of the unincorporated association shall be deemed to be the
-- principal office in this state listed in the statement."
def isProperCounty (c : Case) : Nat :=
  if c.statementFiled && (c.filedCounty == c.principalOfficeCounty || c.otherCorporationCounties.contains c.filedCounty) then 1 else 0

#guard isProperCounty { statementFiled := true, principalOfficeCounty := "Alameda", filedCounty := "Alameda" } == 1
#guard isProperCounty { statementFiled := true, principalOfficeCounty := "Alameda", filedCounty := "Marin" } == 0
#guard isProperCounty { statementFiled := true, principalOfficeCounty := "Alameda", otherCorporationCounties := ["Marin"], filedCounty := "Marin" } == 1
#guard isProperCounty { statementFiled := true, principalOfficeCounty := "Alameda", otherCorporationCounties := ["Marin", "Napa"], filedCounty := "Napa" } == 1
#guard isProperCounty { statementFiled := true, principalOfficeCounty := "Alameda", otherCorporationCounties := ["Marin"], filedCounty := "Napa" } == 0
#guard isProperCounty { statementFiled := false, principalOfficeCounty := "Alameda", filedCounty := "Alameda" } == 0
#guard isProperCounty { statementFiled := false, otherCorporationCounties := ["Marin"], filedCounty := "Marin" } == 0
#guard isProperCounty { statementFiled := true, principalOfficeCounty := "Alameda", filedCounty := "alameda" } == 0
#guard isProperCounty {} == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- statement filed, tried in principal office county (P01): principal office listed in statement is deemed principal place of business
#guard (isProperCounty {statementFiled := true, principalOfficeCounty := "Alameda", filedCounty := "Alameda"} == 1)

-- statement filed, other county not in list (P01): no corporation rule makes Fresno proper
#guard (isProperCounty {statementFiled := true, principalOfficeCounty := "Alameda", filedCounty := "Fresno"} == 0)

-- statement filed, other corporation county (P01): same as if it were a corporation
#guard (isProperCounty {statementFiled := true, principalOfficeCounty := "Alameda", otherCorporationCounties := ["Fresno"], filedCounty := "Fresno"} == 1)

-- no statement, principal office county (P01): section only applies when statement filed; header says 0
#guard (isProperCounty {statementFiled := false, principalOfficeCounty := "Alameda", filedCounty := "Alameda"} == 0)

-- no statement, other corporation county (P01): no statement, section does not apply
#guard (isProperCounty {statementFiled := false, otherCorporationCounties := ["Fresno"], filedCounty := "Fresno"} == 0)

-- no statement, county in both (P01): no statement, section does not apply
#guard (isProperCounty {statementFiled := false, principalOfficeCounty := "Sacramento", otherCorporationCounties := ["Sacramento"], filedCounty := "Sacramento"} == 0)

-- statement filed, last of several other counties (P01): Kern proper under corporation rule
#guard (isProperCounty {statementFiled := true, principalOfficeCounty := "Alameda", otherCorporationCounties := ["Fresno", "Kern"], filedCounty := "Kern"} == 1)

-- statement filed, county not among several (P01): Kern is neither principal office nor other proper county
#guard (isProperCounty {statementFiled := true, principalOfficeCounty := "Alameda", otherCorporationCounties := ["Fresno"], filedCounty := "Kern"} == 0)

-- statement filed, office county also in list (P01): principal office county is proper
#guard (isProperCounty {statementFiled := true, principalOfficeCounty := "Alameda", otherCorporationCounties := ["Alameda"], filedCounty := "Alameda"} == 1)

-- statement filed, office county with other list present (P01): principal office county is proper
#guard (isProperCounty {statementFiled := true, principalOfficeCounty := "Sacramento", otherCorporationCounties := ["Yolo"], filedCounty := "Sacramento"} == 1)

-- statement filed, first other county (P01): other corporation county proper
#guard (isProperCounty {statementFiled := true, principalOfficeCounty := "Sacramento", otherCorporationCounties := ["Yolo"], filedCounty := "Yolo"} == 1)

-- statement filed, none of two others (P01): Sonoma not proper
#guard (isProperCounty {statementFiled := true, principalOfficeCounty := "Napa", otherCorporationCounties := ["Marin", "Solano"], filedCounty := "Sonoma"} == 0)

-- statement filed, second of two others (P01): Solano proper under corporation rule
#guard (isProperCounty {statementFiled := true, principalOfficeCounty := "Napa", otherCorporationCounties := ["Marin", "Solano"], filedCounty := "Solano"} == 1)

-- statement filed, different office county (P01): Orange not proper
#guard (isProperCounty {statementFiled := true, principalOfficeCounty := "Los Angeles", otherCorporationCounties := ["San Diego"], filedCounty := "Orange"} == 0)

end CaliforniaLaw.CCP.S395_2
