/-!
# Code of Civil Procedure § 488.100

Status: **passed**

## The law

Stats. 1982, Ch. 1198, Sec. 50. In force from 1983-07-01.

**P01** The levying officer has a special lien, dependent upon possession, on personal property levied upon in the amount of the levying officer’s costs for which an advance has not been made.
-/

/-!
## Choices made where the text is open

- Advanced amount greater than costs: the field is defined as part of the costs, so the facts are inconsistent.
-/

namespace CaliforniaLaw.CCP.S488_100

/-- Facts about a levy on personal property. -/
structure Case where
  /-- The levying officer's costs, in cents, on this levy (P01). -/
  costsCents : Nat := 0
  /-- Amount, in cents, of those costs for which an advance has been made (P01). -/
  advancedCents : Nat := 0
  /-- The property is personal property that has been levied upon (P01). -/
  personalPropertyLevied : Bool := true
  /-- The levying officer has possession of the property; the lien depends on possession (P01). -/
  officerHasPossession : Bool := true
  deriving DecidableEq, Repr

/-- Amount in cents secured by the levying officer's special lien (P01): costs not advanced, or 0 if there is no lien. Does NOT cover lien priority. -/
-- "The levying officer has a special lien, dependent upon possession, on personal property levied
--  upon in the amount of the levying officer's costs for which an advance has not been made."
-- Natural subtraction: if advances exceed costs the unadvanced amount is 0.
def specialLienCents (c : Case) : Nat :=
  if c.personalPropertyLevied && c.officerHasPossession then c.costsCents - c.advancedCents else 0

#guard specialLienCents {} == 0
#guard specialLienCents { costsCents := 1000 } == 1000
#guard specialLienCents { costsCents := 1000, advancedCents := 400 } == 600
#guard specialLienCents { costsCents := 1000, advancedCents := 1000 } == 0
#guard specialLienCents { costsCents := 1000, advancedCents := 999 } == 1
#guard specialLienCents { costsCents := 1000, advancedCents := 1001 } == 0
#guard specialLienCents { costsCents := 1000, officerHasPossession := false } == 0
#guard specialLienCents { costsCents := 1000, personalPropertyLevied := false } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- partly advanced (P01): 10000 - 3000 = 7000 not advanced
#guard (specialLienCents {costsCents := 10000, advancedCents := 3000} == 7000)

-- nothing advanced (P01): all costs unadvanced
#guard (specialLienCents {costsCents := 10000, advancedCents := 0} == 10000)

-- fully advanced (P01): no unadvanced costs
#guard (specialLienCents {costsCents := 10000, advancedCents := 10000} == 0)

-- one cent short of full advance (P01): 1 cent not advanced
#guard (specialLienCents {costsCents := 10000, advancedCents := 9999} == 1)

-- no costs (P01): no costs
#guard (specialLienCents {} == 0)

-- no possession (P01): lien dependent on possession
#guard (specialLienCents {costsCents := 10000, advancedCents := 3000, officerHasPossession := false} == 0)

-- not personal property levied (P01): lien only on personal property levied upon
#guard (specialLienCents {costsCents := 10000, personalPropertyLevied := false} == 0)

-- one cent of costs, none advanced (P01): 1 - 0 = 1
#guard (specialLienCents {costsCents := 1} == 1)

-- odd amounts (P01): 12345 - 2345 = 10000
#guard (specialLienCents {costsCents := 12345, advancedCents := 2345} == 10000)

-- small partial advance (P01): 250 - 100 = 150
#guard (specialLienCents {costsCents := 250, advancedCents := 100} == 150)

-- no possession, nothing advanced (P01): lien dependent on possession
#guard (specialLienCents {costsCents := 250, officerHasPossession := false} == 0)

-- neither possession nor levy (P01): no lien
#guard (specialLienCents {costsCents := 500, personalPropertyLevied := false, officerHasPossession := false} == 0)

end CaliforniaLaw.CCP.S488_100
