/-!
# Code of Civil Procedure § 425.17

Status: **passed**

## The law

Stats. 2011, Ch. 296, Sec. 36.5 (AB 1023, 2011-12 session). In force from 2012-01-01.

**P01** (a) The Legislature finds and declares that there has been a disturbing abuse of Section 425.16, the California Anti-SLAPP Law, which has undermined the exercise of the constitutional rights of freedom of speech and petition for the redress of grievances, contrary to the purpose and intent of Section 425.16.

**P02** The Legislature finds and declares that it is in the public interest to encourage continued
participation in matters of public significance, and that this participation should not be chilled through abuse of the judicial process or Section 425.16.

**P03** (b) Section 425.16 does not apply to any action brought solely in the public interest or on behalf of the general public if all of the following conditions exist:

**P04** (1) The plaintiff does not seek any relief greater than or different from the relief sought for the general public or a class of which the plaintiff is a member.

**P05** A claim for attorney’s fees, costs, or penalties does not constitute greater or different relief for purposes of this subdivision.

**P06** (2) The action, if successful, would enforce an important right affecting the public interest, and would confer a significant benefit, whether pecuniary or nonpecuniary, on the general public or a large class of
persons.

**P07** (3) Private enforcement is necessary and places a disproportionate financial burden on the plaintiff in relation to the plaintiff’s stake in the matter.

**P08** (c) Section 425.16 does not apply to any cause of action brought against a person primarily engaged in the business of selling or leasing goods or services, including, but not limited to, insurance, securities, or financial instruments, arising from any statement or conduct by that person if both of the following conditions exist:

**P09** (1) The statement or conduct consists of representations of fact about that person’s or a business competitor’s business operations, goods, or services, that is made for the purpose of obtaining approval for, promoting, or securing sales or leases of, or commercial transactions in, the person’s goods or services, or the statement
or conduct was made in the course of delivering the person’s goods or services.

**P10** (2) The intended audience is an actual or potential buyer or customer, or a person likely to repeat the statement to, or otherwise influence, an actual or potential buyer or customer, or the statement or conduct arose out of or within the context of a regulatory approval process, proceeding, or investigation, except where the statement or conduct was made by a telephone corporation in the course of a proceeding before the California Public Utilities Commission and is the subject of a lawsuit brought by a competitor, notwithstanding that the conduct or statement concerns an important public issue.

**P11** (d) Subdivisions (b) and (c) do not apply to any of the following:

**P12** (1) Any person enumerated in subdivision (b) of Section 2 of Article I of the
California Constitution or Section 1070 of the Evidence Code, or any person engaged in the dissemination of ideas or expression in any book or academic journal, while engaged in the gathering, receiving, or processing of information for communication to the public.

**P13** (2) Any action against any person or entity based upon the creation, dissemination, exhibition, advertisement, or other similar promotion of any dramatic, literary, musical, political, or artistic work, including, but not limited to, a motion picture or television program, or an article published in a newspaper or magazine of general circulation.

**P14** (3) Any nonprofit organization that receives more than 50 percent of its annual revenues from federal, state, or local government grants, awards, programs, or reimbursements for services rendered.

**P15** (e) If any trial
court denies a special motion to strike on the grounds that the action or cause of action is exempt pursuant to this section, the appeal provisions in subdivision (i) of Section 425.16 and paragraph (13) of subdivision (a) of Section 904.1 do not apply to that action or cause of action.
-/

/-!
## Choices made where the text is open

- The telephone-corporation exception in (c)(2) could remove only the "regulatory approval process" alternative, or all of condition (2). The header has one combined fact for both alternatives, so I applied the exception to the whole of condition (2). Please confirm.
- "Primarily engaged in the business of selling or leasing goods or services" and "important right affecting the public interest" are court judgments. I took them from the header facts as given.
- In (c)(1), the clause "or the statement or conduct was made in the course of delivering the person's goods or services" is read as an alternative to the representation clause. I assume the header's commercialRepresentation already covers both.
- The (d) carve-outs are read to defeat both (b) and (c) exemptions, making 425.16 apply. The carve-outs are not tied to a particular defendant type, e.g. (d)(2) applies to "any action" about an artistic work.
- Whether the (d)(3) government-funded nonprofit carve-out applies to a public-interest action under (b) based on the defendant's status, or refers to the plaintiff.
-/

/-!
## Points a checker marked as unclear or missing

- P10 — the telephone-corporation/CPUC/competitor exception is applied to defeat all of condition (2), including the buyer/customer-audience branch; it could instead attach only to the regulatory-proceeding branch. Code's choice is a fair reading.
- P14 — 'any nonprofit organization' receiving >50% government revenue is modeled as the defendant; the text doesn't say whether it is the plaintiff or defendant.
- P08 'arising from any statement or conduct by that person' has no separate fact; assumed by commercialRepresentation.
- P15 (no appeal under 425.16(i)/904.1(a)(13) on exemption-based denial) is not modeled.
-/

namespace CaliforniaLaw.CCP.S425_17

/-- Facts about an action in which a special motion to strike under CCP 425.16 is made (CCP 425.17). -/
structure Case where
  /-- Action brought solely in the public interest or on behalf of the general public (P03). -/
  solelyPublicInterest : Bool := false
  /-- Plaintiff seeks no relief greater or different from that for the general public or class; attorney's fees, costs, penalties do not count (P04, P05). -/
  noGreaterRelief : Bool := false
  /-- Action if successful would enforce an important right affecting the public interest and confer a significant benefit on the general public or large class (P06). -/
  importantPublicRight : Bool := false
  /-- Private enforcement is necessary and places a disproportionate financial burden on the plaintiff (P07). -/
  privateEnforcementNeeded : Bool := false
  /-- Defendant is primarily engaged in the business of selling or leasing goods or services (P08). -/
  defendantSellsGoodsOrServices : Bool := false
  /-- Statement or conduct is representations of fact about the defendant's or a competitor's business, goods or services, made to promote or secure sales/transactions, or made in delivering goods or services (P09). -/
  commercialRepresentation : Bool := false
  /-- Intended audience is an actual or potential buyer or customer or a person likely to influence one, or the statement arose in a regulatory approval process or investigation (P10). -/
  commercialAudienceOrRegulatory : Bool := false
  /-- Exception: made by a telephone corporation in a CPUC proceeding and subject of a competitor's lawsuit (P10). -/
  telephoneCorpCPUCCompetitorSuit : Bool := false
  /-- Defendant is a journalist-type person under Cal. Const. art. I §2(b) or Evid. Code 1070, or engaged in disseminating ideas in a book or academic journal, while gathering/receiving/processing information for public communication (P12). -/
  newsgathererOrAcademic : Bool := false
  /-- Action is based on creation, dissemination, exhibition, advertisement or promotion of a dramatic, literary, musical, political or artistic work (P13). -/
  artisticWorkAction : Bool := false
  /-- Defendant is a nonprofit receiving more than 50 percent of annual revenue from government grants, awards, programs or reimbursements for services (P14). -/
  govFundedNonprofit : Bool := false
  deriving DecidableEq, Repr

/-- Public-interest exemption, subdivision (b): all of the conditions. -/
/- "Section 425.16 does not apply to any action brought solely in the public interest or on behalf of the
   general public if all of the following conditions exist: (1) ... no relief greater or different ...
   (2) ... important right ... significant benefit ... (3) Private enforcement is necessary ..." -/
def publicInterestExempt (c : Case) : Bool :=
  c.solelyPublicInterest && c.noGreaterRelief && c.importantPublicRight && c.privateEnforcementNeeded

/-- Commercial speech exemption, subdivision (c): both conditions. -/
/- "does not apply to any cause of action brought against a person primarily engaged in the business of
   selling or leasing goods or services ... if both of the following conditions exist: (1) representations
   of fact ... (2) The intended audience is ... buyer or customer ..., or ... regulatory approval process ...,
   except where the statement or conduct was made by a telephone corporation in the course of a proceeding
   before the [CPUC] and is the subject of a lawsuit brought by a competitor".
   Reading (unclear): the "except where" clause removes the whole of condition (2). -/
def commercialExempt (c : Case) : Bool :=
  c.defendantSellsGoodsOrServices && c.commercialRepresentation
    && c.commercialAudienceOrRegulatory && !c.telephoneCorpCPUCCompetitorSuit

/-- True if Section 425.16 (anti-SLAPP) does NOT apply to the action because of the exemptions in subdivisions (b) or (c), after the subdivision (d) carve-outs. Does NOT cover appeal rights under (e). -/
/- "(d) Subdivisions (b) and (c) do not apply to any of the following: (1) [news gatherers / academic
   writers] ... (2) Any action ... based upon the creation, dissemination ... of any dramatic, literary,
   musical, political, or artistic work ... (3) Any nonprofit organization that receives more than 50
   percent of its annual revenues from ... government ..."
   Any one carve-out defeats both exemptions. -/
def antiSlappExempt (c : Case) : Bool :=
  (publicInterestExempt c || commercialExempt c)
    && !c.newsgathererOrAcademic && !c.artisticWorkAction && !c.govFundedNonprofit

def allB : Case :=
  { solelyPublicInterest := true, noGreaterRelief := true, importantPublicRight := true, privateEnforcementNeeded := true }

def allC : Case :=
  { defendantSellsGoodsOrServices := true, commercialRepresentation := true, commercialAudienceOrRegulatory := true }

#guard antiSlappExempt allB == true
#guard antiSlappExempt { allB with solelyPublicInterest := false } == false
#guard antiSlappExempt { allB with noGreaterRelief := false } == false
#guard antiSlappExempt { allB with importantPublicRight := false } == false
#guard antiSlappExempt { allB with privateEnforcementNeeded := false } == false
#guard antiSlappExempt allC == true
#guard antiSlappExempt { allC with defendantSellsGoodsOrServices := false } == false
#guard antiSlappExempt { allC with commercialRepresentation := false } == false
#guard antiSlappExempt { allC with commercialAudienceOrRegulatory := false } == false
#guard antiSlappExempt { allC with telephoneCorpCPUCCompetitorSuit := true } == false
#guard antiSlappExempt { allB with newsgathererOrAcademic := true } == false
#guard antiSlappExempt { allB with artisticWorkAction := true } == false
#guard antiSlappExempt { allC with govFundedNonprofit := true } == false
#guard antiSlappExempt { allB with defendantSellsGoodsOrServices := true, commercialRepresentation := true, commercialAudienceOrRegulatory := true, artisticWorkAction := true } == false
#guard antiSlappExempt {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- (b) all conditions (P03 P04 P06 P07): public interest exemption
#guard (antiSlappExempt {solelyPublicInterest := true, noGreaterRelief := true, importantPublicRight := true, privateEnforcementNeeded := true} == true)

-- (b) not solely public interest (P03): must be brought solely in public interest
#guard (antiSlappExempt {solelyPublicInterest := false, noGreaterRelief := true, importantPublicRight := true, privateEnforcementNeeded := true} == false)

-- (b) greater relief (P04): condition (1) fails
#guard (antiSlappExempt {solelyPublicInterest := true, noGreaterRelief := false, importantPublicRight := true, privateEnforcementNeeded := true} == false)

-- (b) no important right (P06): condition (2) fails
#guard (antiSlappExempt {solelyPublicInterest := true, noGreaterRelief := true, importantPublicRight := false, privateEnforcementNeeded := true} == false)

-- (b) private enforcement not needed (P07): condition (3) fails
#guard (antiSlappExempt {solelyPublicInterest := true, noGreaterRelief := true, importantPublicRight := true, privateEnforcementNeeded := false} == false)

-- (c) commercial speech (P08 P09 P10): commercial speech exemption
#guard (antiSlappExempt {defendantSellsGoodsOrServices := true, commercialRepresentation := true, commercialAudienceOrRegulatory := true} == true)

-- (c) defendant not a seller (P08): must be primarily engaged in selling
#guard (antiSlappExempt {defendantSellsGoodsOrServices := false, commercialRepresentation := true, commercialAudienceOrRegulatory := true} == false)

-- (c) not a commercial representation (P09): condition (1) fails
#guard (antiSlappExempt {defendantSellsGoodsOrServices := true, commercialRepresentation := false, commercialAudienceOrRegulatory := true} == false)

-- (c) audience not commercial (P10): condition (2) fails
#guard (antiSlappExempt {defendantSellsGoodsOrServices := true, commercialRepresentation := true, commercialAudienceOrRegulatory := false} == false)

-- (c) telephone corp CPUC competitor suit (P10): except telephone corporation in CPUC proceeding
#guard (antiSlappExempt {defendantSellsGoodsOrServices := true, commercialRepresentation := true, commercialAudienceOrRegulatory := true, telephoneCorpCPUCCompetitorSuit := true} == false)

-- (b) with telephone flag (P03 P10): telephone exception is only in (c)
#guard (antiSlappExempt {solelyPublicInterest := true, noGreaterRelief := true, importantPublicRight := true, privateEnforcementNeeded := true, telephoneCorpCPUCCompetitorSuit := true} == true)

-- (c) newsgatherer (P11 P12): (d)(1) carve-out
#guard (antiSlappExempt {defendantSellsGoodsOrServices := true, commercialRepresentation := true, commercialAudienceOrRegulatory := true, newsgathererOrAcademic := true} == false)

-- (b) newsgatherer (P11 P12): (d)(1) covers (b) too
#guard (antiSlappExempt {solelyPublicInterest := true, noGreaterRelief := true, importantPublicRight := true, privateEnforcementNeeded := true, newsgathererOrAcademic := true} == false)

-- (b) artistic work (P11 P13): (d)(2) carve-out
#guard (antiSlappExempt {solelyPublicInterest := true, noGreaterRelief := true, importantPublicRight := true, privateEnforcementNeeded := true, artisticWorkAction := true} == false)

-- (c) artistic work (P11 P13): (d)(2) carve-out
#guard (antiSlappExempt {defendantSellsGoodsOrServices := true, commercialRepresentation := true, commercialAudienceOrRegulatory := true, artisticWorkAction := true} == false)

-- (c) government-funded nonprofit (P11 P14): (d)(3) carve-out
#guard (antiSlappExempt {defendantSellsGoodsOrServices := true, commercialRepresentation := true, commercialAudienceOrRegulatory := true, govFundedNonprofit := true} == false)

-- nothing (P03 P08): no exemption conditions met
#guard (antiSlappExempt {} == false)

-- both (b) and (c) (P03 P08): either exemption suffices
#guard (antiSlappExempt {solelyPublicInterest := true, noGreaterRelief := true, importantPublicRight := true, privateEnforcementNeeded := true, defendantSellsGoodsOrServices := true, commercialRepresentation := true, commercialAudienceOrRegulatory := true} == true)

-- (c) fails telephone but (b) holds (P03 P10): (b) still applies
#guard (antiSlappExempt {solelyPublicInterest := true, noGreaterRelief := true, importantPublicRight := true, privateEnforcementNeeded := true, defendantSellsGoodsOrServices := true, commercialRepresentation := true, commercialAudienceOrRegulatory := true, telephoneCorpCPUCCompetitorSuit := true} == true)

end CaliforniaLaw.CCP.S425_17
