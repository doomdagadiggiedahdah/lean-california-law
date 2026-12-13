/-!
# Labor Code § 1015

Status: **passed**

## The law

Stats. 1983, Ch. 1092, Sec. 200. In force from 1984-01-01.

**P01** Any person who, without having an unrevoked written authority from such trade union, labor association or labor organization, willfully forges or procures to be forged such label or trademark, with intent to sell or assist other persons to sell, any goods to which such forged label is affixed as having been made, manufactured, or produced in whole or in part by labor, laborers, or employees who are members of, or allied or associated with, such trade union, labor association, or labor organization, is guilty of a misdemeanor, punishable by a fine not more than one thousand dollars ($1,000) or imprisonment for not more than 90 days, or both.
-/

/-!
## Choices made where the text is open

- "Without having an unrevoked written authority": I read it as authority that is both written and not revoked; lack of either makes the person unauthorized.
- "Such label or trademark" refers to a label defined elsewhere (not in this section); I rely on the header flag labelClaimsUnionMade.
- Whether "willfully" also governs the intent to sell is not stated; both are required separately.
-/

/-!
## Points a checker marked as unclear or missing

- A revoked or oral authority is folded into hasUnrevokedWrittenAuthority = false, which is correct. The 'or both' option and the absence of a minimum are not modelled beyond the maximums.
-/

namespace CaliforniaLaw.LAB.S1015

/-- Facts about one person's conduct regarding a union label or trademark (P01). -/
structure Case where
  /-- The person forged the label or trademark, or procured it to be forged (P01). -/
  forgedOrProcuredForgery : Bool := false
  /-- The act was willful (P01). -/
  willful : Bool := false
  /-- The person had unrevoked written authority from the trade union, labor association or labor organization (P01). -/
  hasUnrevokedWrittenAuthority : Bool := false
  /-- The person intended to sell, or to assist others to sell, goods bearing the forged label (P01). -/
  intentToSellOrAssist : Bool := false
  /-- The forged label presents the goods as made wholly or partly by members of, or people allied or associated with, that union (P01). -/
  labelClaimsUnionMade : Bool := false
  deriving DecidableEq, Repr

-- "Any person who, without having an unrevoked written authority from such trade union ...,
-- willfully forges or procures to be forged such label or trademark, with intent to sell or assist
-- other persons to sell, any goods to which such forged label is affixed as having been made ...
-- by labor ... who are members of, or allied or associated with, such trade union ..., is guilty
-- of a misdemeanor"
-- Helper: all elements must hold.
def guilty (c : Case) : Bool :=
  c.forgedOrProcuredForgery && c.willful && !c.hasUnrevokedWrittenAuthority
    && c.intentToSellOrAssist && c.labelClaimsUnionMade

/-- Maximum fine in cents for the misdemeanor in P01; 0 if the person is not guilty under this section. -/
-- "punishable by a fine not more than one thousand dollars ($1,000)": 100000 cents.
def maxFineCents (c : Case) : Nat :=
  if guilty c then 100000 else 0

/-- Maximum imprisonment in days for the misdemeanor in P01; 0 if the person is not guilty under this section. The court may impose fine, imprisonment, or both. -/
-- "or imprisonment for not more than 90 days, or both."
def maxJailDays (c : Case) : Nat :=
  if guilty c then 90 else 0

#guard maxFineCents { forgedOrProcuredForgery := true, willful := true, intentToSellOrAssist := true, labelClaimsUnionMade := true } == 100000
#guard maxJailDays { forgedOrProcuredForgery := true, willful := true, intentToSellOrAssist := true, labelClaimsUnionMade := true } == 90
#guard maxFineCents { forgedOrProcuredForgery := true, willful := true, hasUnrevokedWrittenAuthority := true, intentToSellOrAssist := true, labelClaimsUnionMade := true } == 0
#guard maxJailDays { forgedOrProcuredForgery := true, willful := true, hasUnrevokedWrittenAuthority := true, intentToSellOrAssist := true, labelClaimsUnionMade := true } == 0
#guard maxFineCents { forgedOrProcuredForgery := true, willful := false, intentToSellOrAssist := true, labelClaimsUnionMade := true } == 0
#guard maxFineCents { forgedOrProcuredForgery := true, willful := true, intentToSellOrAssist := false, labelClaimsUnionMade := true } == 0
#guard maxJailDays { forgedOrProcuredForgery := true, willful := true, intentToSellOrAssist := true, labelClaimsUnionMade := false } == 0
#guard maxJailDays { willful := true, intentToSellOrAssist := true, labelClaimsUnionMade := true } == 0
#guard maxFineCents {} == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- guilty, max fine (P01): fine not more than $1,000 = 100000 cents
#guard (maxFineCents {forgedOrProcuredForgery := true, willful := true, hasUnrevokedWrittenAuthority := false, intentToSellOrAssist := true, labelClaimsUnionMade := true} == 100000)

-- guilty, max jail (P01): imprisonment not more than 90 days
#guard (maxJailDays {forgedOrProcuredForgery := true, willful := true, hasUnrevokedWrittenAuthority := false, intentToSellOrAssist := true, labelClaimsUnionMade := true} == 90)

-- with written authority, fine (P01): applies only without unrevoked written authority
#guard (maxFineCents {forgedOrProcuredForgery := true, willful := true, hasUnrevokedWrittenAuthority := true, intentToSellOrAssist := true, labelClaimsUnionMade := true} == 0)

-- with written authority, jail (P01): authorized
#guard (maxJailDays {forgedOrProcuredForgery := true, willful := true, hasUnrevokedWrittenAuthority := true, intentToSellOrAssist := true, labelClaimsUnionMade := true} == 0)

-- not willful, fine (P01): must willfully forge
#guard (maxFineCents {forgedOrProcuredForgery := true, willful := false, intentToSellOrAssist := true, labelClaimsUnionMade := true} == 0)

-- not willful, jail (P01): must willfully forge
#guard (maxJailDays {forgedOrProcuredForgery := true, willful := false, intentToSellOrAssist := true, labelClaimsUnionMade := true} == 0)

-- no intent to sell, fine (P01): requires intent to sell or assist sale
#guard (maxFineCents {forgedOrProcuredForgery := true, willful := true, intentToSellOrAssist := false, labelClaimsUnionMade := true} == 0)

-- no intent to sell, jail (P01): requires intent to sell or assist sale
#guard (maxJailDays {forgedOrProcuredForgery := true, willful := true, intentToSellOrAssist := false, labelClaimsUnionMade := true} == 0)

-- label not claiming union-made, fine (P01): goods must be sold as made by union labor
#guard (maxFineCents {forgedOrProcuredForgery := true, willful := true, intentToSellOrAssist := true, labelClaimsUnionMade := false} == 0)

-- label not claiming union-made, jail (P01): goods must be sold as made by union labor
#guard (maxJailDays {forgedOrProcuredForgery := true, willful := true, intentToSellOrAssist := true, labelClaimsUnionMade := false} == 0)

-- no forgery, fine (P01): no forging or procuring forgery
#guard (maxFineCents {forgedOrProcuredForgery := false, willful := true, intentToSellOrAssist := true, labelClaimsUnionMade := true} == 0)

-- no forgery, jail (P01): no forging or procuring forgery
#guard (maxJailDays {forgedOrProcuredForgery := false, willful := true, intentToSellOrAssist := true, labelClaimsUnionMade := true} == 0)

-- defaults fine (P01): nothing done
#guard (maxFineCents {} == 0)

-- defaults jail (P01): nothing done
#guard (maxJailDays {} == 0)

-- guilty fine not 1000 cents (P01): $1,000 is 100000 cents, not 1000
#guard (maxFineCents {forgedOrProcuredForgery := true, willful := true, intentToSellOrAssist := true, labelClaimsUnionMade := true} != 1000)

end CaliforniaLaw.LAB.S1015
