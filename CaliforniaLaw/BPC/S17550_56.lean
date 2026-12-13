/-!
# Business and Professions Code § 17550.56

Status: **passed**

## The law

Stats. 1994, Ch. 1123, Sec. 3 (AB 918, 1993-94 session). In force from 1995-01-01.

**P01** The operation of the Travel Consumer Restitution Corporation shall at all times be subject to the examination and review of the office of the Attorney General and its duly designated representatives.

**P02** The office of the Attorney General and its duly designated representatives may at any time investigate the affairs and examine the books, accounts, record, and files used by the corporation.

**P03** The office of the Attorney General and its duly designated representatives shall have free access to the offices, books, accounts, papers, records, files, safes, and vaults of
the corporation.
-/

/-!
## Choices made where the text is open

- P02: "duly designated" is not defined here; who may designate a representative and how is left to other law. The header flag is trusted.
- P02/P03: the lists differ slightly (books, accounts, record, files vs. offices, books, accounts, papers, records, files, safes, vaults); I treat all as one access right and the header has a single flag.
- P03: "free access" is read as no fee or consent needed; whether it overrides privilege or privacy law is for a court.
-/

namespace CaliforniaLaw.BPC.S17550_56

/-- Facts about an attempt to examine the Travel Consumer Restitution Corporation (P01-P03). -/
structure Case where
  /-- The entity to be examined is the Travel Consumer Restitution Corporation (P01). -/
  targetIsCorporation : Bool := true
  /-- The examiner is the office of the Attorney General (P02). -/
  isAttorneyGeneralOffice : Bool := false
  /-- The examiner is a duly designated representative of the office of the Attorney General (P02). -/
  isDulyDesignatedRepresentative : Bool := false
  /-- The thing sought is access to the corporation's offices, books, accounts, papers, records, files, safes or vaults, or investigation of its affairs (P02, P03). -/
  seeksAccessOrInvestigation : Bool := true
  deriving DecidableEq, Repr

/-- Whether the examiner is entitled, at any time and with free access, to investigate and examine the corporation (P01-P03). Does not cover court process or confidentiality of what is found. -/
/- P01: "The operation of the Travel Consumer Restitution Corporation shall at all times be subject to the examination
   and review of the office of the Attorney General and its duly designated representatives."
   P02: "The office of the Attorney General and its duly designated representatives may at any time investigate the
   affairs and examine the books, accounts, record, and files used by the corporation."
   P03: "...shall have free access to the offices, books, accounts, papers, records, files, safes, and vaults of the
   corporation." The examiner is the office or a representative; no time limit applies. -/
def mayExamine (c : Case) : Bool :=
  c.targetIsCorporation && (c.isAttorneyGeneralOffice || c.isDulyDesignatedRepresentative)
    && c.seeksAccessOrInvestigation

#guard mayExamine {} == false
#guard mayExamine { isAttorneyGeneralOffice := true } == true
#guard mayExamine { isDulyDesignatedRepresentative := true } == true
#guard mayExamine { isAttorneyGeneralOffice := true, isDulyDesignatedRepresentative := true } == true
#guard mayExamine { isAttorneyGeneralOffice := true, targetIsCorporation := false } == false
#guard mayExamine { isAttorneyGeneralOffice := true, seeksAccessOrInvestigation := false } == false
#guard mayExamine { isDulyDesignatedRepresentative := true, targetIsCorporation := false } == false
#guard mayExamine { targetIsCorporation := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- neither AG nor representative (P02 P03): only AG office and its representatives
#guard (mayExamine {} == false)

-- AG office (P01 P02 P03): AG may examine
#guard (mayExamine {isAttorneyGeneralOffice := true} == true)

-- designated representative (P02 P03): representatives too
#guard (mayExamine {isDulyDesignatedRepresentative := true} == true)

-- both (P02 P03): entitled
#guard (mayExamine {isAttorneyGeneralOffice := true, isDulyDesignatedRepresentative := true} == true)

-- AG, other entity (P01): only the corporation
#guard (mayExamine {targetIsCorporation := false, isAttorneyGeneralOffice := true} == false)

-- representative, other entity (P01): only the corporation
#guard (mayExamine {targetIsCorporation := false, isDulyDesignatedRepresentative := true} == false)

-- both, other entity (P01): only the corporation
#guard (mayExamine {targetIsCorporation := false, isAttorneyGeneralOffice := true, isDulyDesignatedRepresentative := true} == false)

-- nobody, other entity (P01): nothing applies
#guard (mayExamine {targetIsCorporation := false} == false)

-- AG, not seeking access (P02 P03): right covers access and investigation
#guard (mayExamine {isAttorneyGeneralOffice := true, seeksAccessOrInvestigation := false} == false)

-- representative, not seeking access (P02 P03): right covers access and investigation
#guard (mayExamine {isDulyDesignatedRepresentative := true, seeksAccessOrInvestigation := false} == false)

-- nobody, not seeking access (P02): nothing applies
#guard (mayExamine {seeksAccessOrInvestigation := false} == false)

-- all false (P01): nothing applies
#guard (mayExamine {targetIsCorporation := false, seeksAccessOrInvestigation := false} == false)

end CaliforniaLaw.BPC.S17550_56
