/-!
# Business and Professions Code § 17510.4

Status: **passed**

## The law

Stats. 1998, Ch. 599, Sec. 5 (SB 597, 1997-98 session). In force from 1999-01-01.

**P01** If the initial solicitation or sales solicitation is made by radio, television, letter, telephone, or any other means not involving direct personal contact with the person solicited, including over the Internet, this solicitation shall clearly disclose the information required by Section 17510.3.

**P02** This disclosure requirement shall not apply to any radio or television solicitation of 60 seconds or less.

**P03** If the gift is subsequently made or the sale is subsequently consummated, the solicitation or sale for charitable purposes card shall be mailed to or otherwise
delivered to the donor, or to the buyer with the item or items purchased.
-/

/-!
## Choices made where the text is open

- P03: it is unclear whether the card-delivery duty applies only after remote solicitations (the context of P01) or after any solicitation. Plainest reading used: it applies whenever the gift is made or sale consummated.
- P02: it is unclear whether the 60-second exemption also excuses the P03 card delivery. Read as not excusing it, since P02 speaks of "this disclosure requirement" only.
- P02: "60 seconds or less" is taken as exempt at exactly 60 seconds.
- Direct personal solicitation followed by a gift or sale: whether P03's card-delivery duty extends beyond the remote solicitations P01 addresses.
- Radio or television solicitation of 60 seconds or less followed by a gift or sale: P02 exempts "this disclosure requirement"; whether the P03 card delivery is also excused is not stated.
-/

/-!
## Points a checker marked as unclear or missing

- cardMustBeDelivered applies P03 to any completed gift or sale, including direct personal solicitations and radio/TV spots of 60 seconds or less. By placement, P03 may be limited to the non-personal solicitations of P01. The text does not say so, and P02 exempts only 'this disclosure requirement'.
- The 60-second boundary is inclusive (60 exempt, 61 not). That matches '60 seconds or less'.
-/

namespace CaliforniaLaw.BPC.S17510_4

/-- Means by which the solicitation was made (P01). -/
inductive Means where
  /-- Direct personal contact with the person solicited. -/
  | directPersonal
  /-- Radio. -/
  | radio
  /-- Television. -/
  | television
  /-- Letter, telephone, Internet or other means not involving direct personal contact. -/
  | otherRemote
  deriving DecidableEq, Repr

structure Case where
  /-- Means of the initial or sales solicitation (P01). -/
  means : Means := .directPersonal
  /-- Length in seconds of the radio or television solicitation; ignored for other means (P02). -/
  seconds : Nat := 0
  /-- The gift was subsequently made or the sale subsequently consummated (P03). -/
  completed : Bool := false
  deriving DecidableEq, Repr

/-- Whether the solicitation must clearly disclose the information required by Section 17510.3 (P01, P02).
    Does NOT say what that information is. -/
/- "If the initial solicitation or sales solicitation is made by radio, television, letter,
   telephone, or any other means not involving direct personal contact ... this solicitation
   shall clearly disclose the information required by Section 17510.3."
   "This disclosure requirement shall not apply to any radio or television solicitation of 60
   seconds or less." -/
def disclosureRequired (c : Case) : Bool :=
  match c.means with
  | .directPersonal => false
  | .radio => decide (c.seconds > 60)
  | .television => decide (c.seconds > 60)
  | .otherRemote => true

/-- Whether the solicitation or sale for charitable purposes card must be mailed or otherwise delivered to the donor,
    or to the buyer with the item purchased (P03). -/
/- "If the gift is subsequently made or the sale is subsequently consummated, the solicitation
   or sale for charitable purposes card shall be mailed to or otherwise delivered to the donor,
   or to the buyer with the item or items purchased."
   Reading: applies whenever completed, whatever the means; the 60-second exemption in P02 is
   said to cover "this disclosure requirement" only and is not applied here. -/
def cardMustBeDelivered (c : Case) : Bool :=
  c.completed

#guard disclosureRequired { means := .directPersonal } == false
#guard disclosureRequired { means := .otherRemote } == true
#guard disclosureRequired { means := .radio, seconds := 60 } == false
#guard disclosureRequired { means := .radio, seconds := 61 } == true
#guard disclosureRequired { means := .television, seconds := 59 } == false
#guard disclosureRequired { means := .television, seconds := 60 } == false
#guard disclosureRequired { means := .television, seconds := 61 } == true
#guard disclosureRequired { means := .otherRemote, seconds := 10 } == true
#guard cardMustBeDelivered { completed := true } == true
#guard cardMustBeDelivered { completed := false } == false
#guard cardMustBeDelivered { means := .radio, seconds := 30, completed := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- direct personal contact (P01): P01 covers only means not involving direct personal contact
#guard (disclosureRequired {means := .directPersonal} == false)

-- letter/telephone/Internet (P01): remote means must disclose
#guard (disclosureRequired {means := .otherRemote} == true)

-- other remote, seconds ignored (P01 P02): 60-second exception is only for radio or television
#guard (disclosureRequired {means := .otherRemote, seconds := 30} == true)

-- radio 60 seconds (P01 P02): 60 seconds or less exempt
#guard (disclosureRequired {means := .radio, seconds := 60} == false)

-- radio 59 seconds (P01 P02): under 60
#guard (disclosureRequired {means := .radio, seconds := 59} == false)

-- radio 61 seconds (P01 P02): over 60
#guard (disclosureRequired {means := .radio, seconds := 61} == true)

-- television 60 seconds (P01 P02): exactly at limit is exempt
#guard (disclosureRequired {means := .television, seconds := 60} == false)

-- television 61 seconds (P01 P02): over limit
#guard (disclosureRequired {means := .television, seconds := 61} == true)

-- television 30 seconds (P01 P02): under limit
#guard (disclosureRequired {means := .television, seconds := 30} == false)

-- radio 120 seconds (P01 P02): over limit
#guard (disclosureRequired {means := .radio, seconds := 120} == true)

-- remote, gift made (P03): card mailed/delivered after gift or sale
#guard (cardMustBeDelivered {means := .otherRemote, completed := true} == true)

-- remote, no gift made (P03): only if gift made or sale consummated
#guard (cardMustBeDelivered {means := .otherRemote, completed := false} == false)

-- radio 90 seconds, sale consummated (P01 P02 P03): remote solicitation completed
#guard (cardMustBeDelivered {means := .radio, seconds := 90, completed := true} == true)

-- television 61 seconds, not completed (P03): no gift or sale
#guard (cardMustBeDelivered {means := .television, seconds := 61, completed := false} == false)

-- direct personal, not completed (P03): no gift or sale
#guard (cardMustBeDelivered {means := .directPersonal, completed := false} == false)

end CaliforniaLaw.BPC.S17510_4
