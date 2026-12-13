/-!
# Business and Professions Code § 17045

Status: **passed**

## The law

Stats. 1941, Ch. 526. In force from between 1941-01-01 and 1943-01-01 (exact day not in files).

**P01** The secret payment or allowance of rebates, refunds, commissions, or unearned discounts, whether in the form of money or otherwise, or secretly extending to certain purchasers special services or privileges not extended to all purchasers purchasing upon like terms and conditions, to the injury of a competitor and where such payment or allowance tends to destroy competition, is unlawful.
-/

/-!
## Choices made where the text is open

- "Secret" is read as applying to both the payments and the special services (the text says "secretly extending" for the latter), and both must be secret to be unlawful.
- "To the injury of a competitor and where such payment or allowance tends to destroy competition" is read as requiring both injury and tendency, for both kinds of conduct. It could be read as applying the injury/tendency tail only to the last clause.
- Whether a discount is "unearned" and whether services were "not extended to all purchasers purchasing upon like terms" are taken as already decided in the input facts.
- The enactment date is only known to the year range 1941-1943; no date test is used.
- Secret special services (no rebate) that injure a competitor but do not tend to destroy competition: "where such payment or allowance tends to destroy competition" may or may not reach special services.
- Secret special services that tend to destroy competition but injure no competitor: unclear whether "to the injury of a competitor" qualifies both alternatives.
-/

/-!
## Points a checker marked as unclear or missing

- the text attaches 'tends to destroy competition' to 'such payment or allowance', which literally refers only to the rebates and discounts. The code also requires it for secret special services. Applying it to both is a fair reading of the single sentence.
- secret is one Bool shared by both kinds of conduct. A case where the rebate is open but the special services are secret, or the other way round, cannot be described.
-/

namespace CaliforniaLaw.BPC.S17045

/-- Facts about a seller's payment or allowance. -/
structure Case where
  /-- Seller paid or allowed rebates, refunds, commissions, or unearned discounts, in money or otherwise (P01). -/
  rebateOrDiscount : Bool := false
  /-- Seller extended special services or privileges to certain purchasers not extended to all
  purchasers buying on like terms and conditions (P01). -/
  specialServices : Bool := false
  /-- The payment, allowance or extension was secret (P01). -/
  secret : Bool := false
  /-- It injured a competitor (P01). -/
  injuredCompetitor : Bool := false
  /-- It tends to destroy competition (P01). -/
  tendsToDestroyCompetition : Bool := false
  deriving DecidableEq, Repr

/-- True if the conduct is unlawful under the section (P01). Does NOT cover penalties or remedies. -/
-- "The secret payment or allowance of rebates, refunds, commissions, or unearned discounts ...
-- or secretly extending to certain purchasers special services or privileges ..., to the injury
-- of a competitor and where such payment or allowance tends to destroy competition, is unlawful."
-- Reading: either kind of conduct, it must be secret, and both injury and tendency are required.
def isUnlawful (c : Case) : Bool :=
  (c.rebateOrDiscount || c.specialServices) && c.secret && c.injuredCompetitor &&
  c.tendsToDestroyCompetition

#guard isUnlawful { rebateOrDiscount := true, secret := true, injuredCompetitor := true, tendsToDestroyCompetition := true } == true
#guard isUnlawful { specialServices := true, secret := true, injuredCompetitor := true, tendsToDestroyCompetition := true } == true
#guard isUnlawful { rebateOrDiscount := true, specialServices := true, secret := true, injuredCompetitor := true, tendsToDestroyCompetition := true } == true
#guard isUnlawful { secret := true, injuredCompetitor := true, tendsToDestroyCompetition := true } == false
#guard isUnlawful { rebateOrDiscount := true, secret := false, injuredCompetitor := true, tendsToDestroyCompetition := true } == false
#guard isUnlawful { rebateOrDiscount := true, secret := true, injuredCompetitor := false, tendsToDestroyCompetition := true } == false
#guard isUnlawful { rebateOrDiscount := true, secret := true, injuredCompetitor := true, tendsToDestroyCompetition := false } == false
#guard isUnlawful {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- secret rebate, injury, destroys (P01): all elements
#guard (isUnlawful {rebateOrDiscount := true, secret := true, injuredCompetitor := true, tendsToDestroyCompetition := true} == true)

-- open rebate (P01): must be secret
#guard (isUnlawful {rebateOrDiscount := true, secret := false, injuredCompetitor := true, tendsToDestroyCompetition := true} == false)

-- secret rebate, no injury (P01): must injure a competitor
#guard (isUnlawful {rebateOrDiscount := true, secret := true, injuredCompetitor := false, tendsToDestroyCompetition := true} == false)

-- secret rebate, no tendency (P01): payment must tend to destroy competition
#guard (isUnlawful {rebateOrDiscount := true, secret := true, injuredCompetitor := true, tendsToDestroyCompetition := false} == false)

-- secret special services, all elements (P01): secretly extending special services
#guard (isUnlawful {specialServices := true, secret := true, injuredCompetitor := true, tendsToDestroyCompetition := true} == true)

-- open special services (P01): must be secret
#guard (isUnlawful {specialServices := true, secret := false, injuredCompetitor := true, tendsToDestroyCompetition := true} == false)

-- both, all elements (P01): all elements
#guard (isUnlawful {rebateOrDiscount := true, specialServices := true, secret := true, injuredCompetitor := true, tendsToDestroyCompetition := true} == true)

-- no conduct (P01): no rebate or service
#guard (isUnlawful {secret := true, injuredCompetitor := true, tendsToDestroyCompetition := true} == false)

-- default (P01): nothing
#guard (isUnlawful {} == false)

-- secret rebate only (P01): no injury, no tendency
#guard (isUnlawful {rebateOrDiscount := true, secret := true} == false)

-- both, not secret (P01): must be secret
#guard (isUnlawful {rebateOrDiscount := true, specialServices := true, secret := false, injuredCompetitor := true, tendsToDestroyCompetition := true} == false)

-- secret, nothing else (P01): no conduct or harm
#guard (isUnlawful {secret := true} == false)

end CaliforniaLaw.BPC.S17045
