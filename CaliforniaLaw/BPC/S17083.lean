/-!
# Business and Professions Code § 17083

Status: **passed**

## The law

Stats. 2004, Ch. 182, Sec. 2 (AB 3081, 2003-04 session). In force from 2005-07-01.

**P01** The testimony of any witness in any action brought under this chapter may be taken by deposition.

**P02** The provisions of Chapter 3 (commencing with Section 2002) of Title 3 of Part 4 of, and the provisions of Title 4 (commencing with Section 2016.010) of Part 4 of, the Code of Civil Procedure are applicable to the witness, the testimony and the deposition.

**P03** In addition, the books and records of any party, or of any such witness, may be subpoenaed into court and introduced into evidence, or introduced,
by reference, into evidence, and may be required to be produced at the taking of the deposition of any party or of any such witness and there inquired into.
-/

/-!
## Choices made where the text is open

- P03 is read as applying only to actions under this chapter, as P01 does; P03 itself does not repeat that limit.
- Books and records of a non-party person who is not a witness are read as not covered.
- The CCP provisions named in P02 are not in the files and are not modelled.
-/

/-!
## Points a checker marked as unclear or missing

- P02 (application of CCP Chapter 3 from §2002 and Title 4 from §2016.010 to the witness, testimony and deposition) is not modelled; no function answers it.
-/

namespace CaliforniaLaw.BPC.S17083

/-- What evidence is sought (P01, P03). -/
inductive Evidence where
  /-- Testimony of a witness (P01). -/
  | witnessTestimony
  /-- Books and records of a party or of a witness (P03). -/
  | booksAndRecords
  /-- Anything else. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about an evidence request. -/
structure Case where
  /-- True if the action is brought under this chapter (P01). -/
  actionUnderChapter : Bool := true
  /-- What evidence is sought (P01, P03). -/
  evidence : Evidence := Evidence.witnessTestimony
  /-- True if the books or records belong to a party or to a witness in the action (P03). -/
  recordsOfPartyOrWitness : Bool := false
  /-- True if the request is to require production at the taking of the deposition of a party or witness (P03). -/
  atDeposition : Bool := false
  deriving DecidableEq, Repr

/-- Whether this section authorizes the evidence method: witness testimony by deposition (P01), or books and records of a party or witness subpoenaed into court, introduced into evidence, or required to be produced at that person's deposition (P03; `atDeposition` or not). False if the action is not under the chapter or the evidence is of another kind. Does NOT cover Code of Civil Procedure procedure (P02) or whether the evidence is admissible. -/
/- P01: "The testimony of any witness in any action brought under this chapter may be taken by
   deposition."
   P03: "the books and records of any party, or of any such witness, may be subpoenaed into court
   and introduced into evidence, or introduced, by reference, into evidence, and may be
   required to be produced at the taking of the deposition of any party or of any such witness"
   Either route is authorized whether or not it is at a deposition. -/
def authorized (c : Case) : Bool :=
  c.actionUnderChapter &&
    (match c.evidence with
     | Evidence.witnessTestimony => true
     | Evidence.booksAndRecords => c.recordsOfPartyOrWitness
     | Evidence.other => false)

#guard authorized {} = true
#guard authorized { actionUnderChapter := false } = false
#guard authorized { evidence := Evidence.booksAndRecords, recordsOfPartyOrWitness := true } = true
#guard authorized { evidence := Evidence.booksAndRecords, recordsOfPartyOrWitness := true, atDeposition := true } = true
#guard authorized { evidence := Evidence.booksAndRecords, recordsOfPartyOrWitness := false } = false
#guard authorized { evidence := Evidence.booksAndRecords, recordsOfPartyOrWitness := false, atDeposition := true } = false
#guard authorized { evidence := Evidence.other } = false
#guard authorized { evidence := Evidence.other, recordsOfPartyOrWitness := true, atDeposition := true } = false
#guard authorized { actionUnderChapter := false, evidence := Evidence.booksAndRecords, recordsOfPartyOrWitness := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- witness testimony by deposition (P01): testimony of any witness may be taken by deposition
#guard (authorized {actionUnderChapter := true, evidence := Evidence.witnessTestimony} == true)

-- witness testimony, action not under chapter (P01): only actions brought under this chapter
#guard (authorized {actionUnderChapter := false, evidence := Evidence.witnessTestimony} == false)

-- party's books subpoenaed into court (P03): books of any party may be subpoenaed
#guard (authorized {evidence := Evidence.booksAndRecords, recordsOfPartyOrWitness := true} == true)

-- party's books at deposition (P03): may be required to be produced at deposition
#guard (authorized {evidence := Evidence.booksAndRecords, recordsOfPartyOrWitness := true, atDeposition := true} == true)

-- books of stranger (P03): only books of a party or witness
#guard (authorized {evidence := Evidence.booksAndRecords, recordsOfPartyOrWitness := false} == false)

-- books of stranger at deposition (P03): only books of a party or witness
#guard (authorized {evidence := Evidence.booksAndRecords, recordsOfPartyOrWitness := false, atDeposition := true} == false)

-- party books, not under chapter (P01 P03): chapter actions only
#guard (authorized {actionUnderChapter := false, evidence := Evidence.booksAndRecords, recordsOfPartyOrWitness := true} == false)

-- other evidence (P01 P03): section authorizes only testimony and books/records
#guard (authorized {evidence := Evidence.other, recordsOfPartyOrWitness := true} == false)

-- witness testimony flagged at deposition (P01): testimony by deposition
#guard (authorized {evidence := Evidence.witnessTestimony, atDeposition := true} == true)

-- other evidence not under chapter (P01): neither condition
#guard (authorized {actionUnderChapter := false, evidence := Evidence.other} == false)

-- witness's books at deposition, under chapter (P03): books of a witness produced at its deposition
#guard (authorized {actionUnderChapter := true, evidence := Evidence.booksAndRecords, recordsOfPartyOrWitness := true, atDeposition := true} == true)

-- books not under chapter at deposition (P03): chapter actions only
#guard (authorized {actionUnderChapter := false, evidence := Evidence.booksAndRecords, recordsOfPartyOrWitness := true, atDeposition := true} == false)

end CaliforniaLaw.BPC.S17083
