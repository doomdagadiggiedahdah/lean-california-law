/-!
# Civil Code § 1940.45

Status: **passed**

## The law

Stats. 2019, Ch. 154, Sec. 1 (SB 652, 2019-20 session). In force from 2020-01-01.

**P01** (a) Except as otherwise provided by this section, a property owner shall not enforce or adopt a restrictive covenant or any other restriction that prohibits one or more religious items from being displayed or affixed on any entry door or entry door frame of a dwelling.

**P02** (b) To the extent permitted by Article 1, Section 4, of the California Constitution and the First Amendment to the United States Constitution, this section does not prohibit the enforcement or adoption of a restrictive covenant or
other restriction prohibiting the display or affixing of a religious item on any entry door or entry door frame to a dwelling that:

**P03** (1) Threatens the public health or safety.

**P04** (2) Hinders the opening or closing of any entry door.

**P05** (3) Violates any federal, state, or local law.

**P06** (4) Contains graphics, language or any display that is obscene or otherwise illegal.

**P07** (5) Individually or in combination with any other religious item displayed or affixed on any entry door or door frame that has a total size greater than 36 by 12
square inches, provided it does not exceed the size of the door.

**P08** (c) As used in this section, the following terms have the following meanings:

**P09** (1) “Property owner” means all of the following:

**P10** (A) An association, as that term is defined in Section 4080.

**P11** (B) A board, as that term is defined in Section 4085.

**P12** (C) A member, as that term is defined in Section
4160.

**P13** (D) A landlord, as that term is defined in Section 1940.8.5.

**P14** (E) A sublessor.
(2) “Religious item” means an item displayed because of sincerely held religious beliefs.
-/

/-!
## Choices made where the text is open

- P07: "Individually or in combination ... total size greater than 36 by 12 square inches, provided it does not exceed the size of the door" - read as: restriction allowed when total is above 432 and at most the door size. If the total exceeds the door, the size ground does not apply. Confirm.
- P02: "To the extent permitted by" the constitutions is read as applying to every exception (3)-(7); if the constitutions do not permit the restriction, it is not allowed.
- P01/P09: someone who is not an association, board, member, landlord or sublessor is outside the ban; the restriction is then "allowed" under this section (other law may still apply).
- P01: a non-religious item or one not on an entry door is outside this section; the restriction is "allowed" as far as this section goes.
- P07: "36 by 12" is read as 432 square inches in total, not as a dimension limit.
- Restriction imposed by someone who is not a "property owner" (Owner.other): the section does not bar it, but does not say it is allowed either.
- Item not displayed for sincerely held religious beliefs, or not on a dwelling entry door/frame: outside the section; whether "allowed" is the answer is not stated.
- Oversize item that exceeds the door size (only possible in theory): whether the proviso removes the size exception or merely describes items.
- "36 by 12 square inches" is literally ambiguous (36 x 12 = 432 sq in assumed per header).
-/

/-!
## Points a checker marked as unclear or missing

- P07 '36 by 12 square inches' is read as an area of 432 sq in. A dimensional reading (for example an item 37 in tall and 10 in wide, area 370) would allow restriction where the code does not. The text is garbled, and the area reading is fair.
- P07 'provided it does not exceed the size of the door'. The code allows a size restriction only when the total is at most the door size, so an item larger than the door is protected. This is odd, but it is a literal reading of an ambiguous proviso.
- P02 'to the extent permitted by' the constitutions is modeled as one Bool gating every exception. This is reasonable.
-/

namespace CaliforniaLaw.CIV.S1940_45

/-- Who is imposing the restriction (P09-P14). -/
inductive Owner where
  /-- An association (Section 4080). -/
  | association
  /-- A board (Section 4085). -/
  | board
  /-- A member (Section 4160). -/
  | member
  /-- A landlord (Section 1940.8.5). -/
  | landlord
  /-- A sublessor. -/
  | sublessor
  /-- Anyone else (not a property owner under this section). -/
  | other
  deriving DecidableEq, Repr

/-- Facts about a restriction on a religious item on an entry door (CIV 1940.45). -/
structure Case where
  /-- P09-P14: who adopts or enforces the restriction. -/
  owner : Owner := Owner.landlord
  /-- P01, P14: the item is displayed because of sincerely held religious beliefs. -/
  isReligiousItem : Bool := true
  /-- P01: the item is on an entry door or entry door frame of a dwelling. -/
  onDwellingEntryDoor : Bool := true
  /-- P03: the item threatens public health or safety. -/
  threatensHealthOrSafety : Bool := false
  /-- P04: the item hinders the opening or closing of any entry door. -/
  hindersDoor : Bool := false
  /-- P05: the item violates any federal, state, or local law. -/
  violatesLaw : Bool := false
  /-- P06: the item has obscene or otherwise illegal graphics, language or display. -/
  obsceneOrIllegal : Bool := false
  /-- P07: total size in square inches of this item together with all other religious items on the door or frame. -/
  totalSizeSquareInches : Nat := 0
  /-- P07: size of the door in square inches. -/
  doorSizeSquareInches : Nat := 0
  /-- P02: the State and US Constitutions (Art. 1 Sec. 4; First Amendment) permit the restriction (a legal question; one yes/no). -/
  constitutionPermits : Bool := true
  deriving DecidableEq, Repr

/-- Whether the owner may adopt or enforce the restriction on this item (P01-P07). A total size above 36 by 12 = 432 square inches counts only if it does not exceed the door size.
It does NOT cover remedies or other restrictions on non-door areas. -/
/- P01: "a property owner shall not enforce or adopt a restrictive covenant or any other restriction that prohibits one or more religious items from being displayed or affixed on any entry door or entry door frame of a dwelling."
   P02: "To the extent permitted by [the constitutions], this section does not prohibit ... a restriction ... that: (1) threatens public health or safety (2) hinders opening or closing (3) violates law (4) obscene or illegal (5) ... total size greater than 36 by 12 square inches, provided it does not exceed the size of the door."
   Reading: the constitutional condition applies to every exception; the five exceptions are alternatives ("or"-like list).
   An owner who is not a P09-P14 "property owner", or an item that is not religious or not on an entry door, is outside the ban, so the restriction is allowed. -/
def restrictionAllowed (c : Case) : Bool :=
  let isOwner : Bool := (match c.owner with
    | Owner.other => false
    | _ => true)
  let tooBig : Bool :=
    decide (c.totalSizeSquareInches > 432) && decide (c.totalSizeSquareInches ≤ c.doorSizeSquareInches)
  let exception : Bool :=
    c.threatensHealthOrSafety || c.hindersDoor || c.violatesLaw || c.obsceneOrIllegal || tooBig
  if isOwner && c.isReligiousItem && c.onDwellingEntryDoor then
    c.constitutionPermits && exception
  else true

#guard restrictionAllowed {} == false
#guard restrictionAllowed { threatensHealthOrSafety := true } == true
#guard restrictionAllowed { hindersDoor := true } == true
#guard restrictionAllowed { violatesLaw := true } == true
#guard restrictionAllowed { obsceneOrIllegal := true } == true
#guard restrictionAllowed { threatensHealthOrSafety := true, constitutionPermits := false } == false
#guard restrictionAllowed { totalSizeSquareInches := 432, doorSizeSquareInches := 1000 } == false
#guard restrictionAllowed { totalSizeSquareInches := 433, doorSizeSquareInches := 1000 } == true
#guard restrictionAllowed { totalSizeSquareInches := 1000, doorSizeSquareInches := 1000 } == true
#guard restrictionAllowed { totalSizeSquareInches := 1001, doorSizeSquareInches := 1000 } == false
#guard restrictionAllowed { owner := Owner.other } == true
#guard restrictionAllowed { isReligiousItem := false } == true
#guard restrictionAllowed { onDwellingEntryDoor := false } == true
#guard restrictionAllowed { owner := Owner.association, hindersDoor := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- landlord, plain religious item (P01 P13): no exception applies
#guard (restrictionAllowed {owner := Owner.landlord} == false)

-- association (P01 P10): property owner barred
#guard (restrictionAllowed {owner := Owner.association} == false)

-- board (P01 P11): property owner barred
#guard (restrictionAllowed {owner := Owner.board} == false)

-- member (P01 P12): property owner barred
#guard (restrictionAllowed {owner := Owner.member} == false)

-- sublessor (P01 P14): property owner barred
#guard (restrictionAllowed {owner := Owner.sublessor} == false)

-- threatens safety (P02 P03): (b)(1)
#guard (restrictionAllowed {threatensHealthOrSafety := true} == true)

-- hinders door (P02 P04): (b)(2)
#guard (restrictionAllowed {hindersDoor := true} == true)

-- violates law (P02 P05): (b)(3)
#guard (restrictionAllowed {violatesLaw := true} == true)

-- obscene (P02 P06): (b)(4)
#guard (restrictionAllowed {obsceneOrIllegal := true} == true)

-- exception but constitution does not permit (P02 P03): (b) applies only to the extent constitutionally permitted
#guard (restrictionAllowed {threatensHealthOrSafety := true, constitutionPermits := false} == false)

-- size exactly 432 (P07): not greater than 36 by 12
#guard (restrictionAllowed {totalSizeSquareInches := 432, doorSizeSquareInches := 3000} == false)

-- size 431 (P07): under limit
#guard (restrictionAllowed {totalSizeSquareInches := 431, doorSizeSquareInches := 3000} == false)

-- size 433 (P07): greater than 432 and within door size
#guard (restrictionAllowed {totalSizeSquareInches := 433, doorSizeSquareInches := 3000} == true)

-- size 433 equals door (P07): does not exceed door size
#guard (restrictionAllowed {totalSizeSquareInches := 433, doorSizeSquareInches := 433} == true)

-- size 434 exceeds door 433 (P07): exceeds door size so size exception does not apply
#guard (restrictionAllowed {totalSizeSquareInches := 434, doorSizeSquareInches := 433} == false)

-- oversize, constitution not permitting (P02 P07): (b) limited by constitutions
#guard (restrictionAllowed {totalSizeSquareInches := 1000, doorSizeSquareInches := 3000, constitutionPermits := false} == false)

-- member, oversize and hinders door (P04 P07 P12): exceptions apply
#guard (restrictionAllowed {owner := Owner.member, hindersDoor := true, totalSizeSquareInches := 500, doorSizeSquareInches := 3000} == true)

end CaliforniaLaw.CIV.S1940_45
