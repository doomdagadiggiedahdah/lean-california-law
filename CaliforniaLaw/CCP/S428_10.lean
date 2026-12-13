/-!
# Code of Civil Procedure § 428.10

Status: **passed**

## The law

Stats. 1975, Ch. 1240. In force from between 1975-01-01 and 1977-01-01 (exact day not in files).

**P01** A party against whom a cause of action has been asserted in a complaint or cross-complaint may file a cross-complaint setting forth either or both of the following:

**P02** (a) Any cause of action he has against any of the parties who filed the complaint or cross-complaint against him.

**P03** Nothing in this subdivision authorizes the filing of a cross-complaint against the plaintiff in an action commenced under Title 7 (commencing with Section 1230.010) of Part 3.

**P04** (b) Any cause of action he has against a person alleged to be liable thereon, whether or not
such person is already a party to the action, if the cause of action asserted in his cross-complaint (1) arises out of the same transaction, occurrence, or series of transactions or occurrences as the cause brought against him or (2) asserts a claim, right, or interest in the property or controversy which is the subject of the cause brought against him.
-/

/-!
## Choices made where the text is open

- P03: "Nothing in this subdivision" limits only subdivision (a). I read it so that a cross-complaint against a Title 7 plaintiff can still qualify under (b). Is that intended?
- P04: whether a claim arises from the "same transaction, occurrence, or series" or concerns "the property or controversy" is left to the caller's flags; a court decides it.
- P04: (b) requires a person "alleged to be liable"; I take this from againstPersonAllegedLiable.
- Whether a cross-complaint against a Title 7 plaintiff is permitted under (b) when the plaintiff is alleged liable and a nexus exists (P03 limits only "this subdivision").
-/

/-!
## Points a checker marked as unclear or missing

- P03 says 'this subdivision'. The code reads that as limiting only subdivision (a), which matches the text's structure.
-/

namespace CaliforniaLaw.CCP.S428_10

/-- A proposed cross-complaint (CCP 428.10). -/
structure Case where
  /-- The filer is a party against whom a cause of action has been asserted in a complaint or cross-complaint (P01). -/
  filerHasCauseAssertedAgainstThem : Bool := false
  /-- The cross-complaint is against a party who filed the complaint or cross-complaint against the filer (P02). -/
  againstPartyWhoFiledAgainstFiler : Bool := false
  /-- The cross-complaint is against the plaintiff in an action commenced under Title 7 (Section 1230.010 et seq., eminent domain) (P03). -/
  againstPlaintiffInTitle7Action : Bool := false
  /-- The cross-complaint is against a person alleged to be liable on the cause of action, whether or not already a party (P04). -/
  againstPersonAllegedLiable : Bool := false
  /-- The cross-complaint cause arises out of the same transaction, occurrence, or series as the cause brought against the filer (P04). -/
  arisesFromSameTransaction : Bool := false
  /-- The cross-complaint asserts a claim, right or interest in the property or controversy that is the subject of the cause brought against the filer (P04). -/
  assertsInterestInSubjectProperty : Bool := false
  deriving DecidableEq, Repr

/-- True if this section permits the filer to file the cross-complaint. Does not cover procedure or other sections. -/
/- P01: "may file a cross-complaint setting forth either or both of the following"
   P02: "(a) Any cause of action he has against any of the parties who filed the complaint or cross-complaint against him."
   P03: "Nothing in this subdivision authorizes the filing of a cross-complaint against the plaintiff in an action commenced under Title 7"
        -- the limit is in subdivision (a) only, so it removes (a) but not (b). See the open points above.
   P04: "(b) Any cause of action he has against a person alleged to be liable thereon, whether or not such person is already a party ...
        if the cause ... (1) arises out of the same transaction ... or (2) asserts a claim, right, or interest in the property or controversy" -/
def mayFileCrossComplaint (c : Case) : Bool :=
  c.filerHasCauseAssertedAgainstThem &&
    ((c.againstPartyWhoFiledAgainstFiler && !c.againstPlaintiffInTitle7Action) ||
     (c.againstPersonAllegedLiable && (c.arisesFromSameTransaction || c.assertsInterestInSubjectProperty)))

#guard mayFileCrossComplaint ({ filerHasCauseAssertedAgainstThem := true, againstPartyWhoFiledAgainstFiler := true } : Case) == true
#guard mayFileCrossComplaint ({ againstPartyWhoFiledAgainstFiler := true } : Case) == false
#guard mayFileCrossComplaint ({ filerHasCauseAssertedAgainstThem := true, againstPartyWhoFiledAgainstFiler := true, againstPlaintiffInTitle7Action := true } : Case) == false
#guard mayFileCrossComplaint ({ filerHasCauseAssertedAgainstThem := true, againstPersonAllegedLiable := true, arisesFromSameTransaction := true } : Case) == true
#guard mayFileCrossComplaint ({ filerHasCauseAssertedAgainstThem := true, againstPersonAllegedLiable := true, assertsInterestInSubjectProperty := true } : Case) == true
#guard mayFileCrossComplaint ({ filerHasCauseAssertedAgainstThem := true, againstPersonAllegedLiable := true } : Case) == false
#guard mayFileCrossComplaint ({ filerHasCauseAssertedAgainstThem := true, arisesFromSameTransaction := true } : Case) == false
#guard mayFileCrossComplaint ({ filerHasCauseAssertedAgainstThem := true, againstPartyWhoFiledAgainstFiler := true, againstPlaintiffInTitle7Action := true, againstPersonAllegedLiable := true, arisesFromSameTransaction := true } : Case) == true
#guard mayFileCrossComplaint ({ filerHasCauseAssertedAgainstThem := true } : Case) == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- against party who filed against filer (P01 P02): (a)
#guard (mayFileCrossComplaint {filerHasCauseAssertedAgainstThem := true, againstPartyWhoFiledAgainstFiler := true} == true)

-- no cause asserted against filer (P01): only a party against whom a cause was asserted
#guard (mayFileCrossComplaint {filerHasCauseAssertedAgainstThem := false, againstPartyWhoFiledAgainstFiler := true} == false)

-- against Title 7 plaintiff under (a) only (P02 P03): (a) does not authorize against Title 7 plaintiff
#guard (mayFileCrossComplaint {filerHasCauseAssertedAgainstThem := true, againstPartyWhoFiledAgainstFiler := true, againstPlaintiffInTitle7Action := true} == false)

-- Title 7 plaintiff, alleged liable but no nexus (P03 P04): (a) barred, (b) needs nexus
#guard (mayFileCrossComplaint {filerHasCauseAssertedAgainstThem := true, againstPartyWhoFiledAgainstFiler := true, againstPlaintiffInTitle7Action := true, againstPersonAllegedLiable := true} == false)

-- alleged liable, same transaction (P04): (b)(1)
#guard (mayFileCrossComplaint {filerHasCauseAssertedAgainstThem := true, againstPersonAllegedLiable := true, arisesFromSameTransaction := true} == true)

-- alleged liable, interest in subject property (P04): (b)(2)
#guard (mayFileCrossComplaint {filerHasCauseAssertedAgainstThem := true, againstPersonAllegedLiable := true, assertsInterestInSubjectProperty := true} == true)

-- alleged liable, both nexus prongs (P04): (b)
#guard (mayFileCrossComplaint {filerHasCauseAssertedAgainstThem := true, againstPersonAllegedLiable := true, arisesFromSameTransaction := true, assertsInterestInSubjectProperty := true} == true)

-- alleged liable, no nexus (P04): (b) needs (1) or (2)
#guard (mayFileCrossComplaint {filerHasCauseAssertedAgainstThem := true, againstPersonAllegedLiable := true} == false)

-- same transaction but not alleged liable (P04): (b) needs person alleged liable
#guard (mayFileCrossComplaint {filerHasCauseAssertedAgainstThem := true, arisesFromSameTransaction := true} == false)

-- nothing (P01): neither (a) nor (b)
#guard (mayFileCrossComplaint {filerHasCauseAssertedAgainstThem := true} == false)

-- no cause against filer, alleged liable with nexus (P01 P04): P01 threshold
#guard (mayFileCrossComplaint {filerHasCauseAssertedAgainstThem := false, againstPersonAllegedLiable := true, arisesFromSameTransaction := true} == false)

-- party who filed, also alleged liable without nexus (P02 P04): (a) suffices
#guard (mayFileCrossComplaint {filerHasCauseAssertedAgainstThem := true, againstPartyWhoFiledAgainstFiler := true, againstPersonAllegedLiable := true} == true)

end CaliforniaLaw.CCP.S428_10
