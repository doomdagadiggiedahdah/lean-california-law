/-!
# Business and Professions Code § 17095

Status: **passed**

## The law

Stats. 1941, Ch. 526. In force from between 1941-01-01 and 1943-01-01 (exact day not in files).

**P01** Any person, who, either as director, officer or agent of any firm or corporation or as agent of any person, violating the provisions of this chapter, assists or aids, directly or indirectly, in such violation is responsible therefor equally with the person, firm or corporation for which he acts.
-/

/-!
## Choices made where the text is open

- P01 "violating the provisions of this chapter" could modify the individual rather than the firm/corporation/person; I read it as describing the principal who violates (matching the header field principalViolatedChapter).
- P01 "he acts": whether the individual must be acting within the scope of agency when aiding is not modelled; the header has no such fact. If it matters, a fact may be missing.
-/

/-!
## Points a checker marked as unclear or missing

- 'violating the provisions of this chapter' could describe the principal (the code's reading) or the person who aids. Either way the aid must be 'in such violation', so the outcomes rarely differ.
-/

namespace CaliforniaLaw.BPC.S17095

/-- Role of the person who may have assisted a violation (P01). -/
inductive Role where
  /-- Director, officer or agent of a firm or corporation. -/
  | directorOfficerOrAgentOfFirm
  /-- Agent of a person. -/
  | agentOfPerson
  /-- Any other role. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about a person who assists a violation of this chapter (P01). -/
structure Case where
  /-- The person's role relative to the violator (P01). -/
  role : Role := Role.other
  /-- The firm, corporation or person for whom the individual acts violated this chapter (P01). -/
  principalViolatedChapter : Bool := false
  /-- The individual assisted or aided in the violation, directly or indirectly (P01). -/
  assistedOrAided : Bool := false
  deriving DecidableEq, Repr

def roleCovered (r : Role) : Bool :=
  match r with
  | Role.directorOfficerOrAgentOfFirm => true
  | Role.agentOfPerson => true
  | Role.other => false

/-- True if the individual is responsible for the violation equally with the firm, corporation or person for which they act (P01). Does not cover the penalty itself. -/
-- P01: "Any person, who, either as director, officer or agent of any firm or corporation or
-- as agent of any person, violating the provisions of this chapter, assists or aids,
-- directly or indirectly, in such violation is responsible therefor equally with the
-- person, firm or corporation for which he acts."
-- Reading: "violating" describes the principal (firm, corporation or person).
def equallyResponsible (c : Case) : Bool :=
  roleCovered c.role && c.principalViolatedChapter && c.assistedOrAided

#guard equallyResponsible { role := Role.directorOfficerOrAgentOfFirm, principalViolatedChapter := true, assistedOrAided := true } == true
#guard equallyResponsible { role := Role.agentOfPerson, principalViolatedChapter := true, assistedOrAided := true } == true
#guard equallyResponsible { role := Role.other, principalViolatedChapter := true, assistedOrAided := true } == false
#guard equallyResponsible { role := Role.agentOfPerson, principalViolatedChapter := false, assistedOrAided := true } == false
#guard equallyResponsible { role := Role.agentOfPerson, principalViolatedChapter := true, assistedOrAided := false } == false
#guard equallyResponsible { role := Role.directorOfficerOrAgentOfFirm, principalViolatedChapter := false, assistedOrAided := false } == false
#guard equallyResponsible {} == false
#guard equallyResponsible { role := Role.directorOfficerOrAgentOfFirm, principalViolatedChapter := true, assistedOrAided := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- officer aids violation (P01): director/officer/agent of firm assisting
#guard (equallyResponsible {role := Role.directorOfficerOrAgentOfFirm, principalViolatedChapter := true, assistedOrAided := true} == true)

-- agent of person aids (P01): agent of any person
#guard (equallyResponsible {role := Role.agentOfPerson, principalViolatedChapter := true, assistedOrAided := true} == true)

-- other role aids (P01): role not covered
#guard (equallyResponsible {role := Role.other, principalViolatedChapter := true, assistedOrAided := true} == false)

-- officer did not aid (P01): must assist or aid
#guard (equallyResponsible {role := Role.directorOfficerOrAgentOfFirm, principalViolatedChapter := true, assistedOrAided := false} == false)

-- agent did not aid (P01): must assist or aid
#guard (equallyResponsible {role := Role.agentOfPerson, principalViolatedChapter := true, assistedOrAided := false} == false)

-- no violation by principal officer (P01): principal must violate
#guard (equallyResponsible {role := Role.directorOfficerOrAgentOfFirm, principalViolatedChapter := false, assistedOrAided := true} == false)

-- no violation by principal agent (P01): principal must violate
#guard (equallyResponsible {role := Role.agentOfPerson, principalViolatedChapter := false, assistedOrAided := true} == false)

-- other no violation (P01): neither
#guard (equallyResponsible {role := Role.other, principalViolatedChapter := false, assistedOrAided := true} == false)

-- other did not aid (P01): neither
#guard (equallyResponsible {role := Role.other, principalViolatedChapter := true, assistedOrAided := false} == false)

-- officer nothing (P01): no violation, no aid
#guard (equallyResponsible {role := Role.directorOfficerOrAgentOfFirm} == false)

-- agent nothing (P01): no violation, no aid
#guard (equallyResponsible {role := Role.agentOfPerson} == false)

-- all default (P01): nothing met
#guard (equallyResponsible {} == false)

end CaliforniaLaw.BPC.S17095
