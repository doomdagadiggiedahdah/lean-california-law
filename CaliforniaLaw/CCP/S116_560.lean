/-!
# Code of Civil Procedure § 116.560

Status: **passed**

## The law

Stats. 1991, Ch. 915, Sec. 17 (SB 771, 1991-92 session). In force from 1992-01-01.

**P01** (a) Whenever a claim that is filed against a person operating or doing business under a fictitious business name relates to the defendant’s business, the court shall inquire at the time of the hearing into the defendant’s correct legal name and the name or names under which the defendant does business.

**P02** If the correct legal name of the defendant, or the name actually used by the defendant, is other than the name stated on the claim, the court shall amend the claim to state the correct legal name of the defendant, and the name or names actually used by the defendant.

**P03** (b) The plaintiff may request the court at any time, whether before or after judgment, to amend the plaintiff’s claim or judgment to include both the correct legal name and the name or names actually used by the defendant.

**P04** Upon a showing of good cause, the court shall amend the claim or judgment to state the correct legal name of the defendant, and the name or names actually used by the defendant.

**P05** (c) For purposes of this section, “fictitious business name” means the term as defined in Section 17900 of the Business and Professions Code.
-/

/-!
## Choices made where the text is open

- Does subdivision (b) (plaintiff's request with good cause) also require that the claim relates to the defendant's business, as (a) does? I assumed it does not, but does require a fictitious business name.
- Does the request path in (b) apply only when the name is actually wrong? I assumed yes (nameStatedIncorrectly must be true).
- "Good cause" is a court finding; it is taken as an input.
- Whether subdivision (b) (request plus good cause) applies to a defendant who does not use a fictitious business name, or to a claim not related to the defendant's business.
- Whether the court must amend on request with good cause when the stated names are already correct.
-/

/-!
## Points a checker marked as unclear or missing

- You could argue that the whole section is about defendants with fictitious business names. However, P05 defines that term only for its use in (a), and the text of (b) has no such limit, so this is reported as a counterexample.
- P03/P04 do not repeat the fictitious-business-name / business-related condition of P01. The code does not require it for (b). That is a fair reading of the words.
- The code requires nameStatedIncorrectly for a (b) amendment. If the names are already correct, an amendment to 'include' them changes nothing, so this is a fair reading.
- Whether a name is a 'fictitious business name' under B&P 17900 (P05) is left as an input Bool. The definition itself is not modeled.
- P01's duty to inquire at the hearing is not modeled as a separate output. Only the duty to amend is.
-/

namespace CaliforniaLaw.CCP.S116_560

/-- A small claims case against a defendant using a business name. -/
structure Case where
  /-- The defendant operates or does business under a fictitious business name as defined in Business and Professions Code 17900 (P01, P05). A yes/no left to that section. -/
  fictitiousBusinessName : Bool := false
  /-- The claim relates to the defendant's business (P01). -/
  claimRelatesToBusiness : Bool := true
  /-- The claim as filed states the defendant's correct legal name and every name actually used (P02). -/
  claimNamesCorrect : Bool := true
  /-- It is the time of the hearing (P01, P02). -/
  atHearing : Bool := true
  /-- The plaintiff has asked the court, before or after judgment, to amend the claim or judgment (P03). -/
  plaintiffRequestedAmendment : Bool := false
  /-- The plaintiff showed good cause for the requested amendment (P04). -/
  goodCauseShown : Bool := false
  /-- The existing claim or judgment lacks the correct legal name or the names actually used (P03, P04). -/
  nameStatedIncorrectly : Bool := false
  deriving DecidableEq, Repr

/-- True if the court must amend the claim or judgment to state the defendant's correct legal name and names actually used: at the hearing when the claim's names are wrong (P02), or on the plaintiff's request with good cause (P04). Does NOT cover whether a request is made later or any other amendment. -/
/- P01/P02: "Whenever a claim that is filed against a person operating or doing business under a
   fictitious business name relates to the defendant's business, the court shall inquire at the time
   of the hearing ... If the correct legal name of the defendant, or the name actually used by the
   defendant, is other than the name stated on the claim, the court shall amend the claim"
   P03/P04: "The plaintiff may request the court at any time, whether before or after judgment, to
   amend ... Upon a showing of good cause, the court shall amend the claim or judgment".
   Reading: (b) does not itself require a fictitious business name (plainest text); it does need
   something to correct (nameStatedIncorrectly). Listed in the open points above. -/
def courtMustAmend (c : Case) : Bool :=
  (c.fictitiousBusinessName && c.claimRelatesToBusiness && c.atHearing && !c.claimNamesCorrect)
  || (c.plaintiffRequestedAmendment && c.goodCauseShown && c.nameStatedIncorrectly)

#guard courtMustAmend { fictitiousBusinessName := true, claimNamesCorrect := false } = true
#guard courtMustAmend { fictitiousBusinessName := true } = false
#guard courtMustAmend { fictitiousBusinessName := true, claimNamesCorrect := false, atHearing := false } = false
#guard courtMustAmend { fictitiousBusinessName := true, claimNamesCorrect := false, claimRelatesToBusiness := false } = false
#guard courtMustAmend { fictitiousBusinessName := false, claimNamesCorrect := false } = false
#guard courtMustAmend { plaintiffRequestedAmendment := true, goodCauseShown := true, nameStatedIncorrectly := true } = true
#guard courtMustAmend { plaintiffRequestedAmendment := true, goodCauseShown := false, nameStatedIncorrectly := true } = false
#guard courtMustAmend { plaintiffRequestedAmendment := false, goodCauseShown := true, nameStatedIncorrectly := true } = false
#guard courtMustAmend { plaintiffRequestedAmendment := true, goodCauseShown := true, nameStatedIncorrectly := false } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- hearing, FBN, wrong name (P01 P02): court shall amend at hearing
#guard (courtMustAmend {fictitiousBusinessName := true, claimNamesCorrect := false, nameStatedIncorrectly := true} == true)

-- hearing, FBN, names correct (P02): names already correct
#guard (courtMustAmend {fictitiousBusinessName := true} == false)

-- hearing, no FBN, wrong name, no request (P01): (a) only for fictitious business name defendants
#guard (courtMustAmend {claimNamesCorrect := false, nameStatedIncorrectly := true} == false)

-- hearing, FBN, unrelated claim (P01): (a) only when claim relates to the business
#guard (courtMustAmend {fictitiousBusinessName := true, claimRelatesToBusiness := false, claimNamesCorrect := false, nameStatedIncorrectly := true} == false)

-- not at hearing, no request (P01 P02): (a) duty is at the hearing
#guard (courtMustAmend {fictitiousBusinessName := true, claimNamesCorrect := false, nameStatedIncorrectly := true, atHearing := false} == false)

-- request with good cause after judgment (P03 P04): court shall amend on good cause
#guard (courtMustAmend {fictitiousBusinessName := true, atHearing := false, plaintiffRequestedAmendment := true, goodCauseShown := true, nameStatedIncorrectly := true} == true)

-- request without good cause (P03 P04): good cause required
#guard (courtMustAmend {fictitiousBusinessName := true, atHearing := false, plaintiffRequestedAmendment := true, nameStatedIncorrectly := true} == false)

-- good cause without request (P03 P04): (b) acts on plaintiff's request
#guard (courtMustAmend {fictitiousBusinessName := true, atHearing := false, goodCauseShown := true, nameStatedIncorrectly := true} == false)

-- both routes (P02 P04): either route requires amendment
#guard (courtMustAmend {fictitiousBusinessName := true, claimNamesCorrect := false, plaintiffRequestedAmendment := true, goodCauseShown := true, nameStatedIncorrectly := true} == true)

-- hearing wrong name, request no cause (P02): (a) duty applies at hearing anyway
#guard (courtMustAmend {fictitiousBusinessName := true, claimNamesCorrect := false, plaintiffRequestedAmendment := true, nameStatedIncorrectly := true} == true)

-- unrelated claim, not at hearing, no request (P03 P04): no route applies
#guard (courtMustAmend {fictitiousBusinessName := true, claimRelatesToBusiness := false, claimNamesCorrect := false, atHearing := false, plaintiffRequestedAmendment := false, nameStatedIncorrectly := true} == false)

-- default case (P01): no fictitious name, no request
#guard (courtMustAmend {} == false)

-- audit 1 case 0 (whole section): Subdivision (b) has no fictitious-business-name condition and no hearing-time condition, unlike (a). Here the plaintiff asked, showed good cause and the name is wrong, so the amendment is mandatory. Reading the (a) limit into (b) would add words the text does not contain.
#guard (courtMustAmend { fictitiousBusinessName := false, atHearing := false, plaintiffRequestedAmendment := true, goodCauseShown := true, nameStatedIncorrectly := true } == true)

end CaliforniaLaw.CCP.S116_560
