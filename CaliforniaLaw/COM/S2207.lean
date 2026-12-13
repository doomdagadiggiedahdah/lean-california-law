/-!
# Commercial Code § 2207

Status: **passed**

## The law

Stats. 1963, Ch. 819. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** (1) A definite and seasonable expression of acceptance or a written confirmation which is sent within a reasonable time operates as an acceptance even though it states terms additional to or different from those offered or agreed upon, unless acceptance is expressly made conditional on assent to the additional or different terms.

**P02** (2) The additional terms are to be construed as proposals for addition to the contract.

**P03** Between merchants such terms become part of the contract unless:

**P04** (a) The offer expressly limits acceptance to the terms of the offer;

**P05** (b) They materially alter it; or

**P06** (c) Notification of objection to them has already been given or is given within a reasonable time after notice of them is received.

**P07** (3) Conduct by both parties which recognizes the existence of a contract is sufficient to establish a contract for sale
although the writings of the parties do not otherwise establish a contract.

**P08** In such case the terms of the particular contract consist of those terms on which the writings of the parties agree, together with any supplementary terms incorporated under any other provisions of this code.
-/

/-!
## Choices made where the text is open

- What happens to terms that are "different" (conflict with the offer)? The text says only that the response operates as an acceptance; subdivision (2) speaks of additional terms. Modelled: different terms never enter the contract.
- Between merchants, if a term is excluded (offer limits, material alteration, or objection), can the offeror's later assent still bring it in? Modelled: no.
- Outside the merchant case, a term is read as coming in only if the offeror assented (the section gives no rule other than "proposals for addition").
- Whether a term "materially alters" the offer, and what is a "reasonable time", are court questions; modelled as yes/no inputs.
- Terms of a contract formed by conduct (P08) are not computed.
- Between merchants where the merchant rule excludes a term (offer limits acceptance, material alteration, objection) but the offeror nonetheless expressly assented to it.
-/

/-!
## Points a checker marked as unclear or missing

- 'different' terms are never counted. P02 speaks only of 'additional' terms, so treating different terms as outside (2) is a fair reading.
- Subdivision (2) mentions only 'additional' terms. The code never brings 'different' terms into the contract, which is a fair literal reading.
- The code lets an additional term come in whenever the offeror expressly assented to it, even outside the merchant rule. This follows from P02, which treats such terms as proposals that can be accepted.
- P08 (the terms of a contract formed by conduct) is not computed.
-/

namespace CaliforniaLaw.COM.S2207

/-- Whether a term in the response is additional to, or different from, the terms offered or agreed upon (P01). -/
inductive TermKind where
  /-- A term on a subject the offer or agreement did not address (P01, P02). -/
  | additional
  /-- A term that conflicts with a term offered or agreed upon (P01). Subdivision (2) speaks only of additional terms, so a different term is never made part of the contract by P02-P06 (the section gives no rule for it). -/
  | different
  deriving DecidableEq, Repr

/-- One term stated in the acceptance or confirmation that goes beyond what was offered or agreed (P01). -/
structure Term where
  /-- Additional or different (P01). -/
  kind : TermKind := TermKind.additional
  /-- P05: this particular term materially alters the contract (a yes/no standing in for a court's question). -/
  materiallyAlters : Bool := false
  /-- P06: notification of objection to this term was already given, or was given within a reasonable time after notice of it was received. -/
  objectionNotified : Bool := false
  /-- P02: the offeror expressly assented to this term (accepted the proposal). Only matters when the merchant rule of P03 does not bring the term in. -/
  offerorAssented : Bool := false
  deriving DecidableEq, Repr

/-- Facts about an acceptance or written confirmation that states extra terms (COM 2207). -/
structure Case where
  /-- P01: the response is a definite and seasonable expression of acceptance, or a written confirmation sent within a reasonable time. -/
  definiteAcceptance : Bool := false
  /-- P01: the acceptance is expressly made conditional on assent to the additional or different terms. -/
  expresslyConditional : Bool := false
  /-- P03: both parties are merchants. -/
  bothMerchants : Bool := false
  /-- P04: the offer expressly limits acceptance to the terms of the offer. -/
  offerLimitsAcceptance : Bool := false
  /-- P01-P06: each term in the response that is additional to or different from the offer or agreement. -/
  terms : List Term := []
  /-- P07: conduct by both parties recognizes the existence of a contract. -/
  conductRecognizesContract : Bool := false
  deriving DecidableEq, Repr

/-- Whether the response operates as an acceptance under subdivision (1) (P01): a definite acceptance or confirmation that is not expressly conditional on assent to the extra terms. Does NOT cover contract formation by conduct under (3). -/
/- "A definite and seasonable expression of acceptance or a written confirmation which is sent within a reasonable time operates as an acceptance even though it states terms additional to or different from those offered or agreed upon, unless acceptance is expressly made conditional on assent to the additional or different terms."
   The "unless" attaches to the whole operation as an acceptance. -/
def operatesAsAcceptance (c : Case) : Bool :=
  c.definiteAcceptance && !c.expresslyConditional

/- Helper: does this single term become part of the contract?
   "The additional terms are to be construed as proposals for addition to the contract."
   "Between merchants such terms become part of the contract unless: (a) The offer expressly limits acceptance to the terms of the offer; (b) They materially alter it; or (c) Notification of objection to them has already been given or is given within a reasonable time..."
   The "unless" covers all of (a), (b), (c): any one of them keeps the term out (the "or" joins the exceptions).
   Reading chosen: a term comes in if (merchants and none of (a)-(c)) OR the offeror expressly assented to the proposal.
   Different-kind terms never count. -/
def termComesIn (c : Case) (t : Term) : Bool :=
  t.kind == TermKind.additional &&
  ((c.bothMerchants && !c.offerLimitsAcceptance && !t.materiallyAlters && !t.objectionNotified) || t.offerorAssented)

/-- Number of the listed terms of kind additional that become part of the contract (P02-P06): 0 if the response is not an acceptance under (1); between merchants a term comes in unless the offer limits acceptance, that term materially alters, or objection to it was notified; otherwise a term comes in only if the offeror assented to it. Different-kind terms are never counted. Does NOT cover contract formation by conduct under (3) or terms supplied by other provisions. -/
def additionalTermsInContract (c : Case) : Nat :=
  if operatesAsAcceptance c then (c.terms.filter (termComesIn c)).length else 0

/-- Whether conduct by both parties is sufficient to establish a contract for sale even though the writings do not (P07): true when conductRecognizesContract. Does NOT say what the terms are (P08). -/
/- "Conduct by both parties which recognizes the existence of a contract is sufficient to establish a contract for sale although the writings of the parties do not otherwise establish a contract." -/
def contractByConduct (c : Case) : Bool :=
  c.conductRecognizesContract

-- Tests
#guard operatesAsAcceptance { definiteAcceptance := true } == true
#guard operatesAsAcceptance { definiteAcceptance := true, expresslyConditional := true } == false
#guard operatesAsAcceptance {} == false
#guard additionalTermsInContract { definiteAcceptance := true, bothMerchants := true, terms := [({} : Term)] } == 1
#guard additionalTermsInContract { definiteAcceptance := true, bothMerchants := true, terms := [({ materiallyAlters := true } : Term)] } == 0
#guard additionalTermsInContract { definiteAcceptance := true, bothMerchants := true, terms := [({ objectionNotified := true } : Term)] } == 0
#guard additionalTermsInContract { definiteAcceptance := true, bothMerchants := true, offerLimitsAcceptance := true, terms := [({} : Term)] } == 0
#guard additionalTermsInContract { definiteAcceptance := true, terms := [({} : Term)] } == 0
#guard additionalTermsInContract { definiteAcceptance := true, terms := [({ offerorAssented := true } : Term)] } == 1
#guard additionalTermsInContract { definiteAcceptance := true, bothMerchants := true, terms := [({ kind := TermKind.different } : Term)] } == 0
#guard additionalTermsInContract { bothMerchants := true, terms := [({} : Term)] } == 0
#guard additionalTermsInContract { definiteAcceptance := true, expresslyConditional := true, bothMerchants := true, terms := [({} : Term)] } == 0
#guard additionalTermsInContract { definiteAcceptance := true, bothMerchants := true, terms := [({} : Term), ({ materiallyAlters := true } : Term)] } == 1
#guard additionalTermsInContract { definiteAcceptance := true, bothMerchants := true } == 0
#guard contractByConduct { conductRecognizesContract := true } == true
#guard contractByConduct {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- definite acceptance, not conditional (P01): operates as acceptance despite extra terms
#guard (operatesAsAcceptance { definiteAcceptance := true } == true)

-- definite but expressly conditional (P01): expressly conditional on assent
#guard (operatesAsAcceptance { definiteAcceptance := true, expresslyConditional := true } == false)

-- not definite or seasonable (P01): not a definite seasonable acceptance
#guard (operatesAsAcceptance {} == false)

-- merchants, one plain additional term (P03): between merchants the term becomes part
#guard (additionalTermsInContract { definiteAcceptance := true, bothMerchants := true, terms := [({} : Term)] } == 1)

-- merchants, offer limits acceptance (P04): offer expressly limits acceptance
#guard (additionalTermsInContract { definiteAcceptance := true, bothMerchants := true, offerLimitsAcceptance := true, terms := [({} : Term)] } == 0)

-- merchants, material alteration (P05): term materially alters
#guard (additionalTermsInContract { definiteAcceptance := true, bothMerchants := true, terms := [({ materiallyAlters := true } : Term)] } == 0)

-- merchants, objection notified (P06): objection notified
#guard (additionalTermsInContract { definiteAcceptance := true, bothMerchants := true, terms := [({ objectionNotified := true } : Term)] } == 0)

-- merchants, mixed list (P01 P03 P05 P06): two plain additional terms come in; others excluded
#guard (additionalTermsInContract { definiteAcceptance := true, bothMerchants := true, terms := [({} : Term), ({ materiallyAlters := true } : Term), ({ objectionNotified := true } : Term), ({ kind := TermKind.different } : Term), ({} : Term)] } == 2)

-- merchants, different term only (P02): subdivision (2) covers only additional terms
#guard (additionalTermsInContract { definiteAcceptance := true, bothMerchants := true, terms := [({ kind := TermKind.different } : Term)] } == 0)

-- not merchants, no assent (P02 P03): only a proposal; merchant rule does not apply
#guard (additionalTermsInContract { definiteAcceptance := true, terms := [({} : Term)] } == 0)

-- not merchants, offeror assented (P02): proposal accepted
#guard (additionalTermsInContract { definiteAcceptance := true, terms := [({ offerorAssented := true } : Term)] } == 1)

-- merchants but expressly conditional (P01): no acceptance under (1)
#guard (additionalTermsInContract { definiteAcceptance := true, expresslyConditional := true, bothMerchants := true, terms := [({} : Term)] } == 0)

-- merchants but not definite acceptance (P01): no acceptance under (1)
#guard (additionalTermsInContract { bothMerchants := true, terms := [({} : Term)] } == 0)

-- no extra terms (P02): empty list
#guard (additionalTermsInContract { definiteAcceptance := true, bothMerchants := true } == 0)

-- conduct recognizes contract (P07): conduct by both parties suffices
#guard (contractByConduct { conductRecognizesContract := true } == true)

-- no such conduct (P07): no recognizing conduct
#guard (contractByConduct {} == false)

-- audit 1 case 0 (whole section): Because the term materially alters the contract, the merchant rule does not bring it in automatically. It is still a proposal for addition, though, and the offeror assented to it, so it becomes part of the contract. The count is 1.
#guard (additionalTermsInContract { definiteAcceptance := true, bothMerchants := true, terms := [{ materiallyAlters := true, offerorAssented := true }] } == 1)

end CaliforniaLaw.COM.S2207
