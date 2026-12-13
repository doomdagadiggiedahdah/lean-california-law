/-!
# Civil Code § 1717

Status: **passed**

## The law

Stats. 1987, Ch. 1080, Sec. 1. In force from between 1987-01-01 and 1989-01-01 (exact day not in files).

**P01** (a) In any action on a contract, where the contract specifically provides that attorney’s fees and costs, which are incurred to enforce that contract, shall be awarded either to one of the parties or to the prevailing party, then the party who is determined to be the party prevailing on the contract, whether he or she is the party specified in the contract or not, shall be entitled to reasonable attorney’s fees in addition to other costs.

**P02** Where a contract provides for attorney’s fees, as set forth above, that provision shall be construed as applying to the entire contract, unless each party
was represented by counsel in the negotiation and execution of the contract, and the fact of that representation is specified in the contract.

**P03** Reasonable attorney’s fees shall be fixed by the court, and shall be an element of the costs of suit.

**P04** Attorney’s fees provided for by this section shall not be subject to waiver by the parties to any contract which is entered into after the effective date of this section.

**P05** Any provision in any such contract which provides for a waiver of attorney’s fees is void.

**P06** (b) (1) The court, upon notice and motion by a party, shall determine who is the party prevailing on the contract for purposes of this section, whether or not the suit proceeds to final judgment.

**P07** Except as provided in paragraph (2), the party prevailing on the contract shall be the party who recovered a greater relief in the action on the
contract.

**P08** The court may also determine that there is no party prevailing on the contract for purposes of this section.

**P09** (2) Where an action has been voluntarily dismissed or dismissed pursuant to a settlement of the case, there shall be no prevailing party for purposes of this section.

**P10** Where the defendant alleges in his or her answer that he or she tendered to the plaintiff the full amount to which he or she was entitled, and thereupon deposits in court for the plaintiff, the amount so tendered, and the allegation is found to be true, then the defendant is deemed to be a party prevailing on the contract within the meaning of this section.

**P11** Where a deposit has been made pursuant to this section, the court shall, on the application of any party to the action, order the deposit to be invested in an insured, interest-bearing account.

**P12** Interest on the amount shall be
allocated to the parties in the same proportion as the original funds are allocated.

**P13** (c) In an action which seeks relief in addition to that based on a contract, if the party prevailing on the contract has damages awarded against it on causes of action not on the contract, the amounts awarded to the party prevailing on the contract under this section shall be deducted from any damages awarded in favor of the party who did not prevail on the contract.

**P14** If the amount awarded under this section exceeds the amount of damages awarded the party not prevailing on the contract, the net amount shall be awarded the party prevailing on the contract and judgment may be entered in favor of the party prevailing on the contract for that net amount.
-/

/-!
## Choices made where the text is open

- P09 vs P10: if the action was voluntarily or settlement dismissed but the defendant also pleaded, deposited and proved a full tender, is there no prevailing party (P09) or is the defendant deemed prevailing (P10)? I chose dismissal wins.
- P08 vs P10: if the court finds no prevailing party but the tender conditions are met, which wins? I chose the tender rule (P10 "deemed") over the court's discretionary finding.
- P08: "may also determine" is discretionary; I only act on the court having found it (courtFindsNoPrevailingParty), and it overrides greater relief (P07).
- P10: I read "alleges ... and thereupon deposits ... and the allegation is found to be true" as all three required.
- P02: I read "unless each party was represented by counsel ... and the fact of that representation is specified in the contract" as needing both facts to stop the clause extending to the entire contract.
- P13/P14: when there is no prevailing party or the section does not apply, I leave the non-prevailing party's damages whole (nothing is deducted).
- P13: the deduction applies only to damages "on causes of action not on the contract"; I rely on the header field to hold only those damages.
- P01: the clause says "whether he or she is the party specified in the contract or not"; I ignore which party the clause names.
- P04/P05: the effective date of the section is not in the files, so the waiver rule is not modelled (per header).
- Header: no fact is missing, but nothing records whether the court actually fixed fees as "reasonable"; I use courtFixedFees as given.
- Proven full tender with deposit (P10) when the action was also voluntarily dismissed or settled (P09): both are in paragraph (2), and the section does not say which one wins.
- Proven full tender (P10) when the court has also found no prevailing party (P08): the defendant is "deemed" prevailing, but the court "may also determine" that nobody prevails.
- Proven full tender (P10) when the plaintiff is recorded as recovering greater relief (P07): the two facts conflict, so the outcome is not forced.
- `remainingDamagesToNonPrevailing` when there is no prevailing party or the section does not apply: no fee award is deducted, but "the party who did not prevail" is not defined, so it is unclear whether the result is the full damages or zero.
-/

/-!
## Points a checker marked as unclear or missing

- P09 vs P10. An action is voluntarily or settlement-dismissed after a tender that was found true. Both are in paragraph (2) and both are mandatory. The code lets the dismissal win (no prevailing party). That is a fair reading.
- P08 vs P10. The code lets the tender (P10 'deemed') override a court finding of no prevailing party under P08. P08 is in (b)(1) and P10 is in paragraph (2), which P07 says takes precedence ('Except as provided in paragraph (2)'), so this is defensible. But the text never says P08 yields to P10.
- P10 says the defendant is deemed 'a' party prevailing. The code treats the defendant as the only prevailing party and ignores who recovered greater relief. That is a reasonable reading.
- P07 when relief is equal or there is no clear winner (GreaterRelief.neither). The code returns no prevailing party. The text names only 'the party who recovered a greater relief', so this is a fair reading.
- P04 limits non-waiver to contracts entered into after the effective date, but the code has no contract date and no way to express a waiver made outside the contract (e.g. a separate agreement). For a pre-effective-date contract with such a waiver, P04 would not bar it and the answer could change. P05 alone voids waiver provisions inside 'such contract' with no date limit, so ignoring waiver terms inside the contract is consistent with the text.
- 'In any action on a contract' (P01) is assumed, not a field. A case that is not an action on a contract cannot be expressed. P13's precondition, 'an action which seeks relief in addition to that based on a contract', is expressed only indirectly through a nonzero damagesAwardedToNonPrevailingOnOtherClaims.
- P11/P12 (investing the deposit, splitting interest in proportion) and P03 'in addition to other costs' are not modelled. No function answers these questions, so no output is wrong, but they cannot be asked.
-/

namespace CaliforniaLaw.CIV.S1717

/-- How the action on the contract ended (P06, P09). -/
inductive Ending where
  /-- Ended by judgment or any other way that is not a voluntary dismissal or a settlement dismissal. -/
  | judgment
  /-- Voluntarily dismissed (P09). -/
  | voluntaryDismissal
  /-- Dismissed pursuant to a settlement of the case (P09). -/
  | settlementDismissal
  deriving DecidableEq, Repr

/-- Who recovered greater relief in the action on the contract (P07). Relief may be money or
not (specific performance, rescission, declaratory relief, injunction). A defendant who defeats
the contract claim so the plaintiff takes nothing recovered the greater relief. -/
inductive GreaterRelief where
  /-- The plaintiff recovered greater relief on the contract. -/
  | plaintiff
  /-- The defendant recovered greater relief on the contract (including defeating the plaintiff's contract claim outright). -/
  | defendant
  /-- Neither side recovered greater relief on the contract. -/
  | neither
  deriving DecidableEq, Repr

/-- Who is the party prevailing on the contract under this section. -/
inductive Prevailing where
  /-- The section does not apply because the fee clause does not apply to this dispute (P01, P02). -/
  | sectionNotApplicable
  /-- There is no prevailing party (P08, P09, or neither side recovered greater relief). -/
  | noPrevailingParty
  /-- The plaintiff is the party prevailing on the contract. -/
  | plaintiff
  /-- The defendant is the party prevailing on the contract. -/
  | defendant
  deriving DecidableEq, Repr

/-- The facts of one action on a contract. All money is in cents.

Deliberately not modelled, because they change none of the answers below:
- P04, P05: a waiver of attorney's fees in the contract is void, and fees cannot be waived (for
  contracts after the effective date). So a waiver term never makes `hasFeeClause` false: set
  `hasFeeClause` from the fee clause alone and ignore any waiver term.
- P11, P12: the court's investing of a tender deposit in an insured, interest-bearing account
  and the proportional split of interest are not asked about. -/
structure Case where
  /-- P01: the contract specifically provides that attorney's fees and costs incurred to enforce it
      shall be awarded to one of the parties or to the prevailing party. Set this from the
      existence of such a clause only, regardless of how narrow its wording is (P02 handles
      scope) and regardless of any waiver term (P04, P05). -/
  hasFeeClause : Bool := false
  /-- P02: as worded, the fee clause covers the dispute being litigated. If false, the clause
      is narrower than the dispute. -/
  feeClauseWordingCoversDispute : Bool := true
  /-- P02: each party was represented by counsel in negotiating and executing the contract. -/
  eachPartyHadCounsel : Bool := false
  /-- P02: the contract itself states that each party was so represented. -/
  representationSpecifiedInContract : Bool := false
  /-- P06, P09: how the action ended. -/
  ending : Ending := Ending.judgment
  /-- P07: who recovered greater relief in the action on the contract, as a matter of the
      outcome (money or non-money relief). -/
  greaterRelief : GreaterRelief := GreaterRelief.neither
  /-- P08: on a party's notice and motion, the court determined there is no party prevailing
      on the contract. -/
  courtFindsNoPrevailingParty : Bool := false
  /-- P10: the defendant alleged in its answer that it tendered the plaintiff the full amount
      to which the plaintiff was entitled. -/
  defendantAllegedFullTenderInAnswer : Bool := false
  /-- P10: the defendant deposited the tendered amount in court for the plaintiff. -/
  defendantDepositedTenderInCourt : Bool := false
  /-- P10: the court found the tender allegation to be true. -/
  tenderAllegationFoundTrue : Bool := false
  /-- P03: the reasonable attorney's fees (cents) fixed by the court for the party prevailing
      on the contract. Zero if none fixed. -/
  courtFixedFees : Nat := 0
  /-- P13, P14: damages (cents) awarded to the party who did not prevail on the contract,
      against the prevailing party, on causes of action not on the contract. Zero if none. -/
  damagesAwardedToNonPrevailingOnOtherClaims : Nat := 0
  deriving DecidableEq, Repr

/-- Which party (if any) is the party prevailing on the contract under this section
(P01, P02, P06-P10). The section applies when there is a fee clause and either its wording covers
the dispute or it is extended to the entire contract under P02 (unless each party had counsel
and the contract says so). It does NOT cover amounts, or fees under any other law or contract. -/
/- P01: "where the contract specifically provides that attorney's fees and costs ... shall be
   awarded either to one of the parties or to the prevailing party".
   P02: "that provision shall be construed as applying to the entire contract, unless each party
   was represented by counsel in the negotiation and execution of the contract, and the fact of
   that representation is specified in the contract."
   The "unless" needs both counsel AND the statement in the contract. -/
def sectionApplies (c : Case) : Bool :=
  c.hasFeeClause &&
    (c.feeClauseWordingCoversDispute ||
      !(c.eachPartyHadCounsel && c.representationSpecifiedInContract))

/- P09: "Where an action has been voluntarily dismissed or dismissed pursuant to a settlement of
   the case, there shall be no prevailing party for purposes of this section."
   P10: "the defendant is deemed to be a party prevailing on the contract" (allegation in answer
   AND deposit in court AND allegation found true).
   P08: "The court may also determine that there is no party prevailing on the contract".
   P07: "the party prevailing on the contract shall be the party who recovered a greater relief".
   Reading chosen (unclear, see the open points above): dismissal first, then tender, then the court's
   no-prevailing-party finding, then greater relief. -/
def prevailingParty (c : Case) : Prevailing :=
  if !sectionApplies c then Prevailing.sectionNotApplicable
  else if c.ending == Ending.voluntaryDismissal || c.ending == Ending.settlementDismissal then
    Prevailing.noPrevailingParty
  else if c.defendantAllegedFullTenderInAnswer && c.defendantDepositedTenderInCourt
      && c.tenderAllegationFoundTrue then
    Prevailing.defendant
  else if c.courtFindsNoPrevailingParty then Prevailing.noPrevailingParty
  else
    match c.greaterRelief with
    | GreaterRelief.plaintiff => Prevailing.plaintiff
    | GreaterRelief.defendant => Prevailing.defendant
    | GreaterRelief.neither => Prevailing.noPrevailingParty

/-- Net amount, in cents, awarded to the party prevailing on the contract for attorney's fees
under this section, after deducting it from damages owed to the non-prevailing party on
claims not on the contract (P03, P13, P14). Zero if there is no prevailing party or the section
does not apply. It does NOT cover other costs or who must pay it. -/
/- P03: "Reasonable attorney's fees shall be fixed by the court".
   P13: "the amounts awarded ... shall be deducted from any damages awarded in favor of the party
   who did not prevail".
   P14: "If the amount awarded under this section exceeds the amount of damages awarded the party
   not prevailing on the contract, the net amount shall be awarded the party prevailing".
   Net = fees minus damages, or zero when damages are at least the fees (Nat subtraction). -/
def netFeeAward (c : Case) : Nat :=
  match prevailingParty c with
  | Prevailing.plaintiff => c.courtFixedFees - c.damagesAwardedToNonPrevailingOnOtherClaims
  | Prevailing.defendant => c.courtFixedFees - c.damagesAwardedToNonPrevailingOnOtherClaims
  | _ => 0

/-- Damages, in cents, still owed to the non-prevailing party on claims not on the contract
after the fee award is deducted (P13). Zero if the fees equal or exceed those damages.
It does NOT cover relief on the contract itself. -/
/- P13: fees "shall be deducted from any damages awarded in favor of the party who did not
   prevail on the contract". If there is no prevailing party or the section does not apply,
   nothing is deducted and the damages stay whole. -/
def remainingDamagesToNonPrevailing (c : Case) : Nat :=
  match prevailingParty c with
  | Prevailing.plaintiff => c.damagesAwardedToNonPrevailingOnOtherClaims - c.courtFixedFees
  | Prevailing.defendant => c.damagesAwardedToNonPrevailingOnOtherClaims - c.courtFixedFees
  | _ => c.damagesAwardedToNonPrevailingOnOtherClaims

-- Tests
#guard prevailingParty { hasFeeClause := true, greaterRelief := GreaterRelief.plaintiff } == Prevailing.plaintiff
#guard prevailingParty { greaterRelief := GreaterRelief.plaintiff } == Prevailing.sectionNotApplicable
#guard prevailingParty { hasFeeClause := true, greaterRelief := GreaterRelief.defendant } == Prevailing.defendant
#guard prevailingParty { hasFeeClause := true } == Prevailing.noPrevailingParty
#guard prevailingParty { hasFeeClause := true, ending := Ending.voluntaryDismissal, greaterRelief := GreaterRelief.plaintiff } == Prevailing.noPrevailingParty
#guard prevailingParty { hasFeeClause := true, ending := Ending.settlementDismissal, greaterRelief := GreaterRelief.defendant } == Prevailing.noPrevailingParty
#guard prevailingParty { hasFeeClause := true, courtFindsNoPrevailingParty := true, greaterRelief := GreaterRelief.plaintiff } == Prevailing.noPrevailingParty
#guard prevailingParty { hasFeeClause := true, defendantAllegedFullTenderInAnswer := true, defendantDepositedTenderInCourt := true, tenderAllegationFoundTrue := true, greaterRelief := GreaterRelief.plaintiff } == Prevailing.defendant
#guard prevailingParty { hasFeeClause := true, defendantAllegedFullTenderInAnswer := true, defendantDepositedTenderInCourt := false, tenderAllegationFoundTrue := true, greaterRelief := GreaterRelief.plaintiff } == Prevailing.plaintiff
#guard prevailingParty { hasFeeClause := true, feeClauseWordingCoversDispute := false, greaterRelief := GreaterRelief.plaintiff } == Prevailing.plaintiff
#guard prevailingParty { hasFeeClause := true, feeClauseWordingCoversDispute := false, eachPartyHadCounsel := true, representationSpecifiedInContract := true, greaterRelief := GreaterRelief.plaintiff } == Prevailing.sectionNotApplicable
#guard prevailingParty { hasFeeClause := true, feeClauseWordingCoversDispute := false, eachPartyHadCounsel := true, representationSpecifiedInContract := false, greaterRelief := GreaterRelief.plaintiff } == Prevailing.plaintiff
#guard netFeeAward { hasFeeClause := true, greaterRelief := GreaterRelief.plaintiff, courtFixedFees := 1000, damagesAwardedToNonPrevailingOnOtherClaims := 999 } == 1
#guard netFeeAward { hasFeeClause := true, greaterRelief := GreaterRelief.plaintiff, courtFixedFees := 1000, damagesAwardedToNonPrevailingOnOtherClaims := 1000 } == 0
#guard netFeeAward { hasFeeClause := true, greaterRelief := GreaterRelief.plaintiff, courtFixedFees := 1000, damagesAwardedToNonPrevailingOnOtherClaims := 1001 } == 0
#guard netFeeAward { hasFeeClause := true, greaterRelief := GreaterRelief.plaintiff, courtFixedFees := 1000 } == 1000
#guard netFeeAward { hasFeeClause := true, courtFixedFees := 1000 } == 0
#guard remainingDamagesToNonPrevailing { hasFeeClause := true, greaterRelief := GreaterRelief.defendant, courtFixedFees := 1000, damagesAwardedToNonPrevailingOnOtherClaims := 1001 } == 1
#guard remainingDamagesToNonPrevailing { hasFeeClause := true, greaterRelief := GreaterRelief.defendant, courtFixedFees := 1000, damagesAwardedToNonPrevailingOnOtherClaims := 1000 } == 0
#guard remainingDamagesToNonPrevailing { hasFeeClause := true, courtFixedFees := 1000, damagesAwardedToNonPrevailingOnOtherClaims := 500 } == 500

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no fee clause (P01): section only applies where the contract provides for fees
#guard (prevailingParty {hasFeeClause := false, greaterRelief := GreaterRelief.plaintiff} == Prevailing.sectionNotApplicable)

-- plaintiff greater relief (P01 P07): party with greater relief prevails
#guard (prevailingParty {hasFeeClause := true, greaterRelief := GreaterRelief.plaintiff} == Prevailing.plaintiff)

-- defendant greater relief (P01 P07): party with greater relief prevails
#guard (prevailingParty {hasFeeClause := true, greaterRelief := GreaterRelief.defendant} == Prevailing.defendant)

-- neither greater relief (P07): no party recovered greater relief
#guard (prevailingParty {hasFeeClause := true, greaterRelief := GreaterRelief.neither} == Prevailing.noPrevailingParty)

-- narrow clause, no counsel (P02): clause construed as applying to entire contract
#guard (prevailingParty {hasFeeClause := true, feeClauseWordingCoversDispute := false, greaterRelief := GreaterRelief.plaintiff} == Prevailing.plaintiff)

-- narrow clause, counsel but not stated in contract (P02): exception needs both counsel and that fact specified in contract
#guard (prevailingParty {hasFeeClause := true, feeClauseWordingCoversDispute := false, eachPartyHadCounsel := true, representationSpecifiedInContract := false, greaterRelief := GreaterRelief.defendant} == Prevailing.defendant)

-- narrow clause, counsel and stated (P02): exception applies, clause not extended to this dispute
#guard (prevailingParty {hasFeeClause := true, feeClauseWordingCoversDispute := false, eachPartyHadCounsel := true, representationSpecifiedInContract := true, greaterRelief := GreaterRelief.plaintiff} == Prevailing.sectionNotApplicable)

-- covering clause, counsel and stated (P01 P02): clause covers the dispute by its own words
#guard (prevailingParty {hasFeeClause := true, feeClauseWordingCoversDispute := true, eachPartyHadCounsel := true, representationSpecifiedInContract := true, greaterRelief := GreaterRelief.plaintiff} == Prevailing.plaintiff)

-- voluntary dismissal (P09): voluntary dismissal means no prevailing party
#guard (prevailingParty {hasFeeClause := true, ending := Ending.voluntaryDismissal, greaterRelief := GreaterRelief.plaintiff} == Prevailing.noPrevailingParty)

-- settlement dismissal (P09): settlement dismissal means no prevailing party
#guard (prevailingParty {hasFeeClause := true, ending := Ending.settlementDismissal, greaterRelief := GreaterRelief.defendant} == Prevailing.noPrevailingParty)

-- court finds no prevailing party (P08): court may determine there is no prevailing party
#guard (prevailingParty {hasFeeClause := true, greaterRelief := GreaterRelief.plaintiff, courtFindsNoPrevailingParty := true} == Prevailing.noPrevailingParty)

-- full tender proven (P10): defendant deemed prevailing on proven tender with deposit
#guard (prevailingParty {hasFeeClause := true, greaterRelief := GreaterRelief.neither, defendantAllegedFullTenderInAnswer := true, defendantDepositedTenderInCourt := true, tenderAllegationFoundTrue := true} == Prevailing.defendant)

-- tender not found true (P10 P07): tender rule needs the allegation found true
#guard (prevailingParty {hasFeeClause := true, greaterRelief := GreaterRelief.neither, defendantAllegedFullTenderInAnswer := true, defendantDepositedTenderInCourt := true, tenderAllegationFoundTrue := false} == Prevailing.noPrevailingParty)

-- tender not deposited (P10 P07): tender rule needs the deposit in court
#guard (prevailingParty {hasFeeClause := true, greaterRelief := GreaterRelief.neither, defendantAllegedFullTenderInAnswer := true, defendantDepositedTenderInCourt := false, tenderAllegationFoundTrue := true} == Prevailing.noPrevailingParty)

-- tender without fee clause (P01 P10): section does not apply without a fee clause
#guard (prevailingParty {hasFeeClause := false, defendantAllegedFullTenderInAnswer := true, defendantDepositedTenderInCourt := true, tenderAllegationFoundTrue := true} == Prevailing.sectionNotApplicable)

-- fees, no other damages (P01 P03): court-fixed fees awarded in full
#guard (netFeeAward {hasFeeClause := true, greaterRelief := GreaterRelief.plaintiff, courtFixedFees := 500000} == 500000)

-- fees exceed damages (P13 P14): 500000 - 200000 = 300000 net
#guard (netFeeAward {hasFeeClause := true, greaterRelief := GreaterRelief.plaintiff, courtFixedFees := 500000, damagesAwardedToNonPrevailingOnOtherClaims := 200000} == 300000 && remainingDamagesToNonPrevailing {hasFeeClause := true, greaterRelief := GreaterRelief.plaintiff, courtFixedFees := 500000, damagesAwardedToNonPrevailingOnOtherClaims := 200000} == 0)

-- fees equal damages (P13 P14): fully offset
#guard (netFeeAward {hasFeeClause := true, greaterRelief := GreaterRelief.plaintiff, courtFixedFees := 500000, damagesAwardedToNonPrevailingOnOtherClaims := 500000} == 0 && remainingDamagesToNonPrevailing {hasFeeClause := true, greaterRelief := GreaterRelief.plaintiff, courtFixedFees := 500000, damagesAwardedToNonPrevailingOnOtherClaims := 500000} == 0)

-- damages one cent over fees (P13): fees deducted from damages, 1 cent left
#guard (netFeeAward {hasFeeClause := true, greaterRelief := GreaterRelief.plaintiff, courtFixedFees := 500000, damagesAwardedToNonPrevailingOnOtherClaims := 500001} == 0 && remainingDamagesToNonPrevailing {hasFeeClause := true, greaterRelief := GreaterRelief.plaintiff, courtFixedFees := 500000, damagesAwardedToNonPrevailingOnOtherClaims := 500001} == 1)

-- fees one cent over damages (P14): net 1 cent to prevailing party
#guard (netFeeAward {hasFeeClause := true, greaterRelief := GreaterRelief.defendant, courtFixedFees := 500000, damagesAwardedToNonPrevailingOnOtherClaims := 499999} == 1 && remainingDamagesToNonPrevailing {hasFeeClause := true, greaterRelief := GreaterRelief.defendant, courtFixedFees := 500000, damagesAwardedToNonPrevailingOnOtherClaims := 499999} == 0)

-- zero fees, damages untouched (P13): nothing to deduct
#guard (remainingDamagesToNonPrevailing {hasFeeClause := true, greaterRelief := GreaterRelief.plaintiff, courtFixedFees := 0, damagesAwardedToNonPrevailingOnOtherClaims := 250000} == 250000)

-- no prevailing party, no fees (P07 P08): fees go only to a prevailing party
#guard (netFeeAward {hasFeeClause := true, greaterRelief := GreaterRelief.neither, courtFixedFees := 500000} == 0)

-- section not applicable, no fees (P01): no fee clause
#guard (netFeeAward {hasFeeClause := false, greaterRelief := GreaterRelief.plaintiff, courtFixedFees := 500000} == 0)

-- tender defendant net fees (P10 P13 P14): 100000 - 30000 = 70000
#guard (netFeeAward {hasFeeClause := true, defendantAllegedFullTenderInAnswer := true, defendantDepositedTenderInCourt := true, tenderAllegationFoundTrue := true, courtFixedFees := 100000, damagesAwardedToNonPrevailingOnOtherClaims := 30000} == 70000)

end CaliforniaLaw.CIV.S1717
