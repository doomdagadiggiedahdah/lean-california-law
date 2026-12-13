/-!
# Vehicle Code § 21108

Status: **passed**

## The law

Stats. 1959, Ch. 3. In force from between 1959-01-01 and 1961-01-01 (exact day not in files).

**P01** Local authorities may adopt rules and regulations by ordinance or resolution regulating vehicular traffic on privately owned and maintained roads or ways within the boundaries of a privately owned airport, when the roads or ways are expressly open to the general public for purposes of vehicular traffic.

**P02** The rules or regulations shall not be effective until appropriate signs giving notice thereof are posted along the roads or ways affected.
-/

/-!
## Choices made where the text is open

- "within the boundaries of a privately owned airport": read as modifying the roads or ways, so the airport must be private. Could it instead modify only "ways" with "privately owned and maintained roads" standing alone? Please confirm.
- "appropriate signs": whether the signs are appropriate is taken as the single fact signsPosted.
- "Local authorities" is not defined; the rule only checks that the rule was adopted by ordinance or resolution.
-/

/-!
## Points a checker marked as unclear or missing

- P02 'appropriate signs ... posted along the roads or ways affected' is a single Bool, so whether the signs were adequate is left to the person entering the facts.
- there is no fact for whether the rule actually regulates vehicular traffic, or whether the adopting body is a local authority with jurisdiction.
-/

namespace CaliforniaLaw.VEH.S21108

/-- Facts about a local rule regulating vehicular traffic on a road inside a privately owned airport (P01, P02). -/
structure Case where
  /-- The road or way is privately owned and maintained (P01). -/
  privatelyOwnedAndMaintained : Bool := false
  /-- The road or way lies within the boundaries of a privately owned airport (P01). -/
  withinPrivateAirport : Bool := false
  /-- The road or way is expressly open to the general public for vehicular traffic (P01). -/
  expresslyOpenToPublic : Bool := false
  /-- The local authority adopted the rule by ordinance or resolution (P01). -/
  adoptedByOrdinanceOrResolution : Bool := false
  /-- Appropriate signs giving notice of the rule are posted along the roads or ways affected (P02). -/
  signsPosted : Bool := false
  deriving DecidableEq, Repr

/-- True if the local rule is both authorized (P01) and effective (P02). False means it is not authorized or not yet effective. Does not cover the content of the rule or how it is enforced. -/
-- P01: "Local authorities may adopt rules and regulations by ordinance or resolution regulating vehicular traffic on privately owned and maintained roads or ways within the boundaries of a privately owned airport, when the roads or ways are expressly open to the general public for purposes of vehicular traffic."
-- P02: "The rules or regulations shall not be effective until appropriate signs giving notice thereof are posted along the roads or ways affected."
def ruleEffective (c : Case) : Bool :=
  c.privatelyOwnedAndMaintained
  && c.withinPrivateAirport
  && c.expresslyOpenToPublic
  && c.adoptedByOrdinanceOrResolution
  && c.signsPosted

def testBase : Case :=
  { privatelyOwnedAndMaintained := true, withinPrivateAirport := true,
    expresslyOpenToPublic := true, adoptedByOrdinanceOrResolution := true,
    signsPosted := true }

#guard ruleEffective testBase == true
#guard ruleEffective {} == false
#guard ruleEffective { testBase with signsPosted := false } == false
#guard ruleEffective { testBase with privatelyOwnedAndMaintained := false } == false
#guard ruleEffective { testBase with withinPrivateAirport := false } == false
#guard ruleEffective { testBase with expresslyOpenToPublic := false } == false
#guard ruleEffective { testBase with adoptedByOrdinanceOrResolution := false } == false
#guard ruleEffective { signsPosted := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions met (P01 P02): authorized and signs posted
#guard (ruleEffective {privatelyOwnedAndMaintained := true, withinPrivateAirport := true, expresslyOpenToPublic := true, adoptedByOrdinanceOrResolution := true, signsPosted := true} == true)

-- no signs (P02): not effective until signs posted
#guard (ruleEffective {privatelyOwnedAndMaintained := true, withinPrivateAirport := true, expresslyOpenToPublic := true, adoptedByOrdinanceOrResolution := true} == false)

-- not by ordinance or resolution (P01): must be adopted by ordinance or resolution
#guard (ruleEffective {privatelyOwnedAndMaintained := true, withinPrivateAirport := true, expresslyOpenToPublic := true, signsPosted := true} == false)

-- not expressly open to public (P01): roads must be expressly open to the general public
#guard (ruleEffective {privatelyOwnedAndMaintained := true, withinPrivateAirport := true, adoptedByOrdinanceOrResolution := true, signsPosted := true} == false)

-- not within private airport (P01): must be within a privately owned airport
#guard (ruleEffective {privatelyOwnedAndMaintained := true, expresslyOpenToPublic := true, adoptedByOrdinanceOrResolution := true, signsPosted := true} == false)

-- not privately owned and maintained (P01): must be privately owned and maintained roads
#guard (ruleEffective {withinPrivateAirport := true, expresslyOpenToPublic := true, adoptedByOrdinanceOrResolution := true, signsPosted := true} == false)

-- nothing (P01): no conditions met
#guard (ruleEffective {} == false)

-- only signs posted (P02): signs alone do not authorize
#guard (ruleEffective {signsPosted := true} == false)

-- authorized setting but no ordinance and no signs (P01 P02): no rule adopted
#guard (ruleEffective {privatelyOwnedAndMaintained := true, withinPrivateAirport := true, expresslyOpenToPublic := true} == false)

-- airport and public but not private road, no signs (P01 P02): two conditions missing
#guard (ruleEffective {withinPrivateAirport := true, expresslyOpenToPublic := true, adoptedByOrdinanceOrResolution := true} == false)

-- ordinance and signs only (P01 P02): road conditions not met
#guard (ruleEffective {adoptedByOrdinanceOrResolution := true, signsPosted := true} == false)

-- private road, not in airport, not public (P01): must be in airport and open to public
#guard (ruleEffective {privatelyOwnedAndMaintained := true, adoptedByOrdinanceOrResolution := true, signsPosted := true} == false)

end CaliforniaLaw.VEH.S21108
