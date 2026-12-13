/-!
# Civil Code § 1748.50

Status: **passed**

## The law

Stats. 2024, Ch. 89, Sec. 1 (AB 1900, 2023-24 session). In force from 2025-01-01.

**P01** Any provision in a contract or agreement that prohibits a consumer from publishing or making statements about the business as a condition of receiving a partial or complete refund or any other consideration or thing of value is contrary to public policy and shall be void
and unenforceable.
-/

/-!
## Points a checker marked as unclear or missing

- withConsumer requires the contract to be 'with a consumer'; the text says the provision 'prohibits a consumer', which in practice implies the consumer is bound, so this is a fair reading.
-/

namespace CaliforniaLaw.CIV.S1748_50

/-- Facts about a contract provision under CIV 1748.50. -/
structure Case where
  /-- The provision is in a contract or agreement with a consumer (P01). -/
  withConsumer : Bool := false
  /-- The provision prohibits the consumer from publishing or making statements about the business (P01). -/
  prohibitsStatementsAboutBusiness : Bool := false
  /-- The prohibition is a condition of receiving a partial or complete refund or any other consideration or thing of value (P01). -/
  conditionOfRefundOrConsideration : Bool := false
  deriving DecidableEq, Repr

/-- True if the provision is void and unenforceable as contrary to public policy (P01). Does not cover other remedies. -/
/- P01: "Any provision in a contract or agreement that prohibits a consumer from publishing or making
   statements about the business as a condition of receiving a partial or complete refund or any other
   consideration or thing of value is contrary to public policy and shall be void and unenforceable."
   All three facts must hold. -/
def isVoid (c : Case) : Bool :=
  c.withConsumer && c.prohibitsStatementsAboutBusiness && c.conditionOfRefundOrConsideration

#guard isVoid { withConsumer := true, prohibitsStatementsAboutBusiness := true, conditionOfRefundOrConsideration := true } == true
#guard isVoid { withConsumer := false, prohibitsStatementsAboutBusiness := true, conditionOfRefundOrConsideration := true } == false
#guard isVoid { withConsumer := true, prohibitsStatementsAboutBusiness := false, conditionOfRefundOrConsideration := true } == false
#guard isVoid { withConsumer := true, prohibitsStatementsAboutBusiness := true, conditionOfRefundOrConsideration := false } == false
#guard isVoid {} == false
#guard isVoid { withConsumer := true } == false
#guard isVoid { prohibitsStatementsAboutBusiness := true } == false
#guard isVoid { conditionOfRefundOrConsideration := true } == false
#guard isVoid { withConsumer := true, prohibitsStatementsAboutBusiness := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all three elements (P01): consumer contract provision barring statements as condition of refund is void
#guard (isVoid {withConsumer := true, prohibitsStatementsAboutBusiness := true, conditionOfRefundOrConsideration := true} == true)

-- all three elements via decide (P01): same as above
#guard (decide (isVoid {withConsumer := true, prohibitsStatementsAboutBusiness := true, conditionOfRefundOrConsideration := true} = true))

-- not with consumer (P01): section covers prohibitions on a consumer
#guard (isVoid {withConsumer := false, prohibitsStatementsAboutBusiness := true, conditionOfRefundOrConsideration := true} == false)

-- no prohibition on statements (P01): provision must prohibit statements about the business
#guard (isVoid {withConsumer := true, prohibitsStatementsAboutBusiness := false, conditionOfRefundOrConsideration := true} == false)

-- not a condition of refund (P01): prohibition must be a condition of receiving refund or consideration
#guard (isVoid {withConsumer := true, prohibitsStatementsAboutBusiness := true, conditionOfRefundOrConsideration := false} == false)

-- only consumer (P01): other elements missing
#guard (isVoid {withConsumer := true} == false)

-- only prohibition (P01): other elements missing
#guard (isVoid {prohibitsStatementsAboutBusiness := true} == false)

-- only condition (P01): other elements missing
#guard (isVoid {conditionOfRefundOrConsideration := true} == false)

-- nothing (P01): no elements
#guard (isVoid {} == false)

-- not void without consumer via decide (P01): consumer element missing
#guard (decide (isVoid {withConsumer := false, prohibitsStatementsAboutBusiness := true, conditionOfRefundOrConsideration := true} = false))

-- prohibition missing via negation (P01): only consumer element present
#guard (!(isVoid {withConsumer := true, prohibitsStatementsAboutBusiness := false, conditionOfRefundOrConsideration := false}))

-- all elements via and (P01): all three void; drop the condition element and it is not
#guard (isVoid {withConsumer := true, prohibitsStatementsAboutBusiness := true, conditionOfRefundOrConsideration := true} && !(isVoid {withConsumer := true, prohibitsStatementsAboutBusiness := true}))

end CaliforniaLaw.CIV.S1748_50
