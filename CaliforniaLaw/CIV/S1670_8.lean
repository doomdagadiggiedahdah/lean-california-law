/-!
# Civil Code § 1670.8

Status: **passed**

## The law

Stats. 2014, Ch. 308, Sec. 1 (AB 2365, 2013-14 session). In force from 2015-01-01.

**P01** (a) (1) A contract or proposed contract for the sale or lease of consumer goods or services may not include a provision waiving the consumer’s right to make any statement regarding the seller or lessor or its employees or agents, or concerning the goods or services.

**P02** (2) It shall be unlawful to threaten or to seek to enforce a provision made unlawful under this section, or to
otherwise penalize a consumer for making any statement protected under this section.

**P03** (b) Any waiver of the provisions of this section is contrary to public policy, and is void and unenforceable.

**P04** (c) Any person who violates this section shall be subject to a civil penalty not to exceed two thousand five hundred dollars ($2,500) for the first violation, and five thousand dollars ($5,000) for the second and for each subsequent violation, to be assessed and collected in a civil action brought by the consumer, by the Attorney General, or by the district attorney or city attorney of the county or city in which the violation occurred.

**P05** When collected, the civil penalty shall be payable, as appropriate, to the consumer or to the general fund of whichever governmental entity brought the action to assess the civil penalty.

**P06** (d) In addition, for a willful, intentional, or reckless violation of this section, a consumer or public prosecutor may recover a civil penalty not to exceed ten thousand dollars ($10,000).

**P07** (e) The penalty provided by this section is not an exclusive remedy, and does not affect any other relief or remedy provided by law.

**P08** This section shall not be construed to prohibit or limit a person or business that hosts online consumer reviews or comments from removing a statement that is otherwise lawful to remove.
-/

/-!
## Choices made where the text is open

- Does the additional willful penalty (P06) require an underlying violation? I assumed yes (willful "violation of this section").
- Do the threatening/penalizing acts in (a)(2) need a consumer goods or services contract? I followed the header: a violation always needs a consumer contract.
- A person who only threatens or penalizes, but whose contract has no waiver provision, is treated as violating; the header's "priorViolations" count is taken as given.
- Whether the willful penalty (P06) is 0 when the willful flag is set but there is no violation (no prohibited conduct, wrong year, or non-consumer contract); likely 0 but the flag presupposes a violation.
- Whether penalizing a consumer for a statement (P02) requires that a consumer goods/services contract exist.
-/

/-!
## Points a checker marked as unclear or missing

- the in-force date is checked by year only. Because the start is 2015-01-01, checking the year is exact.
- P08 (a review host removing a statement it may lawfully remove) is modeled as fully excluding a violation when that removal is the only act. That is a fair reading.
- the code does not model who brings the action (consumer, AG, DA, or city attorney) or who the penalty is paid to (P04-P05).
-/

namespace CaliforniaLaw.CIV.S1670_8

/-- Facts about one violation by a person. -/
structure Case where
  /-- P01: the contract or proposed contract is for sale or lease of consumer goods or services. -/
  consumerGoodsOrServicesContract : Bool := true
  /-- Year of the conduct; the section is in force only from 2015-01-01. -/
  conductYear : Nat := 2015
  /-- P01(1): the contract or proposed contract contains a provision waiving the consumer's right to make statements about the seller/lessor, its employees or agents, or the goods or services. -/
  includesWaiverProvision : Bool := false
  /-- P02: the person threatened to enforce, or sought to enforce, such a provision. -/
  threatenedOrSoughtEnforcement : Bool := false
  /-- P02: the person otherwise penalized a consumer for a statement protected under this section. -/
  penalizedConsumerForProtectedStatement : Bool := false
  /-- P04: number of earlier violations of this section by the same person before this one. -/
  priorViolations : Nat := 0
  /-- P06: this violation was willful, intentional, or reckless. -/
  willfulIntentionalOrReckless : Bool := false
  /-- P08: the act was only a host of online consumer reviews removing a statement that is otherwise lawful to remove. -/
  onlyRemovedStatementLawfulToRemove : Bool := false
  deriving DecidableEq, Repr

/-- Maximum civil penalty in cents under P04 for this violation: 250000 for the first violation, 500000 for the second and later; 0 if no violation (a violation needs a consumer contract and the conduct in 2015 or later, plus a waiver provision, threatened/sought enforcement, or penalizing) or only a lawful removal by a review host. Does NOT include the additional willful penalty or other remedies. -/
-- (a)(1) "A contract or proposed contract for the sale or lease of consumer goods or services may not include a provision waiving the consumer's right to make any statement..."
-- (a)(2) "It shall be unlawful to threaten or to seek to enforce a provision made unlawful under this section, or to otherwise penalize a consumer for making any statement protected under this section."
-- (c) "...a civil penalty not to exceed ... ($2,500) for the first violation, and ... ($5,000) for the second and for each subsequent violation..."
-- (e) "This section shall not be construed to prohibit or limit a person or business that hosts online consumer reviews or comments from removing a statement that is otherwise lawful to remove."
def maxBasePenaltyCents (c : Case) : Nat :=
  let violation := c.consumerGoodsOrServicesContract
    && decide (2015 ≤ c.conductYear)
    && (c.includesWaiverProvision || c.threatenedOrSoughtEnforcement
        || c.penalizedConsumerForProtectedStatement)
    && !c.onlyRemovedStatementLawfulToRemove
  if !violation then 0
  else if c.priorViolations = 0 then 250000
  else 500000

/-- Maximum additional civil penalty in cents under P06: 1000000 for a willful, intentional, or reckless violation, else 0. Does NOT include the P04 penalty or other remedies. -/
-- (d) "In addition, for a willful, intentional, or reckless violation of this section, a consumer or public prosecutor may recover a civil penalty not to exceed ten thousand dollars ($10,000)."
-- Reading: there must be a violation at all (the base penalty is above 0).
def maxWillfulPenaltyCents (c : Case) : Nat :=
  if decide (0 < maxBasePenaltyCents c) && c.willfulIntentionalOrReckless then 1000000 else 0

#guard maxBasePenaltyCents { includesWaiverProvision := true } == 250000
#guard maxBasePenaltyCents { includesWaiverProvision := true, priorViolations := 1 } == 500000
#guard maxBasePenaltyCents { includesWaiverProvision := true, priorViolations := 5 } == 500000
#guard maxBasePenaltyCents { threatenedOrSoughtEnforcement := true } == 250000
#guard maxBasePenaltyCents { penalizedConsumerForProtectedStatement := true } == 250000
#guard maxBasePenaltyCents {} == 0
#guard maxBasePenaltyCents { includesWaiverProvision := true, conductYear := 2014 } == 0
#guard maxBasePenaltyCents { includesWaiverProvision := true, conductYear := 2015 } == 250000
#guard maxBasePenaltyCents { includesWaiverProvision := true, consumerGoodsOrServicesContract := false } == 0
#guard maxBasePenaltyCents { penalizedConsumerForProtectedStatement := true, onlyRemovedStatementLawfulToRemove := true } == 0
#guard maxWillfulPenaltyCents { includesWaiverProvision := true, willfulIntentionalOrReckless := true } == 1000000
#guard maxWillfulPenaltyCents { includesWaiverProvision := true } == 0
#guard maxWillfulPenaltyCents { willfulIntentionalOrReckless := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- first violation, waiver provision (P01 P04): first violation up to $2,500
#guard (maxBasePenaltyCents {includesWaiverProvision := true} == 250000)

-- second violation (P04): second violation up to $5,000
#guard (maxBasePenaltyCents {includesWaiverProvision := true, priorViolations := 1} == 500000)

-- third violation (P04): each subsequent violation $5,000
#guard (maxBasePenaltyCents {includesWaiverProvision := true, priorViolations := 2} == 500000)

-- no prohibited conduct (P01 P02): no violation
#guard (maxBasePenaltyCents {} == 0)

-- threatened enforcement only (P02 P04): unlawful to threaten or seek to enforce
#guard (maxBasePenaltyCents {threatenedOrSoughtEnforcement := true} == 250000)

-- penalized consumer only (P02 P04): unlawful to otherwise penalize
#guard (maxBasePenaltyCents {penalizedConsumerForProtectedStatement := true} == 250000)

-- penalized consumer, second violation (P02 P04): second violation
#guard (maxBasePenaltyCents {penalizedConsumerForProtectedStatement := true, priorViolations := 1} == 500000)

-- conduct in 2014 (P01): section in force from 2015
#guard (maxBasePenaltyCents {includesWaiverProvision := true, conductYear := 2014} == 0)

-- conduct in 2015 (P01): first year in force
#guard (maxBasePenaltyCents {includesWaiverProvision := true, conductYear := 2015} == 250000)

-- conduct in 2016 (P01): in force
#guard (maxBasePenaltyCents {includesWaiverProvision := true, conductYear := 2016} == 250000)

-- not a consumer contract (P01): applies only to consumer goods or services contracts
#guard (maxBasePenaltyCents {includesWaiverProvision := true, consumerGoodsOrServicesContract := false} == 0)

-- review host lawful removal (P08): lawful removal not prohibited
#guard (maxBasePenaltyCents {penalizedConsumerForProtectedStatement := true, onlyRemovedStatementLawfulToRemove := true} == 0)

-- willful first violation, base penalty (P04 P06): base penalty unaffected by willfulness
#guard (maxBasePenaltyCents {includesWaiverProvision := true, willfulIntentionalOrReckless := true} == 250000)

-- willful violation, additional penalty (P06): up to $10,000 additional
#guard (maxWillfulPenaltyCents {includesWaiverProvision := true, willfulIntentionalOrReckless := true} == 1000000)

-- willful second violation, additional penalty (P06): willful penalty does not escalate
#guard (maxWillfulPenaltyCents {includesWaiverProvision := true, willfulIntentionalOrReckless := true, priorViolations := 3} == 1000000)

-- non-willful violation, additional penalty (P06): only for willful, intentional, or reckless
#guard (maxWillfulPenaltyCents {includesWaiverProvision := true} == 0)

end CaliforniaLaw.CIV.S1670_8
