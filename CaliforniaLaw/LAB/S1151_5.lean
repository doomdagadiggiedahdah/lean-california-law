/-!
# Labor Code § 1151.5

Status: **passed**

## The law

Stats. 1975, 3 Ex. Sess., Ch. 1. In force from between 1975-01-01 and 1977-01-01 (exact day not in files).

**P01** The several departments and agencies of the state upon request by the board, shall furnish the board all records, papers, and information in their possession, not otherwise privileged, relating to any matter before the board.
-/

/-!
## Choices made where the text is open

- "not otherwise privileged" is read as attaching to each record, paper or information individually; a privileged record is withheld but others still must be furnished. How privilege is decided is for a court or other law.
- The section does not say when the records must be furnished (no deadline modelled).
-/

namespace CaliforniaLaw.LAB.S1151_5

/-- Facts about a board's request for records from a state department or agency (LAB 1151.5). -/
structure Case where
  /-- P01: true if the board made a request to the department or agency. -/
  boardRequested : Bool := false
  /-- P01: true if the record, paper or information is in the department's or agency's possession. -/
  inPossession : Bool := false
  /-- P01: true if the record relates to a matter before the board. -/
  relatesToMatterBeforeBoard : Bool := false
  /-- P01: true if the record is privileged (otherwise privileged under other law; one yes/no). -/
  privileged : Bool := false
  deriving DecidableEq, Repr

/-- Whether the department or agency must furnish the record to the board (P01). Does not cover timing or how privilege is decided. -/
/- "The several departments and agencies of the state upon request by the board, shall furnish the board all records, papers, and information in their possession, not otherwise privileged, relating to any matter before the board." -/
def mustFurnish (c : Case) : Bool :=
  c.boardRequested && c.inPossession && c.relatesToMatterBeforeBoard && !c.privileged

#guard mustFurnish { boardRequested := true, inPossession := true, relatesToMatterBeforeBoard := true } == true
#guard mustFurnish { boardRequested := true, inPossession := true, relatesToMatterBeforeBoard := true, privileged := true } == false
#guard mustFurnish { inPossession := true, relatesToMatterBeforeBoard := true } == false
#guard mustFurnish { boardRequested := true, relatesToMatterBeforeBoard := true } == false
#guard mustFurnish { boardRequested := true, inPossession := true } == false
#guard mustFurnish {} == false
#guard mustFurnish { privileged := true } == false
#guard mustFurnish { boardRequested := true, inPossession := true, relatesToMatterBeforeBoard := true, privileged := false } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions met (P01): request, possession, relevance, not privileged
#guard (mustFurnish {boardRequested := true, inPossession := true, relatesToMatterBeforeBoard := true, privileged := false} == true)

-- privileged (P01): not otherwise privileged required
#guard (mustFurnish {boardRequested := true, inPossession := true, relatesToMatterBeforeBoard := true, privileged := true} == false)

-- no request (P01): upon request by the board
#guard (mustFurnish {boardRequested := false, inPossession := true, relatesToMatterBeforeBoard := true, privileged := false} == false)

-- not in possession (P01): in their possession
#guard (mustFurnish {boardRequested := true, inPossession := false, relatesToMatterBeforeBoard := true, privileged := false} == false)

-- unrelated (P01): must relate to matter before board
#guard (mustFurnish {boardRequested := true, inPossession := true, relatesToMatterBeforeBoard := false, privileged := false} == false)

-- no request and privileged (P01): two failures
#guard (mustFurnish {boardRequested := false, inPossession := true, relatesToMatterBeforeBoard := true, privileged := true} == false)

-- not possessed and unrelated (P01): fails
#guard (mustFurnish {boardRequested := true, inPossession := false, relatesToMatterBeforeBoard := false, privileged := false} == false)

-- only request (P01): not in possession, unrelated
#guard (mustFurnish {boardRequested := true} == false)

-- defaults (P01): no request
#guard (mustFurnish {} == false)

-- unrelated and privileged (P01): fails
#guard (mustFurnish {boardRequested := true, inPossession := true, relatesToMatterBeforeBoard := false, privileged := true} == false)

-- not possessed, privileged (P01): fails
#guard (mustFurnish {boardRequested := true, inPossession := false, relatesToMatterBeforeBoard := true, privileged := true} == false)

-- no request, unrelated (P01): fails
#guard (mustFurnish {boardRequested := false, inPossession := true, relatesToMatterBeforeBoard := false, privileged := false} == false)

-- all but request (P01): fails
#guard (mustFurnish {boardRequested := false, inPossession := false, relatesToMatterBeforeBoard := true, privileged := false} == false)

end CaliforniaLaw.LAB.S1151_5
