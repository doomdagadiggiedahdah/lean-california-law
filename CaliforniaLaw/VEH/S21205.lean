/-!
# Vehicle Code § 21205

Status: **passed**

## The law

Stats. 1963, Ch. 479. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** No person operating a bicycle shall carry any package, bundle or article which prevents the operator from keeping at least one hand upon the handlebars.
-/

/-!
## Choices made where the text is open

- The in-force date is only known to be between 1963-01-01 and 1965-01-01; the rule does not check dates.
- A violation needs all three facts (operating, carrying, preventing). The header has the "prevents" fact separate from "carrying", so a prevention without carrying is treated as no violation.
- preventsOneHandOnHandlebars true while carryingArticle false: the facts contradict each other (no article to do the preventing), so left out.
-/

namespace CaliforniaLaw.VEH.S21205

/-- One bicycle operator. -/
structure Case where
  /-- True if the person is operating a bicycle (P01). -/
  operatingBicycle : Bool := false
  /-- True if the person is carrying a package, bundle or article (P01). -/
  carryingArticle : Bool := false
  /-- True if the carried item prevents the operator from keeping at least one hand upon the handlebars (P01). -/
  preventsOneHandOnHandlebars : Bool := false
  deriving DecidableEq, Repr

/-- Whether the person violates this section (P01). Does not cover penalties. -/
-- P01: "No person operating a bicycle shall carry any package, bundle or article which prevents
-- the operator from keeping at least one hand upon the handlebars."
def violates (c : Case) : Bool :=
  c.operatingBicycle && c.carryingArticle && c.preventsOneHandOnHandlebars

#guard violates { operatingBicycle := true, carryingArticle := true, preventsOneHandOnHandlebars := true } == true
#guard violates { operatingBicycle := true, carryingArticle := true } == false
#guard violates { operatingBicycle := true, preventsOneHandOnHandlebars := true } == false
#guard violates {} == false
#guard violates { carryingArticle := true, preventsOneHandOnHandlebars := true } == false
#guard violates { operatingBicycle := true } == false
#guard violates { carryingArticle := true } == false
#guard violates { preventsOneHandOnHandlebars := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all elements (P01): carrying article that prevents one hand on handlebars
#guard (violates {operatingBicycle := true, carryingArticle := true, preventsOneHandOnHandlebars := true} == true)

-- carrying but one hand free (P01): article does not prevent one hand on handlebars
#guard (violates {operatingBicycle := true, carryingArticle := true, preventsOneHandOnHandlebars := false} == false)

-- not operating bicycle (P01): applies to person operating a bicycle
#guard (violates {operatingBicycle := false, carryingArticle := true, preventsOneHandOnHandlebars := true} == false)

-- operating, not carrying (P01): nothing carried
#guard (violates {operatingBicycle := true} == false)

-- nothing (P01): no element met
#guard (violates {} == false)

-- only carrying (P01): not operating, no prevention
#guard (violates {carryingArticle := true} == false)

-- not operating, carrying, free hand (P01): no element of prohibition beyond carrying
#guard (violates {operatingBicycle := false, carryingArticle := true, preventsOneHandOnHandlebars := false} == false)

-- all elements via decide (P01): full prohibition
#guard (decide (violates {operatingBicycle := true, carryingArticle := true, preventsOneHandOnHandlebars := true} = true))

-- operating, carrying, free hand via decide (P01): one hand still on handlebars
#guard (decide (violates {operatingBicycle := true, carryingArticle := true} = false))

-- walking with bike carrying bundle that blocks hands (P01): not operating
#guard (violates {operatingBicycle := false, carryingArticle := true, preventsOneHandOnHandlebars := true} == false)

-- operating, carrying, blocked (P01): prevention is the deciding element
#guard ((violates {operatingBicycle := true, carryingArticle := true, preventsOneHandOnHandlebars := true} && !violates {operatingBicycle := true, carryingArticle := true}) == true)

-- operating vs not (P01): operating is the deciding element
#guard ((violates {operatingBicycle := true, carryingArticle := true, preventsOneHandOnHandlebars := true} && !violates {carryingArticle := true, preventsOneHandOnHandlebars := true}) == true)

end CaliforniaLaw.VEH.S21205
