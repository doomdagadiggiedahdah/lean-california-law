/-!
# Business and Professions Code § 17510.87

Status: **passed**

## The law

Stats. 1994, Ch. 1279, Sec. 1 (AB 3443, 1993-94 session). In force from 1995-01-01.

**P01** Any individual, corporation, or other legal entity who, for compensation, solicits funds or other property in this state for charitable purposes is prohibited from retaining more than 50 percent of the net proceeds collected as a fee for fundraising services.

**P02** For purposes of this section only, a fee does not include a flat fee agreed upon prior to the initiation of direct solicitation that is associated with the development of a solicitation or marketing campaign for charitable purposes.

**P03** A violation of this section
shall not be a crime.

**P04** However, it is subject to all applicable civil remedies.

**P05** In addition, any person who collects any fee in excess of the limits imposed by this section shall be subject to a penalty in the amount of the excess fee, which penalty may be collected in an action by any person authorized to bring an enforcement action under Chapter 5 (commencing with Section 17200) and distributed as provided in that chapter.

**P06** This section shall only apply to contracts entered into or renewed on or after January 1, 1995.
-/

/-!
## Choices made where the text is open

- Penalty rounding: the excess over 50 percent can be a half cent (odd net proceeds). I round down to whole cents, so a violation can carry a 0 penalty. Please confirm.
- The section says the 50 percent limit is on a "fee"; the flat fee in P02 is removed from totalFeeCents before testing. If a flat fee larger than totalFeeCents is given, the permitted fee is 0.
- P05 says "any person who collects any fee in excess": I assume that is the same solicitor and that the penalty equals the excess computed on the permitted fee only.
- Net proceeds an odd number of cents: how a fractional half-cent limit is rounded for the penalty.
-/

/-!
## Points a checker marked as unclear or missing

- when net proceeds are an odd number of cents, the excess fee can be half a cent. penaltyCents rounds it down, for example to 0 for net 10001 and fee 5001, while violatesLimit is true. This is sub-cent rounding, not a substantive divergence.
- whether a fee is 'flat', agreed 'prior to the initiation of direct solicitation' and 'associated with the development of a campaign' is folded into one input amount, flatCampaignFeeCents. Those facts cannot be tested separately.
-/

namespace CaliforniaLaw.BPC.S17510_87

/-- A paid charitable fundraising arrangement (BPC 17510.87). -/
structure Case where
  /-- P01: the solicitor solicits funds in California for charitable purposes for compensation. -/
  paidSolicitorInState : Bool := true
  /-- P06: the contract was entered into or renewed on or after 1995-01-01. -/
  contractOnOrAfter1995 : Bool := true
  /-- P01: net proceeds collected, in cents. -/
  netProceedsCents : Nat := 0
  /-- P01: total fee for fundraising services retained, in cents, including any flat fee below. -/
  totalFeeCents : Nat := 0
  /-- P02: part of totalFeeCents that is a flat fee agreed before direct solicitation began and associated with developing a solicitation or marketing campaign, in cents. -/
  flatCampaignFeeCents : Nat := 0
  deriving DecidableEq, Repr

/-- Helper: the fee that counts toward the limit.
"a fee does not include a flat fee agreed upon prior to the initiation of direct solicitation that
is associated with the development of a solicitation or marketing campaign for charitable purposes." -/
def permittedFee (c : Case) : Nat := c.totalFeeCents - c.flatCampaignFeeCents

/-- Whether the fee retained exceeds 50 percent of net proceeds, so the section is violated (P01-P02, P06). A violation is civil only (P03), not a crime. -/
-- "is prohibited from retaining more than 50 percent of the net proceeds collected as a fee"
-- "This section shall only apply to contracts entered into or renewed on or after January 1, 1995."
-- fee > net/2 is tested as 2*fee > net, to avoid fractions.
def violatesLimit (c : Case) : Bool :=
  c.paidSolicitorInState && c.contractOnOrAfter1995 && decide (2 * permittedFee c > c.netProceedsCents)

/-- Penalty in cents (P05): the amount of the fee in excess of 50 percent of net proceeds, excluding the permitted flat fee; 0 if no violation or section does not apply. Does not cover other civil remedies. -/
-- "a penalty in the amount of the excess fee" = fee - 50% of net, rounded down to a whole cent.
def penaltyCents (c : Case) : Nat :=
  if violatesLimit c then (2 * permittedFee c - c.netProceedsCents) / 2 else 0

#guard violatesLimit { netProceedsCents := 10000, totalFeeCents := 5000 } == false
#guard violatesLimit { netProceedsCents := 10000, totalFeeCents := 5001 } == true
#guard violatesLimit { netProceedsCents := 10000, totalFeeCents := 4999 } == false
#guard violatesLimit { netProceedsCents := 10000, totalFeeCents := 6000, flatCampaignFeeCents := 1000 } == false
#guard violatesLimit { netProceedsCents := 10000, totalFeeCents := 6001, flatCampaignFeeCents := 1000 } == true
#guard violatesLimit { netProceedsCents := 10000, totalFeeCents := 9000, contractOnOrAfter1995 := false } == false
#guard violatesLimit { netProceedsCents := 10000, totalFeeCents := 9000, paidSolicitorInState := false } == false
#guard violatesLimit { netProceedsCents := 0, totalFeeCents := 1 } == true
#guard penaltyCents { netProceedsCents := 10000, totalFeeCents := 5000 } == 0
#guard penaltyCents { netProceedsCents := 10000, totalFeeCents := 7000 } == 2000
#guard penaltyCents { netProceedsCents := 10000, totalFeeCents := 7000, flatCampaignFeeCents := 1000 } == 1000
#guard penaltyCents { netProceedsCents := 10000, totalFeeCents := 7000, contractOnOrAfter1995 := false } == 0
#guard penaltyCents { netProceedsCents := 10001, totalFeeCents := 5001 } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- exactly 50 percent (P01): not more than 50 percent
#guard (violatesLimit {netProceedsCents := 100000, totalFeeCents := 50000} == false)

-- one cent over 50 percent (P01): more than 50 percent
#guard (violatesLimit {netProceedsCents := 100000, totalFeeCents := 50001} == true)

-- one cent under (P01): under limit
#guard (violatesLimit {netProceedsCents := 100000, totalFeeCents := 49999} == false)

-- penalty one cent over (P05): excess 1 cent
#guard (penaltyCents {netProceedsCents := 100000, totalFeeCents := 50001} == 1)

-- penalty at limit (P05): no excess
#guard (penaltyCents {netProceedsCents := 100000, totalFeeCents := 50000} == 0)

-- penalty 80 percent (P05): 80000 - 50000
#guard (penaltyCents {netProceedsCents := 100000, totalFeeCents := 80000} == 30000)

-- flat fee brings to limit (P01 P02): flat fee excluded, 50000 counted
#guard (violatesLimit {netProceedsCents := 100000, totalFeeCents := 60000, flatCampaignFeeCents := 10000} == false)

-- flat fee one short (P01 P02): 50001 counted
#guard (violatesLimit {netProceedsCents := 100000, totalFeeCents := 60000, flatCampaignFeeCents := 9999} == true)

-- penalty with flat fee (P02 P05): 65000 - 50000
#guard (penaltyCents {netProceedsCents := 100000, totalFeeCents := 70000, flatCampaignFeeCents := 5000} == 15000)

-- penalty flat fee within (P02 P05): no excess after excluding flat fee
#guard (penaltyCents {netProceedsCents := 100000, totalFeeCents := 60000, flatCampaignFeeCents := 10000} == 0)

-- contract before 1995 (P06): section applies only to contracts on or after 1995-01-01
#guard (violatesLimit {contractOnOrAfter1995 := false, netProceedsCents := 100000, totalFeeCents := 80000} == false)

-- penalty contract before 1995 (P05 P06): section does not apply
#guard (penaltyCents {contractOnOrAfter1995 := false, netProceedsCents := 100000, totalFeeCents := 80000} == 0)

-- not paid solicitor (P01): only applies to compensated solicitors in state
#guard (violatesLimit {paidSolicitorInState := false, netProceedsCents := 100000, totalFeeCents := 80000} == false)

-- penalty not paid solicitor (P01 P05): no violation
#guard (penaltyCents {paidSolicitorInState := false, netProceedsCents := 100000, totalFeeCents := 80000} == 0)

-- odd-size large (P01 P05): half of 2000000 is 1000000
#guard (penaltyCents {netProceedsCents := 2000000, totalFeeCents := 1000001} == 1)

end CaliforniaLaw.BPC.S17510_87
