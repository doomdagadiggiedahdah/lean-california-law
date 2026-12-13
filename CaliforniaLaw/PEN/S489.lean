/-!
# Penal Code § 489

Status: **passed**

## The law

Stats. 2020, Ch. 232, Sec. 1 (SB 903, 2019-20 session). In force from 2020-09-28.

**P01** Grand theft is punishable as follows:

**P02** (a) If the grand theft involves the theft of a firearm, by imprisonment in the state prison for 16 months, or two or three years.

**P03** (b) If the grand theft involves a violation of Section 487a, by imprisonment in a county jail not exceeding one year or pursuant to subdivision (h) of Section 1170, or by a fine not exceeding five thousand dollars ($5,000), or by both that fine and imprisonment.

**P04** The proceeds of this fine shall be allocated to the Bureau of Livestock Identification to be used, upon appropriation by the Legislature, for purposes relating to the investigation of cases involving grand theft of any animal or animals, or of the carcass or carcasses of, or any portion of the carcass
or carcasses of, any animal specified in Section 487a.

**P05** (c) (1) In all other convictions for grand theft not described in either subdivision (a) or (b), by imprisonment in a county jail not exceeding one year or pursuant to subdivision (h) of Section 1170.

**P06** (2) In a county participating in a rural crime prevention program pursuant to Title 11.5 (commencing with Section 14170) or Title 11.7 (commencing with Section 14180) of Part 4, the proceeds of a fine imposed pursuant to a conviction for a violation of Section 487k shall be allocated by the Controller, upon appropriation by the Legislature, to the Central Valley Rural Crime Prevention Program
and the Central Coast Rural Crime Prevention Program, in accordance with the schedule specified in paragraph (12) of subdivision (c) of Section 13821.
-/

/-!
## Choices made where the text is open

- If a theft involves both a firearm and a violation of 487a, subdivisions (a) and (b) both describe it and (c)(1) says "not described in either". I apply both: prison up to 36 months, jail up to 12 months, fine up to $5,000. Is that right, or should one control?
- For a firearm theft, I give no county jail term, since (a) names only state prison and (c)(1) excludes it. Please confirm.
- When the person was not convicted of grand theft, I return 0 for everything.
- The (c)(2) fine for a violation of Section 487k is mentioned only as an allocation of proceeds. It does not state a fine amount, so no fine is modelled for it.
- The header has no field for Section 487k; none is needed for these limits.
- A grand theft that involves both a firearm and a Section 487a violation: (a) and (b) both apply on their words and the section does not say which governs.
-/

/-!
## Points a checker marked as unclear or missing

- When a grand theft involves both a firearm and a 487a violation, the code applies both (a) and (b): 36 months of state prison, 12 months of county jail and a $5,000 fine. The text does not say which subdivision controls, so this is a fair reading.
- The section allows only the terms 16, 24 or 36 months. maxStatePrisonMonths gives just the maximum (36), and that is correct.
- The code does not model imprisonment under section 1170(h), which (b) and (c)(1) offer as an alternative. It also does not model where fine proceeds go (P04, P06). The docstring says so.
-/

namespace CaliforniaLaw.PEN.S489

/-- A grand theft conviction (PEN 489). -/
structure Case where
  /-- P01: the person was convicted of grand theft. -/
  convictedOfGrandTheft : Bool := false
  /-- P02: the grand theft involves the theft of a firearm. -/
  involvesFirearm : Bool := false
  /-- P03: the grand theft involves a violation of Section 487a (animals/carcasses). -/
  involvesViolation487a : Bool := false
  deriving DecidableEq, Repr

/- "(a) If the grand theft involves the theft of a firearm, by imprisonment in the state prison for 16
   months, or two or three years." Maximum 36 months. If both (a) and (b) facts are present, I apply each
   subdivision on its own terms. -/
/-- Maximum months of state prison available (P02: 16 months, or two or three years, so at most 36). 0 if the section authorizes no state prison term for the case. -/
def maxStatePrisonMonths (c : Case) : Nat :=
  if c.convictedOfGrandTheft && c.involvesFirearm then 36 else 0

/- "(b) ... by imprisonment in a county jail not exceeding one year ..." and
   "(c)(1) In all other convictions for grand theft not described in either subdivision (a) or (b), by
   imprisonment in a county jail not exceeding one year ..."
   So jail up to 12 months for (b) cases and for cases that are neither firearm nor 487a; none under (a). -/
/-- Maximum months of county jail available under the section (P03, P05: not exceeding one year). 0 if none. Does not cover the alternative of imprisonment under Penal Code 1170(h). -/
def maxCountyJailMonths (c : Case) : Nat :=
  if !c.convictedOfGrandTheft then 0
  else if c.involvesViolation487a then 12
  else if c.involvesFirearm then 0
  else 12

/- "(b) ... or by a fine not exceeding five thousand dollars ($5,000), or by both that fine and
   imprisonment." $5,000 = 500000 cents. No fine is stated in (a) or (c)(1). -/
/-- Maximum fine in cents the section authorizes (P03: $5,000). 0 if the section authorizes no fine. -/
def maxFineCents (c : Case) : Nat :=
  if c.convictedOfGrandTheft && c.involvesViolation487a then 500000 else 0

#guard maxStatePrisonMonths { convictedOfGrandTheft := true, involvesFirearm := true } = 36
#guard maxStatePrisonMonths { convictedOfGrandTheft := true } = 0
#guard maxStatePrisonMonths { convictedOfGrandTheft := true, involvesViolation487a := true } = 0
#guard maxStatePrisonMonths { involvesFirearm := true } = 0
#guard maxCountyJailMonths { convictedOfGrandTheft := true } = 12
#guard maxCountyJailMonths { convictedOfGrandTheft := true, involvesViolation487a := true } = 12
#guard maxCountyJailMonths { convictedOfGrandTheft := true, involvesFirearm := true } = 0
#guard maxCountyJailMonths {} = 0
#guard maxFineCents { convictedOfGrandTheft := true, involvesViolation487a := true } = 500000
#guard maxFineCents { convictedOfGrandTheft := true } = 0
#guard maxFineCents { convictedOfGrandTheft := true, involvesFirearm := true } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- firearm prison (P02): three years max
#guard (maxStatePrisonMonths {convictedOfGrandTheft := true, involvesFirearm := true} == 36)

-- firearm jail (P02): state prison only
#guard (maxCountyJailMonths {convictedOfGrandTheft := true, involvesFirearm := true} == 0)

-- firearm fine (P02): no fine in (a)
#guard (maxFineCents {convictedOfGrandTheft := true, involvesFirearm := true} == 0)

-- 487a prison (P03): no state prison term in (b)
#guard (maxStatePrisonMonths {convictedOfGrandTheft := true, involvesViolation487a := true} == 0)

-- 487a jail (P03): not exceeding one year
#guard (maxCountyJailMonths {convictedOfGrandTheft := true, involvesViolation487a := true} == 12)

-- 487a fine (P03): $5,000
#guard (maxFineCents {convictedOfGrandTheft := true, involvesViolation487a := true} == 500000)

-- other grand theft prison (P05): no state prison term in (c)
#guard (maxStatePrisonMonths {convictedOfGrandTheft := true} == 0)

-- other grand theft jail (P05): not exceeding one year
#guard (maxCountyJailMonths {convictedOfGrandTheft := true} == 12)

-- other grand theft fine (P05 P06): (c)(1) authorizes no fine
#guard (maxFineCents {convictedOfGrandTheft := true} == 0)

-- not convicted, prison (P01): punishment only for grand theft
#guard (maxStatePrisonMonths {convictedOfGrandTheft := false, involvesFirearm := true} == 0)

-- not convicted, jail (P01): no conviction
#guard (maxCountyJailMonths {} == 0)

-- not convicted, fine (P01): no conviction
#guard (maxFineCents {involvesViolation487a := true} == 0)

end CaliforniaLaw.PEN.S489
