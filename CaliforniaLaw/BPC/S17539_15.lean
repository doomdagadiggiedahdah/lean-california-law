/-!
# Business and Professions Code § 17539.15

Status: **passed**

## The law

Stats. 2008, Ch. 749, Sec. 1 (SB 1400, 2007-08 session). In force from 2009-01-01.

**P01** (a) Solicitation materials containing sweepstakes entry materials or solicitation materials selling information regarding sweepstakes shall not represent, taking into account the context in which the representation is made, including, without limitation, emphasis, print, size, color, location, and presentation of the representation and any qualifying language, that a person is a winner or has already won a prize or any particular prize unless that person has in fact won a prize or any particular prize.

**P02** If the representation is made on or
visible through the mailing envelope containing the sweepstakes materials, the context in which the representation is to be considered, including any qualifying language, shall be limited to what appears on, appears from, or is visible through, the mailing envelope.

**P03** (b) Solicitation materials containing sweepstakes entry materials or solicitation materials selling information regarding sweepstakes shall include a clear and conspicuous statement of the no-purchase-or-payment-necessary message, in readily understandable terms, in the official rules included in those solicitation materials and, if the official rules do not appear thereon, on the entry-order device included in those solicitation materials.

**P04** The no-purchase-or-payment-necessary message included in the official rules shall be set out in a separate paragraph in the official rules and be printed in capital letters in contrasting typeface not smaller than the largest typeface used in the
text of the official rules.

**P05** (c) Sweepstakes entries not accompanied by an order for products or services shall not be subjected to any disability or disadvantage in the winner selection process to which an entry accompanied by an order for products or services would not be subject.

**P06** (d) Solicitation materials containing sweepstakes entry materials or solicitation materials selling information regarding sweepstakes shall not represent that an entry in the promotional sweepstakes accompanied by an order for products or services will be eligible to receive additional prizes or be more likely to win than an entry not accompanied by an order for products or services or that an entry not accompanied by an order for products or services will have a reduced chance of winning a prize in the promotional sweepstakes.

**P07** (e) Solicitation materials containing sweepstakes entry materials or solicitation materials selling information regarding sweepstakes shall not represent that a person has been specially selected in connection with a sweepstakes unless it is true.

**P08** (f) Solicitation materials containing sweepstakes entry materials or solicitation materials selling information regarding sweepstakes shall not represent that the person receiving the solicitation has received any special treatment or personal attention from the sweepstakes sponsor or any officer, employee, or agent of the sweepstakes sponsor unless the representation of special treatment or personal attention is true.

**P09** (g) Solicitation materials containing sweepstakes entry materials or solicitation materials selling information regarding sweepstakes shall not represent that a person is being notified a second or final time
of the opportunity to receive or compete for a prize, unless that representation is true.

**P10** (h) Solicitation materials containing sweepstakes entry materials or solicitation materials selling information regarding sweepstakes shall not represent that a prize notice is urgent or otherwise convey an impression of urgency by use of description, phrasing on a mailing envelope, or similar method, unless there is a limited time period in which the recipient must take some action to claim, or be eligible to receive, a prize, and the date by which that action is required is clearly and conspicuously disclosed in the body of the solicitation materials.

**P11** (i) Solicitation materials containing sweepstakes entry materials or solicitation materials selling information regarding sweepstakes shall not do either of the following:

**P12** (1) Simulate or falsely represent that it is a document authorized, issued, or approved by any court, official, or agency of the United States or any state, or by any lawyer, law firm, or insurance or brokerage company.

**P13** (2) Create a false impression as to its source, authorization, or approval.

**P14** (j) The official rules for a sweepstakes shall disclose information about the date or dates the final winner or winners will be determined.

**P15** (k) For purposes of this section:

**P16** (1) “No-purchase-or-payment-necessary message” means the following statement or a statement substantially similar to the following statement: “No purchase or payment of any kind is necessary to enter or win this sweepstakes.”

**P17** (2) “Official rules” means the formal printed statement, however designated, of the rules for the promotional sweepstakes appearing in the solicitation materials.

**P18** The official rules shall be prominently identified and all references thereto in any solicitation materials shall consistently use the designation for the official rules that appears in those materials.

**P19** Each sweepstakes solicitation shall contain a copy of the official rules.

**P20** (3) “Specially selected” means a representation that a person is a winner, a finalist, in first place or tied for first place, or otherwise among a limited group of persons with an enhanced likelihood of receiving a prize.

**P21** (l) (1) A sweepstakes sponsor may not charge a fee as a condition of receiving a monetary distribution or obtaining information about a prize or sweepstakes.

**P22** (2) (A) For the purposes of this section, “sweepstakes sponsor” means either of the following:

**P23** (i) A person or entity that operates or administers a sweepstakes as defined in paragraph (12) of subdivision (a) of Section 17539.5.

**P24** (ii) A person or entity that offers, by means of a notice, a prize to another person in conjunction with any real or purported sweepstakes that requires or allows, or creates the impression of requiring or allowing, the person to purchase any goods or services, or pay any money, as a condition of receiving, or in conjunction with allowing the person to receive, use, or obtain a prize or information about a prize.

**P25** (B) A person or entity that merely furnishes a prize in connection with a sweepstakes that is
operated or administered by another person or entity shall not be deemed to be a sweepstakes sponsor.
-/

/-!
## Choices made where the text is open

- In (b), "if the official rules do not appear thereon", does "thereon" mean the entry-order device (my reading) or the solicitation materials generally? I required the message on the entry-order device whenever the rules are not on it.
- I required every P04 formatting condition (separate paragraph, capitals, contrasting typeface, not smaller than the largest rules type) for every covered solicitation, since the message must always be in the official rules.
- I included the (k)(2) duties (rules prominently and consistently designated; copy of the rules in each solicitation) in solicitationCompliant, as the header says.
- A person who "merely furnishes a prize" is not a sponsor even if they also fit the notice-based definition in (l)(2)(A)(ii). Is that intended?
- Header gap: no field says whether a fee-charging sponsor's fee relates to a monetary distribution or to prize information. I treat chargesFeeAsCondition as covering both.
- A person who operates or offers a prize in a sweepstakes and is also said to "merely furnish" a prize: the facts conflict, and the words don't say which one controls.
- Whether the entry-order device needs the message when the rules appear on it but are themselves deficient: (b) says the device rule applies only "if the official rules do not appear thereon".
-/

/-!
## Points a checker marked as unclear or missing

- The envelope-context limit (P02) and 'substantially similar' message (P16) are folded into the Boolean fields. Their correctness depends on how the fields are filled in.
-/

namespace CaliforniaLaw.BPC.S17539_15

/-- Facts about sweepstakes solicitation materials and sponsors (BPC 17539.15). Each "represents" field is judged taking account of context, emphasis, print size, color, location, presentation and qualifying language; if the representation is on or visible through the mailing envelope, only what appears on the envelope counts (P01, P02). -/
structure Case where
  /-- The materials contain sweepstakes entry materials or sell information regarding sweepstakes (P01). -/
  coveredSolicitation : Bool := true
  /-- Represents that a person is a winner or has already won a prize or particular prize (P01). -/
  representsWinner : Bool := false
  /-- The person has in fact won that prize (P01). -/
  personActuallyWon : Bool := false
  /-- The official rules contain a clear and conspicuous no-purchase-or-payment-necessary message in readily understandable terms (P03, P16). -/
  rulesHaveNoPurchaseMessage : Bool := false
  /-- That message is in a separate paragraph of the official rules (P04). -/
  messageSeparateParagraph : Bool := false
  /-- That message is printed in capital letters (P04). -/
  messageCapitalLetters : Bool := false
  /-- That message is in contrasting typeface (P04). -/
  messageContrastingTypeface : Bool := false
  /-- That message is not smaller than the largest typeface used in the text of the official rules (P04). -/
  messageNotSmallerThanLargestRulesType : Bool := false
  /-- The official rules appear on the entry-order device (P03). -/
  rulesAppearOnEntryOrderDevice : Bool := false
  /-- The entry-order device has a clear and conspicuous no-purchase message (P03). Matters only if the rules do not appear on it. -/
  entryOrderDeviceHasMessage : Bool := false
  /-- Entries without an order are subjected to a disability or disadvantage in winner selection that entries with an order would not face (P05). -/
  unorderedEntriesDisadvantaged : Bool := false
  /-- Represents that an entry with an order gets additional prizes or is more likely to win, or that an entry without an order has a reduced chance (P06). -/
  representsOrderAdvantage : Bool := false
  /-- Represents that a person has been specially selected (a winner, finalist, first or tied for first, or among a limited group with enhanced likelihood) (P07, P20). -/
  representsSpeciallySelected : Bool := false
  /-- That representation is true (P07). -/
  speciallySelectedTrue : Bool := false
  /-- Represents that the recipient got special treatment or personal attention from the sponsor or its officer, employee or agent (P08). -/
  representsSpecialTreatment : Bool := false
  /-- That representation is true (P08). -/
  specialTreatmentTrue : Bool := false
  /-- Represents that the person is being notified a second or final time (P09). -/
  representsSecondOrFinalNotice : Bool := false
  /-- That representation is true (P09). -/
  secondOrFinalNoticeTrue : Bool := false
  /-- Represents that a prize notice is urgent or conveys urgency by description, phrasing on the envelope or similar method (P10). -/
  conveysUrgency : Bool := false
  /-- There is a limited time period in which the recipient must act to claim or be eligible for a prize (P10). -/
  limitedTimePeriodExists : Bool := false
  /-- The date by which action is required is clearly and conspicuously disclosed in the body of the materials (P10). -/
  deadlineDateDisclosedInBody : Bool := false
  /-- Simulates or falsely represents that it is a document authorized, issued or approved by a court, official or agency of the United States or a state, or by a lawyer, law firm, or insurance or brokerage company (P12). -/
  simulatesOfficialDocument : Bool := false
  /-- Creates a false impression as to its source, authorization or approval (P13). -/
  createsFalseImpressionOfSource : Bool := false
  /-- The official rules disclose information about the date or dates the final winners will be determined (P14). -/
  rulesDiscloseWinnerDates : Bool := false
  /-- The official rules are prominently identified and all references to them use the designation consistently (P18). -/
  rulesProminentlyAndConsistentlyDesignated : Bool := false
  /-- The solicitation contains a copy of the official rules (P19). -/
  containsCopyOfRules : Bool := false
  /-- The defendant operates or administers a sweepstakes as defined in Section 17539.5(a)(12) (P23). -/
  operatesOrAdministersSweepstakes : Bool := false
  /-- The defendant offers a prize by notice in conjunction with a real or purported sweepstakes that requires, allows or creates the impression of requiring or allowing purchase or payment as a condition of receiving or obtaining a prize or information about it (P24). -/
  offersPrizeWithPurchaseImpression : Bool := false
  /-- The defendant merely furnishes a prize for a sweepstakes operated by someone else (P25). -/
  merelyFurnishesPrize : Bool := false
  /-- The defendant charged a fee as a condition of receiving a monetary distribution or obtaining information about a prize or sweepstakes (P21). -/
  chargesFeeAsCondition : Bool := false
  deriving DecidableEq, Repr

/-- True if the solicitation complies with every requirement of subdivisions (a) to (j) and the official rules definitions in (k) (P01-P20); true if it is not a covered solicitation. Does NOT cover the sponsor fee ban in (l). -/
-- (a) "shall not represent ... that a person is a winner or has already won a prize ... unless
-- that person has in fact won a prize or any particular prize."
-- (b) "shall include a clear and conspicuous statement of the no-purchase-or-payment-necessary
-- message ... in the official rules ... and, if the official rules do not appear thereon, on the
-- entry-order device"; the message "shall be set out in a separate paragraph ... printed in
-- capital letters in contrasting typeface not smaller than the largest typeface used in the text
-- of the official rules."
-- (c) "Sweepstakes entries not accompanied by an order ... shall not be subjected to any
-- disability or disadvantage" (d) no representation of order advantage (e) specially selected
-- "unless it is true" (f) special treatment "unless ... true" (g) second or final notice "unless
-- ... true" (h) urgency "unless there is a limited time period ... and the date ... is clearly
-- and conspicuously disclosed in the body" (i) no simulation, no false impression of source
-- (j) "The official rules ... shall disclose information about the date or dates the final winner
-- or winners will be determined." (k)(2) rules prominently identified, consistent designation,
-- and "Each sweepstakes solicitation shall contain a copy of the official rules."
def solicitationCompliant (c : Case) : Bool :=
  if c.coveredSolicitation then
    -- (a)
    !(c.representsWinner && !c.personActuallyWon)
    -- (b): message in the rules, plus on the entry-order device if the rules are not there
    && c.rulesHaveNoPurchaseMessage
    && (c.rulesAppearOnEntryOrderDevice || c.entryOrderDeviceHasMessage)
    && c.messageSeparateParagraph && c.messageCapitalLetters
    && c.messageContrastingTypeface && c.messageNotSmallerThanLargestRulesType
    -- (c), (d)
    && !c.unorderedEntriesDisadvantaged
    && !c.representsOrderAdvantage
    -- (e), (f), (g)
    && !(c.representsSpeciallySelected && !c.speciallySelectedTrue)
    && !(c.representsSpecialTreatment && !c.specialTreatmentTrue)
    && !(c.representsSecondOrFinalNotice && !c.secondOrFinalNoticeTrue)
    -- (h)
    && (!c.conveysUrgency || (c.limitedTimePeriodExists && c.deadlineDateDisclosedInBody))
    -- (i)
    && !c.simulatesOfficialDocument && !c.createsFalseImpressionOfSource
    -- (j)
    && c.rulesDiscloseWinnerDates
    -- (k)(2)
    && c.rulesProminentlyAndConsistentlyDesignated && c.containsCopyOfRules
  else
    true

/-- True if the defendant is a sweepstakes sponsor (P22-P25) that charged a fee in violation of subdivision (l)(1) (P21). -/
-- (l)(1) "A sweepstakes sponsor may not charge a fee as a condition of receiving a monetary
-- distribution or obtaining information about a prize or sweepstakes."
-- (l)(2) sponsor = operates or administers a sweepstakes, or offers a prize by notice with a
-- purchase/payment impression; "A person or entity that merely furnishes a prize ... shall not be
-- deemed to be a sweepstakes sponsor."
def sponsorFeeViolation (c : Case) : Bool :=
  (c.operatesOrAdministersSweepstakes || c.offersPrizeWithPurchaseImpression)
    && !c.merelyFurnishesPrize && c.chargesFeeAsCondition

def goodCase : Case :=
  { rulesHaveNoPurchaseMessage := true, messageSeparateParagraph := true,
    messageCapitalLetters := true, messageContrastingTypeface := true,
    messageNotSmallerThanLargestRulesType := true, rulesAppearOnEntryOrderDevice := true,
    rulesDiscloseWinnerDates := true, rulesProminentlyAndConsistentlyDesignated := true,
    containsCopyOfRules := true }

#guard solicitationCompliant goodCase = true
#guard solicitationCompliant {} = false
#guard solicitationCompliant { coveredSolicitation := false } = true
#guard solicitationCompliant { goodCase with representsWinner := true } = false
#guard solicitationCompliant { goodCase with representsWinner := true, personActuallyWon := true } = true
#guard solicitationCompliant { goodCase with rulesAppearOnEntryOrderDevice := false } = false
#guard solicitationCompliant { goodCase with rulesAppearOnEntryOrderDevice := false, entryOrderDeviceHasMessage := true } = true
#guard solicitationCompliant { goodCase with messageCapitalLetters := false } = false
#guard solicitationCompliant { goodCase with messageNotSmallerThanLargestRulesType := false } = false
#guard solicitationCompliant { goodCase with conveysUrgency := true } = false
#guard solicitationCompliant { goodCase with conveysUrgency := true, limitedTimePeriodExists := true } = false
#guard solicitationCompliant { goodCase with conveysUrgency := true, limitedTimePeriodExists := true, deadlineDateDisclosedInBody := true } = true
#guard solicitationCompliant { goodCase with representsSpeciallySelected := true } = false
#guard solicitationCompliant { goodCase with representsSecondOrFinalNotice := true, secondOrFinalNoticeTrue := true } = true
#guard solicitationCompliant { goodCase with containsCopyOfRules := false } = false
#guard solicitationCompliant { goodCase with rulesDiscloseWinnerDates := false } = false
#guard solicitationCompliant { goodCase with createsFalseImpressionOfSource := true } = false
#guard sponsorFeeViolation { operatesOrAdministersSweepstakes := true, chargesFeeAsCondition := true } = true
#guard sponsorFeeViolation { offersPrizeWithPurchaseImpression := true, chargesFeeAsCondition := true } = true
#guard sponsorFeeViolation { operatesOrAdministersSweepstakes := true } = false
#guard sponsorFeeViolation { chargesFeeAsCondition := true } = false
#guard sponsorFeeViolation { operatesOrAdministersSweepstakes := true, chargesFeeAsCondition := true, merelyFurnishesPrize := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- fully compliant base (P03 P04 P14 P18 P19): every requirement met, no prohibited representation
#guard (solicitationCompliant {rulesHaveNoPurchaseMessage := true, messageSeparateParagraph := true, messageCapitalLetters := true, messageContrastingTypeface := true, messageNotSmallerThanLargestRulesType := true, rulesAppearOnEntryOrderDevice := true, rulesDiscloseWinnerDates := true, rulesProminentlyAndConsistentlyDesignated := true, containsCopyOfRules := true} == true)

-- not covered solicitation (P01): section applies only to covered solicitation materials
#guard (solicitationCompliant {coveredSolicitation := false} == true)

-- false winner representation (P01): may not represent winner unless in fact won
#guard (solicitationCompliant {representsWinner := true, rulesHaveNoPurchaseMessage := true, messageSeparateParagraph := true, messageCapitalLetters := true, messageContrastingTypeface := true, messageNotSmallerThanLargestRulesType := true, rulesAppearOnEntryOrderDevice := true, rulesDiscloseWinnerDates := true, rulesProminentlyAndConsistentlyDesignated := true, containsCopyOfRules := true} == false)

-- true winner representation (P01): unless person has in fact won
#guard (solicitationCompliant {representsWinner := true, personActuallyWon := true, rulesHaveNoPurchaseMessage := true, messageSeparateParagraph := true, messageCapitalLetters := true, messageContrastingTypeface := true, messageNotSmallerThanLargestRulesType := true, rulesAppearOnEntryOrderDevice := true, rulesDiscloseWinnerDates := true, rulesProminentlyAndConsistentlyDesignated := true, containsCopyOfRules := true} == true)

-- message not in capitals (P04): must be printed in capital letters
#guard (solicitationCompliant {rulesHaveNoPurchaseMessage := true, messageSeparateParagraph := true, messageCapitalLetters := false, messageContrastingTypeface := true, messageNotSmallerThanLargestRulesType := true, rulesAppearOnEntryOrderDevice := true, rulesDiscloseWinnerDates := true, rulesProminentlyAndConsistentlyDesignated := true, containsCopyOfRules := true} == false)

-- message smaller than largest type (P04): not smaller than largest typeface in rules
#guard (solicitationCompliant {rulesHaveNoPurchaseMessage := true, messageSeparateParagraph := true, messageCapitalLetters := true, messageContrastingTypeface := true, messageNotSmallerThanLargestRulesType := false, rulesAppearOnEntryOrderDevice := true, rulesDiscloseWinnerDates := true, rulesProminentlyAndConsistentlyDesignated := true, containsCopyOfRules := true} == false)

-- rules not on entry device, device lacks message (P03): if rules do not appear on entry-order device, message must be on it
#guard (solicitationCompliant {rulesHaveNoPurchaseMessage := true, messageSeparateParagraph := true, messageCapitalLetters := true, messageContrastingTypeface := true, messageNotSmallerThanLargestRulesType := true, rulesAppearOnEntryOrderDevice := false, entryOrderDeviceHasMessage := false, rulesDiscloseWinnerDates := true, rulesProminentlyAndConsistentlyDesignated := true, containsCopyOfRules := true} == false)

-- rules not on entry device, device has message (P03): message on both rules and device
#guard (solicitationCompliant {rulesHaveNoPurchaseMessage := true, messageSeparateParagraph := true, messageCapitalLetters := true, messageContrastingTypeface := true, messageNotSmallerThanLargestRulesType := true, rulesAppearOnEntryOrderDevice := false, entryOrderDeviceHasMessage := true, rulesDiscloseWinnerDates := true, rulesProminentlyAndConsistentlyDesignated := true, containsCopyOfRules := true} == true)

-- unordered entries disadvantaged (P05): (c) prohibits disadvantage
#guard (solicitationCompliant {unorderedEntriesDisadvantaged := true, rulesHaveNoPurchaseMessage := true, messageSeparateParagraph := true, messageCapitalLetters := true, messageContrastingTypeface := true, messageNotSmallerThanLargestRulesType := true, rulesAppearOnEntryOrderDevice := true, rulesDiscloseWinnerDates := true, rulesProminentlyAndConsistentlyDesignated := true, containsCopyOfRules := true} == false)

-- represents order advantage (P06): (d) prohibits it
#guard (solicitationCompliant {representsOrderAdvantage := true, rulesHaveNoPurchaseMessage := true, messageSeparateParagraph := true, messageCapitalLetters := true, messageContrastingTypeface := true, messageNotSmallerThanLargestRulesType := true, rulesAppearOnEntryOrderDevice := true, rulesDiscloseWinnerDates := true, rulesProminentlyAndConsistentlyDesignated := true, containsCopyOfRules := true} == false)

-- false specially selected (P07): unless true
#guard (solicitationCompliant {representsSpeciallySelected := true, rulesHaveNoPurchaseMessage := true, messageSeparateParagraph := true, messageCapitalLetters := true, messageContrastingTypeface := true, messageNotSmallerThanLargestRulesType := true, rulesAppearOnEntryOrderDevice := true, rulesDiscloseWinnerDates := true, rulesProminentlyAndConsistentlyDesignated := true, containsCopyOfRules := true} == false)

-- true specially selected (P07): true representation allowed
#guard (solicitationCompliant {representsSpeciallySelected := true, speciallySelectedTrue := true, rulesHaveNoPurchaseMessage := true, messageSeparateParagraph := true, messageCapitalLetters := true, messageContrastingTypeface := true, messageNotSmallerThanLargestRulesType := true, rulesAppearOnEntryOrderDevice := true, rulesDiscloseWinnerDates := true, rulesProminentlyAndConsistentlyDesignated := true, containsCopyOfRules := true} == true)

-- false special treatment (P08): unless true
#guard (solicitationCompliant {representsSpecialTreatment := true, rulesHaveNoPurchaseMessage := true, messageSeparateParagraph := true, messageCapitalLetters := true, messageContrastingTypeface := true, messageNotSmallerThanLargestRulesType := true, rulesAppearOnEntryOrderDevice := true, rulesDiscloseWinnerDates := true, rulesProminentlyAndConsistentlyDesignated := true, containsCopyOfRules := true} == false)

-- false second notice (P09): unless true
#guard (solicitationCompliant {representsSecondOrFinalNotice := true, rulesHaveNoPurchaseMessage := true, messageSeparateParagraph := true, messageCapitalLetters := true, messageContrastingTypeface := true, messageNotSmallerThanLargestRulesType := true, rulesAppearOnEntryOrderDevice := true, rulesDiscloseWinnerDates := true, rulesProminentlyAndConsistentlyDesignated := true, containsCopyOfRules := true} == false)

-- urgency with limited period and disclosed date (P10): both exceptions met
#guard (solicitationCompliant {conveysUrgency := true, limitedTimePeriodExists := true, deadlineDateDisclosedInBody := true, rulesHaveNoPurchaseMessage := true, messageSeparateParagraph := true, messageCapitalLetters := true, messageContrastingTypeface := true, messageNotSmallerThanLargestRulesType := true, rulesAppearOnEntryOrderDevice := true, rulesDiscloseWinnerDates := true, rulesProminentlyAndConsistentlyDesignated := true, containsCopyOfRules := true} == true)

-- urgency, limited period, date not disclosed (P10): date must be disclosed
#guard (solicitationCompliant {conveysUrgency := true, limitedTimePeriodExists := true, deadlineDateDisclosedInBody := false, rulesHaveNoPurchaseMessage := true, messageSeparateParagraph := true, messageCapitalLetters := true, messageContrastingTypeface := true, messageNotSmallerThanLargestRulesType := true, rulesAppearOnEntryOrderDevice := true, rulesDiscloseWinnerDates := true, rulesProminentlyAndConsistentlyDesignated := true, containsCopyOfRules := true} == false)

-- simulates official document (P12): (i)(1)
#guard (solicitationCompliant {simulatesOfficialDocument := true, rulesHaveNoPurchaseMessage := true, messageSeparateParagraph := true, messageCapitalLetters := true, messageContrastingTypeface := true, messageNotSmallerThanLargestRulesType := true, rulesAppearOnEntryOrderDevice := true, rulesDiscloseWinnerDates := true, rulesProminentlyAndConsistentlyDesignated := true, containsCopyOfRules := true} == false)

-- rules omit winner date (P14): (j) requires disclosure
#guard (solicitationCompliant {rulesHaveNoPurchaseMessage := true, messageSeparateParagraph := true, messageCapitalLetters := true, messageContrastingTypeface := true, messageNotSmallerThanLargestRulesType := true, rulesAppearOnEntryOrderDevice := true, rulesDiscloseWinnerDates := false, rulesProminentlyAndConsistentlyDesignated := true, containsCopyOfRules := true} == false)

-- no copy of rules (P19): each solicitation shall contain a copy
#guard (solicitationCompliant {rulesHaveNoPurchaseMessage := true, messageSeparateParagraph := true, messageCapitalLetters := true, messageContrastingTypeface := true, messageNotSmallerThanLargestRulesType := true, rulesAppearOnEntryOrderDevice := true, rulesDiscloseWinnerDates := true, rulesProminentlyAndConsistentlyDesignated := true, containsCopyOfRules := false} == false)

-- operator charges fee (P21 P23): sponsor may not charge fee
#guard (sponsorFeeViolation {operatesOrAdministersSweepstakes := true, chargesFeeAsCondition := true} == true)

-- prize offeror charges fee (P21 P24): (ii) sponsor
#guard (sponsorFeeViolation {offersPrizeWithPurchaseImpression := true, chargesFeeAsCondition := true} == true)

-- operator no fee (P21): no fee
#guard (sponsorFeeViolation {operatesOrAdministersSweepstakes := true} == false)

-- non-sponsor charges fee (P22): not a sweepstakes sponsor
#guard (sponsorFeeViolation {chargesFeeAsCondition := true} == false)

-- mere prize furnisher charges fee (P25): not deemed a sponsor
#guard (sponsorFeeViolation {merelyFurnishesPrize := true, chargesFeeAsCondition := true} == false)

end CaliforniaLaw.BPC.S17539_15
