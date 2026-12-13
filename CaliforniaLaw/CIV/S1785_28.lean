/-!
# Civil Code § 1785.28

Status: **passed**

## The law

Stats. 2013, Ch. 380, Sec. 1 (AB 1169, 2013-14 session). In force from 2014-01-01.

**P01** (a) For the purposes of this section, the following definitions shall apply:

**P02** (1) Escrow means any transaction in which one person, for the purpose of effecting the sale, transfer, encumbering, or leasing of real or personal property to another person, delivers any written instrument, money, evidence of title to
real or personal property, or other thing of value to a third person to be held by that third person until the happening of a specified event or the performance of a prescribed condition, when it is then to be delivered by that third person to a grantee, grantor, promisee, promisor, obligee, obligor, bailee, bailor, or any agent or employee of any of the latter.

**P03** (2) An escrow agent is any of the following:

**P04** (A) A natural person who performs escrow services for an entity licensed pursuant to the Escrow Law contained in Division 6 (commencing with Section 17000) of the Financial Code.

**P05** (B) A natural person performing escrow services for a title insurer admitted pursuant to Article 3 (commencing with Section 699) of Chapter 1 of Part 2 of Division 1 of the Insurance Code or an underwritten title company licensed pursuant
to Article 3.7 (commencing with Section 12389) of Chapter 1 of Part 6 of Division 2 of the Insurance Code.

**P06** (C) A natural person performing escrow services for a controlled escrow company, as defined in Section 12340.6 of the Insurance Code.

**P07** (D) A natural person licensed pursuant to Division 4 (commencing with Section 10000) of the Business and Professions Code, who performs escrow services, in accordance with Section 17006 of the Financial Code.

**P08** (3) An escrow agent rating service is a person or entity that prepares a report, for compensation or in expectation of compensation, for use by a creditor in evaluating the capacity of an escrow agent to perform escrow services in connection with an extension of credit.

**P09** An escrow agent rating service does not include either of the following:

**P10** (A) A creditor or an employee of a creditor evaluating an escrow agent in connection with an extension of credit by that creditor.

**P11** (B) An entity described in paragraph (2) for which a natural person performs escrow services as an employee or an independent contractor.

**P12** (4) An escrow agent rating service shall be considered a reseller of credit information within the meaning of Section 1785.22 if it assembles and merges information contained in the database or databases maintained by a consumer credit reporting agency.

**P13** (5) “Consumer” also means escrow agent.

**P14** (b) An escrow agent rating service shall comply with and be subject to the following sections of this title applicable to a consumer
credit reporting agency:

**P15** (1) Subdivision (a) of Section 1785.10.

**P16** (2) Subdivision (b) of Section 1785.10, limited to the obligation to advise a consumer of his or her right to a decoded written version of a file.

**P17** (3) Subdivision (d) of Section 1785.10.

**P18** (4) Paragraph (2) of subdivision (a) of Section 1785.11.

**P19** (5) Section 1785.13.
(6) Section 1785.14.

**P20** (7) Paragraph (1) of subdivision (a) of Section 1785.15, limited to the right to request and receive a decoded written version of the file.

**P21** (8) Section
1785.16.
(9) Section 1785.18.

**P22** (c) An escrow agent rating service that acts as a reseller of credit information as described in paragraph (4) of subdivision (a) shall comply with and be subject to Section 1785.22.

**P23** (d) An escrow agent rating service shall establish policies and procedures reasonably intended to safeguard from theft or misuse any personally identifiable information it obtains from an escrow agent.

**P24** (e) An escrow agent who suffers damages as a result of the failure of an escrow agent rating service to comply with subdivision (b), (c), or (d) may bring an action in a court of competent jurisdiction pursuant to Section 1785.31 of the Civil Code.

**P25** (f) If an escrow agent rating
service is also a consumer credit reporting agency as defined in subdivision (d) of Section 1785.3, nothing in this section shall be construed to suggest that an escrow agent reporting service that is also a consumer credit reporting agency is not otherwise required to comply with other provisions of this title applicable to consumer credit reporting agencies.

**P26** (g) Nothing in this section shall be construed to authorize a person, who was not otherwise legally authorized to perform escrow services prior to the effective date of this section, to legally perform escrow services.

**P27** (h) Nothing in this section is intended to alter the provisions of Section 17420 of the Financial Code, including the legal authority of an escrow agent to compensate an escrow agent rating service for a report prepared pursuant to paragraph (3) of subdivision (a).
-/

/-!
## Choices made where the text is open

- P12 says a rating service "shall be considered" a reseller "if" it assembles and merges CRA data. I read this as: rating service AND assembles and merges. Is it only "if", or also "only if"?
- P25 says "escrow agent reporting service" while the rest says "rating service". I assumed it is a typo and gave it no effect on isRatingService or isReseller.
- P09 "either of the following": I read it as either exclusion alone removes rating-service status.
- Header: P03-P07 (who is an escrow agent) are not modelled beyond the isEscrowEntityOfParagraph2 fact; I assume that fact was checked already.
-/

/-!
## Points a checker marked as unclear or missing

- the duties in P14-P21 and P23 and the P24 right of action (escrow agent, damages, failure of (b), (c) or (d)) are not modelled, so no compliance or liability answer can be checked.
- the escrow agent definition (P03-P07, natural person plus one of four principals) and the escrow definition (P02) are not modelled. P11 is collapsed into a single Bool.
-/

namespace CaliforniaLaw.CIV.S1785_28

/-- Facts about a person or entity and escrow agent rating. -/
structure Case where
  /-- P08: the person prepares a report for compensation or in expectation of compensation. -/
  preparesReportForCompensation : Bool := false
  /-- P08: the report is for use by a creditor evaluating an escrow agent's capacity to perform escrow services in connection with an extension of credit. -/
  forCreditorEvaluatingEscrowAgent : Bool := false
  /-- P10: the person is a creditor or creditor's employee evaluating an escrow agent for that creditor's own extension of credit. -/
  isCreditorOrEmployeeEvaluating : Bool := false
  /-- P11: the person is an entity described in P04-P07 (licensed escrow company, title insurer, underwritten title company, controlled escrow company) for which a natural person performs escrow services as employee or contractor. -/
  isEscrowEntityOfParagraph2 : Bool := false
  /-- P12: the person assembles and merges information from the database(s) of a consumer credit reporting agency. -/
  assemblesAndMergesCRAData : Bool := false
  /-- P25: the person is also a consumer credit reporting agency under Section 1785.3(d). -/
  alsoCreditReportingAgency : Bool := false
  deriving DecidableEq, Repr

/-- True if the person is an escrow agent rating service (P08-P11). Does NOT cover whether it complied with duties. -/
/- P08: "An escrow agent rating service is a person or entity that prepares a report, for compensation or in expectation of compensation, for use by a creditor in evaluating the capacity of an escrow agent to perform escrow services in connection with an extension of credit."
   P09: "An escrow agent rating service does not include either of the following:"
   P10: "(A) A creditor or an employee of a creditor evaluating an escrow agent in connection with an extension of credit by that creditor."
   P11: "(B) An entity described in paragraph (2) for which a natural person performs escrow services as an employee or an independent contractor."
   Either exclusion removes the status. -/
def isRatingService (c : Case) : Bool :=
  c.preparesReportForCompensation && c.forCreditorEvaluatingEscrowAgent
    && !c.isCreditorOrEmployeeEvaluating && !c.isEscrowEntityOfParagraph2

/-- True if the person is an escrow agent rating service that is considered a reseller of credit information under Section 1785.22 (P12, P22). -/
/- P12: "An escrow agent rating service shall be considered a reseller of credit information within the meaning of Section 1785.22 if it assembles and merges information contained in the database or databases maintained by a consumer credit reporting agency."
   Read as: rating service AND assembles and merges. -/
def isReseller (c : Case) : Bool :=
  isRatingService c && c.assemblesAndMergesCRAData

#guard isRatingService { preparesReportForCompensation := true, forCreditorEvaluatingEscrowAgent := true } == true
#guard isRatingService { preparesReportForCompensation := true } == false
#guard isRatingService { forCreditorEvaluatingEscrowAgent := true } == false
#guard isRatingService { preparesReportForCompensation := true, forCreditorEvaluatingEscrowAgent := true, isCreditorOrEmployeeEvaluating := true } == false
#guard isRatingService { preparesReportForCompensation := true, forCreditorEvaluatingEscrowAgent := true, isEscrowEntityOfParagraph2 := true } == false
#guard isReseller { preparesReportForCompensation := true, forCreditorEvaluatingEscrowAgent := true, assemblesAndMergesCRAData := true } == true
#guard isReseller { preparesReportForCompensation := true, forCreditorEvaluatingEscrowAgent := true } == false
#guard isReseller { assemblesAndMergesCRAData := true } == false
#guard isReseller { preparesReportForCompensation := true, forCreditorEvaluatingEscrowAgent := true, assemblesAndMergesCRAData := true, alsoCreditReportingAgency := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- paid report for creditor is rating service (P08): meets P08 definition, no exclusion
#guard (isRatingService {preparesReportForCompensation := true, forCreditorEvaluatingEscrowAgent := true} == true)

-- no compensation (P08): P08 requires compensation or expectation of it
#guard (isRatingService {preparesReportForCompensation := false, forCreditorEvaluatingEscrowAgent := true} == false)

-- not for creditor use (P08): P08 requires use by creditor evaluating escrow agent
#guard (isRatingService {preparesReportForCompensation := true, forCreditorEvaluatingEscrowAgent := false} == false)

-- creditor evaluating itself excluded (P09 P10): P10 exclusion
#guard (isRatingService {preparesReportForCompensation := true, forCreditorEvaluatingEscrowAgent := true, isCreditorOrEmployeeEvaluating := true} == false)

-- escrow entity excluded (P09 P11): P11 exclusion
#guard (isRatingService {preparesReportForCompensation := true, forCreditorEvaluatingEscrowAgent := true, isEscrowEntityOfParagraph2 := true} == false)

-- also a CRA still a rating service (P08 P25): being a CRA does not remove P08 status
#guard (isRatingService {preparesReportForCompensation := true, forCreditorEvaluatingEscrowAgent := true, alsoCreditReportingAgency := true} == true)

-- nothing set (P08): no P08 elements
#guard (isRatingService {} == false)

-- rating service that merges CRA data is reseller (P12 P22): P12
#guard (isReseller {preparesReportForCompensation := true, forCreditorEvaluatingEscrowAgent := true, assemblesAndMergesCRAData := true} == true)

-- rating service not merging is not reseller (P12): P12 needs assembling and merging CRA data
#guard (isReseller {preparesReportForCompensation := true, forCreditorEvaluatingEscrowAgent := true} == false)

-- merges data but not a rating service (no compensation) (P08 P12): P12 applies only to an escrow agent rating service
#guard (isReseller {preparesReportForCompensation := false, forCreditorEvaluatingEscrowAgent := true, assemblesAndMergesCRAData := true} == false)

-- creditor merging data not reseller (P10 P12): excluded from rating service so P12 does not apply
#guard (isReseller {preparesReportForCompensation := true, forCreditorEvaluatingEscrowAgent := true, isCreditorOrEmployeeEvaluating := true, assemblesAndMergesCRAData := true} == false)

-- escrow entity merging data not reseller (P11 P12): excluded from rating service
#guard (isReseller {preparesReportForCompensation := true, forCreditorEvaluatingEscrowAgent := true, isEscrowEntityOfParagraph2 := true, assemblesAndMergesCRAData := true} == false)

-- reseller also CRA (P12 P25): P25 does not remove reseller status
#guard (isReseller {preparesReportForCompensation := true, forCreditorEvaluatingEscrowAgent := true, assemblesAndMergesCRAData := true, alsoCreditReportingAgency := true} == true)

-- nothing set reseller (P12): not a rating service
#guard (isReseller {} == false)

end CaliforniaLaw.CIV.S1785_28
