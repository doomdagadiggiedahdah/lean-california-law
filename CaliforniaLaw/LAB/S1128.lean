/-!
# Labor Code § 1128

Status: **passed**

## The law

Stats. 1986, Ch. 1211, Sec. 2. In force from between 1986-01-01 and 1988-01-01 (exact day not in files).

**P01** (a) Where a party to a collective bargaining agreement prevails in a court action to compel arbitration of disputes concerning the collective bargaining agreement, the court shall award attorney’s fees to the prevailing party unless the other party has raised substantial and credible issues involving complex or significant questions of law or fact regarding whether or not the dispute is arbitrable under the agreement.

**P02** If the dispute is later found to be not arbitrable under the collective bargaining agreement, any award made pursuant to this subdivision shall be vacated and those sums paid to satisfy the award shall be reimbursed to the payor.

**P03** (b) Where a party to a collective bargaining agreement appeals the decision of an arbitrator regarding disputes concerning the collective bargaining agreement, the court shall award attorney’s fees to the prevailing appellee unless the appellant has raised substantial issues involving complex or significant questions of law.

**P04** (c) Where a party to a collective bargaining agreement prevails in a court action to compel compliance with the decision or award of an arbitrator or a grievance panel regarding disputes concerning the collective bargaining agreement, the court shall award attorney’s fees to the prevailing party unless the other party has raised substantial issues involving complex or significant questions of law.

**P05** (d) This section shall not apply to public employment.
-/

/-!
## Choices made where the text is open

- P02: "any award made" — I read it as an award that mustAwardFees requires. Should it also cover an award actually made by a court even where the section did not require it?
- P01/P03/P04: the header has one flag for the opponent's substantial issues. P01 says "substantial and credible issues ... of law or fact" and P03/P04 say "substantial issues ... of law". I treated them as the same flag.
- P01/P03/P04: "prevailing party" in P01 and P04 versus "prevailing appellee" in P03 are both taken from seekerPrevailed.
- P05: "public employment" is taken from the publicEmployment flag. Whether a given dispute counts is left to a court.
- Whether awardVacatedAndReimbursed is true when the later-non-arbitrable compel-arbitration case had no fee award required (e.g. opponent raised substantial issues, seeker did not prevail, or public employment).
- In an appeal (P03), whether the CBA-party condition attaches to the appellant rather than the appellee seeking fees (partyToCba false for appellee).
- Whether laterFoundNotArbitrable changes mustAwardFees for a compel-arbitration case.
-/

/-!
## Points a checker marked as unclear or missing

- one flag, opponentRaisedSubstantialIssues, stands for three different tests. (a) needs 'substantial and credible' issues of law or fact on arbitrability; (b) and (c) need 'substantial' issues of law only. The doc comment says the caller applies the right test for each proceeding. If the flag is set by one shared test, then a fact-only issue under (b) or (c), or a substantial-but-not-credible issue under (a), would be handled wrongly.
- for P02, awardVacatedAndReimbursed assumes an award exists exactly when mustAwardFees is true. That is a fair reading.
- under (b), fees go only to the prevailing appellee. seekerPrevailed is documented as 'the appellee in an appeal', but no fact records whether the seeker is the appellant or the appellee. An appellant who wins could be entered as seekerPrevailed=true and would get fees, which (b) does not require.
-/

namespace CaliforniaLaw.LAB.S1128

/-- Kind of court proceeding. -/
inductive Proceeding where
  /-- Court action to compel arbitration of disputes under the collective bargaining agreement (P01). -/
  | compelArbitration
  /-- Appeal of an arbitrator's decision on such disputes (P03). -/
  | appealArbitratorDecision
  /-- Court action to compel compliance with an arbitrator's or grievance panel's decision or award (P04). -/
  | compelCompliance
  /-- Any other proceeding. -/
  | other
  deriving DecidableEq, Repr

/-- A court proceeding under a collective bargaining agreement (LAB 1128). -/
structure Case where
  /-- Kind of proceeding. -/
  proceeding : Proceeding := Proceeding.other
  /-- The party seeking fees is a party to the collective bargaining agreement (P01, P03, P04). -/
  partyToCba : Bool := false
  /-- The party seeking fees prevailed (the moving party in compel actions; the appellee in an appeal) (P01, P03, P04). -/
  seekerPrevailed : Bool := false
  /-- The opposing party raised substantial issues involving complex or significant questions of law (and for compelArbitration, substantial and credible issues of law or fact on arbitrability) (P01, P03, P04). -/
  opponentRaisedSubstantialIssues : Bool := false
  /-- The dispute involves public employment (P05). -/
  publicEmployment : Bool := false
  /-- For an award under compelArbitration: the dispute was later found not arbitrable (P02). -/
  laterFoundNotArbitrable : Bool := false
  deriving DecidableEq, Repr

/-- True if the court shall award attorney's fees to the seeker. False means this section does not require it; it does not say fees are barred. Does not cover amount. -/
/- (a) "the court shall award attorney's fees to the prevailing party unless the other party has raised substantial and credible issues ..."
   (b) "the court shall award attorney's fees to the prevailing appellee unless the appellant has raised substantial issues ..."
   (c) "the court shall award attorney's fees to the prevailing party unless the other party has raised substantial issues ..."
   (d) "This section shall not apply to public employment."
   The "unless" attaches to the duty to award; the header flag covers all three variants. -/
def mustAwardFees (c : Case) : Bool :=
  c.partyToCba && c.seekerPrevailed
    && (c.proceeding != Proceeding.other)
    && !c.opponentRaisedSubstantialIssues
    && !c.publicEmployment

/-- True if a fee award made under the compelArbitration provision must be vacated and sums paid reimbursed to the payor. -/
/- "If the dispute is later found to be not arbitrable under the collective bargaining agreement, any award made
   pursuant to this subdivision shall be vacated and those sums paid ... reimbursed to the payor."
   Reading: an award exists when mustAwardFees holds (plainest; see the open points above). -/
def awardVacatedAndReimbursed (c : Case) : Bool :=
  c.proceeding == Proceeding.compelArbitration && c.laterFoundNotArbitrable && mustAwardFees c

#guard mustAwardFees ({ proceeding := .compelArbitration, partyToCba := true, seekerPrevailed := true } : Case) == true
#guard mustAwardFees ({ proceeding := .appealArbitratorDecision, partyToCba := true, seekerPrevailed := true } : Case) == true
#guard mustAwardFees ({ proceeding := .compelCompliance, partyToCba := true, seekerPrevailed := true } : Case) == true
#guard mustAwardFees ({ proceeding := .compelCompliance, partyToCba := true, seekerPrevailed := true, opponentRaisedSubstantialIssues := true } : Case) == false
#guard mustAwardFees ({ proceeding := .compelArbitration, partyToCba := true, seekerPrevailed := true, publicEmployment := true } : Case) == false
#guard mustAwardFees ({ proceeding := .other, partyToCba := true, seekerPrevailed := true } : Case) == false
#guard mustAwardFees ({ proceeding := .compelArbitration, partyToCba := true, seekerPrevailed := false } : Case) == false
#guard mustAwardFees ({ proceeding := .compelArbitration, partyToCba := false, seekerPrevailed := true } : Case) == false
#guard awardVacatedAndReimbursed ({ proceeding := .compelArbitration, partyToCba := true, seekerPrevailed := true, laterFoundNotArbitrable := true } : Case) == true
#guard awardVacatedAndReimbursed ({ proceeding := .compelArbitration, partyToCba := true, seekerPrevailed := true } : Case) == false
#guard awardVacatedAndReimbursed ({ proceeding := .compelCompliance, partyToCba := true, seekerPrevailed := true, laterFoundNotArbitrable := true } : Case) == false
#guard awardVacatedAndReimbursed ({ proceeding := .compelArbitration, partyToCba := true, seekerPrevailed := true, opponentRaisedSubstantialIssues := true, laterFoundNotArbitrable := true } : Case) == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- compel arbitration, prevailing CBA party, no substantial issues (P01): court shall award fees to prevailing party
#guard (mustAwardFees {proceeding := Proceeding.compelArbitration, partyToCba := true, seekerPrevailed := true} == true)

-- compel arbitration, opponent raised substantial issues (P01): unless exception
#guard (mustAwardFees {proceeding := Proceeding.compelArbitration, partyToCba := true, seekerPrevailed := true, opponentRaisedSubstantialIssues := true} == false)

-- compel arbitration, did not prevail (P01): only the prevailing party
#guard (mustAwardFees {proceeding := Proceeding.compelArbitration, partyToCba := true, seekerPrevailed := false} == false)

-- compel arbitration, not party to CBA (P01): requires a party to the CBA
#guard (mustAwardFees {proceeding := Proceeding.compelArbitration, partyToCba := false, seekerPrevailed := true} == false)

-- compel arbitration, public employment (P01 P05): section does not apply to public employment
#guard (mustAwardFees {proceeding := Proceeding.compelArbitration, partyToCba := true, seekerPrevailed := true, publicEmployment := true} == false)

-- appeal, prevailing appellee, no substantial issues (P03): fees to prevailing appellee
#guard (mustAwardFees {proceeding := Proceeding.appealArbitratorDecision, partyToCba := true, seekerPrevailed := true} == true)

-- appeal, appellant raised substantial issues (P03): exception in (b)
#guard (mustAwardFees {proceeding := Proceeding.appealArbitratorDecision, partyToCba := true, seekerPrevailed := true, opponentRaisedSubstantialIssues := true} == false)

-- appeal, appellee did not prevail (P03): only prevailing appellee
#guard (mustAwardFees {proceeding := Proceeding.appealArbitratorDecision, partyToCba := true, seekerPrevailed := false} == false)

-- compel compliance, prevailing, no issues (P04): fees to prevailing party
#guard (mustAwardFees {proceeding := Proceeding.compelCompliance, partyToCba := true, seekerPrevailed := true} == true)

-- compel compliance, substantial issues raised (P04): exception in (c)
#guard (mustAwardFees {proceeding := Proceeding.compelCompliance, partyToCba := true, seekerPrevailed := true, opponentRaisedSubstantialIssues := true} == false)

-- compel compliance, public employment (P04 P05): not public employment
#guard (mustAwardFees {proceeding := Proceeding.compelCompliance, partyToCba := true, seekerPrevailed := true, publicEmployment := true} == false)

-- other proceeding (P01 P03 P04): not one of the covered actions
#guard (mustAwardFees {proceeding := Proceeding.other, partyToCba := true, seekerPrevailed := true} == false)

-- compel arbitration award, later not arbitrable (P01 P02): award vacated and reimbursed
#guard (awardVacatedAndReimbursed {proceeding := Proceeding.compelArbitration, partyToCba := true, seekerPrevailed := true, laterFoundNotArbitrable := true} == true)

-- compel arbitration award, not later found non-arbitrable (P02): condition not met
#guard (awardVacatedAndReimbursed {proceeding := Proceeding.compelArbitration, partyToCba := true, seekerPrevailed := true, laterFoundNotArbitrable := false} == false)

-- compel compliance award, not vacated by P02 (P02 P04): P02 applies only to awards under subdivision (a)
#guard (awardVacatedAndReimbursed {proceeding := Proceeding.compelCompliance, partyToCba := true, seekerPrevailed := true, laterFoundNotArbitrable := true} == false)

end CaliforniaLaw.LAB.S1128
