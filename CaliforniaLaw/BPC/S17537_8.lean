/-!
# Business and Professions Code § 17537.8

Status: **passed**

## The law

Stats. 1997, Ch. 249, Sec. 2 (AB 1178, 1997-98 session). In force from 1998-01-01.

**P01** (a) It is unlawful for any person to make any untrue or misleading statements in any manner in connection with the offering or performance of a homeowners’ exemption filing service.

**P02** For the purpose of this section, an “untrue or misleading statement” includes, but is not limited to, any representation that any of the following is true:

**P03** (1) A fee is required in order to receive the homeowners’ exemption.

**P04** (2) The
offeror of the homeowners’ exemption filing service has a file or record covering a person to whom a solicitation is made.

**P05** (3) The offeror of the homeowners’ exemption filing service is, or is affiliated with, any governmental entity.

**P06** A violation of this paragraph includes, but is not limited to, the following:

**P07** (A) The misleading use of any governmental seal, emblem, or other similar symbol.

**P08** (B) The use of a business name including the word “homeowners’ exemption” or “exemption” and the word “assessor,” “auditor,” “agency,” “bureau,” “department,” “division,” “federal,” “state,” “county,” “city,” or “municipal,” or the name of any city, county, city and county, or any governmental entity.

**P09** (C) The use of an envelope that simulates an envelope containing
a government check, tax bill, or government notice or an envelope that otherwise has the capacity to be confused with, or mistaken for, an envelope sent by a governmental entity.

**P10** (D) The use of an envelope or outside cover or wrapper in which a solicitation is mailed that does not bear on its face in capital letters and in conspicuous and legible type the following notice: “THIS IS NOT A GOVERNMENT DOCUMENT.”

**P11** (b) (1) It is unlawful to offer to perform a homeowners’ exemption filing service without making the following disclosure:
“THIS HOMEOWNERS’ EXEMPTION FILING SERVICE IS NOT ASSOCIATED WITH ANY GOVERNMENT AGENCY.

**P12** YOU CAN OBTAIN AND FILE A HOMEOWNERS’ EXEMPTION CLAIM FORM, AT NO COST, WITH THE COUNTY ASSESSOR’S OFFICE.”

**P13** (2) The
disclosures specified in paragraph (1) shall be placed at the top of each page of every advertisement or promotional material disseminated by an offeror of a homeowners’ exemption filing service and shall be printed in 12-point boldface type enclosed in a box formed by a heavy line.

**P14** (3) The disclosure specified in paragraph (1) shall be recited at the beginning of every oral solicitation and every broadcast advertisement and shall be delivered in printed form as prescribed by paragraph (2) before the time each person who responds to the oral solicitation or broadcast advertisement is obligated to pay for the service.

**P15** (c) No offeror of a homeowners’ exemption filing service shall charge, demand, or collect any money until after the homeowners’ exemption is filed with the county assessor.

**P16** The total amount charged, demanded, or collected by an offeror of a homeowners’ exemption
filing service shall not exceed twenty-five dollars ($25).

**P17** (d) For the purposes of this section, the following definitions apply:

**P18** (1) “Homeowners’ exemption filing service” means any service performed or offered to be performed for compensation in connection with the preparation or completion of a homeowners’ exemption claim or in connection with the assistance in any manner of another person to prepare or complete a homeowners’ exemption claim.

**P19** (2) “Homeowners’ exemption” has the meaning described in Section 218 of the Revenue and Taxation Code.
-/

/-!
## Choices made where the text is open

- P13: the header has a single flag for the written-disclosure format. I applied it to every offer, even if no written advertisement was used. Confirm.
- P07-P10: I treated each listed example (seal, business name, envelope, missing envelope notice) as a violation on its own. The text says they are violations "of this paragraph" (the government-affiliation representation). Confirm they need no separate false statement.
- P15: I counted any amount above zero charged before the exemption is filed as a violation, as well as the moneyTakenBeforeFiling flag. Confirm.
- P16: the $25 cap is read as total across the whole service and is not met by exactly 2500 cents (that is allowed).
- P19: the meaning of "homeowners' exemption" depends on Revenue and Taxation Code 218, which is outside this section and is not modelled.
- Header: there is no fact for the "offeror" being a person who actually offered services versus performed them (the P11 offer test is only offeredService).
- Whether money charged on the same day as, or in the same moment as, the filing with the assessor counts as "after" the filing (P15).
- Whether the P11 disclosure duty applies to someone who performs the service without having offered it (P11 speaks of offering).
-/

/-!
## Points a checker marked as unclear or missing

- writtenDisclosureFormatOk defaults to true and is checked even when the offeror has no written advertising. This has no effect unless set to false.
- governmentLikeBusinessName, confusingEnvelope and envelopeHasNotice are single Bools. The word-pair test of P08, and the separate 'capital letters / conspicuous / legible' requirements of P10, are left to whoever fills in the facts.
-/

namespace CaliforniaLaw.BPC.S17537_8

/-- Facts about one offeror of a homeowners' exemption filing service (BPC 17537.8). -/
structure Case where
  /-- True if the service is performed or offered for compensation in connection with preparing/completing a homeowners' exemption claim or assisting another to do so (P18). If false, the section does not apply. -/
  isFilingService : Bool := true
  /-- True if the offeror represented that a fee is required to receive the homeowners' exemption (P03). -/
  claimedFeeRequired : Bool := false
  /-- True if the offeror represented it has a file or record covering the solicited person (P04). -/
  claimedHasRecord : Bool := false
  /-- True if the offeror represented that it is or is affiliated with a governmental entity (P05). -/
  claimedGovernmentAffiliation : Bool := false
  /-- True if the offeror made some other untrue or misleading statement in connection with offering or performing the service (P01). -/
  otherMisleadingStatement : Bool := false
  /-- True if the offeror misleadingly used a governmental seal, emblem or similar symbol (P07). -/
  misleadingGovernmentSymbol : Bool := false
  /-- True if the business name includes "homeowners' exemption" or "exemption" plus a listed governmental word or a governmental entity's name (P08). -/
  governmentLikeBusinessName : Bool := false
  /-- True if an envelope used simulates a government check/tax bill/notice or could be mistaken for a government envelope (P09). -/
  confusingEnvelope : Bool := false
  /-- True if a solicitation was mailed in an envelope or wrapper (P10). -/
  solicitationMailed : Bool := false
  /-- True if the mailed envelope bears on its face, in conspicuous capitals, "THIS IS NOT A GOVERNMENT DOCUMENT" (P10). -/
  envelopeHasNotice : Bool := true
  /-- True if the offeror offered the service (P11). -/
  offeredService : Bool := true
  /-- True if the required disclosure (P11-P12) was made at all. -/
  disclosureMade : Bool := true
  /-- True if, for written advertisements/promotional material, the disclosure is at the top of each page in 12-point boldface in a heavy-line box (P13). -/
  writtenDisclosureFormatOk : Bool := true
  /-- True if the offeror used an oral solicitation or broadcast advertisement (P14). -/
  oralOrBroadcast : Bool := false
  /-- True if the disclosure was recited at the start of each oral solicitation/broadcast ad (P14). -/
  disclosureRecited : Bool := true
  /-- True if the disclosure was delivered in printed form before each responding person became obligated to pay (P14). -/
  printedDisclosureBeforeObligation : Bool := true
  /-- True if the homeowners' exemption has been filed with the county assessor (P15). -/
  exemptionFiledWithAssessor : Bool := false
  /-- Total cents the offeror has charged, demanded or collected (P15-P16). -/
  totalChargedCents : Nat := 0
  /-- True if any money was charged, demanded or collected before the filing with the assessor (P15). -/
  moneyTakenBeforeFiling : Bool := false
  deriving DecidableEq, Repr

/-- "(a) It is unlawful ... to make any untrue or misleading statements ... 'untrue or misleading statement' includes ... any representation that ... (1) A fee is required ... (2) ... has a file or record ... (3) ... is, or is affiliated with, any governmental entity. A violation of this paragraph includes ... (A) misleading use of any governmental seal ... (B) business name ... (C) envelope that simulates ... (D) envelope ... that does not bear ... 'THIS IS NOT A GOVERNMENT DOCUMENT.'"
Plainest reading: (A)-(D) are each violations by themselves. -/
def misleading (c : Case) : Bool :=
  c.claimedFeeRequired || c.claimedHasRecord || c.claimedGovernmentAffiliation
  || c.otherMisleadingStatement || c.misleadingGovernmentSymbol
  || c.governmentLikeBusinessName || c.confusingEnvelope
  || (c.solicitationMailed && !c.envelopeHasNotice)

/-- "(b)(1) It is unlawful to offer to perform ... without making the following disclosure ... (2) ... top of each page ... 12-point boldface ... box ... (3) ... recited at the beginning of every oral solicitation and every broadcast advertisement and ... delivered in printed form ... before the time each person ... is obligated to pay". -/
def disclosureBad (c : Case) : Bool :=
  c.offeredService &&
    (!c.disclosureMade || !c.writtenDisclosureFormatOk
     || (c.oralOrBroadcast && (!c.disclosureRecited || !c.printedDisclosureBeforeObligation)))

/-- "(c) No offeror ... shall charge, demand, or collect any money until after the homeowners' exemption is filed ... The total amount charged, demanded, or collected ... shall not exceed twenty-five dollars ($25)." -/
def chargeBad (c : Case) : Bool :=
  c.moneyTakenBeforeFiling || (!c.exemptionFiledWithAssessor && c.totalChargedCents > 0)
  || c.totalChargedCents > 2500

/-- Whether the offeror has violated BPC 17537.8 in any respect. Does not apply if the service is not a filing service (P18). -/
def isUnlawful (c : Case) : Bool :=
  c.isFilingService && (misleading c || disclosureBad c || chargeBad c)

/-- "shall not ... collect any money until after the homeowners' exemption is filed ... shall not exceed twenty-five dollars ($25)." -/
def maxCollectibleCents (c : Case) : Nat :=
  if c.exemptionFiledWithAssessor then 2500 else 0

#guard isUnlawful {} = false
#guard isUnlawful { claimedFeeRequired := true } = true
#guard isUnlawful { claimedHasRecord := true } = true
#guard isUnlawful { claimedGovernmentAffiliation := true } = true
#guard isUnlawful { claimedFeeRequired := true, isFilingService := false } = false
#guard isUnlawful { solicitationMailed := true, envelopeHasNotice := false } = true
#guard isUnlawful { solicitationMailed := true, envelopeHasNotice := true } = false
#guard isUnlawful { disclosureMade := false } = true
#guard isUnlawful { oralOrBroadcast := true, disclosureRecited := false } = true
#guard isUnlawful { exemptionFiledWithAssessor := true, totalChargedCents := 2500 } = false
#guard isUnlawful { exemptionFiledWithAssessor := true, totalChargedCents := 2501 } = true
#guard isUnlawful { exemptionFiledWithAssessor := false, totalChargedCents := 1 } = true
#guard isUnlawful { exemptionFiledWithAssessor := true, totalChargedCents := 2499 } = false
#guard maxCollectibleCents {} = 0
#guard maxCollectibleCents { exemptionFiledWithAssessor := true } = 2500

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- clean offeror (P01 P11 P15 P16): no statement, disclosure made, nothing charged
#guard (isUnlawful {} == false)

-- claims fee required (P02 P03): listed misleading statement
#guard (isUnlawful {claimedFeeRequired := true} == true)

-- claims to have record (P04): listed misleading statement
#guard (isUnlawful {claimedHasRecord := true} == true)

-- claims government affiliation (P05): listed misleading statement
#guard (isUnlawful {claimedGovernmentAffiliation := true} == true)

-- other misleading statement (P01 P02): includes but is not limited to
#guard (isUnlawful {otherMisleadingStatement := true} == true)

-- government seal (P06 P07): violation of paragraph (3)
#guard (isUnlawful {misleadingGovernmentSymbol := true} == true)

-- government-like business name (P08): violation of paragraph (3)
#guard (isUnlawful {governmentLikeBusinessName := true} == true)

-- confusing envelope (P09): violation of paragraph (3)
#guard (isUnlawful {confusingEnvelope := true} == true)

-- mailed without notice (P10): envelope lacks NOT A GOVERNMENT DOCUMENT
#guard (isUnlawful {solicitationMailed := true, envelopeHasNotice := false} == true)

-- mailed with notice (P10): notice present
#guard (isUnlawful {solicitationMailed := true, envelopeHasNotice := true} == false)

-- no disclosure (P11): offer without disclosure
#guard (isUnlawful {offeredService := true, disclosureMade := false} == true)

-- written disclosure bad format (P13): must be top of page, 12-point bold, boxed
#guard (isUnlawful {writtenDisclosureFormatOk := false} == true)

-- oral not recited (P14): must be recited at beginning
#guard (isUnlawful {oralOrBroadcast := true, disclosureRecited := false} == true)

-- oral no printed copy before obligation (P14): printed form before obligated to pay
#guard (isUnlawful {oralOrBroadcast := true, printedDisclosureBeforeObligation := false} == true)

-- oral fully compliant (P14): all P14 duties met
#guard (isUnlawful {oralOrBroadcast := true, disclosureRecited := true, printedDisclosureBeforeObligation := true} == false)

-- money before filing (P15): no money until after filing
#guard (isUnlawful {moneyTakenBeforeFiling := true, totalChargedCents := 1000} == true)

-- after filing, exactly $25 (P15 P16): not exceed $25
#guard (isUnlawful {exemptionFiledWithAssessor := true, totalChargedCents := 2500} == false)

-- after filing, $25.01 (P16): exceeds $25
#guard (isUnlawful {exemptionFiledWithAssessor := true, totalChargedCents := 2501} == true)

-- after filing, $24.99 (P16): under $25
#guard (isUnlawful {exemptionFiledWithAssessor := true, totalChargedCents := 2499} == false)

-- not a filing service (P01 P18): section applies only to filing services
#guard (isUnlawful {isFilingService := false, claimedFeeRequired := true} == false)

-- max before filing (P15): nothing until filed
#guard (maxCollectibleCents {exemptionFiledWithAssessor := false} == 0)

-- max after filing (P16): $25 cap
#guard (maxCollectibleCents {exemptionFiledWithAssessor := true} == 2500)

end CaliforniaLaw.BPC.S17537_8
