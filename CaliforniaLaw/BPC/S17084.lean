/-!
# Business and Professions Code § 17084

Status: **passed**

## The law

Stats. 1941, Ch. 526. In force from between 1941-01-01 and 1943-01-01 (exact day not in files).

**P01** Any party to any action brought under this chapter may, upon notice, apply to the court in which the action is pending, or to any judge thereof, for an order requiring any other party to give to the applicant, within a specified time, an inspection and copy, or permission to take a copy, of entries of accounts in any book, or of any documents, papers, or memoranda in such party’s possession or under his control containing evidence relating to the merits of any such action or any defense therein.

**P02** If a compliance with the order is refused, the court shall exclude the entries of accounts in any such book, or any such document, paper, or
memorandum from being given in evidence by the other party, or if wanted as evidence by the applicant the court shall presume them to be as the applicant alleges.
-/

/-!
## Choices made where the text is open

- The "or" in the second sentence is read as: exclusion when the other (ordered) party offers the item, presumption when the applicant wants it. The text could also be read as giving the court a choice.
- The text says the court "shall" presume the item to be as the applicant alleges; it does not say whether the presumption can be rebutted.
-/

/-!
## Points a checker marked as unclear or missing

- the 'or' in P02 is read as a split by who wants to offer the item: exclusion when the refusing party offers it, a presumption when the applicant wants it. A fair reading.
- there is no way to say that nobody wants to offer the item. offerer defaults to applicant, so the model gives the presumption by default.
- orderIssued folds in the P01 conditions: notice given, action pending, items in the party's possession or control, and items relevant to the merits or a defense.
-/

namespace CaliforniaLaw.BPC.S17084

/-- Who wants to use the withheld item as evidence at trial (P02). -/
inductive Offerer where
  /-- The party who applied for the inspection order wants it as evidence. -/
  | applicant
  /-- The other party (who was ordered to produce) wants it as evidence. -/
  | otherParty
  deriving DecidableEq, Repr

/-- One discovery application in an action under this chapter (P01, P02). -/
structure Case where
  /-- The action is brought under this chapter (P01). -/
  actionUnderChapter : Bool := true
  /-- The court (or a judge) issued an order, on notice, requiring a party to give inspection or a copy of account entries, documents, papers or memoranda in its possession or control that contain evidence on the merits or a defense (P01). -/
  orderIssued : Bool := false
  /-- The ordered party refused to comply with the order (P02). -/
  complianceRefused : Bool := false
  /-- Who wants to offer the withheld entries/documents in evidence (P02). -/
  offerer : Offerer := Offerer.applicant
  deriving DecidableEq, Repr

/-- What the court must do about the withheld evidence (P02). -/
inductive Outcome where
  /-- No consequence under this section. -/
  | none
  /-- The court shall exclude the item from being given in evidence by the other party. -/
  | excludeFromEvidence
  /-- The court shall presume the item to be as the applicant alleges. -/
  | presumeAsApplicantAlleges
  deriving DecidableEq, Repr

/-- The mandatory consequence (P02) of refusing to comply with an inspection order. Does NOT cover whether the order should be granted, the time specified, or other sanctions. -/
/- "If a compliance with the order is refused, the court shall exclude the entries of accounts
   ... from being given in evidence by the other party, or if wanted as evidence by the
   applicant the court shall presume them to be as the applicant alleges."
   The "or" is read as a split by who wants to offer the item. -/
def consequence (c : Case) : Outcome :=
  if c.actionUnderChapter && c.orderIssued && c.complianceRefused then
    match c.offerer with
    | Offerer.otherParty => Outcome.excludeFromEvidence
    | Offerer.applicant => Outcome.presumeAsApplicantAlleges
  else Outcome.none

#guard consequence { orderIssued := true, complianceRefused := true, offerer := Offerer.otherParty } = Outcome.excludeFromEvidence
#guard consequence { orderIssued := true, complianceRefused := true, offerer := Offerer.applicant } = Outcome.presumeAsApplicantAlleges
#guard consequence { orderIssued := true, complianceRefused := true } = Outcome.presumeAsApplicantAlleges
#guard consequence { orderIssued := true, complianceRefused := false } = Outcome.none
#guard consequence { orderIssued := false, complianceRefused := true } = Outcome.none
#guard consequence { orderIssued := true, complianceRefused := true, actionUnderChapter := false } = Outcome.none
#guard consequence {} = Outcome.none
#guard consequence { orderIssued := true, complianceRefused := false, offerer := Offerer.otherParty } = Outcome.none
#guard consequence { orderIssued := false, complianceRefused := true, offerer := Offerer.otherParty } = Outcome.none

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- refused, other party offers (P02): court shall exclude from evidence by the other party
#guard (consequence {orderIssued := true, complianceRefused := true, offerer := Offerer.otherParty} == Outcome.excludeFromEvidence)

-- refused, applicant wants it (P02): court shall presume as applicant alleges
#guard (consequence {orderIssued := true, complianceRefused := true, offerer := Offerer.applicant} == Outcome.presumeAsApplicantAlleges)

-- complied, other party (P02): no refusal
#guard (consequence {orderIssued := true, complianceRefused := false, offerer := Offerer.otherParty} == Outcome.none)

-- complied, applicant (P02): no refusal
#guard (consequence {orderIssued := true, complianceRefused := false, offerer := Offerer.applicant} == Outcome.none)

-- no order, refused, other party (P01 P02): refusal must be of an order
#guard (consequence {orderIssued := false, complianceRefused := true, offerer := Offerer.otherParty} == Outcome.none)

-- no order, refused, applicant (P01 P02): refusal must be of an order
#guard (consequence {orderIssued := false, complianceRefused := true, offerer := Offerer.applicant} == Outcome.none)

-- defaults (P02): no order, no refusal
#guard (consequence {} == Outcome.none)

-- not under chapter, other party (P01): applies only to actions under this chapter
#guard (consequence {actionUnderChapter := false, orderIssued := true, complianceRefused := true, offerer := Offerer.otherParty} == Outcome.none)

-- not under chapter, applicant (P01): applies only to actions under this chapter
#guard (consequence {actionUnderChapter := false, orderIssued := true, complianceRefused := true, offerer := Offerer.applicant} == Outcome.none)

-- explicit chapter true, refused, applicant (P01 P02): default offerer is applicant
#guard (consequence {actionUnderChapter := true, orderIssued := true, complianceRefused := true} == Outcome.presumeAsApplicantAlleges)

-- neither order nor refusal, other party (P02): nothing triggered
#guard (consequence {offerer := Offerer.otherParty} == Outcome.none)

-- refused other party is not presumption (P02): exclusion is the consequence when the other party offers it
#guard (consequence {orderIssued := true, complianceRefused := true, offerer := Offerer.otherParty} != Outcome.presumeAsApplicantAlleges)

end CaliforniaLaw.BPC.S17084
