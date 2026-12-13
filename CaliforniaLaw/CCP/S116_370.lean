/-!
# Code of Civil Procedure § 116.370

Status: **passed**

## The law

Stats. 2002, Ch. 806, Sec. 4 (AB 3027, 2001-02 session). In force from 2003-01-01.

**P01** (a) Venue and court location requirements in small claims actions shall be the same as in other civil actions.

**P02** The court may prescribe by local rule the proper court locations for small claims actions.

**P03** (b) A defendant may challenge venue or court location by writing to the court and mailing a copy of the challenge to each of the other parties to the action, without personally appearing at the hearing.

**P04** (c) In
all cases, including those in which the defendant does not either challenge venue or court location or appear at the hearing, the court shall inquire into the facts sufficiently to determine whether venue and court location are proper, and shall make its determination accordingly.

**P05** (1) If the court determines that the action was not commenced in the proper venue, the court, on its own motion, shall dismiss the action without prejudice, unless all defendants are present and agree that the action may be heard.

**P06** If the court determines that the action was not commenced in the proper court location, the court may transfer the action to a proper location pursuant to local rule.

**P07** (2) If the court determines that the action was commenced in the proper venue and court location, the court may hear the case if all parties are present.

**P08** If the defendant challenged venue or court location and all
parties are not present, the court shall postpone the hearing for at least 15 days and shall notify all parties by mail of the court’s decision and the new hearing date, time, and place.
-/

/-!
## Choices made where the text is open

- Does the P08 postponement apply only where venue and location are proper (modelled), or also when they are improper and a defendant challenged? I let dismissal or transfer take priority.
- If both venue and court location are improper, the section does not say which applies. I chose dismissal for improper venue first.
- If venue is improper but all defendants are present and agree, I return mayHear without checking court location or whether all parties (including the plaintiff) are present.
- P07 "may hear if all parties are present": when not all parties are present and nobody challenged, the section is silent; I return notAddressed.
- If venue is improper and all defendants agree but a defendant had also challenged, is the challenge withdrawn? Not stated.
- Venue and court location both improper, defendants not agreeing: dismissal (P05) vs transfer (P06) — only one outcome can be returned.
- Venue improper (or location improper) and defendant challenged with not all parties present: whether P08's postponement (in paragraph (2), about proper venue and location) applies instead of dismissal or transfer, and what minPostponeDays should be.
-/

/-!
## Points a checker marked as unclear or missing

- P08 is placed under (c)(2) (proper venue and location). The code applies it only there, so improper location + challenge + absent party gives mayTransfer rather than postpone. This is a fair reading given the structure.
- in the improper-venue case where defendants are present and agree, the code returns mayHear without requiring the plaintiff to be present. P05 only removes the duty to dismiss; it does not say whether the plaintiff must attend.
- the written challenge with copies mailed to all parties (P03) is one Bool, and the mailed notice duty in P08 is not modelled.
-/

namespace CaliforniaLaw.CCP.S116_370

/-- A small claims action at hearing (P01-P08). -/
structure Case where
  /-- Venue is proper, as in other civil actions, as determined by the court (P01, P04). -/
  venueProper : Bool := true
  /-- Court location is proper under local rule, as determined by the court (P02, P04). -/
  courtLocationProper : Bool := true
  /-- A defendant challenged venue or court location in writing or otherwise (P03, P08). -/
  defendantChallenged : Bool := false
  /-- All defendants are present (P05). -/
  allDefendantsPresent : Bool := false
  /-- All defendants agree the action may be heard despite improper venue (P05). -/
  allDefendantsAgreeToHear : Bool := false
  /-- All parties are present (P07, P08). -/
  allPartiesPresent : Bool := false
  deriving DecidableEq, Repr

/-- What the court does. -/
inductive Outcome where
  /-- Dismiss the action without prejudice, on the court's own motion (P05). -/
  | dismissWithoutPrejudice
  /-- The court may transfer to a proper location under local rule (P06). -/
  | mayTransfer
  /-- The court may hear the case (P05, P07). -/
  | mayHear
  /-- The court shall postpone the hearing (P08). -/
  | postpone
  /-- The section states no result for these facts. -/
  | notAddressed
  deriving DecidableEq, Repr

/-- The court's required or permitted action on these facts. Does not cover the merits. -/
/- P05: "If the court determines that the action was not commenced in the proper venue, the court,
   on its own motion, shall dismiss the action without prejudice, unless all defendants are present
   and agree that the action may be heard."
   P06: "If the court determines that the action was not commenced in the proper court location, the
   court may transfer the action to a proper location pursuant to local rule."
   P07: "If the court determines that the action was commenced in the proper venue and court
   location, the court may hear the case if all parties are present."
   P08: "If the defendant challenged venue or court location and all parties are not present, the
   court shall postpone the hearing for at least 15 days ..."
   Order chosen: improper venue (unless defendants agree) first; then improper location; then
   proper venue and location: postpone if challenged and not all present, hear if all present.
   P08 is read as applying where venue and location are found proper (under P07). -/
def outcome (c : Case) : Outcome :=
  if !c.venueProper then
    if c.allDefendantsPresent && c.allDefendantsAgreeToHear then Outcome.mayHear
    else Outcome.dismissWithoutPrejudice
  else if !c.courtLocationProper then Outcome.mayTransfer
  else if c.defendantChallenged && !c.allPartiesPresent then Outcome.postpone
  else if c.allPartiesPresent then Outcome.mayHear
  else Outcome.notAddressed

/-- Minimum days of postponement the court must order (P08); 0 if no postponement is required. Not a hearing date. -/
/- P08: "postpone the hearing for at least 15 days". -/
def minPostponeDays (c : Case) : Nat :=
  if outcome c = Outcome.postpone then 15 else 0

#guard outcome ({ venueProper := false } : Case) = Outcome.dismissWithoutPrejudice
#guard outcome ({ venueProper := false, allDefendantsPresent := true, allDefendantsAgreeToHear := true } : Case) = Outcome.mayHear
#guard outcome ({ venueProper := false, allDefendantsPresent := true } : Case) = Outcome.dismissWithoutPrejudice
#guard outcome ({ venueProper := false, allDefendantsAgreeToHear := true } : Case) = Outcome.dismissWithoutPrejudice
#guard outcome ({ courtLocationProper := false } : Case) = Outcome.mayTransfer
#guard outcome ({ allPartiesPresent := true } : Case) = Outcome.mayHear
#guard outcome ({ defendantChallenged := true } : Case) = Outcome.postpone
#guard outcome ({ defendantChallenged := true, allPartiesPresent := true } : Case) = Outcome.mayHear
#guard outcome ({} : Case) = Outcome.notAddressed
#guard minPostponeDays ({ defendantChallenged := true } : Case) = 15
#guard minPostponeDays ({ defendantChallenged := true, allPartiesPresent := true } : Case) = 0
#guard minPostponeDays ({} : Case) = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- improper venue, defendants absent (P05): shall dismiss without prejudice
#guard (outcome {venueProper := false} == Outcome.dismissWithoutPrejudice)

-- improper venue, defendants present but don't agree (P05): both presence and agreement needed
#guard (outcome {venueProper := false, allDefendantsPresent := true, allDefendantsAgreeToHear := false, allPartiesPresent := true} == Outcome.dismissWithoutPrejudice)

-- improper venue, agree but not all present (P05): all defendants must be present
#guard (outcome {venueProper := false, allDefendantsPresent := false, allDefendantsAgreeToHear := true} == Outcome.dismissWithoutPrejudice)

-- improper venue, all present and agree (P05): unless clause: action may be heard
#guard (outcome {venueProper := false, allDefendantsPresent := true, allDefendantsAgreeToHear := true, allPartiesPresent := true} == Outcome.mayHear)

-- proper venue, improper location (P06): court may transfer to proper location
#guard (outcome {venueProper := true, courtLocationProper := false, allPartiesPresent := true} == Outcome.mayTransfer)

-- all proper, all present (P07): may hear if all parties present
#guard (outcome {allPartiesPresent := true} == Outcome.mayHear)

-- all proper, challenged, all present (P07 P08): postponement only when not all parties present
#guard (outcome {defendantChallenged := true, allPartiesPresent := true, allDefendantsPresent := true} == Outcome.mayHear)

-- all proper, challenged, not all present (P08): shall postpone
#guard (outcome {defendantChallenged := true, allPartiesPresent := false} == Outcome.postpone)

-- postpone at least 15 days (P08): at least 15 days
#guard (minPostponeDays {defendantChallenged := true, allPartiesPresent := false} == 15)

-- all proper, no challenge, not all present (P07 P08): no rule stated
#guard (outcome {defendantChallenged := false, allPartiesPresent := false} == Outcome.notAddressed)

-- no postponement without challenge (P08): P08 requires a challenge
#guard (minPostponeDays {defendantChallenged := false, allPartiesPresent := false} == 0)

-- no postponement when all present (P08): P08 requires not all parties present
#guard (minPostponeDays {defendantChallenged := true, allPartiesPresent := true} == 0)

-- no postponement on dismissal without challenge (P05 P08): no challenge, so P08 does not apply
#guard (minPostponeDays {venueProper := false} == 0)

end CaliforniaLaw.CCP.S116_370
