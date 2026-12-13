/-!
# Commercial Code § 2206

Status: **passed**

## The law

Stats. 1963, Ch. 819. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** (1) Unless otherwise unambiguously indicated by the language or circumstances

**P02** (a) An offer to make a contract shall be construed as inviting acceptance in any manner and by any medium reasonable in the circumstances;

**P03** (b) An order or other offer to buy goods for prompt or current shipment shall be construed as inviting acceptance either by a prompt promise to ship or by the prompt or current shipment of conforming or nonconforming goods, but such a shipment of nonconforming goods does not constitute an acceptance if the seller seasonably notifies the buyer that the shipment is offered only as an accommodation to the buyer.

**P04** (2) Where the beginning of a requested performance is a reasonable mode of acceptance an offeror who is not notified of acceptance within a reasonable time may treat the offer as having lapsed before acceptance.
-/

/-!
## Choices made where the text is open

- For prompt-shipment buy offers, P02 (any reasonable manner) might still apply alongside P03, so "other" responses could be acceptance if reasonable. I used P03 alone for those offers, following the header.
- Does "(1) Unless otherwise unambiguously indicated" also govern subsection (2) (P04)? I did not apply it to mayTreatAsLapsed.
- What is "reasonable", "seasonably" and "reasonable time"? Left to the court; taken as given facts.
- P03 "conforming or nonconforming goods" and the later "but" clause: I read the accommodation notice as removing only the nonconforming shipment case.
- Prompt-shipment buy offer answered by some "other" response in a reasonable manner and medium: (a) invites acceptance by any reasonable manner for any offer, while (b) lists promise or shipment; whether (b) is exclusive for such offers is not settled.
- Prompt-shipment buy offer answered by a promise or shipment where mannerAndMediumReasonable is false: whether (a)'s reasonableness requirement also limits (b) is not settled.
- Whether the "unless otherwise unambiguously indicated" proviso of subsection (1) also affects subsection (2) (lapse): structurally it heads (1) only, but left out.
-/

/-!
## Points a checker marked as unclear or missing

- When the language or circumstances unambiguously indicate otherwise (P01), the code returns false, although the section then just gives no answer. The doc comment says so; false here means 'not supplied by this section', not 'not an acceptance'.
- mayTreatAsLapsed ignores P01's 'unless otherwise unambiguously indicated'. That fits the text, since P01 heads subdivision (1) and P04 is subdivision (2).
- audit 1 case 0: Reading 1: (a) covers every offer, so any reasonable manner and medium is an invited acceptance, and (b) only confirms that a promise or a shipment also qualifies. That makes the claim true. Reading 2: (b) is the specific rule for prompt-shipment buy offers, and its "either ... or" limits acceptance to a promise to ship or a shipment. That makes the claim false. The words support both readings.
- 'Seasonably' notifying and 'prompt' are folded into Booleans the caller supplies; the timing questions cannot be expressed.
-/

namespace CaliforniaLaw.COM.S2206

/-- The offeree's response (P02, P03). -/
inductive Response where
  /-- A prompt promise to ship. -/
  | promptPromiseToShip
  /-- Prompt or current shipment of conforming goods. -/
  | shipConforming
  /-- Prompt or current shipment of nonconforming goods. -/
  | shipNonconforming
  /-- Any other response. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about one offer and one response. -/
structure Case where
  /-- The language or circumstances unambiguously indicate a different mode of acceptance than this section supplies (P01). -/
  otherwiseUnambiguouslyIndicated : Bool := false
  /-- The manner and medium of the response are reasonable in the circumstances (P02). -/
  mannerAndMediumReasonable : Bool := true
  /-- The offer is an order or offer to buy goods for prompt or current shipment (P03). -/
  promptShipmentBuyOffer : Bool := false
  /-- What the offeree did (P03). -/
  response : Response := Response.other
  /-- The seller seasonably notified the buyer that the shipment is offered only as an accommodation (P03). -/
  accommodationNotice : Bool := false
  /-- The offer requests performance and beginning that performance is a reasonable mode of acceptance (P04). -/
  beginningPerformanceReasonableMode : Bool := false
  /-- The offeror was notified of acceptance within a reasonable time (P04). -/
  notifiedWithinReasonableTime : Bool := false
  deriving DecidableEq, Repr

/-- Whether the response is an invited acceptance under this section: for prompt-shipment buy offers, a prompt promise or a shipment (nonconforming shipment only if no accommodation notice); for other offers, any reasonable manner and medium. Always false where language or circumstances unambiguously indicate otherwise (this section then gives no answer). -/
-- P01: "Unless otherwise unambiguously indicated by the language or circumstances"
-- P02: "An offer to make a contract shall be construed as inviting acceptance in any manner and by any medium reasonable in the circumstances;"
-- P03: "An order or other offer to buy goods for prompt or current shipment shall be construed as inviting acceptance either by a prompt promise to ship or by the prompt or current shipment of conforming or nonconforming goods, but such a shipment of nonconforming goods does not constitute an acceptance if the seller seasonably notifies the buyer that the shipment is offered only as an accommodation to the buyer."
-- Plainest reading (as the header describes): prompt-shipment buy offers use the P03 list; all other offers use P02.
def responseIsAcceptance (c : Case) : Bool :=
  if c.otherwiseUnambiguouslyIndicated then false
  else if c.promptShipmentBuyOffer then
    match c.response with
    | Response.promptPromiseToShip => true
    | Response.shipConforming => true
    | Response.shipNonconforming => !c.accommodationNotice
    | Response.other => false
  else c.mannerAndMediumReasonable

/-- Whether the offeror may treat the offer as lapsed before acceptance under P04: true when beginning performance is a reasonable mode of acceptance and the offeror was not notified within a reasonable time. -/
-- P04: "Where the beginning of a requested performance is a reasonable mode of acceptance an offeror who is not notified of acceptance within a reasonable time may treat the offer as having lapsed before acceptance."
-- The "unless otherwise indicated" of P01 is not applied here (header gives this rule on its own).
def mayTreatAsLapsed (c : Case) : Bool :=
  c.beginningPerformanceReasonableMode && !c.notifiedWithinReasonableTime

#guard responseIsAcceptance {} == true
#guard responseIsAcceptance { mannerAndMediumReasonable := false } == false
#guard responseIsAcceptance { otherwiseUnambiguouslyIndicated := true } == false
#guard responseIsAcceptance { promptShipmentBuyOffer := true, response := Response.promptPromiseToShip } == true
#guard responseIsAcceptance { promptShipmentBuyOffer := true, response := Response.shipConforming } == true
#guard responseIsAcceptance { promptShipmentBuyOffer := true, response := Response.shipNonconforming } == true
#guard responseIsAcceptance { promptShipmentBuyOffer := true, response := Response.shipNonconforming, accommodationNotice := true } == false
#guard responseIsAcceptance { promptShipmentBuyOffer := true, response := Response.other } == false
#guard mayTreatAsLapsed {} == false
#guard mayTreatAsLapsed { beginningPerformanceReasonableMode := true } == true
#guard mayTreatAsLapsed { beginningPerformanceReasonableMode := true, notifiedWithinReasonableTime := true } == false
#guard mayTreatAsLapsed { notifiedWithinReasonableTime := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- General offer, reasonable manner (P01 P02): any reasonable manner and medium invited
#guard (responseIsAcceptance {} == true)

-- General offer, unreasonable manner (P02): not reasonable in the circumstances
#guard (responseIsAcceptance {mannerAndMediumReasonable := false} == false)

-- Unambiguously indicated otherwise, general offer (P01 P02): subsection (1) rules displaced
#guard (responseIsAcceptance {otherwiseUnambiguouslyIndicated := true} == false)

-- Buy offer, prompt promise to ship (P03): prompt promise to ship invited
#guard (responseIsAcceptance {promptShipmentBuyOffer := true, response := Response.promptPromiseToShip} == true)

-- Buy offer, conforming shipment (P03): shipment of conforming goods
#guard (responseIsAcceptance {promptShipmentBuyOffer := true, response := Response.shipConforming} == true)

-- Buy offer, nonconforming shipment, no notice (P03): nonconforming shipment is acceptance absent accommodation notice
#guard (responseIsAcceptance {promptShipmentBuyOffer := true, response := Response.shipNonconforming} == true)

-- Buy offer, nonconforming shipment, accommodation notice (P03): seasonable accommodation notice: not an acceptance
#guard (responseIsAcceptance {promptShipmentBuyOffer := true, response := Response.shipNonconforming, accommodationNotice := true} == false)

-- Buy offer, conforming shipment, accommodation notice (P03): accommodation exception applies only to nonconforming goods
#guard (responseIsAcceptance {promptShipmentBuyOffer := true, response := Response.shipConforming, accommodationNotice := true} == true)

-- Buy offer, promise, unambiguously otherwise (P01 P03): subsection (1) displaced
#guard (responseIsAcceptance {otherwiseUnambiguouslyIndicated := true, promptShipmentBuyOffer := true, response := Response.promptPromiseToShip} == false)

-- Buy offer, nonconforming no notice, unambiguously otherwise (P01 P03): subsection (1) displaced
#guard (responseIsAcceptance {otherwiseUnambiguouslyIndicated := true, promptShipmentBuyOffer := true, response := Response.shipNonconforming} == false)

-- Lapse: beginning performance reasonable, not notified (P04): offeror not notified within reasonable time
#guard (mayTreatAsLapsed {beginningPerformanceReasonableMode := true, notifiedWithinReasonableTime := false} == true)

-- Lapse: notified in time (P04): offeror was notified
#guard (mayTreatAsLapsed {beginningPerformanceReasonableMode := true, notifiedWithinReasonableTime := true} == false)

-- Lapse: beginning performance not a reasonable mode (P04): subsection (2) condition not met
#guard (mayTreatAsLapsed {beginningPerformanceReasonableMode := false, notifiedWithinReasonableTime := false} == false)

-- Lapse: not reasonable mode, notified (P04): condition not met
#guard (mayTreatAsLapsed {beginningPerformanceReasonableMode := false, notifiedWithinReasonableTime := true} == false)

-- Lapse: default case (P04): beginning performance not a reasonable mode
#guard (mayTreatAsLapsed {} == false)

end CaliforniaLaw.COM.S2206
