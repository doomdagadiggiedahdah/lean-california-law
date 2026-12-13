/-!
# Business and Professions Code § 17550.13

Status: **passed**

## The law

Stats. 2006, Ch. 628, Sec. 2 (SB 263, 2005-06 session). In force from 2007-01-01.

**P01** (a) (1) A seller of travel shall not receive any money or other valuable consideration in payment for air or sea transportation or other travel services offered by the seller of travel unless at the time of or prior to the receipt of payment, the seller of travel first furnishes to the person making that payment written materials conspicuously setting forth the following information:

**P02** (A) The name and business address and telephone number of the seller
of travel.

**P03** (B) The total amount to be paid by or on behalf of the passenger, amount paid to date, the date of any future payment, the purpose of the payment made, and an itemized statement of the balance due, if any.

**P04** (C) The name of the provider of the air or sea transportation, and the date, time, and place of each departure, or the circumstances under which the date, time, and place of departure will be determined.

**P05** (D) All terms and conditions relating to the air or sea transportation or travel services being purchased by the passenger, including cancellation conditions.

**P06** An air carrier’s or an ocean carrier’s standard contract of carriage is not required to be disclosed prior to the seller of travel receiving any money or other valuable consideration.

**P07** (E) A clear and conspicuous statement that upon cancellation of the transportation or travel services, where the passenger is not at fault and has not canceled in violation of any terms and conditions previously clearly and conspicuously disclosed to and agreed to by the passenger, all sums paid to the seller of travel for services not provided will be promptly paid to the passenger, unless the passenger otherwise advises the seller of travel in writing, after cancellation.

**P08** (F) If the seller of travel is required by this article to have a trust account or bond, a clear and conspicuous disclosure stating: “California law requires certain sellers of travel to have a trust account or bond.

**P09** This business has [a trust account] or [a bond issued by (company) in the amount of ($X)].”

**P10** (G) If the seller of travel is a participant in the Travel Consumer Restitution Fund and the
passenger, or the person making payment for the passenger, was located in California at the time of the sale of air or sea transportation or travel services, a clear and conspicuous notice of the right of the passenger, or the right of the person making payment for the passenger, to make a claim on that fund.

**P11** The notice shall include a description of the losses covered, the method for making a claim, the time limit within which the claim shall be made, and the amount which may be claimed.

**P12** (H) If the seller of travel is a participant in a Consumer Protection Deposit Plan that meets the criteria set forth in subdivision (b) of Section 17550.16, a clear and conspicuous notice of the passenger’s right to make a claim on the plan.

**P13** That notice shall include a description of the losses covered, the method for making a claim, the time limit within which the claim shall be made, and the amount that may be claimed.

**P14** (I) If the seller of travel is a participant in a Consumer Protection Escrow Plan that meets the criteria set forth in subdivision (c) of Section 17550.16, a clear and conspicuous notice of the passenger’s right to make a claim on the plan.

**P15** That notice shall include a description of the losses covered, the method for making a claim, the time limit within which the claim shall be made, and the amount that may be claimed.

**P16** (J) If the seller of travel is not a participant, a clear and conspicuous disclosure that the seller of travel is not a participant in the Travel Consumer Restitution Fund.

**P17** That disclosure shall be made both orally and in writing.

**P18** (K) If the seller of travel is a participant in the Travel Consumer Restitution Fund and the passenger or any person who made a payment on behalf of the passenger for travel
services is located in California, a clear and conspicuous disclosure made both orally and in writing that the transaction is covered by the Travel Consumer Restitution Fund.

**P19** (2) There is no violation of this subdivision if both of the following occur:

**P20** (A) Compliance was rendered impossible as a direct result of an unforeseen condition beyond the control of the seller of travel.

**P21** (B) The seller of travel obtains from each passenger, written acknowledgment that the passenger has not received disclosure of the terms and conditions required by this section.

**P22** (b) If a seller of travel offers, sells, provides, or distributes a travel certificate as defined in Section 17550.10 and any passenger payment is nonrefundable, in whole or in part, the seller of travel
shall obtain the written acknowledgment of that limitation from the end user prior to, or at the time of, receipt of any money or other valuable consideration.

**P23** (c) Notwithstanding any other provision of this section, if money or other valuable consideration is received from a customer to whom the seller of travel has sold air or sea transportation within the preceding 12 months and the disclosures required by this section are substantially the same as the disclosures given in connection with the prior travel, the disclosures required by this section shall be made within five days of receipt of that money or other valuable consideration.

**P24** (d) Notwithstanding any other provision of this section, if money or other valuable consideration is received in payment for air transportation and the seller of travel is an officially appointed agent in good standing of the Airlines Reporting
Corporation and forwards the amount paid, without offsetting or reducing the amount forwarded by any amounts due or claimed in connection with any other transaction, to the airline providing the transportation or to the Airlines Reporting Corporation, the disclosures required by this section with respect to that air transportation may be made orally.
-/

/-!
## Choices made where the text is open

- The "within the preceding 12 months" test is read as a header fact; the header has no payment or sale dates to compute it.
- Header lacks facts for the impossibility exception (P19-P21), the travel certificate acknowledgment (P22), a trust account or bond (P08), the Consumer Protection Deposit Plan and Escrow Plan (P12-P15), and unforeseen conditions, so these are not modelled.
- `participatesInRestitutionFund` is not used by either function: P16-P18 concern oral-and-written disclosure content, which the header functions do not cover.
- If both (c) and (d) apply, I treated them as independent: the deadline function uses only (c) and the oral function only (d). The text says "notwithstanding any other provision" in each, so which one controls is unclear.
- (d) allows oral disclosure of disclosures "with respect to that air transportation"; whether this also lifts the deadline is not modelled.
-/

/-!
## Points a checker marked as unclear or missing

- How P24 interacts with P17/P18 ('both orally and in writing'). P24 says 'notwithstanding any other provision' that the disclosures may be oral, and the docstring says mayDiscloseOrally doesn't cover P17/P18. Because the function returns one Bool for the whole payment, this doesn't change any output.
- The impossibility excuse in P19-P21 (unforeseen condition beyond control AND written acknowledgment from each passenger) has no facts, so no answer about whether there is a violation can reflect it.
- Which items (A)-(K) are required (P02-P18) is not modeled. That includes the conditional items F, G, H, I and K, and the oral-and-written requirement in P17/P18. participatesInRestitutionFund is declared but no function uses it.
- P22 (the travel certificate rule: nonrefundable payment needs the end user's written acknowledgment at or before receipt) is not modeled.
-/

namespace CaliforniaLaw.BPC.S17550_13

/-- Facts about a seller of travel receiving payment (BPC 17550.13). -/
structure Case where
  /-- P23: the seller sold air or sea transportation to this customer within the preceding 12 months. -/
  soldAirOrSeaToCustomerWithin12Months : Bool := false
  /-- P23: the disclosures now required are substantially the same as those given for the prior travel. -/
  disclosuresSubstantiallySame : Bool := false
  /-- P24: the payment is for air transportation. -/
  paymentForAirTransportation : Bool := false
  /-- P24: the seller is an officially appointed agent in good standing of the Airlines Reporting Corporation. -/
  isArcAgentInGoodStanding : Bool := false
  /-- P24: the seller forwards the amount paid, without offset, to the airline or the Airlines Reporting Corporation. -/
  forwardsFullAmount : Bool := false
  /-- P16-P18: the seller participates in the Travel Consumer Restitution Fund (affects the oral-and-written disclosures). -/
  participatesInRestitutionFund : Bool := false
  deriving DecidableEq, Repr

/-- Latest day, counted in days after receipt of payment, by which the written disclosures must be furnished (P01, P23): 0 means at or before receipt; 5 applies to a repeat customer within 12 months with substantially the same disclosures. Does NOT cover the impossibility exception (P19-P21). -/
-- (a)(1) "unless at the time of or prior to the receipt of payment, the seller of travel first
-- furnishes ... written materials" (day 0).
-- (c) "Notwithstanding any other provision of this section, if money or other valuable
-- consideration is received from a customer to whom the seller of travel has sold air or sea
-- transportation within the preceding 12 months and the disclosures required by this section are
-- substantially the same as the disclosures given in connection with the prior travel, the
-- disclosures ... shall be made within five days of receipt".
-- Both conditions joined by "and" must hold for the five-day rule.
def disclosureDeadlineDays (c : Case) : Nat :=
  if c.soldAirOrSeaToCustomerWithin12Months && c.disclosuresSubstantiallySame then 5 else 0

/-- True if the disclosures for this payment may be made orally under P24 (ARC agent in good standing forwarding the full amount for air transportation). Does NOT cover disclosures that must be both oral and written (P17, P18). -/
-- (d) "if money or other valuable consideration is received in payment for air transportation and
-- the seller of travel is an officially appointed agent in good standing of the Airlines Reporting
-- Corporation and forwards the amount paid, without offsetting or reducing the amount forwarded
-- ..., to the airline ... or to the Airlines Reporting Corporation, the disclosures required by
-- this section with respect to that air transportation may be made orally."
def mayDiscloseOrally (c : Case) : Bool :=
  c.paymentForAirTransportation && c.isArcAgentInGoodStanding && c.forwardsFullAmount

#guard disclosureDeadlineDays {} == 0
#guard disclosureDeadlineDays { soldAirOrSeaToCustomerWithin12Months := true, disclosuresSubstantiallySame := true } == 5
#guard disclosureDeadlineDays { soldAirOrSeaToCustomerWithin12Months := true } == 0
#guard disclosureDeadlineDays { disclosuresSubstantiallySame := true } == 0
#guard mayDiscloseOrally { paymentForAirTransportation := true, isArcAgentInGoodStanding := true, forwardsFullAmount := true } == true
#guard mayDiscloseOrally { paymentForAirTransportation := false, isArcAgentInGoodStanding := true, forwardsFullAmount := true } == false
#guard mayDiscloseOrally { paymentForAirTransportation := true, isArcAgentInGoodStanding := false, forwardsFullAmount := true } == false
#guard mayDiscloseOrally { paymentForAirTransportation := true, isArcAgentInGoodStanding := true, forwardsFullAmount := false } == false
#guard mayDiscloseOrally {} == false
#guard disclosureDeadlineDays { paymentForAirTransportation := true, isArcAgentInGoodStanding := true, forwardsFullAmount := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- new customer: at or before receipt (P01): disclosures at the time of or prior to receipt
#guard (disclosureDeadlineDays {} == 0)

-- repeat customer, same disclosures (P23): within five days of receipt
#guard (disclosureDeadlineDays { soldAirOrSeaToCustomerWithin12Months := true, disclosuresSubstantiallySame := true } == 5)

-- repeat customer, different disclosures (P01 P23): P23 needs substantially the same disclosures
#guard (disclosureDeadlineDays { soldAirOrSeaToCustomerWithin12Months := true, disclosuresSubstantiallySame := false } == 0)

-- same disclosures but no sale within 12 months (P01 P23): P23 needs a sale within the preceding 12 months
#guard (disclosureDeadlineDays { soldAirOrSeaToCustomerWithin12Months := false, disclosuresSubstantiallySame := true } == 0)

-- repeat customer, fund participant (P23): P23 applies notwithstanding other provisions
#guard (disclosureDeadlineDays { soldAirOrSeaToCustomerWithin12Months := true, disclosuresSubstantiallySame := true, participatesInRestitutionFund := true } == 5)

-- repeat customer and ARC agent (P23 P24): P24 concerns form, not timing
#guard (disclosureDeadlineDays { soldAirOrSeaToCustomerWithin12Months := true, disclosuresSubstantiallySame := true, paymentForAirTransportation := true, isArcAgentInGoodStanding := true, forwardsFullAmount := true } == 5)

-- ARC agent only, new customer timing (P01 P24): P24 does not move the deadline
#guard (disclosureDeadlineDays { paymentForAirTransportation := true, isArcAgentInGoodStanding := true, forwardsFullAmount := true } == 0)

-- ARC agent forwarding full air payment (P24): all P24 conditions met
#guard (mayDiscloseOrally { paymentForAirTransportation := true, isArcAgentInGoodStanding := true, forwardsFullAmount := true } == true)

-- not air transportation (P24): P24 covers only air transportation
#guard (mayDiscloseOrally { paymentForAirTransportation := false, isArcAgentInGoodStanding := true, forwardsFullAmount := true } == false)

-- not ARC agent in good standing (P24): must be an appointed agent in good standing
#guard (mayDiscloseOrally { paymentForAirTransportation := true, isArcAgentInGoodStanding := false, forwardsFullAmount := true } == false)

-- does not forward full amount (P24): must forward without offset
#guard (mayDiscloseOrally { paymentForAirTransportation := true, isArcAgentInGoodStanding := true, forwardsFullAmount := false } == false)

-- defaults: no oral (P01 P24): written materials required
#guard (mayDiscloseOrally {} == false)

-- repeat customer does not allow oral (P23 P24): P23 changes timing, not form
#guard (mayDiscloseOrally { soldAirOrSeaToCustomerWithin12Months := true, disclosuresSubstantiallySame := true } == false)

-- ARC agent who is fund participant (P24): P24 conditions met; P17/P18 not covered by function
#guard (mayDiscloseOrally { paymentForAirTransportation := true, isArcAgentInGoodStanding := true, forwardsFullAmount := true, participatesInRestitutionFund := true } == true)

-- only air payment (P24): other P24 conditions missing
#guard (mayDiscloseOrally { paymentForAirTransportation := true } == false)

end CaliforniaLaw.BPC.S17550_13
