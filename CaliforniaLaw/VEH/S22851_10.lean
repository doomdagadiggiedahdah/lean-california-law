/-!
# Vehicle Code § 22851.10

Status: **passed**

## The law

Stats. 2004, Ch. 650, Sec. 16 (AB 3047, 2003-04 session). In force from 2005-01-01.

**P01** (a) A vehicle determined to have a value not exceeding five hundred dollars ($500) pursuant to Section 22670 that was stored pursuant to this chapter, and that remains unclaimed, or for which reasonable towing and storage charges remain unpaid, shall be disposed of only to a licensed dismantler or scrap iron processor not earlier than 15 days after the date the Notice of Intent to Dispose of a Vehicle Valued at $500 or Less form required pursuant to subdivision (b) of Section 22851.8 was mailed, unless a Declaration of Opposition form has been signed and returned to the lienholder.

**P02** (b) If the vehicle has been disposed of to a licensed dismantler or scrap iron processor, the lienholder shall forward the following forms and information to the licensed dismantler or scrap iron processor within five days:

**P03** (1) A statement, signed under penalty of perjury, that a properly executed Declaration of Opposition form was not received.

**P04** (2) A copy of the notice sent to all interested parties.

**P05** (3) A certification from the public agency that made the determination of value pursuant to Section 22670.

**P06** (4) The proof of service pursuant to subdivision (e) of Section 22851.8 or a copy of the court judgment, if any in favor of the lienholder entered pursuant to subdivision (d) of Section 22851.8.

**P07** (5) The name, address, and telephone number of the licensed dismantler or scrap iron processor who received the vehicle.

**P08** (6) The amount the lienholder received for the vehicle.

**P09** (c) A vehicle disposed of pursuant to this section shall not be reconstructed or made operable, unless it is a vehicle that qualifies for either horseless carriage license plates or historical vehicle license plates, pursuant to Section 5004, in which case the vehicle may be reconstructed or made operable.
-/

/-!
## Choices made where the text is open

- The "unless a Declaration of Opposition form has been signed and returned" clause: does it lift the 15-day wait, or does it bar disposal under this section? I chose: a returned declaration means no disposal under this section.
- "Not earlier than 15 days after" is read as 15 or more elapsed days (day 15 allowed). How days are counted is left as given in daysSinceNoticeMailed.
- P09 is modelled as: may be reconstructed exactly when the vehicle qualifies for horseless carriage or historical plates; the header has no fact that the vehicle was actually disposed of under this section.
- P02-P08 (lienholder forwarding duties within five days) are not modelled, as the header says.
- Whether mayBeReconstructed should be true for a vehicle that could not lawfully be disposed of under this section (P09 restriction only covers vehicles disposed of pursuant to the section).
-/

/-!
## Points a checker marked as unclear or missing

- the code reads the 'unless a Declaration of Opposition' clause as barring disposal under this section, not as lifting the wait. That is the sensible reading.
- the forwarding duties in P02 to P08 (six items within five days) are not modelled. There is also no fact for 'value never determined under 22670'; determinedValueCents defaults to 0, so a vehicle never valued would count as $0.
-/

namespace CaliforniaLaw.VEH.S22851_10

/-- Who receives the vehicle (P01). -/
inductive Recipient where
  /-- A licensed dismantler or scrap iron processor. -/
  | dismantlerOrScrapProcessor
  /-- Anyone else. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about disposal of a low-value stored vehicle (P01-P09). -/
structure Case where
  /-- Value in cents determined under Section 22670 (P01). -/
  determinedValueCents : Nat := 0
  /-- The vehicle was stored under this chapter (P01). -/
  storedUnderChapter : Bool := true
  /-- The vehicle is unclaimed, or reasonable towing and storage charges remain unpaid (P01). -/
  unclaimedOrChargesUnpaid : Bool := true
  /-- Days since the Notice of Intent to Dispose form (Section 22851.8(b)) was mailed; none if not mailed (P01). -/
  daysSinceNoticeMailed : Option Nat := none
  /-- A Declaration of Opposition form was signed and returned to the lienholder (P01). -/
  declarationOfOppositionReturned : Bool := false
  /-- Who would receive the vehicle (P01). -/
  recipient : Recipient := .dismantlerOrScrapProcessor
  /-- The vehicle qualifies for horseless carriage or historical vehicle plates under Section 5004 (P09). -/
  qualifiesForHistoricalPlates : Bool := false
  deriving DecidableEq, Repr

/-- True if the vehicle may be disposed of now under this section (P01). Does NOT cover the lienholder's forwarding duties (P02-P08). -/
-- "A vehicle determined to have a value not exceeding five hundred dollars ($500) ...
-- that was stored pursuant to this chapter, and that remains unclaimed, or for which
-- reasonable towing and storage charges remain unpaid, shall be disposed of only to a
-- licensed dismantler or scrap iron processor not earlier than 15 days after the date
-- the Notice of Intent ... was mailed, unless a Declaration of Opposition form has been
-- signed and returned to the lienholder."
-- Reading chosen: if a Declaration of Opposition was returned, disposal under this
-- section is not permitted (the literal reading, that it lifts the wait, would let a
-- vehicle go before any notice). 15 days exactly is allowed ("not earlier than").
def mayDisposeNow (c : Case) : Bool :=
  decide (c.determinedValueCents ≤ 50000)
    && c.storedUnderChapter
    && c.unclaimedOrChargesUnpaid
    && c.recipient == Recipient.dismantlerOrScrapProcessor
    && !c.declarationOfOppositionReturned
    && (match c.daysSinceNoticeMailed with
        | some d => decide (15 ≤ d)
        | none => false)

/-- True if a vehicle disposed of under this section may be reconstructed or made operable (P09). -/
-- "A vehicle disposed of pursuant to this section shall not be reconstructed or made
-- operable, unless it is a vehicle that qualifies for either horseless carriage license
-- plates or historical vehicle license plates, pursuant to Section 5004, in which case
-- the vehicle may be reconstructed or made operable."
def mayBeReconstructed (c : Case) : Bool :=
  c.qualifiesForHistoricalPlates

#guard mayDisposeNow { daysSinceNoticeMailed := some 15 } == true
#guard mayDisposeNow { daysSinceNoticeMailed := some 14 } == false
#guard mayDisposeNow { daysSinceNoticeMailed := some 16 } == true
#guard mayDisposeNow {} == false
#guard mayDisposeNow { daysSinceNoticeMailed := some 20, determinedValueCents := 50000 } == true
#guard mayDisposeNow { daysSinceNoticeMailed := some 20, determinedValueCents := 50001 } == false
#guard mayDisposeNow { daysSinceNoticeMailed := some 20, recipient := .other } == false
#guard mayDisposeNow { daysSinceNoticeMailed := some 20, declarationOfOppositionReturned := true } == false
#guard mayDisposeNow { daysSinceNoticeMailed := some 20, unclaimedOrChargesUnpaid := false } == false
#guard mayDisposeNow { daysSinceNoticeMailed := some 20, storedUnderChapter := false } == false
#guard mayBeReconstructed {} == false
#guard mayBeReconstructed { qualifiesForHistoricalPlates := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- value $500, 15 days after notice (P01): not exceeding $500; not earlier than 15 days
#guard (mayDisposeNow {determinedValueCents := 50000, daysSinceNoticeMailed := some 15} == true)

-- 14 days after notice (P01): earlier than 15 days
#guard (mayDisposeNow {determinedValueCents := 30000, daysSinceNoticeMailed := some 14} == false)

-- 16 days after notice (P01): after 15 days
#guard (mayDisposeNow {determinedValueCents := 30000, daysSinceNoticeMailed := some 16} == true)

-- value $500.01 (P01): exceeds $500
#guard (mayDisposeNow {determinedValueCents := 50001, daysSinceNoticeMailed := some 20} == false)

-- value $499.99 (P01): under $500
#guard (mayDisposeNow {determinedValueCents := 49999, daysSinceNoticeMailed := some 20} == true)

-- notice never mailed (P01): 15 days after mailing required
#guard (mayDisposeNow {determinedValueCents := 30000, daysSinceNoticeMailed := (none : Option Nat)} == false)

-- declaration of opposition returned (P01): unless a Declaration of Opposition returned
#guard (mayDisposeNow {determinedValueCents := 30000, daysSinceNoticeMailed := some 20, declarationOfOppositionReturned := true} == false)

-- recipient not dismantler (P01): only to licensed dismantler or scrap processor
#guard (mayDisposeNow {determinedValueCents := 30000, daysSinceNoticeMailed := some 20, recipient := Recipient.other} == false)

-- not stored under chapter (P01): must be stored under this chapter
#guard (mayDisposeNow {determinedValueCents := 30000, daysSinceNoticeMailed := some 20, storedUnderChapter := false} == false)

-- claimed and paid (P01): must be unclaimed or charges unpaid
#guard (mayDisposeNow {determinedValueCents := 30000, daysSinceNoticeMailed := some 20, unclaimedOrChargesUnpaid := false} == false)

-- day 15 but declaration returned (P01): declaration blocks
#guard (mayDisposeNow {determinedValueCents := 50000, daysSinceNoticeMailed := some 15, declarationOfOppositionReturned := true} == false)

-- zero value, day 0 (P01): earlier than 15 days
#guard (mayDisposeNow {determinedValueCents := 0, daysSinceNoticeMailed := some 0} == false)

-- historical plates: may reconstruct (P09): exception for horseless carriage/historical plates
#guard (mayBeReconstructed {determinedValueCents := 30000, daysSinceNoticeMailed := some 20, qualifiesForHistoricalPlates := true} == true)

-- no historical plates: may not reconstruct (P09): shall not be reconstructed
#guard (mayBeReconstructed {determinedValueCents := 30000, daysSinceNoticeMailed := some 20, qualifiesForHistoricalPlates := false} == false)

end CaliforniaLaw.VEH.S22851_10
