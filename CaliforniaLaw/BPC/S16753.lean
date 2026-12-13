/-!
# Business and Professions Code § 16753

Status: **passed**

## The law

Stats. 1977, Ch. 540. In force from between 1977-01-01 and 1979-01-01 (exact day not in files).

**P01** Every foreign corporation or association, exercising any of the powers, franchises or functions of a corporation in this state, which violates this chapter, is subject to revocation of those powers, franchises or functions and upon such revocation is prohibited from doing any business in this state.

**P02** The Attorney General, or a district attorney of a county where the offense or any part thereof is committed, may enforce this provision by bringing proper proceedings by injunction or otherwise.

**P03** Upon receipt of a certified copy of the judgment and decree of any court of competent jurisdiction finding any foreign corporation or association guilty of violating this chapter and ordering a revocation of its powers, franchises or functions of a corporation in this state, the Secretary of State shall revoke the license of any such corporation or association heretofore authorized to do business in this state.
-/

/-!
## Choices made where the text is open

- P01: "which violates this chapter" is read as attaching to the corporation (foreign, exercising corporate powers, and violating). The text does not say whether a court finding is needed before it is "subject to" revocation. I did not require one.
- P01 also says that after revocation the corporation is prohibited from doing business in this state. The header has no fact for whether revocation has occurred, so this is not modelled.
- P02: enforcerMayProceed depends only on who the enforcer is. It does not check that a violation exists. A person may want to decide whether it should.
- P03: "heretofore authorized to do business" is read as holding a license now. "Any such corporation" is read as the corporation named in the judgment. A person may want to confirm the latter.
- Whether enforcerMayProceed depends on whether a violation actually exists (violatesChapter false) or only on who the enforcer is.
- Secretary of State duty when isForeign is false but a court order and certified copy exist.
-/

/-!
## Points a checker marked as unclear or missing

- courtOrderedRevocation folds three things into one Bool: the court's competent jurisdiction, the guilty finding, and the revocation order. A judgment from a court without competent jurisdiction can only be expressed by setting that Bool to false.
- P01's rule that, after revocation, the entity is prohibited from doing any business in the state is not modeled. No function answers whether the entity may do business.
-/

namespace CaliforniaLaw.BPC.S16753

/-- Who is bringing proceedings. -/
inductive Enforcer where
  /-- The Attorney General. P02 -/
  | attorneyGeneral
  /-- A district attorney of a county where the offense or any part of it was committed. P02 -/
  | districtAttorneyOfCountyOfOffense
  /-- A district attorney of some other county. P02 -/
  | districtAttorneyOtherCounty
  /-- Anyone else. P02 -/
  | other
  deriving DecidableEq, Repr

/-- Facts about a foreign corporation or association. -/
structure Case where
  /-- True if it is a foreign corporation or association. P01 -/
  isForeign : Bool := true
  /-- True if it is exercising any powers, franchises or functions of a corporation in California. P01 -/
  exercisingCorporatePowersInState : Bool := false
  /-- True if it violates this chapter. P01 -/
  violatesChapter : Bool := false
  /-- True if a court of competent jurisdiction has found it guilty of violating this chapter and ordered revocation of its powers, franchises or functions in California. P03 -/
  courtOrderedRevocation : Bool := false
  /-- True if the Secretary of State has received a certified copy of that judgment and decree. P03 -/
  certifiedCopyReceived : Bool := false
  /-- True if it was authorized to do business in California (holds a license). P03 -/
  holdsLicense : Bool := false
  /-- Who is bringing enforcement proceedings, if any are asked about. P02 -/
  enforcer : Enforcer := Enforcer.other
  deriving DecidableEq, Repr

/-- Whether the corporation is subject to revocation of its powers, franchises or functions (P01). Does NOT cover whether revocation has occurred. -/
/- "Every foreign corporation or association, exercising any of the powers, franchises or
   functions of a corporation in this state, which violates this chapter, is subject to
   revocation of those powers, franchises or functions ..." -/
def subjectToRevocation (c : Case) : Bool :=
  c.isForeign && c.exercisingCorporatePowersInState && c.violatesChapter

/-- Whether the Secretary of State must revoke the corporation's license (P03). -/
/- "Upon receipt of a certified copy of the judgment and decree of any court of competent
   jurisdiction finding any foreign corporation or association guilty of violating this chapter
   and ordering a revocation ..., the Secretary of State shall revoke the license of any such
   corporation or association heretofore authorized to do business in this state." -/
def secretaryMustRevokeLicense (c : Case) : Bool :=
  c.isForeign && c.courtOrderedRevocation && c.certifiedCopyReceived && c.holdsLicense

/-- Whether the given enforcer may bring injunction or other proceedings to enforce (P02). -/
/- "The Attorney General, or a district attorney of a county where the offense or any part
   thereof is committed, may enforce this provision by bringing proper proceedings by
   injunction or otherwise." -/
def enforcerMayProceed (c : Case) : Bool :=
  match c.enforcer with
  | Enforcer.attorneyGeneral => true
  | Enforcer.districtAttorneyOfCountyOfOffense => true
  | Enforcer.districtAttorneyOtherCounty => false
  | Enforcer.other => false

#guard subjectToRevocation { exercisingCorporatePowersInState := true, violatesChapter := true } == true
#guard subjectToRevocation { exercisingCorporatePowersInState := true, violatesChapter := false } == false
#guard subjectToRevocation { exercisingCorporatePowersInState := false, violatesChapter := true } == false
#guard subjectToRevocation { isForeign := false, exercisingCorporatePowersInState := true, violatesChapter := true } == false
#guard secretaryMustRevokeLicense { courtOrderedRevocation := true, certifiedCopyReceived := true, holdsLicense := true } == true
#guard secretaryMustRevokeLicense { courtOrderedRevocation := true, certifiedCopyReceived := false, holdsLicense := true } == false
#guard secretaryMustRevokeLicense { courtOrderedRevocation := true, certifiedCopyReceived := true, holdsLicense := false } == false
#guard secretaryMustRevokeLicense { courtOrderedRevocation := false, certifiedCopyReceived := true, holdsLicense := true } == false
#guard enforcerMayProceed { enforcer := .attorneyGeneral } == true
#guard enforcerMayProceed { enforcer := .districtAttorneyOfCountyOfOffense } == true
#guard enforcerMayProceed { enforcer := .districtAttorneyOtherCounty } == false
#guard enforcerMayProceed { enforcer := .other } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- foreign, exercising, violates (P01): all conditions met
#guard (subjectToRevocation {isForeign := true, exercisingCorporatePowersInState := true, violatesChapter := true} == true)

-- no violation (P01): must violate chapter
#guard (subjectToRevocation {isForeign := true, exercisingCorporatePowersInState := true, violatesChapter := false} == false)

-- not exercising powers in state (P01): must exercise powers in state
#guard (subjectToRevocation {isForeign := true, exercisingCorporatePowersInState := false, violatesChapter := true} == false)

-- domestic corporation (P01): only foreign corporations
#guard (subjectToRevocation {isForeign := false, exercisingCorporatePowersInState := true, violatesChapter := true} == false)

-- secretary: order, copy, license (P03): all conditions
#guard (secretaryMustRevokeLicense {isForeign := true, violatesChapter := true, exercisingCorporatePowersInState := true, courtOrderedRevocation := true, certifiedCopyReceived := true, holdsLicense := true} == true)

-- secretary: no certified copy (P03): upon receipt of certified copy
#guard (secretaryMustRevokeLicense {isForeign := true, violatesChapter := true, exercisingCorporatePowersInState := true, courtOrderedRevocation := true, certifiedCopyReceived := false, holdsLicense := true} == false)

-- secretary: no court order (P03): needs judgment ordering revocation
#guard (secretaryMustRevokeLicense {isForeign := true, violatesChapter := true, exercisingCorporatePowersInState := true, courtOrderedRevocation := false, certifiedCopyReceived := true, holdsLicense := true} == false)

-- secretary: no license (P03): no license to revoke
#guard (secretaryMustRevokeLicense {isForeign := true, violatesChapter := true, exercisingCorporatePowersInState := true, courtOrderedRevocation := true, certifiedCopyReceived := true, holdsLicense := false} == false)

-- Attorney General enforces (P02): AG named
#guard (enforcerMayProceed {isForeign := true, exercisingCorporatePowersInState := true, violatesChapter := true, enforcer := Enforcer.attorneyGeneral} == true)

-- DA of county of offense (P02): DA where offense committed
#guard (enforcerMayProceed {isForeign := true, exercisingCorporatePowersInState := true, violatesChapter := true, enforcer := Enforcer.districtAttorneyOfCountyOfOffense} == true)

-- DA of other county (P02): not the county of offense
#guard (enforcerMayProceed {isForeign := true, exercisingCorporatePowersInState := true, violatesChapter := true, enforcer := Enforcer.districtAttorneyOtherCounty} == false)

-- other enforcer (P02): not named
#guard (enforcerMayProceed {isForeign := true, exercisingCorporatePowersInState := true, violatesChapter := true, enforcer := Enforcer.other} == false)

-- subject to revocation with all secretary facts (P01 P03): P01 conditions met
#guard (subjectToRevocation {isForeign := true, exercisingCorporatePowersInState := true, violatesChapter := true, courtOrderedRevocation := true, certifiedCopyReceived := true, holdsLicense := true} == true)

end CaliforniaLaw.BPC.S16753
