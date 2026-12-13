/-!
# Code of Civil Procedure § 486.030

Status: **passed**

## The law

Stats. 1974, Ch. 1516. In force from between 1974-01-01 and 1976-01-01 (exact day not in files).

**P01** (a) In any case where the plaintiff has applied for a right to attach order and writ of attachment under Chapter 5 (commencing with Section 485.010), the court may in its discretion deny the application for the order and writ and issue instead a temporary protective order under this chapter if it determines that the requirements of Section 485.220 are satisfied but that the issuance of the temporary protective order instead of the right to attach order and writ would be in the interest of justice and equity to the parties, taking into account the effect on the defendant of issuing a writ of attachment ex parte, the effect on the plaintiff of issuing
the temporary protective order instead of the writ, and other factors that bear on equity and justice under the circumstances of the particular case.

**P02** (b) If the court issues a temporary protective order under this section, the plaintiff’s application for a right to attach order and writ shall be treated as an application for a right to attach order and writ under Article 1 (commencing with Section 484.010) of Chapter 4 and the plaintiff shall comply with the requirements of service provided in Section 484.040.
-/

/-!
## Choices made where the text is open

- "Interest of justice and equity" is a discretionary judgment; it is taken as a single yes/no given in the facts.
- Subdivision (b) (application treated under Article 1 of Chapter 4; service under Section 484.040) is not modelled.
-/

/-!
## Points a checker marked as unclear or missing

- P02's consequences aren't modeled. Once a TPO issues, the application is treated as a Chapter 4 Article 1 application and the plaintiff must serve under 484.040. No function exposes these consequences.
-/

namespace CaliforniaLaw.CCP.S486_030

/-- Facts about a plaintiff's application for a right to attach order and writ. -/
structure Case where
  /-- The plaintiff has applied for a right to attach order and writ of attachment under Chapter 5 (commencing with Section 485.010) (P01). -/
  appliedForRightToAttach : Bool := false
  /-- The court determines the requirements of Section 485.220 are satisfied (a single yes/no; decided under that other section) (P01). -/
  requirements485_220Satisfied : Bool := false
  /-- The court determines that issuing a TPO instead of the order and writ would be in the interest of
  justice and equity to the parties, considering the effect on the defendant of an ex parte writ, the effect
  on the plaintiff of a TPO instead, and other factors (a single yes/no left to the court) (P01). -/
  tpoInInterestOfJustice : Bool := false
  deriving DecidableEq, Repr

/-- True if the court is permitted, in its discretion, to deny the application and instead issue a
temporary protective order under this section (P01). It does NOT say the court must; it does NOT cover
service requirements in subdivision (b). -/
-- "the court may in its discretion deny the application for the order and writ and issue instead a
-- temporary protective order under this chapter if it determines that the requirements of Section
-- 485.220 are satisfied but that the issuance of the temporary protective order instead of the right to
-- attach order and writ would be in the interest of justice and equity to the parties"
-- All three conditions are required ("but" is read as "and").
def mayIssueTpoInstead (c : Case) : Bool :=
  c.appliedForRightToAttach && c.requirements485_220Satisfied && c.tpoInInterestOfJustice

#guard mayIssueTpoInstead { appliedForRightToAttach := true, requirements485_220Satisfied := true, tpoInInterestOfJustice := true } = true
#guard mayIssueTpoInstead { appliedForRightToAttach := false, requirements485_220Satisfied := true, tpoInInterestOfJustice := true } = false
#guard mayIssueTpoInstead { appliedForRightToAttach := true, requirements485_220Satisfied := false, tpoInInterestOfJustice := true } = false
#guard mayIssueTpoInstead { appliedForRightToAttach := true, requirements485_220Satisfied := true, tpoInInterestOfJustice := false } = false
#guard mayIssueTpoInstead {} = false
#guard mayIssueTpoInstead { requirements485_220Satisfied := true, tpoInInterestOfJustice := true } = false
#guard mayIssueTpoInstead { appliedForRightToAttach := true } = false
#guard mayIssueTpoInstead { appliedForRightToAttach := true, tpoInInterestOfJustice := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all three conditions (P01): applied under ch. 5, 485.220 satisfied, and TPO in interest of justice
#guard (mayIssueTpoInstead {appliedForRightToAttach := true, requirements485_220Satisfied := true, tpoInInterestOfJustice := true} == true)

-- no application (P01): requires the plaintiff to have applied under Chapter 5
#guard (mayIssueTpoInstead {appliedForRightToAttach := false, requirements485_220Satisfied := true, tpoInInterestOfJustice := true} == false)

-- 485.220 not satisfied (P01): court must determine 485.220 requirements are satisfied
#guard (mayIssueTpoInstead {appliedForRightToAttach := true, requirements485_220Satisfied := false, tpoInInterestOfJustice := true} == false)

-- not in interest of justice (P01): court must determine TPO is in interest of justice and equity
#guard (mayIssueTpoInstead {appliedForRightToAttach := true, requirements485_220Satisfied := true, tpoInInterestOfJustice := false} == false)

-- nothing (P01): no conditions met
#guard (mayIssueTpoInstead {} == false)

-- only applied (P01): missing both determinations
#guard (mayIssueTpoInstead {appliedForRightToAttach := true} == false)

-- only 485.220 (P01): missing application and justice determination
#guard (mayIssueTpoInstead {requirements485_220Satisfied := true} == false)

-- only interest of justice (P01): missing application and 485.220
#guard (mayIssueTpoInstead {tpoInInterestOfJustice := true} == false)

-- determinations without application (P01): no Chapter 5 application, so nothing to deny
#guard (!(mayIssueTpoInstead {requirements485_220Satisfied := true, tpoInInterestOfJustice := true}))

-- application plus justice, no 485.220 (P01): 485.220 requirements must be satisfied
#guard (!(mayIssueTpoInstead {appliedForRightToAttach := true, tpoInInterestOfJustice := true}))

-- application plus 485.220 only (P01): interest of justice determination needed
#guard (!(mayIssueTpoInstead {appliedForRightToAttach := true, requirements485_220Satisfied := true}))

-- full case vs dropping justice (P01): justice determination is the deciding factor
#guard (mayIssueTpoInstead {appliedForRightToAttach := true, requirements485_220Satisfied := true, tpoInInterestOfJustice := true} && !(mayIssueTpoInstead {appliedForRightToAttach := true, requirements485_220Satisfied := true, tpoInInterestOfJustice := false}))

end CaliforniaLaw.CCP.S486_030
