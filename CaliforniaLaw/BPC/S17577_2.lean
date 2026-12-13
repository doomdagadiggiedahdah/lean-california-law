/-!
# Business and Professions Code § 17577.2

Status: **passed**

## The law

Stats. 2013, Ch. 403, Sec. 1 (AB 119, 2013-14 session). In force from 2014-01-01.

**P01** It is unlawful for any person to do any of the following in connection with the sale, lease, rental, offer to sell, lease, rent, or other disposition of water treatment devices:

**P02** (a) Make any untrue or misleading oral or written statements regarding the presence of one or more contaminants in water, or the performance of water treatment devices, including, but not limited to, the following oral or written statements:

**P03** (1) (A) Any contaminant exists in the water of any person to whom the statement is directed unless the statement is true, is reasonably based on factual data, and at least a written
summary of the factual data, that has been prepared or approved by the source of the factual data, is disclosed to the person to whom the statement is directed before that person executes any contract for the purchase, lease, or rental of a water treatment device.

**P04** (B) Any contaminant may exist in the water of any person to whom the statement is directed unless the statement is true and is reasonably based on factual data.

**P05** (2) A relationship between water quality and acute or chronic illness exists as a scientific certainty unless that statement is true.

**P06** (3) The public water system, utility, or treatment plant that supplies water to the person to whom the statement is directed does not test, treat, or remove particular
substances from water treated by it unless the statement is true.

**P07** (4) A water treatment device removes particular contaminants or other substances from water unless the statement is true, is reasonably based on factual data in existence at the time the statement is made, and the requirements of subparagraphs (A) through (C) are satisfied.

**P08** (A) If the particular contaminants or other substances mentioned in the statement described in paragraph (4) are not necessarily in the water of the person to whom the statement is made, the following disclosure or its equivalent must be clearly and conspicuously made: “The contaminants or other substances removed or reduced by this water treatment device are not necessarily in your water.”

**P09** (B) If the statement described in paragraph (4) is oral, the disclosure described in subparagraph (A) shall be made orally and shall immediately follow the statement.

**P10** If the statement is in writing, the disclosure shall be in writing and shall be placed
immediately next to the written statement.

**P11** (C) Notwithstanding subparagraph (A), no statement about the ability of a water treatment device to remove particular contaminants or other substances shall be used to imply falsely that any of those contaminants or other substances are present in the water of the person to whom the statement is made.

**P12** (5) Use news events, reports, or descriptions of water quality problems or health hazards associated with water systems or suppliers different from the systems or suppliers of the intended consumer unless, at the same time, the seller sets forth conspicuously and prominently a statement, if true, that the seller has no information that the intended consumer’s water supply has the water quality problems or health hazards referred
to in the news events, reports, or descriptions.

**P13** (6) A water treatment device would provide a health benefit or diminish a health risk unless it would do so.

**P14** (7) A water treatment device will solve or contribute to the solution of any problem unless the statement is true.

**P15** (b) Perform precipitation tests of the individual consumer’s drinking water without also clearly informing the consumer of the results, scope, and limits of the test.

**P16** Precipitation tests may only be used to demonstrate the hardness or other nonhealth-related characteristics of the water being tested.

**P17** (c) Notwithstanding subdivision (a), make product performance claims or product benefit claims
that the device affects the health or the safety of drinking water, unless the device complies with Article 3 (commencing with Section 116825) of Chapter 5 of Part 12 of Division 104 of the Health and Safety Code.

**P18** This subdivision does not apply to the making of truthful and nonmisleading claims regarding the removal or reduction of contaminants not associated with a health or safety claim pursuant to Article 3 (commencing with Section 116825) of Chapter 5 of Part 12 of Division 104 of the Health and Safety Code.

**P19** (d) Use pictures, exhibits, graphs, charts, other graphic portrayals, endorsements, or testimonials in any untrue or misleading manner.

**P20** (e) Fail to disclose clearly and conspicuously, in writing, to the purchaser, lessee, or renter, prior to the time of purchase, lease,
or rent, the importance of maintaining the water treatment device according to the manufacturer’s instructions, including, if applicable, replacement of screens and filters.

**P21** In addition, a separate printed gummed label, tag, or other convenient form of reminder of the importance of proper maintenance shall be provided to the purchaser, lessee, or renter.
-/

/-!
## Choices made where the text is open

- P16: "Precipitation tests may only be used to demonstrate the hardness or other nonhealth-related characteristics" has no stated "unlawful" link. I treated using the test beyond that as unlawful under (b).
- P02: I read the general ban on untrue or misleading statements as applying to every statement kind in addition to the kind-specific tests.
- P09/P10: One flag (disclosurePlacedProperly) covers both oral and written placement; the placement check applies only when contaminantsNotNecessarilyInWater is true.
- P11: "Notwithstanding subparagraph (A)" is read as: falsely implying presence is always a violation for a removal statement, even where the (A) disclosure was made.
- P12: A true no-information statement is required; if the seller does have information about the consumer's supply, the statement can't be true and the use is unlawful.
- P03: When no contract is ever signed and no summary was given, the header says to set the summary flag false, so a "contaminant exists" statement is unlawful. A person may wish to confirm that is intended.
- P18: The exception is applied whenever onlyTruthfulNonHealthRemovalClaims is true, which switches off (c) entirely for that case.
- P20/P21: Subdivision (e) requires both the written pre-sale disclosure and the separate reminder; missing either is a violation. The header has no fact for whether the "importance of maintenance" disclosure is applicable (e.g. no maintenance needed); "if applicable" is read to cover only filter and screen replacement.
- Written maintenance disclosure given but no separate reminder label (P21): "shall be provided" sits after the "fail to disclose" item, so whether omitting it is "unlawful" under P01 is unclear.
- Precipitation test explained but used beyond nonhealth characteristics (P16): "may only be used" is not phrased as one of the listed unlawful acts.
- News events used when the seller has information about the consumer's supply (P12): "a statement, if true" can mean the exception is unavailable (unlawful) or that no statement is required.
- Health or safety claim made while `onlyTruthfulNonHealthRemovalClaims` is also true (P17, P18): the two flags contradict each other.
-/

/-!
## Points a checker marked as unclear or missing

- P12 'a statement, if true, that the seller has no information...' can be read two ways. The code treats a seller that does have information about the consumer's supply as unable to cure, so the use is unlawful. The other reading is that the disclaimer is required only when it would be true, so the use would be lawful. The code's reading is fair.
- P03 requires the written summary 'before that person executes any contract'. When no contract is ever signed and no summary is given, the code counts the statement as unlawful rather than satisfied vacuously.
- P16 ('may only be used to demonstrate hardness...') is read as a separate prohibition within (b). That is reasonable.
- P21 (the separate maintenance reminder) is treated as part of the (e) violation, and (e) applies only when a purchase, lease or rental actually happened. Both are fair readings.
-/

namespace CaliforniaLaw.BPC.S17577_2

/-- Kind of statement made about water or a water treatment device (P02-P14). -/
inductive StatementKind where
  /-- Says a contaminant exists in this person's water (P03). -/
  | contaminantExists
  /-- Says a contaminant may exist in this person's water (P04). -/
  | contaminantMayExist
  /-- Says a relationship between water quality and acute or chronic illness exists as a scientific certainty (P05). -/
  | illnessCertainty
  /-- Says the supplying public water system, utility or plant does not test, treat or remove particular substances (P06). -/
  | supplierDoesNotTreat
  /-- Says a device removes particular contaminants or substances (P07-P11). -/
  | deviceRemoves
  /-- Uses news events, reports or descriptions of water problems of other systems or suppliers (P12). -/
  | newsEvents
  /-- Says a device provides a health benefit or reduces a health risk (P13). -/
  | healthBenefit
  /-- Says a device will solve or help solve any problem (P14). -/
  | solvesProblem
  /-- Any other statement about contaminants in water or device performance (P02). -/
  | other
  deriving DecidableEq, Repr

/-- One statement made in connection with the sale, lease or rental. -/
structure Statement where
  /-- Kind of statement (P02-P14). -/
  kind : StatementKind := StatementKind.other
  /-- True if the statement is true (P03-P07, P13, P14). -/
  isTrue : Bool := true
  /-- True if the statement is reasonably based on factual data (P03, P04, P07). -/
  reasonablyBasedOnFactualData : Bool := false
  /-- True if that factual data existed when the statement was made (P07). -/
  dataExistedWhenMade : Bool := false
  /-- True if a written summary of the factual data, prepared or approved by the data's source, was disclosed to the person before the person executed any contract for purchase, lease or rental (P03). Set true if the summary was given in time; set false if it was never given or was given only after signing, including when no contract is ever signed and no summary was given. -/
  writtenSummaryDisclosedBeforeContract : Bool := false
  /-- True if the statement is otherwise untrue or misleading (P02). -/
  untrueOrMisleading : Bool := false
  /-- True if the statement is oral; false if written (P09, P10). -/
  isOral : Bool := false
  /-- True if the contaminants or substances named are not necessarily in this person's water (P08). -/
  contaminantsNotNecessarilyInWater : Bool := false
  /-- True if the statement of the form "The contaminants or other substances removed or reduced by this water treatment device are not necessarily in your water" (or equivalent) was clearly and conspicuously made (P08). -/
  notNecessarilyInYourWaterDisclosureMade : Bool := false
  /-- True if the disclosure was in the right place: oral and immediately following an oral statement, or written and immediately next to a written statement (P09, P10). -/
  disclosurePlacedProperly : Bool := false
  /-- True if the statement is used to falsely imply the contaminants are present in this person's water (P11). -/
  impliesFalselyPresent : Bool := false
  /-- True if the seller conspicuously and prominently stated, at the same time and truthfully, that the seller has no information that the consumer's supply has the problems reported (P12). -/
  noInformationStatementSetForth : Bool := false
  /-- True if the seller actually has information that the consumer's own water supply has the problems or hazards referred to, so the no-information statement could not truthfully be made (P12). If true, the statement is not "true" and cannot cure a use of news events. -/
  sellerHasInfoAboutConsumersSupply : Bool := false
  deriving DecidableEq, Repr

/-- The seller's conduct in connection with a sale, lease, rental, offer or other disposition of water treatment devices (P01). -/
structure Case where
  /-- True if the conduct is in connection with sale, lease, rental, offer or other disposition of water treatment devices (P01). -/
  inConnectionWithDisposition : Bool := true
  /-- True if a purchase, lease or rental actually took place, so a purchaser, lessee or renter exists. Subdivision (e) (P20, P21) can only be violated when this is true; a mere offer that is declined is false (P20, P21). -/
  transactionOccurred : Bool := false
  /-- Statements made (P02-P14). -/
  statements : List Statement := []
  /-- True if a precipitation test of the consumer's drinking water was performed (P15). -/
  precipitationTestPerformed : Bool := false
  /-- True if the consumer was clearly told the results, scope and limits of the test (P15). -/
  testResultsScopeLimitsExplained : Bool := false
  /-- True if the precipitation test was used for anything other than showing hardness or other nonhealth-related characteristics (P16). -/
  precipitationUsedBeyondNonhealth : Bool := false
  /-- True if a product performance or benefit claim was made that the device affects the health or safety of drinking water (P17). -/
  healthOrSafetyClaimMade : Bool := false
  /-- True if the device complies with Article 3 (commencing with Section 116825) of Chapter 5 of Part 12 of Division 104 of the Health and Safety Code (P17). -/
  deviceCompliesWithHSCArticle3 : Bool := false
  /-- True if the only claims are truthful, nonmisleading claims about removing or reducing contaminants not associated with a health or safety claim under that Article (P18). -/
  onlyTruthfulNonHealthRemovalClaims : Bool := false
  /-- True if pictures, exhibits, graphs, charts, other graphics, endorsements or testimonials were used in an untrue or misleading manner (P19). -/
  graphicsOrTestimonialsMisleading : Bool := false
  /-- True if the importance of maintaining the device per the manufacturer's instructions (including replacing screens and filters if applicable) was disclosed clearly and conspicuously in writing to the purchaser, lessee or renter before purchase, lease or rent (P20). Only relevant when transactionOccurred is true. -/
  maintenanceDisclosedInWritingBefore : Bool := false
  /-- True if a separate printed gummed label, tag or other convenient reminder of the importance of proper maintenance was provided (P21). -/
  separateMaintenanceReminderProvided : Bool := false
  deriving DecidableEq, Repr

/- Helper: whether one statement violates subdivision (a) (P02-P14).
"Make any untrue or misleading oral or written statements regarding the presence of one or more
contaminants in water, or the performance of water treatment devices, including ..." plus the
specific kinds:
(1)(A) "Any contaminant exists ... unless the statement is true, is reasonably based on factual data,
and at least a written summary ... is disclosed ... before that person executes any contract";
(B) "may exist ... unless the statement is true and is reasonably based on factual data";
(2),(3),(6),(7) "unless the statement is true";
(4) "removes particular contaminants ... unless the statement is true, is reasonably based on factual
data in existence at the time the statement is made, and the requirements of subparagraphs (A)
through (C) are satisfied": (A) disclosure if not necessarily in the water, (B) placement,
(C) "no statement ... shall be used to imply falsely that any of those contaminants ... are present";
(5) news events "unless, at the same time, the seller sets forth conspicuously and prominently a
statement, if true, that the seller has no information ...".
Plainest reading: the general untrueOrMisleading flag makes any statement unlawful, in addition to
the kind-specific tests. The placement rule (B) is applied only when the (A) disclosure is required. -/
def statementViolates (s : Statement) : Bool :=
  s.untrueOrMisleading ||
  (match s.kind with
   | StatementKind.contaminantExists =>
       !(s.isTrue && s.reasonablyBasedOnFactualData && s.writtenSummaryDisclosedBeforeContract)
   | StatementKind.contaminantMayExist =>
       !(s.isTrue && s.reasonablyBasedOnFactualData)
   | StatementKind.illnessCertainty => !s.isTrue
   | StatementKind.supplierDoesNotTreat => !s.isTrue
   | StatementKind.deviceRemoves =>
       !(s.isTrue && s.reasonablyBasedOnFactualData && s.dataExistedWhenMade) ||
       (s.contaminantsNotNecessarilyInWater &&
         !(s.notNecessarilyInYourWaterDisclosureMade && s.disclosurePlacedProperly)) ||
       s.impliesFalselyPresent
   | StatementKind.newsEvents =>
       !(s.noInformationStatementSetForth && !s.sellerHasInfoAboutConsumersSupply)
   | StatementKind.healthBenefit => !s.isTrue
   | StatementKind.solvesProblem => !s.isTrue
   | StatementKind.other => false)

/- Helper for (b): "Perform precipitation tests of the individual consumer's drinking water without
also clearly informing the consumer of the results, scope, and limits of the test. Precipitation tests
may only be used to demonstrate the hardness or other nonhealth-related characteristics". The second
sentence is read as a prohibition (see the open points above). -/
def precipitationViolates (c : Case) : Bool :=
  c.precipitationTestPerformed &&
  (!c.testResultsScopeLimitsExplained || c.precipitationUsedBeyondNonhealth)

/- Helper for (c): "Notwithstanding subdivision (a), make product performance claims or product
benefit claims that the device affects the health or the safety of drinking water, unless the device
complies with Article 3 ... This subdivision does not apply to the making of truthful and nonmisleading
claims regarding the removal or reduction of contaminants not associated with a health or safety claim". -/
def healthClaimViolates (c : Case) : Bool :=
  c.healthOrSafetyClaimMade && !c.deviceCompliesWithHSCArticle3 &&
  !c.onlyTruthfulNonHealthRemovalClaims

/- Helper for (e): "Fail to disclose clearly and conspicuously, in writing, to the purchaser, lessee,
or renter, prior to the time of purchase, lease, or rent, the importance of maintaining the water
treatment device ... In addition, a separate printed gummed label, tag, or other convenient form of
reminder ... shall be provided". Both are required; only when a transaction occurred. -/
def maintenanceViolates (c : Case) : Bool :=
  c.transactionOccurred &&
  (!c.maintenanceDisclosedInWritingBefore || !c.separateMaintenanceReminderProvided)

/-- Whether the conduct is unlawful under this section (P01-P21). Does NOT cover penalties or remedies. -/
/- "It is unlawful for any person to do any of the following in connection with the sale, lease,
rental, offer to sell, lease, rent, or other disposition of water treatment devices: (a) ... (b) ...
(c) ... (d) Use pictures, exhibits, graphs, charts, other graphic portrayals, endorsements, or
testimonials in any untrue or misleading manner. (e) ..." Unlawful if any subdivision is violated. -/
def isUnlawful (c : Case) : Bool :=
  c.inConnectionWithDisposition &&
  (c.statements.any statementViolates ||
   precipitationViolates c ||
   healthClaimViolates c ||
   c.graphicsOrTestimonialsMisleading ||
   maintenanceViolates c)

#guard isUnlawful {} = false
#guard isUnlawful { statements := [{ kind := StatementKind.contaminantExists, isTrue := true, reasonablyBasedOnFactualData := true, writtenSummaryDisclosedBeforeContract := true }] } = false
#guard isUnlawful { statements := [{ kind := StatementKind.contaminantExists, isTrue := true, reasonablyBasedOnFactualData := true, writtenSummaryDisclosedBeforeContract := false }] } = true
#guard isUnlawful { statements := [{ kind := StatementKind.contaminantMayExist, isTrue := true, reasonablyBasedOnFactualData := true }] } = false
#guard isUnlawful { statements := [{ kind := StatementKind.contaminantMayExist, isTrue := true, reasonablyBasedOnFactualData := false }] } = true
#guard isUnlawful { statements := [{ kind := StatementKind.illnessCertainty, isTrue := false }] } = true
#guard isUnlawful { statements := [{ kind := StatementKind.deviceRemoves, isTrue := true, reasonablyBasedOnFactualData := true, dataExistedWhenMade := true }] } = false
#guard isUnlawful { statements := [{ kind := StatementKind.deviceRemoves, isTrue := true, reasonablyBasedOnFactualData := true, dataExistedWhenMade := true, contaminantsNotNecessarilyInWater := true }] } = true
#guard isUnlawful { statements := [{ kind := StatementKind.deviceRemoves, isTrue := true, reasonablyBasedOnFactualData := true, dataExistedWhenMade := true, contaminantsNotNecessarilyInWater := true, notNecessarilyInYourWaterDisclosureMade := true, disclosurePlacedProperly := true }] } = false
#guard isUnlawful { statements := [{ kind := StatementKind.deviceRemoves, isTrue := true, reasonablyBasedOnFactualData := true, dataExistedWhenMade := true, impliesFalselyPresent := true }] } = true
#guard isUnlawful { statements := [{ kind := StatementKind.newsEvents }] } = true
#guard isUnlawful { statements := [{ kind := StatementKind.newsEvents, noInformationStatementSetForth := true }] } = false
#guard isUnlawful { statements := [{ kind := StatementKind.newsEvents, noInformationStatementSetForth := true, sellerHasInfoAboutConsumersSupply := true }] } = true
#guard isUnlawful { precipitationTestPerformed := true, testResultsScopeLimitsExplained := true } = false
#guard isUnlawful { precipitationTestPerformed := true, testResultsScopeLimitsExplained := false } = true
#guard isUnlawful { healthOrSafetyClaimMade := true, deviceCompliesWithHSCArticle3 := false } = true
#guard isUnlawful { healthOrSafetyClaimMade := true, deviceCompliesWithHSCArticle3 := true } = false
#guard isUnlawful { graphicsOrTestimonialsMisleading := true } = true
#guard isUnlawful { transactionOccurred := true, maintenanceDisclosedInWritingBefore := true, separateMaintenanceReminderProvided := true } = false
#guard isUnlawful { transactionOccurred := true, maintenanceDisclosedInWritingBefore := true, separateMaintenanceReminderProvided := false } = true
#guard isUnlawful { transactionOccurred := false } = false
#guard isUnlawful { inConnectionWithDisposition := false, graphicsOrTestimonialsMisleading := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nothing done (P01): no prohibited conduct
#guard (isUnlawful {} == false)

-- contaminant exists: true, based, summary given (P03): all three conditions satisfied
#guard (isUnlawful {statements := [{kind := StatementKind.contaminantExists, isTrue := true, reasonablyBasedOnFactualData := true, writtenSummaryDisclosedBeforeContract := true}]} == false)

-- contaminant exists: no written summary (P03): summary not disclosed before contract
#guard (isUnlawful {statements := [{kind := StatementKind.contaminantExists, isTrue := true, reasonablyBasedOnFactualData := true, writtenSummaryDisclosedBeforeContract := false}]} == true)

-- contaminant exists: not based on data (P03): not reasonably based on factual data
#guard (isUnlawful {statements := [{kind := StatementKind.contaminantExists, isTrue := true, reasonablyBasedOnFactualData := false, writtenSummaryDisclosedBeforeContract := true}]} == true)

-- contaminant may exist: true and based (P04): true and reasonably based
#guard (isUnlawful {statements := [{kind := StatementKind.contaminantMayExist, isTrue := true, reasonablyBasedOnFactualData := true}]} == false)

-- contaminant may exist: not based (P04): not reasonably based
#guard (isUnlawful {statements := [{kind := StatementKind.contaminantMayExist, isTrue := true, reasonablyBasedOnFactualData := false}]} == true)

-- illness certainty untrue (P05): untrue scientific certainty statement
#guard (isUnlawful {statements := [{kind := StatementKind.illnessCertainty, isTrue := false}]} == true)

-- supplier does not treat, untrue (P06): untrue statement about supplier
#guard (isUnlawful {statements := [{kind := StatementKind.supplierDoesNotTreat, isTrue := false}]} == true)

-- device removes: all conditions met (P07): true, based on existing data, no disclosure needed
#guard (isUnlawful {statements := [{kind := StatementKind.deviceRemoves, isTrue := true, reasonablyBasedOnFactualData := true, dataExistedWhenMade := true}]} == false)

-- device removes: disclosure made and placed (P07 P08 P09 P10): required disclosure properly made
#guard (isUnlawful {statements := [{kind := StatementKind.deviceRemoves, isTrue := true, reasonablyBasedOnFactualData := true, dataExistedWhenMade := true, contaminantsNotNecessarilyInWater := true, notNecessarilyInYourWaterDisclosureMade := true, disclosurePlacedProperly := true}]} == false)

-- device removes: disclosure missing (P07 P08): (A) disclosure required but not made
#guard (isUnlawful {statements := [{kind := StatementKind.deviceRemoves, isTrue := true, reasonablyBasedOnFactualData := true, dataExistedWhenMade := true, contaminantsNotNecessarilyInWater := true, notNecessarilyInYourWaterDisclosureMade := false}]} == true)

-- device removes: disclosure misplaced (P09 P10): (B) placement not satisfied
#guard (isUnlawful {statements := [{kind := StatementKind.deviceRemoves, isTrue := true, reasonablyBasedOnFactualData := true, dataExistedWhenMade := true, contaminantsNotNecessarilyInWater := true, notNecessarilyInYourWaterDisclosureMade := true, disclosurePlacedProperly := false}]} == true)

-- device removes: data did not exist then (P07): data must exist at time statement made
#guard (isUnlawful {statements := [{kind := StatementKind.deviceRemoves, isTrue := true, reasonablyBasedOnFactualData := true, dataExistedWhenMade := false}]} == true)

-- device removes: implies falsely present (P11): (C) violated
#guard (isUnlawful {statements := [{kind := StatementKind.deviceRemoves, isTrue := true, reasonablyBasedOnFactualData := true, dataExistedWhenMade := true, impliesFalselyPresent := true}]} == true)

-- news events with no-information statement (P12): required statement set forth and true
#guard (isUnlawful {statements := [{kind := StatementKind.newsEvents, noInformationStatementSetForth := true, sellerHasInfoAboutConsumersSupply := false}]} == false)

-- news events without statement (P12): no no-information statement
#guard (isUnlawful {statements := [{kind := StatementKind.newsEvents, noInformationStatementSetForth := false, sellerHasInfoAboutConsumersSupply := false}]} == true)

-- health benefit untrue (P13): device would not provide the benefit
#guard (isUnlawful {statements := [{kind := StatementKind.healthBenefit, isTrue := false}]} == true)

-- other misleading statement (P02): untrue or misleading statement
#guard (isUnlawful {statements := [{kind := StatementKind.other, untrueOrMisleading := true}]} == true)

-- good and bad statements together (P04 P14): one prohibited statement suffices
#guard (isUnlawful {statements := [{kind := StatementKind.contaminantMayExist, isTrue := true, reasonablyBasedOnFactualData := true}, {kind := StatementKind.solvesProblem, isTrue := false}]} == true)

-- precipitation test unexplained (P15): results, scope and limits not explained
#guard (isUnlawful {precipitationTestPerformed := true, testResultsScopeLimitsExplained := false} == true)

-- health claim, device noncompliant (P17): health claim without compliance
#guard (isUnlawful {healthOrSafetyClaimMade := true, deviceCompliesWithHSCArticle3 := false, onlyTruthfulNonHealthRemovalClaims := false} == true)

-- misleading graphics (P19): (d)
#guard (isUnlawful {graphicsOrTestimonialsMisleading := true} == true)

-- sale without maintenance disclosure (P20): failure to disclose maintenance importance
#guard (isUnlawful {transactionOccurred := true, maintenanceDisclosedInWritingBefore := false, separateMaintenanceReminderProvided := true} == true)

-- not in connection with disposition (P01): prohibitions apply only in connection with sale, lease, etc.
#guard (isUnlawful {inConnectionWithDisposition := false, graphicsOrTestimonialsMisleading := true} == false)

end CaliforniaLaw.BPC.S17577_2
