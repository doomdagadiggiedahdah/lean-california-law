/-!
# Business and Professions Code § 17026.5

Status: **passed**

## The law

Stats. 1985, Ch. 9, Sec. 1. In force from 1985-03-04.

**P01** Notwithstanding the provisions of Section 17026, regular term discounts granted to distributors by manufacturers of cigarettes for cash payment customarily offered to distributors without discrimination may be used to reduce cost.

**P02** This section shall not apply to any anticipatory or special discount for cash that may be offered by the manufacturers of cigarettes.
-/

/-!
## Choices made where the text is open

- Can a discount be both a "regular term" discount and an "anticipatory or special" one? I made the special flag exclude it.
- Does "without discrimination" apply to the discount being offered, or also to how it was granted? I used the one offered-without-discrimination fact.
-/

namespace CaliforniaLaw.BPC.S17026_5

/-- A discount a cigarette manufacturer granted to a distributor, and the facts about it. -/
structure Case where
  /-- The discount was granted by a manufacturer of cigarettes to a distributor (P01). -/
  grantedByCigaretteManufacturerToDistributor : Bool := false
  /-- The discount is a regular term discount for cash payment (P01). -/
  isRegularTermCashDiscount : Bool := false
  /-- Such a discount is customarily offered to distributors (P01). -/
  customarilyOffered : Bool := false
  /-- It is offered to distributors without discrimination (P01). -/
  offeredWithoutDiscrimination : Bool := false
  /-- The discount is an anticipatory or special discount for cash (P02). -/
  isAnticipatoryOrSpecialCashDiscount : Bool := false
  deriving DecidableEq, Repr

/-- True if the discount may be used to reduce cost under this section, notwithstanding Section 17026.
It does NOT say anything about whether other cost rules in Section 17026 or elsewhere are met. -/
/- "regular term discounts granted to distributors by manufacturers of cigarettes for cash payment customarily offered to distributors without discrimination may be used to reduce cost."
   "This section shall not apply to any anticipatory or special discount for cash that may be offered by the manufacturers of cigarettes."
   All P01 conditions are required; a discount flagged anticipatory or special is excluded even if also flagged regular. -/
def mayReduceCost (c : Case) : Bool :=
  c.grantedByCigaretteManufacturerToDistributor && c.isRegularTermCashDiscount
    && c.customarilyOffered && c.offeredWithoutDiscrimination
    && !c.isAnticipatoryOrSpecialCashDiscount

def okDiscount : Case :=
  { grantedByCigaretteManufacturerToDistributor := true, isRegularTermCashDiscount := true,
    customarilyOffered := true, offeredWithoutDiscrimination := true }

#guard mayReduceCost okDiscount == true
#guard mayReduceCost {} == false
#guard mayReduceCost { okDiscount with grantedByCigaretteManufacturerToDistributor := false } == false
#guard mayReduceCost { okDiscount with isRegularTermCashDiscount := false } == false
#guard mayReduceCost { okDiscount with customarilyOffered := false } == false
#guard mayReduceCost { okDiscount with offeredWithoutDiscrimination := false } == false
#guard mayReduceCost { okDiscount with isAnticipatoryOrSpecialCashDiscount := true } == false
#guard mayReduceCost { isAnticipatoryOrSpecialCashDiscount := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions met (P01): regular term cash discount from cigarette manufacturer, customarily offered without discrimination
#guard (mayReduceCost {grantedByCigaretteManufacturerToDistributor := true, isRegularTermCashDiscount := true, customarilyOffered := true, offeredWithoutDiscrimination := true} == true)

-- not from cigarette manufacturer to distributor (P01): must be granted to distributors by manufacturers of cigarettes
#guard (mayReduceCost {grantedByCigaretteManufacturerToDistributor := false, isRegularTermCashDiscount := true, customarilyOffered := true, offeredWithoutDiscrimination := true} == false)

-- not a regular term cash discount (P01): only regular term discounts for cash payment
#guard (mayReduceCost {grantedByCigaretteManufacturerToDistributor := true, isRegularTermCashDiscount := false, customarilyOffered := true, offeredWithoutDiscrimination := true} == false)

-- not customarily offered (P01): must be customarily offered
#guard (mayReduceCost {grantedByCigaretteManufacturerToDistributor := true, isRegularTermCashDiscount := true, customarilyOffered := false, offeredWithoutDiscrimination := true} == false)

-- discriminatory (P01): must be offered without discrimination
#guard (mayReduceCost {grantedByCigaretteManufacturerToDistributor := true, isRegularTermCashDiscount := true, customarilyOffered := true, offeredWithoutDiscrimination := false} == false)

-- anticipatory or special cash discount (P01 P02): section does not apply to anticipatory or special discounts for cash
#guard (mayReduceCost {grantedByCigaretteManufacturerToDistributor := true, isRegularTermCashDiscount := true, customarilyOffered := true, offeredWithoutDiscrimination := true, isAnticipatoryOrSpecialCashDiscount := true} == false)

-- only anticipatory flag (P02): excluded and P01 conditions unmet
#guard (mayReduceCost {isAnticipatoryOrSpecialCashDiscount := true} == false)

-- nothing (P01): no P01 condition met
#guard (mayReduceCost {} == false)

-- customary and nondiscriminatory but not regular and not cigarette mfr (P01): missing two P01 conditions
#guard (mayReduceCost {customarilyOffered := true, offeredWithoutDiscrimination := true} == false)

-- regular discount from mfr but neither customary nor nondiscriminatory (P01): missing customarily offered and without discrimination
#guard (mayReduceCost {grantedByCigaretteManufacturerToDistributor := true, isRegularTermCashDiscount := true} == false)

-- anticipatory and discriminatory (P01 P02): both excluded and missing nondiscrimination
#guard (mayReduceCost {grantedByCigaretteManufacturerToDistributor := true, isRegularTermCashDiscount := true, customarilyOffered := true, isAnticipatoryOrSpecialCashDiscount := true} == false)

-- only manufacturer grant (P01): other P01 conditions unmet
#guard (mayReduceCost {grantedByCigaretteManufacturerToDistributor := true} == false)

end CaliforniaLaw.BPC.S17026_5
