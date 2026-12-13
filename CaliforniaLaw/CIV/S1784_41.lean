/-!
# Civil Code § 1784.41

Status: **passed**

## The law

Stats. 2025, Ch. 354, Sec. 1 (SB 766, 2025-26 session). In force from 2026-10-01.

**P01** It is a violation of this title for any dealer to fail to make any disclosure required by this section clearly and conspicuously.

**P02** (a) In connection with the sale or financing of a vehicle, a vehicle’s total price shall be disclosed as follows:

**P03** (1) In any advertisement that references a specific vehicle for sale.

**P04** (2) In any advertisement that represents any monetary amount or financing term for a specific vehicle.

**P05** (3) In the first written communication with a consumer that includes a reference
regarding a specific vehicle for sale, or any monetary amount or financing term for any vehicle.

**P06** With respect to the first written communication, both of the following apply:

**P07** (A) The total price for the vehicle shall be disclosed at least once in the dealer’s first response regarding that specific vehicle to the consumer.

**P08** (B) A dealer shall retain a copy of the communication identified by this paragraph for at least two years and shall provide a copy of the communication to the customer upon written request.

**P09** (b) When making any written representation during the negotiation to purchase or lease a specific vehicle about an add-on product or service, the dealer shall disclose at least once that the add-on is not required and
the consumer can purchase or lease the vehicle without the add-on.

**P10** This disclosure shall be in writing and shall be clear and conspicuous.

**P11** If the transaction is negotiated
primarily in a language identified by subdivision (b) of Section 1632, the disclosure required by this paragraph shall also be provided in that language.

**P12** (c) (1) When making any written representation during the negotiation to purchase or lease a specific vehicle about a monthly payment for any vehicle, the dealer shall disclose at least once, clearly and conspicuously and in writing, the total amount the consumer will pay to purchase or lease the vehicle at that monthly payment after making all payments as scheduled.

**P13** (2) If the total amount disclosed assumes the consumer will provide consideration, including in the form of a cash downpayment or trade-in valuation, the dealer shall disclose the amount of consideration to be provided by the
consumer.

**P14** This disclosure shall be in writing and shall be clear and conspicuous.

**P15** If the transaction is negotiated primarily in a language identified by subdivision (b) of Section 1632, the disclosure required by this paragraph shall also be provided in that language.

**P16** (d) If the dealer makes any written comparison between payment options during the negotiation to purchase or lease a specific vehicle that includes discussion of lower monthly payments, the dealer shall disclose that lower monthly payments often increase the total amount the consumer will pay to purchase or lease the vehicle.

**P17** Use of an internet-based tool that allows consumers to adjust financing parameters shall not constitute a violation of this section.

**P18** (e) The disclosures required by subdivisions (b), (c), and (d)
may be incorporated into a document that includes the written disclosures required by Section 2982.2.

**P19** (f) Subdivision (a) shall not be construed to modify vehicle advertising requirements in Section 11713.1 or Section 11713.16 of the Vehicle Code.

**P20** This includes, but is not limited to, the advertisement or communication of rebates and incentives that are disclosed separately from a vehicle’s total price.

**P21** (g) This section shall not apply to a used vehicle sold at an auction.
-/

/-!
## Choices made where the text is open

- P07 vs P05: (a)(3) speaks of the "first written communication" while (A) says the dealer's "first response regarding that specific vehicle"; these may differ. Modelled only as the first written communication.
- P11 and P15: P11 says "this paragraph" inside (b) and P15 follows (c)(2) only; the header applies the language rule to both the (b) and (c) written disclosures. Modelled that way (flag set if an add-on or monthly payment written representation exists); it may cover only (c)(2) in P15.
- P17: the internet tool sentence is read as removing the (d) warning only; it says "this section" so could reach other disclosures.
- If the communication is not by a dealer in connection with a sale or financing, all disclosures are treated as not required.
- Header seems to lack facts for whether a communication is written (for (b)-(d) it is assumed by the field names) and whether an advertisement is covered by the (a)(1) or (a)(2) test when about no specific vehicle.
- P16: "comparison between payment options that includes discussion of lower monthly payments" is taken as the given Bool.
- Whether the language requirement in P15 ("this paragraph", placed after (c)(2)) is triggered by a (c)(1) monthly payment representation alone when the total assumes no consumer consideration.
- Whether a consideration-amount disclosure (P13) is needed when the total assumes consideration but no monthly-payment representation was made (no "total amount disclosed" exists).
- Whether subdivisions (b)-(d) still apply when the communication is not in connection with sale or financing by a dealer (isDealerSaleOrFinancing false).
-/

/-!
## Points a checker marked as unclear or missing

- P17 ('Use of an internet-based tool that allows consumers to adjust financing parameters shall not constitute a violation of this section') is applied only to the lower-payment warning in (d). Because P17 sits in subdivision (d), that is a fair reading. A broader reading would also excuse the (c) monthly-payment disclosures when they come from such a tool, and the facts cannot express that.
- P15 says 'the disclosure required by this paragraph' and sits under (c)(2). Read narrowly, the language duplicate would then be required only for the consideration disclosure. The code applies it to any (c) monthly-payment representation, following the drafting of P11 for (b). Both readings are plausible.
- The code does not require the (d) lower-payment warning to be given in the Section 1632 language. P11 and P15 name only (b) and (c), so this is consistent with the text.
- P01's 'clearly and conspicuously' requirement, P07's timing rule (first response about that specific vehicle), and P08's duty to provide a copy on written request are not modeled.
-/

namespace CaliforniaLaw.CIV.S1784_41

/-- Which disclosures are required (each true means required, to be made clearly and conspicuously). -/
structure Required where
  /-- The vehicle's total price must be disclosed (subdivision (a), P02-P07). -/
  totalPrice : Bool := false
  /-- A written disclosure that the add-on is not required and the vehicle can be bought or leased without it (subdivision (b), P09, P10). -/
  addOnNotRequired : Bool := false
  /-- A written disclosure of the total the consumer will pay after all scheduled payments at that monthly payment (subdivision (c)(1), P12). -/
  totalAtMonthlyPayment : Bool := false
  /-- A disclosure of the consideration (cash downpayment, trade-in) the consumer provides, assumed in that total (subdivision (c)(2), P13). -/
  considerationAmount : Bool := false
  /-- A disclosure that lower monthly payments often increase the total paid (subdivision (d), P16). -/
  lowerPaymentWarning : Bool := false
  /-- The written disclosures of (b) and (c) must also be given in the Section 1632(b) language used (P11, P15). -/
  alsoInNegotiationLanguage : Bool := false
  deriving DecidableEq, Repr

/-- Facts about a dealer's advertisement or communication (CIV 1784.41). -/
structure Case where
  /-- The communication is by a dealer in connection with the sale or financing of a vehicle (P02). -/
  isDealerSaleOrFinancing : Bool := true
  /-- The vehicle is a used vehicle sold at an auction (P21). -/
  usedVehicleSoldAtAuction : Bool := false
  /-- The communication is an advertisement that references a specific vehicle for sale (P03). -/
  adReferencesSpecificVehicle : Bool := false
  /-- The advertisement represents a monetary amount or financing term for a specific vehicle (P04). -/
  adRepresentsAmountForSpecificVehicle : Bool := false
  /-- It is the first written communication with the consumer (P05). -/
  isFirstWrittenCommunication : Bool := false
  /-- That first communication references a specific vehicle for sale, or any monetary amount or financing term for any vehicle (P05). -/
  firstCommReferencesVehicleOrAmount : Bool := false
  /-- A written representation during negotiation to buy or lease a specific vehicle about an add-on product or service (P09). -/
  writtenAddOnRepresentation : Bool := false
  /-- A written representation during negotiation to buy or lease a specific vehicle about a monthly payment for any vehicle (P12). -/
  writtenMonthlyPaymentRepresentation : Bool := false
  /-- The total amount assumes the consumer provides consideration such as a cash downpayment or trade-in valuation (P13). -/
  totalAssumesConsumerConsideration : Bool := false
  /-- The transaction is negotiated primarily in a language identified by Section 1632(b) (P11, P15). -/
  negotiatedInSection1632Language : Bool := false
  /-- The dealer made a written comparison between payment options during negotiation, including discussion of lower monthly payments (P16). -/
  writtenComparisonLowerPayments : Bool := false
  /-- The comparison used only an internet-based tool that lets consumers adjust financing parameters (P17). -/
  onlyInternetAdjustTool : Bool := false
  deriving DecidableEq, Repr

/-- Whether the section applies: dealer communication about a sale or financing, and not a used vehicle sold at auction (P02, P21). -/
def sectionInForce (c : Case) : Bool :=
  c.isDealerSaleOrFinancing && !c.usedVehicleSoldAtAuction

/-- Which disclosures the dealer must make for this communication, assuming the section is in force (operative 2026-10-01). All false if the section does not apply (used vehicle sold at auction, P21). Does NOT cover whether a disclosure was made clearly and conspicuously, or Section 11713.1, 11713.16 or 2982.2 requirements. -/
-- P03: total price "In any advertisement that references a specific vehicle for sale." P04: "any advertisement that represents any monetary amount or financing term for a specific vehicle."
-- P05: "In the first written communication ... that includes a reference regarding a specific vehicle for sale, or any monetary amount or financing term for any vehicle."
-- P09: add-on "not required" disclosure. P12: total at the monthly payment. P13: amount of consideration assumed.
-- P16: lower monthly payments warning; P17: "Use of an internet-based tool ... shall not constitute a violation" read as: no warning needed when only such a tool is used.
-- P11/P15: language disclosure applies to the written (b) and (c) disclosures, per the header.
-- If not a dealer communication about a sale or financing, nothing is required (my plain reading).
def requiredDisclosures (c : Case) : Required :=
  if sectionInForce c then
    { totalPrice := c.adReferencesSpecificVehicle || c.adRepresentsAmountForSpecificVehicle
        || (c.isFirstWrittenCommunication && c.firstCommReferencesVehicleOrAmount)
      addOnNotRequired := c.writtenAddOnRepresentation
      totalAtMonthlyPayment := c.writtenMonthlyPaymentRepresentation
      considerationAmount := c.writtenMonthlyPaymentRepresentation && c.totalAssumesConsumerConsideration
      lowerPaymentWarning := c.writtenComparisonLowerPayments && !c.onlyInternetAdjustTool
      alsoInNegotiationLanguage := c.negotiatedInSection1632Language
        && (c.writtenAddOnRepresentation || c.writtenMonthlyPaymentRepresentation) }
  else {}

/-- Minimum number of years the dealer must keep a copy of the communication: 2 if it is the first written communication referencing a vehicle or amount (P05, P08), otherwise 0; 0 if the section does not apply. -/
-- P08: "A dealer shall retain a copy of the communication identified by this paragraph for at least two years"
def retentionYears (c : Case) : Nat :=
  if sectionInForce c && c.isFirstWrittenCommunication && c.firstCommReferencesVehicleOrAmount then 2 else 0

#guard (requiredDisclosures {}).totalPrice == false
#guard (requiredDisclosures { adReferencesSpecificVehicle := true }).totalPrice == true
#guard (requiredDisclosures { adRepresentsAmountForSpecificVehicle := true }).totalPrice == true
#guard (requiredDisclosures { isFirstWrittenCommunication := true, firstCommReferencesVehicleOrAmount := true }).totalPrice == true
#guard (requiredDisclosures { isFirstWrittenCommunication := true }).totalPrice == false
#guard (requiredDisclosures { adReferencesSpecificVehicle := true, usedVehicleSoldAtAuction := true }).totalPrice == false
#guard (requiredDisclosures { writtenAddOnRepresentation := true }).addOnNotRequired == true
#guard (requiredDisclosures { writtenMonthlyPaymentRepresentation := true }).totalAtMonthlyPayment == true
#guard (requiredDisclosures { writtenMonthlyPaymentRepresentation := true }).considerationAmount == false
#guard (requiredDisclosures { writtenMonthlyPaymentRepresentation := true, totalAssumesConsumerConsideration := true }).considerationAmount == true
#guard (requiredDisclosures { writtenComparisonLowerPayments := true }).lowerPaymentWarning == true
#guard (requiredDisclosures { writtenComparisonLowerPayments := true, onlyInternetAdjustTool := true }).lowerPaymentWarning == false
#guard (requiredDisclosures { writtenAddOnRepresentation := true, negotiatedInSection1632Language := true }).alsoInNegotiationLanguage == true
#guard (requiredDisclosures { negotiatedInSection1632Language := true }).alsoInNegotiationLanguage == false
#guard retentionYears { isFirstWrittenCommunication := true, firstCommReferencesVehicleOrAmount := true } == 2
#guard retentionYears { isFirstWrittenCommunication := true } == 0
#guard retentionYears { isFirstWrittenCommunication := true, firstCommReferencesVehicleOrAmount := true, usedVehicleSoldAtAuction := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nothing triggers (P02): no ad, communication or representation, nothing required
#guard (requiredDisclosures {} == ({} : Required))

-- ad references specific vehicle (P02 P03): total price in any ad referencing a specific vehicle
#guard (requiredDisclosures { adReferencesSpecificVehicle := true } == ({ totalPrice := true } : Required))

-- ad states amount for specific vehicle (P02 P04): ad representing monetary amount for specific vehicle
#guard (requiredDisclosures { adRepresentsAmountForSpecificVehicle := true } == ({ totalPrice := true } : Required))

-- first written comm referencing vehicle (P05 P07): first written communication referencing vehicle or amount
#guard ((requiredDisclosures { isFirstWrittenCommunication := true, firstCommReferencesVehicleOrAmount := true }).totalPrice == true)

-- first written comm without reference (P05): first communication must include a reference to vehicle or amount
#guard ((requiredDisclosures { isFirstWrittenCommunication := true }).totalPrice == false)

-- later comm with reference (P05): only the first written communication triggers (3)
#guard ((requiredDisclosures { firstCommReferencesVehicleOrAmount := true }).totalPrice == false)

-- retention first comm (P05 P08): retain at least two years
#guard (retentionYears { isFirstWrittenCommunication := true, firstCommReferencesVehicleOrAmount := true } == 2)

-- retention not first comm (P08): retention applies only to the first written communication
#guard (retentionYears { firstCommReferencesVehicleOrAmount := true, adReferencesSpecificVehicle := true } == 0)

-- retention first comm no reference (P05 P08): communication identified by paragraph must reference vehicle or amount
#guard (retentionYears { isFirstWrittenCommunication := true } == 0)

-- retention auction (P08 P21): section does not apply to used vehicle sold at auction
#guard (retentionYears { isFirstWrittenCommunication := true, firstCommReferencesVehicleOrAmount := true, usedVehicleSoldAtAuction := true } == 0)

-- add-on representation (P09 P10): add-on not required disclosure
#guard (requiredDisclosures { writtenAddOnRepresentation := true } == ({ addOnNotRequired := true } : Required))

-- add-on in 1632 language (P09 P11): also in that language
#guard (requiredDisclosures { writtenAddOnRepresentation := true, negotiatedInSection1632Language := true } == ({ addOnNotRequired := true, alsoInNegotiationLanguage := true } : Required))

-- 1632 language alone (P11 P15): no (b) or (c) disclosure to translate
#guard (requiredDisclosures { negotiatedInSection1632Language := true } == ({} : Required))

-- monthly payment representation (P12): total at monthly payment; no consideration assumed
#guard ((requiredDisclosures { writtenMonthlyPaymentRepresentation := true }).totalAtMonthlyPayment == true && (requiredDisclosures { writtenMonthlyPaymentRepresentation := true }).considerationAmount == false)

-- monthly payment with downpayment (P12 P13): total assumes consideration, disclose its amount
#guard ((requiredDisclosures { writtenMonthlyPaymentRepresentation := true, totalAssumesConsumerConsideration := true }).considerationAmount == true && (requiredDisclosures { writtenMonthlyPaymentRepresentation := true, totalAssumesConsumerConsideration := true }).totalAtMonthlyPayment == true)

-- comparison lower payments (P16): lower monthly payments warning
#guard (requiredDisclosures { writtenComparisonLowerPayments := true } == ({ lowerPaymentWarning := true } : Required))

-- comparison via internet tool only (P16 P17): use of the internet tool is not a violation
#guard ((requiredDisclosures { writtenComparisonLowerPayments := true, onlyInternetAdjustTool := true }).lowerPaymentWarning == false)

-- comparison in 1632 language (P16 P11 P15): language requirement only for (b) and (c), not (d)
#guard (requiredDisclosures { writtenComparisonLowerPayments := true, negotiatedInSection1632Language := true } == ({ lowerPaymentWarning := true } : Required))

-- auction used vehicle everything (P21): section does not apply
#guard (requiredDisclosures { usedVehicleSoldAtAuction := true, adReferencesSpecificVehicle := true, writtenAddOnRepresentation := true, writtenMonthlyPaymentRepresentation := true, totalAssumesConsumerConsideration := true, writtenComparisonLowerPayments := true, negotiatedInSection1632Language := true } == ({} : Required))

-- not dealer sale or financing (P02): (a) applies in connection with sale or financing
#guard ((requiredDisclosures { isDealerSaleOrFinancing := false, adReferencesSpecificVehicle := true }).totalPrice == false)

-- all combined (P03 P09 P11 P12 P13 P16): each trigger independently applies
#guard (requiredDisclosures { adReferencesSpecificVehicle := true, writtenAddOnRepresentation := true, writtenMonthlyPaymentRepresentation := true, totalAssumesConsumerConsideration := true, writtenComparisonLowerPayments := true, negotiatedInSection1632Language := true } == ({ totalPrice := true, addOnNotRequired := true, totalAtMonthlyPayment := true, considerationAmount := true, lowerPaymentWarning := true, alsoInNegotiationLanguage := true } : Required))

end CaliforniaLaw.CIV.S1784_41
