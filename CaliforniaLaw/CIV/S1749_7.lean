/-!
# Civil Code § 1749.7

Status: **passed**

## The law

Stats. 2019, Ch. 635, Sec. 1 (AB 1790, 2019-20 session). In force from 2020-01-01.

**P01** (a) Every marketplace shall ensure that their terms and conditions regarding commercial relationships with marketplace sellers meet all of the following requirements:

**P02** (1) Are drafted in plain and intelligible language.

**P03** (2) Are easily available online for marketplace sellers at all stages of their commercial relationship with the marketplace, including, but not limited to, during the stage prior to the formation of a contract.

**P04** (3) Set out the grounds for decisions to retain, or refuse to disburse, funds in its possession belonging to a marketplace
seller pending investigation or resolution of a dispute between the marketplace and the marketplace seller and the grounds for suspending or terminating a marketplace seller from participating in the marketplace.

**P05** (b) If a marketplace permits
a marketplace seller to pay the marketplace to influence search results through ranking or preferential placement within the marketplace of tangible personal property or services sold by marketplace sellers through the marketplace, the marketplace, in its terms and conditions or policies, shall describe those possibilities and
the effects of
such payment on the ranking or preferential placement, and either (1) the price of that ranking or preferential placement or (2) how a marketplace seller may obtain written price information for such ranking or preferential placement.

**P06** (c) If a marketplace decides to suspend or
terminate a marketplace seller based upon an alleged violation of law or a term, condition, or policy of the marketplace, the marketplace shall provide the marketplace seller, without undue delay, with a written statement of reasons for that decision.

**P07** The written statement of reasons shall, at a minimum, do all of the following:

**P08** (1) Without disclosing information that would result in the disclosure of any proprietary, confidential, or trade secret information, or disclosing information that would hinder any investigation or prevention of deceptive, fraudulent, or illegal activity, describe the facts and circumstances that led to the decision unless the marketplace reasonably believes that giving a written statement of reasons could negatively impact the safety or property of another user or the marketplace itself.

**P09** (2) Identify the term, condition, or policy that serves as the basis for the suspension or termination.

**P10** (3) Explain whether or not the decision may be appealed, and, if so, the procedure for such an appeal.

**P11** (d) For purposes of this section,
the following definitions shall apply:

**P12** (1) “Marketplace” means a physical or electronic place, including, but not limited to, a store, booth, internet website, catalog, television or radio broadcast, or a dedicated sales software application, that sells or offers for retail
sale services or tangible personal property for delivery in this state and has an agreement with a marketplace seller to make retail sales of services or tangible personal property through that marketplace, regardless of whether the tangible personal property or the marketplace has a physical presence in the state.

**P13** (2) “Marketplace seller” means a person residing in the state who has an agreement with a marketplace and makes retail sales of services or tangible personal property through a marketplace owned, operated, or controlled by that marketplace.

**P14** (3) “Ranking” means the relative prominence given to the
tangible personal property or services offered to consumers through a marketplace, as organized or communicated to those consumers by the marketplace, irrespective of the technological means used for that organization or communication.
-/

/-!
## Choices made where the text is open

- In (c)(1), does the "unless the marketplace reasonably believes ..." exception excuse only the description of facts, or the whole written statement of reasons? I read it as excusing only the fact description.
- "Plain and intelligible language", "easily available" and "without undue delay" are judgment calls left to a court; they are taken as given Boolean facts.
- Are the "describe the facts" duty and its carve-outs for confidential or investigation-hindering information met by one fact (statementDescribesFacts)? I assumed yes, as the header does.
- (a)(3) is read as requiring both the funds-withholding grounds and the suspension/termination grounds.
- Is the written statement required to be given when the marketplace reasonably fears harm? I assumed it is still required.
- P08's "unless the marketplace reasonably believes that giving a written statement of reasons could negatively impact safety or property" may excuse only the facts description in (c)(1), or the whole written statement; so a suspension with the safety belief and no statement at all is left out.
- Whether the statement-of-reasons duty is met (true) when the place is not a marketplace or the person is not a marketplace seller is not stated directly; left out.
-/

/-!
## Points a checker marked as unclear or missing

- P08's 'unless the marketplace reasonably believes...' could excuse the whole written statement, or only the description of facts in (1). The code excuses only the facts description and still requires the statement itself, the basis (P09), and the appeal explanation (P10). That is the closer reading of where the clause sits.
- P08's limits on disclosing proprietary or investigation-hindering information are folded into statementDescribesFacts, so they cannot be checked separately.
- P12's 'for delivery in this state' and P13's 'residing in the state' and 'owned, operated, or controlled by that marketplace' are folded into the single inputs isMarketplace and sellerIsMarketplaceSeller, so these elements cannot be tested separately.
-/

namespace CaliforniaLaw.CIV.S1749_7

/-- Facts about a marketplace and one of its sellers (P01-P14). -/
structure Case where
  /-- The place sells or offers retail sales of services or tangible personal property for delivery in California, under an agreement with a marketplace seller, so it is a "marketplace" (P12). -/
  isMarketplace : Bool := true
  /-- The seller resides in California and has an agreement with the marketplace to make retail sales through it, so is a "marketplace seller" (P13). -/
  sellerIsMarketplaceSeller : Bool := true
  /-- The terms and conditions are drafted in plain and intelligible language (P02). -/
  termsPlainLanguage : Bool := false
  /-- The terms are easily available online to sellers at all stages, including before a contract is formed (P03). -/
  termsEasilyAvailableAllStages : Bool := false
  /-- The terms set out the grounds for retaining or refusing to disburse seller funds pending investigation or dispute (P04). -/
  termsSetGroundsForWithholdingFunds : Bool := false
  /-- The terms set out the grounds for suspending or terminating a seller (P04). -/
  termsSetGroundsForSuspension : Bool := false
  /-- The marketplace permits sellers to pay to influence search ranking or preferential placement (P05). -/
  permitsPaidRanking : Bool := false
  /-- The terms or policies describe the paid-ranking possibilities and the effects of payment on ranking (P05). -/
  describesPaidRankingAndEffects : Bool := false
  /-- The terms or policies state the price of the paid ranking, or how a seller may obtain written price information (P05). -/
  statesPaidRankingPriceOrHowToGet : Bool := false
  /-- The marketplace decided to suspend or terminate the seller based on an alleged violation of law or of a term, condition, or policy (P06). -/
  suspendedOrTerminatedForAllegedViolation : Bool := false
  /-- A written statement of reasons was given to the seller without undue delay (P06). -/
  statementGivenWithoutUndueDelay : Bool := false
  /-- The marketplace reasonably believes a written statement of reasons could negatively impact the safety or property of another user or the marketplace (P08). -/
  reasonablyBelievesStatementHarmsSafetyOrProperty : Bool := false
  /-- The statement describes the facts and circumstances behind the decision, while withholding proprietary, confidential, trade secret, or investigation-hindering information (P08). -/
  statementDescribesFacts : Bool := false
  /-- The statement identifies the term, condition, or policy that is the basis for the decision (P09). -/
  statementIdentifiesBasis : Bool := false
  /-- The statement explains whether the decision may be appealed and, if so, the procedure (P10). -/
  statementExplainsAppeal : Bool := false
  deriving DecidableEq, Repr

/- Helper: both defined terms (P12, P13) are met, so the duties apply. -/
def dutiesApply (c : Case) : Bool := c.isMarketplace && c.sellerIsMarketplaceSeller

/- (a) "Every marketplace shall ensure that their terms and conditions regarding commercial
   relationships with marketplace sellers meet all of the following requirements: (1) Are drafted
   in plain and intelligible language. (2) Are easily available online ... at all stages ...
   (3) Set out the grounds for decisions to retain, or refuse to disburse, funds ... and the
   grounds for suspending or terminating a marketplace seller"
   (b) "If a marketplace permits a marketplace seller to pay the marketplace to influence search
   results ... the marketplace, in its terms and conditions or policies, shall describe those
   possibilities and the effects of such payment ..., and either (1) the price ... or (2) how a
   marketplace seller may obtain written price information"
   Reading: (a)(3) needs both the funds grounds and the suspension grounds ("and"). -/
/-- True if the marketplace meets the duties in P01 to P05 on terms and conditions (subdivisions (a) and (b)). It does NOT cover the written statement of reasons. Not a marketplace or seller means true (no duty). -/
def termsDutiesMet (c : Case) : Bool :=
  if dutiesApply c then
    c.termsPlainLanguage && c.termsEasilyAvailableAllStages
      && c.termsSetGroundsForWithholdingFunds && c.termsSetGroundsForSuspension
      && (!c.permitsPaidRanking
          || (c.describesPaidRankingAndEffects && c.statesPaidRankingPriceOrHowToGet))
  else true

/- (c) "If a marketplace decides to suspend or terminate a marketplace seller based upon an alleged
   violation of law or a term, condition, or policy of the marketplace, the marketplace shall
   provide the marketplace seller, without undue delay, with a written statement of reasons for
   that decision. The written statement of reasons shall, at a minimum, do all of the following:
   (1) ... describe the facts and circumstances that led to the decision unless the marketplace
   reasonably believes that giving a written statement of reasons could negatively impact the
   safety or property of another user or the marketplace itself. (2) Identify the term, condition, or policy ... (3) Explain whether or not the decision may be appealed, and, if so, the procedure"
   Reading (unclear): the "unless" excuses only the fact-description item (1); the statement
   itself, (2) and (3) are still required. -/
/-- True if the marketplace has met the duties on a suspension or termination, namely a timely written statement of reasons with the contents in P08 to P10 (subdivision (c)). True when no such decision was made. It does NOT cover the terms and conditions duties. -/
def statementOfReasonsDutyMet (c : Case) : Bool :=
  if !dutiesApply c || !c.suspendedOrTerminatedForAllegedViolation then true
  else
    c.statementGivenWithoutUndueDelay
      && (c.reasonablyBelievesStatementHarmsSafetyOrProperty || c.statementDescribesFacts)
      && c.statementIdentifiesBasis && c.statementExplainsAppeal

-- Tests
#guard termsDutiesMet { isMarketplace := false } = true
#guard termsDutiesMet { sellerIsMarketplaceSeller := false } = true
#guard termsDutiesMet {} = false
#guard termsDutiesMet { termsPlainLanguage := true, termsEasilyAvailableAllStages := true,termsSetGroundsForWithholdingFunds := true, termsSetGroundsForSuspension := true } = true
#guard termsDutiesMet { termsPlainLanguage := true, termsEasilyAvailableAllStages := true,termsSetGroundsForWithholdingFunds := true, termsSetGroundsForSuspension := false } = false
#guard termsDutiesMet { termsPlainLanguage := true, termsEasilyAvailableAllStages := true,termsSetGroundsForWithholdingFunds := true, termsSetGroundsForSuspension := true,permitsPaidRanking := true } = false
#guard termsDutiesMet { termsPlainLanguage := true, termsEasilyAvailableAllStages := true,termsSetGroundsForWithholdingFunds := true, termsSetGroundsForSuspension := true,permitsPaidRanking := true, describesPaidRankingAndEffects := true,statesPaidRankingPriceOrHowToGet := true } = true
#guard statementOfReasonsDutyMet {} = true
#guard statementOfReasonsDutyMet { suspendedOrTerminatedForAllegedViolation := true } = false
#guard statementOfReasonsDutyMet { suspendedOrTerminatedForAllegedViolation := true,statementGivenWithoutUndueDelay := true, statementDescribesFacts := true,statementIdentifiesBasis := true, statementExplainsAppeal := true } = true
#guard statementOfReasonsDutyMet { suspendedOrTerminatedForAllegedViolation := true,statementGivenWithoutUndueDelay := true, reasonablyBelievesStatementHarmsSafetyOrProperty := true,statementIdentifiesBasis := true, statementExplainsAppeal := true } = true
#guard statementOfReasonsDutyMet { suspendedOrTerminatedForAllegedViolation := true,statementGivenWithoutUndueDelay := true, statementDescribesFacts := true,statementIdentifiesBasis := true, statementExplainsAppeal := false } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all four terms requirements met, no paid ranking (P01 P02 P03 P04): all of (a)(1)-(3) met; (b) not triggered
#guard (termsDutiesMet {termsPlainLanguage := true, termsEasilyAvailableAllStages := true, termsSetGroundsForWithholdingFunds := true, termsSetGroundsForSuspension := true} == true)

-- terms not in plain language (P01 P02): (a)(1) requires plain and intelligible language
#guard (termsDutiesMet {termsPlainLanguage := false, termsEasilyAvailableAllStages := true, termsSetGroundsForWithholdingFunds := true, termsSetGroundsForSuspension := true} == false)

-- terms not easily available at all stages (P01 P03): (a)(2) requires availability at all stages
#guard (termsDutiesMet {termsPlainLanguage := true, termsEasilyAvailableAllStages := false, termsSetGroundsForWithholdingFunds := true, termsSetGroundsForSuspension := true} == false)

-- no grounds for withholding funds (P01 P04): (a)(3) requires grounds for retaining funds
#guard (termsDutiesMet {termsPlainLanguage := true, termsEasilyAvailableAllStages := true, termsSetGroundsForWithholdingFunds := false, termsSetGroundsForSuspension := true} == false)

-- no grounds for suspension (P01 P04): (a)(3) also requires grounds for suspending or terminating
#guard (termsDutiesMet {termsPlainLanguage := true, termsEasilyAvailableAllStages := true, termsSetGroundsForWithholdingFunds := true, termsSetGroundsForSuspension := false} == false)

-- paid ranking fully described with price info (P01 P05): (b) met: description, effects, and price or how to get it
#guard (termsDutiesMet {termsPlainLanguage := true, termsEasilyAvailableAllStages := true, termsSetGroundsForWithholdingFunds := true, termsSetGroundsForSuspension := true, permitsPaidRanking := true, describesPaidRankingAndEffects := true, statesPaidRankingPriceOrHowToGet := true} == true)

-- paid ranking without price info (P05): (b) requires price or how to obtain written price info
#guard (termsDutiesMet {termsPlainLanguage := true, termsEasilyAvailableAllStages := true, termsSetGroundsForWithholdingFunds := true, termsSetGroundsForSuspension := true, permitsPaidRanking := true, describesPaidRankingAndEffects := true, statesPaidRankingPriceOrHowToGet := false} == false)

-- paid ranking without description (P05): (b) requires describing the possibilities and effects
#guard (termsDutiesMet {termsPlainLanguage := true, termsEasilyAvailableAllStages := true, termsSetGroundsForWithholdingFunds := true, termsSetGroundsForSuspension := true, permitsPaidRanking := true, describesPaidRankingAndEffects := false, statesPaidRankingPriceOrHowToGet := true} == false)

-- paid ranking fine but terms not plain (P02 P05): (b) compliance does not cure (a)(1) failure
#guard (termsDutiesMet {termsPlainLanguage := false, termsEasilyAvailableAllStages := true, termsSetGroundsForWithholdingFunds := true, termsSetGroundsForSuspension := true, permitsPaidRanking := true, describesPaidRankingAndEffects := true, statesPaidRankingPriceOrHowToGet := true} == false)

-- not a marketplace, nothing done (P01 P12): duties fall only on a marketplace
#guard (termsDutiesMet {isMarketplace := false} == true)

-- no decision to suspend (P06): (c) triggered only by a suspension or termination decision
#guard (statementOfReasonsDutyMet {} == true)

-- suspended, no statement given (P06): written statement required without undue delay
#guard (statementOfReasonsDutyMet {suspendedOrTerminatedForAllegedViolation := true} == false)

-- suspended, complete statement (P06 P07 P08 P09 P10): all minimum contents present and timely
#guard (statementOfReasonsDutyMet {suspendedOrTerminatedForAllegedViolation := true, statementGivenWithoutUndueDelay := true, statementDescribesFacts := true, statementIdentifiesBasis := true, statementExplainsAppeal := true} == true)

-- statement missing basis (P09): (c)(2) must identify the term or policy
#guard (statementOfReasonsDutyMet {suspendedOrTerminatedForAllegedViolation := true, statementGivenWithoutUndueDelay := true, statementDescribesFacts := true, statementIdentifiesBasis := false, statementExplainsAppeal := true} == false)

-- statement missing appeal explanation (P10): (c)(3) must explain whether appeal is available
#guard (statementOfReasonsDutyMet {suspendedOrTerminatedForAllegedViolation := true, statementGivenWithoutUndueDelay := true, statementDescribesFacts := true, statementIdentifiesBasis := true, statementExplainsAppeal := false} == false)

-- statement missing facts, no safety belief (P08): (c)(1) must describe facts unless the safety exception applies
#guard (statementOfReasonsDutyMet {suspendedOrTerminatedForAllegedViolation := true, statementGivenWithoutUndueDelay := true, statementDescribesFacts := false, statementIdentifiesBasis := true, statementExplainsAppeal := true} == false)

-- statement missing facts, safety belief (P08 P09 P10): the unless clause excuses describing facts; other items given
#guard (statementOfReasonsDutyMet {suspendedOrTerminatedForAllegedViolation := true, statementGivenWithoutUndueDelay := true, reasonablyBelievesStatementHarmsSafetyOrProperty := true, statementDescribesFacts := false, statementIdentifiesBasis := true, statementExplainsAppeal := true} == true)

-- complete statement even though terms deficient (P06 P07): statement duty is separate from terms duty
#guard (statementOfReasonsDutyMet {termsPlainLanguage := false, suspendedOrTerminatedForAllegedViolation := true, statementGivenWithoutUndueDelay := true, statementDescribesFacts := true, statementIdentifiesBasis := true, statementExplainsAppeal := true} == true)

-- complete statement but given with undue delay (P06): statement must be provided without undue delay
#guard (statementOfReasonsDutyMet {suspendedOrTerminatedForAllegedViolation := true, statementGivenWithoutUndueDelay := false, statementDescribesFacts := true, statementIdentifiesBasis := true, statementExplainsAppeal := true} == false)

end CaliforniaLaw.CIV.S1749_7
