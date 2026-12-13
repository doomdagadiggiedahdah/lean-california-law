/-!
# Civil Code § 1785.21

Status: **passed**

## The law

Stats. 1976, Ch. 666. In force from between 1976-01-01 and 1978-01-01 (exact day not in files).

**P01** (a) A user in its discretion may notify the consumer that upon request the user may contact the consumer reporting agency and request that the consumer reporting agency investigate the current status of an item or items of information contained in the consumer report if the consumer disputes the completeness or accuracy of an item or items of information as provided to the user.

**P02** (b) The consumer credit reporting agency may require identification from the user to insure the validity of the request and, in that regard, may require that the request be put in writing with proper
identification.

**P03** (c) In the event that any such request is made and identification given in the form or manner demanded by the consumer credit reporting agency, such agency shall review the file of the consumer and report the current status of the disputed information to the user and the consumer by the most expeditious means possible.

**P04** (d) No user who furnishes information pursuant to this section shall be liable to any person for furnishing such information.
-/

/-!
## Choices made where the text is open

- Does the agency duty in (c) require that the consumer actually disputes the item? "Any such request" refers back to the request described in (a), which is tied to a dispute. I require consumerDisputes as well as the request and the identification.
- The agency "may require" identification; I treat the duty as arising only when identification was given in the form and manner the agency demanded. If the agency demanded none, whether the duty still arises is not stated; the header has no fact for that.
- "Most expeditious means possible" is not modelled (no time limit given).
- If the agency demanded no identification at all, whether the P03 condition "identification given in the form or manner demanded" is met vacuously (the field cannot express "nothing demanded").
-/

/-!
## Points a checker marked as unclear or missing

- 'such request' is read as a request about an item the consumer disputes. That is a fair reading of P01.
- P02/P03 identification is required only if the agency demands it. If the agency demanded none, the condition should be met, but the facts cannot say 'no demand' separately from 'identification given'. Callers must set identificationGivenAsDemanded := true in that case.
- P01 (the user's discretionary notice) and P04 (user not liable) are not modelled.
-/

namespace CaliforniaLaw.CIV.S1785_21

/-- Facts about a user's request to a consumer credit reporting agency to recheck disputed information. -/
structure Case where
  /-- The consumer disputes the completeness or accuracy of an item of information as provided to the user (P01). -/
  consumerDisputes : Bool := false
  /-- The user made a request to the agency to investigate the current status of the item (P01, P03). -/
  userMadeRequest : Bool := false
  /-- The user gave identification in the form and manner the agency demanded (P02, P03). -/
  identificationGivenAsDemanded : Bool := false
  deriving DecidableEq, Repr

/-- Must the agency review the consumer's file and report the current status of the disputed information to the user and consumer by the most expeditious means possible? (P03). Does not cover user liability. -/
/- "(c) In the event that any such request is made and identification given in the form or manner demanded by
   the consumer credit reporting agency, such agency shall review the file of the consumer and report the
   current status of the disputed information to the user and the consumer by the most expeditious means possible."
   "Such request" is read as a request about a disputed item (see the open points above). -/
def agencyMustReview (c : Case) : Bool :=
  c.consumerDisputes && c.userMadeRequest && c.identificationGivenAsDemanded

#guard agencyMustReview { consumerDisputes := true, userMadeRequest := true, identificationGivenAsDemanded := true } = true
#guard agencyMustReview { userMadeRequest := true, identificationGivenAsDemanded := true } = false
#guard agencyMustReview { consumerDisputes := true, identificationGivenAsDemanded := true } = false
#guard agencyMustReview { consumerDisputes := true, userMadeRequest := true } = false
#guard agencyMustReview {} = false
#guard agencyMustReview { consumerDisputes := true } = false
#guard agencyMustReview { userMadeRequest := true } = false
#guard agencyMustReview { identificationGivenAsDemanded := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- dispute, request, identification (P01 P02 P03): such request made and identification given as demanded
#guard (agencyMustReview {consumerDisputes := true, userMadeRequest := true, identificationGivenAsDemanded := true} == true)

-- no identification as demanded (P02 P03): duty arises only if identification given in form demanded
#guard (agencyMustReview {consumerDisputes := true, userMadeRequest := true} == false)

-- no request (P03): no request made
#guard (agencyMustReview {consumerDisputes := true, identificationGivenAsDemanded := true} == false)

-- no dispute (P01 P03): such request is a request about information the consumer disputes
#guard (agencyMustReview {userMadeRequest := true, identificationGivenAsDemanded := true} == false)

-- only dispute (P03): no request or identification
#guard (agencyMustReview {consumerDisputes := true} == false)

-- only request (P03): no dispute or identification
#guard (agencyMustReview {userMadeRequest := true} == false)

-- only identification (P03): no request
#guard (agencyMustReview {identificationGivenAsDemanded := true} == false)

-- nothing (P03): no request
#guard (agencyMustReview {} == false)

-- identification flips outcome (P03): identification is a condition
#guard (agencyMustReview {consumerDisputes := true, userMadeRequest := true, identificationGivenAsDemanded := true} && !agencyMustReview {consumerDisputes := true, userMadeRequest := true, identificationGivenAsDemanded := false})

-- request flips outcome (P03): request is a condition
#guard (agencyMustReview {consumerDisputes := true, userMadeRequest := true, identificationGivenAsDemanded := true} && !agencyMustReview {consumerDisputes := true, userMadeRequest := false, identificationGivenAsDemanded := true})

-- explicit false fields (P03): nothing happened
#guard (agencyMustReview {consumerDisputes := false, userMadeRequest := false, identificationGivenAsDemanded := false} == false)

-- fields in other order (P03): same as all true
#guard (agencyMustReview {identificationGivenAsDemanded := true, userMadeRequest := true, consumerDisputes := true} == true)

end CaliforniaLaw.CIV.S1785_21
