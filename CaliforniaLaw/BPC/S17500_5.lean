/-!
# Business and Professions Code § 17500.5

Status: **passed**

## The law

Stats. 1970, Ch. 1121. In force from between 1970-01-01 and 1972-01-01 (exact day not in files).

**P01** (a) It is unlawful for any person, firm, corporation or association to falsely represent by advertisement the quantity of any article so advertised that will be sold to any one customer on his demand in a single transaction, and willfully or negligently to fail to include in such advertisement a statement that any restriction that is in fact put upon the quantity of any article so advertised that is sold or offered for sale to any one customer on his demand in a single transaction.

**P02** (b) Any person, firm, corporation, or association who, by means of such false or negligent advertisement or
publicity, induces any individual retail purchaser and consumer to enter any place of business designated therein seeking to buy any article so advertised or publicized, and then refuses to sell to such person the article at the price advertised in any quantity then available for sale on said premises, shall be liable to each person so induced and refused, for the losses and expenses thereby incurred, and the sum of fifty dollars ($50) in addition thereto.

**P03** (c) Nothing in this section shall affect any right a seller may have to refuse to extend credit to a customer, and this section shall not be applicable to a customer purchasing for resale.

**P04** (d) The provisions of subdivision (b) are applicable only to actions brought in the name of, and on behalf of, a single plaintiff and shall not be applicable in multiple plaintiff or class actions.
-/

/-!
## Choices made where the text is open

- Subdivision (a) is an unfinished sentence ("fail to include in such advertisement a statement that any restriction ... "). I rely on the header fact falseOrOmittedQuantityAd to stand for the unlawful ad. Please confirm the intended meaning.
- Subdivision (b) says "such false or negligent advertisement"; I treat it as the same thing as the fact in (a).
- Subdivision (c) says credit refusal rights are unaffected; I did not model it (no fact for it).
- "the article at the price advertised in any quantity then available": I treat the refusal as one yes/no fact.
-/

/-!
## Points a checker marked as unclear or missing

- P01 joins false representation and failure to state the restriction with 'and'. The code's single flag treats them as one 'false or omitted' condition. The grammar of P01 is garbled, and P02 says 'false or negligent advertisement', so the code's reading is fair.
- P03 preserves the seller's right to refuse credit. The facts cannot show that a refusal was only a refusal to extend credit, which should not create liability.
-/

namespace CaliforniaLaw.BPC.S17500_5

/-- One retail customer's claim against an advertiser. -/
structure Case where
  /-- The advertisement falsely represented the quantity of an article that would be sold to a customer in a single transaction, or negligently/willfully failed to state a restriction actually placed on that quantity (P01-P02). -/
  falseOrOmittedQuantityAd : Bool := false
  /-- The advertisement induced the individual retail purchaser to enter the place of business seeking to buy the article (P02). -/
  inducedToEnter : Bool := false
  /-- The seller refused to sell the article at the advertised price in a quantity then available on the premises (P02). -/
  refusedToSell : Bool := false
  /-- The customer was purchasing for resale (P03). -/
  purchasingForResale : Bool := false
  /-- The action is brought in the name of and for a single plaintiff (not a multiple-plaintiff or class action) (P04). -/
  singlePlaintiffAction : Bool := false
  /-- The losses and expenses the customer incurred because of the inducement and refusal, in cents (P02). -/
  lossesAndExpensesCents : Nat := 0
  deriving DecidableEq, Repr

/-- Amount in cents the seller owes this customer under subdivision (b): losses and expenses plus 5000 cents ($50). 0 if not liable. Does NOT cover other remedies or penalties. -/
-- (b) "Any person ... who, by means of such false or negligent advertisement or
-- publicity, induces any individual retail purchaser and consumer to enter any place of
-- business ... and then refuses to sell to such person the article at the price
-- advertised in any quantity then available for sale on said premises, shall be liable to
-- each person so induced and refused, for the losses and expenses thereby incurred, and
-- the sum of fifty dollars ($50) in addition thereto."
-- (c) "this section shall not be applicable to a customer purchasing for resale."
-- (d) "The provisions of subdivision (b) are applicable only to actions brought in the
-- name of, and on behalf of, a single plaintiff and shall not be applicable in multiple
-- plaintiff or class actions."
def liabilityCents (c : Case) : Nat :=
  if c.falseOrOmittedQuantityAd && c.inducedToEnter && c.refusedToSell
      && !c.purchasingForResale && c.singlePlaintiffAction
  then c.lossesAndExpensesCents + 5000
  else 0

def liableCase : Case :=
  { falseOrOmittedQuantityAd := true, inducedToEnter := true, refusedToSell := true,
    singlePlaintiffAction := true, lossesAndExpensesCents := 1234 }

#guard liabilityCents liableCase == 6234
#guard liabilityCents { liableCase with lossesAndExpensesCents := 0 } == 5000
#guard liabilityCents { liableCase with falseOrOmittedQuantityAd := false } == 0
#guard liabilityCents { liableCase with inducedToEnter := false } == 0
#guard liabilityCents { liableCase with refusedToSell := false } == 0
#guard liabilityCents { liableCase with purchasingForResale := true } == 0
#guard liabilityCents { liableCase with singlePlaintiffAction := false } == 0
#guard liabilityCents {} == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all met, no losses (P02): $50 in addition to losses
#guard (liabilityCents {falseOrOmittedQuantityAd := true, inducedToEnter := true, refusedToSell := true, singlePlaintiffAction := true, lossesAndExpensesCents := 0} == 5000)

-- losses 12345 (P02): 12345 + 5000
#guard (liabilityCents {falseOrOmittedQuantityAd := true, inducedToEnter := true, refusedToSell := true, singlePlaintiffAction := true, lossesAndExpensesCents := 12345} == 17345)

-- losses 1 cent (P02): 1 + 5000
#guard (liabilityCents {falseOrOmittedQuantityAd := true, inducedToEnter := true, refusedToSell := true, singlePlaintiffAction := true, lossesAndExpensesCents := 1} == 5001)

-- losses 99 (P02): 99 + 5000
#guard (liabilityCents {falseOrOmittedQuantityAd := true, inducedToEnter := true, refusedToSell := true, singlePlaintiffAction := true, lossesAndExpensesCents := 99} == 5099)

-- losses $1000 (P02): 100000 + 5000
#guard (liabilityCents {falseOrOmittedQuantityAd := true, inducedToEnter := true, refusedToSell := true, singlePlaintiffAction := true, lossesAndExpensesCents := 100000} == 105000)

-- no false ad (P02): requires such false or negligent advertisement
#guard (liabilityCents {falseOrOmittedQuantityAd := false, inducedToEnter := true, refusedToSell := true, singlePlaintiffAction := true, lossesAndExpensesCents := 1000} == 0)

-- not induced (P02): must be induced to enter
#guard (liabilityCents {falseOrOmittedQuantityAd := true, inducedToEnter := false, refusedToSell := true, singlePlaintiffAction := true, lossesAndExpensesCents := 1000} == 0)

-- not refused (P02): must be refused
#guard (liabilityCents {falseOrOmittedQuantityAd := true, inducedToEnter := true, refusedToSell := false, singlePlaintiffAction := true, lossesAndExpensesCents := 1000} == 0)

-- resale purchaser (P03): not applicable to purchases for resale
#guard (liabilityCents {falseOrOmittedQuantityAd := true, inducedToEnter := true, refusedToSell := true, purchasingForResale := true, singlePlaintiffAction := true, lossesAndExpensesCents := 1000} == 0)

-- class action (P04): only single-plaintiff actions
#guard (liabilityCents {falseOrOmittedQuantityAd := true, inducedToEnter := true, refusedToSell := true, singlePlaintiffAction := false, lossesAndExpensesCents := 1000} == 0)

-- resale and class (P03 P04): both bars
#guard (liabilityCents {falseOrOmittedQuantityAd := true, inducedToEnter := true, refusedToSell := true, purchasingForResale := true, singlePlaintiffAction := false, lossesAndExpensesCents := 1000} == 0)

-- nothing (P02): no elements met
#guard (liabilityCents {} == 0)

end CaliforniaLaw.BPC.S17500_5
