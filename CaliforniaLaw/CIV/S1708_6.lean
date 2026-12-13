/-!
# Civil Code § 1708.6

Status: **passed**

## The law

Stats. 2002, Ch. 193, Sec. 2 (AB 1933, 2001-02 session). In force from 2003-01-01.

**P01** (a) A person is liable for the tort of domestic violence if the plaintiff proves both of the following elements:

**P02** (1) The infliction of injury upon the plaintiff resulting from abuse, as defined in subdivision (a) of Section 13700 of the Penal Code.

**P03** (2) The abuse was committed by the defendant, a person having a relationship with the plaintiff as defined in subdivision (b) of Section 13700 of the Penal Code.

**P04** (b) A person who commits an act of domestic violence upon another is liable to that person for damages, including, but not limited to, general damages, special damages, and punitive damages pursuant to Section 3294.

**P05** (c) The court, in an action pursuant to this section, may grant to a prevailing plaintiff equitable relief, an injunction, costs, and any other relief that the court deems proper, including reasonable attorney’s fees.

**P06** (d) The rights and remedies provided in this section are in addition to any other rights and remedies provided by law.

**P07** (e) The time for commencement of an action under this section is governed by Section 340.15 of the Code of Civil Procedure.
-/

/-!
## Choices made where the text is open

- Whether "abuse" (Penal Code 13700(a)) and the "relationship" (13700(b)) hold are single yes/no facts from another section; this section cannot decide them.
- P04 says a person who "commits an act of domestic violence" is liable, which could be read as a wider test than the two elements in (a). I used only the two elements in (a).
- Burden of proof is on the plaintiff (P01); the rule assumes every element is proved.
-/

/-!
## Points a checker marked as unclear or missing

- The code models liability assuming the elements are proven. Damages, equitable relief, fees and limitations (P04-P07) are not modelled.
-/

namespace CaliforniaLaw.CIV.S1708_6

/-- Facts for a civil claim of the tort of domestic violence. -/
structure Case where
  /-- The plaintiff suffered injury (P02). -/
  plaintiffInjured : Bool := false
  /-- The injury resulted from abuse as defined in Penal Code 13700(a) (P02). A matter of that other section, one yes/no field. -/
  injuryResultedFromAbuse : Bool := false
  /-- The defendant committed the abuse (P03). -/
  abuseCommittedByDefendant : Bool := false
  /-- The defendant has a relationship with the plaintiff as defined in Penal Code 13700(b) (P03). Other section, one yes/no field. -/
  qualifyingRelationship : Bool := false
  deriving DecidableEq, Repr

/-- Whether the defendant is liable for the tort of domestic violence, assuming the plaintiff proves every element (P01-P03). 1 = liable, 0 = not. Does NOT cover amount of damages, equitable relief, fees, or the time limit (Section 340.15 CCP). -/
/- "(a) A person is liable for the tort of domestic violence if the plaintiff proves both of the following
   elements: (1) The infliction of injury upon the plaintiff resulting from abuse ... (2) The abuse was
   committed by the defendant, a person having a relationship with the plaintiff as defined in
   subdivision (b) of Section 13700 ..." Both elements are required. -/
def isLiable (c : Case) : Nat :=
  if c.plaintiffInjured && c.injuryResultedFromAbuse && c.abuseCommittedByDefendant
      && c.qualifyingRelationship then 1 else 0

#guard isLiable { plaintiffInjured := true, injuryResultedFromAbuse := true, abuseCommittedByDefendant := true, qualifyingRelationship := true } == 1
#guard isLiable { injuryResultedFromAbuse := true, abuseCommittedByDefendant := true, qualifyingRelationship := true } == 0
#guard isLiable { plaintiffInjured := true, abuseCommittedByDefendant := true, qualifyingRelationship := true } == 0
#guard isLiable { plaintiffInjured := true, injuryResultedFromAbuse := true, qualifyingRelationship := true } == 0
#guard isLiable { plaintiffInjured := true, injuryResultedFromAbuse := true, abuseCommittedByDefendant := true } == 0
#guard isLiable {} == 0
#guard isLiable { plaintiffInjured := true } == 0
#guard isLiable { abuseCommittedByDefendant := true, qualifyingRelationship := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all elements (P01 P02 P03): both elements proved
#guard (isLiable {plaintiffInjured := true, injuryResultedFromAbuse := true, abuseCommittedByDefendant := true, qualifyingRelationship := true} == 1)

-- no injury (P02): injury required
#guard (isLiable {injuryResultedFromAbuse := true, abuseCommittedByDefendant := true, qualifyingRelationship := true} == 0)

-- injury not from abuse (P02): must result from abuse
#guard (isLiable {plaintiffInjured := true, abuseCommittedByDefendant := true, qualifyingRelationship := true} == 0)

-- abuse not by defendant (P03): defendant must commit abuse
#guard (isLiable {plaintiffInjured := true, injuryResultedFromAbuse := true, qualifyingRelationship := true} == 0)

-- no qualifying relationship (P03): relationship required
#guard (isLiable {plaintiffInjured := true, injuryResultedFromAbuse := true, abuseCommittedByDefendant := true} == 0)

-- nothing proved (P01): no elements
#guard (isLiable {} == 0)

-- only element 1 (P02 P03): element 2 missing
#guard (isLiable {plaintiffInjured := true, injuryResultedFromAbuse := true} == 0)

-- only element 2 (P02 P03): element 1 missing
#guard (isLiable {abuseCommittedByDefendant := true, qualifyingRelationship := true} == 0)

-- injury and relationship only (P02 P03): missing abuse links
#guard (isLiable {plaintiffInjured := true, qualifyingRelationship := true} == 0)

-- abuse by defendant causing injury, no relationship, no injury link (P02 P03): missing elements
#guard (isLiable {plaintiffInjured := true, abuseCommittedByDefendant := true} == 0)

-- all but injury and relationship (P02 P03): missing elements
#guard (isLiable {injuryResultedFromAbuse := true, abuseCommittedByDefendant := true} == 0)

-- only relationship (P03): missing elements
#guard (isLiable {qualifyingRelationship := true} == 0)

end CaliforniaLaw.CIV.S1708_6
