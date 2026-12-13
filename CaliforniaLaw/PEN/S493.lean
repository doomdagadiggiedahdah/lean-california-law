/-!
# Penal Code § 493

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** If the thing stolen is any ticket or other paper or writing entitling or purporting to entitle the holder or proprietor thereof to a passage upon any railroad or vessel or other public conveyance, the price at which tickets entitling a person to a like passage are usually sold by the proprietors of such conveyance is the value of such ticket, paper, or writing.
-/

/-!
## Choices made where the text is open

- If no usual price exists (for example the conveyance sells no tickets), the section gives no value. I use the given `usualPriceCents` (0 by default). Is that right?
-/

/-!
## Points a checker marked as unclear or missing

- no fact for a case where no like passage is usually sold. The code requires usualPriceCents to be a number and so always returns a value for a passage ticket.
-/

namespace CaliforniaLaw.PEN.S493

/-- Facts about a stolen ticket (PEN 493). -/
structure Case where
  /-- True if the stolen thing is a ticket, paper or writing entitling or purporting to entitle the holder to passage on a railroad, vessel or other public conveyance (P01). -/
  isPassageTicket : Bool := false
  /-- Price in cents at which tickets for a like passage are usually sold by the conveyance's proprietors (P01). -/
  usualPriceCents : Nat := 0
  deriving DecidableEq, Repr

/-- Value in cents of the stolen item under this section; `none` if the section does not apply (not a passage ticket). -/
/- "If the thing stolen is any ticket or other paper or writing entitling or purporting to entitle
   the holder or proprietor thereof to a passage upon any railroad or vessel or other public
   conveyance, the price at which tickets entitling a person to a like passage are usually sold
   by the proprietors of such conveyance is the value of such ticket, paper, or writing." -/
def ticketValueCents (c : Case) : Option Nat :=
  if c.isPassageTicket then some c.usualPriceCents else none

#guard ticketValueCents { isPassageTicket := true, usualPriceCents := 2500 } = some 2500
#guard ticketValueCents { isPassageTicket := false, usualPriceCents := 2500 } = none
#guard ticketValueCents { isPassageTicket := true, usualPriceCents := 0 } = some 0
#guard ticketValueCents { isPassageTicket := true, usualPriceCents := 1 } = some 1
#guard ticketValueCents { isPassageTicket := true, usualPriceCents := 100 } = some 100
#guard ticketValueCents {} = none
#guard ticketValueCents { usualPriceCents := 5 } = none
#guard ticketValueCents { isPassageTicket := true } = some 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- railroad ticket usual price 1500 (P01): value is the usual selling price of like passage
#guard (ticketValueCents {isPassageTicket := true, usualPriceCents := 1500} == (some 1500 : Option Nat))

-- not a passage ticket (P01): section only covers passage tickets
#guard (ticketValueCents {isPassageTicket := false, usualPriceCents := 1500} == (none : Option Nat))

-- not a ticket, zero price (P01): section does not apply
#guard (ticketValueCents {isPassageTicket := false, usualPriceCents := 0} == (none : Option Nat))

-- defaults (P01): default is not a passage ticket
#guard (ticketValueCents {} == (none : Option Nat))

-- ticket usual price 0 (P01): value equals usual price even if zero
#guard (ticketValueCents {isPassageTicket := true, usualPriceCents := 0} == (some 0 : Option Nat))

-- ticket price 1 cent (P01): value equals usual price
#guard (ticketValueCents {isPassageTicket := true, usualPriceCents := 1} == (some 1 : Option Nat))

-- ticket price 99 (P01): value equals usual price
#guard (ticketValueCents {isPassageTicket := true, usualPriceCents := 99} == (some 99 : Option Nat))

-- ticket price 100 (P01): value equals usual price
#guard (ticketValueCents {isPassageTicket := true, usualPriceCents := 100} == (some 100 : Option Nat))

-- ticket price 95000 (P01): value equals usual price, no cap
#guard (ticketValueCents {isPassageTicket := true, usualPriceCents := 95000} == (some 95000 : Option Nat))

-- ticket price 40000 vessel (P01): value equals usual price
#guard (ticketValueCents {isPassageTicket := true, usualPriceCents := 40000} == (some 40000 : Option Nat))

-- ticket price 1000000 (P01): value equals usual price, large
#guard (ticketValueCents {isPassageTicket := true, usualPriceCents := 1000000} == (some 1000000 : Option Nat))

-- non-ticket big price (P01): section does not apply regardless of price
#guard (ticketValueCents {isPassageTicket := false, usualPriceCents := 1000000} == (none : Option Nat))

end CaliforniaLaw.PEN.S493
