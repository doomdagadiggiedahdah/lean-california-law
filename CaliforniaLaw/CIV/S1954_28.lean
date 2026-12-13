/-!
# Civil Code § 1954.28

Status: **passed**

## The law

Stats. 1987, Ch. 824, Sec. 2. In force from between 1987-01-01 and 1989-01-01 (exact day not in files).

**P01** Nothing in this chapter limits or affects public entities with respect to any of the following:

**P02** (a) The Eminent Domain Law, Title 7 (commencing with Section 1230.10) of Part 3 of the Code of Civil Procedure.

**P03** (b) Abatement of nuisances.

**P04** However, except as to conditions expressly defined as nuisances by statute, authority to abate or bring actions to abate nuisances shall not be used to circumvent the limitations of this chapter with respect to conditions not manifesting the quantum
and character of unreasonableness and injuriousness to constitute a nuisance under law.

**P05** (c) The Airport Approaches Zoning Law, Article 6.5 (commencing with Section 50485) of Chapter 2 of Part 1 of Division 1 of Title 5 of the Government Code.

**P06** (d) Any contract or agreement by which an owner agrees with a public entity to offer any real property for rent at a stipulated or maximum price or under a specified formula for ascertaining a stipulated or maximum price, in consideration for a direct financial contribution; any written contract between a redevelopment agency and an owner or developer of commercial real property within a redevelopment project area; or any written development agreement entered into pursuant to Article 2.5 (commencing with Section 65864) of Chapter 4 of Division 1 of Title 7 of the Government Code.

**P07** Any contract or agreement specified in this subdivision is not
enforceable against an owner who became an owner (1) without actual knowledge of the contract or agreement, and (2) more than 30 days prior to the recording with the county recorder of a written memorandum of the contract or agreement specifically describing its terms and identifying the real property and the owner.

**P08** The county recorder shall index these memorandums in the grantor-grantee index.

**P09** (e) Article 2 (commencing with Section 5020) of Chapter 1 of Division 5 of the Public Resources Code, relating to historical resources.

**P10** (f) The Subdivision Map Act, Division 2 (commencing with Section 66410) of Title 7 of the Government Code.

**P11** (g) Any contract or agreement entered into by a public entity relating to the transfer, lease, or license of commercial real property owned or leased by that public entity, except any
requirement enacted pursuant to Section 1954.31.
-/

/-!
## Choices made where the text is open

- Unenforceability (P07) needs both "without actual knowledge" and "more than 30 days before recording". I read "more than 30 days" as strictly greater than 30, so exactly 30 days is still enforceable. Confirm.
- P07 says "any contract or agreement specified in this subdivision". I applied it to all three kinds of contract in (d), not only the rent-cap kind. Confirm.
- Knowledge is tested when the owner became owner, not at any later time.
- P04: the nuisance anti-circumvention limit turns on whether a condition is really a nuisance. That is for a court and is not modelled.
- A subdivision (d) contract whose memorandum was never recorded, against an owner without actual knowledge: the exception requires becoming owner "more than 30 days prior to the recording", and it is unclear whether that is satisfied (or can be) when no recording has occurred.
-/

/-!
## Points a checker marked as unclear or missing

- P07 when no memorandum was ever recorded. Condition (2) ('more than 30 days prior to the recording') presupposes a recording. The code holds the contract enforceable against an owner without knowledge when nothing was recorded. The notice purpose could support the opposite reading, but the literal text does support the code's choice.
-/

namespace CaliforniaLaw.CIV.S1954_28

/-- The facts about a contract and the current owner. -/
structure Case where
  /-- The contract is one described in subdivision (d): an owner-public entity rent-cap agreement for a direct financial contribution, a written redevelopment agency contract with an owner or developer of commercial property in a project area, or a written development agreement under Gov. Code 65864 et seq. (P06). -/
  isSubdivisionDContract : Bool := false
  /-- The current owner had actual knowledge of the contract when becoming owner (P07). -/
  ownerHadActualKnowledge : Bool := false
  /-- A written memorandum describing the terms and identifying the property and owner was recorded with the county recorder (P07). -/
  memorandumRecorded : Bool := false
  /-- Days by which the owner's becoming owner preceded the recording of the memorandum. 0 if not earlier or not recorded (P07). -/
  daysOwnershipBeforeRecording : Nat := 0
  deriving DecidableEq, Repr

/-- True if the subdivision (d) contract can be enforced against this owner. It is not enforceable against an owner who became owner without actual knowledge and more than 30 days before the memorandum was recorded. If the contract is not a subdivision (d) contract, return false (not covered here). Does NOT cover other subdivisions or nuisance and eminent domain powers. -/
-- "Any contract or agreement specified in this subdivision is not enforceable against an owner who
-- became an owner (1) without actual knowledge of the contract or agreement, and (2) more than 30
-- days prior to the recording with the county recorder of a written memorandum ..."
-- Both (1) and (2) must hold for the contract to be unenforceable. "More than 30 days" means > 30.
def enforceableAgainstOwner (c : Case) : Bool :=
  c.isSubdivisionDContract &&
    !(!c.ownerHadActualKnowledge && c.memorandumRecorded && decide (c.daysOwnershipBeforeRecording > 30))

#guard enforceableAgainstOwner {} == false
#guard enforceableAgainstOwner { isSubdivisionDContract := true } == true
#guard enforceableAgainstOwner { isSubdivisionDContract := true, memorandumRecorded := true, daysOwnershipBeforeRecording := 31 } == false
#guard enforceableAgainstOwner { isSubdivisionDContract := true, memorandumRecorded := true, daysOwnershipBeforeRecording := 30 } == true
#guard enforceableAgainstOwner { isSubdivisionDContract := true, memorandumRecorded := true, daysOwnershipBeforeRecording := 29 } == true
#guard enforceableAgainstOwner { isSubdivisionDContract := true, ownerHadActualKnowledge := true, memorandumRecorded := true, daysOwnershipBeforeRecording := 100 } == true
#guard enforceableAgainstOwner { isSubdivisionDContract := true, memorandumRecorded := false, daysOwnershipBeforeRecording := 100 } == true
#guard enforceableAgainstOwner { isSubdivisionDContract := false, memorandumRecorded := true, daysOwnershipBeforeRecording := 100 } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no knowledge, 31 days before recording (P06 P07): without knowledge and more than 30 days before recording
#guard (enforceableAgainstOwner {isSubdivisionDContract := true, ownerHadActualKnowledge := false, memorandumRecorded := true, daysOwnershipBeforeRecording := 31} == false)

-- no knowledge, exactly 30 days before recording (P06 P07): 30 days is not more than 30 days
#guard (enforceableAgainstOwner {isSubdivisionDContract := true, ownerHadActualKnowledge := false, memorandumRecorded := true, daysOwnershipBeforeRecording := 30} == true)

-- no knowledge, 29 days before recording (P06 P07): not more than 30 days
#guard (enforceableAgainstOwner {isSubdivisionDContract := true, ownerHadActualKnowledge := false, memorandumRecorded := true, daysOwnershipBeforeRecording := 29} == true)

-- no knowledge, became owner after recording (P06 P07): did not become owner more than 30 days before recording
#guard (enforceableAgainstOwner {isSubdivisionDContract := true, ownerHadActualKnowledge := false, memorandumRecorded := true, daysOwnershipBeforeRecording := 0} == true)

-- no knowledge, a year before recording (P06 P07): both conditions met
#guard (enforceableAgainstOwner {isSubdivisionDContract := true, ownerHadActualKnowledge := false, memorandumRecorded := true, daysOwnershipBeforeRecording := 365} == false)

-- knowledge, 31 days before recording (P06 P07): owner had actual knowledge, condition (1) fails
#guard (enforceableAgainstOwner {isSubdivisionDContract := true, ownerHadActualKnowledge := true, memorandumRecorded := true, daysOwnershipBeforeRecording := 31} == true)

-- knowledge, 365 days before recording (P06 P07): actual knowledge defeats the exception
#guard (enforceableAgainstOwner {isSubdivisionDContract := true, ownerHadActualKnowledge := true, memorandumRecorded := true, daysOwnershipBeforeRecording := 365} == true)

-- knowledge, memorandum never recorded (P06 P07): both conditions are needed to bar enforcement; knowledge present
#guard (enforceableAgainstOwner {isSubdivisionDContract := true, ownerHadActualKnowledge := true, memorandumRecorded := false} == true)

-- knowledge, owner after recording (P06 P07): neither condition met
#guard (enforceableAgainstOwner {isSubdivisionDContract := true, ownerHadActualKnowledge := true, memorandumRecorded := true, daysOwnershipBeforeRecording := 0} == true)

-- not a subdivision (d) contract (P06): header: false when not a subdivision (d) contract
#guard (enforceableAgainstOwner {isSubdivisionDContract := false, ownerHadActualKnowledge := true, memorandumRecorded := true, daysOwnershipBeforeRecording := 0} == false)

-- not a subdivision (d) contract, no knowledge, 31 days (P06): not covered, returns false
#guard (enforceableAgainstOwner {isSubdivisionDContract := false, ownerHadActualKnowledge := false, memorandumRecorded := true, daysOwnershipBeforeRecording := 31} == false)

-- empty case (P06): not a subdivision (d) contract
#guard (enforceableAgainstOwner {} == false)

-- no knowledge, 1 day before recording (P07): not more than 30 days
#guard (enforceableAgainstOwner {isSubdivisionDContract := true, ownerHadActualKnowledge := false, memorandumRecorded := true, daysOwnershipBeforeRecording := 1} == true)

end CaliforniaLaw.CIV.S1954_28
